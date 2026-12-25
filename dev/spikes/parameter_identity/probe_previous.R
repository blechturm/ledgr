# Read-only observation of the previous-selection contract on temporary snapshots.
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1")
library(ledgr)
x <- c(10:13, rep(14, 4), 15, 14.75, 16, 17)
bars <- data.frame(instrument_id = "A",
  ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (seq_along(x) - 1),
  open = x, high = x, low = x, close = x, volume = 100)
observe <- function(windows) {
  s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
    db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["A"]] > ctx$average[["A"]])) t[] <- 1
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_grid_cross(features = ledgr_feature_grid(n = windows))
  f <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  wf <- ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"))
  cat("grid", windows, "session", wf$session_id, "sources", wf$folds$selection_source, "\n")
  for (bt in wf$test_runs) {
    cat("n", bt$config$feature_params$n, "equity", ledgr_results(bt, "equity")$equity, "\n")
    close(bt)
  }
}
observe(c(3L, 2L))
observe(c(2L, 3L))
