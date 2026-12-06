# Feature maps: aliases over the feature registry, their refusals, concrete
# resolution of parameterized maps, and copying into experiments.
# contracts.md#contract-strategy-feature-maps
#
# Independent references: literal aliases and concrete IDs, and the pin's
# recorded refusals (fixtures/features/refusals.csv; PROVENANCE.md there).

# AAA and BBB on six daily bars from 2020-01-01, closing 110 + k and 120 + k.
map_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:6, BBB = 120 + 1:6)), db_path = tempfile(fileext = ".duckdb"))
}

test_that("a feature map carries aliases and concrete IDs, and a strategy reads it like a feature list", {
  map <- ledgr::ledgr_feature_map(sma_fast = ledgr::ledgr_ind_sma(2), ret_short = ledgr::ledgr_ind_returns(3))
  expect_s3_class(map, "ledgr_feature_map")
  expect_identical(map$aliases, c("sma_fast", "ret_short"))
  expect_identical(ledgr::ledgr_feature_id(map), c(sma_fast = "sma_2", ret_short = "return_3"))
  expect_output(print(map), "sma_fast -> sma_2", fixed = TRUE)

  snapshot <- map_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(features) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = features,
                            opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  }
  mapped <- make(map)
  listed <- make(list(ledgr::ledgr_ind_sma(2), ledgr::ledgr_ind_returns(3)))
  expect_identical(mapped$features_mode, "feature_map")
  expect_identical(listed$features_mode, "list")
  mapped_ctx <- ledgr::ledgr_pulse_snapshot(mapped, ts_utc = "2020-01-04T00:00:00Z")
  listed_ctx <- ledgr::ledgr_pulse_snapshot(listed, ts_utc = "2020-01-04T00:00:00Z")
  # Day 4: SMA(2) of 113 and 114 is 113.5; the alias and the engine ID agree.
  expect_identical(mapped_ctx$sma_fast, c(AAA = 113.5, BBB = 123.5))
  expect_identical(mapped_ctx[["sma_2"]], listed_ctx[["sma_2"]])
  expect_identical(mapped_ctx$ret_short, listed_ctx[["return_3"]])
})

test_that("a feature map refuses missing, invalid, repeated and colliding aliases and non-indicators as recorded", {
  sma2 <- ledgr::ledgr_ind_sma(2)
  expect_identical(refusal_of(ledgr::ledgr_feature_map()), refusal_record("features", "map_empty"))
  expect_identical(refusal_of(ledgr::ledgr_feature_map(sma2)), refusal_record("features", "map_unnamed"))
  expect_identical(refusal_of(do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2), ""))),
                   refusal_record("features", "map_blank_alias"))
  expect_identical(refusal_of(do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2), NA_character_))),
                   refusal_record("features", "map_na_alias"))
  expect_identical(refusal_of(do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2, ledgr::ledgr_ind_returns(2)),
                                                                                c("x", "x")))),
                   refusal_record("features", "map_repeated_alias"))
  expect_identical(refusal_of(do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2), "not valid"))),
                   refusal_record("features", "map_invalid_alias"))
  expect_identical(refusal_of(ledgr::ledgr_feature_map(sma = "bad")), refusal_record("features", "map_non_indicator"))
  expect_identical(refusal_of(ledgr::ledgr_feature_map(sma_10 = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n")),
                                                       trend = ledgr::ledgr_ind_sma(10))),
                   refusal_record("features", "map_parameterized_collision"))
  expect_error(ledgr::ledgr_feature_map(a = sma2, b = ledgr::ledgr_ind_sma(2)), "Duplicate feature IDs are not allowed: sma_2",
               fixed = TRUE, class = "ledgr_duplicate_feature_id")
  # An alias equal to its own feature's ID is fine.
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_feature_map(sma_5 = ledgr::ledgr_ind_sma(5), trend = ledgr::ledgr_ind_sma(10))),
                   c(sma_5 = "sma_5", trend = "sma_10"))

  # A concrete alias that names another entry's resolved feature refuses at run.
  snapshot <- map_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr::ledgr_feature_map(sma_10 = ledgr::ledgr_ind_sma(5), candidate = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
    opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  expect_identical(refusal_of(ledgr::ledgr_run(exp, feature_params = list(n = 10L))), refusal_record("features", "map_run_collision"))
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(10L, 3L)),
    strategy = ledgr::ledgr_strategy_grid(qty = 1))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  expect_identical(sweep$status, c("FAILED", "DONE"))
  expect_identical(sweep$error_class, c("ledgr_invalid_feature_map", NA_character_))
  expect_identical(attr(sweep, "candidate_features")$status, c("failed", "ok"))
})

test_that("a named bundle entry and duplicate generated bundle IDs refuse, naming what to change", {
  skip_if_not_installed("TTR")
  bands <- ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 20)
  expect_error(ledgr::ledgr_feature_map(bands = bands),
               paste("Feature map bundle entries must be unnamed; outer alias `bands` would be ignored.",
                     "Use the bundle's `prefix` or `naming` argument to control generated feature names."),
               fixed = TRUE, class = "ledgr_invalid_feature_map")
  twice <- ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), prefix = "same", n = 20)
  expect_identical(refusal_of(do.call(ledgr::ledgr_feature_map, stats::setNames(list(twice, twice), c("", "")))),
                   refusal_record("features", "map_bundle_prefix"))
})

test_that("a parameterized map resolves to concrete IDs only with concrete feature params", {
  map <- ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(ledgr::ledgr_param("fast_n")), baseline = ledgr::ledgr_ind_sma(4))
  expect_error(ledgr::ledgr_feature_id(map), class = "ledgr_unresolved_feature_id")
  expect_output(print(map), "fast -> <unresolved>", fixed = TRUE)
  params <- as.data.frame(ledgr::ledgr_parameters(map))
  expect_identical(params$param_name, "fast_n")
  expect_identical(params$alias, "fast")
  expect_identical(params$argument, "n")

  snapshot <- map_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = map,
                                 opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-05T00:00:00Z", feature_params = list(fast_n = 3L))
  # Day 5: SMA(3) of 113..115 is 114 and SMA(4) of 112..115 is 113.5.
  expect_identical(ctx$fast, c(AAA = 114, BBB = 124))
  expect_identical(ctx[["sma_3"]], ctx$fast)
  expect_identical(ctx$baseline, c(AAA = 113.5, BBB = 123.5))
  contracts <- as.data.frame(ledgr::ledgr_feature_contracts(map, feature_params = list(fast_n = 10L)))
  expect_identical(contracts$feature_id, c("sma_10", "sma_4"))
  expect_identical(refusal_of(ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = as.POSIXct("2020-01-06", tz = "UTC"),
    features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(ledgr::ledgr_param("fast_n"))))),
    refusal_record("features", "pulse_param_missing"))
})

test_that("an experiment copies its feature map, so a later edit of the map does not reach it", {
  snapshot <- map_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  map <- ledgr::ledgr_feature_map(signal = ledgr::ledgr_ind_sma(2))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = map,
                                 opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  map$indicators[[1L]] <- ledgr::ledgr_ind_sma(3)
  map$feature_ids[[1L]] <- "sma_3"
  expect_identical(ledgr::ledgr_feature_id(exp$features), c(signal = "sma_2"))
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-03T00:00:00Z")
  expect_identical(ctx$signal, c(AAA = 112.5, BBB = 122.5))
})

test_that("a feature factory refuses a separate feature grid in a sweep and a precompute as recorded", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:6)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = function(params) list(ledgr::ledgr_ind_sma(params$n)),
    opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(2L, 3L)),
                                  strategy = ledgr::ledgr_strategy_grid(qty = 1))
  expect_identical(refusal_of(ledgr::ledgr_sweep(exp, grid)), refusal_record("features", "factory_grid_sweep"))
  expect_identical(refusal_of(ledgr::ledgr_precompute_features(exp, grid)), refusal_record("features", "factory_grid_precompute"))
  # The same factory over a strategy grid runs.
  swept <- ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(n = c(2L, 3L)))
  expect_identical(swept$status, c("DONE", "DONE"))
})
