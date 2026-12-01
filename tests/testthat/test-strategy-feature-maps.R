# Feature maps (contracts.md#contract-strategy-feature-maps): construction,
# validation, parameterized resolution, TTR bundles and copying into
# experiments; the alias identity layer
# (contracts.md#contract-execution-identity); and the feature-ID discovery
# helper (contracts.md#contract-context-ttr-adapter).
#
# Reference: literal aliases, concrete feature IDs, parameter rows and print
# lines.
# Invariant: alias and config identity under declaration order and resolved
# parameter values.
# Negative: the construction refusals, with their literal messages (the pin's
# record in fixtures/features/refusals.csv where the old block had none).
#
# Not tested here: alias-first context reads and explicit-map conflicts
# (test-context-feature-resolution.R), map inspection views
# (test-context-inspection.R), the alias map a run stores (test-context-inspection.R,
# LTB-0186), and how sweeps and promotion record feature params
# (test-promotion-candidate-evidence.R).

testthat::test_that("a feature map carries its aliases, indicators and concrete IDs and materializes like a feature list", {
  ledgr_test_claim("LCL-1700", block = "LTB-1700", rule = "contract-strategy-feature-maps", kind = "reference")
  sma <- ledgr_ind_sma(2)
  ret <- ledgr_ind_returns(3)
  features <- ledgr_feature_map(sma_fast = sma, ret_short = ret)

  testthat::expect_s3_class(features, "ledgr_feature_map")
  testthat::expect_identical(features$aliases, c("sma_fast", "ret_short"))
  testthat::expect_identical(names(features$indicators), c("sma_fast", "ret_short"))
  testthat::expect_identical(features$feature_ids, c(sma_fast = "sma_2", ret_short = "return_3"))
  testthat::expect_identical(ledgr_feature_id(features), features$feature_ids)
  printed <- utils::capture.output(print(features))
  testthat::expect_true(any(grepl("ledgr_feature_map", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("sma_fast -> sma_2", printed, fixed = TRUE)))

  # An entry that still holds a parameter reference prints as unresolved.
  parameterized <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), baseline = ledgr_ind_sma(20))
  printed <- utils::capture.output(print(parameterized))
  testthat::expect_true(any(grepl("fast -> <unresolved>", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("baseline -> sma_20", printed, fixed = TRUE)))

  # ledgr_feature_id() reads existing IDs in list order, unnamed, and refuses
  # anything that is not an indicator.
  sma_20 <- ledgr_ind_sma(20)
  returns_5 <- ledgr_ind_returns(5)
  testthat::expect_identical(ledgr_feature_id(sma_20), "sma_20")
  testthat::expect_identical(ledgr_feature_id(list(sma_20, returns_5)), c("sma_20", "return_5"))
  testthat::expect_null(names(ledgr_feature_id(list(first = sma_20, second = returns_5))))
  testthat::expect_error(ledgr_feature_id(list(sma_20, list(id = "not_an_indicator"))), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_feature_id(list(list(sma_20))), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_feature_id("sma_20"), class = "ledgr_invalid_args")

  # An experiment keeps the map, and a list experiment keeps the list; both
  # materialize the same concrete IDs.
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  feature_list <- list(sma, ret)
  exp_list <- ledgr_experiment(snapshot = snapshot, strategy = strategy, features = feature_list,
                               cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 100000))
  exp_map <- ledgr_experiment(snapshot = snapshot, strategy = strategy,
                              features = ledgr_feature_map(sma_alias = sma, ret_alias = ret),
                              cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 100000))
  testthat::expect_identical(exp_list$features_mode, "list")
  testthat::expect_identical(exp_map$features_mode, "feature_map")
  testthat::expect_identical(ledgr_feature_id(ledgr_experiment_materialize_features(exp_map, list())),
                             ledgr_feature_id(feature_list))
  testthat::expect_identical(ledgr_feature_id(ledgr_experiment_materialize_features(exp_list, list())),
                             ledgr_feature_id(feature_list))
})

testthat::test_that("a feature map refuses missing, invalid and colliding aliases, non-indicator values and duplicate feature IDs", {
  ledgr_test_claim("LCL-0115", block = "LTB-0115", rule = "contract-strategy-feature-maps", kind = "negative",
                   faults = c("sizing_skip_recorded", "targets_wrong_refusal"))
  sma <- ledgr_ind_sma(2)
  # Class chains and messages recorded on the pin (fixtures/features/refusals.csv).
  ledgr_test_expect_refusal("features", "map_empty", ledgr_feature_map())
  ledgr_test_expect_refusal("features", "map_unnamed", ledgr_feature_map(sma))
  ledgr_test_expect_refusal("features", "map_blank_alias", do.call(ledgr_feature_map, stats::setNames(list(sma), "")))
  ledgr_test_expect_refusal("features", "map_na_alias",
                            do.call(ledgr_feature_map, stats::setNames(list(sma), NA_character_)))
  ledgr_test_expect_refusal("features", "map_repeated_alias",
    do.call(ledgr_feature_map, stats::setNames(list(sma, ledgr_ind_returns(2)), c("x", "x"))))
  ledgr_test_expect_refusal("features", "map_invalid_alias",
                            do.call(ledgr_feature_map, stats::setNames(list(sma), "not valid")))
  ledgr_test_expect_refusal("features", "map_non_indicator", ledgr_feature_map(sma = "bad"))
  testthat::expect_error(ledgr_feature_map(a = ledgr_ind_sma(2), b = ledgr_ind_sma(2)),
                         "Duplicate feature IDs are not allowed: sma_2", fixed = TRUE,
                         class = "ledgr_duplicate_feature_id")

  # An alias may not name another entry's concrete feature; its own ID is fine.
  expected <- paste(
    "Feature map alias `sma_10` maps to feature `sma_5` but also names feature",
    "`sma_10` from entry `sma_5`; aliases must not name another entry's feature."
  )
  error <- rlang::catch_cnd(ledgr_feature_map(sma_10 = ledgr_ind_sma(5), sma_5 = ledgr_ind_sma(10)))
  testthat::expect_s3_class(error, "ledgr_invalid_feature_map")
  testthat::expect_identical(conditionMessage(error), expected)
  ledgr_test_expect_refusal("features", "map_parameterized_collision",
                            ledgr_feature_map(sma_10 = ledgr_ind_sma(ledgr_param("n")), trend = ledgr_ind_sma(10)))
  own_id <- ledgr_feature_map(sma_5 = ledgr_ind_sma(5), trend = ledgr_ind_sma(10))
  testthat::expect_identical(ledgr_feature_id(own_id), c(sma_5 = "sma_5", trend = "sma_10"))
  local({
    # The collision check belongs to construction; a lookup does not repeat it.
    testthat::local_mocked_bindings(
      ledgr_validate_feature_map_alias_id_collisions = function(...) {
        stop("feature-map reads repeated the construction-only collision check")
      },
      .package = "ledgr"
    )
    testthat::expect_identical(ledgr:::ledgr_feature_lookup_map(own_id), c(sma_5 = "sma_5", trend = "sma_10"))
  })

  # A parameterized collision surfaces once resolved: the run refuses, and a
  # sweep fails only the colliding candidate.
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:23)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr_feature_map(sma_10 = ledgr_ind_sma(5), candidate = ledgr_ind_sma(ledgr_param("n"))),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 100000))
  ledgr_test_expect_refusal("features", "map_run_collision", ledgr_run(experiment, feature_params = list(n = 10L)))
  grid <- ledgr_grid_cross(features = ledgr_feature_grid(n = c(10L, 20L)), strategy = ledgr_strategy_grid(qty = 1))
  sweep <- ledgr_sweep(experiment, grid)
  testthat::expect_identical(sweep$status, c("FAILED", "DONE"))
  testthat::expect_identical(sweep$error_class, c("ledgr_invalid_feature_map", NA_character_))
  candidates <- attr(sweep, "candidate_features")
  testthat::expect_identical(candidates$status, c("failed", "ok"))
  testthat::expect_identical(candidates$error_class, c("ledgr_invalid_feature_map", NA_character_))
})

testthat::test_that("a feature map refuses a named bundle entry and duplicate generated bundle IDs, naming what to change", {
  ledgr_test_claim("LCL-0114", block = "LTB-0114", rule = "contract-strategy-feature-maps", kind = "negative")
  bundle <- ledgr:::ledgr_new_indicator_bundle(list(ledgr_ind_sma(2), ledgr_ind_returns(2)))
  parameterized_bundle <- ledgr:::ledgr_new_parameterized_bundle(
    "test_bundle",
    args = list(n = ledgr_param("n")),
    supported_args = "n",
    output_aliases = c("test_first", "test_second")
  )
  expected <- paste(
    "Feature map bundle entries must be unnamed; outer alias `bands` would be ignored.",
    "Use the bundle's `prefix` or `naming` argument to control generated feature names."
  )
  for (entry in list(bundle, parameterized_bundle)) {
    error <- rlang::catch_cnd(ledgr_feature_map(bands = entry))
    testthat::expect_s3_class(error, "ledgr_invalid_feature_map")
    testthat::expect_identical(conditionMessage(error), expected)
  }
  unnamed <- do.call(ledgr_feature_map, stats::setNames(list(bundle), ""))
  testthat::expect_identical(ledgr_feature_id(unnamed), c(sma_2 = "sma_2", return_2 = "return_2"))

  # Two bundles generating the same IDs name the generated ID and the prefix.
  if (requireNamespace("TTR", quietly = TRUE)) {
    twice <- ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), prefix = "same", n = 20)
    ledgr_test_expect_refusal("features", "map_bundle_prefix",
                              do.call(ledgr_feature_map, stats::setNames(list(twice, twice), c("", ""))))
  }
})

testthat::test_that("a parameterized feature map resolves to concrete IDs only with concrete feature params", {
  ledgr_test_claim("LCL-1701", block = "LTB-1738", rule = "contract-strategy-feature-maps", kind = "reference")
  features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), baseline = ledgr_ind_sma(20))
  testthat::expect_s3_class(features, "ledgr_feature_map")
  testthat::expect_error(ledgr_feature_id(features), class = "ledgr_unresolved_feature_id")
  params <- ledgr_parameters(features)
  testthat::expect_identical(params$param_name, "fast_n")
  testthat::expect_identical(params$alias, "fast")
  testthat::expect_identical(params$argument, "n")
  resolved <- ledgr:::ledgr_resolve_feature_map(features, feature_params = list(fast_n = 10L))
  testthat::expect_identical(ledgr_feature_id(resolved), c(fast = "sma_10", baseline = "sma_20"))

  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
                          features = features, cost_model = ledgr_cost_zero())
  materialized <- ledgr:::ledgr_experiment_materialize_features(exp, list(fast_n = 10L))
  testthat::expect_identical(ledgr_feature_id(materialized), c("sma_10", "sma_20"))
  testthat::expect_error(ledgr:::ledgr_resolve_feature_map(features, feature_params = list()),
                         class = "ledgr_param_missing")
  testthat::expect_error(ledgr:::ledgr_resolve_feature_map(features, feature_params = list(fast_n = c(10L, 20L))),
                         class = "ledgr_param_non_scalar")

  # Every reference is its own parameter row, also when two entries share one.
  shared <- ledgr_parameters(ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("n")),
                                               slow = ledgr_ind_ema(ledgr_param("n"))))
  testthat::expect_identical(shared$param_name, c("n", "n"))
  testthat::expect_identical(shared$alias, c("fast", "slow"))
  testthat::expect_identical(shared$argument, c("n", "n"))

  # A feature function that returns a map materializes to a plain indicator list.
  fn_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
    features = function(params) ledgr_feature_map(ret = ledgr_ind_returns(params$lookback)),
    cost_model = ledgr_cost_zero())
  from_fn <- ledgr_experiment_materialize_features(fn_exp, list(lookback = 3))
  testthat::expect_identical(fn_exp$features_mode, "function")
  testthat::expect_true(is.list(from_fn))
  testthat::expect_false(inherits(from_fn, "ledgr_feature_map"))
  testthat::expect_identical(ledgr_feature_id(from_fn), "return_3")

  if (requireNamespace("TTR", quietly = TRUE)) {
    # Parameterized TTR forms resolve per value; a bundle's outputs share one
    # parameter and get distinct concrete IDs per value.
    rsi <- ledgr_ind_ttr("RSI", input = "close", n = ledgr_param("rsi_n"))
    testthat::expect_s3_class(rsi, "ledgr_parameterized_indicator")
    testthat::expect_error(ledgr_feature_id(rsi), class = "ledgr_unresolved_feature_id")
    ttr_map <- ledgr_feature_map(
      signal = rsi,
      ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = ledgr_param("bb_n"))
    )
    ttr_params <- ledgr_parameters(ttr_map)
    testthat::expect_identical(ttr_params$param_name, c("rsi_n", "bb_n", "bb_n"))
    testthat::expect_identical(ttr_params$alias, c("signal", "bbands_dn", "bbands_up"))
    ids_20 <- ledgr_feature_id(ledgr:::ledgr_resolve_feature_map(ttr_map, feature_params = list(rsi_n = 14L, bb_n = 20L)))
    ids_50 <- ledgr_feature_id(ledgr:::ledgr_resolve_feature_map(ttr_map, feature_params = list(rsi_n = 14L, bb_n = 50L)))
    ids_20_again <- ledgr_feature_id(ledgr:::ledgr_resolve_feature_map(ttr_map,
                                                                       feature_params = list(rsi_n = 14L, bb_n = 20L)))
    testthat::expect_identical(names(ids_20), c("signal", "bbands_dn", "bbands_up"))
    testthat::expect_identical(ids_20[["signal"]], "ttr_rsi_14")
    testthat::expect_identical(ids_20, ids_20_again)
    bands <- c("bbands_dn", "bbands_up")
    testthat::expect_identical(anyDuplicated(c(unname(ids_20[bands]), unname(ids_50[bands]))), 0L)
    testthat::expect_error(
      ledgr_ind_ttr_outputs("stoch", input = "hlc", nFastK = ledgr_param("n")),
      "currently supports ATR, BBands, MACD, aroon, and DonchianChannel",
      class = "ledgr_unsupported_param_placement"
    )

    # A bundle flattens to one concrete feature per output in a map, in feature
    # contracts and in a static or factory experiment.
    bundle <- ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 20)
    mixed <- ledgr_feature_map(bundle, trend = ledgr_ind_sma(20))
    testthat::expect_identical(unname(ledgr_feature_id(mixed)), c("bbands_dn", "bbands_up", "sma_20"))
    testthat::expect_identical(names(ledgr_feature_id(mixed)), c("bbands_dn", "bbands_up", "trend"))
    testthat::expect_identical(ledgr_feature_contracts(list(bundle))$feature_id, c("bbands_dn", "bbands_up"))
    exp_static <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
                                   features = list(bundle), cost_model = ledgr_cost_zero())
    testthat::expect_identical(ledgr_feature_id(ledgr:::ledgr_experiment_materialize_features(exp_static, list())),
                               c("bbands_dn", "bbands_up"))
    exp_factory <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
      features = function(params) ledgr_ind_ttr_outputs("BBands", input = "close", outputs = params$outputs, n = 20),
      cost_model = ledgr_cost_zero())
    candidates <- ledgr:::ledgr_resolve_feature_candidates(
      exp_factory, ledgr_grid_named(short = list(strategy = list(outputs = c("dn", "up"))))
    )
    testthat::expect_identical(candidates$candidate_features$feature_ids[[1]], c("bbands_dn", "bbands_up"))
    testthat::expect_match(candidates$candidate_features$feature_set_hash[[1]], "^[0-9a-f]{64}$")
  }
})

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a TTR bundle flattens in a precompute payload, and a parameterized bundle sweep resolves each candidate", {
  ledgr_test_claim("LCL-1738", block = "LTB-1701", rule = "contract-strategy-feature-maps", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  strategy <- function(ctx, params) ctx$flat()
  bundle_bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:8)
  bundle_snapshot <- ledgr_snapshot_from_df(bundle_bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(bundle_snapshot), add = TRUE)
  small <- ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 5)
  precomputed <- ledgr_precompute_features(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = bundle_snapshot, strategy = strategy,
                     universe = "AAA", features = list(small), cost_model = ledgr_cost_zero()),
    ledgr_grid_named(a = list(strategy = list(qty = 1)))
  )
  testthat::expect_equal(sort(names(precomputed$projection$feature_values)), sort(unname(ledgr_feature_id(small))))
  testthat::expect_equal(sort(precomputed$feature_union$feature_id), sort(unname(ledgr_feature_id(small))))

  # A sweep over a parameterized bundle resolves each candidate's outputs to
  # their aliases and records them in its provenance.
  sweep_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = bundle_snapshot,
    strategy = function(ctx, params) {
      targets <- ctx$flat()
      x <- c(bbands_up = ctx$bbands_up[["AAA"]], bbands_dn = ctx$bbands_dn[["AAA"]])
      if (ledgr_passed_warmup(x) && x[["bbands_up"]] > x[["bbands_dn"]]) targets["AAA"] <- params$qty
      targets
    },
    features = ledgr_feature_map(
      ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = ledgr_param("bb_n"))
    ),
    cost_model = ledgr_cost_zero())
  out <- ledgr_sweep(sweep_exp, ledgr_grid_cross(features = ledgr_feature_grid(bb_n = c(5L, 8L)),
                                                 strategy = ledgr_strategy_grid(qty = 1)))
  swept <- attr(out, "candidate_features")
  testthat::expect_true(all(out$status == "DONE"))
  testthat::expect_identical(out$feature_params[[1]], list(bb_n = 5L))
  testthat::expect_true(all(c("bbands_dn", "bbands_up") %in% names(swept$alias_map[[1]])))
  testthat::expect_false(identical(swept$feature_ids[[1]], swept$feature_ids[[2]]))
  testthat::expect_match(out$provenance[[1]]$alias_map_json, "bbands_dn", fixed = TRUE)
})

testthat::test_that("an experiment copies its feature map at construction, so later edits to the map do not reach it", {
  ledgr_test_claim("LCL-1702", block = "LTB-1702", rule = "contract-strategy-feature-maps", kind = "negative")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(2))
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot,
                          strategy = function(ctx, params) ctx$flat(), features = features,
                          cost_model = ledgr_cost_zero())
  features$indicators[[1]] <- ledgr_ind_returns(3)
  features$feature_ids[["signal"]] <- "return_3"

  materialized <- ledgr_experiment_materialize_features(exp, list())
  testthat::expect_identical(ledgr_feature_id(materialized), "sma_2")
  testthat::expect_identical(exp$features$feature_ids, c(signal = "sma_2"))
})

# Builds a snapshot and runs a sweep; heavy_protocol as before.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a feature factory refuses a separate feature grid in sweeps and precompute but runs a strategy grid", {
  ledgr_test_claim("LCL-1703", block = "LTB-1703", rule = "contract-strategy-feature-maps", kind = "negative")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot,
                          strategy = function(ctx, params) ctx$flat(),
                          features = function(params) list(ledgr_ind_sma(params$n)), cost_model = ledgr_cost_zero())
  executable_grid <- ledgr_grid_cross(features = ledgr_feature_grid(n = c(2L, 3L)), strategy = ledgr_strategy_grid(qty = 1))
  strategy_grid <- ledgr_grid_named(short = list(strategy = list(n = 2L, qty = 1)))

  ledgr_test_expect_refusal("features", "factory_grid_sweep", ledgr_sweep(exp, executable_grid))
  ledgr_test_expect_refusal("features", "factory_grid_precompute", ledgr_precompute_features(exp, executable_grid))
  testthat::expect_s3_class(ledgr_sweep(exp, strategy_grid), "ledgr_sweep_results")
})

# Builds a snapshot and four configs; heavy_protocol as before.
# ledgr-test-profile: heavy_protocol
testthat::test_that("alias identity ignores declaration order and resolved values, which only the feature set hash binds", {
  ledgr_test_claim("LCL-1704", block = "LTB-1704", rule = "contract-execution-identity", kind = "invariant")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  build_config <- function(features, feature_params = list()) {
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
                            features = features, cost_model = ledgr_cost_zero())
    feature_result <- ledgr:::ledgr_experiment_materialize_feature_result(exp, list(), feature_params = feature_params)
    ledgr:::ledgr_config(
      snapshot = snapshot,
      universe = exp$universe,
      strategy = exp$strategy,
      strategy_params = list(),
      feature_params = feature_params,
      backtest = ledgr:::ledgr_backtest_config(
        start = snapshot$metadata$start_date,
        end = snapshot$metadata$end_date,
        initial_cash = exp$opening$cash
      ),
      features = feature_result$features,
      alias_map = feature_result$alias_map,
      alias_identity_map = feature_result$alias_identity_map,
      timing_model = exp$timing_model,
      cost_model_hash = exp$cost_model_hash,
      cost_plan_json = exp$cost_plan_json,
      db_path = snapshot$db_path,
      opening = exp$opening,
      seed = NULL
    )
  }

  cfg_declared <- build_config(ledgr_feature_map(slow = ledgr_ind_ema(3), fast = ledgr_ind_sma(2)))
  cfg_alpha <- build_config(ledgr_feature_map(fast = ledgr_ind_sma(2), slow = ledgr_ind_ema(3)))
  testthat::expect_identical(cfg_declared$alias_map_hash, cfg_alpha$alias_map_hash)
  testthat::expect_identical(ledgr:::config_hash(cfg_declared), ledgr:::config_hash(cfg_alpha))
  testthat::expect_false(identical(cfg_declared$alias_map_order, cfg_alpha$alias_map_order))

  # alias_map_hash must not change because a parameter resolves differently;
  # that concrete identity is the feature set hash's.
  cfg_n5 <- build_config(ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("n"))), feature_params = list(n = 5L))
  cfg_n10 <- build_config(ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("n"))), feature_params = list(n = 10L))
  fingerprints_n5 <- vapply(cfg_n5$features$defs, `[[`, character(1), "fingerprint")
  fingerprints_n10 <- vapply(cfg_n10$features$defs, `[[`, character(1), "fingerprint")
  testthat::expect_identical(cfg_n5$alias_map_hash, cfg_n10$alias_map_hash)
  testthat::expect_false(identical(
    ledgr:::ledgr_feature_set_hash(fingerprints_n5),
    ledgr:::ledgr_feature_set_hash(fingerprints_n10)
  ))
})
