# LTB-0568 (LDG-3292 O8; Cut 28 amendment_ws49d (5)): the D3 census case
# "INCOMPLETE with a zero-valued equity row" (rfc_diagnostic_records D3
# Section 5, "zero-valued-row INCOMPLETE"): a run that stops before any
# pulse is fully valued, so its valued equity prefix has no row. An opening
# holding with no mark on the first pulse under a zero-pulse stale horizon
# that refuses exhaustion stops in P1 of pulse one.

zero_prefix_fixture <- function() {
  dates <- as.Date("2020-01-01") + 0:3
  sessions <- ledgr_facts_sessions(data.frame(
    session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(dates, tz = "UTC") - 1
  ), venue_id = "XNYS")
  bars <- rbind(
    data.frame(ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), instrument_id = "CLOCK",
               open = 100, high = 101, low = 99, close = 100, volume = 1000),
    # AAA, held at the opening, has no bar on the first two sessions
    data.frame(ts_utc = as.POSIXct(paste(dates[3:4], "16:00:00"), tz = "UTC"), instrument_id = "AAA",
               open = 50, high = 51, low = 49, close = 50, volume = 1000)
  )
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "CLOCK")),
    facts = ledgr_facts(sessions), price_basis = "split_adjusted")
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 40)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  list(snapshot = snapshot, exp = exp)
}

# ledgr-test-profile: review
testthat::test_that("[LTB-0568] an INCOMPLETE run with no fully valued pulse keeps an empty valued prefix", {
  fx <- zero_prefix_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  bt <- ledgr_run(fx$exp, run_id = "zero-valued-prefix")
  on.exit(close(bt), add = TRUE, after = FALSE)
  opened <- ledgr_test_open_duckdb(bt$db_path)
  stored <- local({
    on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
    q <- function(sql) DBI::dbGetQuery(opened$con, sql, params = list(bt$run_id))
    list(run = q("SELECT status, error_msg FROM runs WHERE run_id = ?"),
         completion = q("SELECT * FROM run_completion WHERE run_id = ?"),
         equity = q("SELECT * FROM equity_curve WHERE run_id = ?"),
         events = q("SELECT * FROM ledger_events WHERE run_id = ?"))
  })
  # The run stops, completed as INCOMPLETE, before any pulse is valued.
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_true(is.na(stored$run$error_msg))
  testthat::expect_identical(nrow(stored$completion), 1L)
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_true(is.na(stored$completion$last_fully_valued_ts_utc))
  testthat::expect_true(is.na(stored$completion$last_executed_ts_utc))
  testthat::expect_true(is.na(stored$completion$achieved_start_utc))
  testthat::expect_true(is.na(stored$completion$achieved_end_utc))
  testthat::expect_false(stored$completion$complete_performance)
  # The valued prefix is empty: no equity row, and no fill (the opening
  # position is an opening event only).
  testthat::expect_identical(nrow(stored$equity), 0L)
  testthat::expect_false(any(stored$events$event_type == "FILL"))
  testthat::expect_identical(nrow(ledgr_results(bt, what = "equity")), 0L)
  # Readers follow the completion evidence: the window-dependent metrics are
  # withheld, and the summary prints them as withheld (contracts.md, result
  # read surfaces).
  metrics <- ledgr_compute_metrics(bt)
  withheld <- c("annualized_return", "volatility", "sharpe_ratio")
  testthat::expect_setequal(attr(metrics, "withheld"), withheld)
  for (field in withheld) testthat::expect_true(is.na(metrics[[field]]))
  printed <- utils::capture.output(summary(bt))
  testthat::expect_true(any(grepl("withheld", printed, fixed = TRUE)))
})
