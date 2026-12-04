# contracts.md#contract-availability-valuation
# References: hand cash/quantity/mark arithmetic and exact terminal labels.

test_that("stale marks freeze after the horizon without cash or quantity changes and a fresh bar resumes valuation", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_equal(equity$cash, rep(100, 4), tolerance = 0)
  expect_equal(equity$positions_value, c(20, 20, 20, 24), tolerance = 0)
  expect_equal(equity$equity, c(120, 120, 120, 124), tolerance = 0)
  expect_equal(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_false(any(ledger$event_type %in% c("FILL", "DISPOSITION")))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  frozen <- d[d$reason_code == "valuation_frozen" & d$stage == "valuation", ]
  expect_identical(frozen$instrument_id, "AAA")
  expect_identical(frozen$mark_age, 2L)
  expect_identical(frozen$mark_source, "frozen_close")
  expect_true(any(d$reason_code == "valuation_freeze_exited"))
  expect_identical(ledgr::ledgr_run_completion(bt)$completion_status, "DONE")
})

test_that("a current-only refusing horizon stops at the first missing close with its valued prefix", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- ledgr::ledgr_run_completion(bt)
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  expect_identical(completion$affected_instrument_ids, "AAA")
  expect_identical(completion$achieved_end_utc, as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  stopped <- d[d$outcome == "stopped", ]
  expect_identical(stopped$mark_age, 1L)
  expect_false(any(d$reason_code == "valuation_frozen"))
  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, 120, tolerance = 0)
})

test_that("a holding without any observed mark stops incomplete rather than inventing a frozen price", {
  snapshot <- availability_snapshot(list(AAA = rep(NA_real_, 4), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- ledgr::ledgr_run_completion(bt)
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_true(all(is.na(d$mark_age[d$outcome == "stopped"])))
  expect_equal(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
})

# LDG-2955: exact label selection and haircut arithmetic on one pulse.
test_that("terminal labels match exactly and the default haircut posts one disposition per holding before decisions", {
  lifetime <- availability_terminal(c("AAA", "BBB"), label = c("bankruptcy", "Bankruptcy"))
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 14, 16), BBB = c(20, 24, 28, 32)), families = list(lifetime))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  policy <- ledgr::ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "write_off", default = "haircut"),
    haircut = 0.25)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2, BBB = 4), cost_basis = c(AAA = 10, BBB = 20)),
    corporate_action_policy = policy, cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  dispositions <- ledger[ledger$event_type == "DISPOSITION", ]
  expect_identical(dispositions$instrument_id, c("AAA", "BBB"))
  expect_equal(dispositions$price, c(0, 24 * 0.75), tolerance = 0)
  expect_equal(dispositions$position_delta, c(-2, -4), tolerance = 0)
  expect_equal(dispositions$cash_delta, c(0, 72), tolerance = 0)
  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, c(200, 172, 172, 172), tolerance = 0)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  decision <- d[d$stage == "decision" & d$ts_utc == as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), ]
  expect_equal(decision$position_before, c(0, 0), tolerance = 0)
  expect_identical(ledgr::ledgr_run_completion(bt)$completion_status, "DONE")
})

test_that("unlabeled inactivity and an unavailable terminal mark stop before any terminal transaction", {
  for (label in c("", "bankruptcy")) {
    snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)),
      families = list(availability_terminal(label = label)))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    completion <- ledgr::ledgr_run_completion(bt)
    expect_identical(completion$completion_status, "INCOMPLETE")
    expect_identical(completion$stop_reason,
      if (label == "") "terminal_settlement_unsupported" else "terminal_mark_unavailable")
    ledger <- ledgr::ledgr_results(bt, "ledger")
    expect_false(any(ledger$event_type == "DISPOSITION"))
    expect_equal(nrow(ledgr::ledgr_results(bt, "equity")), 1L)
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("frozen terminals use fallbacks only for mark-dependent choices and explicit last_mark ignores mark age", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    families = list(availability_terminal(day = 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  cases <- list(
    list(choice = "last_permissible", fallback = "write_off", price = 0),
    list(choice = "haircut", fallback = "last_mark", price = 10),
    list(choice = "last_mark", fallback = "refuse", price = 10),
    list(choice = "write_off", fallback = "last_mark", price = 0),
    list(choice = "refuse", fallback = "last_mark", price = NA_real_))
  for (case in cases) {
    policy <- ledgr::ledgr_corporate_actions(held_terminal_position = case$choice,
      frozen_terminal_position = case$fallback, haircut = if (case$choice == "haircut") 0.5 else NULL)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(1), corporate_action_policy = policy,
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposition <- ledger[ledger$event_type == "DISPOSITION", ]
    if (is.na(case$price)) {
      expect_equal(nrow(disposition), 0L)
      expect_identical(ledgr::ledgr_run_completion(bt)$stop_reason, "terminal_settlement_unsupported")
    } else {
      expect_equal(disposition$price, case$price, tolerance = 0)
      expect_equal(disposition$cash_delta, 2 * case$price, tolerance = 0)
      expect_equal(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 100 + 2 * case$price, tolerance = 0)
    }
    close(bt)
  }
})

test_that("scheduled settlement evidence preempts modeled writeoffs and a refused settlement blocks the lifetime path", {
  at <- as.POSIXct("2020-01-02 16:00:00", tz = "UTC")
  acquisition <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "cash-buyout", subtype = "cash_acquisition",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at,
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"), complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_validated = FALSE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "test"))
  snapshot <- availability_snapshot(list(AAA = c(10, 9, 8, 7)), families = list(availability_terminal(), acquisition))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (default in c("write_off", "refuse")) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      corporate_action_policy = ledgr::ledgr_corporate_actions(
        held_terminal_position = c(bankruptcy = "write_off", default = default)), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposition <- ledger[ledger$event_type == "DISPOSITION", ]
    if (default == "write_off") {
      expect_equal(disposition$price, 9, tolerance = 0)
      expect_equal(disposition$cash_delta, 18, tolerance = 0)
      expect_equal(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 118, tolerance = 0)
    } else {
      expect_equal(nrow(disposition), 0L)
      expect_identical(ledgr::ledgr_run_completion(bt)$stop_reason, "terminal_settlement_unsupported")
    }
    close(bt)
  }
})

test_that("permissible stale closes feed risk reductions without becoming observed closes or execution prices", {
  snapshot <- availability_snapshot(list(AAA = c(100, NA, NA, 100), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target["AAA"] <- 10
    target
  }, opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 100)),
    risk_chain = ledgr::ledgr_risk_max_weight(0.2), valuation_policy = ledgr::ledgr_valuation_stale(3),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  risk <- d[d$reason_code == "stale_mark_reduction", ]
  expect_true(nrow(risk) > 0L)
  expect_true(all(risk$mark_source == "stale_close"))
  expect_true(all(risk$mark_age %in% 1:2))
  # Equity 1500, max weight .2 -> 300/100 = 3 shares.
  expect_equal(risk$target_after_risk, rep(3, nrow(risk)), tolerance = 0)
  missing <- d[d$stage == "execution" & d$reason_code == "execution_bar_missing", ]
  expect_true(nrow(missing) > 0L)
  expect_true(all(is.na(missing$price)))
})
