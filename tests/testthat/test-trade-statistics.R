# contracts.md#contract-result-trade-statistics
# Hand arithmetic; includes the gross avg_trade case routed by the pilot.

test_that("open fills count no trades and fractional closes count once each with breakeven not a win", {
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T00:00:00Z") target[["AAA"]] <- 2
    if (ctx$ts_utc == "2020-01-02T00:00:00Z") target[["AAA"]] <- 1.5
    if (ctx$ts_utc == "2020-01-03T00:00:00Z") target[["AAA"]] <- 1
    if (ctx$ts_utc == "2020-01-04T00:00:00Z") target[["AAA"]] <- 0
    target
  }
  bt <- result_backtest(list(AAA = c(10, 10, 12, 10, 8)), strategy)
  trades <- ledgr::ledgr_results(bt, "trades")
  expect_identical(trades$realized_pnl, c(1, 0, -2))
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_equal(metrics$n_trades, 3L)
  expect_identical(metrics$win_rate, 1 / 3)
  expect_identical(metrics$avg_trade, -1 / 3)
  expect_identical(metrics$time_in_market, 3 / 5)
  open <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  expect_identical(nrow(ledgr::ledgr_results(open, "fills")), 1L)
  metrics <- ledgr::ledgr_compute_metrics(open)
  expect_equal(metrics$n_trades, 0L)
  expect_identical(metrics$win_rate, NA_real_)
  expect_identical(metrics$avg_trade, NA_real_)
  expect_identical(metrics$time_in_market, 2 / 3)
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  compared <- ledgr::ledgr_run_compare(snapshot)
  expect_identical(compared$n_trades, 3L)
  expect_identical(compared$win_rate, 1 / 3)
  expect_identical(compared$avg_trade, -1 / 3)
})

test_that("time in market uses a strict absolute marked-value threshold", {
  bt <- result_backtest(list(A = c(10, 20, 5)), function(ctx, params) ctx$hold(),
    positions = c(A = 1e-7), cost_basis = c(A = 10))
  # Decimal micro-quantities and price multiplication round in binary floating point.
  expect_equal(ledgr::ledgr_results(bt, "equity")$positions_value, c(1e-6, 2e-6, 5e-7), tolerance = 1e-14)
  expect_identical(ledgr::ledgr_compute_metrics(bt)$time_in_market, 1 / 3)
})

test_that("closed trade averages use gross FIFO realization rather than fees or accumulated book P&L", {
  bt <- result_backtest(list(AAA = c(60, 60, 60)), function(ctx, params) ctx$flat(), cash = 10000,
    positions = c(AAA = 100), cost_basis = c(AAA = 50), cost_model = ledgr::ledgr_cost_fixed_fee(5))
  expect_identical(ledgr::ledgr_results(bt, "trades")$realized_pnl, 1000)
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_identical(metrics$avg_trade, 1000)
  expect_equal(metrics$n_trades, 1L)
  expect_identical(metrics$win_rate, 1)
})
