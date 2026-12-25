# Follow-up observations only. Do not modify the reviewed runner or CSVs.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
source(file.path(here, "projection.R"))
run_probe <- function() {
  s <- make_book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    signalCondition(structure(list(received = params, seed = ctx$pulse_seed,
      average = ctx$average[["A"]]), class = c("probe_seen", "condition")))
    t <- ctx$flat()
    if (!is.na(ctx$average[["A"]])) t[] <- 1 + ctx$pulse_seed %% 3L
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  x <- list(settings = list(as.Date("2024-01-01"), as.POSIXct("2024-01-01", tz = "UTC"),
    factor("long", levels = c("short", "long", "unused")), text = c("caf\u00e9", NA_character_),
    missing = NA_integer_, flags = c(TRUE, NA), absent = NULL, none = list(),
    unnamed = numeric(), named = setNames(numeric(), character()),
    risk = list(max = 3L, band = c(0.1, high = 0.3))), weights = c(front = 1, back = 2))
  record <- function(n) normalize(list(strategy = x, feature = list(n = n)))
  a <- record(2L)
  b <- record(3L)
  cat("feature-only change separates prototype hash", fingerprint(a) != fingerprint(b), "\n")
  path <- tempfile(fileext = ".duckdb")
  copy <- tempfile(fileext = ".duckdb")
  write_rows(path, rbind(flatten("short", a, 12L), flatten("long", b, 12L)))
  stopifnot(file.copy(path, copy))
  observe <- function(y, seed, id) {
    seen <- list()
    bt <- withCallingHandlers(
      ledgr_run(ex, params = y$strategy, feature_params = y$feature, run_id = id, seed = seed),
      probe_seen = function(e) seen[[length(seen) + 1L]] <<- e)
    on.exit(close(bt))
    stopifnot(length(seen) > 0L)
    cat(id, "calls", length(seen), "delivered",
        all(vapply(seen, function(e) same(e$received, x), TRUE)), "first ready",
        which(!vapply(seen, function(e) is.na(e$average), TRUE))[1L], "\n")
    list(seeds = vapply(seen, function(e) e$seed, 0L),
         average = vapply(seen, function(e) e$average, 0),
         fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
  }
  runs <- lapply(c("short", "long"), function(k) {
    original <- if (k == "short") a else b
    rows <- read_rows(copy, k)
    y <- inflate(rows)
    before <- observe(original, 12L, paste0(k, "-live"))
    after <- observe(y, rows$seed[1], paste0(k, "-copy"))
    cat(k, "same value", same(original, y), "same hash", same(rows$hash[1], fingerprint(y)),
        "same observations and economics", same(before, after), "\n")
    after
  })
  cat("windows share pulse seeds", same(runs[[1]]$seeds, runs[[2]]$seeds),
      "same fills", same(runs[[1]]$fills, runs[[2]]$fills), "same equity",
      same(runs[[1]]$equity, runs[[2]]$equity), "\n")
  cash <- ledgr_experiment(s, function(ctx, params) ctx$flat(), opening = ledgr_opening(1000),
                           cost_model = ledgr_cost_zero())
  for (mode in c("omitted", "empty", "strategy_null", "feature_null", "null")) tryCatch({
    bt <- switch(mode, omitted = ledgr_run(cash), empty = ledgr_run(cash, list(), list()),
                 strategy_null = ledgr_run(cash, params = NULL),
                 feature_null = ledgr_run(cash, feature_params = NULL),
                 null = ledgr_run(cash, params = NULL, feature_params = NULL))
    cat(mode, bt$run_id, "admitted", deparse(bt$config$strategy_params),
        deparse(bt$config$feature_params), "\n")
    close(bt)
  }, error = function(e) cat(mode, class(e)[1], conditionMessage(e), "\n"))
  cat("prototype NULL and empty equal",
      same(normalize(list(strategy = NULL, feature = NULL)),
           normalize(list(strategy = list(), feature = list()))), "\n")
}
run_probe()
