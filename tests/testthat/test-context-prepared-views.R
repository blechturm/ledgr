# Prepared views and eligibility: ctx$buyable is target admission, not a
# price plane; a frozen holding stays on the axis, priced at its last close
# and restricted; the warmup guard refuses empty input.
# contracts.md#contract-context-prepared-views
#
# Independent reference: literal closes and session positions.

test_that("buyable is eligibility, not a price plane: a member without a bar stays buyable", {
  # BBB has no print on session 2.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(20, NA, 22, 23)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  expect_identical(ctx$close, c(AAA = 11, BBB = NA_real_))
  expect_identical(ctx$buyable, c(AAA = TRUE, BBB = TRUE))
  # A rebalance onto the unpriced member keeps it unsized, with no refusal.
  targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.5), capital_base = "total_equity")
  expect_identical(c(targets), c(AAA = 4, BBB = 0))
  expect_identical(attr(targets, "sizing_skipped"), "BBB")
})

test_that("a frozen holding stays on the axis, valued at its last close, restricted and not buyable", {
  # BBB is held 2 and stops printing after its close of 20 on session 1; with
  # a one-session stale horizon its mark freezes from session 3 on.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13, 14), BBB = c(20, NA, NA, NA, NA)),
                               days = as.Date("2021-01-04") + 0:4)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = list(buyable = ctx$buyable, holding_value = ctx$holding_value, universe = ctx$universe)),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, universe = ledgr::ledgr_universe_members("u"), valuation_policy = ledgr::ledgr_valuation_stale(1),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(BBB = 2), cost_basis = c(BBB = 20)),
    cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "frozen")
    on.exit(close(bt), add = TRUE)
    explained <- as.data.frame(ledgr::ledgr_run_explain(bt, "BBB"))
    expect_identical(explained$mark_source, c("current_close", "stale_close", "frozen_close", "frozen_close", "frozen_close"))
    expect_identical(as.numeric(explained$mark_age), c(0, 1, 2, 3, 4))
    expect_identical(explained$target_restriction_reason[3:5], rep("valuation_frozen", 3L))
    fifth <- seen[["2021-01-08T21:00:00Z"]]
    expect_identical(fifth$universe, c("AAA", "BBB"))
    expect_identical(fifth$buyable, c(AAA = TRUE, BBB = FALSE))
    # Equity includes the frozen value, 2 * 20.
    expect_identical(fifth$holding_value, c(AAA = 0, BBB = 40))
    equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
    expect_identical(equity$equity[[5L]], 140)
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("the warmup guard refuses zero-length input and the context form passes with no eligible ID", {
  expect_error(ledgr::ledgr_passed_warmup(numeric()), class = "ledgr_invalid_warmup_input")
  # A universe whose only member leaves at session 2.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12)), days = as.Date("2021-01-04") + 0:2,
                               membership = list("1" = "AAA", "2" = character()))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  expect_identical(ctx$universe, character())
  expect_true(ledgr::ledgr_passed_warmup(ctx, numeric()))
})
