# contracts.md#contract-result-corporate-actions
# contracts.md#contract-result-reconstruction and contracts.md#contract-execution-fold-carrier
# Literal fact inputs and hand cash/quantity arithmetic.

# One supplied fact; a missing amount makes it refused. No output is computed.
result_cash_fact <- function(id, parent, amount = NA_real_, subtype = "ordinary_cash_dividend",
                             effective = "2020-01-03 16:00:00") {
  at <- as.POSIXct(effective, tz = "UTC")
  data.frame(fact_id = id, subtype = subtype, parent_instrument_id = parent,
    entitlement_time = as.POSIXct("2020-01-03 16:00:00", tz = "UTC"), effective_time = at,
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"), complete = !is.na(amount),
    refusal_reason = if (is.na(amount)) "basis_unverified" else NA_character_,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = amount,
    gross_cash_validated = !is.na(amount), source = "result-test")
}

# LDG-3364: on-time dividends from different parents also used one batch sum.
test_that("two on-time dividends agree with ledger reconstruction on both clocks", {
  rows <- rbind(result_cash_fact("div-A", "AAA", 0.1), result_cash_fact("div-B", "BBB", 0.2))
  rows$knowledge_time <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC")
  facts <- ledgr::ledgr_facts_equity_corporate_actions(rows)
  for (sessions in list(NULL, availability_sessions(4L))) local({
    snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(20, 4)),
      families = list(facts), sessions = sessions)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1, BBB = 1), cost_basis = c(AAA = 10, BBB = 20)),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, seed = 8L)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    credits <- ledger[ledger$source %in% "corporate_action_cash", ]
    expect_identical(credits$ts_utc, rep(as.POSIXct("2020-01-03 16:00:00", tz = "UTC"), 2))
    expect_identical(credits$late_arrival, c(FALSE, FALSE))
    expect_identical(credits$entitled_quantity, c(1, 1))
    expect_identical(credits$cash_delta[match(c("AAA", "BBB"), credits$instrument_id)], c(0.1, 0.2))
    # Both orders of these two effects give the same result.
    cash <- c(1000, 1000, rep((1000 + 0.1) + 0.2, 2))
    original <- ledgr::ledgr_results(bt, "equity")
    expect_identical(original$cash, cash)
    expect_identical(original$equity, cash + 30)
    rebuilt <- ledgr::ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(snapshot))$equity_curve
    expect_identical(rebuilt$cash, original$cash)
    expect_identical(rebuilt$equity, original$equity)
  })
})

# LDG-3089 / LDG-3091: held refused facts used to disappear from fidelity
# and exercised report-only choice counts (archived named regression).
test_that("held refused facts count as unsupported while unheld facts only count as sealed refusals", {
  rows <- rbind(result_cash_fact("paid", "A", 0.5), result_cash_fact("held", "A"),
    result_cash_fact("unheld", "B"))
  facts <- ledgr::ledgr_facts_equity_corporate_actions(rows)
  snapshot <- availability_snapshot(list(A = rep(10, 4), B = rep(20, 4)), families = list(facts),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (strict in c(FALSE, TRUE)) {
    policy <- if (strict) ledgr::ledgr_corporate_actions_strict() else ledgr::ledgr_corporate_actions_research()
    # Strict cash policy would refuse the supported dividend first. Give
    # this refusal test only the two refused facts so quantity is reached.
    source <- if (strict) availability_snapshot(list(A = rep(10, 4), B = rep(20, 4)),
      families = list(ledgr::ledgr_facts_equity_corporate_actions(rows[-1L, ])),
      venue_id = "XNYS", knowledge_time = NULL) else snapshot
    on.exit(ledgr::ledgr_snapshot_close(source), add = TRUE)
    exp <- ledgr::ledgr_experiment(source, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
      corporate_action_policy = policy)
    bt <- ledgr::ledgr_run(exp, run_id = paste0("refused-", strict))
    on.exit(close(bt), add = TRUE)
    report <- summary(bt, what = "actions")
    expect_identical(report$corporate_action_fidelity, "unsupported")
    expect_identical(capture.output(print(report)), ws136_display(paste0("actions-refused-", strict)))
    expect_identical(report$refusal_counts, c(basis_unverified = 1L))
    expect_identical(report$sealed_refusal_counts, c(basis_unverified = 2L))
    for (width in c(48L, 80L, 120L)) {
      withr::with_options(list(width = width), {
        overview <- capture.output(printed <- withVisible(print(bt)))
        expect_identical(printed, list(value = bt, visible = FALSE))
        expect_s3_class(printed$value, "ledgr_backtest")
        for (entry in list(c("Refusal reasons:", "refusal_counts"),
                           c("Sealed refusal reasons:", "sealed_refusal_counts"))) {
          found <- which(overview == entry[[1L]])
          expect_length(found, 1L)
          counts <- report[[entry[[2L]]]]
          expect_identical(overview[found + seq_along(counts)],
                           sprintf("  %s: %d", names(counts), counts))
        }
      })
    }
    expect_identical(report$refusal_entitled_quantity, c(basis_unverified = 2))
    expect_identical(report$choice_counts[["unsupported_quantity.refuse"]], 0L)
    if (strict) {
      expect_identical(summary(bt, what = "completion")$stop_reason, "corporate_action_quantity_refused")
      expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
        "The corporate-action policy blocked an action on A (corporate_action_quantity_refused).", fixed = TRUE)
      expect_identical(report$choice_counts[["unsupported_quantity.report_only"]], 0L)
      expect_identical(ledgr::ledgr_run_info(source, bt$run_id)$pulse_count, 2L)
      d <- ledgr::ledgr_results(bt, "diagnostics")
      expect_identical(d$ts_utc[d$outcome == "stopped"], as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
    } else {
      expect_identical(report$unsupported_facts, 1L)
      expect_identical(report$gross_cash_posted, 1)
      for (object in list(bt, summary(bt))) {
        expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
          "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
      }
      expect_identical(report$choice_counts[["cash_amount.gross"]], 1L)
      expect_identical(report$choice_counts[["cash_posting.effective_close"]], 1L)
      expect_identical(report$choice_counts[["unsupported_quantity.report_only"]], 1L)
    }
    printed <- capture.output(summary(bt))
    expect_match(paste(trimws(printed), collapse = " "),
      "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
    # Both counts are shown: held at entitlement (1) and every sealed refusal (2).
    at <- match(c("Refusal reasons:", "Sealed refusal reasons:"), trimws(printed))
    expect_identical(trimws(printed[at]), c("Refusal reasons:", "Sealed refusal reasons:"))
    expect_identical(trimws(printed[at + 1L]), c("basis_unverified: 1", "basis_unverified: 2"))
    close(bt)
  }
})

test_that("unsupported subtypes and missing effective clocks disclose unrepresented held effects", {
  for (effective in c("2020-01-03 16:00:00", NA_character_)) {
    fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("unsupported", "A", 1,
      subtype = "cash_dividend", effective = effective))
    snapshot <- availability_snapshot(list(A = rep(10, 4)), families = list(fact),
      venue_id = "XNYS", knowledge_time = NULL)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
      corporate_action_policy = ledgr::ledgr_corporate_actions_research())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    report <- summary(bt, what = "actions")
    expect_identical(report$unsupported_facts, 1L)
    expect_identical(report$corporate_action_fidelity, "unsupported")
    expect_identical(report$gross_cash_posted, 0)
    for (object in list(bt, summary(bt))) {
      expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
        "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
    }
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("absent unheld and represented facts have distinct economic event headlines", {
  absent <- result_backtest(list(A = rep(10, 4)), function(ctx, params) ctx$flat())
  expect_identical(summary(absent, what = "actions")$corporate_action_fidelity, "not_supplied")
  for (object in list(absent, summary(absent), summary(absent, what = "actions"))) {
    lines <- capture.output(print(object))
    expect_false(any(grepl("dividends?|distributions?", lines, ignore.case = TRUE)))
    expect_true((if (inherits(object, "ledgr_corporate_action_summary")) "No corporate-action facts were supplied." else
      "No economic events were supplied.") %in% trimws(lines))
    expect_true("Price adjustments are unknown." %in% trimws(lines))
    expect_length(grep("Check whether your price data", lines, fixed = TRUE), 1L)
  }
  fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("dividend", "A", 0.5))
  snapshot <- availability_snapshot(list(A = rep(10, 4)), families = list(fact),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (qty in c(0, 2)) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = qty), cost_basis = c(A = 10)))
    bt <- ledgr::ledgr_run(exp, run_id = paste0("dividend-", qty))
    on.exit(close(bt), add = TRUE)
    report <- summary(bt, what = "actions")
    expect_identical(report$corporate_action_fidelity, if (qty == 0) "none" else "modeled")
    expect_identical(report$gross_cash_posted, qty * 0.5)
    focused <- capture.output(print(report))
    if (qty == 0) expect_true(
      "Economic events: NONE - supplied corporate actions did not affect held instruments" %in% focused)
    expect_length(grep("Check whether your price data", focused, fixed = TRUE), 0L)
    expect_true(any(grepl(if (qty == 0) "Corporate actions supplied. None affected a held instrument." else "Economic events modeled.",
      capture.output(print(bt)), fixed = TRUE)))
    financial <- capture.output(print(summary(bt)))
    annualization <- grep("^Annualization:", financial)
    expect_identical(financial[(annualization + 1L):(annualization + 2L)], c(
      if (qty == 0) "Corporate actions supplied. None affected a held instrument." else
        "Economic events modeled. Configured settlement conventions were exercised.",
      "Price basis split_adjusted (declared)."))
    expect_false(any(c("Warnings", "Data limitations") %in% financial))
    expect_false("Data limitations" %in% capture.output(print(bt)))
    close(bt)
  }
})

test_that("frozen valuation discloses carried exposure and the worthless endpoint bound", {
  snapshot <- availability_snapshot(list(A = c(10, NA, NA, NA), C = rep(1, 4)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "freeze"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  report <- summary(bt, what = "valuation")
  expect_identical(report$valuation_state, "frozen")
  expect_identical(report$stale_instrument_sessions, 1L)
  expect_identical(report$frozen_instrument_sessions, 2L)
  expect_identical(report$longest_stale_age, 1L)
  expect_identical(report$longest_freeze_sessions, 2L)
  expect_identical(report$max_frozen_gross_value, 20)
  # 20 / 120 is not exact in binary floating point.
  expect_equal(report$max_frozen_equity_weight, 1 / 6, tolerance = 1e-14)
  expect_identical(report$frozen_at_end_value, 20)
  # 20 / 120 is not exact in binary floating point.
  expect_equal(report$frozen_at_end_weight, 1 / 6, tolerance = 1e-14)
  # Endpoint division and subtraction round differently from the reduced -1/6.
  expect_equal(report$total_return_if_frozen_worthless, -1 / 6, tolerance = 1e-14)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
  expect_identical(ledgr::ledgr_compute_metrics(bt)$total_return, 0)
  text <- capture.output(print(bt))
  warning <- grep("[Ww]arning|[Aa]ssumption", text)
  expect_true(length(warning) > 0L)
  expect_length(grep("^Valuation: FROZEN", text), 1L)
  expect_length(grep("^Valuation: STALE", text), 1L)
})

test_that("valuation refusal discloses stopped time and holdings without an assumption warning", {
  snapshot <- availability_snapshot(list(A = c(10, NA, NA, NA), C = rep(1, 4)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  report <- summary(bt, what = "valuation")
  expect_identical(report$valuation_stop_reason, "valuation_horizon_exhausted")
  expect_identical(report$valuation_stop_ts_utc, as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
  expect_identical(report$valuation_stop_instruments, "A")
  expect_output(print(bt), "Valuation stopped on 2020-01-03 16:00:00.", fixed = TRUE)
  for (printer in list(print, summary)) {
    output <- capture.output(printer(bt))
    expect_false(any(grepl("Valuation: (CURRENT|FROZEN)", output)))
    expect_length(grep("Valuation: STALE", output, fixed = TRUE), 1L)
  }
  expect_length(ledgr:::ledgr_result_assumption_warning(report, summary(bt, what = "actions")), 0L)
})

# LDG-3204: late JSON fields were previously lost by probing only the first
# 100 rows (archived LTB-0553, test-fold-finalisation.R named defect).
test_that("terminal fields after a hundred cash events retain non-midnight mark-source time", {
  at <- as.POSIXct("2020-01-04 16:00:00", tz = "UTC")
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "A", effective_from = at,
    knowledge_time = at - 1, assertion = "known_inactive", terminal_event = "bankruptcy"))
  snapshot <- availability_snapshot(list(A = c(10, NA, NA, NA), C = rep(1, 4)), families = list(lifetime),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "UPDATE ledger_events SET event_seq = 102 WHERE event_type = 'DISPOSITION'")
  # The disposition's position anchor names its ledger event (codec rule 2),
  # so the renumbered event takes its anchor along.
  expect_equal(DBI::dbExecute(con, "UPDATE run_diagnostic_anchors SET event_seq = 102 WHERE phase = 1"), 1)
  padding <- ledgr:::ledgr_accounting_rows(event_id = paste0("padding-", 2:101), run_id = bt$run_id,
    ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"), event_type = "CASHFLOW", instrument_id = "A",
    fee = 0, cash_delta = 0, position_delta = 0, source = "corporate_action_cash",
    source_fact_id = paste0("cash-", 2:101), entitled_quantity = 0, gross_cash_per_parent_unit = 1,
    amount_policy_id = "amount", posting_policy_id = "posting", late_arrival = FALSE,
    affected_marked_exposure = 0, event_seq = 2:101)
  DBI::dbAppendTable(con, "ledger_events", padding)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  terminal <- ledger[ledger$event_type == "DISPOSITION", ]
  expect_identical(terminal$mark_source_ts_utc, as.POSIXct("2020-01-04 16:00:00", tz = "UTC"))
  report <- summary(bt, what = "actions")
  expect_identical(report$terminal_outcomes$assumption_label, "default: assumed worthless")
  expect_identical(unlist(report$terminal_outcomes[1L, c("source", "terminal_event", "matched_label", "choice",
    "assumption")]), c(source = "lifetime_terminal", terminal_event = "bankruptcy", matched_label = "default",
    choice = "write_off", assumption = "default"))
  expect_identical(report$terminal_outcomes$price, 0)
  expect_identical(report$terminal_outcomes$proceeds, 0)
  expect_identical(report$terminal_outcomes$realized_model_pnl, -20)
  expect_no_error(ledgr::ledgr_run_info(snapshot, bt$run_id))
  expect_no_error(ledgr::ledgr_compute_metrics(bt))
})

test_that("cash refusal stops at the effective pulse without posting the dividend", {
  fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("refused-cash", "A", 0.5))
  snapshot <- availability_snapshot(list(A = rep(10, 4)), families = list(fact))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (policy in list(ledgr::ledgr_corporate_actions(cash_amount = "refuse"),
    ledgr::ledgr_corporate_actions(cash_posting = "refuse"))) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
      corporate_action_policy = policy, cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    completion <- summary(bt, what = "completion")
    expect_identical(completion$completion_status, "INCOMPLETE")
    expect_identical(completion$stop_reason, "corporate_action_cash_refused")
    expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
      "The corporate-action policy blocked a cash settlement for", fixed = TRUE)
    expect_identical(completion$affected_instrument_ids, "A")
    expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 2L)
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
    ledger <- ledgr::ledgr_results(bt, "ledger")
    expect_identical(ledger$source, "opening_position")
    expect_identical(ledger$cash_delta, 0)
    stopped <- ledgr::ledgr_results(bt, "diagnostics")
    stopped <- stopped[stopped$outcome == "stopped", ]
    expect_identical(stopped$ts_utc, as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
    expect_identical(stopped$stage, "valuation")
    close(bt)
  }
})

test_that("strict unsupported facts with no effective clock only count and never stop", {
  fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("undated", "A", 1,
    subtype = "cash_dividend", effective = NA_character_))
  snapshot <- availability_snapshot(list(A = rep(10, 4)), families = list(fact))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    corporate_action_policy = ledgr::ledgr_corporate_actions_strict(), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  report <- summary(bt, what = "actions")
  expect_identical(report$unsupported_facts, 1L)
  expect_identical(report$corporate_action_fidelity, "unsupported")
  expect_identical(report$choice_counts[["unsupported_quantity.refuse"]], 0L)
  expect_identical(summary(bt, what = "completion")$completion_status, "DONE")
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
  expect_identical(ledgr::ledgr_results(bt, "ledger")$source, "opening_position")
})

test_that("terminal mark refusal prints only STOPPED and assumed terminals warn before metrics", {
  for (missing in c(FALSE, TRUE)) local({
    snapshot <- availability_snapshot(list(A = if (missing) c(10, NA, NA) else c(10, 12, 14), C = rep(1, 3)),
      families = list(availability_terminal("A")))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    report <- summary(bt, what = "valuation")
    corporate <- summary(bt, what = "actions")
    if (missing) {
      expect_identical(report$valuation_stop_reason, "terminal_mark_unavailable")
      expect_identical(report$valuation_stop_ts_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
      expect_identical(report$valuation_stop_instruments, "A")
    } else {
      expect_identical(corporate$choice_counts[["held_terminal_position.last_permissible"]], 1L)
      expect_identical(corporate$choice_counts[["held_terminal_position.refuse"]], 0L)
    }
    for (printer in list(print, summary)) {
      output <- capture.output(printer(bt))
      if (missing) {
        expect_length(grep("^Valuation stopped on 2020-01-02 16:00:00[.]$", output), 1L)
        expect_match(paste(trimws(output), collapse = " "),
          "The price needed to settle A was unavailable (terminal_mark_unavailable).", fixed = TRUE)
        expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", output)))
      } else {
        warning <- grep("[Ww]arning|[Aa]ssumption", output)
        metrics <- grep("Metrics|Total Return", output)
        expect_gt(length(warning), 0L)
        expect_lt(min(warning), min(metrics))
        expect_true(any(grepl("held_terminal_position", output, fixed = TRUE)))
      }
    }
  })
})

test_that("clean and settlement-only results do not warn and bar-native output omits valuation", {
  for (kind in c("bar_native", "clean", "settlement")) local({
    action <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("settled", "A", 1, subtype = "cash_acquisition"))
    snapshot <- availability_snapshot(list(A = rep(10, 4)),
      sessions = if (kind == "bar_native") NULL else availability_sessions(),
      families = if (kind == "settlement") list(action) else list())
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    report <- summary(bt, what = "valuation")
    corporate <- summary(bt, what = "actions")
    expect_identical(report$valuation_state, if (kind == "bar_native") "not_applicable" else "current")
    expect_length(ledgr:::ledgr_result_assumption_warning(report, corporate), 0L)
    for (printer in list(print, summary)) {
      output <- capture.output(printer(bt))
      expect_identical(grep("warning|assum", output[output != "Warnings"], ignore.case = TRUE, value = TRUE), character())
      if (kind == "bar_native") expect_false(any(grepl("[Vv]aluation", output)))
    }
    if (kind == "settlement") {
      printed_actions <- capture.output(printed <- withVisible(print(corporate)))
      expect_identical(printed_actions, ws136_display("actions-settlement"))
      expect_identical(printed, list(value = corporate, visible = FALSE))
      expect_false(any(grepl("assumed worthless|assumption-backed", printed_actions)))
      expect_identical(corporate$terminal_outcomes$assumption, "evidence")
      expect_identical(corporate$choice_counts[["cash_posting.effective_close"]], 0L)
    }
  })
})

test_that("corporate-action time tokens preserve UTC seconds before and after the epoch and empty shape", {
  # LDG-3093 retains the vector formatter's values; statement counts retire.
  times <- as.POSIXct(c("1969-12-31 23:59:59", "2020-06-01 09:30:45"), tz = "UTC")
  expect_identical(ledgr:::ledgr_corporate_action_time_tokens(times),
    c("1969-12-31T23:59:59Z", "2020-06-01T09:30:45Z"))
  expect_identical(ledgr:::ledgr_corporate_action_time_tokens(as.POSIXct(character(), tz = "UTC")), character())
  expect_error(ledgr:::ledgr_corporate_action_time_tokens(as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")),
    "could not be converted to UTC", class = "ledgr_invalid_pulse_context")
})

test_that("frozen warnings have no materiality threshold and precede metrics", {
  snapshot <- availability_snapshot(list(A = c(10, NA, NA), C = rep(1, 3)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 1e12, positions = c(A = 0.001), cost_basis = c(A = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "freeze"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  report <- summary(bt, what = "valuation")
  expect_identical(report$frozen_at_end_value, 0.01)
  warning <- ledgr:::ledgr_result_assumption_warning(report, summary(bt, what = "actions"))
  expect_true(length(warning) > 0L)
  expect_match(paste(warning, collapse = " "), "exhausted|valuation")
  output <- capture.output(summary(bt))
  warnings <- grep("[Ww]arning|[Aa]ssumption", output)
  metrics <- grep("Metrics|Total Return", output)
  expect_true(length(warnings) > 0L && length(metrics) > 0L)
  expect_lt(min(warnings), min(metrics))
})

test_that("the economic key orders credits before a cash-sensitive decision", {
  x <- rbind(result_cash_fact("a", "AAA", .01), result_cash_fact("z", "AAA", .12))
  x$source <- "fixture"
  f <- ledgr::ledgr_facts_equity_corporate_actions(x[2:1, ])
  s <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)), list(f))
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  e <- ledgr::ledgr_experiment(s, function(ctx, params) if (ctx$cash > 1.13) ctx$flat() else ctx$hold(),
    opening = ledgr::ledgr_opening(1, positions = c(AAA = 1, BBB = 1), cost_basis = c(AAA = 10, BBB = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(e, seed = 8L)
  on.exit(close(bt), add = TRUE)
  rows <- ledgr::ledgr_results(bt, "ledger")
  expect_identical(rows$cash_delta[rows$source %in% "corporate_action_cash"], c(.01, .12))
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(tail(equity$positions_value, 1), 20)
  expect_identical(tail(equity$cash, 1), (1 + .01) + .12)
  expect_identical(ledgr::ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(s))$equity_curve$cash, equity$cash)
})

test_that("corporate-action knowledge assumptions follow the sealed header through the displays", {
  notice <- "Corporate actions: some knowledge times were assumed from event dates."
  for (kind in c("assumed", "evidenced", "missing", "declared", "absent")) local({
    row <- result_cash_fact("dividend", "AAA", 1)
    if (kind %in% c("assumed", "missing", "declared")) row$knowledge_time[] <- NA
    if (kind == "missing") {
      row$effective_time[] <- row$entitlement_time[] <- NA
      row$complete <- FALSE
      row$refusal_reason <- "basis_unverified"
    }
    facts <- if (kind == "absent") list() else list(ledgr::ledgr_facts_equity_corporate_actions(row))
    snapshot <- availability_snapshot(list(AAA = rep(10, 4)), families = facts,
      sessions = if (kind == "declared") availability_sessions() else NULL, knowledge_time = NULL)
    withr::defer(ledgr::ledgr_snapshot_close(snapshot))
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    withr::defer(close(bt))
    show <- function(x) paste(trimws(capture.output(print(x))), collapse = " ")
    shown <- show(bt)
    financial <- summary(bt)
    focused <- summary(bt, what = "actions")
    expect_identical(focused$knowledge_assumed, kind %in% c("assumed", "declared"))
    expect_identical(grepl(notice, show(focused), fixed = TRUE), focused$knowledge_assumed)
    for (lines in c(shown, show(financial))) {
      mentions <- regmatches(lines, gregexpr(notice, lines, fixed = TRUE))[[1L]]
      expect_length(mentions, if (kind == "assumed") 1L else 0L)
      if (kind == "declared") {
        expect_length(regmatches(lines, gregexpr("equity_corporate_actions (knowledge assumed effective)", lines,
          fixed = TRUE))[[1L]], 1L)
      }
    }
    if (kind == "assumed") {
      reopen <- ledgr::ledgr_run_open(snapshot, bt$run_id)
      withr::defer(close(reopen))
      expect_identical(show(reopen), shown)
      expect_identical(show(summary(reopen)), show(financial))
      saved <- tempfile()
      saveRDS(financial, saved)
      testthat::with_mocked_bindings(
        expect_identical(show(readRDS(saved)), show(financial)),
        ledgr_backtest_read_connection = function(...) stop("offline print opened a connection"),
        .package = "ledgr")
    }
  })
})

test_that("undeclared adjustments warn about double counting only for credited corporate cash", {
  facts <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("dividend", "AAA", 1))
  snapshot <- availability_snapshot(families = list(facts), sessions = NULL, price_basis = NULL)
  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
  for (quantity in c(0, 2)) {
    opening <- if (quantity == 0) ledgr::ledgr_opening(100) else
      ledgr::ledgr_opening(100, positions = c(AAA = quantity), cost_basis = c(AAA = 10))
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = opening, cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    withr::defer(close(bt))
    financial <- summary(bt)
    expect_identical(financial$actions$price_basis, "undeclared")
    expect_identical(financial$actions$gross_cash_posted, quantity)
    for (object in list(bt, financial, financial$actions)) {
      lines <- trimws(capture.output(print(object)))
      expect_true("Price adjustments are unknown." %in% lines)
      expect_length(grep("Check whether your price data", lines, fixed = TRUE), 1L)
      expect_false("No economic events were supplied." %in% lines)
      expect_identical("If prices already include the credited cash, returns may count it twice." %in% lines,
        quantity != 0)
    }
  }
})
