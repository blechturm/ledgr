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
    report <- summary(bt, what = "actions")$omitted_value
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
    }, anchor_observed = function(event) {
      seen$rows[[event$key]] <- event$value })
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

# Cut 64 LDG-3458. A run's decision record was rebuilt by the query that
# checked it: a member list of the same width naming another instrument passed
# every count, and a session collation changed a correct record on read. Each
# header now stores the digest of the member list the strategy was handed.
test_that("each decision header stores the digest of the handed member list and every reconstruction is compared with it", {
  # The accepted vectors, in R and in SQL.
  lists <- list(character(), c("A", "BC"), c("AB", "C"), c("A:", "\u00e9"), c("\u00e9", "A:"))
  pinned <- c("9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2",
    "109c7d7574bfde8577511c0b8701c5a6b7c381b01188b9c3393ba77a79f2ef07",
    "b63aa0a8684d461e9453ba2d4e843d9aab18ec61b28fd58eec92708351e4f8db",
    "6a95280c28d84fc8ea6584e915506e675ff8dcb9ba2814bd75eac196ab7e23ea",
    "72a91a663a2e0596720883a658aacfbb32223946512b11f0659547096ba173da")
  expect_identical(vapply(lists, ledgr:::ledgr_member_digest, ""), pinned)
  expect_identical(ledgr:::ledgr_member_digest_empty, pinned[[1L]])
  memory <- disposable_connection()
  in_sql <- vapply(lists, function(ids) {
    duckdb::duckdb_register(memory, "list_rows", data.frame(id = ids, ordinal = rev(seq_along(ids))), overwrite = TRUE)
    DBI::dbGetQuery(memory, paste("SELECT", ledgr:::ledgr_member_digest_sql("id", "-ordinal"), "AS d FROM list_rows"))$d
  }, "")
  expect_identical(in_sql, pinned)

  # Members: BBB and CCC on days one and two, CCC on day three, nobody after.
  # AAA is held and never a member; `bbb` is never a member and never held.
  ids <- c("AAA", "BBB", "CCC", "bbb")
  snapshot <- availability_snapshot(stats::setNames(rep(list(rep(10, 5)), 4), ids),
    families = list(availability_membership(list(c("BBB", "CCC"), "CCC", character()), days = c(1L, 3L, 4L))),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  experiment <- function(universe) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      universe = universe, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero())
  }
  dynamic <- ledgr::ledgr_run(experiment(ledgr::ledgr_universe_members("U")), run_id = "dynamic")
  on.exit(close(dynamic), add = TRUE)
  fixed <- ledgr::ledgr_run(experiment(c("CCC", "AAA", "bbb", "BBB")), run_id = "fixed")
  on.exit(close(fixed), add = TRUE)
  headers <- function(id) {
    DBI::dbGetQuery(con,
      "SELECT cells, member_digest FROM run_diagnostic_pulses WHERE run_id = ? ORDER BY ts_utc", params = list(id))
  }
  digest <- ledgr:::ledgr_member_digest
  # A changing universe: the members in byte order; the held nonmember is a
  # cell but not in the digest; a header with no member has the empty digest.
  expect_identical(headers("dynamic"), data.frame(cells = c(3L, 3L, 2L, 1L, 1L),
    member_digest = c(digest(c("BBB", "CCC")), digest(c("BBB", "CCC")), digest("CCC"), pinned[[1L]], pinned[[1L]])))
  # A fixed universe: the configured vector in configured order, every pulse.
  expect_identical(headers("fixed"), data.frame(cells = rep(4L, 5L),
    member_digest = rep(digest(c("CCC", "AAA", "bbb", "BBB")), 5L)))

  decode <- function(...) ledgr:::ledgr_diagnostic_decode(con, "dynamic", ...)
  record <- decode()
  first <- min(record$ts_utc)
  expect_identical(record$instrument_id[record$stage == "decision" & record$ts_utc == first], c("BBB", "CCC", "AAA"))
  reads <- list(function() decode(), function() decode(instrument_id = "CCC"),
    # A filter that selects nothing still refuses an unproved axis.
    function() decode(instrument_id = "ZZZ"),
    function() decode(instrument_id = "CCC", explain_ts_utc = first),
    function() ledgr::ledgr_results(dynamic, "availability"),
    function() ledgr::ledgr_run_explain(dynamic, "CCC", first))
  refused_at <- function(read, at) {
    e <- expect_error(read(), "decision-axis evidence is corrupt for run `dynamic`", fixed = TRUE,
      class = "ledgr_diagnostic_corrupt")
    expect_identical(as.numeric(e$ts_utc), as.numeric(at))
  }
  days <- sort(unique(record$ts_utc))
  # Another list of the same width in the sealed sets: every count, order and
  # close of the old checks still agrees, and the record would name `bbb`.
  swap <- "UPDATE snapshot_membership SET instrument_id = 'bbb' WHERE instrument_id = 'BBB'"
  # The digest of another pulse's list on an interior header, and a member
  # list planted on a header that had none.
  interior <- sprintf("UPDATE run_diagnostic_pulses SET member_digest = '%s' WHERE run_id = 'dynamic' AND ts_utc = ?", digest("CCC"))
  for (fault in list(list(swap, list(), days[[1L]]), list(interior, list(days[[2L]]), days[[2L]]),
                     list(interior, list(days[[5L]]), days[[5L]]))) {
    DBI::dbBegin(con)
    expect_equal(DBI::dbExecute(con, fault[[1L]], params = fault[[2L]]), 1)
    for (read in reads[1:3]) refused_at(read, fault[[3L]])
    # A point read proves its own header: it refuses there and nowhere else.
    refused_at(function() decode(instrument_id = "AAA", explain_ts_utc = fault[[3L]]), fault[[3L]])
    DBI::dbRollback(con)
  }
  # The store refuses a malformed or missing digest outright.
  for (value in c("'ABC'", sprintf("'%s'", toupper(pinned[[1L]])), "NULL")) {
    expect_error(DBI::dbExecute(con, paste("UPDATE run_diagnostic_pulses SET member_digest =", value)), class = "duckdb_error")
  }
  # Committed, the substitution refuses every read surface, the R views among them.
  DBI::dbExecute(con, swap)
  for (read in reads) refused_at(read, days[[1L]])
  DBI::dbExecute(con, "UPDATE snapshot_membership SET instrument_id = 'BBB' WHERE instrument_id = 'bbb'")
  for (read in reads) expect_no_error(read())
  expect_identical(decode(), record)

  # The reconstruction does not follow the session's collation or sort
  # settings: under all three changed it returns the same record. `bbb` and
  # `BBB` are equal under the collation set here.
  DBI::dbExecute(con, paste("SET SESSION default_collation = 'nocase';",
    "SET SESSION default_order = 'DESC'; SET SESSION default_null_order = 'NULLS_FIRST'"))
  expect_identical(decode(), record)
  expect_identical(decode(instrument_id = "CCC"), record[record$instrument_id == "CCC", ])
  expect_identical(ledgr:::ledgr_diagnostic_decode(con, "fixed", instrument_id = "bbb")$instrument_id, rep("bbb", 5L))
  DBI::dbExecute(con, "RESET SESSION default_collation; RESET SESSION default_order; RESET SESSION default_null_order")

  # A strategy handed another list of the same width than the sealed facts
  # resolve: the run refuses before its fold commits, and keeps nothing.
  handed <- ledgr:::ledgr_carrier_p2_input
  testthat::with_mocked_bindings({
    refused <- expect_error(ledgr::ledgr_run(experiment(ledgr::ledgr_universe_members("U")), run_id = "substituted"),
      class = "ledgr_diagnostic_corrupt")
  }, ledgr_carrier_p2_input = function(packet, context_ids) {
    out <- handed(packet, context_ids)
    out$members[out$members == "BBB"] <- "bbb"
    out
  }, .package = "ledgr")
  expect_identical(as.numeric(refused$ts_utc), as.numeric(days[[1L]]))
  expect_equal(nrow(headers("substituted")), 0)

  # A candidate whose trace is discarded digests nothing.
  testthat::with_mocked_bindings({
    expect_no_error(ledgr::ledgr_sweep(experiment(ledgr::ledgr_universe_members("U")),
      ledgr::ledgr_grid_named(one = list(strategy = list(unused = 1)))))
  }, ledgr_member_digest = function(ids) stop("a discarded trace was digested"), .package = "ledgr")

  # An interrupted publication is recovered from the committed fold with its
  # digests as stored; a damaged digest refuses before any status write.
  stored <- headers("dynamic")
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED' WHERE run_id = 'dynamic'")
  DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = 'dynamic'")
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'dynamic'")
  published <- function() {
    c(DBI::dbGetQuery(con, "SELECT status FROM runs WHERE run_id = 'dynamic'")$status,
      DBI::dbGetQuery(con, "SELECT count(*) AS n FROM equity_curve WHERE run_id = 'dynamic'")$n)
  }
  DBI::dbExecute(con, interior, params = list(days[[2L]]))
  refused_at(function() ledgr::ledgr_state_reconstruct("dynamic", con), days[[2L]])
  expect_identical(published(), c("FAILED", "0"))
  DBI::dbExecute(con, sprintf("UPDATE run_diagnostic_pulses SET member_digest = '%s' WHERE run_id = 'dynamic' AND ts_utc = ?",
    digest(c("BBB", "CCC"))), params = list(days[[2L]]))
  expect_identical(ledgr::ledgr_state_reconstruct("dynamic", con)$equity_curve$equity, rep(110, 5L))
  expect_identical(published(), c("DONE", "5"))
  expect_identical(headers("dynamic"), stored)
})

# LDG-3458 review findings 3--5: independent reconstruction must bind the
# actual dictionary, caller-independent keys, and the cells it can emit.
member_record_fixture <- function(strategy = function(ctx, params) ctx$hold(),
                                  dynamic = TRUE, sessions = TRUE) {
  snapshot <- availability_snapshot(list(AAA = rep(10, 5), BBB = rep(10, 5), CCC = rep(10, 5)),
    families = if (dynamic) list(availability_membership(list(c("BBB", "CCC")))) else list(),
    sessions = if (sessions) availability_sessions(5, venue_id = "V", knowledge_time = NULL) else NULL)
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = parent.frame())
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy,
    universe = if (dynamic) ledgr::ledgr_universe_members("U") else c("CCC", "AAA"),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero()), run_id = "member-record")
  withr::defer(close(bt), envir = parent.frame())
  con <- disposable_connection(snapshot$db_path, envir = parent.frame())
  list(snapshot = snapshot, bt = bt, con = con,
       first = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
}

test_that("a caller's sha256 macro under supported settings leaves validation and the decision record unchanged", {
  f <- member_record_fixture(dynamic = FALSE)
  reference <- ledgr:::ledgr_diagnostic_decode(f$con, f$bt$run_id)
  for (scope in c("TEMP ", "")) {
    DBI::dbExecute(f$con, paste0("CREATE ", scope, "MACRO sha256(x) AS 'wrong'"))
  }
  expect_no_error(ledgr:::ledgr_diagnostic_require_coverage(f$con, f$bt$run_id))
  expect_identical(ledgr:::ledgr_diagnostic_decode(f$con, f$bt$run_id), reference)
})

test_that("a combining accent instrument remains an instrument decision under noaccent", {
  id <- "\u0301"
  snapshot <- availability_snapshot(stats::setNames(list(rep(10, 3)), id))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    stats::setNames(rep(1, length(ctx$hold())), names(ctx$hold()))
  }, opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero()))
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  reference <- ledgr:::ledgr_diagnostic_decode(con, bt$run_id)
  expect_identical(reference$instrument_id[reference$stage == "decision"], rep(id, 3L))
  DBI::dbExecute(con, "SET default_collation = 'noaccent'")
  expect_identical(ledgr:::ledgr_diagnostic_decode(con, bt$run_id), reference)
})

test_that("fixed dictionary order is proved in the order used to emit holds", {
  f <- member_record_fixture(dynamic = FALSE)
  expect_identical(ledgr::ledgr_results(f$bt, "diagnostics")$instrument_id[
    ledgr::ledgr_results(f$bt, "diagnostics")$stage == "decision"], rep(c("CCC", "AAA"), 5L))
  axis <- ledgr:::ledgr_diagnostic_axis_cte
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_results(f$bt, "diagnostics"), "decision-axis evidence",
      class = "ledgr_diagnostic_corrupt")
  }, ledgr_diagnostic_axis_cte = function(...) {
    sub("axis_pos AS ordinal FROM ax", "3 - axis_pos AS ordinal FROM ax", axis(...), fixed = TRUE)
  }, .package = "ledgr")
})

test_that("a held nonmember needs a sealed close only when its decision must be generated", {
  f <- member_record_fixture()
  reference <- ledgr::ledgr_results(f$bt, "diagnostics")
  # The bar disappears in a commit the store-file probe does not notice, so
  # the cached validation stands and neither a token change nor cold
  # validation can refuse for the reading statement.
  bar <- "instrument_id = 'AAA' AND ts_utc = TIMESTAMP '2020-01-01 16:00:00'"
  DBI::dbExecute(f$con, paste("CREATE TEMP TABLE saved_member_bar AS SELECT * FROM snapshot_bars WHERE", bar))
  validated <- 0L
  validate <- ledgr:::ledgr_diagnostic_validate_run
  testthat::with_mocked_bindings({
    reads <- list(function() ledgr::ledgr_results(f$bt, "diagnostics"),
      function() ledgr::ledgr_run_explain(f$bt, "AAA"),
      function() ledgr::ledgr_run_explain(f$bt, "AAA", f$first))
    expect_identical(reads[[1L]](), reference)
    expect_identical(validated, 1L)
    DBI::dbExecute(f$con, paste("DELETE FROM snapshot_bars WHERE", bar))
    for (read in reads) {
      e <- expect_error(read(), "decision-axis evidence", class = "ledgr_diagnostic_corrupt")
      expect_identical(as.numeric(e$ts_utc), as.numeric(f$first))
    }
    expect_identical(validated, 1L)
    DBI::dbExecute(f$con, "INSERT INTO snapshot_bars SELECT * FROM saved_member_bar")
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"),
  ledgr_diagnostic_validate_run = function(...) {
    validated <<- validated + 1L
    validate(...)
  }, .package = "ledgr")
  expect_identical(ledgr::ledgr_results(f$bt, "diagnostics"), reference)
  # A nonmember with a stored decision (a changed target) needs no close to
  # generate it; only its own stored row answers the point.
  stored <- member_record_fixture(function(ctx, params) {
    x <- ctx$hold()
    if ("AAA" %in% names(x)) x[["AAA"]] <- 0
    x
  })
  ref <- ledgr:::ledgr_diagnostic_decode(stored$con, stored$bt$run_id,
    instrument_id = "AAA", explain_ts_utc = stored$first)
  expect_identical(ref$target_before_risk[ref$stage == "decision"], 0)
  holds <- ledgr:::ledgr_diagnostic_holds_cte
  testthat::with_mocked_bindings({
    expect_identical(ledgr:::ledgr_diagnostic_decode(stored$con, stored$bt$run_id,
      instrument_id = "AAA", explain_ts_utc = stored$first), ref)
  }, ledgr_diagnostic_holds_cte = function(con, ...) {
    DBI::dbExecute(stored$con, paste("DELETE FROM snapshot_bars WHERE instrument_id = 'AAA'",
      "AND ts_utc = TIMESTAMP '2020-01-01 16:00:00'"))
    holds(con, ...)
  }, .package = "ledgr")
})

test_that("a stored point returns its recorded target beside an omitted nonmember hold", {
  f <- member_record_fixture(function(ctx, params) {
    x <- ctx$hold()
    x[["CCC"]] <- 2
    x
  })
  stored <- DBI::dbGetQuery(f$con, paste("SELECT target, quantity FROM run_diagnostics",
    "WHERE instrument_id = 'CCC' AND stage = 'decision' AND ts_utc = ?"), params = list(f$first))
  # A clean fill pair is also a stored decision, outside run_diagnostics.
  if (!nrow(stored)) stored <- DBI::dbGetQuery(f$con, paste('SELECT "target", position_before AS quantity',
    "FROM run_diagnostic_implicit WHERE instrument_id = 'CCC' AND ts_utc = ?"), params = list(f$first))
  expect_identical(stored$target, 2)
  expect_identical(stored$quantity, 0)
  point <- ledgr::ledgr_run_explain(f$bt, "CCC", f$first)
  expect_identical(point$target_before_risk, 2)
  expect_identical(point$quantity, 0)
  expect_identical(point$resulting_position, 2)
})

# LDG-3458 review finding 1: the published projection, rather than a spare
# intact member vector, must be the operand of the R proof.
test_that("declared projection proves its published axis flags and held suffix", {
  f <- member_record_fixture()
  provider <- ledgr:::ledgr_availability_provider
  # Round 2: the flags are read by instrument ID, as the projection reads
  # them. Swapping only the names BBB and AAA on the member flags passed the
  # digest and published BBB as a nonmember and AAA as a member.
  # `only`: the fault at every pulse, or at the third pulse of a read alone.
  # The view keeps the previous pulse's names with the indexes they give; a
  # pulse whose names or flags differ from the one before must not be read
  # through them.
  seen <- 0L
  only <- NA_integer_
  # `count` changes the member count with the axis kept; `held_names` changes
  # only the names of the held flags.
  for (fault in c("order", "flag", "suffix", "names", "held", "ambiguous", "count", "held_names")) {
    testthat::with_mocked_bindings({
      expect_error(ledgr::ledgr_results(f$bt, "availability"), "decision-axis evidence",
        class = "ledgr_diagnostic_corrupt")
      expect_error(ledgr::ledgr_run_explain(f$bt, "CCC", f$first), "decision-axis evidence",
        class = "ledgr_diagnostic_corrupt")
      only <- 3L
      seen <- 0L
      e <- expect_error(ledgr::ledgr_results(f$bt, "availability"), "decision-axis evidence",
        class = "ledgr_diagnostic_corrupt")
      expect_identical(as.numeric(e$ts_utc), as.numeric(f$first) + 2 * 86400)
      only <- NA_integer_
    }, ledgr_availability_provider = function(...) {
      p <- provider(...)
      view <- p$decision_view
      p$decision_view <- function(...) {
        v <- view(...)
        seen <<- seen + 1L
        if (!is.na(only) && seen != only) return(v)
        if (fault == "order") v$axis[1:2] <- v$axis[2:1]
        if (fault == "flag") v$member[["BBB"]] <- FALSE
        if (fault == "suffix") v$axis <- v$axis[v$axis != "AAA"]
        if (fault == "names") names(v$member)[match(c("BBB", "AAA"), names(v$member))] <- c("AAA", "BBB")
        if (fault == "held") v$held[["BBB"]] <- TRUE
        if (fault == "ambiguous") names(v$member)[names(v$member) == "CCC"] <- "BBB"
        if (fault == "count") v$member[["AAA"]] <- TRUE
        if (fault == "held_names") names(v$held)[match(c("BBB", "AAA"), names(v$held))] <- c("AAA", "BBB")
        v
      }
      p
    }, .package = "ledgr")
  }
})

# LDG-3458 review finding 2, single-snapshot form. A change committed on a
# second connection during a view read, after its decode, is not seen by that
# read: it publishes the state it started on, and the next read refuses the
# changed state. Committed before a read in a commit the store-file probe
# does not notice, a changed digest or membership fact is refused by the read
# itself, the cached validation notwithstanding.
test_that("a view read publishes the state it started on and the next read refuses a changed header or membership", {
  f <- member_record_fixture()
  decoded <- ledgr:::ledgr_backtest_diagnostics_filtered
  decoded_whole <- ledgr:::ledgr_backtest_diagnostics
  reads <- list(explanation = function() ledgr::ledgr_run_explain(f$bt, "CCC", f$first),
    availability = function() ledgr::ledgr_results(f$bt, "availability"))
  damage <- function(fault) {
    if (fault == "deleted") DBI::dbExecute(f$con,
      "DELETE FROM run_diagnostic_pulses WHERE ts_utc = ?", params = list(f$first))
    if (fault == "digest") DBI::dbExecute(f$con, paste("UPDATE run_diagnostic_pulses SET member_digest =",
      "'9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2' WHERE ts_utc = ?"), params = list(f$first))
    if (fault == "facts") DBI::dbExecute(f$con,
      "UPDATE snapshot_membership SET instrument_id = 'AAA' WHERE instrument_id = 'BBB'")
  }
  saved <- DBI::dbGetQuery(f$con, "SELECT * FROM run_diagnostic_pulses")
  repair <- function() {
    DBI::dbExecute(f$con, "DELETE FROM run_diagnostic_pulses")
    DBI::dbAppendTable(f$con, "run_diagnostic_pulses", saved)
    DBI::dbExecute(f$con, "UPDATE snapshot_membership SET instrument_id = 'BBB' WHERE instrument_id = 'AAA'")
  }
  for (surface in names(reads)) {
    read <- reads[[surface]]
    reference <- read()
    for (fault in c("deleted", "digest", "facts")) {
      label <- paste(surface, fault)
      reached <- FALSE
      after <- function(out) {
        if (!reached) {
          reached <<- TRUE
          damage(fault)
        }
        out
      }
      testthat::with_mocked_bindings({
        expect_identical(read(), reference, info = label)
      }, ledgr_backtest_diagnostics_filtered = function(...) after(decoded(...)),
      ledgr_backtest_diagnostics = function(...) after(decoded_whole(...)), .package = "ledgr")
      expect_true(reached, info = label)
      expect_error(read(), class = "ledgr_diagnostic_corrupt", info = label)
      repair()
      expect_identical(read(), reference, info = label)
      if (fault == "deleted") next
      testthat::with_mocked_bindings({
        expect_identical(read(), reference, info = label)
        damage(fault)
        e <- expect_error(read(), "decision-axis evidence", class = "ledgr_diagnostic_corrupt", label = label)
        expect_identical(as.numeric(e$ts_utc), as.numeric(f$first), info = label)
        repair()
      }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
      expect_identical(read(), reference, info = label)
    }
  }
  weekly <- availability_snapshot(list(AAA = rep(10, 10)), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(weekly), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(weekly, function(ctx, params) ctx$hold(),
    schedule = ledgr::ledgr_schedule_week_start(), opening = ledgr::ledgr_opening(100),
    cost_model = ledgr::ledgr_cost_zero()))
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(weekly$db_path)
  at <- DBI::dbGetQuery(con, "SELECT ts_utc FROM run_diagnostic_pulses ORDER BY ts_utc")$ts_utc
  av <- ledgr::ledgr_results(bt, "availability")
  expect_true(any(!av$ts_utc %in% at))
  expect_identical(av$member, rep(TRUE, nrow(av)))
  expect_no_error(ledgr::ledgr_run_explain(bt, "AAA"))
})

# LDG-3458 close review, finding 1: three contracted refusals that a reused
# validation proof cannot stand for. The store-file probe is made blind, so
# only the read's own check can refuse.
test_that("a reused validation proof stands for no held-suffix count, missing header or bar-native header cells", {
  refused <- function(read, at) {
    e <- expect_error(read(), "decision-axis evidence", class = "ledgr_diagnostic_corrupt")
    expect_identical(as.numeric(e$ts_utc), as.numeric(at))
  }
  # The read counts its own held nonmembers: cells = members + held nonmembers.
  f <- member_record_fixture()
  testthat::with_mocked_bindings({
    expect_no_error(ledgr::ledgr_results(f$bt, "diagnostics"))
    DBI::dbExecute(f$con, "DELETE FROM run_diagnostic_anchors WHERE instrument_id = 'AAA'")
    refused(function() ledgr::ledgr_results(f$bt, "diagnostics"), f$first)
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
  # A pulse with a decoded instrument decision must have a header at the view's lookup.
  g <- member_record_fixture(function(ctx, params) {
    x <- ctx$hold()
    x[["CCC"]] <- 2
    x
  })
  testthat::with_mocked_bindings({
    expect_no_error(ledgr::ledgr_results(g$bt, "availability"))
    DBI::dbExecute(g$con, "DELETE FROM run_diagnostic_pulses WHERE ts_utc = ?", params = list(g$first))
    refused(function() ledgr::ledgr_results(g$bt, "availability"), g$first)
    refused(function() ledgr::ledgr_run_explain(g$bt, "CCC", g$first), g$first)
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
  # The bar-native view's configured vector fills each committed header's cells.
  h <- member_record_fixture(dynamic = FALSE, sessions = FALSE)
  expect_no_error(ledgr::ledgr_results(h$bt, "availability"))
  DBI::dbExecute(h$con, "UPDATE run_diagnostic_pulses SET cells = 3 WHERE ts_utc = ?", params = list(h$first))
  refused(function() ledgr::ledgr_results(h$bt, "availability"), h$first)
})

# LDG-3458 close review, finding 3: the read's refusal does not rest on stored
# sequences being positive, which only whole-trace validation shows. With the
# validation proof reused, a header whose digest is wrong refuses also when a
# stored row sorts before the read's proof row.
test_that("a stored row before the proof row is refused under a reused validation proof", {
  f <- member_record_fixture()
  empty <- "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2"
  testthat::with_mocked_bindings({
    reference <- ledgr::ledgr_results(f$bt, "diagnostics")
    expect_true(all(reference$diagnostic_seq > 0L))
    expect_equal(DBI::dbExecute(f$con, "UPDATE run_diagnostic_pulses SET member_digest = ? WHERE ts_utc = ?",
      params = list(empty, f$first)), 1)
    e <- expect_error(ledgr::ledgr_results(f$bt, "diagnostics"), "decision-axis evidence",
      class = "ledgr_diagnostic_corrupt")
    expect_identical(as.numeric(e$ts_utc), as.numeric(f$first))
    row <- DBI::dbGetQuery(f$con, "SELECT * FROM run_diagnostics ORDER BY diagnostic_seq LIMIT 1")
    expect_identical(nrow(row), 1L)
    row$diagnostic_seq <- -1L
    DBI::dbAppendTable(f$con, "run_diagnostics", row)
    expect_error(ledgr::ledgr_results(f$bt, "diagnostics"), "coverage", class = "ledgr_diagnostic_corrupt")
  }, ledgr_diagnostic_persisted_state = function(...) list("unnoticed"), .package = "ledgr")
})

# LDG-3458 review round 2, finding 2: one view read publishes one committed
# state. A sealed close deleted on a second connection, after the header
# check and before the marks are read, cannot change the published mark.
test_that("a view read publishes one committed state when a close is deleted during it", {
  f <- member_record_fixture()
  marks <- ledgr:::ledgr_availability_marks_rows
  close_at <- "instrument_id = 'AAA' AND ts_utc = TIMESTAMP '2020-01-02 16:00:00'"
  DBI::dbExecute(f$con, paste("CREATE TEMP TABLE saved_close AS SELECT * FROM snapshot_bars WHERE", close_at))
  reads <- list(availability = function() ledgr::ledgr_results(f$bt, "availability"),
    explanation = function() ledgr::ledgr_run_explain(f$bt, "AAA"))
  for (surface in names(reads)) {
    reference <- reads[[surface]]()
    reached <- FALSE
    testthat::with_mocked_bindings({
      expect_identical(reads[[surface]](), reference, info = surface)
    }, ledgr_availability_marks_rows = function(...) {
      if (!reached) reached <<- DBI::dbExecute(f$con, paste("DELETE FROM snapshot_bars WHERE", close_at)) == 1
      marks(...)
    }, .package = "ledgr")
    expect_true(reached, info = surface)
    # A read that starts on the state after the deletion refuses it.
    expect_error(reads[[surface]](), class = "ledgr_diagnostic_corrupt", info = surface)
    DBI::dbExecute(f$con, "INSERT INTO snapshot_bars SELECT * FROM saved_close")
    expect_identical(reads[[surface]](), reference, info = surface)
  }
})

# LDG-3458 review round 2, finding 2: the read transaction is ledgr's own, is
# ended on every exit and writes nothing; a caller's transaction is borrowed,
# validated cold and left as found.
test_that("a view read ends its own read transaction on every exit and leaves a caller's transaction as found", {
  f <- member_record_fixture()
  # Hold the handle's read connection, so every read below uses this one.
  release <- ledgr:::ledgr_backtest_hold(f$bt)
  on.exit(release(), add = TRUE)
  con <- ledgr:::ledgr_backtest_read_connection(f$bt)$con
  active <- function() ledgr:::ledgr_diagnostic_explicit_transaction(con)
  files <- function() file.info(c(f$snapshot$db_path, paste0(f$snapshot$db_path, ".wal")))[c("size", "mtime")]
  marks <- ledgr:::ledgr_availability_marks_rows
  validate <- ledgr:::ledgr_diagnostic_validate_run
  validated <- 0L
  inside <- NULL
  fail <- "none"
  close_at <- "instrument_id = 'AAA' AND ts_utc = TIMESTAMP '2020-01-02 16:00:00'"
  testthat::with_mocked_bindings({
    for (read in list(function() ledgr::ledgr_results(f$bt, "availability"),
      function() ledgr::ledgr_run_explain(f$bt, "AAA"))) {
      reference <- read()
      # Its own transaction: active during the read, gone after it, nothing written.
      before <- files()
      inside <- NULL
      expect_identical(read(), reference)
      expect_true(inside)
      expect_false(active())
      expect_identical(files(), before)
      # A refusal and an interrupt inside the read end the transaction too.
      fail <- "error"
      expect_error(read(), class = "witness_refusal")
      expect_false(active())
      fail <- "interrupt"
      expect_identical(tryCatch(read(), interrupt = function(cnd) "interrupted"), "interrupted")
      expect_false(active())
      fail <- "none"
      expect_identical(read(), reference)
      # A caller's transaction: borrowed, validated cold, neither committed nor
      # rolled back. Its uncommitted change is what the read sees.
      DBI::dbBegin(con)
      transaction <- function() DBI::dbGetQuery(con, "SELECT current_transaction_id() AS id")$id
      id <- transaction()
      count <- validated
      expect_identical(read(), reference)
      expect_gt(validated, count)
      expect_equal(DBI::dbExecute(con, paste("DELETE FROM snapshot_bars WHERE", close_at)), 1)
      expect_error(read(), class = "ledgr_diagnostic_corrupt")
      expect_identical(transaction(), id)
      expect_identical(DBI::dbGetQuery(con, paste("SELECT count(*) AS n FROM snapshot_bars WHERE", close_at))$n, 0)
      DBI::dbRollback(con)
      expect_false(active())
      expect_identical(read(), reference)
    }
  }, ledgr_availability_marks_rows = function(con, ...) {
    inside <<- ledgr:::ledgr_diagnostic_explicit_transaction(con)
    if (fail == "error") rlang::abort("refused inside the read", class = "witness_refusal")
    if (fail == "interrupt") rlang::interrupt()
    marks(con, ...)
  }, ledgr_diagnostic_validate_run = function(...) {
    validated <<- validated + 1L
    validate(...)
  }, .package = "ledgr")
})

# LDG-3458 review round 2, finding 2: a proof validated before the read is
# used only for the snapshot it describes. A commit that lands before the
# snapshot, or after it and before the store files are looked at, makes the
# read validate its own snapshot, and no proof is stored from inside it.
test_that("a commit around the start of a view read is validated cold and stores no proof", {
  f <- member_record_fixture()
  in_transaction <- ledgr:::ledgr_diagnostic_explicit_transaction
  summaries <- ledgr:::ledgr_diagnostic_summary_read
  proved <- ledgr:::ledgr_diagnostic_require_coverage
  validate <- ledgr:::ledgr_diagnostic_validate_run
  validated <- 0L
  at <- "none"
  close_at <- "instrument_id = 'AAA' AND ts_utc = TIMESTAMP '2020-01-02 16:00:00'"
  DBI::dbExecute(f$con, paste("CREATE TEMP TABLE saved_close AS SELECT * FROM snapshot_bars WHERE", close_at))
  # Commit on the second connection, once, at the chosen point: "validated" is
  # the return of the validation before the read transaction; "summaries" is
  # the first summary read inside it, after its snapshot is fixed.
  commit <- function(where, inside = TRUE) {
    if (at == where && inside) {
      at <<- "none"
      expect_equal(DBI::dbExecute(f$con, paste("DELETE FROM snapshot_bars WHERE", close_at)), 1)
    }
  }
  testthat::with_mocked_bindings({
    for (read in list(function() ledgr::ledgr_results(f$bt, "availability"),
      function() ledgr::ledgr_run_explain(f$bt, "AAA"))) {
      reference <- read()
      count <- validated
      expect_identical(read(), reference)
      expect_identical(validated, count)
      # After the snapshot (the coverage and summary reads), before the file
      # look: the read keeps its snapshot and validates it cold. Nothing was
      # stored for the new files, so the next read validates the new state.
      at <- "summaries"
      expect_identical(read(), reference)
      expect_identical(at, "none")
      expect_gt(validated, count)
      count <- validated
      expect_error(read(), class = "ledgr_diagnostic_corrupt")
      expect_identical(validated, count + 1L)
      DBI::dbExecute(f$con, "INSERT INTO snapshot_bars SELECT * FROM saved_close")
      expect_identical(read(), reference)
      # After the validation before the read and before the snapshot: the read
      # sees the new state and validates that.
      count <- validated
      at <- "validated"
      expect_error(read(), class = "ledgr_diagnostic_corrupt")
      expect_identical(at, "none")
      expect_identical(validated, count + 1L)
      DBI::dbExecute(f$con, "INSERT INTO snapshot_bars SELECT * FROM saved_close")
      # During the validation before the read, commits that move the files and
      # leave every value as it was: that validation's statements did not all
      # see one state, so its proof is not stored. The next read validates
      # again, and that proof is stored and reused.
      at <- "validating"
      expect_identical(read(), reference)
      expect_identical(at, "none")
      count <- validated
      expect_identical(read(), reference)
      expect_identical(validated, count + 1L)
      expect_identical(read(), reference)
      expect_identical(validated, count + 1L)
    }
  }, ledgr_diagnostic_require_coverage = function(...) {
    out <- proved(...)
    commit("validated")
    out
  }, ledgr_diagnostic_summary_read = function(con, ...) {
    out <- summaries(con, ...)
    commit("summaries", inside = in_transaction(con))
    out
  }, ledgr_diagnostic_validate_run = function(...) {
    validated <<- validated + 1L
    out <- validate(...)
    if (at == "validating") {
      at <<- "none"
      # Two commits that move the store files and leave every value as it was
      # (an update of a column to itself writes nothing).
      for (step in c("+ 1", "- 1")) {
        expect_equal(DBI::dbExecute(f$con, paste("UPDATE snapshot_bars SET volume = volume", step, "WHERE", close_at)), 1)
      }
    }
    out
  }, .package = "ledgr")
})

# LDG-3458 review finding 7: no header can describe zero context cells.
test_that("deciding pulses without context cells store no header and compute no digest", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 3)),
    families = list(availability_membership(list(character()))), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- 0L
  withCallingHandlers({
    testthat::with_mocked_bindings({
      bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
        signalCondition(structure(list(message = "zero context"), class = c("empty_context_seen", "condition")))
        ctx$hold()
      }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(100),
        cost_model = ledgr::ledgr_cost_zero()))
      on.exit(close(bt), add = TRUE)
    }, ledgr_member_digest = function(...) stop("zero context was digested"), .package = "ledgr")
  }, empty_context_seen = function(e) {
    calls <<- calls + 1L })
  expect_identical(calls, 3L)
  con <- disposable_connection(snapshot$db_path)
  expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM run_diagnostic_pulses")$n, 0)
})

# LDG-3458: the same committed member evidence survives interval changes,
# reopen and copying the store; a copied header is still checked on read.
test_that("interval member evidence is preserved live reopened and in a copied store", {
  at <- as.POSIXct("2020-01-03", tz = "UTC")
  intervals <- ledgr::ledgr_facts_membership_intervals(data.frame(
    instrument_id = c("A", "BC", "AB", "C"), effective_from = at - c(2, 2, 0, 0) * 86400,
    effective_to = as.POSIXct(c(as.numeric(at), as.numeric(at), NA, NA), origin = "1970-01-01", tz = "UTC"),
    knowledge_time = at - 2 * 86400 - 1, member = TRUE), "U")
  snapshot <- availability_snapshot(setNames(rep(list(rep(10, 4)), 4), c("A", "BC", "AB", "C")),
    families = list(intervals), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(100),
    cost_model = ledgr::ledgr_cost_zero()), run_id = "interval-copy")
  on.exit(close(bt), add = TRUE)
  reference <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(reference$instrument_id[reference$stage == "decision"],
    c("A", "BC", "A", "BC", "AB", "C", "AB", "C"))
  con <- disposable_connection(snapshot$db_path)
  expect_identical(DBI::dbGetQuery(con,
    "SELECT member_digest FROM run_diagnostic_pulses ORDER BY ts_utc")$member_digest,
    rep(c("109c7d7574bfde8577511c0b8701c5a6b7c381b01188b9c3393ba77a79f2ef07",
          "b63aa0a8684d461e9453ba2d4e843d9aab18ec61b28fd58eec92708351e4f8db"), each = 2L))
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  expect_identical(ledgr::ledgr_results(reopened, "diagnostics"), reference)
  close(reopened)
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  DBI::dbDisconnect(con, shutdown = TRUE)
  copy <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(snapshot$db_path, copy))
  copy_snapshot <- ledgr::ledgr_snapshot_open(copy, snapshot$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(copy_snapshot), add = TRUE)
  copied <- ledgr::ledgr_run_open(copy_snapshot, "interval-copy")
  on.exit(close(copied), add = TRUE)
  expect_identical(ledgr::ledgr_results(copied, "diagnostics"), reference)
  cc <- disposable_connection(copy)
  DBI::dbExecute(cc, paste("UPDATE run_diagnostic_pulses SET member_digest =",
    "'109c7d7574bfde8577511c0b8701c5a6b7c381b01188b9c3393ba77a79f2ef07'",
    "WHERE ts_utc = TIMESTAMP '2020-01-03 16:00:00'"))
  e <- expect_error(ledgr::ledgr_results(copied, "diagnostics"), "decision-axis evidence",
    class = "ledgr_diagnostic_corrupt")
  expect_identical(as.numeric(e$ts_utc), as.numeric(at + 16 * 3600))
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
    # LDG-3458: rolled-back headers cannot leak into the replacement attempt.
    expect_equal(DBI::dbGetQuery(con,
      "SELECT COUNT(*) AS n FROM run_diagnostic_pulses WHERE run_id = ?", params = list(id))$n, 0)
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
    # Independent SHA-256 of the hand-framed bytes
    # "ledgr:membership-axis:1\n3:AAA", checked with .NET SHA256.
    expect_identical(DBI::dbGetQuery(con, paste("SELECT member_digest FROM run_diagnostic_pulses",
      "WHERE run_id = ? ORDER BY ts_utc"), params = list(id))$member_digest,
      rep("b1f0277c31cba0cfd12bfe11dd2e2eb8b86b94636fe3654097d19f5ba7c366f0", 4L))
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
    summary <- summary(bt, what = "valuation")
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
