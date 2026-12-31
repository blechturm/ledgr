# contracts.md#contract-persistence-completion-evidence
# Independent reference: two shares at 10 are valued for the first two
# sessions only; the refusing one-session horizon stops on session three.
# Diagnostic coverage corruption has its more specific production refusal
# under contracts.md#contract-persistence-fold-evidence.

test_that("an incomplete saved candidate preserves affected-ID arrays and the five valuation assumptions", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA), CLOCK = rep(1, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "incomplete-evidence")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "incomplete-evidence")
  for (field in evaluation_fields) expect_identical(reopened[[field]], sweep[[field]], label = field)
  for (surface in list(sweep, reopened)) {
    expect_identical(surface$status, "INCOMPLETE")
    for (rate in c("annualized_return", "volatility", "sharpe_ratio")) {
      expect_identical(surface[[rate]], NA_real_, label = rate)
    }
    expect_identical(surface$completion_status, "INCOMPLETE")
    expect_true(surface$completion_evidence_available)
    expect_true(surface$assumptions_available)
    expect_identical(surface$affected_instrument_ids, list("AAA"))
    expect_identical(surface$stop_reason, "valuation_horizon_exhausted")
    expect_identical(surface$valuation_state, "current")
    expect_identical(surface$frozen_instrument_sessions, 0L)
    expect_identical(surface$assumed_terminal_outcomes, 0L)
    expect_identical(surface$max_frozen_equity_weight, 0)
    expect_identical(surface$frozen_at_end_value, 0)
  }
  con <- ledgr:::get_connection(snapshot)
  change <- function(statement) {
    expect_identical(DBI::dbExecute(con, paste("UPDATE sweep_candidates SET", statement)), 1)
    expect_error(ledgr::ledgr_sweep_open(snapshot, "incomplete-evidence"),
                 class = "ledgr_sweep_invalid_completion")
  }
  # LDG-3448. A numeric rate survived both save and open on a one-pulse prefix.
  change("annualized_return = 0")
  change("annualized_return = NULL, volatility = '-Infinity'::DOUBLE")
  change("volatility = NULL, sharpe_ratio = 'NaN'::DOUBLE")
  DBI::dbExecute(con, "UPDATE sweep_candidates SET sharpe_ratio = NULL")
  change("completion_status = 'DONE'")
  change("completion_status = 'INCOMPLETE', completion_evidence_available = FALSE")
  change("completion_evidence_available = TRUE, affected_instrument_ids = [NULL]::VARCHAR[]")
  stale <- c(annualized_return = 0, volatility = -Inf, sharpe_ratio = NaN)
  for (field in names(stale)) {
    bad <- sweep
    bad[[field]] <- stale[[field]]
    expect_error(ledgr::ledgr_sweep_save(bad, snapshot, sweep_id = field),
      class = "ledgr_sweep_invalid_completion", info = field)
  }
  # Unlike a detached selection, storage needs one unambiguous rate column.
  bad <- sweep
  bad$volatility <- NULL
  expect_error(ledgr::ledgr_sweep_save(bad, snapshot, "missing"), class = "ledgr_sweep_invalid_completion")
  bad <- sweep
  bad$extra <- 999
  names(bad)[names(bad) == "extra"] <- "volatility"
  expect_error(ledgr::ledgr_sweep_save(bad, snapshot, "duplicate"), class = "ledgr_sweep_invalid_completion")
  expect_identical(ledgr::ledgr_sweep_list(snapshot)$sweep_id, "incomplete-evidence")
})

test_that("incomplete terminal evidence reopens and repeats unchanged without replay", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    features = list(ledgr::ledgr_ind_sma(2)),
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
  features <- DBI::dbReadTable(con, "run_features")
  expect_identical(features$feature_id, "sma_2")
  no_work <- function(...) stop("terminal replay or rewrite")
  testthat::with_mocked_bindings({
    repeat_bt <- ledgr::ledgr_run(exp, run_id = "prefix")
    on.exit(close(repeat_bt), add = TRUE)
    opened <- ledgr::ledgr_run_open(snapshot, "prefix")
    on.exit(close(opened), add = TRUE)
    expect_identical(ledgr::ledgr_results(opened, "equity")$equity, c(120, 120))
  }, ledgr_fold_envelope = no_work, ledgr_run_restart_nonterminal = no_work,
    ledgr_history_compute_feature_series = no_work, ledgr_run_equity_prefix_commit = no_work, .package = "ledgr")
  expect_identical(DBI::dbReadTable(con, "run_features"), features)
  expect_identical(DBI::dbReadTable(con, "run_completion"), completion)
  expect_identical(DBI::dbReadTable(con, "equity_curve"), equity)
  for (sql in c("DELETE FROM equity_curve WHERE ts_utc = (SELECT MIN(ts_utc) FROM equity_curve)",
    "UPDATE run_completion SET achieved_end_utc = intended_end_utc",
    "DELETE FROM run_diagnostics WHERE outcome = 'stopped'",
    "DELETE FROM run_completion")) {
    DBI::dbExecute(con, sql)
    if (sql == "DELETE FROM run_completion") {
      missing <- summary(bt, what = "completion")
      expect_false(missing$completion_evidence_available)
      expect_identical(missing$insufficient_cash_count, NA_integer_)
      expect_identical(capture.output(print(missing)),
        c("prefix | INCOMPLETE", "", "Completion evidence unavailable.",
          "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
    }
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

test_that("interruptions before a stopping pulse and at the final pulse restart to clean completion", {
  for (stopping in c(FALSE, TRUE)) local({
    snapshot <- availability_snapshot(list(AAA = if (stopping) c(10, 10, NA, NA) else rep(10, 4), CLOCK = rep(1, 4)))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      if (!is.null(findRestart("ledgr.test.completion_interrupt")) &&
        ctx$ts_utc == if (params$stopping) "2020-01-02T16:00:00Z" else "2020-01-04T16:00:00Z") rlang::interrupt()
      ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    clean <- ledgr::ledgr_run(exp, params = list(stopping = stopping), run_id = "clean")
    on.exit(close(clean), add = TRUE)
    withRestarts({
      got <- tryCatch(ledgr::ledgr_run(exp, params = list(stopping = stopping), run_id = "restarted"), interrupt = identity)
      expect_s3_class(got, "interrupt")
    }, ledgr.test.completion_interrupt = identity)
    expect_identical(ledgr::ledgr_run_info(snapshot, "restarted")$status, "FAILED")
    restarted <- ledgr::ledgr_run(exp, params = list(stopping = stopping), run_id = "restarted")
    on.exit(close(restarted), add = TRUE)
    expected <- if (stopping) "INCOMPLETE" else "DONE"
    expect_identical(summary(restarted, what = "completion")$completion_status, expected)
    strip_ids <- function(x) as.data.frame(x)[setdiff(names(x), c("event_id", "run_id"))]
    for (table in c("ledger", "equity", "diagnostics")) {
      expect_identical(strip_ids(ledgr::ledgr_results(restarted, table)), strip_ids(ledgr::ledgr_results(clean, table)))
    }
    con <- disposable_connection(snapshot$db_path)
    completion <- DBI::dbGetQuery(con, "SELECT * EXCLUDE(run_id) FROM run_completion ORDER BY run_id")
    expect_identical(completion[1L, , drop = FALSE], `rownames<-`(completion[2L, , drop = FALSE], NULL))
    expect_identical(ledgr::ledgr_results(restarted, "equity")$equity, rep(120, if (stopping) 2 else 4))
  })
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

test_that("returning terminal or committed runs skips the preparation version check", {
  skip_if_not_installed("TTR")
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  feature <- ledgr::ledgr_ind_ttr("SMA", "close", n = 2L)
  experiment <- function(horizon) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      features = list(feature), opening = ledgr::ledgr_opening(100,
        positions = c(AAA = 2), cost_basis = c(AAA = 8)),
      cost_model = ledgr::ledgr_cost_zero(),
      valuation_policy = ledgr::ledgr_valuation_stale(horizon, exhausted = "refuse"))
  }
  done <- experiment(4L)
  incomplete <- experiment(1L)
  for (id in c("done", "recover")) close(ledgr::ledgr_run(done, run_id = id))
  close(ledgr::ledgr_run(incomplete, run_id = "incomplete"))
  status <- function(id) ledgr::ledgr_run_info(snapshot, id)$status
  expect_identical(status("done"), "DONE")
  expect_identical(status("incomplete"), "INCOMPLETE")
  con <- disposable_connection(snapshot$db_path)
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED' WHERE run_id = 'recover'")
  expect_identical(status("recover"), "FAILED")

  version <- utils::packageVersion
  testthat::with_mocked_bindings({
    close(ledgr::ledgr_run(done, run_id = "done"))
    close(ledgr::ledgr_run(done, run_id = "recover"))
    close(ledgr::ledgr_run(incomplete, run_id = "incomplete"))
    expect_error(ledgr::ledgr_run(done, run_id = "fresh"),
                 class = "ledgr_indicator_provider_version_mismatch")
  }, packageVersion = function(pkg, ...) {
    if (identical(pkg, "TTR")) return(package_version("999.0.0"))
    version(pkg, ...)
  }, .package = "utils")
  expect_identical(status("done"), "DONE")
  expect_identical(status("recover"), "DONE")
  expect_identical(status("incomplete"), "INCOMPLETE")
  expect_identical(status("fresh"), "FAILED")
})

test_that("a stopped intraday rotation reopens on the sealed bar axis without repairing a damaged prefix", {
  # The second decision attempts a fully funded rotation. It stops in P3
  # on the opening-cash reconciliation, after the second valuation.
  bars <- constant_bars(list(A = rep(50.01, 3), B = rep(150.01, 3)))
  times <- as.POSIXct("2020-01-02 10:00:00", tz = "UTC") + c(0, 900, 2700)
  bars$ts_utc <- rep(times, 2)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-02T10:00:00Z") ctx$hold() else c(A = 0, B = 1000000)
  }, opening = ledgr::ledgr_opening(99999949.99, positions = c(A = 1000001), cost_basis = c(A = 50.01)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "rotate")
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$stop_reason, "affordability_reconciliation_failed")
  expect_match(grep("^  Time ", capture.output(print(completion)), value = TRUE), "not recorded$")
  expect_identical(ledgr:::ledgr_result_stop_block(completion, 120L),
    c("", "Recorded cash differed from the expected balance by more than allowed (affordability_reconciliation_failed).", "Time not recorded."))
  expect_identical(completion$achieved_end_utc, times[2])
  expect_identical(ledgr::ledgr_results(bt, "equity")$ts_utc, times[1:2])
  opened <- ledgr::ledgr_run_open(snapshot, "rotate")
  on.exit(close(opened), add = TRUE)
  expect_identical(summary(opened, what = "completion"), completion)
  for (what in c("equity", "ledger", "diagnostics")) {
    expect_identical(ledgr::ledgr_results(opened, what), ledgr::ledgr_results(bt, what))
  }
  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(con, "UPDATE equity_curve SET ts_utc = ts_utc + INTERVAL 1 SECOND WHERE ts_utc = ?", params = list(times[1]))
  before <- DBI::dbReadTable(con, "equity_curve")
  expect_error(ledgr::ledgr_run_open(snapshot, "rotate"), class = "ledgr_run_terminal_evidence_invalid")
  expect_identical(DBI::dbReadTable(con, "equity_curve"), before)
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
  completion <- summary(bt, what = "completion")
  requested <- c(completion$requested_start_utc, completion$requested_end_utc)
  expect_false(anyNA(requested))
  expect_false(ledgr:::ledgr_ts_utc_all_midnight(requested))
  expect_true(all(is.na(c(completion$achieved_start_utc, completion$achieved_end_utc))))
  expect_identical(completion$last_fully_valued_ts_utc, completion$achieved_end_utc)
  expect_identical(completion$last_executed_ts_utc, completion$achieved_end_utc)
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(bt)))
      expect_identical(display, list(value = bt, visible = FALSE))
      expect_identical(shown[[1L]], paste(bt$run_id, "| INCOMPLETE"))
      expect_length(grep("INCOMPLETE", shown, fixed = TRUE), 1L)
      expect_identical(grep("^No portfolio valuation was possible[.]$", shown, value = TRUE),
        "No portfolio valuation was possible.")
      expect_length(grep("^Valued ", shown), 0L)
      expect_match(gsub(" +", " ", paste(trimws(shown), collapse = " ")),
        paste("Requested", paste(format(requested, "%Y-%m-%d %H:%M:%S", tz = "UTC"), collapse = " to "), "UTC"),
        fixed = TRUE)
      expect_length(grep('^Use summary[(]bt, what = "completion"[)]', shown), 1L)
      s <- summary(bt)
      summary_lines <- capture.output(display <- withVisible(print(s)))
      expect_identical(display, list(value = s, visible = FALSE))
      focused <- capture.output(print(completion))
      expect_identical(focused, ws136_display(paste0("first-pulse-completion-", width)))
      expect_identical(summary_lines, ws136_display(paste0("first-pulse-summary-", width)))
      for (lines in list(shown, summary_lines, focused)) {
        expect_identical(grep("^No portfolio valuation was possible[.]$", lines, value = TRUE),
          "No portfolio valuation was possible.")
        expect_length(grep("^Valued ", lines), 0L)
        expect_false("Performance through last valuation" %in% lines)
        requested_text <- paste(trimws(lines), collapse = " ")
        for (endpoint in format(requested, "%Y-%m-%d %H:%M:%S", tz = "UTC")) {
          expect_match(requested_text, endpoint, fixed = TRUE)
        }
      }
    })
  }
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_setequal(attr(metrics, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  expect_true(all(is.na(unlist(metrics[c("annualized_return", "volatility", "sharpe_ratio")]))))
  # LDG-3448. A stop before the first valuation must not synthesize rates.
  sweep <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1))
  expect_identical(sweep$status, "INCOMPLETE")
  expect_true(is.na(sweep$achieved_end_utc))
  for (rate in c("annualized_return", "volatility", "sharpe_ratio")) {
    expect_identical(sweep[[rate]], NA_real_, label = rate)
  }
  opened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(opened), add = TRUE)
  expect_identical(nrow(ledgr::ledgr_results(opened, "equity")), 0L)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(snapshot))
  expect_identical(state$positions, data.frame(instrument_id = c("AAA", "CLOCK"), qty = c(2, 0)))
  empty <- data.frame(ts_utc = character(), cash = numeric(), positions_value = numeric(),
    equity = numeric(), realized_pnl = numeric(), unrealized_pnl = numeric())
  expect_identical(state$equity_curve, empty)
  expect_identical(state$cash, empty[c("ts_utc", "cash")])
  expect_identical(state$pnl, empty[c("ts_utc", "realized_pnl", "unrealized_pnl")])
  expect_identical(ledgr::ledgr_results(bt, "equity"), equity)
})

test_that("missing completion retains the valuation stop from existing mark evidence", {
  snapshot <- availability_snapshot(list(AAA = c(10, 10, NA_real_, 10), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  DBI::dbExecute(ledgr:::get_connection(snapshot), "DELETE FROM run_completion")
  expect_length(summary(bt)$withheld, 0L)
  for (object in list(bt, summary(bt))) {
    shown <- capture.output(print(object))
    expect_true("Completion evidence unavailable." %in% shown)
    expect_true("Valuation stopped on 2020-01-03 16:00:00." %in% shown)
    expect_true("No permissible price for AAA (valuation_horizon_exhausted)." %in% shown)
  }
})
