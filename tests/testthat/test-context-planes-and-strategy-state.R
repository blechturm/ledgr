# contracts.md#contract-availability-context-and-state
# References: hand-written state transitions expressed as decision targets.

test_that("an empty axis still updates portfolio state and a reentering asset receives its declared default", {
  membership <- availability_membership(list("AAA", character(), character(), "AAA"))
  snapshot <- availability_snapshot(families = list(membership))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$flat()
    if (length(ctx$universe)) target[] <- ctx$state$count + ctx$state$age
    ledgr::ledgr_strategy_result(target, count = ctx$state$count + 1L, age = ctx$state$age + 1L)
  }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(count = 0L), asset_state = list(age = 0L))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  decision <- d[d$stage == "decision", ]
  expect_identical(decision$reason_code, c("decision_recorded", "empty_public_domain", "empty_public_domain", "decision_recorded"))
  expect_identical(decision$instrument_id, c("AAA", "", "", "AAA"))
  # Three prior callbacks advanced count to 3; departed AAA's age reset to 0.
  expect_equal(decision$target, c(0, NA, NA, 3), tolerance = 0)
  expect_equal(nrow(ledgr::ledgr_results(bt, "equity")), 4L)
})

test_that("held nonmembers stay on the decision axis with holding value but outside the allocation membership", {
  membership <- availability_membership(list("AAA", character()), days = c(1, 2))
  snapshot <- availability_snapshot(families = list(membership))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    # Encode all public planes by selling only when this is a holdings-only axis.
    if (length(ctx$members) == 0L && identical(ctx$universe, "AAA") &&
        identical(unname(ctx$held), TRUE) && identical(unname(ctx$member), FALSE) &&
        identical(unname(ctx$buyable), FALSE) && identical(unname(ctx$holding_value), 20)) target[] <- 0
    target
  }, universe = ledgr::ledgr_universe_members("U"),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$side, "SELL")
  expect_equal(fills$qty, 2, tolerance = 0)
  expect_identical(fills$ts_utc, as.POSIXct("2020-01-03 09:30:00", tz = "UTC"))
})

test_that("patch omission retains state while typed NA raw replacement and reset restore declared defaults", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 9)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$flat()
    target[] <- ctx$state$count + ctx$state$flag
    day <- substr(ctx$ts_utc, 9L, 10L)
    if (day == "01") return(ledgr::ledgr_strategy_result(target, count = 2L, flag = 3L))
    if (day == "02") return(ledgr::ledgr_strategy_result(target, count = 4L))
    if (day == "03") return(ledgr::ledgr_strategy_result(target, count = NA_integer_))
    if (day == "04") return(list(targets = target, state_update = list(count = 6L)))
    if (day == "05") return(list(targets = target, state_update = list()))
    if (day == "06") return(ledgr::ledgr_strategy_result(target, flag = 7L))
    if (day == "08") return(ledgr::ledgr_strategy_result(target, reset_state = TRUE))
    target
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
    portfolio_state = list(count = 0L, flag = 1L))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_equal(d$target[d$stage == "decision"], c(1, 5, 7, 3, 7, 1, 7, 7, 1), tolerance = 0)
  # Run-local state starts from defaults for a different invocation.
  again <- ledgr::ledgr_run(exp, run_id = "fresh-state")
  on.exit(close(again), add = TRUE)
  d2 <- ledgr::ledgr_results(again, "diagnostics")
  expect_equal(d2$target[d2$stage == "decision"], c(1, 5, 7, 3, 7, 1, 7, 7, 1), tolerance = 0)
})

test_that("unknown state reads undeclared updates type changes and incomplete asset coverage refuse", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(20, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategies <- list(
    function(ctx, params) {
      ctx$state$missing
      ctx$hold()
    },
    function(ctx, params) ledgr::ledgr_strategy_result(ctx$hold(), missing = 1L),
    function(ctx, params) ledgr::ledgr_strategy_result(ctx$hold(), count = 1.5),
    function(ctx, params) ledgr::ledgr_strategy_result(ctx$hold(), age = c(AAA = 1L)))
  for (strategy in strategies) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
      cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(count = 0L), asset_state = list(age = 0L))
    expect_error(ledgr::ledgr_run(exp), class = "ledgr_invalid_strategy_state")
  }
  expect_error(ledgr::ledgr_strategy_result(c(AAA = 0), count = 1L, reset_state = TRUE),
    class = "ledgr_invalid_strategy_state")
})
