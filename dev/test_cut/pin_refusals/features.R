# The features topic's refusals, made on the pin by capture.R. Each case makes
# the call that the context and feature-map test files make
# (tests/testthat/test-strategy-feature-maps.R, test-context-feature-resolution.R,
# test-context-inspection.R, test-context-indicator-computation.R,
# test-context-strict-features.R, test-context-feature-path.R,
# test-context-ttr-adapter.R), on the same input.
helpers <- file.path(repo, "tests", "testthat")
local({
  defs <- parse(file.path(helpers, "helper-fixtures.R"), keep.source = FALSE)
  for (e in defs) {
    if (is.call(e) && identical(e[[1L]], as.name("<-")) &&
        as.character(e[[2L]]) %in% c("ledgr_test_make_bars", "ledgr_test_hydrated_bars")) {
      eval(e, envir = parent.env(environment()))
    }
  }
})
sys.source(file.path(helpers, "helper-indicator-history.R"), envir = environment())
sys.source(file.path(helpers, "helper-availability-runtime.R"), envir = environment())

sma2 <- function() ledgr::ledgr_ind_sma(2)
snapshot_of <- function(ids, days) {
  ledgr::ledgr_snapshot_from_df(ledgr_test_make_bars(ids, as.Date("2020-01-01") + days),
                                db_path = tempfile(fileext = ".duckdb"))
}
good_fn <- function(window) 1
stored_config <- function(...) list(features = list(enabled = TRUE, defs = list(list(...))))
causality_close <- function(n = 18L) 100 + seq_len(n) + 3 * sin(seq_len(n))

cases <- list(
  # Feature-map construction (LTB-0115, LTB-0114, LTB-0185).
  map_empty = function() ledgr::ledgr_feature_map(),
  map_unnamed = function() ledgr::ledgr_feature_map(sma2()),
  map_blank_alias = function() do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2()), "")),
  map_na_alias = function() do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2()), NA_character_)),
  map_repeated_alias = function() {
    do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2(), ledgr::ledgr_ind_returns(2)), c("x", "x")))
  },
  map_invalid_alias = function() do.call(ledgr::ledgr_feature_map, stats::setNames(list(sma2()), "not valid")),
  map_non_indicator = function() ledgr::ledgr_feature_map(sma = "bad"),
  map_parameterized_collision = function() {
    ledgr::ledgr_feature_map(sma_10 = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n")), trend = ledgr::ledgr_ind_sma(10))
  },
  map_run_collision = function() {
    snapshot <- ledgr::ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:23))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
      features = ledgr::ledgr_feature_map(sma_10 = ledgr::ledgr_ind_sma(5), candidate = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
      cost_model = ledgr::ledgr_cost_zero(), opening = ledgr::ledgr_opening(cash = 100000))
    ledgr::ledgr_run(experiment, feature_params = list(n = 10L))
  },
  map_bundle_prefix = function() {
    twice <- ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), prefix = "same", n = 20)
    do.call(ledgr::ledgr_feature_map, stats::setNames(list(twice, twice), c("", "")))
  },
  map_concrete_close = function() {
    close_feature <- ledgr::ledgr_indicator(id = "close", fn = function(window) tail(window$close, 1L), requires_bars = 1L)
    ledgr::ledgr_feature_map(px = close_feature)
  },
  pulse_retired_features = function() {
    bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
                       open = 100:103, high = 101:104, low = 99:102, close = 100:103, volume = 1000)
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    pulse <- ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc),
      features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2L), slow = ledgr::ledgr_ind_sma(3L)))
    on.exit(close(pulse), add = TRUE, after = FALSE)
    pulse$features
  },
  # Feature factories with a separate feature grid (LTB-1703).
  factory_grid_sweep = function() {
    snapshot <- snapshot_of("AAA", 0:5)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot = snapshot,
      strategy = function(ctx, params) ctx$flat(), features = function(params) list(ledgr::ledgr_ind_sma(params$n)),
      cost_model = ledgr::ledgr_cost_zero())
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(2L, 3L)),
                                                    strategy = ledgr::ledgr_strategy_grid(qty = 1)))
  },
  factory_grid_precompute = function() {
    snapshot <- snapshot_of("AAA", 0:5)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot = snapshot,
      strategy = function(ctx, params) ctx$flat(), features = function(params) list(ledgr::ledgr_ind_sma(params$n)),
      cost_model = ledgr::ledgr_cost_zero())
    ledgr::ledgr_precompute_features(exp, ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(2L, 3L)),
                                                                  strategy = ledgr::ledgr_strategy_grid(qty = 1)))
  },
  # Inspection refusals (LTB-0112).
  check_factory = function() {
    snapshot <- snapshot_of("AAA", 0:4)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_feature_contract_check(snapshot, function(params) list(ledgr::ledgr_ind_sma(params$n)))
  },
  pulse_param_missing = function() {
    snapshot <- snapshot_of("AAA", 0:4)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = as.POSIXct("2020-01-05", tz = "UTC"),
                                features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(ledgr::ledgr_param("fast_n"))))
  },
  # Indicator definitions and identity helpers (LTB-1710, LTB-1711, LTB-1715).
  indicator_time_param = function() {
    ledgr::ledgr_indicator(id = "bad_indicator", fn = function(window) mean(window$close), requires_bars = 2L,
                           params = list(loaded_at = Sys.time()))
  },
  indicator_stable_after = function() {
    ledgr::ledgr_indicator(id = "bad_stable", fn = function(window) mean(window$close), requires_bars = 3L, stable_after = 2L)
  },
  indicator_empty_id = function() ledgr::ledgr_indicator("", good_fn, 1),
  indicator_fn_not_function = function() ledgr::ledgr_indicator("x", 1, 1),
  indicator_na_width = function() ledgr::ledgr_indicator("x", good_fn, NA_real_),
  indicator_zero_width = function() ledgr::ledgr_indicator("x", good_fn, 0),
  indicator_params_atomic = function() ledgr::ledgr_indicator("x", good_fn, 1, params = 1),
  indicator_params_unnamed = function() ledgr::ledgr_indicator("x", good_fn, 1, params = list(1)),
  indicator_superassignment = function() ledgr::ledgr_indicator("x", function(window) {
    x <<- 1
    1
  }, 1),
  signature_not_function = function() ledgr:::ledgr_static_function_signature(1),
  payload_date = function() ledgr:::ledgr_stable_payload(as.Date("2020-01-01")),
  payload_environment = function() ledgr:::ledgr_stable_payload(new.env()),
  payload_infinite = function() ledgr:::ledgr_stable_payload(Inf),
  payload_call = function() ledgr:::ledgr_stable_payload(quote(runif(1))),
  function_fingerprint_not_function = function() ledgr:::ledgr_function_fingerprint(1),
  function_fingerprint_time = function() ledgr:::ledgr_function_fingerprint(function() Sys.time()),
  indicator_fingerprint_list = function() ledgr:::ledgr_indicator_fingerprint(list()),
  register_not_indicator = function() ledgr::ledgr_indicator_register(1),
  register_empty_name = function() ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(2), name = ""),
  register_na_overwrite = function() {
    ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(2), name = "coverage_sma_2", overwrite = NA)
  },
  get_empty_name = function() ledgr::ledgr_indicator_get(""),
  get_missing = function() ledgr::ledgr_indicator_get("missing_coverage_indicator"),
  list_empty_pattern = function() ledgr::ledgr_indicator_list(""),
  purity_fn = function() ledgr::ledgr_indicator(id = "bad_fn", fn = function(window) Sys.time(), requires_bars = 1L),
  purity_series_fn = function() {
    ledgr::ledgr_indicator(id = "bad_series_fn", fn = function(window) mean(window$close),
                           series_fn = function(bars, params) Sys.time(), requires_bars = 1L)
  },
  capture_environment_indicator = function() {
    captured_environment <- new.env(parent = emptyenv())
    captured_environment$scale <- 2
    ledgr:::ledgr_indicator_fingerprint(ledgr::ledgr_indicator(id = "captured_environment",
      fn = function(window) tail(window$close, 1L) * captured_environment$scale, requires_bars = 1L))
  },
  capture_environment_definition = function() {
    captured_environment <- new.env(parent = emptyenv())
    captured_environment$scale <- 2
    ind <- ledgr::ledgr_indicator(id = "captured_environment",
      fn = function(window) tail(window$close, 1L) * captured_environment$scale, requires_bars = 1L)
    ledgr:::ledgr_feature_def_fingerprint(list(id = ind$id, fn = ind$fn, series_fn = ind$series_fn,
                                               requires_bars = ind$requires_bars, stable_after = ind$stable_after,
                                               params = ind$params))
  },
  # Stored definitions (LTB-1722).
  stored_sma_0 = function() ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_0")),
  stored_sma_overflow = function() suppressWarnings(ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_2147483648"))),
  stored_sma_0_fingerprint = function() ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_0", fingerprint = "unknown")),
  stored_sma_overflow_fingerprint = function() {
    suppressWarnings(ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_2147483648", fingerprint = "unknown")))
  },
  stored_sma_fraction = function() ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_1.5")),
  stored_sma_unknown_fingerprint = function() {
    ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_997", fingerprint = "not-the-builtin"))
  },
  # Causality refusals (LTB-0003, LTB-0315, LTB-0317).
  leaking_final_close = function() {
    step <- seq_len(8L)
    bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + (step - 1L) * 86400,
                       open = 110 + step * 0.1, high = 110 + step * 0.1 + 0.5, low = 110 + step * 0.1 - 0.5,
                       close = 110 + step * 0.1 + 0.2, volume = 1000 + step, stringsAsFactors = FALSE)
    ws43_bars_feature_values(bars, list(id = "leaking_final_close", requires_bars = 1L, stable_after = 1L,
      fn = function(window) tail(window$close, 1L),
      series_fn = function(x, params = list()) rep(as.numeric(tail(x$close, 1L)), nrow(x)), params = list()))
  },
  lookahead_demeaned_direct = function() {
    ws43_feature_values(ws43_history_substrate(causality_close()), ledgr::ledgr_indicator("demeaned_close",
      fn = function(window) 0, requires_bars = 1L, series_fn = function(bars, params) bars$close - mean(bars$close)))
  },
  lookahead_running_max = function() {
    seen <- new.env(parent = emptyenv())
    seen$max <- -Inf
    ws43_feature_values(ws43_history_substrate(causality_close()), ledgr::ledgr_indicator("running_max",
      fn = function(window) {
        seen$max <- max(seen$max, window$close)
        seen$max
      }, requires_bars = 1L, history_class = "bounded", required_fields = "close"))
  },
  lookahead_precompute = function() lookahead_route("precompute"),
  lookahead_sweep = function() lookahead_route("sweep"),
  lookahead_run = function() lookahead_route("run"),
  pair_late_mismatch = function() {
    close <- causality_close()
    late_ts <- format(ws43_history_axis(length(close))[[17L]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    late <- function(bars, params) {
      out <- c(NA, diff(bars$close))
      hit <- format(bars$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") == late_ts
      out[hit] <- out[hit] + 1e-9
      out
    }
    ws43_feature_values(ws43_history_substrate(close), ledgr::ledgr_indicator("late_mismatch",
      fn = function(window) window$close[[2L]] - window$close[[1L]], series_fn = late, requires_bars = 2L,
      required_fields = "close", history_class = "bounded"))
  },
  # Precompute payload validation (LTB-1727).
  precomputed_mismatch_snapshot = function() precomputed_validation("snapshot"),
  precomputed_mismatch_universe = function() precomputed_validation("universe"),
  precomputed_mismatch_grid = function() precomputed_validation("grid"),
  precomputed_mismatch_engine = function() precomputed_validation("engine"),
  precomputed_mismatch_feature = function() precomputed_validation("feature"),
  precompute_coverage_gap = function() {
    bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:5)
    bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct("2020-01-03", tz = "UTC")), , drop = FALSE]
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_precompute_features(
      ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot = snapshot,
                              strategy = function(ctx, params) ctx$flat(), universe = c("AAA", "BBB"),
                              features = list(ledgr::ledgr_ind_returns(1)), cost_model = ledgr::ledgr_cost_zero()),
      ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)))
    )
  },
  # TTR constructor refusals (LTB-1731).
  ttr_rsi_without_n = function() ledgr::ledgr_ind_ttr("RSI", input = "close"),
  ttr_bbands_without_n = function() ledgr::ledgr_ind_ttr("BBands", input = "close", output = "up"),
  ttr_unlisted_dema = function() ledgr::ledgr_ind_ttr("DEMA", input = "close", n = 10),
  ttr_rsi_hlc = function() ledgr::ledgr_ind_ttr("RSI", input = "hlc", n = 14),
  ttr_aroon_hlc = function() ledgr::ledgr_ind_ttr("aroon", input = "hlc", output = "oscillator", n = 20),
  ttr_atr_without_output = function() ledgr::ledgr_ind_ttr("ATR", input = "hlc", n = 20),
  ttr_atr_unknown_output = function() ledgr::ledgr_ind_ttr("ATR", input = "hlc", output = "missing", n = 20)
)

# The payload validation of LTB-1727: one precompute, then one mismatching input.
precomputed_validation <- function(which) {
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  factory <- function(params) list(ledgr::ledgr_ind_sma(params$n))
  experiment <- function(snap, universe) {
    ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot = snap, strategy = strategy,
                            universe = universe, features = factory, cost_model = ledgr::ledgr_cost_zero())
  }
  exp <- experiment(snapshot, c("AAA", "BBB"))
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 3)))
  precomputed <- ledgr::ledgr_precompute_features(exp, grid)
  switch(which,
    snapshot = {
      changed <- bars
      changed[1L, c("open", "high", "low", "close")] <- changed[1L, c("open", "high", "low", "close")] + 1
      other <- ledgr::ledgr_snapshot_from_df(changed, db_path = tempfile(fileext = ".duckdb"))
      on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
      ledgr:::ledgr_validate_precomputed_features(precomputed, experiment(other, c("AAA", "BBB")), grid)
    },
    universe = ledgr:::ledgr_validate_precomputed_features(precomputed, experiment(snapshot, "AAA"), grid),
    grid = ledgr:::ledgr_validate_precomputed_features(precomputed, exp,
      ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)), c = list(strategy = list(n = 3)))),
    engine = {
      precomputed$feature_engine_version <- "stale-feature-engine"
      ledgr:::ledgr_validate_precomputed_features(precomputed, exp, grid)
    },
    feature = ledgr:::ledgr_validate_precomputed_features(precomputed, exp,
      ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 4)))))
}

# The look-ahead refusal of LTB-0315 on each public route.
lookahead_route <- function(route) {
  snapshot <- availability_runtime_fixture(days = 8L)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) ctx$hold(),
    features = list(ledgr::ledgr_indicator("demeaned_close", fn = function(window) 0, requires_bars = 1L,
                                           series_fn = function(bars, params) bars$close - mean(bars$close))),
    valuation_policy = ledgr::ledgr_valuation_stale(1L), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  switch(route,
    precompute = ledgr::ledgr_precompute_features(experiment, grid),
    sweep = ledgr::ledgr_sweep(experiment, grid, stop_on_error = TRUE),
    run = ledgr::ledgr_run(experiment, run_id = "lookahead-refusal"))
}
