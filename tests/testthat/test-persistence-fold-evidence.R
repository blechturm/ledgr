# contracts.md#contract-persistence-fold-evidence
# contracts.md#contract-context-pulse-data (carried anchors on restart)
# Independent reference: opening two shares at 8, liquidation at 10 gives
# cash 120 and realized P&L 4. No attempt may contribute two openings.

# LDG-2993: restarted composition uses the same entitlement boundary as
# the fold, including the stop pulse even when it values no equity row.
test_that("restarted acquisition and spin-off composition bind only the processed run", {
  exercise <- function(subtype, stop_day) {
    axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
    at <- axis[[1L]] + 86400 * c(0, 2, -1, 4, 5)
    actions <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(
      subtype = subtype, parent_instrument_id = c("AAA", "BBB", "BEFORE", "AFTER", "OUTSIDE"),
      entitlement_time = at, effective_time = at, knowledge_time = axis[[1L]] - 86400 * 2,
      complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 30,
      gross_cash_validated = TRUE, recipient_instrument_id = "RECIPIENT",
      recipient_quantity_per_parent_unit = 0.5, recipient_identity_validated = TRUE,
      recipient_quantity_validated = TRUE))
    stop_prices <- rep(1, 5)
    if (stop_day <= 5) stop_prices[stop_day:5] <- NA_real_
    snapshot <- availability_snapshot(list(AAA = rep(10, 5), BBB = rep(10, 5), BEFORE = rep(10, 5),
      AFTER = rep(10, 5), OUTSIDE = rep(10, 5), RECIPIENT = rep(20, 5), STOP = stop_prices,
      CLOCK = rep(1, 5)), families = list(actions),
      venue_id = "V", knowledge_time = NULL)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      if (!is.null(findRestart("ledgr.test.entitlement_failure")) && ctx$ts_utc == "2020-01-03T16:00:00Z") stop("entitlement restart")
      target <- ctx$hold()
      if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["BBB"]] <- 5
      target
    }, opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 2, BEFORE = 2, AFTER = 2, OUTSIDE = 2, STOP = 1),
      cost_basis = c(AAA = 8, BBB = 8, BEFORE = 8, AFTER = 8, OUTSIDE = 8, STOP = 1)),
      cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
      corporate_action_policy = ledgr::ledgr_corporate_actions_research())
    if (stop_day > 1) {
      withRestarts(
        expect_error(ledgr::ledgr_run(exp, run_id = "entitlement-restart"), "entitlement restart", fixed = TRUE), ledgr.test.entitlement_failure = identity)
      expect_identical(ledgr::ledgr_run_info(snapshot, "entitlement-restart")$status, "FAILED")
    }
    bt <- ledgr::ledgr_run(exp, run_id = "entitlement-restart")
    on.exit(close(bt), add = TRUE)
    report <- ledgr::ledgr_corporate_action_summary(bt)$omitted_value
    parents <- if (stop_day == 1) "AAA" else if (stop_day == 4) c("AAA", "BBB") else c("AAA", "BBB", "AFTER")
    expected_ids <- actions$rows$fact_id[match(parents, actions$rows$parent_instrument_id)]
    expect_setequal(report$source_fact_id, expected_ids)
    report <- report[match(expected_ids, report$source_fact_id), ]
    # BBB's three-share fill at the entitlement open is excluded; both
    # reports bind the two opening shares, and AAA binds on pulse one.
    expect_identical(report$entitled_parent_quantity, rep(2, length(parents)))
    expect_identical(report$modeled_cash_credited, if (subtype == "cash_acquisition") {
      if (stop_day == 1) 20 else if (stop_day == 4) c(20, 50) else c(20, 50, 20)
    } else {
      rep(0, length(parents))
    })
    expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, if (stop_day <= 5) "INCOMPLETE" else "DONE")
    expect_equal(nrow(ledgr::ledgr_results(bt, "equity")), if (stop_day <= 5) stop_day - 1 else 5)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    expect_identical(sum(ledger$source %in% "opening_position"), 6L)
    excluded <- if (stop_day <= 5) c("BEFORE", "AFTER", "OUTSIDE") else c("BEFORE", "OUTSIDE")
    expect_false(any(ledger$source_fact_id %in% actions$rows$fact_id[actions$rows$parent_instrument_id %in% excluded]))
    if (stop_day > 1) {
      fills <- ledgr::ledgr_results(bt, "fills")
      expect_identical(fills$instrument_id, "BBB")
      expect_identical(fills$qty, 3)
      expect_identical(fills$ts_utc, as.POSIXct("2020-01-03 09:30:00", tz = "UTC"))
    }
  }
  for (subtype in c("cash_acquisition", "spin_off")) {
    for (stop_day in c(1, 4, 6)) exercise(subtype, stop_day)
  }
})

# LCL-0280: exceptions keep the stage of the producer that failed.
test_that("context construction failures are valuation and state application failures are accounting", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 3)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    list(targets = ctx$hold(), state_update = list(step = 1L))
  }, portfolio_state = list(step = 0L), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run(exp, run_id = "context-stage"), "context construction failed", fixed = TRUE)
  }, ledgr_pulse_context_build = function(...) stop("context construction failed"), .package = "ledgr")
  apply <- ledgr:::ledgr_strategy_state_apply_values
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run(exp, run_id = "state-stage"), "state application failed", fixed = TRUE)
  }, ledgr_strategy_state_apply_values = function(previous, update, ...) {
    if (identical(update$step, 1L)) stop("state application failed")
    apply(previous, update, ...)
  }, .package = "ledgr")
  con <- ledgr:::get_connection(snapshot)
  d <- DBI::dbGetQuery(con, "SELECT run_id, stage, outcome, reason_code FROM run_diagnostics ORDER BY run_id")
  expect_identical(d$run_id, c("context-stage", "state-stage"))
  expect_identical(d$stage, c("valuation", "accounting"))
  expect_identical(d$outcome, rep("error", 2))
  expect_identical(d$reason_code, rep("fold_exception", 2))
  expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs ORDER BY run_id")$status, rep("FAILED", 2))
})

# LCL-0171: terminal resolution must not escape the fold transaction when
# its append raises; this is distinct from a later FILL transfer failure.
test_that("a failure before terminal append preserves the error and commits no terminal effects", {
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 14)),
    families = list(availability_terminal("AAA", 2L)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero())
  got <- testthat::with_mocked_bindings({
    tryCatch(ledgr::ledgr_run(exp, run_id = "terminal-append"), error = identity)
  }, ledgr_disposition_post = function(...) stop("terminal append failed"), .package = "ledgr")
  expect_s3_class(got, "simpleError")
  expect_identical(conditionMessage(got), "terminal append failed")
  con <- ledgr:::get_connection(snapshot)
  row <- DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs WHERE run_id = 'terminal-append'")
  expect_identical(row$status, "FAILED")
  expect_identical(row$error_msg, "terminal append failed")
  ledger <- DBI::dbGetQuery(con, "SELECT event_type, source, cash_delta, position_delta FROM ledger_events WHERE run_id = 'terminal-append' ORDER BY event_seq")
  expect_identical(ledger$event_type, "CASHFLOW")
  expect_identical(ledger$source, "opening_position")
  expect_identical(ledger$cash_delta, 0)
  expect_identical(ledger$position_delta, 2)
  for (table in c("equity_curve", "run_completion")) {
    expect_equal(DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n FROM ", table,
      " WHERE run_id = 'terminal-append'"))$n, 0)
  }
  state <- ledgr:::ledgr_state_asof(con, "terminal-append", 100,
    as.POSIXct("2020-01-03 16:00:00", tz = "UTC"), instrument_ids = "AAA")
  expect_identical(state$cash, 100)
  expect_identical(unname(state$positions), 2)
  expect_identical(ledgr:::ledgr_lot_book_live_count(state$lot_state, 1L), 1L)
})

# LTB-1159: a fresh attempt retains the declared carried anchors, while
# ordinary openings obtain anchors only from the new attempt's fills.
test_that("durable restarts preserve carried entry and exit anchors and absolute bar ages", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 11:16)),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (carried in c(FALSE, TRUE)) {
    seen <- new.env(parent = emptyenv())
    seen$rows <- list()
    withCallingHandlers({
      strategy <- function(ctx, params) {
        if (!is.null(findRestart("ledgr.test.anchor_failure")) && ctx$ts_utc == "2020-01-04T00:00:00Z") stop("anchor restart")
        signalCondition(structure(list(key = ctx$ts_utc, value = list(entry = as.numeric(ctx$entry_at), exit = as.numeric(ctx$exit_at),
          age_entry = as.numeric(ctx$bars_since_entry), age_exit = as.numeric(ctx$bars_since_exit),
          price = unname(ctx$entry_price))),
          class = c("anchor_observed", "condition")))
        day <- as.integer(substr(ctx$ts_utc, 9L, 10L))
        c(AAA = c(3, 1, 0, 1, 1, 1)[[day]])
      }
      opening <- if (carried) ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)) else
        ledgr::ledgr_opening(cash = 100)
      if (carried) opening$carried <- list(lots = NULL, pending = NULL, frozen = character(),
        position_facts = list(instrument_id = "AAA", entry_at = "2020-01-01T00:00:00Z", exit_at = "2020-01-01T00:00:00Z"))
      exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr::ledgr_cost_zero())
      id <- paste0("anchors-", carried)
      withRestarts(
        expect_error(ledgr::ledgr_run(exp, run_id = id), "anchor restart", fixed = TRUE), ledgr.test.anchor_failure = identity)
      seen$rows <- list()
      bt <- ledgr::ledgr_run(exp, run_id = id)
      on.exit(close(bt), add = TRUE)
      field <- function(name) unname(vapply(seen$rows, `[[`, numeric(1), name))
      at <- as.numeric(as.POSIXct("2020-01-01", tz = "UTC")) + 86400 * 0:5
      expect_identical(field("entry"), if (carried) at[c(1, 1, 1, NA, 5, 5)] else at[c(NA, 2, 2, NA, 5, 5)])
      expect_identical(field("exit"), if (carried) at[c(1, 1, 1, 4, 4, 4)] else at[c(NA, NA, NA, 4, 4, 4)])
      expect_identical(field("age_entry"), if (carried) c(0, 1, 2, NA, 0, 1) else c(NA, 0, 1, NA, 0, 1))
      expect_identical(field("age_exit"), if (carried) c(0, 1, 2, 0, 1, 2) else c(Inf, Inf, Inf, 0, 1, 2))
      expect_identical(field("price"), if (carried) c(10, 32 / 3, 12, NA, 15, 15) else c(NA, 12, 12, NA, 15, 15))
      close(bt)
    }, anchor_observed = function(event) { seen$rows[[event$key]] <- event$value })
  }
})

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
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)),
    venue_id = "V", knowledge_time = NULL)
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
  # Real trace, planted evidence. The current fold leaves the optional
  # recorded set absent. A reader must not replace it with configuration.
  hash <- ledgr:::ledgr_feature_set_hash(character())
  DBI::dbExecute(con, paste("UPDATE run_diagnostics SET feature_set_hash = ?,",
    "feature_fingerprints = []::VARCHAR[] WHERE stage = 'decision'"), params = list(hash))
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  expect_identical(why$feature_identity_source, rep("recorded", 4L))
  expect_identical(why$feature_identity, rep(list(list(feature_set_hash = hash,
    feature_fingerprints = character())), 4L))
  expect_identical(ledgr::ledgr_run_explain(bt, "AAA", why$ts_utc[2L]), why[2L, ])
  DBI::dbExecute(con, "UPDATE run_diagnostics SET feature_fingerprints = NULL WHERE stage = 'decision'")
  expect_identical(ledgr::ledgr_run_explain(bt, "AAA")$feature_identity, rep(list(list(feature_set_hash = hash)), 4L))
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

test_that("no-fill rows retain strategy and risk targets and the actual pulse-start holding", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA), CLOCK = rep(1, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    target[["AAA"]] <- 20
    target
  }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_max_weight(0.1))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  no_fill <- d[d$stage == "execution" & d$outcome == "no_fill", ]
  expect_identical(no_fill$instrument_id, rep("AAA", 3))
  expect_identical(no_fill$reason_code, c("execution_bar_missing", "execution_bar_missing", "final_pulse_no_execution"))
  expect_identical(no_fill$target_before_risk, rep(20, 3))
  # Opening equity 120 and a 10% cap at mark 10 permit 1.2 shares.
  expect_identical(no_fill$target_after_risk, rep(1.2, 3))
  expect_identical(no_fill$target, rep(1.2, 3))
  for (field in c("quantity", "position_before", "position_after")) expect_identical(no_fill[[field]], rep(2, 3))
  expect_identical(no_fill$price, rep(NA_real_, 3))
  expect_identical(no_fill$execution_ts_utc[[3L]], as.POSIXct(NA, tz = "UTC"))
  why <- ledgr::ledgr_run_explain(bt, "AAA")
  expect_identical(why$execution_outcome, no_fill$outcome)
  expect_identical(why$execution_reason, no_fill$reason_code)
  expect_identical(why$execution_ts_utc, no_fill$execution_ts_utc)
  opened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(opened), add = TRUE)
  expect_identical(ledgr::ledgr_results(opened, "diagnostics"), d)
})

test_that("empty CREATED and RUNNING attempts restart from pulse one and post their opening once", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero())
  clean <- ledgr::ledgr_run(exp, run_id = "clean-opening")
  on.exit(close(clean), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  for (status in c("CREATED", "RUNNING")) {
    ledgr:::ledgr_run_registration(con, cfg = clean$config, run_id = status, seed = NULL,
      snapshot_id = snapshot$snapshot_id, metric_context = ledgr::ledgr_metric_context())
    DBI::dbExecute(con, "UPDATE runs SET status = ? WHERE run_id = ?", params = list(status, status))
    expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?", params = list(status))$n, 0)
    bt <- ledgr::ledgr_run(exp, run_id = status)
    on.exit(close(bt), add = TRUE)
    expect_identical(ledgr::ledgr_run_info(snapshot, status)$status, "DONE")
    events <- ledgr::ledgr_results(bt, "ledger")
    expect_identical(events$source, c("opening_position", NA_character_))
    expect_identical(events$position_delta, c(2, -2))
    expect_identical(ledgr::ledgr_results(bt, "equity")$cash, c(100, 120, 120))
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 3))
    close(bt)
  }
})

# Archived LTB-0558 / LTB-0560: sequence and ordinal evidence has independent
# run-axis and membership authorities, even when both stored fields are changed.
test_that("fixed and membership diagnostic decoders refuse damaged sequence, order and fill associations", {
  members <- data.frame(effective_from = ledgr::ledgr_utc("2019-12-31T16:00:00Z"),
    knowledge_time = ledgr::ledgr_utc("2019-12-31T15:00:00Z"))
  members$members <- list("BBB")
  snapshot <- availability_snapshot(list(AAA = rep(10, 3), BBB = rep(10, 3)),
    families = list(ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)),
    venue_id = "V", knowledge_time = NULL)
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
    logical <- ledgr:::ledgr_diagnostic_decode(con, id)
    first <- logical[logical$stage == "decision" & nzchar(logical$instrument_id) &
      logical$ts_utc == min(logical$ts_utc), ]
    expect_identical(first$instrument_id, if (dynamic) c("BBB", "AAA") else c("AAA", "BBB"))
    rows <- DBI::dbGetQuery(con, "SELECT * FROM run_diagnostic_implicit WHERE run_id = ? ORDER BY decision_seq",
      params = list(id))
    # The first pulse stores BBB's clean fill; AAA's clean hold is not a row
    # (codec rule 3), so the damages below move to the fill's row.
    pulse <- rows[rows$ts_utc == min(rows$ts_utc), ]
    expect_identical(pulse$instrument_id, "BBB")
    # Axis size two: order = (context rank - 1) * 2 + immutable axis rank.
    expect_equal(as.numeric(pulse$decision_order), if (dynamic) 2 else 4, tolerance = 0)
    # LDG-3370: a cached, filtered AAA hold must still notice a bad BBB pair.
    at <- min(first$ts_utc)
    expect_identical(ledgr::ledgr_run_explain(bt, "AAA", at)$member, !dynamic)
    DBI::dbExecute(con, "UPDATE run_diagnostic_implicit SET fill_price = 73 WHERE run_id = ? AND instrument_id = 'BBB'",
      params = list(id))
    expect_error(ledgr::ledgr_run_explain(bt, "AAA", at), class = "ledgr_diagnostic_corrupt")
    DBI::dbExecute(con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ?", params = list(id))
    DBI::dbAppendTable(con, "run_diagnostic_implicit", rows)
    hold_seq <- first$diagnostic_seq[first$instrument_id == "AAA"]
    for (damage in c("missing", "sequence", "axis", "context_and_sequence", "association")) {
      if (damage == "missing") {
        DBI::dbExecute(con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ? AND decision_seq = ?",
          params = list(id, pulse$decision_seq[[1L]]))
      } else if (damage == "association") {
        DBI::dbExecute(con, "UPDATE run_diagnostic_implicit SET fill_price = fill_price + 1 WHERE run_id = ? AND event_seq IS NOT NULL",
          params = list(id))
      } else {
        altered <- pulse
        if (damage %in% c("sequence", "context_and_sequence")) altered$decision_seq <- hold_seq
        if (damage == "axis") altered$decision_order <- if (dynamic) 1 else 3
        if (damage == "context_and_sequence") altered$decision_order <- if (dynamic) 4 else 2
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
    # Pulse headers and position anchors are evidence too. The run has one
    # opening anchor (AAA) and one fill anchor (BBB, first pulse). Each damage
    # refuses the whole trace and a read of one instrument at the last pulse,
    # away from the damage.
    run <- as.character(DBI::dbQuoteString(con, id))
    first_header <- paste0("run_id = ", run, " AND ts_utc = (SELECT MIN(ts_utc) FROM run_diagnostic_pulses WHERE run_id = ", run, ")")
    anchor <- function(phase) paste0("run_id = ", run, " AND phase = ", phase)
    faults <- list(
      list("coverage", paste("DELETE FROM run_diagnostic_pulses WHERE", first_header)),
      list("coverage", paste("UPDATE run_diagnostic_pulses SET cells = cells + 1 WHERE", first_header)),
      list("header evidence", paste("UPDATE run_diagnostic_pulses SET holds = holds - 1 WHERE", first_header)),
      list("anchor evidence", paste("DELETE FROM run_diagnostic_anchors WHERE", anchor(0))),
      list("anchor evidence", paste0("INSERT INTO run_diagnostic_anchors SELECT run_id, 'AAA', ts_utc, phase, net, 99 ",
        "FROM run_diagnostic_anchors WHERE ", anchor(4))),
      list("anchor evidence", paste("UPDATE run_diagnostic_anchors SET phase = 1 WHERE", anchor(4))),
      list("anchor evidence", paste("UPDATE run_diagnostic_anchors SET event_seq = event_seq + 100 WHERE", anchor(4))),
      list("anchor evidence", paste("UPDATE run_diagnostic_anchors SET net = net + 0.125 WHERE", anchor(4))),
      list("anchor evidence", paste("UPDATE run_diagnostic_anchors SET net = net + 0.125 WHERE", anchor(0))),
      # A bar outside the axis cannot stand in for a held instrument's missing close.
      list("hold evidence", paste0("UPDATE snapshot_bars SET instrument_id = 'ZZZ' WHERE instrument_id = 'AAA' ",
        "AND ts_utc = (SELECT MAX(ts_utc) FROM run_diagnostic_pulses WHERE run_id = ", run, ")")))
    for (fault in faults) {
      DBI::dbBegin(con)
      expect_equal(DBI::dbExecute(con, fault[[2L]]), 1)
      if (fault[[1L]] %in% c("coverage", "header evidence")) {
        expect_error(ledgr:::ledgr_run_assumption_flags_many(con, id),
          "coverage", class = "ledgr_diagnostic_corrupt")
      }
      for (read in list(function() ledgr:::ledgr_diagnostic_decode(con, id),
        function() ledgr:::ledgr_diagnostic_decode(con, id, instrument_id = "BBB", explain_ts_utc = max(logical$ts_utc)))) {
        expect_error(read(), paste0(fault[[1L]], " is corrupt for run `", id, "`"), fixed = TRUE,
          class = "ledgr_diagnostic_corrupt")
      }
      DBI::dbRollback(con)
    }
    expect_no_error(ledgr:::ledgr_diagnostic_decode(con, id))
    # The keys refuse a second header of a pulse and a second anchor of a boundary.
    for (table in c("run_diagnostic_pulses", "run_diagnostic_anchors")) {
      expect_error(DBI::dbExecute(con, paste0("INSERT INTO ", table, " SELECT * FROM ", table, " WHERE run_id = ", run,
        " LIMIT 1")), class = "duckdb_error")
    }
    close(bt)
  }
  # A header carries its own pulse's time. Moved onto the bar of a scheduled
  # skip it would put its holds on a pulse that decided nothing, with every
  # count unchanged: the stored row after its block names the pulse.
  weekly <- availability_snapshot(list(AAA = rep(10, 10)), venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(weekly), add = TRUE)
  weekly_con <- disposable_connection(weekly$db_path)
  held <- ledgr::ledgr_run(ledgr::ledgr_experiment(weekly, function(ctx, params) ctx$hold(),
    schedule = ledgr::ledgr_schedule_week_start(), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero()), run_id = "weekly-hold")
  on.exit(close(held), add = TRUE)
  decided <- DBI::dbGetQuery(weekly_con, "SELECT MIN(ts_utc) AS ts FROM run_diagnostic_pulses")$ts
  DBI::dbBegin(weekly_con)
  expect_equal(DBI::dbExecute(weekly_con, paste("UPDATE run_diagnostic_pulses SET ts_utc = ts_utc + INTERVAL 1 DAY",
    "WHERE ts_utc = (SELECT MIN(ts_utc) FROM run_diagnostic_pulses)")), 1)
  for (read in list(function() ledgr:::ledgr_diagnostic_decode(weekly_con, "weekly-hold"),
    function() ledgr:::ledgr_diagnostic_decode(weekly_con, "weekly-hold", instrument_id = "AAA", explain_ts_utc = decided))) {
    expect_error(read(), "header evidence is corrupt for run `weekly-hold`", fixed = TRUE,
      class = "ledgr_diagnostic_corrupt")
  }
  DBI::dbRollback(weekly_con)
  # A physical row is recorded on its own pulse too: the first row moved
  # before the run and the last row moved past it refuse the whole trace and
  # a read of the decided pulse, away from either row.
  for (moved in c("ts_utc = ts_utc - INTERVAL 1 DAY WHERE diagnostic_seq = 1",
    "ts_utc = ts_utc + INTERVAL 1 DAY WHERE diagnostic_seq = (SELECT MAX(diagnostic_seq) FROM run_diagnostics)")) {
    DBI::dbBegin(weekly_con)
    expect_equal(DBI::dbExecute(weekly_con, paste("UPDATE run_diagnostics SET", moved)), 1)
    for (read in list(function() ledgr:::ledgr_diagnostic_decode(weekly_con, "weekly-hold"),
      function() ledgr:::ledgr_diagnostic_decode(weekly_con, "weekly-hold", instrument_id = "AAA", explain_ts_utc = decided))) {
      expect_error(read(), "sequence evidence is corrupt for run `weekly-hold`", fixed = TRUE,
        class = "ledgr_diagnostic_corrupt")
    }
    DBI::dbRollback(weekly_con)
  }
  expect_no_error(ledgr:::ledgr_diagnostic_decode(weekly_con, "weekly-hold"))
})

test_that("transfer errors and interrupts roll back the attempt and a retry posts the opening once", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)),
    venue_id = "V", knowledge_time = NULL)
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

test_that("a dividend excludes shares bought at the entitlement session open", {
  axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  actions <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "dividend",
    subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = axis[[3L]],
    effective_time = axis[[4L]], knowledge_time = axis[[1L]] - 3600, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 3, gross_cash_validated = TRUE))
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)), families = list(actions))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(AAA = if (ctx$ts_utc >= "2020-01-02") 5 else 2)
  }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  cash <- ledger[ledger$source %in% "corporate_action_cash", ]
  expect_identical(cash$entitled_quantity, 2)
  expect_identical(cash$cash_delta, 6)
  # effective_close posts at the entitlement close (corporate-action-cash).
  expect_identical(cash$ts_utc, axis[[3L]])
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 3)
  expect_identical(ledgr::ledgr_results(bt, "equity")$cash, c(100, 100, 76, 76))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120, 126, 126))
})

test_that("decisions after a fill and a cash acquisition record the holding each change left", {
  # AAA opens with 2, buys 1 at the day-3 open and is acquired at the day-3
  # close; the strategy then holds. As in the pin's s4_acq_fills, the default
  # policy disposes the holding at its permissible mark, 10.
  at <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  acquisition <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "buyout", subtype = "cash_acquisition",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at,
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 12, gross_cash_validated = TRUE, recipient_instrument_id = NA_character_,
    recipient_quantity_per_parent_unit = NA_real_, recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE, source = "test"))
  snapshot <- availability_snapshot(list(AAA = rep(10, 5), BBB = rep(20, 5)), families = list(acquisition))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 3
    target
  }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  decided <- d[d$stage == "decision" & d$instrument_id == "AAA", ]
  decided <- decided[order(decided$diagnostic_seq), ]
  expect_identical(format(decided$ts_utc, "%Y-%m-%d", tz = "UTC"), sprintf("2020-01-%02d", 1:5))
  for (field in c("quantity", "position_before", "position_after")) {
    expect_identical(decided[[field]], c(2, 2, 0, 0, 0), label = field)
  }
  disposed <- ledgr::ledgr_results(bt, "ledger")
  disposed <- disposed[disposed$event_type == "DISPOSITION", ]
  expect_identical(c(disposed$position_delta, disposed$price, disposed$cash_delta), c(-3, 10, 30))
  # Cash 100 - 10 + 3 * 10 = 120 after the acquisition.
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 5L))
})

test_that("a clean fill and clean holds cannot supply a freeze or a stop", {
  s <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  for (mode in c("freeze", "refuse")) {
    exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1, CLOCK = 1),
      opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = mode))
    bt <- ledgr::ledgr_run(exp, run_id = mode)
    d <- ledgr::ledgr_results(bt, "diagnostics")
    stored <- store_rows(bt$db_path, paste("SELECT * FROM run_diagnostics WHERE run_id = ?",
      "AND (outcome = 'stopped' OR mark_source = 'frozen_close') ORDER BY diagnostic_seq"), list(mode))
    expect_equal(store_rows(bt$db_path, "SELECT count(*) n FROM run_diagnostic_implicit WHERE run_id = ?", list(mode))$n, 1)
    expect_gt(store_rows(bt$db_path, "SELECT sum(holds) n FROM run_diagnostic_pulses WHERE run_id = ?", list(mode))$n, 0)
    decoded <- d[d$outcome == "stopped" | d$mark_source == "frozen_close", ]
    common <- setdiff(names(decoded), c("feature_identity", "detail"))
    expect_identical(lapply(stored[common], identity), lapply(decoded[common], identity))
    expect_identical(decoded$feature_identity, vector("list", nrow(decoded)))
    if (mode == "freeze") {
      expect_identical(decoded$detail, list(list(), list()))
    } else {
      expect_identical(decoded$detail, list(list(instrument_id = "AAA", quantity = 1, reference_price = 11,
        source_ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), mark_age = 1L,
        mark_permissible = FALSE, contribution = 11)))
    }
    expect_identical(unique(stored$instrument_id), "AAA")
    expect_identical(unique(stored$ts_utc), as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
    summary <- ledgr::ledgr_valuation_summary(bt)
    if (mode == "freeze") {
      expect_equal(stored$diagnostic_seq, 9:10)
      expect_identical(stored$stage, c("valuation", "decision"))
      expect_identical(stored$outcome, c("frozen", "recorded"))
      expect_identical(stored$mark_source, rep("frozen_close", 2))
      expect_equal(summary$frozen_instrument_sessions, 1)
      expect_equal(summary$max_frozen_equity_weight, 11 / 1011, tolerance = 0)
      for (rows in list(ledgr::ledgr_run_list(s), ledgr::ledgr_run_compare(s))) {
        expect_identical(rows$frozen_instrument_sessions, 1L)
        expect_identical(rows$max_frozen_equity_weight, 11 / 1011)
        expect_identical(rows$frozen_at_end_value, 0)
      }
      expect_equal(summary$frozen_at_end_value, 0)
      local({
        con <- disposable_connection(s$db_path)
        DBI::dbBegin(con)
        DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = ? AND ts_utc = ?",
          params = list(mode, stored$ts_utc[1L]))
        flags <- ledgr:::ledgr_run_assumption_flags_many(con, mode)
        expect_identical(flags$frozen_instrument_sessions, 1L)
        expect_identical(flags$max_frozen_equity_weight, 0)
        expect_identical(flags$frozen_at_end_value, 0)
        DBI::dbRollback(con)
      })
    } else {
      expect_equal(stored$diagnostic_seq, 9)
      expect_identical(stored$outcome, "stopped")
      expect_identical(stored$mark_source, "expired_close")
      expect_identical(ledgr::ledgr_run_info(s, mode)$affected_instrument_ids, "AAA")
      rows <- ledgr::ledgr_run_list(s)
      expect_identical(rows$affected_instrument_ids[[match(mode, rows$run_id)]], "AAA")
      expect_identical(summary$valuation_stop_instruments, "AAA")
      expect_equal(summary$frozen_instrument_sessions, 0)
      # Exercise the projection alone with physical order opposite to sequence.
      local({
        con <- disposable_connection(s$db_path)
        DBI::dbBegin(con)
        extra <- stored[rep(1L, 3L), ]
        extra$diagnostic_seq <- c(12L, 11L, 8L)
        extra$instrument_id <- c("ZZZ", "", "ZZZ")
        DBI::dbExecute(con, "DELETE FROM run_diagnostics WHERE run_id = ? AND diagnostic_seq = 8",
          params = list(mode))
        DBI::dbAppendTable(con, "run_diagnostics", extra)
        expect_identical(ledgr:::ledgr_diagnostic_stopped_ids(con, mode)[[mode]], c("ZZZ", "AAA"))
        DBI::dbRollback(con)
      })
    }
    close(bt)
  }
})

test_that("a stop preserves each contribution in context order with missing reference data", {
  ids <- c("ZZZ", "AAA", "BBB")
  at <- as.POSIXct("2020-01-03", tz = "UTC")
  named <- function(x) stats::setNames(x, ids)
  m <- list(full = named(c(2, 1, 3)), valuation = list(reference = named(c(17, 7, NA_real_)),
    age = named(c(2L, 1L, NA_integer_)), source = named(c("expired_close", "expired_close", "missing")),
    source_ts = named(at - 86400 * c(2, 1, NA_real_)), permissible = named(rep(FALSE, 3))))
  stopped <- ledgr:::ledgr_marks_valuation_stop(m, at, ids)
  expect_identical(stopped$rows$instrument_id, ids)
  expect_identical(stopped$rows$contribution, c(34, 7, NA_real_))
  expect_identical(stopped$rows$source_ts_utc, as.numeric(at) - 86400 * c(2, 1, NA_real_))
  expect_identical(stopped$affected$value, NA_real_)
})
