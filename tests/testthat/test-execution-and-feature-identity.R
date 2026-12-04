# contracts.md#contract-execution-identity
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

test_that("content-equivalent snapshots share rule 6 execution identity across IDs and stores", {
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
  expect_identical(configs[[1]]$identity_rule_version, 6L)
  for (bad in list(NULL, 6, 5L, "6")) {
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
  fields <- list(params_hash = "params", feature_params_hash = "features", strategy_hash = "strategy",
    feature_set_hash = "set", alias_map_hash = "aliases", metric_context_hash = "metrics",
    cost_model_hash = "cost", risk_chain_hash = "risk")
  base <- do.call(ledgr:::ledgr_walk_forward_candidate_identity,
    c(fields, list(master_seed = 19L, fold_seq = 1L, window = "train")))
  changes <- c(lapply(names(fields), function(field) stats::setNames(list("changed"), field)),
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
  snapshot <- print_session_snapshot(list(AAA = as.numeric(10:44)))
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
})
