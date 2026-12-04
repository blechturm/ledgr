# contracts.md#contract-result-fills-and-sweep-restoration
# Independent FIFO arithmetic, including the pilot-routed LTB-1077 reversal.

test_that("fills eagerly retain their full schema even when no fill occurred", {
  flat <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  bought <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  empty <- ledgr::ledgr_run_fills(flat)
  filled <- ledgr::ledgr_run_fills(bought)
  expect_identical(names(formals(ledgr::ledgr_run_fills)), "bt")
  expect_s3_class(empty, "tbl_df")
  expect_identical(names(empty), names(filled))
  expect_identical(nrow(empty), 0L)
  expect_type(empty$qty, "double")
  expect_type(empty$fee, "double")
  expect_type(empty$action, "character")
  expect_identical(filled$action, "OPEN")
  expect_identical(filled$realized_pnl, 0)
  expect_identical(filled$recording_pulse_ts_utc, filled$ts_utc)
})

test_that("reversal legs split source fees and realize their own gross FIFO P&L", {
  bt <- result_backtest(list(A = c(10, 10, 10), B = c(20, 20, 20)), function(ctx, params) ctx$flat())
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  time <- as.POSIXct("2020-01-01", tz = "UTC") + 1:6
  # A: long 100 @10, reverse by selling 250 @12 fee10, cover 150 @11.
  # B: two half-unit lots @20/24, close 0.75 @28 -> 4 + 1 = 5.
  rows <- ledgr:::ledgr_accounting_rows(event_id = paste0("manual-", 1:6), run_id = bt$run_id,
    ts_utc = time, event_type = "FILL", instrument_id = c("A", "B", "B", "A", "B", "A"),
    side = c("BUY", "BUY", "BUY", "SELL", "SELL", "BUY"), qty = c(100, 0.5, 0.5, 250, 0.75, 150),
    price = c(10, 20, 24, 12, 28, 11), fee = c(0, 0, 0, 10, 0, 0),
    cash_delta = c(-1000, -10, -12, 2990, 21, -1650), position_delta = c(100, 0.5, 0.5, -250, -0.75, 150),
    event_seq = 1:6)
  DBI::dbAppendTable(con, "ledger_events", rows)
  fills <- ledgr::ledgr_run_fills(bt)
  a <- fills[fills$instrument_id == "A", ]
  expect_identical(a$action, c("OPEN", "CLOSE", "OPEN", "CLOSE"))
  expect_identical(a$qty, c(100, 100, 150, 150))
  expect_identical(a$fee, c(0, 4, 6, 0))
  expect_identical(a$realized_pnl, c(0, 200, 0, 150))
  expect_identical(fills$realized_pnl[fills$instrument_id == "B"], c(0, 0, 5))
  memory <- ledgr:::ledgr_fills_from_events(rows, pulses_posix = time)
  expect_identical(memory$realized_pnl, fills$realized_pnl)
  expect_identical(memory$fee, fills$fee)
  expect_identical(sum(a$fee), 10)
})

test_that("sweep review restores ranked risk lineage and leaves presentation top lineage free", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_long_only())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1)),
    two = list(strategy = list(qty = 2))))
  review <- ledgr::ledgr_sweep_review(sweep, -total_return, n = 1)
  expect_s3_class(review$ranked, "ledgr_sweep_results")
  expect_identical(review$ranked$candidate_id, c("two", "one"))
  for (key in c("risk_chain_hash", "risk_plan_json", "sweep_id")) {
    expect_identical(attr(review$ranked, key), attr(sweep, key))
    expect_null(attr(review$top, key))
  }
  plain <- tibble::as_tibble(sweep)
  attr(plain, "risk_chain_hash") <- NULL
  attr(plain, "risk_plan_json") <- NULL
  plain_review <- ledgr::ledgr_sweep_review(plain, -total_return)
  expect_null(attr(plain_review$ranked, "risk_chain_hash"))
  expect_null(attr(plain_review$ranked, "risk_plan_json"))
  selected <- sweep[2L, ]
  expect_identical(ledgr::ledgr_candidate(selected, 1L)$candidate_id, "two")
  expect_identical(attr(selected, "risk_chain_hash"), attr(sweep, "risk_chain_hash"))
})

test_that("optional dplyr row operations retain candidate association and risk lineage", {
  skip_if_not_installed("dplyr")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = params$qty),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_long_only())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)),
    b = list(strategy = list(qty = 2))))
  for (view in list(dplyr::filter(sweep, candidate_id == "b"), dplyr::slice(sweep, 2),
                    dplyr::arrange(sweep, dplyr::desc(total_return)))) {
    expect_s3_class(view, "ledgr_sweep_results")
    expect_identical(ledgr::ledgr_candidate(view, 1L)$candidate_id, "b")
    expect_identical(attr(view, "risk_chain_hash"), attr(sweep, "risk_chain_hash"))
    expect_identical(attr(view, "risk_plan_json"), attr(sweep, "risk_plan_json"))
  }
})
