# Execution walk forward folds.
# contracts.md#contract-execution-walk-forward-folds
# contracts.md#contract-result-standard-metrics
#
# Reference: literal fold boundaries, identities, statuses and stored score windows.
# Invariant: read-only reopening preserves durable session row counts.
# Negative: recorded boundary/selection refusals and terminal cleanup failures
# (fixtures/sweep-boundaries/PROVENANCE.md).
#
# Not tested here: causal history across windows (test-fold-context.R),
# fold economics (test-fold-accounting.R), and selection eligibility
# (test-walk-forward-selection.R).

ledgr_wfo_bars <- function(n_days = 12L) {
  dates <- as.POSIXct("2020-01-01", tz = "UTC") +
    86400 * (seq_len(n_days) - 1L)
  data.frame(
    ts_utc = dates,
    instrument_id = "AAA",
    open = 100 + seq_along(dates),
    high = 101 + seq_along(dates),
    low = 99 + seq_along(dates),
    close = 100 + seq_along(dates),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_wfo_strategy <- function(ctx, params) {
  target <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    target["AAA"] <- params$qty
  }
  target
}

ledgr_wfo_exp <- function(opening = ledgr_opening(cash = 10000),
                          strategy = ledgr_wfo_strategy,
                          cost_model = ledgr_cost_zero(),
                          risk_chain = ledgr_risk_none(),
                          n_days = 12L) {
  snapshot <- ledgr_snapshot_from_df(ledgr_wfo_bars(n_days))
  exp <- ledgr_experiment(
    snapshot,
    strategy,
    opening = opening,
    cost_model = cost_model,
    risk_chain = risk_chain
  )
  list(snapshot = snapshot, exp = exp)
}

ledgr_wfo_folds <- function() {
  ledgr:::ledgr_fold_list(
    list(
      ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L),
      ledgr_fold("2020-01-04", "2020-01-07", "2020-01-08", "2020-01-10", fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit")
  )
}

ledgr_wfo_grid <- function() {
  ledgr_grid_named(
    trade = list(strategy = list(qty = 1, threshold = 101)),
    idle = list(strategy = list(qty = 0, threshold = 999))
  )
}

ledgr_wfo_candidate_failure_strategy <- function(ctx, params) {
  if (isTRUE(params$fail)) {
    rlang::abort("candidate failed", class = "ledgr_test_candidate_failure")
  }
  target <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    target["AAA"] <- params$qty
  }
  target
}

ledgr_wfo_test_failure_strategy <- function(ctx, params) {
  if (as.POSIXct(ctx$ts_utc, tz = "UTC") >= as.POSIXct("2020-01-05", tz = "UTC")) {
    rlang::abort("selected test run failed", class = "ledgr_test_run_failure")
  }
  target <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    target["AAA"] <- params$qty
  }
  target
}

testthat::test_that("walk-forward fold constructor validates and hashes canonical fields", {
  ledgr_test_claim("LCL-1862", block = "LTB-1862",
    rule = "contract-execution-walk-forward-folds", kind = "reference")
  fold <- ledgr_fold(
    train_start = "2020-01-01",
    train_end = "2020-01-05",
    test_start = "2020-01-06",
    test_end = "2020-01-08"
  )
  same <- ledgr_fold(
    train_start = as.POSIXct("2020-01-01", tz = "UTC"),
    train_end = as.POSIXct("2020-01-05", tz = "UTC"),
    test_start = as.POSIXct("2020-01-06", tz = "UTC"),
    test_end = as.POSIXct("2020-01-08", tz = "UTC")
  )
  changed <- ledgr_fold(
    train_start = "2020-01-01",
    train_end = "2020-01-05",
    test_start = "2020-01-06",
    test_end = "2020-01-09"
  )

  testthat::expect_s3_class(fold, "ledgr_fold")
  testthat::expect_s3_class(fold$train_start_utc, "POSIXct")
  testthat::expect_identical(fold$fold_seq, 1L)
  testthat::expect_identical(fold$scheme, "rolling")
  testthat::expect_null(fold$gap_value)
  testthat::expect_null(fold$gap_unit)
  testthat::expect_match(fold$fold_id, "^[0-9a-f]{64}$")
  testthat::expect_identical(fold$fold_id, same$fold_id)
  testthat::expect_false(identical(fold$fold_id, changed$fold_id))

  payload <- ledgr:::ledgr_fold_payload(fold)
  testthat::expect_identical(
    names(payload),
    c(
      "scheme", "train_start_utc", "train_end_utc", "test_start_utc",
      "test_end_utc", "civil_boundaries", "gap_value", "gap_unit", "fold_seq",
      "fold_schema_version"
    )
  )

  testthat::expect_error(
    ledgr_fold("2020-01-01", "2020-01-05", "2020-01-05", "2020-01-08"),
    class = "ledgr_walk_forward_invalid_fold_window"
  )
  testthat::expect_error(
    ledgr_fold("2020-01-01", "2020-01-05", "2020-01-06", "2020-01-08", gap = "1 day"),
    class = "ledgr_walk_forward_gap_not_supported"
  )
  testthat::expect_error(
    ledgr_fold("2020-01-01", "2020-01-05", "2020-01-06", "2020-01-08", fold_seq = 0),
    class = "ledgr_walk_forward_invalid_fold_window"
  )

  out <- utils::capture.output(print(ledgr:::ledgr_fold_list(list(fold))))
  blob <- paste(out, collapse = "\n")
  testthat::expect_match(blob, "ledgr fold list", fixed = TRUE)
  testthat::expect_match(blob, "Scheme:", fixed = TRUE)
  testthat::expect_match(blob, "train", fixed = TRUE)
  testthat::expect_match(blob, "test", fixed = TRUE)
  # at least one fold window range with a date arrow is shown
  testthat::expect_match(blob, "[0-9]{4}-[0-9]{2}-[0-9]{2} -> [0-9]{4}-[0-9]{2}-[0-9]{2}")

  # intraday explicit folds keep their full ISO timestamps, not date-only
  intraday <- ledgr:::ledgr_fold_list(list(ledgr:::ledgr_fold(
    train_start = as.POSIXct("2019-01-01 09:30:00", tz = "UTC"),
    train_end = as.POSIXct("2019-01-01 12:00:00", tz = "UTC"),
    test_start = as.POSIXct("2019-01-01 12:00:01", tz = "UTC"),
    test_end = as.POSIXct("2019-01-01 15:00:00", tz = "UTC"),
    fold_seq = 1L
  )))
  intraday_blob <- paste(utils::capture.output(print(intraday)), collapse = "\n")
  testthat::expect_match(intraday_blob, "T09:30:00Z", fixed = TRUE)

  late_start <- ledgr:::ledgr_fold_list(list(ledgr:::ledgr_fold(
    train_start = as.POSIXct("2019-01-01 23:59:59", tz = "UTC"),
    train_end = as.POSIXct("2019-01-02 23:59:59", tz = "UTC"),
    test_start = as.POSIXct("2019-01-03 23:59:59", tz = "UTC"),
    test_end = as.POSIXct("2019-01-04 23:59:59", tz = "UTC"),
    fold_seq = 1L
  )))
  late_start_blob <- paste(utils::capture.output(print(late_start)), collapse = "\n")
  testthat::expect_match(late_start_blob, "2019-01-01T23:59:59Z", fixed = TRUE)
})

testthat::test_that("rolling and anchored fold lists preserve full train windows", {
  ledgr_test_claim("LCL-1863", block = "LTB-1863",
    rule = "contract-execution-walk-forward-folds", kind = "reference")
  rolling <- ledgr_folds_rolling(
    start = "2020-01-01",
    end = "2020-01-20",
    train_window = "5 days",
    test_window = "3 days",
    step = "3 days"
  )
  anchored <- ledgr_folds_anchored(
    start = "2020-01-01",
    end = "2020-01-20",
    train_window_initial = "5 days",
    test_window = "3 days",
    step = "3 days"
  )

  testthat::expect_s3_class(rolling, "ledgr_fold_list")
  testthat::expect_s3_class(anchored, "ledgr_fold_list")
  testthat::expect_gte(length(rolling), 2L)
  testthat::expect_gte(length(anchored), 2L)
  testthat::expect_match(ledgr:::ledgr_fold_list_hash(rolling), "^[0-9a-f]{64}$")
  testthat::expect_identical(
    ledgr:::ledgr_fold_list_hash(rolling),
    attr(rolling, "fold_list_hash", exact = TRUE)
  )

  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(rolling[[1]]$train_start_utc), "2020-01-01T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(rolling[[1]]$train_end_utc), "2020-01-05T23:59:59Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(rolling[[2]]$train_start_utc), "2020-01-04T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(rolling[[2]]$train_end_utc), "2020-01-08T23:59:59Z")

  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(anchored[[1]]$train_start_utc), "2020-01-01T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(anchored[[1]]$train_end_utc), "2020-01-05T23:59:59Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(anchored[[2]]$train_start_utc), "2020-01-01T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(anchored[[2]]$train_end_utc), "2020-01-08T23:59:59Z")

  explicit_ab <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold("2020-01-01", "2020-01-05", "2020-01-06", "2020-01-08", fold_seq = 1L),
      ledgr_fold("2020-01-04", "2020-01-08", "2020-01-09", "2020-01-11", fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit")
  )
  explicit_ba <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold("2020-01-04", "2020-01-08", "2020-01-09", "2020-01-11", fold_seq = 1L),
      ledgr_fold("2020-01-01", "2020-01-05", "2020-01-06", "2020-01-08", fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit")
  )
  testthat::expect_false(identical(
    ledgr:::ledgr_fold_list_hash(explicit_ab),
    ledgr:::ledgr_fold_list_hash(explicit_ba)
  ))

  explicit_ab_other_constructor <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold("2020-01-01", "2020-01-05", "2020-01-06", "2020-01-08", fold_seq = 1L),
      ledgr_fold("2020-01-04", "2020-01-08", "2020-01-09", "2020-01-11", fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit_alt")
  )
  testthat::expect_false(identical(
    ledgr:::ledgr_fold_list_hash(explicit_ab),
    ledgr:::ledgr_fold_list_hash(explicit_ab_other_constructor)
  ))

  testthat::expect_identical(
    ledgr:::ledgr_walk_forward_period("1 quarter", "`quarter`")$label,
    "3 months"
  )

  testthat::expect_error(
    ledgr_folds_rolling(
      start = "2020-01-01",
      end = "2020-01-05",
      train_window = "1 year",
      test_window = "3 months"
    ),
    class = "ledgr_walk_forward_invalid_fold_window"
  )
})

testthat::test_that("walk-forward candidate identity uses canonical fields and deterministic seeds", {
  ledgr_test_claim("LCL-1865", block = "LTB-1865",
    rule = "contract-execution-walk-forward-folds", kind = "invariant")
  local({
    fields <- list(
      params_hash = digest::digest("params", algo = "sha256"),
      feature_params_hash = digest::digest("feature-params", algo = "sha256"),
      strategy_hash = digest::digest("strategy", algo = "sha256"),
      feature_set_hash = digest::digest("feature-set", algo = "sha256"),
      alias_map_hash = digest::digest("alias-map", algo = "sha256"),
      metric_context_hash = digest::digest("metric-context", algo = "sha256"),
      cost_model_hash = digest::digest("cost-model", algo = "sha256"),
      risk_chain_hash = digest::digest("risk-chain", algo = "sha256")
    )

    payload <- do.call(ledgr:::ledgr_walk_forward_candidate_payload, fields)
    testthat::expect_identical(
      names(payload),
      c(
        "params_hash", "feature_params_hash", "strategy_hash",
        "feature_set_hash", "alias_map_hash", "metric_context_hash",
        "cost_model_hash", "risk_chain_hash", "execution_seed",
        "candidate_schema_version"
      )
    )
    testthat::expect_true(is.na(payload$execution_seed))
    testthat::expect_identical(payload$candidate_schema_version, "v2")

    key_a <- do.call(ledgr:::ledgr_walk_forward_candidate_key, fields)
    key_b <- do.call(ledgr:::ledgr_walk_forward_candidate_key, fields)
    changed_cost <- do.call(
      ledgr:::ledgr_walk_forward_candidate_key,
      utils::modifyList(fields, list(cost_model_hash = digest::digest("cost-model-b", algo = "sha256")))
    )
    changed_risk <- do.call(
      ledgr:::ledgr_walk_forward_candidate_key,
      utils::modifyList(fields, list(risk_chain_hash = digest::digest("risk-chain-b", algo = "sha256")))
    )

    testthat::expect_match(key_a, "^[0-9a-f]{64}$")
    testthat::expect_identical(key_a, key_b)
    testthat::expect_false(identical(key_a, changed_cost))
    testthat::expect_false(identical(key_a, changed_risk))
  })

  local({
    fields <- list(
      params_hash = digest::digest("params", algo = "sha256"),
      feature_params_hash = digest::digest("feature-params", algo = "sha256"),
      strategy_hash = digest::digest("strategy", algo = "sha256"),
      feature_set_hash = digest::digest("feature-set", algo = "sha256"),
      alias_map_hash = digest::digest("alias-map", algo = "sha256"),
      metric_context_hash = digest::digest("metric-context", algo = "sha256"),
      cost_model_hash = digest::digest("cost-model", algo = "sha256"),
      risk_chain_hash = digest::digest("risk-chain", algo = "sha256")
    )

    seeded <- do.call(
      ledgr:::ledgr_walk_forward_candidate_identity,
      c(fields, list(master_seed = 42L, fold_seq = 2L, window = "train"))
    )
    same <- do.call(
      ledgr:::ledgr_walk_forward_candidate_identity,
      c(fields, list(master_seed = 42L, fold_seq = 2L, window = "train"))
    )
    changed_window <- do.call(
      ledgr:::ledgr_walk_forward_candidate_identity,
      c(fields, list(master_seed = 42L, fold_seq = 2L, window = "test"))
    )
    changed_fold <- do.call(
      ledgr:::ledgr_walk_forward_candidate_identity,
      c(fields, list(master_seed = 42L, fold_seq = 3L, window = "train"))
    )
    unseeded <- do.call(
      ledgr:::ledgr_walk_forward_candidate_identity,
      c(fields, list(master_seed = NULL, fold_seq = 2L, window = "train"))
    )

    testthat::expect_match(seeded$unseeded_candidate_key, "^[0-9a-f]{64}$")
    testthat::expect_match(seeded$candidate_key, "^[0-9a-f]{64}$")
    testthat::expect_type(seeded$execution_seed, "integer")
    testthat::expect_identical(seeded, same)
    testthat::expect_false(identical(seeded$execution_seed, changed_window$execution_seed))
    testthat::expect_false(identical(seeded$execution_seed, changed_fold$execution_seed))
    testthat::expect_false(identical(seeded$candidate_key, changed_window$candidate_key))
    testthat::expect_true(is.na(unseeded$execution_seed))
  })
})

testthat::test_that("walk-forward param grid hash excludes labels and row order", {
  ledgr_test_claim("LCL-1866", block = "LTB-1866",
    rule = "contract-execution-walk-forward-folds", kind = "invariant")
  grid_ab <- ledgr_grid_named(
    a = list(strategy = list(qty = 1, threshold = 2)),
    b = list(strategy = list(qty = 2, threshold = 3))
  )
  grid_ba <- ledgr_grid_named(
    second = list(strategy = list(qty = 2, threshold = 3)),
    first = list(strategy = list(qty = 1, threshold = 2))
  )
  grid_changed <- ledgr_grid_named(
    a = list(strategy = list(qty = 1, threshold = 2)),
    b = list(strategy = list(qty = 3, threshold = 3))
  )

  hash_ab <- ledgr:::ledgr_walk_forward_param_grid_hash(grid_ab)
  testthat::expect_match(hash_ab, "^[0-9a-f]{64}$")
  testthat::expect_identical(hash_ab, ledgr:::ledgr_walk_forward_param_grid_hash(grid_ba))
  testthat::expect_false(identical(hash_ab, ledgr:::ledgr_walk_forward_param_grid_hash(grid_changed)))
})

testthat::test_that("walk-forward session IDs consume session-level identities", {
  ledgr_test_claim("LCL-1867", block = "LTB-1867",
    rule = "contract-execution-walk-forward-folds", kind = "invariant")
  fields <- list(
    snapshot_hash = digest::digest("snapshot", algo = "sha256"),
    experiment_hash = digest::digest("experiment", algo = "sha256"),
    param_grid_hash = digest::digest("grid", algo = "sha256"),
    fold_list_hash = digest::digest("folds", algo = "sha256"),
    selection_rule_hash = digest::digest("selection", algo = "sha256"),
    metric_context_hash = digest::digest("metric-context", algo = "sha256"),
    cost_model_hash = digest::digest("cost-model", algo = "sha256"),
    risk_chain_hash = digest::digest("risk-chain", algo = "sha256"),
    master_seed = 100L,
    opening_state_policy = "carry_test_state",
    ledgr_version = "0.1.9.4-test"
  )

  payload <- do.call(ledgr:::ledgr_walk_forward_session_payload, fields)
  testthat::expect_identical(
    names(payload),
    c(
      "snapshot_hash", "experiment_hash", "param_grid_hash",
      "fold_list_hash", "selection_rule_hash", "metric_context_hash",
      "cost_model_hash", "risk_chain_hash", "master_seed",
      "opening_state_policy", "walk_forward_schema_version",
      "ledgr_version"
    )
  )

  id <- do.call(ledgr:::ledgr_walk_forward_session_id, fields)
  same <- do.call(ledgr:::ledgr_walk_forward_session_id, fields)
  changed_selection <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(selection_rule_hash = digest::digest("selection-b", algo = "sha256")))
  )
  changed_metric <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(metric_context_hash = digest::digest("metric-b", algo = "sha256")))
  )
  changed_cost <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(cost_model_hash = digest::digest("cost-b", algo = "sha256")))
  )
  changed_risk <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(risk_chain_hash = digest::digest("risk-b", algo = "sha256")))
  )
  changed_seed <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(master_seed = 101L))
  )
  flat_state <- do.call(
    ledgr:::ledgr_walk_forward_session_id,
    utils::modifyList(fields, list(opening_state_policy = "flat_test_state"))
  )

  testthat::expect_match(id, "^[0-9a-f]{64}$")
  testthat::expect_identical(id, same)
  testthat::expect_false(identical(id, changed_selection))
  testthat::expect_false(identical(id, changed_metric))
  testthat::expect_false(identical(id, changed_cost))
  testthat::expect_false(identical(id, changed_risk))
  testthat::expect_false(identical(id, changed_seed))
  testthat::expect_false(identical(id, flat_state))
  testthat::expect_error(
    ledgr:::ledgr_walk_forward_opening_state_policy("reset"),
    class = "ledgr_walk_forward_invalid_identity"
  )
})

testthat::test_that("walk-forward experiment hash excludes separately carried identities", {
  ledgr_test_claim("LCL-1868", block = "LTB-1868",
    rule = "contract-execution-walk-forward-folds", kind = "invariant")
  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA",
    open = 100:102,
    high = 101:103,
    low = 99:101,
    close = 100:102,
    volume = 1000,
    stringsAsFactors = FALSE
  )
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_backtest_config(start = "2020-01-01", end = "2020-01-03", initial_cash = 1000)
  cost_zero <- ledgr_cost_zero()
  cost_bps <- ledgr_cost_spread_bps(5)
  risk_none <- ledgr_risk_none()
  risk_long <- ledgr_risk_long_only()

  cfg_base <- ledgr:::ledgr_config(
    snapshot = snapshot,
    universe = "AAA",
    strategy = strategy,
    backtest = bt,
    cost_model_hash = ledgr_cost_model_hash(cost_zero),
    cost_plan_json = ledgr_cost_plan_json(cost_zero),
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(risk_none),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(risk_none),
    seed = 1L,
    run_id = "run-a"
  )
  cfg_identity_changed <- ledgr:::ledgr_config(
    snapshot = snapshot,
    universe = "AAA",
    strategy = strategy,
    backtest = bt,
    cost_model_hash = ledgr_cost_model_hash(cost_bps),
    cost_plan_json = ledgr_cost_plan_json(cost_bps),
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(risk_long),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(risk_long),
    seed = 2L,
    run_id = "run-b"
  )
  cfg_base_changed <- ledgr:::ledgr_config(
    snapshot = snapshot,
    universe = "AAA",
    strategy = strategy,
    backtest = ledgr_backtest_config(start = "2020-01-01", end = "2020-01-02", initial_cash = 1000),
    cost_model_hash = ledgr_cost_model_hash(cost_zero),
    cost_plan_json = ledgr_cost_plan_json(cost_zero),
    risk_chain_hash = ledgr:::ledgr_risk_chain_hash(risk_none),
    risk_plan_json = ledgr:::ledgr_risk_plan_json(risk_none),
    seed = 1L
  )

  base_hash <- ledgr:::ledgr_walk_forward_experiment_hash(cfg_base)
  testthat::expect_match(base_hash, "^[0-9a-f]{64}$")
  testthat::expect_identical(base_hash, ledgr:::ledgr_walk_forward_experiment_hash(cfg_identity_changed))
  testthat::expect_false(identical(base_hash, ledgr:::ledgr_walk_forward_experiment_hash(cfg_base_changed)))
})

# Executes training sweeps and durable test runs across two folds.
# ledgr-test-profile: review
testthat::test_that("walk-forward orchestrates train sweeps, selected test runs, and persisted happy-path rows", {
  ledgr_test_claim("LCL-1869", block = "LTB-1869",
    rule = "contract-execution-walk-forward-folds", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  fx <- ledgr_wfo_exp()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  wf <- ledgr_walk_forward(
    fx$exp,
    grid = ledgr_wfo_grid(),
    folds = ledgr_wfo_folds(),
    selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 101L
  )
  on.exit(lapply(wf$test_runs, close), add = TRUE)

  testthat::expect_s3_class(wf, "ledgr_walk_forward_results")
  testthat::expect_match(wf$session_id, "^[0-9a-f]{64}$")
  testthat::expect_identical(attr(wf, "db_path", exact = TRUE), fx$snapshot$db_path)
  testthat::expect_identical(attr(wf, "snapshot_id", exact = TRUE), fx$snapshot$snapshot_id)
  testthat::expect_identical(
    attr(wf, "snapshot_hash", exact = TRUE),
    ledgr:::ledgr_precompute_snapshot_meta(fx$snapshot)$snapshot_hash
  )
  testthat::expect_identical(wf$opening_state_policy, "carry_test_state")
  testthat::expect_false(wf$cold_start_distorted)
  testthat::expect_equal(nrow(wf$folds), 2L)
  testthat::expect_equal(length(wf$test_runs), 2L)
  testthat::expect_true(all(wf$folds$status == "DONE"))
  testthat::expect_true(all(!is.na(wf$folds$selected_candidate_key)))
  testthat::expect_true(all(!is.na(wf$folds$test_run_id)))

  scores <- wf$scores
  testthat::expect_true(all(c("train", "test") %in% unique(scores$window)))
  testthat::expect_equal(
    sum(scores$window == "train" & scores$metric_name == "sharpe_ratio"),
    4L
  )
  testthat::expect_equal(
    sum(scores$window == "test" & scores$metric_name == "sharpe_ratio"),
    2L
  )
  testthat::expect_true(all(!is.na(scores$execution_seed)))

  selected <- wf$selected
  testthat::expect_equal(nrow(selected), 2L)
  testthat::expect_true(all(selected$candidate_id == "trade"))
  testthat::expect_named(
    wf$degradation,
    c(
      "fold_seq", "train_window", "test_window", "selected_candidate",
      "selection_metric", "train_metric_value", "test_metric_value",
      "metric_diff_abs", "metric_diff_pct", "warning_flags", "selection_source"
    )
  )
  testthat::expect_equal(nrow(wf$degradation), 2L)
  testthat::expect_true(all(wf$degradation$selection_metric == "sharpe_ratio"))
  testthat::expect_true(all(ledgr:::ledgr_walk_forward_has_flag(wf$degradation$warning_flags, "short_test_window")))
  printed <- utils::capture.output(print(wf))
  degradation_line <- which(grepl("Train/test degradation", printed, fixed = TRUE))[[1]]
  session_line <- which(grepl("^Session:", printed))[[1]]
  testthat::expect_lt(degradation_line, session_line)

  opened <- ledgr:::ledgr_run_store_open(fx$exp$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  session_rows <- DBI::dbGetQuery(
    opened$con,
    "SELECT session_id, opening_state_policy FROM walk_forward_sessions WHERE session_id = ?",
    params = list(wf$session_id)
  )
  fold_rows <- DBI::dbGetQuery(
    opened$con,
    "SELECT fold_seq, selected_candidate_key, test_run_id, status FROM walk_forward_folds WHERE session_id = ? ORDER BY fold_seq",
    params = list(wf$session_id)
  )
  score_rows <- DBI::dbGetQuery(
    opened$con,
    "SELECT DISTINCT fold_seq, \"window\", status FROM walk_forward_scores WHERE session_id = ? ORDER BY fold_seq, \"window\"",
    params = list(wf$session_id)
  )

  testthat::expect_equal(nrow(session_rows), 1L)
  testthat::expect_identical(session_rows$opening_state_policy[[1]], "carry_test_state")
  testthat::expect_equal(nrow(fold_rows), 2L)
  testthat::expect_true(all(fold_rows$status == "DONE"))
  testthat::expect_equal(nrow(score_rows), 4L)
  testthat::expect_true(all(score_rows$status == "DONE"))

  testthat::expect_s3_class(wf$degradation, "ledgr_walk_forward_degradation")
  # full table is still available through as_tibble()
  full <- tibble::as_tibble(wf$degradation)
  testthat::expect_true(all(c("train_window", "test_window", "metric_diff_pct") %in% names(full)))

  out <- utils::capture.output(print(wf$degradation))
  blob <- paste(out, collapse = "\n")
  testthat::expect_match(blob, "# ledgr walk-forward degradation", fixed = TRUE)
  testthat::expect_match(blob, "Hidden columns:", fixed = TRUE)
  testthat::expect_match(blob, "metric_diff_pct", fixed = TRUE)
  testthat::expect_match(blob, "as_tibble()", fixed = TRUE)

  train_score <- wf$scores[
    wf$scores$fold_seq == 1L &
      wf$scores$window == "train" &
      wf$scores$metric_name == "sharpe_ratio" &
      wf$scores$candidate_label == "trade", ,
    drop = FALSE
  ]
  strategy_hash <- ledgr:::ledgr_strategy_source_info(fx$exp$strategy)$hash
  train_unseeded_key <- ledgr:::ledgr_walk_forward_candidate_key(
    params_hash = train_score$params_hash[[1]],
    feature_params_hash = train_score$feature_params_hash[[1]],
    strategy_hash = strategy_hash,
    feature_set_hash = train_score$feature_set_hash[[1]],
    alias_map_hash = train_score$alias_map_hash[[1]],
    metric_context_hash = train_score$metric_context_hash[[1]],
    cost_model_hash = train_score$cost_model_hash[[1]],
    risk_chain_hash = train_score$risk_chain_hash[[1]],
    execution_seed = NA_integer_
  )
  expected_train_seed <- ledgr:::ledgr_walk_forward_execution_seed(
    master_seed = 101L,
    fold_seq = 1L,
    window = "train",
    candidate_key = train_unseeded_key
  )
  testthat::expect_identical(train_score$execution_seed[[1]], expected_train_seed)

  test_score <- wf$scores[
    wf$scores$fold_seq == 1L &
      wf$scores$window == "test" &
      wf$scores$metric_name == "sharpe_ratio", ,
    drop = FALSE
  ]
  expected_test_seed <- ledgr:::ledgr_walk_forward_execution_seed(
    master_seed = 101L,
    fold_seq = 1L,
    window = "test",
    candidate_key = ledgr:::ledgr_walk_forward_candidate_key(
      params_hash = test_score$params_hash[[1]],
      feature_params_hash = test_score$feature_params_hash[[1]],
      strategy_hash = strategy_hash,
      feature_set_hash = test_score$feature_set_hash[[1]],
      alias_map_hash = test_score$alias_map_hash[[1]],
      metric_context_hash = test_score$metric_context_hash[[1]],
      cost_model_hash = test_score$cost_model_hash[[1]],
      risk_chain_hash = test_score$risk_chain_hash[[1]],
      execution_seed = NA_integer_
    )
  )
  testthat::expect_identical(test_score$execution_seed[[1]], expected_test_seed)
})

# Retains the heavy profile for daily and irregular-cadence walk-forward metric evidence.
# ledgr-test-profile: heavy_protocol
testthat::test_that("walk-forward exposes cadence warnings through existing metric boundaries", {
  ledgr_test_claim("LCL-1870", block = "LTB-1870",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  timestamps <- as.POSIXct("2020-01-02 09:00:00", tz = "UTC") + 3600 * 0:11
  bars <- ledgr_wfo_bars()
  bars$ts_utc <- timestamps
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    ledgr_wfo_strategy,
    opening = ledgr_opening(cash = 10000),
    metric_context = ledgr_metric_us_equity(),
    cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_none()
  )
  folds <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold(
        timestamps[[1]],
        timestamps[[6]],
        timestamps[[7]],
        timestamps[[10]],
        fold_seq = 1L
      )
    ),
    constructor = list(type_id = "explicit")
  )
  warning_contexts <- character()

  testthat::expect_warning(
    wf <- withCallingHandlers(
      {
        warning("unrelated cadence test warning")
        ledgr_walk_forward(
          exp,
          grid = ledgr_wfo_grid(),
          folds = folds,
          selection_rule = ledgr_rule_argmax("sharpe_ratio"),
          seed = 909L
        )
      },
      warning = function(w) {
        if (inherits(w, "ledgr_metric_context_cadence_mismatch")) {
          warning_contexts <<- c(warning_contexts, w$context)
          invokeRestart("muffleWarning")
        }
      }
    ),
    "unrelated cadence test warning"
  )
  on.exit(lapply(wf$test_runs, close), add = TRUE)

  testthat::expect_s3_class(wf, "ledgr_walk_forward_results")
  testthat::expect_true("sweep metrics" %in% warning_contexts)
  testthat::expect_true("run metrics" %in% warning_contexts)
  testthat::expect_true(nrow(wf$degradation) > 0L)
})

# Builds durable test runs under the flat opening-state policy.
# ledgr-test-profile: review
testthat::test_that("flat-test state is explicit and marked cold-start distorted", {
  ledgr_test_claim("LCL-1871", block = "LTB-1871",
    rule = "contract-execution-walk-forward-folds", kind = "reference",
    faults = c("drop_hold"))
  fx <- ledgr_wfo_exp()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  wf <- NULL
  testthat::expect_warning(
    wf <- ledgr_walk_forward(
      fx$exp,
      grid = ledgr_wfo_grid(),
      folds = ledgr_wfo_folds(),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 303L,
      opening_state_policy = "flat_test_state"
    ),
    class = "ledgr_walk_forward_cold_start_warning"
  )

  testthat::expect_identical(wf$opening_state_policy, "flat_test_state")
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  testthat::expect_true(wf$cold_start_distorted)
  testthat::expect_true(all(ledgr:::ledgr_walk_forward_has_flag(wf$degradation$warning_flags, "cold_start_distorted")))
  opened <- ledgr:::ledgr_run_store_open(fx$exp$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  session <- DBI::dbGetQuery(
    opened$con,
    "SELECT opening_state_policy, meta_json FROM walk_forward_sessions WHERE session_id = ?",
    params = list(wf$session_id)
  )
  testthat::expect_identical(session$opening_state_policy[[1]], "flat_test_state")
  testthat::expect_match(session$meta_json[[1]], "cold_start_distorted", fixed = TRUE)
})

# Runs training candidates and selected durable test windows with candidate failure.
# ledgr-test-profile: review
testthat::test_that("walk-forward preserves failed train candidate score rows while selecting survivors", {
  ledgr_test_claim("LCL-1872", block = "LTB-1872",
    rule = "contract-execution-walk-forward-folds", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  fx <- ledgr_wfo_exp(strategy = ledgr_wfo_candidate_failure_strategy)
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  wf <- ledgr_walk_forward(
    fx$exp,
    grid = ledgr_grid_named(
      trade = list(strategy = list(qty = 1, threshold = 101, fail = FALSE)),
      broken = list(strategy = list(qty = 1, threshold = 101, fail = TRUE))
    ),
    folds = ledgr_fold_list(
      list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L)),
      constructor = list(type_id = "explicit")
    ),
    selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 505L
  )
  on.exit(lapply(wf$test_runs, close), add = TRUE)

  failed_rows <- wf$scores[
    wf$scores$window == "train" &
      wf$scores$candidate_label == "broken" &
      wf$scores$metric_name == "sharpe_ratio", ,
    drop = FALSE
  ]
  testthat::expect_equal(nrow(failed_rows), 1L)
  testthat::expect_identical(failed_rows$status[[1]], "FAILED")
  testthat::expect_identical(failed_rows$error_class[[1]], "ledgr_strategy_error")
  testthat::expect_identical(wf$folds$status[[1]], "DONE")
  testthat::expect_identical(wf$selected$candidate_id[[1]], "trade")
})

# Persists the failed no-selection session and its training evidence.
# ledgr-test-profile: review
testthat::test_that("walk-forward persists no-selection failure evidence", {
  ledgr_test_claim("LCL-1873", block = "LTB-1873",
    rule = "contract-execution-walk-forward-folds", kind = "negative")
  fx <- ledgr_wfo_exp(strategy = ledgr_wfo_candidate_failure_strategy)
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1873_1",
    ledgr_walk_forward(
      fx$exp,
      grid = ledgr_grid_named(broken = list(strategy = list(qty = 1, threshold = 101, fail = TRUE))),
      folds = ledgr_fold_list(
        list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L)),
        constructor = list(type_id = "explicit")
      ),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 606L,
      no_selection = "fail"
    ))

  opened <- ledgr:::ledgr_run_store_open(fx$exp$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  session <- DBI::dbGetQuery(opened$con, "SELECT meta_json FROM walk_forward_sessions")
  folds <- DBI::dbGetQuery(opened$con, "SELECT status, selected_at_utc FROM walk_forward_folds")
  scores <- DBI::dbGetQuery(
    opened$con,
    "SELECT DISTINCT status, error_class FROM walk_forward_scores"
  )

  testthat::expect_equal(nrow(session), 1L)
  testthat::expect_match(session$meta_json[[1]], "\"status\":\"FAILED\"", fixed = TRUE)
  testthat::expect_identical(folds$status[[1]], "FAILED")
  testthat::expect_true(is.na(folds$selected_at_utc[[1]]))
  testthat::expect_true(all(scores$status == "FAILED"))
  testthat::expect_true("ledgr_strategy_error" %in% scores$error_class)
})

# Builds a failing durable test run and inspects its session and training rows.
# ledgr-test-profile: review
testthat::test_that("walk-forward test-run failure preserves train rows and fails the session", {
  ledgr_test_claim("LCL-1874", block = "LTB-1874",
    rule = "contract-execution-walk-forward-folds", kind = "negative",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "lost_parent", "sizing_skip_recorded", "targets_wrong_refusal"))
  fx <- ledgr_wfo_exp(strategy = ledgr_wfo_test_failure_strategy)
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  testthat::expect_error(
    ledgr_walk_forward(
      fx$exp,
      grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101))),
      folds = ledgr_fold_list(
        list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L)),
        constructor = list(type_id = "explicit")
      ),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 707L
    ),
    class = "ledgr_test_run_failure"
  )

  opened <- ledgr:::ledgr_run_store_open(fx$exp$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  session <- DBI::dbGetQuery(opened$con, "SELECT meta_json FROM walk_forward_sessions")
  folds <- DBI::dbGetQuery(opened$con, "SELECT status, test_run_id FROM walk_forward_folds")
  scores <- DBI::dbGetQuery(
    opened$con,
    "SELECT DISTINCT \"window\", status FROM walk_forward_scores"
  )

  testthat::expect_match(session$meta_json[[1]], "\"status\":\"FAILED\"", fixed = TRUE)
  testthat::expect_identical(folds$status[[1]], "FAILED")
  testthat::expect_true(nzchar(folds$test_run_id[[1]]))
  testthat::expect_identical(unique(scores$window), "train")
  testthat::expect_true(all(scores$status == "DONE"))
})

# Builds a durable fold before injecting an interruption and close failure.
# ledgr-test-profile: review
testthat::test_that("terminal cleanup closes test handles without masking the terminal error", {
  ledgr_test_claim("LCL-0070", block = "LTB-0070",
    rule = "contract-execution-walk-forward-folds", kind = "negative",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal", "write_in_loop", "zv_valued_prefix_reported"))
  fx <- ledgr_wfo_exp()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  withr::local_options(list(ledgr.walk_forward_interrupt_after_completed_folds = 1L))
  closed_states <- list()
  original_close <- ledgr:::close.ledgr_backtest
  testthat::local_mocked_bindings(
    close.ledgr_backtest = function(con, ...) {
      original_close(con, ...)
      closed_states[[length(closed_states) + 1L]] <<- con$.state
      rlang::abort("injected close failure", class = "ledgr_close_probe")
    },
    .package = "ledgr"
  )

  err <- tryCatch(
    ledgr_walk_forward(
      fx$exp,
      grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101))),
      folds = ledgr_wfo_folds(),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 809L
    ),
    interrupt = function(e) e,
    error = function(e) e
  )

  testthat::expect_s3_class(err, "interrupt")
  testthat::expect_length(closed_states, 1L)
  testthat::expect_true(closed_states[[1L]]$closed)
})

# Retains the heavy profile for completed and interrupted durable sessions and raw row inspection.
# ledgr-test-profile: heavy_protocol
testthat::test_that("walk-forward inspection helpers reopen completed and partial sessions read-only", {
  ledgr_test_claim("LCL-1876", block = "LTB-1876",
    rule = "contract-execution-walk-forward-folds", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  fx <- ledgr_wfo_exp(n_days = 10L)
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)

  wf <- ledgr_walk_forward(
    fx$exp,
    grid = ledgr_wfo_grid(),
    folds = ledgr_wfo_folds(),
    selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 41L
  )
  on.exit(invisible(lapply(wf$test_runs, close)), add = TRUE)
  opened <- ledgr:::ledgr_run_store_open(fx$snapshot$db_path)
  counts_before <- DBI::dbGetQuery(opened$con, "
    SELECT
      (SELECT COUNT(*) FROM walk_forward_sessions WHERE session_id = ?) AS sessions,
      (SELECT COUNT(*) FROM walk_forward_folds WHERE session_id = ?) AS folds,
      (SELECT COUNT(*) FROM walk_forward_scores WHERE session_id = ?) AS scores",
    params = list(wf$session_id, wf$session_id, wf$session_id)
  )
  ledgr:::ledgr_run_store_close(opened)

  reopened <- ledgr_walk_forward_open(fx$snapshot, wf$session_id)
  scores <- ledgr_walk_forward_scores(fx$snapshot, wf$session_id)
  folds <- ledgr_walk_forward_folds(fx$snapshot, wf$session_id)

  opened <- ledgr:::ledgr_run_store_open(fx$snapshot$db_path)
  session_meta <- DBI::dbGetQuery(
    opened$con,
    "SELECT meta_json FROM walk_forward_sessions WHERE session_id = ?",
    params = list(wf$session_id)
  )$meta_json[[1L]]
  ledgr:::ledgr_run_store_close(opened)
  testthat::expect_identical(
    ledgr:::ledgr_json_read_nested(session_meta)$identity_rule_version,
    6L
  )

  testthat::expect_s3_class(reopened, "ledgr_walk_forward_results")
  testthat::expect_identical(attr(reopened, "db_path", exact = TRUE), fx$snapshot$db_path)
  testthat::expect_identical(attr(reopened, "snapshot_id", exact = TRUE), fx$snapshot$snapshot_id)
  testthat::expect_identical(
    attr(reopened, "snapshot_hash", exact = TRUE),
    ledgr:::ledgr_precompute_snapshot_meta(fx$snapshot)$snapshot_hash
  )
  testthat::expect_identical(reopened$status, "DONE")
  testthat::expect_equal(nrow(scores), nrow(wf$scores))
  testthat::expect_equal(nrow(folds), nrow(wf$folds))
  testthat::expect_identical(reopened$degradation, wf$degradation)
  testthat::expect_equal(nrow(reopened$selected), nrow(wf$selected))
  testthat::expect_identical(names(reopened$selected), names(wf$selected))
  testthat::expect_identical(reopened$selected$test_run_id, wf$selected$test_run_id)
  testthat::expect_equal(reopened$selected$sharpe_ratio, wf$selected$sharpe_ratio)
  testthat::expect_identical(unlist(reopened$test_runs, use.names = FALSE), wf$selected$test_run_id)

  old_meta <- ledgr:::ledgr_json_read_nested(session_meta)
  old_meta$identity_rule_version <- 3L
  opened <- ledgr:::ledgr_run_store_open(fx$snapshot$db_path)
  DBI::dbExecute(
    opened$con,
    "UPDATE walk_forward_sessions SET meta_json = ? WHERE session_id = ?",
    params = list(as.character(ledgr:::canonical_json(old_meta)), wf$session_id)
  )
  ledgr:::ledgr_run_store_close(opened)
  testthat::expect_error(
    ledgr_walk_forward_open(fx$snapshot, wf$session_id),
    class = "ledgr_walk_forward_invalid_session"
  )
  opened <- ledgr:::ledgr_run_store_open(fx$snapshot$db_path)
  DBI::dbExecute(
    opened$con,
    "UPDATE walk_forward_sessions SET meta_json = ? WHERE session_id = ?",
    params = list(session_meta, wf$session_id)
  )
  ledgr:::ledgr_run_store_close(opened)

  opened <- ledgr:::ledgr_run_store_open(fx$snapshot$db_path)
  counts_after <- DBI::dbGetQuery(opened$con, "
    SELECT
      (SELECT COUNT(*) FROM walk_forward_sessions WHERE session_id = ?) AS sessions,
      (SELECT COUNT(*) FROM walk_forward_folds WHERE session_id = ?) AS folds,
      (SELECT COUNT(*) FROM walk_forward_scores WHERE session_id = ?) AS scores",
    params = list(wf$session_id, wf$session_id, wf$session_id)
  )
  ledgr:::ledgr_run_store_close(opened)
  testthat::expect_identical(counts_after, counts_before)

  partial_fx <- ledgr_wfo_exp(n_days = 10L)
  on.exit(ledgr_snapshot_close(partial_fx$snapshot), add = TRUE)
  withr::local_options(list(ledgr.walk_forward_interrupt_after_completed_folds = 1L))
  err <- tryCatch(
    ledgr_walk_forward(
      partial_fx$exp,
      grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101))),
      folds = ledgr_wfo_folds(),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 42L
    ),
    interrupt = function(e) e
  )
  testthat::expect_s3_class(err, "interrupt")
  opened <- ledgr:::ledgr_run_store_open(partial_fx$snapshot$db_path)
  partial_session <- DBI::dbGetQuery(opened$con, "SELECT session_id, meta_json FROM walk_forward_sessions")
  partial_id <- partial_session$session_id[[1]]
  partial_folds <- DBI::dbGetQuery(opened$con,
    "SELECT fold_seq, status FROM walk_forward_folds WHERE session_id = ? ORDER BY fold_seq",
    params = list(partial_id))
  partial_score_windows <- DBI::dbGetQuery(opened$con,
    'SELECT DISTINCT fold_seq, "window" FROM walk_forward_scores WHERE session_id = ? ORDER BY fold_seq, "window"',
    params = list(partial_id))
  testthat::expect_match(partial_session$meta_json[[1]], '"status":"PARTIAL"', fixed = TRUE)
  testthat::expect_equal(nrow(partial_folds), 1L)
  testthat::expect_identical(partial_folds$status[[1]], "DONE")
  testthat::expect_identical(unique(partial_score_windows$fold_seq), 1L)
  testthat::expect_true(all(c("train", "test") %in% partial_score_windows$window))
  ledgr:::ledgr_run_store_close(opened)
  partial_reopened <- ledgr_walk_forward_open(partial_fx$snapshot, partial_id)
  testthat::expect_identical(partial_reopened$status, "PARTIAL")
  testthat::expect_equal(nrow(partial_reopened$folds), 1L)

  testthat::expect_error(
    ledgr_walk_forward_open(fx$snapshot, "does-not-exist"),
    class = "ledgr_walk_forward_session_not_found"
  )

  mismatch_bars <- ledgr_wfo_bars(10L)
  mismatch_bars$close <- mismatch_bars$close + 1
  mismatch_snapshot <- ledgr_snapshot_from_df(
    mismatch_bars,
    db_path = fx$snapshot$db_path,
    snapshot_id = "walk-forward-mismatch"
  )
  on.exit(ledgr_snapshot_close(mismatch_snapshot), add = TRUE)
  testthat::expect_error(
    ledgr_walk_forward_open(mismatch_snapshot, wf$session_id),
    class = "ledgr_walk_forward_snapshot_hash_mismatch"
  )

  testthat::expect_identical(partial_reopened$folds$status[[1]], "DONE")
  testthat::expect_identical(unique(partial_reopened$scores$fold_seq), 1L)
  testthat::expect_true(all(c("train", "test") %in% partial_reopened$scores$window))
})

testthat::test_that("session provenance keeps the creation time of day", {
  ledgr_test_claim("LCL-1877", block = "LTB-1877",
    rule = "contract-execution-walk-forward-folds", kind = "reference",
    defect = "Parsing canonical ISO timestamps without an explicit format truncated session creation to midnight.")
  # `ledgr_normalize_ts_utc()` emits ISO8601 with `T`/`Z`. Parsing that back
  # without an explicit format falls through to `%Y-%m-%d` and silently
  # truncates the recorded instant to midnight. Exercise the real creation
  # path, not the parser, so the regression cannot return unnoticed.
  before <- Sys.time()
  row <- ledgr:::ledgr_walk_forward_session_row(
    identity = list(
      session_id = "session-provenance",
      snapshot_hash = digest::digest("snapshot", algo = "sha256"),
      experiment_hash = digest::digest("experiment", algo = "sha256"),
      param_grid_hash = digest::digest("grid", algo = "sha256"),
      fold_list_hash = digest::digest("fold-list", algo = "sha256"),
      selection_rule_hash = digest::digest("selection", algo = "sha256"),
      metric_context_hash = digest::digest("metric", algo = "sha256"),
      cost_model_hash = digest::digest("cost", algo = "sha256"),
      risk_chain_hash = digest::digest("risk", algo = "sha256")
    ),
    master_seed = 12L,
    opening_state_policy = "carry_test_state",
    cold_start_distorted = FALSE
  )
  after <- Sys.time()

  testthat::expect_s3_class(row$created_at_utc, "POSIXct")
  # Canonical persistence is whole-second precision, so allow truncation of
  # the fractional second while still detecting any date-only conversion.
  testthat::expect_gte(as.numeric(row$created_at_utc), as.numeric(before) - 1)
  testthat::expect_lte(as.numeric(row$created_at_utc), as.numeric(after) + 1)
})
