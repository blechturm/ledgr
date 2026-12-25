# Fresh committed runs in each process. No candidate bytes enter ledgr.
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
source(file.path(here, "writers.R"))
scratch <- args[1L]
id <- args[2L]
if ("gut" %in% args) {
  # Deliberately erase positional meaning in one writer.
  writers$json <- function(x) {
    w <- x$strategy$weights
    if (!is.null(names(w))) x$strategy$weights <- w[order(names(w), method = "radix")]
    json_write(x)
  }
}
cases <- function() {
  text <- "caf\u00e9 \"A\"\n\\"
  base <- list(weights = c(1, 2), z = 0, rate = 1, missing = NA_integer_, text = text)
  grid <- ledgr_grid_named(one = list(strategy = list(weights = as.double(1:2),
    z = 0, rate = 1, missing = NA_integer_, text = text), feature = list(n = 2L)))
  row <- grid$params[[1L]]
  latin <- iconv(text, from = "UTF-8", to = "latin1", mark = TRUE)
  stopifnot(Encoding(latin) == "latin1", Encoding(text) == "UTF-8", same(latin, text))
  all <- list(vector = base, pair = within(base, weights <- list(1, 2)),
       front = within(base, weights <- c(front = 1, back = 2)),
       back = within(base, weights <- c(back = 2, front = 1)),
       grid = row$strategy_params, minus = within(base, z <- 0 * -1),
       adjacent = within(base, rate <- 1 + .Machine$double.eps),
       logical_na = within(base, missing <- NA),
       latin = within(base, text <- latin),
       labels = within(base, weights <- setNames(c(1, 2), c("", "a"))))
  out <- lapply(all, function(p) list(feature_params = list(n = 2L), strategy_params = p))
  out$grid <- row
  out
}
observe <- function(ex, key, p) {
  bt <- ledgr_run(ex, params = p$strategy_params, feature_params = p$feature_params,
                  run_id = paste0("bytes-", key), seed = 12L)
  on.exit(close(bt))
  v <- project(bt$config)
  stopifnot(same(v$strategy, p$strategy_params), same(v$feature, p$feature_params),
            !any(vapply(v, is.null, TRUE)))
  list(input = v, fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
study <- function() {
  s <- make_book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    w <- params$weights
    if (!is.na(ctx$average[["A"]])) target[] <- if (is.list(w)) 2 else w[[1L]]
    target
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  inputs <- cases()
  runs <- Map(function(key, p) tryCatch(observe(ex, key, p),
    ledgr_invalid_strategy_params = function(e) {
      message(key, " refused: ", conditionMessage(e))
      class(e)[1L]
    }), names(inputs), inputs)
  refused <- vapply(runs, is.character, TRUE)
  write.csv(data.frame(process = id, key = names(runs),
    outcome = vapply(runs, function(x) if (is.character(x)) x else "admitted", "")),
    file.path(scratch, paste0(id, "-admit.csv")), row.names = FALSE)
  inputs <- inputs[!refused]
  runs <- runs[!refused]
  x <- lapply(runs, "[[", "input")
  first <- file.path(scratch, "original.rds")
  if (!file.exists(first)) saveRDS(x, first)
  ref <- readRDS(first)
  stopifnot(same(x, ref), identical(names(x), names(inputs)))
  for (v in x) stopifnot(same(v[names(v) != "strategy"], x[[1]][names(v) != "strategy"]))
  pairs <- combn(names(x), 2L, simplify = FALSE)
  relations <- function(values) vapply(pairs, function(k) same(values[[k[1]]], values[[k[2]]]), TRUE)
  equal <- relations(inputs)
  stopifnot(identical(equal, relations(x)))
  a <- x$vector$strategy
  stopifnot(1/a$z == Inf, 1/x$minus$strategy$z == -Inf, !same(a, x$adjacent$strategy),
            same(a, x$grid$strategy))
  for (arm in names(writers)) {
    raw <- lapply(x, writers[[arm]])
    byte_equal <- relations(raw)
    baseline <- file.path(scratch, paste0(arm, ".rds"))
    if (!file.exists(baseline)) saveRDS(raw, baseline)
    repeat_equal <- mapply(identical, raw, readRDS(baseline))
    hashed <- lapply(raw, function(b) digest::digest(b, algo = "sha256", serialize = FALSE))
    rows <- lapply(seq_along(x), function(i) {
      r <- runs[[i]]
      data.frame(process = id, arm, input = names(x)[i], bytes = length(raw[[i]]),
                 sha256 = hashed[[i]], same_bytes_as_first = repeat_equal[[i]], qty = r$fills$qty,
                 final = tail(r$equity$equity, 1L))
    })
    write.csv(do.call(rbind, rows), file.path(scratch, paste0(id, arm, ".csv")), row.names = FALSE)
    keys <- do.call(rbind, pairs)
    comparisons <- data.frame(process = id, arm, a = keys[, 1], b = keys[, 2],
      input_equal = equal, byte_equal, hash_equal = relations(hashed),
      fills_equal = relations(lapply(runs, "[[", "fills")),
      equity_equal = relations(lapply(runs, "[[", "equity")))
    write.csv(comparisons, file.path(scratch, paste0(id, arm, "-pairs.csv")), row.names = FALSE)
  }
  write.csv(data.frame(process = id, runtime = as.character(getRversion()), platform = R.version$platform,
    locale = Sys.getlocale("LC_CTYPE"), ledgr = as.character(packageVersion("ledgr")),
    yyjsonr = as.character(packageVersion("yyjsonr")), digest = as.character(packageVersion("digest")),
    duckdb = as.character(packageVersion("duckdb")), debug = Sys.getenv("LEDGR_INTERNAL_DEBUG")),
    file.path(scratch, paste0(id, "-env.csv")), row.names = FALSE)
}
study()
