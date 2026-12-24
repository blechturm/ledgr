# Current-version TTR, WS92 serialized catalogue claim. Run with the
# candidate and two arguments, repository root and saved.R's RDS path.
library(ledgr)
args <- commandArgs(TRUE)
source(file.path(args[1], "tests/testthat/helper-data.R"))
defs <- readRDS(args[2])
check <- function(old, current, x, inactive) {
  days <- as.Date("2021-01-04") + seq_along(x) - 1L
  axis <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  life <- data.frame(instrument_id = "AAA", effective_from = axis[inactive], effective_to = axis[inactive + 3L],
                     knowledge_time = axis[1] - 3600, assertion = "known_inactive")
  snap <- session_snapshot(list(AAA = x), days = days, lifetime = life)
  on.exit(ledgr_snapshot_close(snap))
  experiment <- function(features) ledgr_experiment(snap, function(ctx, params) {
    y <- ctx$flat()
    if (ctx$ts_utc == params$at) {
      signalCondition(structure(list(value = ctx$average[[1]]), class = c("observed", "condition")))
      if (is.finite(ctx$average[[1]])) y[] <- 1
    }
    y
  }, features = features, universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(10),
     opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
  refuse <- function(expr) stopifnot(inherits(tryCatch(force(expr), error = identity), "ledgr_indicator_history_contradiction"))
  at <- format(axis[inactive + 3L], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  grid <- ledgr_grid_named(one = list(strategy = list(at = at)))
  refuse(experiment(ledgr_feature_map(average = old)))
  stopifnot(!nrow(ledgr_run_list(snap)))
  factory <- experiment(function(params) ledgr_feature_map(average = old))
  refuse(ledgr_pulse_snapshot(factory, ts_utc = at))
  refuse(ledgr_precompute_features(factory, grid))
  refuse(ledgr_sweep(factory, grid, stop_on_error = TRUE))
  refuse(ledgr_run(factory, run_id = "conflict"))
  stopifnot(identical(ledgr_run_list(snap)$status, "FAILED"))
  good <- experiment(ledgr_feature_map(average = current))
  stopifnot(identical(ledgr_pulse_snapshot(good, ts_utc = at)$average[[1]], NA_real_))
  observed <- numeric()
  withCallingHandlers({
    bt <- ledgr_run(good, params = list(at = at), run_id = "rebuilt")
    tryCatch(stopifnot(nrow(ledgr_run_fills(bt)) == 0L), finally = close(bt))
    for (p in list(NULL, ledgr_precompute_features(good, grid))) {
      sweep <- ledgr_sweep(good, grid, precomputed_features = p, stop_on_error = TRUE)
      stopifnot(identical(sweep$status, "DONE"))
    }
  }, observed = function(e) observed <<- c(observed, e$value))
  stopifnot(identical(observed, rep(NA_real_, 3L)))
  cat(ledgr:::ledgr_feature_engine_version(), "consistent refusal and rebuild PASS\n")
}

check(defs$sma, ledgr_ind_ttr("SMA", "close", n = 3), c(10,11,12,99,NA,NA,17,18,19,20), 4L)
check(defs$explicit, ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9,
                                  maType = "SMA", requires_bars = 34), rep(10, 76), 40L)
