# contracts.md#contract-execution-identity, and the stored built-in rebuild of
# contracts.md#contract-context-strict-features, the schedule-argument identity
# of contracts.md#contract-execution-fold-core and the declaration identity of
# contracts.md#contract-context-indicator-computation
# Reference: identity equality/sensitivity through real configurations and
# observable feature-driven fills. No closure-source hash literals.

test_that("walk-forward recovery locators stay outside run, candidate and session identity", {
  strategy <- function(ctx, params) c(AAA = 1)
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-07", train_window = "3 days", test_window = "3 days")
  identities <- locators <- list()
  for (id in c("first-store", "second-store")) {
    snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:15))),
      snapshot_id = id, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, strategy,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return"), seed = 12L)
    on.exit(lapply(wf$test_runs, close), add = TRUE)
    locators[[id]] <- attributes(wf)[c("db_path", "snapshot_id", "snapshot_hash")]
    identities[[id]] <- list(config_hash = ledgr:::config_hash(wf$test_runs[[1]]$config),
      candidate_key = wf$scores$candidate_key, session_id = wf$session_id)
    lapply(wf$test_runs, close)
    ledgr::ledgr_snapshot_close(snapshot)
  }
  expect_false(identical(locators[[1]]$db_path, locators[[2]]$db_path))
  expect_identical(vapply(locators, `[[`, "", "snapshot_id"), c(`first-store` = "first-store", `second-store` = "second-store"))
  expect_identical(locators[[1]]$snapshot_hash, locators[[2]]$snapshot_hash)
  expect_identical(identities[[1]], identities[[2]])
})

test_that("content-equivalent snapshots share rule 8 execution identity across IDs and stores", {
  bars <- constant_bars(list(AAA = c(10, 10, 12)))
  strategy <- function(ctx, params) c(AAA = 1)
  configs <- list()
  for (id in c("first", "second", "first")) {
    if (length(configs) == 2L) bars <- constant_bars(list(AAA = c(10, 10, 13)))
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = id, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()), run_id = paste0("identity-", length(configs)))
    on.exit(close(run), add = TRUE)
    configs[[length(configs) + 1L]] <- unclass(run$config)
    close(run)
    ledgr::ledgr_snapshot_close(snapshot)
  }
  hashes <- vapply(configs, ledgr:::config_hash, "")
  expect_identical(hashes[[1]], hashes[[2]])
  expect_false(identical(hashes[[1]], hashes[[3]]))
  expect_identical(configs[[1]]$identity_rule_version, 8L)
  for (bad in list(NULL, 6, 5L, "6", 7L, 8, "8")) {
    config <- configs[[1]]
    config$identity_rule_version <- bad
    expect_error(ledgr:::config_hash(config), class = "ledgr_invalid_config")
  }
  config <- configs[[1]]
  config$run_id <- "elsewhere"
  config$db_path <- "elsewhere.duckdb"
  config$data$snapshot_db_path <- "other.duckdb"
  config$data$snapshot_id <- "other"
  config$alias_map_order <- rev(config$alias_map_order)
  config$sweep_retention <- ledgr::ledgr_sweep_retention(returns = "completed")
  expect_identical(ledgr:::config_hash(config), hashes[[1]])
  config$engine$seed <- 19L
  expect_false(identical(ledgr:::config_hash(config), hashes[[1]]))
})

test_that("quantity steps enter execution identity only through the effective fractional policy", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12), BBB = c(5, 6, 7))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  meta <- ledgr:::ledgr_precompute_snapshot_meta(snapshot)
  config <- function(...) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(), ...)
    ledgr:::ledgr_walk_forward_base_config(exp, meta)
  }
  hash <- function(cfg) ledgr:::config_hash(cfg)
  whole <- config()
  expect_false("sizing" %in% names(whole))
  for (same in list(config(quantity_step = NULL), config(quantity_step = c(AAA = 1, BBB = 1)))) {
    expect_identical(hash(same), hash(whole))
  }
  stepped <- config(quantity_step = c(BBB = 1e-7, AAA = 1e-5))
  # contracts.md#contract-json-durable-bytes: the stored member's canonical bytes.
  expect_match(as.character(ledgr:::canonical_json(unclass(stepped))),
    "\"sizing\":{\"quantity_step\":{\"digits\":[5,7],\"instrument_ids\":[\"AAA\",\"BBB\"],\"rule_version\":1}}", fixed = TRUE)
  expect_identical(hash(config(quantity_step = c(AAA = 1e-5, BBB = 1e-7))), hash(stepped))
  others <- c(hash(whole), hash(stepped), hash(config(quantity_step = c(AAA = 1e-4, BBB = 1e-7))),
    hash(config(quantity_step = c(AAA = 1e-5))))
  expect_false(anyDuplicated(others) > 0L)

  # Walk-forward candidate identity binds the policy; a whole-unit key is the
  # key without it.
  h <- strrep("a", 64L)
  key <- function(...) {
    ledgr:::ledgr_walk_forward_candidate_identity(h, h, h, h, h, h, h, h,
      master_seed = 3L, fold_seq = 1L, window = "train", ...)$candidate_key
  }
  expect_identical(key(quantity_step = NULL), key())
  expect_false(identical(key(quantity_step = stepped$sizing$quantity_step), key()))

  # A malformed stored policy refuses, and is not repaired.
  policy_refused <- function(policy) {
    cfg <- stepped
    cfg$sizing$quantity_step <- policy
    expect_error(ledgr:::validate_ledgr_config(cfg), class = "ledgr_invalid_quantity_step_policy")
  }
  good <- stepped$sizing$quantity_step
  policy_refused(c(good, list(extra = 1L)))
  policy_refused(list(rule_version = 1L, instrument_ids = c("BBB", "AAA"), digits = c(7L, 5L)))
  policy_refused(list(rule_version = 2L, instrument_ids = "AAA", digits = 5L))
  policy_refused(list(rule_version = 1L, instrument_ids = "AAA", digits = 8L))
  policy_refused(list(rule_version = 1L, instrument_ids = c("AAA", "BBB"), digits = c(5, 7)))
  policy_refused(list())
  # A member present but null is not whole units under another hash: it
  # refuses, in a config and in a candidate's records (close review F1).
  present_null <- whole
  present_null$sizing <- list(quantity_step = NULL)
  expect_error(ledgr:::validate_ledgr_config(present_null), class = "ledgr_invalid_quantity_step_policy")
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list()))), 1L)
  key <- ledgr::ledgr_candidate_reproduction_key(candidate)
  in_provenance <- candidate
  in_provenance$provenance["quantity_step"] <- list(NULL)
  expect_error(ledgr::ledgr_candidate_reproduction_key(in_provenance), class = "ledgr_invalid_quantity_step_policy")
  in_sweep <- candidate
  in_sweep$sweep_meta$execution_assumptions["quantity_step"] <- list(NULL)
  expect_error(ledgr::ledgr_candidate_reproduction_key(in_sweep), class = "ledgr_invalid_quantity_step_policy")
  expect_identical(ledgr::ledgr_candidate_reproduction_key(candidate), key)
})

test_that("direct indicator captures change feature identity and observable fills", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  feature <- function(shift) {
    force(shift)
    ledgr::ledgr_indicator("shifted", function(window) tail(window$close, 1) + shift, requires_bars = 1L)
  }
  strategy <- function(ctx, params) c(AAA = if (ctx$shifted[["AAA"]] > 15) 1 else 0)
  identities <- character()
  for (shift in c(0, 10)) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, features = list(feature(shift)),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    run <- ledgr::ledgr_run(exp)
    on.exit(close(run), add = TRUE)
    identities <- c(identities, run$config$features$feature_set_hash)
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), if (shift == 0) 1000 else 1002)
    expect_identical(nrow(ledgr::ledgr_results(run, "fills")), if (shift == 0) 0L else 1L)
    close(run)
  }
  expect_false(identical(identities[[1]], identities[[2]]))
})

test_that("concrete feature parameters change feature identity while authored aliases stay stable", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n")),
      prior = ledgr::ledgr_ind_sma(1)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(2L, 3L))))
  first <- ledgr::ledgr_candidate(sweep, 1L)$provenance
  second <- ledgr::ledgr_candidate(sweep, 2L)$provenance
  expect_false(identical(first$feature_set_hash, second$feature_set_hash))
  configs <- lapply(1:2, function(k) {
    run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, k), run_id = paste0("feature-params-", k))
    on.exit(close(run), add = TRUE)
    run$config
  })
  expect_false(identical(configs[[1]]$feature_params_hash, configs[[2]]$feature_params_hash))
  expect_match(configs[[1]]$alias_map_hash, "^[0-9a-f]{64}$")
  expect_identical(configs[[1]]$alias_map_hash, configs[[2]]$alias_map_hash)
  reversed <- unclass(configs[[1]])
  reversed$alias_map_order <- rev(reversed$alias_map_order)
  expect_false(identical(reversed$alias_map_order, configs[[1]]$alias_map_order))
  expect_identical(ledgr:::config_hash(reversed), ledgr:::config_hash(configs[[1]]))
})

test_that("walk-forward candidate and session identities bind their inputs at separate layers", {
  fields <- list(params_hash = strrep("a", 64), feature_params_hash = strrep("b", 64), strategy_hash = "strategy",
    feature_set_hash = "set", alias_map_hash = "aliases", metric_context_hash = "metrics",
    cost_model_hash = "cost", risk_chain_hash = "risk")
  base <- do.call(ledgr:::ledgr_walk_forward_candidate_identity,
    c(fields, list(master_seed = 19L, fold_seq = 1L, window = "train")))
  changes <- c(lapply(names(fields), function(field) stats::setNames(list(strrep("c", 64)), field)),
    list(list(master_seed = 20L), list(fold_seq = 2L), list(window = "test")))
  for (change in changes) {
    args <- utils::modifyList(c(fields, list(master_seed = 19L, fold_seq = 1L, window = "train")), change)
    expect_false(identical(do.call(ledgr:::ledgr_walk_forward_candidate_identity, args)$candidate_key, base$candidate_key))
  }
  session <- list(snapshot_hash = "snapshot", experiment_hash = "experiment", param_grid_hash = "grid",
    fold_list_hash = "folds", selection_rule_hash = "selection", metric_context_hash = "metric",
    cost_model_hash = "cost", risk_chain_hash = "risk", master_seed = 19L, opening_state_policy = "carry_test_state")
  id <- do.call(ledgr:::ledgr_walk_forward_session_id, session)
  for (field in c("snapshot_hash", "experiment_hash", "param_grid_hash", "fold_list_hash", "selection_rule_hash",
    "metric_context_hash", "cost_model_hash", "risk_chain_hash")) {
    changed <- session
    changed[[field]] <- "changed"
    expect_false(identical(do.call(ledgr:::ledgr_walk_forward_session_id, changed), id))
  }
  for (change in list(list(master_seed = 20L), list(opening_state_policy = "flat_test_state"))) {
    expect_false(identical(do.call(ledgr:::ledgr_walk_forward_session_id, utils::modifyList(session, change)), id))
  }
  fail <- do.call(ledgr:::ledgr_walk_forward_session_payload, c(session, list(no_selection = "fail")))
  expect_false("no_selection" %in% names(fail))
  expect_false(identical(id, do.call(ledgr:::ledgr_walk_forward_session_id, c(session, list(no_selection = "previous")))))
})

test_that("walk-forward candidate overrides verify snapshot ID and hash while allowing another path", {
  bars <- constant_bars(list(AAA = as.numeric(10:18)))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "identity", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-03",
    "2020-01-04", "2020-01-06", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  lapply(wf$test_runs, close)
  ledgr::ledgr_snapshot_close(snapshot)
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(snapshot$db_path, path))
  same <- ledgr::ledgr_snapshot_open(path, "identity")
  on.exit(ledgr::ledgr_snapshot_close(same), add = TRUE)
  expect_s3_class(ledgr::ledgr_candidate(wf, 1L, snapshot = same), "ledgr_sweep_candidate")
  others <- list(
    ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "other", db_path = tempfile(fileext = ".duckdb")),
    ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(11:19))), snapshot_id = "identity",
      db_path = tempfile(fileext = ".duckdb")))
  on.exit(lapply(others, ledgr::ledgr_snapshot_close), add = TRUE)
  for (other in others) {
    expect_error(ledgr::ledgr_candidate(wf, 1L, snapshot = other),
      class = "ledgr_walk_forward_snapshot_override_mismatch")
  }
})

test_that("scheduled candidates retain distinct authored and resolved schedule identity", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:44)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    schedule = ledgr::ledgr_schedule_from_param("when"),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    week = list(strategy = list(when = "week_start")),
    month = list(strategy = list(when = "month_start"))))
  first <- ledgr::ledgr_candidate(sweep, "week")$provenance
  second <- ledgr::ledgr_candidate(sweep, "month")$provenance
  expect_identical(first$schedule_hash, second$schedule_hash)
  expect_false(identical(first$resolved_schedule_hash, second$resolved_schedule_hash))
  expect_match(first$schedule_hash, "^[0-9a-f]{64}$")
  # The saved sweep, the reproduction key, promotion and a walk-forward
  # candidate carry the same authored and resolved identities (LCL-0499).
  hashes <- c("schedule_hash", "resolved_schedule_hash")
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "scheduled")
  reopened <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(snapshot, "scheduled"), "week")
  expect_identical(reopened$provenance[hashes], first[hashes])
  expect_identical(reopened$provenance$resolved_schedule$type_id, "week_start")
  key <- ledgr::ledgr_candidate_reproduction_key(reopened)
  expect_identical(key$strategy_schedule[hashes], first[hashes])
  run <- ledgr::ledgr_promote(exp, reopened, run_id = "scheduled-promoted")
  on.exit(close(run), add = TRUE)
  check <- ledgr::ledgr_promotion_context(run)$identity_check
  expect_identical(c(check$candidate$schedule_hash, check$promoting$schedule_hash), rep(first$schedule_hash, 2L))
  expect_identical(check$mismatched, character())
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-14T16:00:00Z",
    "2020-01-15", "2020-01-28T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_strategy_grid(when = "week_start"), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_identical(ledgr::ledgr_candidate(wf, 1L)$provenance[hashes], first[hashes])
})

test_that("weekday and month-day arguments enter config identity while the strategy source and tier ignore the schedule", {
  # Daily sessions from Wednesday 2020-01-01 to 2020-02-04; AAA closes and
  # opens at 9 + k on day k. Mondays are Jan 6, 13, 20, 27 and Feb 3.
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:44)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  schedules <- list(every = NULL, monday = ledgr::ledgr_schedule_weekday("monday"),
    tuesday = ledgr::ledgr_schedule_weekday("tuesday"), day5 = ledgr::ledgr_schedule_month_day(5),
    day6 = ledgr::ledgr_schedule_month_day(6))
  runs <- lapply(names(schedules), function(id) {
    run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy, schedule = schedules[[id]],
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()), run_id = id)
    on.exit(close(run), add = TRUE)
    list(hash = ledgr:::config_hash(run$config), info = ledgr::ledgr_run_info(snapshot, id),
      equity = tail(ledgr::ledgr_results(run, "equity")$equity, 1))
  })
  expect_identical(anyDuplicated(vapply(runs, `[[`, "", "hash")), 0L)
  info <- lapply(runs, `[[`, "info")
  expect_identical(vapply(info, `[[`, 0L, "decision_pulse_count"), c(35L, 5L, 5L, 1L, 1L))
  # The first decision fills at the next open: 1000 - open + 44 at the end.
  expect_identical(vapply(runs, `[[`, 0, "equity"), c(1033, 1028, 1027, 1029, 1028))
  # LCL-0494: the schedule moves config identity only; the strategy source
  # hash and the preflight tier are those of the unscheduled function.
  expect_length(unique(vapply(info, `[[`, "", "strategy_source_hash")), 1L)
  expect_identical(unique(vapply(info, `[[`, "", "reproducibility_level")), "tier_1")
})

test_that("a config carrying a retired engine field or control key refuses, in memory and when stored", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()), run_id = "retired")
  config <- unclass(run$config)
  close(run)
  expect_silent(ledgr:::validate_ledgr_config(config))
  for (field in c("execution_mode", "checkpoint_every")) {
    changed <- config
    changed$engine[[field]] <- if (field == "execution_mode") "audit_log" else 10L
    expect_error(ledgr:::validate_ledgr_config(changed), paste0("engine.", field), fixed = TRUE,
      class = "ledgr_invalid_config")
  }
  for (key in c("execution_mode", "event_mode", "db_live", "checkpoint_every", "telemetry_stride")) {
    changed <- config
    changed$engine$control <- stats::setNames(list(1L), key)
    e <- expect_error(ledgr:::validate_ledgr_config(changed), key, fixed = TRUE, class = "ledgr_retired_control")
    expect_s3_class(e, "ledgr_invalid_args")
  }
  # A stored config still carrying the field is refused on reopening, not stripped.
  DBI::dbExecute(ledgr:::get_connection(snapshot), paste("UPDATE runs SET config_json =",
    "replace(config_json, '\"engine\":{', '\"engine\":{\"execution_mode\":\"audit_log\",') WHERE run_id = 'retired'"))
  e <- expect_error(ledgr::ledgr_run_open(snapshot, "retired"), class = "ledgr_invalid_run")
  expect_s3_class(e$parent, "ledgr_invalid_config")
})

test_that("stored runs, saved sweeps and walk-forward sessions under another identity rule are refused", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  con <- ledgr:::get_connection(snapshot)
  close(ledgr::ledgr_run(exp, run_id = "rule"))
  json <- DBI::dbGetQuery(con, "SELECT config_json FROM runs WHERE run_id = 'rule'")$config_json
  expect_match(json, '"identity_rule_version":8,', fixed = TRUE)
  # A different rule, a differently typed rule and a missing rule.
  for (stored in c('"identity_rule_version":6,', '"identity_rule_version":"8",', "")) {
    DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'rule'",
      params = list(sub('"identity_rule_version":8,', stored, json, fixed = TRUE)))
    e <- expect_error(ledgr::ledgr_run_open(snapshot, "rule"), class = "ledgr_invalid_run")
    expect_s3_class(e$parent, "ledgr_invalid_config")
    expect_match(conditionMessage(e$parent), "identity_rule_version must be the integer 8L", fixed = TRUE)
  }
  DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'rule'", params = list(json))
  reopened <- ledgr::ledgr_run_open(snapshot, "rule")
  expect_identical(reopened$config$identity_rule_version, 8L)
  close(reopened)
  ledgr::ledgr_sweep_save(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)), snapshot, sweep_id = "rule")
  DBI::dbExecute(con, "UPDATE sweeps SET identity_rule_version = 6")
  e <- expect_error(ledgr::ledgr_sweep_open(snapshot, "rule"), "identity rule 6", fixed = TRUE,
    class = "ledgr_sweep_schema_incompatible")
  expect_s3_class(e, "ledgr_invalid_store")
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-07", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  lapply(wf$test_runs, close)
  meta <- DBI::dbGetQuery(con, "SELECT meta_json FROM walk_forward_sessions")$meta_json
  expect_match(meta, '"identity_rule_version":8,', fixed = TRUE)
  for (stored in c(sub('"identity_rule_version":8,', '"identity_rule_version":6,', meta, fixed = TRUE),
                   sub('"identity_rule_version":8,', '"identity_rule_version_x":8,', meta, fixed = TRUE),
                   sub('"identity_rule_version":8,', "", meta, fixed = TRUE))) {
    DBI::dbExecute(con, "UPDATE walk_forward_sessions SET meta_json = ?", params = list(stored))
    expect_error(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id), class = "ledgr_walk_forward_invalid_session")
  }
  DBI::dbExecute(con, "UPDATE walk_forward_sessions SET meta_json = ?", params = list(meta))
  expect_identical(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)$status, "DONE")
})

# LDG-3318: a stored config whose identity rule key is only a near-miss name has no
# identity rule: R's partial `$` matching must not read the near miss as rule 8.
test_that("a stored config with a near-miss identity rule key refuses as a missing rule", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:13))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  con <- ledgr:::get_connection(snapshot)
  close(ledgr::ledgr_run(exp, run_id = "near-miss"))
  json <- DBI::dbGetQuery(con, "SELECT config_json FROM runs WHERE run_id = 'near-miss'")$config_json
  DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'near-miss'",
    params = list(sub('"identity_rule_version":8,', '"identity_rule_version_x":8,', json, fixed = TRUE)))
  e <- expect_error(ledgr::ledgr_run_open(snapshot, "near-miss"), class = "ledgr_invalid_run")
  expect_s3_class(e$parent, "ledgr_invalid_config")
  expect_match(conditionMessage(e$parent), "identity_rule_version must be the integer 8L", fixed = TRUE)
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'near-miss'")
  expect_error(ledgr::ledgr_run(exp, run_id = "near-miss"), "has an invalid current identity record",
    fixed = TRUE, class = "ledgr_invalid_config")
  DBI::dbExecute(con, "UPDATE runs SET status = 'DONE', config_json = ? WHERE run_id = 'near-miss'",
    params = list(json))
  reopened <- ledgr::ledgr_run_open(snapshot, "near-miss")
  on.exit(close(reopened), add = TRUE)
  expect_identical(reopened$config$identity_rule_version, 8L)
})

# Routed to LDG-3304 (LTB-0309, contracts.md#contract-context-indicator-computation):
# each declared-session history declaration enters the feature fingerprint,
# the bar-native fingerprint omits them.
test_that("declared-session fingerprints bind each history declaration while bar-native fingerprints omit them", {
  declared <- availability_snapshot(list(AAA = as.numeric(10:15)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(declared), add = TRUE)
  native <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:15))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(native), add = TRUE)
  base <- list(id = "last", fn = function(window) tail(window$close, 1), requires_bars = 1L,
    series_fn = function(bars) bars$close, history_class = "bounded")
  variants <- list(base = list(), series_fn = list(series_fn = function(bars) bars[["close"]]),
    stable_after = list(stable_after = 2L), input_carry = list(input_carry = "excluded"),
    required_fields = list(required_fields = c("open", "close")),
    history_class = list(history_class = "history_dependent"), tolerance = list(tolerance = 1e-6))
  identity <- function(snapshot) {
    vapply(names(variants), function(v) {
      feature <- do.call(ledgr::ledgr_indicator, utils::modifyList(base, variants[[v]]))
      run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
        features = list(feature), opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()),
        run_id = v)
      on.exit(close(run), add = TRUE)
      run$config$features$defs[[1]]$fingerprint
    }, "")
  }
  on_sessions <- identity(declared)
  expect_identical(anyDuplicated(on_sessions), 0L)
  on_bars <- identity(native)
  expect_identical(unname(on_bars[c("input_carry", "required_fields", "history_class", "tolerance")]),
    rep(on_bars[["base"]], 4L))
  expect_identical(anyDuplicated(on_bars[c("base", "series_fn", "stable_after")]), 0L)
  expect_false(any(on_bars %in% on_sessions))
})

# Routed by LDG-3305 and LDG-3307 (LTB-1704): alias identity must not depend
# on the order in which the same aliases are declared.
test_that("the same two aliases declared in opposite orders give equal alias and config identity", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  declared <- list(
    slow_first = ledgr::ledgr_feature_map(slow = ledgr::ledgr_ind_ema(3), fast = ledgr::ledgr_ind_sma(2)),
    fast_first = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2), slow = ledgr::ledgr_ind_ema(3)))
  configs <- lapply(names(declared), function(id) {
    run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
      features = declared[[id]], opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()),
      run_id = id)
    on.exit(close(run), add = TRUE)
    run$config
  })
  # The declaration order survives as a diagnostic only.
  expect_identical(configs[[1]]$alias_map_order, c("slow", "fast"))
  expect_identical(configs[[2]]$alias_map_order, c("fast", "slow"))
  expect_match(configs[[1]]$alias_map_hash, "^[0-9a-f]{64}$")
  expect_identical(configs[[1]]$alias_map_hash, configs[[2]]$alias_map_hash)
  expect_identical(configs[[1]]$features$feature_set_hash, configs[[2]]$features$feature_set_hash)
  expect_identical(ledgr:::config_hash(configs[[1]]), ledgr:::config_hash(configs[[2]]))
})

# Routed by LDG-3305 (LTB-0264): the history identity binds the causal-history
# rule versions; a config written under another rule is refused, not migrated.
test_that("a config whose history axis, cutoff or treatment rule version differs is refused", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero()), run_id = "history")
  on.exit(close(run), add = TRUE)
  config <- run$config
  close(run)
  expect_identical(config$history[c("axis_rule_version", "cutoff_rule_version", "treatment_rule_version")],
    list(axis_rule_version = 1L, cutoff_rule_version = 1L, treatment_rule_version = 1L))
  expect_silent(ledgr:::validate_ledgr_config(config))
  for (field in c("axis_rule_version", "cutoff_rule_version", "treatment_rule_version")) {
    changed <- config
    changed$history[[field]] <- 2L
    expect_false(identical(ledgr:::config_hash(changed), ledgr:::config_hash(config)), label = field)
    e <- expect_error(ledgr:::validate_ledgr_config(changed), class = "ledgr_history_identity_mismatch")
    expect_s3_class(e, "ledgr_invalid_config")
  }
  # The same refusal reaches a stored config through the durable reopen.
  DBI::dbExecute(ledgr:::get_connection(snapshot), paste("UPDATE runs SET config_json =",
    "replace(config_json, '\"cutoff_rule_version\":1', '\"cutoff_rule_version\":2') WHERE run_id = 'history'"))
  e <- expect_error(ledgr::ledgr_run_open(snapshot, "history"), class = "ledgr_invalid_run")
  expect_s3_class(e$parent, "ledgr_history_identity_mismatch")
})

# Routed by LDG-3307 (LTB-1721): a stored config carries no indicator objects,
# so a built-in ID rebuilds from the package constructor with its stored
# fingerprint and declarations, on both clocks.
test_that("a stored built-in feature rebuilds as the built-in with its stored fingerprint, declarations and width", {
  for (clock in c("bar_native", "declared_sessions")) {
    snapshot <- if (clock == "bar_native") {
      ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 100 + 1:5)), db_path = tempfile(fileext = ".duckdb"))
    } else {
      availability_snapshot(list(AAA = 100 + 1:5),
        venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
    }
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
      features = list(ledgr::ledgr_ind_sma(3)), opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero()), run_id = clock)
    close(run)
    json <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT config_json FROM runs WHERE run_id = ?",
      params = list(clock))$config_json
    stored <- ledgr:::ledgr_json_read_config(json)
    expect_null(attr(stored, "ledgr_feature_indicators"), label = clock)
    rebuilt <- ledgr:::ledgr_feature_defs_from_config(stored)
    expect_length(rebuilt, 1L)
    def <- rebuilt[[1]]
    expect_identical(def$id, "sma_3")
    expect_match(stored$features$defs[[1]]$fingerprint, "^[0-9a-f]{64}$")
    expect_identical(def$fingerprint, stored$features$defs[[1]]$fingerprint)
    expect_identical(def[c("params", "requires_bars", "stable_after", "source")],
      list(params = list(n = 3L), requires_bars = 3L, stable_after = 3L, source = "ledgr"))
    expect_identical(def[c("gap_contract", "history_class", "required_fields", "input_carry", "tolerance")],
      list(gap_contract = "strict_window", history_class = "bounded", required_fields = "close",
        input_carry = "eligible", tolerance = 0))
    expect_identical(ledgr:::ledgr_history_feature_width(def), 3L)
    expect_identical(ledgr:::ledgr_feature_certify(def)$certification, "builtin")
    # The rebuilt function is the SMA: closes 101, 102 and 103 average 102.
    expect_identical(def$fn(data.frame(close = c(101, 102, 103))), 102)
    # Stored non-default declarations are applied over the built-in's own.
    stored$features$defs[[1]]$required_fields <- c("open", "close")
    stored$features$defs[[1]]$tolerance <- 1e-9
    overlaid <- ledgr:::ledgr_feature_defs_from_config(stored)[[1]]
    expect_identical(overlaid[c("required_fields", "tolerance", "fingerprint")],
      list(required_fields = c("open", "close"), tolerance = 1e-9, fingerprint = def$fingerprint))
    ledgr::ledgr_snapshot_close(snapshot)
  }
})
