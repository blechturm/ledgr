# Inspection and signal views (contracts.md#contract-context-inspection):
# ledgr_feature_contracts(), ledgr_feature_contract_check(),
# ledgr_pulse_snapshot(), ledgr_pulse_features() and ledgr_pulse_wide() read
# declared features and pulse-known data, resolve feature params like
# execution and mutate nothing; and the indicator development window
# (contracts.md#contract-context-feature-path, interactive tools are
# read-only).
#
# Reference: literal aliases, feature IDs, sources, warmup feasibility,
# column names and row order, and values equal to the context's own flat
# reads.
# Negative: unresolved maps, factories without params, unknown mapped IDs and
# retired context readers refuse with their classes, with the literal message
# where the old block had one or the pin recorded it
# (fixtures/features/refusals.csv).
#
# Not tested here: explicit-map conflicts with active aliases
# (test-context-feature-resolution.R), experiment-derived pulse contexts and
# their history (test-fold-context.R, test-fold-preparation.R and
# test-history-api-cleanup.R), and map
# construction (test-strategy-feature-maps.R).

testthat::test_that("feature contracts list alias, ID, source and warmup for maps, named and unnamed lists and indicators", {
  ledgr_test_claim("LCL-1705", block = "LTB-1705", rule = "contract-context-inspection", kind = "reference")
  features <- ledgr_feature_map(ret = ledgr_ind_returns(5), sma = ledgr_ind_sma(10))
  contracts <- ledgr_feature_contracts(features)
  testthat::expect_s3_class(contracts, "tbl_df")
  testthat::expect_equal(names(contracts), c("alias", "feature_id", "source", "requires_bars", "stable_after"))
  testthat::expect_equal(contracts$alias, c("ret", "sma"))
  testthat::expect_equal(contracts$feature_id, c("return_5", "sma_10"))
  testthat::expect_equal(contracts$source, c("ledgr", "ledgr"))

  named <- ledgr_feature_contracts(list(signal = ledgr_ind_returns(2)))
  testthat::expect_equal(named$alias, "signal")
  testthat::expect_equal(named$feature_id, "return_2")
  unnamed <- ledgr_feature_contracts(list(ledgr_ind_returns(2)))
  testthat::expect_true(is.na(unnamed$alias[[1]]))
  testthat::expect_equal(unnamed$feature_id, "return_2")
  single <- ledgr_feature_contracts(ledgr_ind_sma(3))
  testthat::expect_true(is.na(single$alias[[1]]))
  testthat::expect_equal(single$feature_id, "sma_3")

  # A custom definition is custom even when its ID and params look built-in.
  custom <- ledgr_indicator(id = "custom_close", fn = function(window) tail(window$close, 1), requires_bars = 1)
  testthat::expect_equal(ledgr_feature_contracts(custom)$source, "custom")
  builtin_shaped <- ledgr_indicator(id = "sma_10", fn = function(window) tail(window$close, 1), requires_bars = 10,
                                    params = list(n = 10))
  testthat::expect_equal(ledgr_feature_contracts(builtin_shaped)$source, "custom")
  testthat::expect_error(ledgr_feature_contracts(list(bad = "not an indicator")), class = "ledgr_invalid_args")

  if (requireNamespace("TTR", quietly = TRUE)) {
    ttr <- ledgr_feature_contracts(ledgr_feature_map(rsi = ledgr_ind_ttr("RSI", input = "close", n = 14)))
    testthat::expect_equal(ttr$source, "TTR")
    testthat::expect_equal(ttr$feature_id, "ttr_rsi_14")
  }
})

testthat::test_that("the contract check reports each instrument's available bars and warmup feasibility without changing the snapshot", {
  ledgr_test_claim("LCL-1706", block = "LTB-1706", rule = "contract-context-inspection", kind = "reference")
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:7)
  bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc > ledgr_utc("2020-01-04")), , drop = FALSE]
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  before <- ledgr_snapshot_info(snapshot)$bar_count[[1]]

  features <- ledgr_feature_map(ret = ledgr_ind_returns(3), sma = ledgr_ind_sma(6))
  check <- ledgr_feature_contract_check(snapshot, features)
  testthat::expect_s3_class(check, "tbl_df")
  testthat::expect_equal(names(check), c("alias", "instrument_id", "feature_id", "source", "requires_bars",
                                         "stable_after", "available_bars", "warmup_achievable"))
  testthat::expect_equal(nrow(check), 4L)
  testthat::expect_equal(check$instrument_id, c("AAA", "AAA", "BBB", "BBB"))
  testthat::expect_equal(check$feature_id, rep(c("return_3", "sma_6"), times = 2))
  testthat::expect_equal(check$alias, rep(c("ret", "sma"), times = 2))
  aaa_sma <- check[check$instrument_id == "AAA" & check$feature_id == "sma_6", , drop = FALSE]
  bbb_sma <- check[check$instrument_id == "BBB" & check$feature_id == "sma_6", , drop = FALSE]
  testthat::expect_equal(aaa_sma$available_bars, 8L)
  testthat::expect_true(aaa_sma$warmup_achievable)
  testthat::expect_equal(bbb_sma$available_bars, 4L)
  testthat::expect_false(bbb_sma$warmup_achievable)

  # A single indicator and a named list are accepted the same way.
  single <- ledgr_feature_contract_check(snapshot, ledgr_ind_sma(3))
  testthat::expect_equal(unique(single$feature_id), "sma_3")
  testthat::expect_true(is.na(single$alias[[1]]))
  testthat::expect_true(single$warmup_achievable[[1]])
  named <- ledgr_feature_contract_check(snapshot, list(signal = ledgr_ind_returns(2)))
  testthat::expect_equal(unique(named$alias), "signal")
  testthat::expect_equal(unique(named$feature_id), "return_2")
  testthat::expect_identical(ledgr_snapshot_info(snapshot)$bar_count[[1]], before)
})

testthat::test_that("inspection refuses unresolved parameterized maps and factories with the literal message", {
  ledgr_test_claim("LCL-0112", block = "LTB-0112", rule = "contract-context-inspection", kind = "negative")
  features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), baseline = ledgr_ind_sma(4))
  expected_message <- paste(
    "`features` contains parameterized declarations.",
    "Supply concrete values through `feature_params` before inspection."
  )
  contracts_error <- rlang::catch_cnd(ledgr_feature_contracts(features))
  testthat::expect_s3_class(contracts_error, "ledgr_feature_factory_requires_params")
  testthat::expect_identical(conditionMessage(contracts_error), expected_message)

  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  check_error <- rlang::catch_cnd(ledgr_feature_contract_check(snapshot, features))
  testthat::expect_s3_class(check_error, "ledgr_feature_factory_requires_params")
  testthat::expect_identical(conditionMessage(check_error), expected_message)
  ledgr_test_expect_refusal("features", "check_factory",
                            ledgr_feature_contract_check(snapshot, function(params) list(ledgr_ind_sma(params$n))))

  # A pulse snapshot names the missing parameter by alias and argument.
  ledgr_test_expect_refusal("features", "pulse_param_missing",
    ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc),
                         features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")))))

  concrete <- ledgr_feature_map(fast = ledgr_ind_sma(2), baseline = ledgr_ind_sma(4))
  testthat::expect_identical(
    ledgr_feature_contracts(concrete),
    tibble::tibble(alias = c("fast", "baseline"), feature_id = c("sma_2", "sma_4"), source = c("ledgr", "ledgr"),
                   requires_bars = c(2L, 4L), stable_after = c(2L, 4L))
  )
})

testthat::test_that("feature params resolve contracts, checks and pulse snapshots to the same concrete aliases", {
  ledgr_test_claim("LCL-0186", block = "LTB-1737", rule = "contract-context-inspection", kind = "reference", faults = "feat_alias_swapped")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), baseline = ledgr_ind_sma(4L))
  before <- features
  params <- list(fast_n = 2L)
  contracts <- ledgr_feature_contracts(features, feature_params = params)
  checked <- ledgr_feature_contract_check(snapshot, features, feature_params = params)
  expected_map <- c(fast = "sma_2", baseline = "sma_4")
  testthat::expect_identical(contracts$alias, names(expected_map))
  testthat::expect_identical(contracts$feature_id, unname(expected_map))
  testthat::expect_identical(unique(checked[, c("alias", "feature_id")]), contracts[, c("alias", "feature_id")])

  pulse <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc), features = features,
                                feature_params = params)
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(unclass(pulse)[[".pulse_lookup"]]$feature_lookup$name_lookup$alias_map, expected_map)
  # A pulse context carries no feature-param or alias-map metadata.
  for (removed in c("feature_params", "active_alias_map", "alias_map_json", "alias_map_hash", "alias_map_version")) {
    testthat::expect_error(pulse[[removed]], class = "ledgr_unknown_context_field", info = removed)
  }

  testthat::expect_identical(features, before)
  testthat::expect_error(ledgr_feature_contracts(features, feature_params = 2L),
                         "`feature_params` must be NULL or a list.", class = "ledgr_invalid_args", fixed = TRUE)
  testthat::expect_error(ledgr_feature_contracts(features, feature_params = list()),
                         regexp = "alias `fast` argument `n`", class = "ledgr_param_missing")
  testthat::expect_error(ledgr_feature_contracts(function(params) list(ledgr_ind_sma(params$n)),
                                                 feature_params = list(n = 2L)),
                         class = "ledgr_feature_factory_requires_params")

  # Parameterized aliases keep declaration order in long and wide views; an
  # explicit character map reads a concrete ID under a call-local alias.
  aliased <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc),
    features = ledgr_feature_map(z_short = ledgr_ind_sma(ledgr_param("fast_n")),
                                 a_long = ledgr_ind_sma(ledgr_param("slow_n"))),
    feature_params = list(fast_n = 2L, slow_n = 3L))
  on.exit(close(aliased), add = TRUE)
  x <- c(z_short = aliased$z_short[["AAA"]], a_long = aliased$a_long[["AAA"]])
  testthat::expect_identical(names(x), c("z_short", "a_long"))
  testthat::expect_identical(unclass(aliased)[[".pulse_lookup"]]$feature_lookup$name_lookup$alias_map,
                             c(z_short = "sma_2", a_long = "sma_3"))
  testthat::expect_error(aliased$alias_map_hash, class = "ledgr_unknown_context_field")
  long <- ledgr_pulse_features(aliased)
  testthat::expect_identical(long$alias, c("z_short", "a_long"))
  testthat::expect_identical(long$feature_id, c("sma_2", "sma_3"))
  wide <- ledgr_pulse_wide(aliased)
  testthat::expect_true("AAA__feature_z_short" %in% names(wide))
  testthat::expect_false("AAA__feature_sma_2" %in% names(wide))
  exact <- ledgr_pulse_features(aliased, c(raw_fast = "sma_2"))
  testthat::expect_identical(exact$alias, "raw_fast")
  testthat::expect_identical(exact$feature_id, "sma_2")
})

testthat::test_that("long and wide pulse views name and order rows and columns as contracted and equal the flat reads", {
  ledgr_test_claim("LCL-0538", block = "LTB-1736", rule = "contract-context-inspection", kind = "reference", faults = "feat_alias_swapped")
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:5)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(ret = ledgr_ind_returns(2), sma = ledgr_ind_sma(3))
  pulse <- ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = ledgr_utc("2020-01-06"),
                                features = features, cash = 1000)
  on.exit(close(pulse), add = TRUE)

  long_all <- ledgr_pulse_features(pulse)
  testthat::expect_s3_class(long_all, "tbl_df")
  testthat::expect_equal(names(long_all), c("ts_utc", "instrument_id", "feature_id", "feature_value", "alias"))
  testthat::expect_s3_class(long_all$ts_utc, "POSIXct")
  testthat::expect_equal(long_all$instrument_id, rep(c("AAA", "BBB"), each = 2))
  testthat::expect_equal(long_all$feature_id, rep(c("return_2", "sma_3"), times = 2))
  testthat::expect_equal(long_all$alias, rep(c("ret", "sma"), times = 2))
  long_mapped <- ledgr_pulse_features(pulse, features)
  testthat::expect_s3_class(long_mapped, "tbl_df")
  testthat::expect_equal(long_mapped$instrument_id, rep(c("AAA", "BBB"), each = 2))
  testthat::expect_equal(long_mapped$alias, rep(c("ret", "sma"), times = 2))
  testthat::expect_equal(long_mapped$feature_id, rep(c("return_2", "sma_3"), times = 2))

  wide_names <- c(
    "ts_utc", "cash", "equity",
    "AAA__ohlcv_open", "AAA__ohlcv_high", "AAA__ohlcv_low", "AAA__ohlcv_close", "AAA__ohlcv_volume",
    "AAA__feature_ret", "AAA__feature_sma",
    "BBB__ohlcv_open", "BBB__ohlcv_high", "BBB__ohlcv_low", "BBB__ohlcv_close", "BBB__ohlcv_volume",
    "BBB__feature_ret", "BBB__feature_sma"
  )
  wide <- ledgr_pulse_wide(pulse, features)
  testthat::expect_s3_class(wide, "tbl_df")
  testthat::expect_equal(nrow(wide), 1L)
  testthat::expect_s3_class(wide$ts_utc, "POSIXct")
  testthat::expect_equal(names(wide), wide_names)
  testthat::expect_equal(wide[["AAA__ohlcv_close"]], pulse$close[["AAA"]])
  testthat::expect_equal(wide[["BBB__ohlcv_volume"]], pulse$volume[["BBB"]])
  testthat::expect_equal(wide[["AAA__feature_ret"]], pulse$return_2[["AAA"]])
  testthat::expect_equal(wide[["BBB__feature_sma"]], pulse$sma_3[["BBB"]])
  wide_all <- ledgr_pulse_wide(pulse)
  testthat::expect_s3_class(wide_all, "tbl_df")
  testthat::expect_equal(names(wide_all), wide_names)
  testthat::expect_error(ledgr_validate_pulse_wide_names(instruments = "AA__A", feature_ids = "return_2"),
                         class = "ledgr_invalid_pulse_wide_names")
  testthat::expect_error(ledgr_validate_pulse_wide_names(instruments = "AAA", feature_ids = "bad__feature"),
                         regexp = "Feature ID or alias", class = "ledgr_invalid_pulse_wide_names")

  # Long rows follow the decision axis (BBB before AAA) and map declaration
  # order (z_ret before a_sma); wide instrument blocks use radix order.
  ordered <- ledgr_pulse_snapshot(snapshot, universe = c("BBB", "AAA"), ts_utc = ledgr_utc("2020-01-06"),
    features = ledgr_feature_map(z_ret = ledgr_ind_returns(2), a_sma = ledgr_ind_sma(3)), cash = 1000)
  on.exit(close(ordered), add = TRUE)
  long <- ledgr_pulse_features(ordered)
  testthat::expect_identical(long$ts_utc, rep(ledgr_utc("2020-01-06"), 4L))
  testthat::expect_identical(long$instrument_id, rep(c("BBB", "AAA"), each = 2L))
  testthat::expect_identical(long$feature_id, rep(c("return_2", "sma_3"), times = 2L))
  testthat::expect_identical(long$alias, rep(c("z_ret", "a_sma"), times = 2L))
  testthat::expect_identical(long$feature_value, c(ordered$return_2[["BBB"]], ordered$sma_3[["BBB"]],
                                                   ordered$return_2[["AAA"]], ordered$sma_3[["AAA"]]))
  ordered_wide <- ledgr_pulse_wide(ordered)
  testthat::expect_identical(names(ordered_wide), c(
    "ts_utc", "cash", "equity",
    "AAA__ohlcv_open", "AAA__ohlcv_high", "AAA__ohlcv_low", "AAA__ohlcv_close", "AAA__ohlcv_volume",
    "AAA__feature_z_ret", "AAA__feature_a_sma",
    "BBB__ohlcv_open", "BBB__ohlcv_high", "BBB__ohlcv_low", "BBB__ohlcv_close", "BBB__ohlcv_volume",
    "BBB__feature_z_ret", "BBB__feature_a_sma"
  ))
  testthat::expect_identical(ordered_wide$ts_utc, ledgr_utc("2020-01-06"))
  testthat::expect_identical(ordered_wide$AAA__feature_z_ret, ordered$return_2[["AAA"]])
  testthat::expect_identical(ordered_wide$BBB__feature_a_sma, ordered$sma_3[["BBB"]])

  # A map naming an unregistered feature fails loudly.
  unmapped <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = ledgr_utc("2020-01-06"),
                                   features = list(ledgr_ind_sma(3)))
  on.exit(close(unmapped), add = TRUE)
  testthat::expect_error(ledgr_pulse_features(unmapped, ledgr_feature_map(ret = ledgr_ind_returns(2))),
                         class = "ledgr_unknown_feature_id")
})

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a run resolves the same feature params to the same concrete aliases as inspection", {
  ledgr_test_claim("LCL-1737", block = "LTB-0186", rule = "contract-context-inspection", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), baseline = ledgr_ind_sma(4L))
  expected_map <- c(fast = "sma_2", baseline = "sma_4")
  run <- ledgr_run(
    ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = features,
                     cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 100000)),
    feature_params = list(fast_n = 2L),
    run_id = "feature-contract-params"
  )
  on.exit(close(run), add = TRUE)
  run_map <- ledgr:::ledgr_alias_map_from_json(run$config$alias_map_json)
  testthat::expect_identical(run_map[names(expected_map)], expected_map)
})

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("long and wide views work on a strategy's own context during a run", {
  ledgr_test_claim("LCL-1736", block = "LTB-0549", rule = "contract-context-inspection", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(ret = ledgr_ind_returns(2), sma = ledgr_ind_sma(3))
  observed <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    views <- list(long = ledgr_pulse_features(ctx, features), wide = ledgr_pulse_wide(ctx, features),
                  long_all = ledgr_pulse_features(ctx), wide_all = ledgr_pulse_wide(ctx))
    testthat::expect_gt(nrow(views$long), 0L)
    testthat::expect_true(any(grepl("__feature_", names(views$wide), fixed = TRUE)))
    testthat::expect_gt(nrow(views$long_all), 0L)
    testthat::expect_true(any(grepl("__feature_", names(views$wide_all), fixed = TRUE)))
    observed[[ctx$run_id]] <- views
    targets <- ctx$flat()
    x <- c(ret = ctx$ret[["AAA"]], sma = ctx$sma[["AAA"]])
    if (ledgr_passed_warmup(x) && x[["ret"]] > 0) targets["AAA"] <- 1
    targets
  }
  bt <- ledgr_run(ledgr_experiment(snapshot = snapshot, strategy = strategy, features = features,
                                   opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero()),
                  params = list(), run_id = "inspection-run")
  on.exit(close(bt), add = TRUE)
  testthat::expect_false(is.null(observed[["inspection-run"]]))
})

testthat::test_that("the indicator development window holds exactly the lookback rows and evaluates functions on dates", {
  ledgr_test_claim("LCL-1708", block = "LTB-1708", rule = "contract-context-feature-path", kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snap <- ledgr_snapshot_from_df(test_bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  dev <- ledgr:::ledgr_indicator_dev(snap, "TEST_A", ledgr_iso_utc(test_bars$ts_utc[[10]]), lookback = 5L)
  on.exit(ledgr:::close.ledgr_indicator_dev(dev), add = TRUE)

  testthat::expect_s3_class(dev, "ledgr_indicator_dev")
  testthat::expect_true(is.data.frame(dev$window))
  testthat::expect_equal(nrow(dev$window), 5L)
  testthat::expect_true(is.function(dev$test))
  testthat::expect_true(is.function(dev$test_dates))
  testthat::expect_true(is.function(dev$plot))
  results <- dev$test_dates(function(window) mean(window$close), dates = test_bars$ts_utc[8:10])
  testthat::expect_s3_class(results, "tbl_df")
  testthat::expect_equal(nrow(results), 3L)
  testthat::expect_true(is.numeric(results$value))
  testthat::expect_false(is.list(results$value))
  range_results <- dev$test_dates(function(window) range(window$close), dates = test_bars$ts_utc[8:10])
  testthat::expect_s3_class(range_results, "tbl_df")
  testthat::expect_true(is.list(range_results$value))
  testthat::expect_equal(length(range_results$value[[1]]), 2L)
  testthat::expect_true(any(grepl("Indicator Development", capture.output(print(dev)))))
})

# Kept in review as the suite disposition decided; two pulse snapshots on the shared test bars.
# ledgr-test-profile: review
testthat::test_that("a pulse snapshot computes features in memory, reads them by ID or alias and refuses retired readers", {
  ledgr_test_claim("LCL-1709", block = "LTB-1709", rule = "contract-context-inspection", kind = "reference", faults = "reused_lookup")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snap <- ledgr_snapshot_from_df(test_bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  ts_utc <- ledgr_iso_utc(test_bars$ts_utc[[10]])
  universe <- c("TEST_A", "TEST_B")

  ctx <- ledgr:::ledgr_pulse_snapshot(snapshot = snap, universe = universe, ts_utc = ts_utc,
                                      features = list(ledgr:::ledgr_ind_sma(3)), cash = 1000)
  on.exit(ledgr:::close.ledgr_pulse_context(ctx), add = TRUE)
  testthat::expect_s3_class(ctx, "ledgr_pulse_context")
  testthat::expect_error(ctx$bars, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$features, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$feature_table, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$feature, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$features_wide, class = "ledgr_unknown_context_field")
  long <- ledgr_pulse_features(ctx)
  long_value <- long$feature_value[long$instrument_id == "TEST_A" & long$feature_id == "sma_3"]
  testthat::expect_equal(ctx[["sma_3"]][["TEST_A"]], long_value[[1]])
  testthat::expect_error(ctx[["sma_30"]][["TEST_A"]], class = "ledgr_unknown_context_field")
  testthat::expect_equal(ledgr_pulse_wide(ctx)$TEST_A__feature_sma_3, long_value[[1]])

  ctx2 <- ledgr:::ledgr_pulse_snapshot(snapshot = snap, universe = universe, ts_utc = ts_utc,
                                       features = ledgr_feature_map(signal = ledgr:::ledgr_ind_sma(3)), cash = 1000)
  on.exit(ledgr:::close.ledgr_pulse_context(ctx2), add = TRUE)
  testthat::expect_error(ctx2$features, class = "ledgr_unknown_context_field")
  testthat::expect_equal(ctx2[["signal"]][["TEST_A"]], ctx2[["sma_3"]][["TEST_A"]])
  testthat::expect_true(any(grepl("Pulse Snapshot", capture.output(print(ctx)))))
})
