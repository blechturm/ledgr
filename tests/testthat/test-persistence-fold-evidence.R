# contracts.md#contract-persistence-fold-evidence
# Independent reference: opening two shares at 8, liquidation at 10 gives
# cash 120 and realized P&L 4. No attempt may contribute two openings.

# Early-exit regression, Cut 10 LDG-2975: preparation interrupts used to leave
# a nonterminal row behind rather than record FAILED and rethrow.
test_that("preparation errors and interrupts persist FAILED and reach the caller", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  feature <- ledgr::ledgr_indicator("early", requires_bars = 1L, fn = function(window) {
    if (isTRUE(getOption("ledgr.test.preparation_interrupt"))) rlang::interrupt()
    stop("preparation failed")
  })
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), features = list(feature),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  con <- disposable_connection(snapshot$db_path)
  for (interrupt in c(FALSE, TRUE)) {
    got <- withr::with_options(list(ledgr.test.preparation_interrupt = interrupt),
      tryCatch(ledgr::ledgr_run(exp, run_id = "early"), error = identity, interrupt = identity))
    expect_s3_class(got, if (interrupt) "interrupt" else "error")
    row <- DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs WHERE run_id = 'early'")
    expect_identical(row$status, "FAILED")
    expect_match(row$error_msg, if (interrupt) "Run interrupted before completion." else "preparation failed", fixed = TRUE)
  }
})

test_that("risk-changed decisions keep physical targets and corrupt coverage never implies hold", {
  snapshot <- persistence_session_snapshot(list(AAA = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 20),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_max_weight(0.1))
  bt <- ledgr::ledgr_run(exp, run_id = "risk-trace")
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  physical <- DBI::dbGetQuery(con, "SELECT target, target_before_risk, target_after_risk, quantity, position_before, position_after FROM run_diagnostics WHERE stage = 'decision' ORDER BY diagnostic_seq")
  expect_identical(physical$target, rep(20, 4))
  expect_identical(physical$target_before_risk, rep(20, 4))
  expect_identical(physical$target_after_risk, rep(1, 4))
  expect_identical(physical$quantity, c(0, 1, 1, 1))
  expect_identical(physical$position_before, c(0, 1, 1, 1))
  expect_identical(physical$position_after, c(0, 1, 1, 1))
  # Erasing a physical decision must refuse rather than manufacture a hold.
  DBI::dbExecute(con, "DELETE FROM run_diagnostics WHERE diagnostic_seq = (SELECT MIN(diagnostic_seq) FROM run_diagnostics WHERE stage = 'decision')")
  expect_error(ledgr::ledgr_results(bt, "diagnostics"), class = "ledgr_diagnostic_corrupt")
})

test_that("only exact fresh unrestricted marks qualify for implicit clean evidence", {
  clean <- list(mark = 10, source = "current_close", age = 0L, reason = "decision_recorded", reasons = "decision_recorded")
  expect_true(ledgr:::ledgr_marks_clean(clean, 10, "AAA", character()))
  for (change in list(list(age = 1L), list(age = 1e-12), list(age = NA_integer_), list(mark = NA_real_),
    list(source = "frozen_close"), list(reason = "sizing_unavailable"))) {
    expect_false(ledgr:::ledgr_marks_clean(utils::modifyList(clean, change), 10, "AAA", character()))
  }
  expect_false(ledgr:::ledgr_marks_clean(clean, 10, "AAA", "AAA"))
})

# Archived LTB-0558 / LTB-0560: sequence and ordinal evidence has independent
# run-axis and membership authorities, even when both stored fields are changed.
test_that("fixed and membership diagnostic decoders refuse damaged sequence, order and fill associations", {
  members <- data.frame(effective_from = ledgr::ledgr_utc("2019-12-31T16:00:00Z"),
    knowledge_time = ledgr::ledgr_utc("2019-12-31T15:00:00Z"))
  members$members <- list("BBB")
  snapshot <- persistence_session_snapshot(list(AAA = rep(10, 3), BBB = rep(10, 3)),
    extra_facts = list(ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  for (dynamic in c(FALSE, TRUE)) {
    id <- if (dynamic) "dynamic-order" else "fixed-order"
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      targets <- ctx$hold()
      targets[ctx$buyable] <- 1
      targets
    }, universe = if (dynamic) ledgr::ledgr_universe_members("u") else c("AAA", "BBB"),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = id)
    on.exit(close(bt), add = TRUE)
    rows <- DBI::dbGetQuery(con, "SELECT * FROM run_diagnostic_implicit WHERE run_id = ? ORDER BY decision_seq",
      params = list(id))
    pulse <- rows[rows$ts_utc == min(rows$ts_utc), ]
    expect_identical(pulse$instrument_id, if (dynamic) c("BBB", "AAA") else c("AAA", "BBB"))
    # Axis size two: order = (context rank - 1) * 2 + immutable axis rank.
    expect_equal(as.numeric(pulse$decision_order), if (dynamic) c(2, 3) else c(1, 4), tolerance = 0)
    expect_no_error(ledgr:::ledgr_diagnostic_decode(con, id))
    for (damage in c("missing", "sequence", "axis", "context_and_sequence", "association")) {
      if (damage == "missing") {
        DBI::dbExecute(con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ? AND decision_seq = ?",
          params = list(id, pulse$decision_seq[[1L]]))
      } else if (damage == "association") {
        DBI::dbExecute(con, "UPDATE run_diagnostic_implicit SET fill_price = fill_price + 1 WHERE run_id = ? AND event_seq IS NOT NULL",
          params = list(id))
      } else {
        altered <- pulse
        if (damage %in% c("sequence", "context_and_sequence")) altered$decision_seq <- rev(pulse$decision_seq)
        if (damage == "axis") altered$decision_order[[1L]] <- if (dynamic) 1 else 2
        if (damage == "context_and_sequence") altered$decision_order <- if (dynamic) c(4, 1) else c(3, 2)
        DBI::dbExecute(con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ? AND ts_utc = ?",
          params = list(id, pulse$ts_utc[[1L]]))
        DBI::dbAppendTable(con, "run_diagnostic_implicit", altered)
      }
      cause <- switch(damage, missing = "coverage", sequence = "sequence evidence",
        association = "association evidence", "decision-order evidence")
      expect_error(ledgr:::ledgr_diagnostic_decode(con, id), paste0(cause, " is corrupt for run `", id, "`"),
        fixed = TRUE, class = "ledgr_diagnostic_corrupt")
      DBI::dbExecute(con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ?", params = list(id))
      DBI::dbAppendTable(con, "run_diagnostic_implicit", rows)
      expect_no_error(ledgr:::ledgr_diagnostic_decode(con, id))
    }
    # The physical primary key separately refuses duplicate sequence evidence.
    expect_error(DBI::dbAppendTable(con, "run_diagnostic_implicit", pulse[1L, ]), class = "duckdb_error")
    close(bt)
  }
})

test_that("transfer errors and interrupts roll back the attempt and a retry posts the opening once", {
  snapshot <- persistence_session_snapshot(list(AAA = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero())
  con <- disposable_connection(snapshot$db_path)
  append <- ledgr:::ledgr_store_append
  for (interrupt in c(FALSE, TRUE)) {
    id <- if (interrupt) "transfer-interrupt" else "transfer-error"
    reached <- FALSE
    testthat::with_mocked_bindings({
      got <- tryCatch(ledgr::ledgr_run(exp, run_id = id), error = identity, interrupt = identity)
      expect_s3_class(got, if (interrupt) "interrupt" else "simpleError")
    }, ledgr_store_append = function(con, table, value, ...) {
      # Fail after a real transfer, so the transaction must undo those rows.
      out <- append(con, table, value, ...)
      if (identical(table, "ledger_events") && any(value$event_type == "FILL")) {
        reached <<- TRUE
        if (interrupt) rlang::interrupt() else stop("transfer failed")
      }
      out
    }, .package = "ledgr")
    expect_true(reached)
    row <- DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs WHERE run_id = ?", params = list(id))
    expect_identical(row$status, "FAILED")
    expect_identical(row$error_msg, if (interrupt) "Run interrupted before completion." else "transfer failed")
    expect_equal(DBI::dbGetQuery(con,
      "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ? AND event_type = 'FILL'", params = list(id))$n, 0)
    expect_equal(DBI::dbGetQuery(con,
      "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?", params = list(id))$n, 0)
    bt <- ledgr::ledgr_run(exp, run_id = id)
    on.exit(close(bt), add = TRUE)
    fills <- ledgr::ledgr_results(bt, "fills")
    expect_identical(fills$qty, 2)
    expect_identical(fills$price, 10)
    expect_identical(fills$realized_pnl, 4)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    expect_identical(sum(ledger$source %in% "opening_position"), 1L)
    equity <- DBI::dbGetQuery(con, "SELECT cash, positions_value, realized_pnl FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
      params = list(id))
    expect_identical(equity$cash, c(100, 120, 120, 120))
    expect_identical(equity$positions_value, c(20, 0, 0, 0))
    expect_identical(equity$realized_pnl, c(0, 4, 4, 4))
    close(bt)
  }
})
