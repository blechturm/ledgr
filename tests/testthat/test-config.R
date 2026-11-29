ledgr_test_cost_identity <- function(cost_model = ledgr_cost_zero()) {
  list(
    cost_model_hash = ledgr:::ledgr_cost_model_hash(cost_model),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(cost_model)
  )
}

ledgr_test_timing_model <- function() {
  timing <- ledgr_timing_next_open()
  list(
    timing_schema_version = timing$timing_schema_version,
    type_id = timing$type_id,
    version = timing$version,
    args = timing$args
  )
}

ledgr_test_cost_config <- function(cost_model = ledgr_cost_zero()) {
  ledgr_test_cost_identity(cost_model)
}

ledgr_test_current_config <- function(config) {
  config$identity_rule_version <- 6L
  config$history <- ledgr:::ledgr_history_policy_identity(ledgr_history_policy())
  config$risk_chain <- ledgr:::ledgr_config_risk_identity()
  config$corporate_actions <- ledgr:::ledgr_corporate_action_policy_identity(
    ledgr_corporate_actions_research()
  )
  config$strategy_state <- ledgr:::ledgr_strategy_state_identity(
    ledgr:::ledgr_strategy_state_normalize(list(), list())
  )
  config
}

testthat::test_that("canonicalization is stable across key ordering (including nested lists)", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg1 <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("B", "A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-10T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "buy_and_hold", params = list(z = 1, a = 2))
  )
  cfg1 <- ledgr_test_current_config(cfg1)

  cfg2 <- list(
    strategy = list(params = list(a = 2, z = 1), id = "buy_and_hold"),
    cost_model = cost_cfg,
    timing_model = ledgr_test_timing_model(),
    backtest = list(
      initial_cash = 1000,
      pulse = "EOD",
      end_ts_utc = "2020-01-10T00:00:00Z",
      start_ts_utc = "2020-01-01T00:00:00Z"
    ),
    universe = list(instrument_ids = c("B", "A")),
    engine = list(tz = "UTC", seed = 1L),
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    db_path = "db.duckdb"
  )
  cfg2 <- ledgr_test_current_config(cfg2)

  j1 <- ledgr:::canonical_json(cfg1)
  j2 <- ledgr:::canonical_json(cfg2)
  testthat::expect_identical(j1, j2)

  h1 <- ledgr:::config_hash(cfg1)
  h2 <- ledgr:::config_hash(cfg2)
  testthat::expect_identical(h1, h2)
})

testthat::test_that("hash is deterministic and sensitive to small changes", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-01T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  cfg <- ledgr_test_current_config(cfg)

  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg))

  cfg2 <- cfg
  cfg2$engine$seed <- 2L
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg2)))
})

testthat::test_that("config hash excludes storage paths and run-local diagnostics", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg <- list(
    db_path = "store-a.duckdb",
    run_id = "run-a",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-01T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    alias_map_order = c("slow", "fast"),
    data = list(
      source = "snapshot",
      snapshot_id = "snap-a",
      snapshot_db_path = "snapshot-a.duckdb",
      snapshot_hash = "hash-a"
    ),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  cfg <- ledgr_test_current_config(cfg)

  cfg2 <- cfg
  cfg2$db_path <- "store-b.duckdb"
  cfg2$run_id <- "run-b"
  cfg2$alias_map_order <- rev(cfg$alias_map_order)
  cfg2$data$snapshot_db_path <- "snapshot-b.duckdb"

  testthat::expect_false(identical(ledgr:::canonical_json(cfg), ledgr:::canonical_json(cfg2)))
  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg2))

  cfg3 <- cfg
  cfg3$data$snapshot_id <- "snap-b"
  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg3))
})

testthat::test_that("config hash excludes derived feature-set hash surface", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-01T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    features = list(
      enabled = TRUE,
      defs = list(list(id = "sma_2", fingerprint = "feature-fingerprint")),
      feature_set_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    ),
    strategy = list(id = "x")
  )
  cfg <- ledgr_test_current_config(cfg)

  cfg2 <- cfg
  cfg2$features$feature_set_hash <- "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg2))

  cfg3 <- cfg
  cfg3$features$defs[[1]]$fingerprint <- "changed-feature-fingerprint"
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg3)))
})

testthat::test_that("config hash excludes sweep retention policy", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-01T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    strategy = list(id = "x"),
    data = list(source = "snapshot", snapshot_id = "test", snapshot_hash = "hash"),
    identity_rule_version = 3L
  )
  cfg <- ledgr_test_current_config(cfg)

  cfg_top_level <- cfg
  cfg_top_level$sweep_retention <- ledgr_sweep_retention("completed")

  cfg_nested <- cfg
  cfg_nested$sweep <- list(retention = ledgr_sweep_retention("completed"))

  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_top_level))
  testthat::expect_identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_nested))

  cfg_identity_change <- cfg
  cfg_identity_change$engine$seed <- 2L
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_identity_change)))
})

testthat::test_that("cost-model config hash is stable across internal cost-boundary refactors", {
  cost_cfg <- ledgr_test_cost_config(
    ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1.25))
  )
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
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x", params = list())
  )
  cfg <- ledgr_test_current_config(cfg)

  # Cut 7 LDG-3185 adds normalized declared strategy state to identity. Cut 28
  # (pulse plumbing Section 5 Q4; LDG-3286 row R016) bumps the identity rule
  # to 6: the payload is unchanged apart from the rule (rule 5 gave 7559b6eb...).
  testthat::expect_identical(
    ledgr:::config_hash(cfg),
    "da9642f775a22904a7f8218215263965e9e39b31c40a32903cc6688110b1f51f"
  )
})

testthat::test_that("instrument_ids ordering affects canonical JSON and hash", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  cfg1 <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("A", "B")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  cfg1 <- ledgr_test_current_config(cfg1)

  cfg2 <- cfg1
  cfg2$universe$instrument_ids <- c("B", "A")

  testthat::expect_false(identical(ledgr:::canonical_json(cfg1), ledgr:::canonical_json(cfg2)))
  testthat::expect_false(identical(ledgr:::config_hash(cfg1), ledgr:::config_hash(cfg2)))
})

testthat::test_that("validation fails loud on required fields and constraints", {
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  base_cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC", pulse_seed_rule = 2L),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  base_cfg <- ledgr_test_current_config(base_cfg)

  cfg_missing_cash <- base_cfg
  cfg_missing_cash$backtest$initial_cash <- NULL
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_missing_cash), "backtest.initial_cash", fixed = TRUE)

  cfg_empty_universe <- base_cfg
  cfg_empty_universe$universe$instrument_ids <- character()
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_empty_universe), "universe.instrument_ids", fixed = TRUE)

  cfg_bad_range <- base_cfg
  cfg_bad_range$backtest$start_ts_utc <- "2020-01-03T00:00:00Z"
  cfg_bad_range$backtest$end_ts_utc <- "2020-01-02T00:00:00Z"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_range), "start_ts_utc", fixed = TRUE)

  cfg_bad_tz <- base_cfg
  cfg_bad_tz$engine$tz <- "Europe/Vienna"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_tz), "engine.tz", fixed = TRUE)

  cfg_bad_cost_hash <- base_cfg
  cfg_bad_cost_hash$cost_model$cost_model_hash <- "not-a-hash"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_cost_hash), "cost_model.cost_model_hash", fixed = TRUE)

  cfg_bad_cost_plan <- base_cfg
  cfg_bad_cost_plan$cost_model$cost_plan_json <- "{}"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_cost_plan), "cost_model.cost_model_hash", fixed = TRUE)

  cfg_bad_timing <- base_cfg
  cfg_bad_timing$timing_model$type_id <- "market"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_timing), "timing_model.type_id", fixed = TRUE)

  cfg_bad_pulse <- base_cfg
  cfg_bad_pulse$backtest$pulse <- "INTRADAY"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_pulse), "backtest.pulse", fixed = TRUE)

  cfg_bad_seed <- base_cfg
  cfg_bad_seed$engine$seed <- 1.2
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_seed), "engine.seed", fixed = TRUE)

  cfg_membership <- base_cfg
  cfg_membership$data$snapshot_id <- "test-snapshot"
  cfg_membership$availability <- list(
    active = TRUE,
    declared_families = "sessions",
    valuation_policy = ledgr_valuation_stale(),
    provider_version = ledgr:::ledgr_availability_provider_version(),
    execution_timing_version = ledgr:::ledgr_availability_execution_timing_rule_version,
    universe_rule = ledgr_universe_members("research_universe")
  )
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_membership), NA)

  cfg_old_universe_rule <- cfg_membership
  cfg_old_universe_rule$availability$universe_rule$schema_version <- 0L
  testthat::expect_error(
    ledgr:::ledgr_validate_config(cfg_old_universe_rule),
    "availability.universe_rule",
    fixed = TRUE,
    class = "ledgr_invalid_config"
  )
})

testthat::test_that("canonical JSON does not include environment addresses or environment serialization", {
  cfg <- list(a = 1, z = 2)
  j <- ledgr:::canonical_json(cfg)
  testthat::expect_false(grepl("0x[0-9a-fA-F]+", j))
  testthat::expect_false(grepl("<environment", j, fixed = TRUE))

  cfg_env <- list(strategy = list(id = "x", params = list(env = environment())))
  testthat::expect_error(ledgr:::canonical_json(cfg_env), "unsupported", ignore.case = TRUE)
})

testthat::test_that("validation passes for a minimal valid config (list and JSON string)", {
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
    timing_model = ledgr_test_timing_model(),
    cost_model = ledgr_test_cost_config(),
    strategy = list(id = "x", params = list()),
    data = list(
      source = "snapshot",
      snapshot_id = "test-snapshot",
      snapshot_hash = "test-hash"
    ),
    identity_rule_version = 3L
  )
  cfg <- ledgr_test_current_config(cfg)

  testthat::expect_error(ledgr:::ledgr_validate_config(cfg), NA)

  cfg_json <- ledgr:::canonical_json(cfg)
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_json), NA)
})

# LDG-3286 row R226 (LR-12, LR-20, LR-27; Cut 28 decision 7; CW-8): the
# retired control keys are refused by name with a classed condition, not
# dropped, at ledgr_experiment(), ledgr_config() and the run and sweep
# entries, before the fold is entered.
testthat::test_that("[R226] retired control keys are refused, not dropped", {
  retired <- c("execution_mode", "event_mode", "db_live", "checkpoint_every", "telemetry_stride")
  values <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE,
                 checkpoint_every = 10000L, telemetry_stride = 1L)
  bars <- data.frame(
    instrument_id = "AAA",
    ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
    open = 100:102, high = 101:103, low = 99:101, close = 100:102, volume = 1000
  )
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  make_experiment <- function(...) {
    ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero(), ...)
  }
  expect_retired <- function(expr, key, info) {
    err <- tryCatch({
      force(expr)
      NULL
    }, error = identity)
    testthat::expect_s3_class(err, "ledgr_retired_control")
    testthat::expect_s3_class(err, "ledgr_invalid_args")
    message <- if (inherits(err, "condition")) conditionMessage(err) else "<no error>"
    testthat::expect_match(message, paste0("`", key, "`"), fixed = TRUE, info = info)
  }

  # A pass-through mock of the fold entry: no refused case enters the fold.
  fold_calls <- 0L
  original_fold <- ledgr:::ledgr_execute_fold
  testthat::local_mocked_bindings(
    ledgr_execute_fold = function(...) {
      fold_calls <<- fold_calls + 1L
      original_fold(...)
    },
    .package = "ledgr"
  )
  exp <- make_experiment()
  grid <- ledgr_grid_named(single = list(strategy = list()))
  config_args <- list(
    snapshot = snapshot, universe = "AAA", strategy = strategy,
    cost_model_hash = exp$cost_model_hash, cost_plan_json = exp$cost_plan_json,
    risk_chain_hash = exp$risk_chain_hash, risk_plan_json = exp$risk_plan_json,
    backtest = ledgr:::ledgr_backtest_config(start = "2024-01-01T00:00:00Z", end = "2024-01-03T00:00:00Z",
                                             initial_cash = 1000)
  )
  for (key in retired) {
    value <- values[key]
    expect_retired(do.call(make_experiment, value), key, paste("ledgr_experiment()", key))
    expect_retired(do.call(ledgr:::ledgr_config, c(config_args, value)), key, paste("ledgr_config() ...", key))
    expect_retired(do.call(ledgr:::ledgr_config, c(config_args, list(control = value))), key,
                   paste("ledgr_config(control =)", key))
    controlled <- exp
    controlled$control <- value
    expect_retired(ledgr_run(controlled, run_id = paste0("retired-", key)), key, paste("ledgr_run()", key))
    expect_retired(ledgr_sweep(controlled, grid, workers = 1L), key, paste("ledgr_sweep()", key))
  }
  # CW-8: the key present with value NULL is refused by name as well.
  nulled <- exp
  nulled$control <- list(checkpoint_every = NULL)
  testthat::expect_true("checkpoint_every" %in% names(nulled$control))
  expect_retired(ledgr_run(nulled, run_id = "retired-null-key"), "checkpoint_every", "ledgr_run() NULL key")
  expect_retired(ledgr_sweep(nulled, grid, workers = 1L), "checkpoint_every", "ledgr_sweep() NULL key")
  testthat::expect_identical(fold_calls, 0L)

  # A stored config carrying a mode field is not a current-rule config.
  stored <- do.call(ledgr:::ledgr_config, config_args)
  stored$engine$execution_mode <- "audit_log"
  testthat::expect_error(
    ledgr:::validate_ledgr_config(stored),
    "engine.execution_mode is retired",
    class = "ledgr_invalid_config"
  )
})
