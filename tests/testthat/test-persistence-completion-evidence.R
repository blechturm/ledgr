# contracts.md#contract-persistence-completion-evidence
# Independent reference: two shares at 10 are valued for the first two
# sessions only; the refusing one-session horizon stops on session three.
# Diagnostic coverage corruption has its more specific production refusal
# under contracts.md#contract-persistence-fold-evidence.

test_that("incomplete terminal evidence reopens and repeats unchanged without replay", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "prefix")
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  completion <- DBI::dbReadTable(con, "run_completion")
  equity <- DBI::dbReadTable(con, "equity_curve")
  diagnostics <- DBI::dbReadTable(con, "run_diagnostics")
  expect_identical(completion$intended_terminal_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  expect_identical(equity$equity, c(120, 120))
  expect_identical(format(equity$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z"))
  no_work <- function(...) stop("terminal replay or rewrite")
  testthat::with_mocked_bindings({
    repeat_bt <- ledgr::ledgr_run(exp, run_id = "prefix")
    on.exit(close(repeat_bt), add = TRUE)
    opened <- ledgr::ledgr_run_open(snapshot, "prefix")
    on.exit(close(opened), add = TRUE)
    expect_identical(ledgr::ledgr_results(opened, "equity")$equity, c(120, 120))
  }, ledgr_fold_envelope = no_work, ledgr_run_restart_nonterminal = no_work,
    ledgr_run_equity_prefix_commit = no_work, .package = "ledgr")
  expect_identical(DBI::dbReadTable(con, "run_completion"), completion)
  expect_identical(DBI::dbReadTable(con, "equity_curve"), equity)
  for (sql in c("DELETE FROM equity_curve WHERE ts_utc = (SELECT MIN(ts_utc) FROM equity_curve)",
    "UPDATE run_completion SET achieved_end_utc = intended_end_utc",
    "DELETE FROM run_diagnostics WHERE outcome = 'stopped'",
    "DELETE FROM run_completion")) {
    DBI::dbExecute(con, sql)
    refusal <- if (grepl("run_diagnostics", sql, fixed = TRUE)) "ledgr_diagnostic_corrupt" else "ledgr_run_terminal_evidence_invalid"
    expect_error(ledgr::ledgr_run(exp, run_id = "prefix"), class = refusal)
    expect_error(ledgr::ledgr_run_open(snapshot, "prefix"), class = refusal)
    expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "INCOMPLETE")
    # Restore the original temporary data so each corruption is independent.
    for (table in c("run_completion", "equity_curve", "run_diagnostics")) DBI::dbExecute(con, paste("DELETE FROM", table))
    DBI::dbAppendTable(con, "run_completion", completion)
    DBI::dbAppendTable(con, "equity_curve", equity)
    DBI::dbAppendTable(con, "run_diagnostics", diagnostics)
  }
})

test_that("nonterminal rows with valid committed completion finalize without a second fold", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "finalize-only")
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  ledger <- DBI::dbReadTable(con, "ledger_events")
  equity <- DBI::dbReadTable(con, "equity_curve")
  completion <- DBI::dbReadTable(con, "run_completion")
  for (status in c("RUNNING", "FAILED")) {
    DBI::dbExecute(con, "UPDATE runs SET status = ? WHERE run_id = 'finalize-only'", params = list(status))
    testthat::with_mocked_bindings({
      recovered <- ledgr::ledgr_run(exp, run_id = "finalize-only")
      on.exit(close(recovered), add = TRUE)
    }, ledgr_fold_envelope = function(...) stop("committed completion replayed"), .package = "ledgr")
    expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "INCOMPLETE")
    expect_identical(DBI::dbReadTable(con, "ledger_events"), ledger)
    expect_identical(DBI::dbReadTable(con, "equity_curve"), equity)
    expect_identical(DBI::dbReadTable(con, "run_completion"), completion)
    close(recovered)
  }
})

test_that("a stop on the first pulse persists typed empty equity without an invented valuation", {
  snapshot <- availability_snapshot(list(AAA = c(NA, NA, 10, 10), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "no-valued-pulse")
  on.exit(close(bt), add = TRUE)
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(nrow(equity), 0L)
  expect_type(equity$equity, "double")
  expect_s3_class(equity$ts_utc, "POSIXct")
  info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
  expect_identical(info$status, "INCOMPLETE")
  expect_false(info$complete_performance)
  expect_true(is.na(info$achieved_end_utc))
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_setequal(attr(metrics, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  expect_true(all(is.na(unlist(metrics[c("annualized_return", "volatility", "sharpe_ratio")]))))
  opened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(opened), add = TRUE)
  expect_identical(nrow(ledgr::ledgr_results(opened, "equity")), 0L)
})
