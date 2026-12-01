# Execution identity: what config_hash binds and what it leaves out, the
# recorded config hash, and the feature-set hash a run exposes
# (contracts.md#contract-execution-identity); risk identity as part of it
# (contracts.md#contract-execution-target-risk); canonical JSON's refusal of
# environments (contracts.md#contract-json-durable-bytes); and session-local
# pair keys (contracts.md#contract-json-session-local-keys).
#
# Reference: a recorded config-hash literal; paste()-built keys; the hashes of
# the no-op risk plan and of the run's feature fingerprints.
# Invariant: config_hash equal or different across one-field changes of a
# hand-built config literal (helper-shared-fixtures.R, hand-built config
# identity).
# Negative: the contracted refusal classes and the field each message names.
#
# Not tested here: canonical JSON byte format and key ordering
# (test-json-durable-bytes.R); walk-forward candidate and session identity
# (test-execution-walk-forward-folds.R); the retired
# run controls (test-fold-entry.R); risk application in the fold
# (test-fold-risk.R).

testthat::test_that("config_hash ignores store paths, run-local diagnostics, the derived feature-set hash and sweep retention, and changes with the seed or a feature fingerprint", {
  ledgr_test_claim("LCL-1510", block = "LTB-1510", rule = "contract-execution-identity", kind = "invariant")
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
  hash <- ledgr:::config_hash(cfg)
  testthat::expect_identical(ledgr:::config_hash(cfg), hash)
  same <- function(changed, what) testthat::expect_identical(ledgr:::config_hash(changed), hash, info = what)
  differs <- function(changed, what) testthat::expect_false(identical(ledgr:::config_hash(changed), hash), info = what)

  cfg2 <- cfg
  cfg2$db_path <- "store-b.duckdb"
  cfg2$run_id <- "run-b"
  cfg2$alias_map_order <- rev(cfg$alias_map_order)
  cfg2$data$snapshot_db_path <- "snapshot-b.duckdb"
  testthat::expect_false(identical(ledgr:::canonical_json(cfg), ledgr:::canonical_json(cfg2)))
  same(cfg2, "store paths, run_id and alias declaration order are not identity")

  cfg3 <- cfg
  cfg3$data$snapshot_id <- "snap-b"
  same(cfg3, "the store-local snapshot_id is not identity under rule 6")

  cfg_seed <- cfg
  cfg_seed$engine$seed <- 2L
  differs(cfg_seed, "the seed is identity")

  # The retention policy, top-level or nested under sweep, is not identity.
  cfg_retention <- cfg
  cfg_retention$sweep_retention <- ledgr_sweep_retention("completed")
  same(cfg_retention, "a top-level sweep retention policy is not identity")
  cfg_retention <- cfg
  cfg_retention$sweep <- list(retention = ledgr_sweep_retention("completed"))
  same(cfg_retention, "a nested sweep retention policy is not identity")

  # The derived feature_set_hash is not hashed again; the feature
  # fingerprints it derives from are.
  featured <- cfg
  featured$features <- list(
    enabled = TRUE,
    defs = list(list(id = "sma_2", fingerprint = "feature-fingerprint")),
    feature_set_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  )
  featured_hash <- ledgr:::config_hash(featured)
  rehashed <- featured
  rehashed$features$feature_set_hash <- "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  testthat::expect_identical(ledgr:::config_hash(rehashed), featured_hash, info = "feature_set_hash is not identity")
  refingered <- featured
  refingered$features$defs[[1]]$fingerprint <- "changed-feature-fingerprint"
  testthat::expect_false(identical(ledgr:::config_hash(refingered), featured_hash), info = "a feature fingerprint is identity")
})

testthat::test_that("a cost-chain config under identity rule 6 hashes to its recorded literal", {
  ledgr_test_claim("LCL-1511", block = "LTB-1511", rule = "contract-execution-identity", kind = "reference")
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

  # The literal was recorded for this payload under identity rule 6, with the
  # normalized empty strategy-state declaration.
  testthat::expect_identical(
    ledgr:::config_hash(cfg),
    "da9642f775a22904a7f8218215263965e9e39b31c40a32903cc6688110b1f51f"
  )
})

testthat::test_that("canonical JSON carries no environment address and refuses an environment value", {
  ledgr_test_claim("LCL-1508", block = "LTB-1508", rule = "contract-json-durable-bytes", kind = "negative")
  cfg <- list(a = 1, z = 2)
  j <- ledgr:::canonical_json(cfg)
  testthat::expect_false(grepl("0x[0-9a-fA-F]+", j))
  testthat::expect_false(grepl("<environment", j, fixed = TRUE))

  cfg_env <- list(strategy = list(id = "x", params = list(env = environment())))
  testthat::expect_error(ledgr:::canonical_json(cfg_env), "unsupported", ignore.case = TRUE)
})

# A committed durable run read for one config field; heavy protocol, as the disposition kept it.
# ledgr-test-profile: heavy_protocol
testthat::test_that("an experiment and its committed run carry the no-op risk identity when risk is omitted", {
  ledgr_test_claim("LCL-1512", block = "LTB-1512", rule = "contract-execution-target-risk", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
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

testthat::test_that("config_hash refuses a config without risk identity, equates NULL risk with the no-op plan and changes with the cost or risk chain", {
  ledgr_test_claim("LCL-1513", block = "LTB-1513", rule = "contract-execution-target-risk", kind = "invariant")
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
    timing_model = ledgr_test_timing_model(),
    cost_model = ledgr_test_cost_config(cost),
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
  cfg_cost$cost_model <- ledgr_test_cost_config(ledgr_cost_spread_bps(5))
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_cost)))

  cfg_risk <- cfg
  risk <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.5))
  cfg_risk$risk_chain <- list(
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(risk),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(risk)
  )
  testthat::expect_false(identical(ledgr:::config_hash(cfg), ledgr:::config_hash(cfg_risk)))
})

testthat::test_that("config validation accepts current risk identity and refuses a mismatched risk hash or plan", {
  ledgr_test_claim("LCL-1514", block = "LTB-1514", rule = "contract-execution-target-risk", kind = "negative")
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

# A durable run read back through four surfaces; heavy protocol, as the disposition kept it.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a run exposes the hash of its feature fingerprints on its config, run info, run list and reopened handle", {
  ledgr_test_claim("LCL-1515", block = "LTB-1515", rule = "contract-execution-identity", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    signal <- ctx$fast[["TEST_A"]]
    if (!is.na(signal)) targets["TEST_A"] <- 1
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = strategy,
    features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
    cost_model = ledgr_cost_zero()
  )

  bt <- ledgr_run(exp, params = list(), run_id = "feature-hash-run")
  on.exit(close(bt), add = TRUE)
  hash <- bt$config$features$feature_set_hash
  fingerprints <- vapply(bt$config$features$defs, `[[`, character(1), "fingerprint")

  testthat::expect_match(hash, "^[0-9a-f]{64}$")
  testthat::expect_identical(hash, ledgr:::ledgr_feature_set_hash(fingerprints))

  info <- ledgr_run_info(snapshot, "feature-hash-run")
  testthat::expect_identical(info$feature_set_hash, hash)

  runs <- ledgr_run_list(snapshot)
  testthat::expect_true("feature_set_hash" %in% names(runs))
  testthat::expect_identical(
    runs$feature_set_hash[runs$run_id == "feature-hash-run"][[1]],
    hash
  )

  close(bt)
  reopened <- ledgr_run_open(snapshot, "feature-hash-run")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(reopened$config$features$feature_set_hash, hash)
})

testthat::test_that("session-local pair keys keep pasted-key duplicates, including NA text and a repeated local clock time", {
  ledgr_test_claim("LCL-0213", block = "LTB-0213", rule = "contract-json-session-local-keys", kind = "reference")
  a <- c("x", "x", "y", NA, "NA", "y")
  b <- c("t1", "t1", "t1", "t2", "t2", NA)
  testthat::expect_identical(duplicated(ledgr:::ledgr_pair_key(a, b)), duplicated(paste(a, b, sep = "\r")))
  ts <- as.POSIXct("2021-01-04 21:00", tz = "UTC") + c(0, 0, 86400, 86400)
  testthat::expect_identical(
    duplicated(ledgr:::ledgr_pair_key(c("A", "A", "A", "B"), ts)),
    duplicated(paste0(c("A", "A", "A", "B"), "\n", ts))
  )
  # The two instants of the fall-back hour print alike in New York time.
  fall_back <- as.POSIXct("2021-11-07 05:30", tz = "UTC") + c(0, 3600)
  local <- .POSIXct(as.numeric(fall_back), tz = "America/New_York")
  testthat::expect_identical(as.character(local[[1]]), as.character(local[[2]]))
  testthat::expect_false(identical(as.numeric(local[[1]]), as.numeric(local[[2]])))
  testthat::expect_identical(
    duplicated(ledgr:::ledgr_pair_key(c("A", "A"), local)),
    duplicated(paste(c("A", "A"), local, sep = "\r"))
  )
})
