ledgr_risk_test_timing_model <- function() {
  timing <- ledgr_timing_next_open()
  list(
    timing_schema_version = timing$timing_schema_version,
    type_id = timing$type_id,
    version = timing$version,
    args = timing$args
  )
}

ledgr_risk_test_cost_config <- function(cost_model = ledgr_cost_zero()) {
  list(
    cost_model_hash = ledgr:::ledgr_cost_model_hash(cost_model),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(cost_model)
  )
}

# ledgr-test-profile: heavy_protocol
testthat::test_that("experiment and run configs carry no-op risk identity by default", {
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()

  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  noop <- ledgr_risk_none()
  testthat::expect_s3_class(exp$risk_chain, "ledgr_risk_model")
  testthat::expect_identical(exp$risk_chain_hash, ledgr:::ledgr_risk_chain_hash(noop))
  testthat::expect_identical(exp$risk_plan_json, ledgr:::ledgr_risk_plan_json(noop))

  bt <- ledgr_run(exp, run_id = "risk-default-config", seed = 1L)
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(bt$config$risk_chain$risk_chain_hash, exp$risk_chain_hash)
  testthat::expect_identical(bt$config$risk_chain$risk_plan_json, exp$risk_plan_json)
})

testthat::test_that("risk identity participates in config_hash without a separate risk params layer", {
  cost <- ledgr_cost_zero()
  cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_risk_test_timing_model(),
    cost_model = ledgr_risk_test_cost_config(cost),
    risk_chain = list(
      risk_chain_hash = ledgr:::ledgr_risk_chain_hash(ledgr_risk_none()),
      risk_plan_json = ledgr:::ledgr_risk_plan_json(ledgr_risk_none())
    ),
    corporate_actions = ledgr:::ledgr_corporate_action_policy_identity(
      ledgr_corporate_actions_research()
    ),
    strategy = list(id = "x", params = list()),
    data = list(
      source = "snapshot",
      snapshot_id = "test-snapshot",
      snapshot_hash = "test-hash"
    ),
    identity_rule_version = 6L,
    history = ledgr:::ledgr_history_policy_identity(ledgr_history_policy()),
    strategy_state = ledgr:::ledgr_strategy_state_identity(
      ledgr:::ledgr_strategy_state_normalize(list(), list())
    )
  )

  cfg_missing <- cfg
  cfg_missing$risk_chain <- NULL
  testthat::expect_error(
    ledgr:::config_hash(cfg_missing),
    "Config field risk_chain must contain current risk identity.",
    class = "ledgr_invalid_config",
    fixed = TRUE
  )

  cfg_null_equivalent <- cfg
  cfg_null_equivalent$risk_chain <- list(
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(NULL),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(NULL)
  )
  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_null_equivalent))

  cfg_cost <- cfg
  cfg_cost$cost_model <- ledgr_risk_test_cost_config(ledgr_cost_spread_bps(5))
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_cost)))

  cfg_risk <- cfg
  risk <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.5))
  cfg_risk$risk_chain <- list(
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(risk),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(risk)
  )
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_risk)))

})

testthat::test_that("risk config validation fails closed on mismatched or invalid plan identity", {
  cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC", pulse_seed_rule = 2L),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_risk_test_timing_model(),
    cost_model = ledgr_risk_test_cost_config(),
    risk_chain = list(
      risk_chain_hash = ledgr:::ledgr_risk_chain_hash(ledgr_risk_none()),
      risk_plan_json = ledgr:::ledgr_risk_plan_json(ledgr_risk_none())
    ),
    corporate_actions = ledgr:::ledgr_corporate_action_policy_identity(
      ledgr_corporate_actions_research()
    ),
    strategy = list(id = "x", params = list()),
    data = list(
      source = "snapshot",
      snapshot_id = "test-snapshot",
      snapshot_hash = "test-hash"
    ),
    identity_rule_version = 6L,
    history = ledgr:::ledgr_history_policy_identity(ledgr_history_policy()),
    strategy_state = ledgr:::ledgr_strategy_state_identity(
      ledgr:::ledgr_strategy_state_normalize(list(), list())
    )
  )

  testthat::expect_error(ledgr:::ledgr_validate_config(cfg), NA)

  cfg_bad_hash <- cfg
  cfg_bad_hash$risk_chain$risk_chain_hash <- "not-a-hash"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_hash), "risk_chain.risk_chain_hash", fixed = TRUE)

  cfg_bad_plan <- cfg
  cfg_bad_plan$risk_chain$risk_plan_json <- "{}"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_plan), "risk_chain.risk_chain_hash", fixed = TRUE)
})

testthat::test_that("an unresolved ledgr_param() in a risk plan refuses at setup", {
  # Deletion-readiness seed v2 Q3 and Cut 28 decision 5 (LDG-3288; LDG-3286
  # row R228): a risk parameter whose value is itself a ledgr_param()
  # reference refuses when the plan compiles, before any fold, with
  # ledgr_invalid_risk_plan naming the parameter. A pass-through S1 mock of
  # ledgr_execute_fold shows the fold is never entered.
  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = "AAA",
    open = 10:13, high = 10:13, low = 10:13, close = 10:13,
    volume = 1000
  )
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- 1
    targets
  }
  folds <- 0L
  execute_fold <- ledgr:::ledgr_execute_fold
  testthat::local_mocked_bindings(
    ledgr_execute_fold = function(...) {
      folds <<- folds + 1L
      execute_fold(...)
    },
    .package = "ledgr"
  )
  unresolved <- "Risk parameter `cap` is itself an unresolved `ledgr_param()` reference"
  exp <- ledgr_experiment(
    snapshot, strategy,
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_max_weight(ledgr_param("cap"))
  )

  testthat::expect_error(
    ledgr_run(exp, params = list(cap = ledgr_param("other")), run_id = "unresolved-risk-run"),
    unresolved,
    fixed = TRUE,
    class = "ledgr_invalid_risk_plan"
  )
  testthat::expect_identical(folds, 0L)

  # A sweep candidate with this value fails as a setup failure.
  sweep <- ledgr_sweep(
    exp,
    ledgr_grid_named(unresolved = list(strategy = list(cap = ledgr_param("other")))),
    stop_on_error = FALSE
  )
  testthat::expect_identical(as.character(sweep$status), "FAILED")
  testthat::expect_identical(sweep$error_class[[1L]], "ledgr_invalid_risk_plan")
  testthat::expect_match(sweep$error_msg[[1L]], unresolved, fixed = TRUE)
  testthat::expect_identical(folds, 0L)

  # Precedence: with a later step's weight also invalid, the plan compiles in
  # step order and the unresolved reference refuses first.
  chained <- ledgr_experiment(
    snapshot, strategy,
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_chain(
      ledgr_risk_max_weight(ledgr_param("cap")),
      ledgr_risk_max_weight(ledgr_param("floor"))
    )
  )
  testthat::expect_error(
    ledgr_run(chained, params = list(cap = ledgr_param("other"), floor = 2), run_id = "unresolved-risk-first"),
    unresolved,
    fixed = TRUE,
    class = "ledgr_invalid_risk_plan"
  )
  testthat::expect_identical(folds, 0L)
})
