library(ledgr)
stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == 133L)
book <- function(db, instruments = 1L, days = 12L) {
  ids <- sprintf("A%03d", seq_len(instruments))
  x <- rep(rep(c(10:13, rep(14, 4), 15, 14.75, 16, 17), length.out = days), each = instruments)
  bars <- data.frame(instrument_id = rep(ids, days),
    ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC") +
      86400 * rep(seq_len(days) - 1L, each = instruments),
    open = x, high = x, low = x, close = x, volume = 100)
  ledgr_snapshot_from_df(bars, data.frame(instrument_id = ids), snapshot_id = "case",
    db_path = db, price_basis = "split_adjusted")
}
trial <- function(s, n, folds = 2L) {
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["A001"]] > ctx$average[["A001"]])) t[] <- 1
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_grid_cross(strategy = data.frame(k = seq_len(n / 2L)), features = ledgr_feature_grid(n = 3:2))
  f <- ledgr_folds_rolling("2020-01-01", if (folds == 1L) "2020-01-08T23:59:59Z" else "2020-01-12T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  original <- ledgr:::ledgr_walk_forward_session_identity
  active <- new.env(parent = emptyenv())
  assignInNamespace("ledgr_walk_forward_session_identity", function(exp, grid, ...) {
    active$map <- grid
    original(exp, grid, ...)
  }, ns = "ledgr")
  on.exit(assignInNamespace("ledgr_walk_forward_session_identity", original, ns = "ledgr"))
  wf <- ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
  invisible(lapply(wf$test_runs, close))
  list(wf = wf, grid = g, map = active$map)
}
portfolio <- function(s) {
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    t[[1L]] <- as.numeric(ctx$close[[1L]] > 12)
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(2L)),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  ledgr_run(ex, run_id = "case")
}
