# contracts.md#contract-availability-disclosure
# References: literal family states, default flags and contracted print lines.

test_that("plans disclose effective defaults and assumptions without invoking a strategy or writing a run", {
  assumed <- availability_sessions(knowledge = "assume_effective")
  snapshot <- availability_snapshot(sessions = assumed)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("plan invoked strategy"),
    opening = ledgr::ledgr_opening(cash = 1234, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), history_policy = ledgr::ledgr_history_policy(price_carry = 2L),
    corporate_action_policy = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(bankruptcy = "write_off", default = "last_mark")))
  plan <- ledgr::ledgr_experiment_plan(exp)
  expect_identical(plan$checks$status, c("omitted", "assumption_backed", "omitted", "omitted"))
  expect_identical(plan$checks$assumption_reasons[plan$checks$family == "sessions"], "knowledge_assume_effective")
  a <- plan$assumptions
  expect_identical(a$value[a$setting == "valuation.max_sessions"], "5")
  expect_identical(a$default[a$setting == "valuation.max_sessions"], TRUE)
  expect_identical(a$value[a$setting == "history.price_carry"], "2 sessions")
  expect_identical(a$default[a$setting == "history.price_carry"], FALSE)
  expect_identical(a$setting[startsWith(a$setting, "held_terminal_position.")],
    c("held_terminal_position.bankruptcy", "held_terminal_position.default"))
  expect_output(print(plan), "Valuation:", fixed = TRUE)
  expect_output(print(exp), "History:", fixed = TRUE)
  expect_output(print(exp), "cash=1234, positions=1", fixed = TRUE)
  expect_output(print(exp), "Costs:       supplied; ledgr cost model: zero cost", fixed = TRUE)
  # Quantity steps: whole units are stated as the default; a fractional
  # declaration lists its instruments and decimal steps in ID order. The
  # printed disclosure adds that the steps govern only the sizing verbs: raw
  # and risk targets stay literal (contract-availability-targets).
  scope <- "Steps govern the sizing verbs; raw and risk targets stay literal."
  expect_identical(plan$quantity_step, "Quantity steps: whole units (default).")
  expect_output(print(plan), "Quantity steps: whole units (default).", fixed = TRUE)
  expect_output(print(exp), "Quantity steps: whole units (default).", fixed = TRUE)
  for (shown in list(capture.output(print(plan)), capture.output(print(exp)))) {
    at <- match("Quantity steps: whole units (default).", shown)
    expect_identical(shown[[at + 1L]], scope)
  }
  stepped <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("plan invoked strategy"),
    opening = ledgr::ledgr_opening(cash = 1234), cost_model = ledgr::ledgr_cost_zero(),
    quantity_step = c(AAA = 1e-5))
  expect_identical(ledgr::ledgr_experiment_plan(stepped)$quantity_step,
    c("Quantity steps: AAA 0.00001.", "Unlisted instruments: whole units."))
  expect_output(print(ledgr::ledgr_experiment_plan(stepped)), scope, fixed = TRUE)
  expect_output(print(stepped), "Quantity steps: AAA 0.00001.", fixed = TRUE)
  expect_output(print(ledgr::ledgr_experiment_plan(stepped)), "Unlisted instruments: whole units.", fixed = TRUE)
  expect_equal(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

test_that("results disclose assumed session knowledge and mark defaults by value", {
  snapshot <- availability_snapshot(sessions = availability_sessions(knowledge = "assume_effective"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
    valuation_policy = ledgr::ledgr_valuation_stale(5))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  v <- summary(bt, what = "valuation")
  expect_identical(v$assumption_backed_families, "sessions")
  expect_match(paste(v$assumption_reasons, collapse = " "), "knowledge_assume_effective", fixed = TRUE)
  expect_true(v$max_sessions_default)
  expect_true(all(v$history_policy$default))
  expect_output(print(bt), "Assumption-backed facts: sessions (knowledge assumed effective)", fixed = TRUE)
  expect_identical(capture.output(print(v)), ws136_display("valuation-assumed"))
  # The marker follows the value: a declared two-session horizon is not the default.
  declared <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
    valuation_policy = ledgr::ledgr_valuation_stale(2))
  a <- ledgr::ledgr_experiment_plan(declared)$assumptions
  expect_false(a$default[a$setting == "valuation.max_sessions"])
  two <- ledgr::ledgr_run(declared, run_id = "declared-horizon")
  on.exit(close(two), add = TRUE)
  expect_false(summary(two, what = "valuation")$max_sessions_default)
  expect_identical(capture.output(print(summary(two, what = "valuation"))), ws136_display("valuation-declared"))
  for (width in c(48L, 80L, 120L)) {
    for (run in list(bt, two)) {
      valuation <- summary(run, what = "valuation")
      focused <- withr::with_options(list(width = width), capture.output(print(valuation)))
      expect_identical(focused, ws136_display(if (identical(run$run_id, two$run_id)) {
        "valuation-declared"
      } else {
        "valuation-assumed"
      }))
      shown <- withr::with_options(list(width = width), capture.output(print(run)))
      at <- grep("^  Assumption-backed facts:", shown)
      expect_length(at, 1L)
      through <- at - 2L + match("", shown[at:length(shown)])
      expect_identical(paste(trimws(shown[at:through]), collapse = " "),
        "Assumption-backed facts: sessions (knowledge assumed effective)")
      expect_lt(match("Data limitations", shown), at)
    }
  }
})

test_that("results name a membership universe and show no assumption label when every applied fact is evidenced", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12, 13)), families = list(availability_membership(list("AAA"))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (universe in list(ledgr::ledgr_universe_members("U"), "AAA")) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = universe,
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    run_id <- if (is.character(universe)) "fixed" else "members"
    bt <- ledgr::ledgr_run(exp, run_id = run_id)
    v <- summary(bt, what = "valuation")
    summarized <- utils::capture.output(print(v))
    expect_identical(summarized, ws136_display(paste0("valuation-", run_id)))
    expect_match(grep("^  Universe:", summarized, value = TRUE),
      if (is.character(universe)) "fixed basket (the snapshot\u0027s membership facts are not applied)" else "membership rule \u0027U\u0027", fixed = TRUE)
    for (width in c(48L, 80L, 120L)) {
      expected <- c(paste(run_id, "| DONE"), if (width == 48L) c(
        "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC",
        "",
        "Initial Equity         $100.00",
        "Final Equity           $100.00",
        "",
        "Total Return              0.00%",
        "Annualized Return         0.00%",
        "Max Drawdown              0.00%",
        "Sharpe Ratio                N/A",
        "",
        "Closed Trades             0",
        "",
        "Price basis split_adjusted (declared).",
        "",
        "Data limitations",
        "  No economic events were supplied.",
        "",
        "  Check whether your price data captures all",
        "  relevant economic events before interpreting",
        "  returns.",
        "",
        "Use summary(bt) for metrics and evidence."
      ) else c(
        "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC",
        "",
        "Initial Equity         $100.00",
        "Final Equity           $100.00",
        "",
        "Total Return              0.00%",
        "Annualized Return         0.00%",
        "Max Drawdown              0.00%",
        "Sharpe Ratio                N/A",
        "",
        "Closed Trades             0",
        "",
        "Price basis split_adjusted (declared).",
        "",
        "Data limitations",
        "  No economic events were supplied.",
        "",
        if (width == 80L) c("  Check whether your price data captures all relevant economic events before",
          "  interpreting returns.") else
          "  Check whether your price data captures all relevant economic events before interpreting returns.",
        "",
        "Use summary(bt) for metrics and evidence."
      ))
      wrapped <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
      expect_identical(wrapped, expected)
      expect_false(any(grepl("assumption", wrapped, ignore.case = TRUE)))
      expect_false(any(grepl("assumption-backed", wrapped, ignore.case = TRUE)))
    }
    close(bt)
    if (is.character(universe)) {
      expect_identical(v[c("universe_kind", "universe_id")], list(universe_kind = "fixed", universe_id = NA_character_))
    } else {
      expect_identical(v[c("universe_kind", "universe_id")], list(universe_kind = "membership", universe_id = "U"))
    }
    expect_true(v$membership_declared)
    # Sessions and membership both carry supplied knowledge times.
    expect_identical(v$assumption_backed_families, character())
    expect_identical(v$assumption_reasons, character())
    expect_false(any(grepl("assumption-backed", summarized, ignore.case = TRUE)))
    financial <- capture.output(print(summary(bt)))
    expect_identical(grep("assumption-backed", financial, ignore.case = TRUE, value = TRUE), character())
  }
})

test_that("bar-native results, experiments and plans disclose their clock and no history policy", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  plan <- ledgr::ledgr_experiment_plan(exp)
  expect_false(any(startsWith(plan$assumptions$setting, "history.")))
  bt <- ledgr::ledgr_run(exp, run_id = "bar-native")
  on.exit(close(bt), add = TRUE)
  expect_identical(capture.output(print(summary(bt, what = "sizing"))), ws136_display("sizing-raw"))
  outputs <- list(experiment = utils::capture.output(print(exp)), plan = utils::capture.output(print(plan)),
    print = utils::capture.output(print(bt)), summary = trimws(utils::capture.output(summary(bt))))
  clock <- c(experiment = "^Clock:\\s+bar_native$", plan = "^Execution clock: bar_native$",
    summary = "^Execution Clock:\\s+bar_native$")
  for (surface in names(outputs)) {
    if (surface == "print") {
      expect_false(any(grepl("^Execution Clock:", outputs[[surface]])))
    } else {
      expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
    }
    expect_false(any(grepl("^History( policy| Policy)?:?", outputs[[surface]])), label = surface)
    expect_false(any(grepl("Price carry|Output carry|Segment limit", outputs[[surface]])), label = surface)
  }
})

test_that("outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse", {
  snapshot <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  dates <- as.Date(c("2020-01-02", "2020-01-04"))
  rule <- ledgr::ledgr_schedule_dates(dates)
  outer <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), schedule = rule,
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_output(print(outer), "Strategy schedule: explicit dates (2)", fixed = TRUE)
  plan <- ledgr::ledgr_experiment_plan(outer)
  expect_identical(plan$strategy_schedule, rule)
  expect_output(print(plan), "Strategy schedule: explicit dates (2)", fixed = TRUE)
  bt <- ledgr::ledgr_run(outer)
  on.exit(close(bt), add = TRUE)
  # Two declared dates are due, including the terminal callback.
  for (width in c(48L, 80L, 120L)) {
    for (shown in withr::with_options(list(width = width),
      list(capture.output(print(bt)), capture.output(print(summary(bt)))))) {
      expect_length(grep("^(Strategy schedule:|Decision pulses:)", shown), 0L)
    }
  }
  info <- capture.output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)))
  expect_identical(grep("^(Strategy schedule:|Decision pulses:)", info, value = TRUE),
    c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
  con <- ledgr:::get_connection(snapshot)
  corrupt_schedule <- function(table, field, damage) {
    query <- paste("SELECT", field, "FROM", table, "WHERE run_id = ?")
    original <- DBI::dbGetQuery(con, query, params = list(bt$run_id))[[field]][[1L]]
    update <- paste("UPDATE", table, "SET", field, "= ? WHERE run_id = ?")
    DBI::dbExecute(con, update, params = list(damage, bt$run_id))
    on.exit(DBI::dbExecute(con, update, params = list(original, bt$run_id)))
    expect_error(print(bt), class = "ledgr_schedule_identity_mismatch")
  }
  corrupt_schedule("run_telemetry", "scheduled_skip_count", -1L)
  corrupt_schedule("run_provenance", "schedule_hash", "damaged")
  inner <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    schedule <- ledgr::ledgr_schedule_dates(params$dates)
    # Querying twice cannot consume a schedule event.
    due <- ledgr::ledgr_schedule_due(ctx, schedule)
    again <- ledgr::ledgr_schedule_due(ctx, schedule)
    targets <- ctx$flat()
    targets["AAA"] <- if (due && again) 1 else 0
    targets
  }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  err <- expect_error(ledgr::ledgr_run(inner, params = list(rule = rule)),
    class = "ledgr_invalid_parameter_value")
  expect_identical(err$path, 'params[["rule"]]')
  gated <- ledgr::ledgr_run(inner, params = list(dates = dates))
  on.exit(close(gated), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, gated$run_id)$params, list(dates = dates))
  decisions <- ledgr::ledgr_results(gated, "diagnostics")
  decisions <- decisions[decisions$stage == "decision", ]
  expect_equal(decisions$target, c(0, 1, 0, 1), tolerance = 0)
  printed <- utils::capture.output(print(ledgr::ledgr_run_info(snapshot, gated$run_id)))
  expect_false(any(grepl("Strategy schedule:|Decision pulses:", printed)))
  expect_error(ledgr::ledgr_schedule_due(list(), rule), "strategy context", class = "ledgr_invalid_strategy_schedule")
})
