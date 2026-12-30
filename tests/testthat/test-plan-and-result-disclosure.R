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
  expect_output(print(bt), "Point in time:", fixed = TRUE)
  expect_output(print(bt), "valuation stale-mark horizon 5 sessions (default)", fixed = TRUE)
  expect_output(print(bt), "History policy:", fixed = TRUE)
  expect_output(print(summary(bt)), "History Policy", fixed = TRUE)
  expect_output(print(summary(bt)), "Stale-mark horizon:", fixed = TRUE)
  # The marker follows the value: a declared two-session horizon is not the default.
  declared <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
    valuation_policy = ledgr::ledgr_valuation_stale(2))
  a <- ledgr::ledgr_experiment_plan(declared)$assumptions
  expect_false(a$default[a$setting == "valuation.max_sessions"])
  two <- ledgr::ledgr_run(declared, run_id = "declared-horizon")
  on.exit(close(two), add = TRUE)
  expect_false(summary(two, what = "valuation")$max_sessions_default)
  expect_output(print(two), "valuation stale-mark horizon 2 sessions (declared)", fixed = TRUE)
  for (width in c(48L, 80L, 120L)) {
    for (case in list(list(bt, "5 sessions (default)"), list(two, "2 sessions (declared)"))) {
      shown <- withr::with_options(list(width = width), capture.output(print(case[[1L]])))
      entry <- shown[seq.int(grep("^Point in time:", shown), grep("^History policy:", shown) - 1L)]
      expect_match(paste(trimws(entry), collapse = " "), paste("valuation stale-mark horizon", case[[2L]]), fixed = TRUE)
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
    summarized <- utils::capture.output(summary(bt))
    for (width in c(48L, 80L, 120L)) {
      point_in_time <- if (is.character(universe)) {
        switch(as.character(width),
          "48" = c(
            "Point in time: fixed basket (the snapshot's",
            "  membership facts are not applied); valuation",
            "  stale-mark horizon 5 sessions (default)"
          ),
          "80" = c(
            "Point in time: fixed basket (the snapshot's membership facts are not applied);",
            "  valuation stale-mark horizon 5 sessions (default)"
          ),
          "120" = c(
            "Point in time: fixed basket (the snapshot's membership facts are not applied); valuation stale-mark horizon 5 sessions",
            "  (default)"
          )
        )
      } else {
        switch(as.character(width),
          "48" = c(
            "Point in time: membership rule 'U'; valuation",
            "  stale-mark horizon 5 sessions (default)"
          ),
          "80" = c(
            "Point in time: membership rule 'U'; valuation stale-mark horizon 5 sessions",
            "  (default)"
          ),
          "120" = "Point in time: membership rule 'U'; valuation stale-mark horizon 5 sessions (default)"
        )
      }
      expected <- c(
        if (width == 48L) {
          c(
            run_id,
            "DONE 2020-01-01 16:00:00 to 2020-01-04 16:00:00",
            "  UTC"
          )
        } else {
          paste(run_id, "| DONE 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC")
        },
        "0 cash refusals (insufficient_cash)",
        "",
        "Opening Cash: $100.00",
        "Final Equity: $100.00",
        "Total Return: 0.00%",
        "Max Drawdown: 0.00%",
        "Closed Trades: 0",
        "",
        if (width == 48L) {
          c(
            "Economic events: NOT SUPPLIED - returns may omit",
            "  distributions"
          )
        } else {
          "Economic events: NOT SUPPLIED - returns may omit distributions"
        },
        "Price basis: split_adjusted (declared)",
        if (width == 48L) {
          c(
            "Valuation: CURRENT - every held mark was a",
            "  current close"
          )
        } else {
          "Valuation: CURRENT - every held mark was a current close"
        },
        point_in_time,
        switch(as.character(width),
          "48" = c(
            "History policy: price carry 5 sessions",
            "  (default); output carry off (default); segment",
            "  limit 4 per fact, at least 16 (default)"
          ),
          "80" = c(
            "History policy: price carry 5 sessions (default); output carry off (default);",
            "  segment limit 4 per fact, at least 16 (default)"
          ),
          "120" = c(
            "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
            "  (default)"
          )
        ),
        "",
        "Execution Clock: declared_sessions",
        "Sizing coverage (pooled): N/A",
        "Final actual invested exposure: 0.00%",
        switch(as.character(width),
          "48" = c(
            "Sizing intent coverage: unavailable (raw",
            "  quantity targets)",
            "Metric Calendar: US equity daily (default) (252",
            "  days/year * 1 bars/day = 252 bars/year)"
          ),
          "80" = c(
            "Sizing intent coverage: unavailable (raw quantity targets)",
            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
            "  bars/year)"
          ),
          "120" = c(
            "Sizing intent coverage: unavailable (raw quantity targets)",
            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
          )
        ),
        "",
        "Use summary(bt) for metrics and evidence"
      )
      wrapped <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
      expect_identical(wrapped, expected)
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
  outputs <- list(experiment = utils::capture.output(print(exp)), plan = utils::capture.output(print(plan)),
    print = utils::capture.output(print(bt)), summary = trimws(utils::capture.output(summary(bt))))
  clock <- c(experiment = "^Clock:\\s+bar_native$", plan = "^Execution clock: bar_native$",
    print = "^Execution Clock:\\s+bar_native$", summary = "^Execution Clock:\\s+bar_native$")
  for (surface in names(outputs)) {
    expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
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
  expect_output(print(bt), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
  expect_output(print(bt), "Strategy schedule: explicit dates (2)", fixed = TRUE)
  for (width in c(48L, 80L, 120L)) {
    shown <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
    expect_identical(grep("^(Strategy schedule:|Decision pulses:)", shown, value = TRUE),
      c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
    expect_lt(which(startsWith(shown, "Economic events:")), which(startsWith(shown, "Strategy schedule:")))
    expect_lt(which(startsWith(shown, "Decision pulses:")), which(startsWith(shown, "Metric Calendar:")))
  }
  expect_output(print(summary(bt)), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
  expect_output(print(summary(bt)), "Strategy schedule: explicit dates (2)", fixed = TRUE)
  expect_output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)), "Strategy schedule:", fixed = TRUE)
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
  printed <- utils::capture.output(print(gated))
  expect_false(any(grepl("Strategy schedule:|Decision pulses:", printed)))
  expect_error(ledgr::ledgr_schedule_due(list(), rule), "strategy context", class = "ledgr_invalid_strategy_schedule")
})
