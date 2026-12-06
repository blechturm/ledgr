# contracts.md#contract-result-reconstruction
# Snapshot-backed reconstruction checked against literal quantities and cash.

test_that("public reconstruction rebuilds exact bar-native cash positions P&L and equity", {
  bt <- result_backtest(list(A = c(10, 12, 14)), function(ctx, params) c(A = 2))
  before <- ledgr::ledgr_results(bt, "equity")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_true(all(c("positions", "cash", "pnl", "equity_curve") %in% names(state)))
  expect_identical(state$positions$qty, 2)
  expect_identical(state$equity_curve$equity, c(1000, 1000, 1004))
  expect_identical(state$equity_curve$cash, c(1000, 976, 976))
  expect_identical(state$equity_curve$positions_value, c(0, 24, 28))
  expect_identical(state$equity_curve$realized_pnl, c(0, 0, 0))
  expect_identical(state$equity_curve$unrealized_pnl, c(0, 0, 4))
  expect_identical(ledgr::ledgr_state_reconstruct(bt$run_id, con), state)
  # LDG-2983 / LDG-3207: timeline and public held flags follow the ledger.
  times <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  timeline <- ledgr:::ledgr_availability_positions_timeline(con, bt$run_id, times)
  expect_identical(unname(timeline$position), matrix(c(0, 2, 2), 1L))
  expect_identical(ledgr::ledgr_results(bt, "availability")$held, c(FALSE, TRUE, TRUE))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
  expect_error(ledgr::ledgr_state_reconstruct(bt), "bt\\$run_id, con", class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_state_reconstruct(bt$run_id), "run_id, con", class = "ledgr_invalid_con")
})

test_that("an incomplete close map refuses missing bars before nonfinite values on the same pulse", {
  con <- disposable_connection()
  at <- as.POSIXct("2020-01-01", tz = "UTC")
  for (ids in list("A", c("A", "A"))) {
    DBI::dbWriteTable(con, "bars", data.frame(instrument_id = ids, ts_utc = at, close = NaN), overwrite = TRUE)
    message <- if (length(ids) == 1L) "Missing bars.close for universe" else "Missing bars.close for some instruments"
    expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), at, at, at),
      message, fixed = TRUE, class = "ledgr_missing_bars")
  }
  DBI::dbWriteTable(con, "bars", data.frame(instrument_id = c("A", "B"), ts_utc = at, close = c(NaN, 20)), overwrite = TRUE)
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), at, at, at),
    "bars.close must be finite", fixed = TRUE, class = "ledgr_missing_bars")
})

# LDG-2995 (audit S2-008): an opening fill later than the last valued close
# belongs to fills/ledger but must not leak into the reconstructed prefix.
test_that("fills executed after an incomplete valued prefix stay outside its rebuilt positions and cash", {
  snapshot <- availability_snapshot(list(A = c(10, 11, 12, 13), B = c(20, 21, NA, NA)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") target[["B"]] <- 1
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["A"]] <- 1
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_run_fills(bt)
  expect_identical(fills$instrument_id, c("B", "A"))
  expect_identical(fills$price, c(21, 12))
  expect_identical(fills$ts_utc, as.POSIXct(c("2020-01-02 09:30:00", "2020-01-03 09:30:00"), tz = "UTC"))
  before <- ledgr::ledgr_results(bt, "equity")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_identical(state$positions$qty[match(c("A", "B"), state$positions$instrument_id)], c(0, 1))
  expect_identical(state$equity_curve$cash, c(1000, 979))
  expect_identical(state$equity_curve$equity, c(1000, 1000))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
  expect_identical(ledgr::ledgr_run_fills(bt), fills)
})

test_that("invalid recorded fill effects refuse reconstruction before replacing any equity row", {
  bt <- result_backtest(list(A = c(10, 11, 12)), function(ctx, params) c(A = 1))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  before <- DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY ts_utc")
  DBI::dbExecute(con, "UPDATE ledger_events SET cash_delta = 0 WHERE event_type = 'FILL'")
  expect_error(ledgr::ledgr_state_reconstruct(bt$run_id, con), class = "ledgr_invalid_ledger_meta")
  expect_identical(DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY ts_utc"), before)
})

test_that("bar-native close maps preserve instrument order and refuse the earliest incomplete pulse", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  times <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  bars <- data.frame(instrument_id = c("B", "A", "B", "A", "B", "A"),
    ts_utc = times[c(3, 1, 1, 2, 2, 3)], close = c(23, 10, 20, 11, 21, 12))
  DBI::dbWriteTable(con, "bars", bars)
  map <- ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]])
  expect_identical(map, matrix(c(10, 20, 11, 21, 12, 23), 2L, dimnames = list(c("A", "B"), NULL)))
  DBI::dbExecute(con, "DELETE FROM bars WHERE instrument_id = 'B' AND ts_utc = TIMESTAMP '2020-01-02'")
  DBI::dbExecute(con, "UPDATE bars SET close = 'NaN'::DOUBLE WHERE ts_utc = TIMESTAMP '2020-01-03'")
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]]),
    "2020-01-02T00:00:00Z", class = "ledgr_missing_bars")
  DBI::dbExecute(con, "INSERT INTO bars VALUES ('B', TIMESTAMP '2020-01-02', 21)")
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]]),
    "2020-01-03T00:00:00Z", class = "ledgr_missing_bars")
})

test_that("declared-session reconstruction uses carried marks and stops at the last valued prefix", {
  snapshot <- availability_snapshot(list(A = c(10, NA, NA, NA), C = c(1, 2, 3, 4)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = 2, C = 1), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- ledgr::ledgr_run_completion(bt)
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_identical(state$equity_curve$equity, c(120, 120))
  expect_identical(state$equity_curve$ts_utc,
    c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z"))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
  expect_identical(ledgr::ledgr_run_fills(bt)$price, 2)
})
