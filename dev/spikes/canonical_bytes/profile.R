# Isolated observations. No timings enter the CSV diff.
suppressPackageStartupMessages(library(ledgr))
source(file.path(here, "writers.R"))
clock <- function() as.numeric(Sys.time())
timings <- function(label, f, n) {
  for (i in seq_len(15L)) f()
  t <- clock()
  for (i in seq_len(n)) f()
  (clock() - t) * 1e6 / n
}
cost <- function(label, funcs, n) {
  samples <- matrix(0, 6L, length(funcs), dimnames = list(NULL, names(funcs)))
  for (i in seq_len(nrow(samples))) {
    order <- if (i %% 2L) names(funcs) else rev(names(funcs))
    for (arm in order) samples[i, arm] <- timings(label, funcs[[arm]], n)
  }
  for (arm in names(funcs)) {
    f <- funcs[[arm]]
    path <- tempfile()
    Rprofmem(path)
    tryCatch(for (i in seq_len(50L)) f(), finally = Rprofmem(NULL))
    entries <- grep("^[0-9]+", readLines(path), value = TRUE)
    cat(label, arm, "us min/median/max", round(quantile(samples[,arm], c(0,.5,1)),2),
        "allocations", length(entries)/50, "B", sum(as.numeric(sub(" .*", "", entries)))/50, "\n")
  }
}
bench <- function(name, payload, n) {
  force(payload)
  for (hash in c(FALSE, TRUE)) {
    funcs <- lapply(writers, function(encode) {
      force(encode)
      if (hash) function() digest::digest(encode(payload), algo = "sha256", serialize = FALSE)
      else function() encode(payload)
    })
    cost(paste(name, if(hash) "with_digest" else "encode"), funcs, n)
  }
  cat(name, "bytes", vapply(writers, function(f) length(f(payload)), 0L), "\n")
}
# Instrument cache lookup in a separate pass. Keep the product cache and control flow.
counts <- new.env(parent = emptyenv())
counts$rows <- list()
counts$config <- 0L
record_call <- function(value, key, hit) {
  kind <- if (is.list(value) && !is.null(value$identity_rule_version) &&
             !is.null(value$strategy_params)) {
    if (is.null(value$data$snapshot_id)) "config" else "stored"
  } else if (identical(names(value), "qty")) "strategy" else if (identical(value, list())) "empty" else "other"
  counts$rows[[length(counts$rows)+1L]] <- data.frame(kind, key, hit)
}
report <- function(label) {
  rows <- do.call(rbind, counts$rows)
  cat(label, "config_hash calls", counts$config, "\n")
  print(do.call(rbind, lapply(split(rows, rows$kind), function(x) {
    c(requests = nrow(x), distinct = length(unique(x$key)), hits = sum(x$hit))
  })))
  counts$rows <- list()
  counts$config <- 0L
}
profile_study <- function() {
  # Cut 43 broad universe and bars. Vary target quantities instead of fixing one.
  bars <- expand.grid(instrument_id = sprintf("I%03d", 1:100),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (0:499), stringsAsFactors = FALSE)
  bars$open <- bars$close <- 10
  bars$high <- 11
  bars$low <- 9
  bars$volume <- 1e5
  s <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    x <- ctx$hold()
    x[] <- params$qty
    x
  }, opening = ledgr_opening(1e6), cost_model = ledgr_cost_zero())
  run <- function(id, qty) {
    bt <- ledgr_run(ex, params = list(qty = qty), run_id = id, seed = 1L)
    on.exit(close(bt))
    bt$config
  }
  sweep <- function(offset) {
    g <- ledgr_grid_cross(strategy = ledgr_strategy_grid(qty = seq_len(8L) + offset))
    sw <- ledgr_sweep(ex, g, seed = 1L, workers = 1L)
    stopifnot(nrow(sw) == 8L, all(sw$status == "DONE"))
  }
  warm <- run("warm", 1L)
  sweep(0L)
  t <- clock()
  cfg <- run("measured", 11L)
  cat("run seconds", clock()-t, "\n")
  t <- clock()
  sweep(12L)
  cat("grid and sweep seconds", clock()-t, "\n")
  p <- project(cfg)
  stopifnot(length(p$universe) == 100L, same(p$strategy, list(qty = 11L)))
  ns <- asNamespace("ledgr")
  steps <- as.list(body(get("canonical_json", ns)))
  at <- which(vapply(steps, identical, TRUE, quote(cached <- .ledgr_json_cache_get(cache_key))))
  stopifnot(length(at) == 1L)
  suppressMessages(trace("canonical_json", where = ns, at = at+1L, print = FALSE,
    tracer = quote(get("record_call", .GlobalEnv)(x, cache_key, !is.null(cached)))))
  suppressMessages(trace("config_hash", where = ns, print = FALSE, tracer = quote({
    meter <- get("counts", .GlobalEnv)
    meter$config <- meter$config+1L
  })))
  run("counted", 21L)
  report("run")
  sweep(22L)
  report("grid and sweep")
  suppressMessages(untrace("canonical_json", where = ns))
  suppressMessages(untrace("config_hash", where = ns))
  cost("projection", list(shared = function() project(cfg)), 500L)
  bench("broad", p, 200L)
  bench("strategy", p$strategy, 500L)
  bench("empty", list(), 500L)
}
profile_study()
