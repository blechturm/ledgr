# contracts.md#contract-availability-context-and-state
# References: hand-written state transitions expressed as decision targets.

test_that("state updates refuse malformed containers before reading their fields", {
  declaration <- ledgr:::ledgr_strategy_state_normalize(portfolio_state = list(count = 0L))
  previous <- list(count = 2L)
  malformed <- list(c(count = 3L), data.frame(count = 3L), list(3L),
    structure(list(3L), names = ""), structure(list(3L), names = NA_character_),
    structure(list(3L, 4L), names = c("count", "count")))
  for (patch in c(FALSE, TRUE)) {
    for (update in malformed) {
      expect_error(ledgr:::ledgr_strategy_state_apply_values(previous, update, declaration,
        "AAA", patch = patch), "uniquely named list", class = "ledgr_invalid_strategy_state")
    }
  }
})

test_that("a declared state view is a list and retains its typed values after later updates", {
  values <- list(count = 2L, peak = c(BBB = NA_real_, AAA = 10))
  view <- ledgr:::ledgr_strategy_state_view(values)
  expect_identical(class(view), c("ledgr_strategy_state_view", "list"))
  expect_identical(view$count, 2L)
  expect_identical(view$peak, c(BBB = NA_real_, AAA = 10))
  values$count <- 3L
  values$peak[["AAA"]] <- 20
  expect_identical(view$count, 2L)
  expect_identical(view$peak, c(BBB = NA_real_, AAA = 10))
})

# LDG-3188 / LCL-0533: a Turtle port's stop is declared asset state, carried
# over holding pulses and cleared by the same structured result on exit.
test_that("a Turtle breakout carries its stop through a holding pulse and exits at the next open", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 13, 14, 9, 8, 7)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    stop <- ctx$state$stop
    entries <- !ctx$held & (ctx$close > ctx$prior_high) %in% TRUE
    exits <- ctx$held & (ctx$close < stop) %in% TRUE
    target[entries] <- 2
    target[exits] <- 0
    stop[entries] <- ctx$close[entries] - 2
    stop[exits] <- NA_real_
    ledgr::ledgr_strategy_result(target, stop = stop)
  }, features = ledgr::ledgr_feature_map(prior_high = ledgr::ledgr_indicator("prior_high_2",
    function(window) max(window$high[1:2]), requires_bars = 3, history_class = "bounded", required_fields = "high")),
    asset_state = list(stop = NA_real_), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  # Close 13 breaks the preceding 10/11 high. Buy 2 at 14, hold with stop
  # 11, then close 9 crosses that stop; sell 2 at 8: cash 100 - 28 + 16.
  expect_identical(fills$side, c("BUY", "SELL"))
  expect_identical(fills$qty, c(2, 2))
  expect_identical(fills$price, c(14, 8))
  expect_identical(fills$ts_utc, as.POSIXct(c("2020-01-04 09:30:00", "2020-01-06 09:30:00"), tz = "UTC"))
  expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 88)
})

# LDG-2986: identical() payload reuse used to miss a list mutated in place
# (archived LTB-0215).
test_that("an in-place complete state replacement carries its current value on every pulse", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 5)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    state <- unclass(ctx$state)
    collapse::setv(state, 1L, state$x + 1, vind1 = TRUE)
    list(targets = c(AAA = state$x), state_update = state)
  }, portfolio_state = list(x = 0), opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(d$target[d$stage == "decision"], c(1, 2, 3, 4, 5))
})

test_that("economically identical candidates start declared state from defaults sequentially and on workers", {
  skip_if_not_installed("mirai")
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12, 13, 14)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$flat()
    target[] <- if (ctx$state$count < 2L) 2 else 0
    ledgr::ledgr_strategy_result(target, count = ctx$state$count + 1L)
  }, portfolio_state = list(count = 0L), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  # contract-native-sweep-inputs refuses duplicate effective pairs even
  # under distinct labels. Keep the original pair as the refusal witness.
  duplicate <- ledgr::ledgr_grid_named(first = list(strategy = list()), second = list(strategy = list()))
  for (workers in 1:2) {
    expect_error(ledgr::ledgr_sweep(exp, duplicate, workers = workers),
                 class = "ledgr_duplicate_effective_candidate")
  }
  # The second record differs only in a field the strategy never reads.
  # State, targets and expected fills are identical for both candidates.
  grid <- ledgr::ledgr_grid_named(first = list(strategy = list()),
                                  second = list(strategy = list(replica = 2L)))
  one <- ledgr::ledgr_sweep(exp, grid, retain = ledgr::ledgr_sweep_retention("completed", trades = "closed"))
  two <- ledgr::ledgr_sweep(exp, grid, workers = 2L, retain = ledgr::ledgr_sweep_retention("completed", trades = "closed"))
  # Buy 2 at 11, sell 2 at 13: each independent fold earns 4.
  expect_identical(one$status, c("DONE", "DONE"))
  expect_identical(one$final_equity, c(104, 104))
  expect_identical(one$n_trades, c(1L, 1L))
  expect_identical(two$final_equity, c(104, 104))
  expect_identical(two$n_trades, one$n_trades)
  trades <- ledgr::ledgr_sweep_trades(one)
  expect_identical(trades$realized_pnl, c(4, 4))
  economic <- setdiff(names(trades), "sweep_id")
  expect_identical(ledgr::ledgr_sweep_trades(two)[economic], trades[economic])
})

test_that("a failed attempt that advanced declared state restarts from its declared default", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (!is.null(findRestart("ledgr.test_state_failure")) && ctx$state$count == 2L) stop("state advanced")
    ledgr::ledgr_strategy_result(c(AAA = ctx$state$count), count = ctx$state$count + 1L)
  }, portfolio_state = list(count = 0L), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  withRestarts(
    expect_error(ledgr::ledgr_run(exp, run_id = "state-retry"), "state advanced", fixed = TRUE),
    ledgr.test_state_failure = identity)
  bt <- ledgr::ledgr_run(exp, run_id = "state-retry")
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(d$target[d$stage == "decision"], c(0, 1, 2, 3))
})

# LCL-0513, received from LDG-3303 through LDG-3307: both sinks must reject
# the replacement at the same pulse, after one valid state transition.
test_that("nonfinite and nondeterministic replacements fail both sinks at the same pulse", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$pulses <- character()
  withCallingHandlers({
    strategies <- list(function(ctx, params) {
      signalCondition(structure(list(value = ctx$ts_utc),
        class = c("decision_observed", "condition")))
      value <- if (ctx$state$value == 0) 1 else Inf
      list(targets = ctx$hold(), state_update = list(value = value))
    }, function(ctx, params) {
      signalCondition(structure(list(value = ctx$ts_utc),
        class = c("decision_observed", "condition")))
      value <- if (ctx$state$value == 0) 1 else function(x) x
      list(targets = ctx$hold(), state_update = list(value = value))
    })
    for (i in seq_along(strategies)) {
      strategy <- strategies[[i]]
      exp <- ledgr::ledgr_experiment(snapshot, strategy, portfolio_state = list(value = 0),
        opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
      id <- paste0("invalid-replacement-", i)
      seen$pulses <- character()
      expect_error(ledgr::ledgr_run(exp, run_id = id),
        class = "ledgr_invalid_strategy_state")
      con <- ledgr:::get_connection(snapshot)
      d <- DBI::dbGetQuery(con, "SELECT ts_utc, stage, reason_code FROM run_diagnostics WHERE run_id = ?", params = list(id))
      expect_identical(d$ts_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
      expect_identical(d$stage, "accounting")
      expect_identical(d$reason_code, "fold_exception")
      expect_identical(seen$pulses, c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z"))
      seen$pulses <- character()
      sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
      expect_identical(sweep$status, "FAILED")
      expect_identical(sweep$error_class, "ledgr_invalid_strategy_state")
      expect_match(sweep$error_msg, "value", fixed = TRUE)
      expect_identical(seen$pulses, c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z"))
    }
  }, decision_observed = function(event) {
    seen$pulses <- c(seen$pulses, event$value) })
})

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

# LDG-3310: a typed missing patch must become the declared default before use.
test_that("state patch resets preserve scalar types and the named asset axis", {
  declaration <- ledgr:::ledgr_strategy_state_normalize(asset_state = list(age = 2L),
    portfolio_state = list(count = 3L))
  fields <- declaration$fields
  names(fields) <- vapply(fields, `[[`, "", "name")
  previous <- ledgr:::ledgr_strategy_state_defaults(declaration, c("B", "A"))
  previous$age <- c(B = 8L, A = 9L)
  previous$count <- 10L
  actual <- ledgr:::ledgr_strategy_state_apply_values(previous,
    list(age = c(B = NA_integer_, A = 7L), count = NA_integer_), declaration, c("B", "A"),
    patch = TRUE, fields = fields)
  expect_identical(actual$age, c(B = 2L, A = 7L))
  expect_identical(actual$count, 3L)
  expect_identical(previous$age, c(B = 8L, A = 9L))
  expect_identical(previous$count, 10L)
})
