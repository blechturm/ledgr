# Indicator computation and identity: indicator definitions and their
# refusals, history declarations and catalogue rows, the input-carry family,
# series_fn output rules, captures and identity through results, the R and
# CSV adapters and the session registry.
# contracts.md#contract-context-indicator-computation
#
# Independent references: hand arithmetic on literal closes and the pin's
# recorded refusals (fixtures/features/refusals.csv; PROVENANCE.md there).

# AAA on eight daily bars from 2020-01-01 closing 100 + k, with `features`.
indicator_experiment <- function(features, strategy = function(ctx, params) ctx$flat()) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 100 + 1:8)), db_path = tempfile(fileext = ".duckdb"))
  ledgr::ledgr_experiment(snapshot, strategy, features = features, opening = ledgr::ledgr_opening(cash = 1000),
                          cost_model = ledgr::ledgr_cost_zero())
}

# The feature `id`'s AAA value at every pulse of a run of `features`, or the
# run's refusal.
indicator_values <- function(features, id) {
  seen <- new.env()
  withCallingHandlers({
    exp <- indicator_experiment(features, function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = ctx[[params$id]][["AAA"]]),
        class = c("decision_observed", "condition")))
      ctx$flat()
    })
    on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
    bt <- tryCatch(ledgr::ledgr_run(exp, params = list(id = id), run_id = "values"), error = identity)
    if (inherits(bt, "error")) return(bt)
    close(bt)
    unname(unlist(mget(sort(ls(seen)), envir = seen)))
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
}

test_that("an indicator definition refuses invalid IDs, functions, widths, params and impure functions as recorded", {
  good <- function(window) 1
  cases <- list(
    indicator_time_param = function() {
      ledgr::ledgr_indicator(id = "bad_indicator", fn = function(window) mean(window$close), requires_bars = 2L,
                             params = list(loaded_at = Sys.time()))
    },
    indicator_stable_after = function() {
      ledgr::ledgr_indicator(id = "bad_stable", fn = function(window) mean(window$close), requires_bars = 3L, stable_after = 2L)
    },
    indicator_empty_id = function() ledgr::ledgr_indicator("", good, 1),
    indicator_fn_not_function = function() ledgr::ledgr_indicator("x", 1, 1),
    indicator_na_width = function() ledgr::ledgr_indicator("x", good, NA_real_),
    indicator_zero_width = function() ledgr::ledgr_indicator("x", good, 0),
    indicator_params_atomic = function() ledgr::ledgr_indicator("x", good, 1, params = 1),
    indicator_params_unnamed = function() ledgr::ledgr_indicator("x", good, 1, params = list(1)),
    indicator_superassignment = function() {
      ledgr::ledgr_indicator("x", function(window) {
        x <<- 1
        1
      }, 1)
    },
    purity_fn = function() ledgr::ledgr_indicator(id = "bad_fn", fn = function(window) Sys.time(), requires_bars = 1L),
    purity_series_fn = function() {
      ledgr::ledgr_indicator(id = "bad_series_fn", fn = function(window) mean(window$close),
                             series_fn = function(bars, params) Sys.time(), requires_bars = 1L)
    })
  # Native input admission supersedes the pin's text-only parameter policy.
  for (id in names(cases)) {
    if (id %in% c("indicator_time_param", "indicator_params_atomic", "indicator_params_unnamed")) {
      err <- expect_error(cases[[id]](), class = "ledgr_invalid_parameter_value")
      expect_s3_class(err, "ledgr_invalid_args")
      expect_identical(err$path, if (id == "indicator_time_param") 'indicator params[["loaded_at"]]' else "indicator params")
    } else {
      expect_identical(refusal_of(cases[[id]]()), refusal_record("features", id), label = id)
    }
  }
  ok <- ledgr::ledgr_indicator("x", good, 3)
  expect_identical(ok$stable_after, 3L)
})

test_that("an undeclared definition is history-dependent on the four price fields; declarations are checked", {
  undeclared <- ledgr::ledgr_indicator("x", function(window) mean(window$close), requires_bars = 2)
  expect_identical(undeclared$history_class, "history_dependent")
  expect_identical(undeclared$history_source, "default")
  expect_identical(undeclared$required_fields, c("open", "high", "low", "close"))
  expect_identical(undeclared$input_carry, "eligible")
  expect_output(print(undeclared), "History class: history_dependent (default for an undeclared definition)", fixed = TRUE)
  declared <- ledgr::ledgr_indicator("y", function(window) 1, requires_bars = 2, history_class = "bounded",
                                     required_fields = c("close", "high"))
  expect_identical(declared$history_source, "declared")
  expect_identical(declared$required_fields, c("high", "close"))

  bad <- function(...) ledgr::ledgr_indicator("bad", function(window) 1, requires_bars = 2, ...)
  expect_error(bad(gap_contract = "strict_window", history_class = "history_dependent"),
               class = "ledgr_indicator_history_contradiction")
  expect_error(bad(history_class = "recursive"), class = "ledgr_invalid_indicator_declaration")
  for (fields in list("adj_close", character(), c("close", "close"), NA_character_)) {
    expect_error(bad(required_fields = fields), class = "ledgr_invalid_indicator_declaration")
  }
  expect_error(bad(tolerance = -1), class = "ledgr_invalid_indicator_declaration")
  expect_error(bad(input_carry = "sometimes"), class = "ledgr_invalid_indicator_declaration")
  # A tolerance belongs only to a bounded definition with series_fn.
  expect_error(bad(history_class = "bounded", tolerance = 1e-9), class = "ledgr_indicator_history_contradiction")
  expect_error(bad(series_fn = function(bars, params) rep(1, nrow(bars)), tolerance = 1e-9),
               class = "ledgr_indicator_history_contradiction")
})

test_that("built-ins take their declarations from the package catalogue, and another family on a catalogue row refuses", {
  sma <- ledgr::ledgr_ind_sma(5)
  expect_identical(c(sma$history_class, sma$history_source, sma$input_carry), c("bounded", "catalogue", "eligible"))
  expect_identical(sma$required_fields, "close")
  # A return depends on session-to-session price changes: the excluded family.
  returns <- ledgr::ledgr_ind_returns(2)
  expect_identical(c(returns$history_class, returns$input_carry), c("bounded", "excluded"))
  # An SMA claiming the excluded family is refused when an experiment on
  # declared sessions takes it.
  relabelled <- ledgr::ledgr_ind_sma(2)
  relabelled$input_carry <- "excluded"
  relabelled$input_carry_source <- "declared"
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  expect_error(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(relabelled),
                                       universe = ledgr::ledgr_universe_members("u"), valuation_policy = ledgr::ledgr_valuation_stale(3),
                                       opening = ledgr::ledgr_opening(cash = 1), cost_model = ledgr::ledgr_cost_zero()),
               class = "ledgr_indicator_history_contradiction")
})

test_that("a custom input_carry = excluded definition never consumes a carried price", {
  # AAA closes 10, 11, 12, -, 14, 15 on six sessions; the default policy
  # carries 12 over session 4. A one-session ratio, undeclared and excluded.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, NA, 14, 15)), days = as.Date("2021-01-04") + c(0:4, 7))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  ratio <- function(window) window$close[[2L]] / window$close[[1L]] - 1
  make <- function(carry) {
    ledgr::ledgr_indicator("ratio", ratio, requires_bars = 2, history_class = "bounded", required_fields = "close",
                           input_carry = carry)
  }
  read <- function(indicator) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
      features = ledgr::ledgr_feature_map(r = indicator), valuation_policy = ledgr::ledgr_valuation_stale(3),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-11T21:00:00Z")
    ledgr::ledgr_history_frame(ctx, feature = "r", lookback = Inf, layout = "long", min_observations = 0)
  }
  eligible <- read(make(NULL))
  expect_identical(eligible$value, c(NA, 11 / 10 - 1, 12 / 11 - 1, 12 / 12 - 1, 14 / 12 - 1, 15 / 14 - 1))
  excluded <- read(make("excluded"))
  expect_identical(excluded$value, c(NA, 11 / 10 - 1, 12 / 11 - 1, NA, NA, 15 / 14 - 1))
  expect_identical(excluded$missing_reason[[4L]], "carried_input_excluded")
  expect_false(excluded$input_carried[[4L]])
})

test_that("series_fn output is used in place of fn and must be numeric, aligned and finite after warmup", {
  # fn would give 0; series_fn gives the previous close, NA on the first bar.
  lagged <- ledgr::ledgr_indicator("lagged", fn = function(window) 0, requires_bars = 2,
                                   series_fn = function(bars, params) c(NA, utils::head(bars$close, -1L)))
  expect_identical(indicator_values(list(lagged), "lagged"), c(NA, 101, 102, 103, 104, 105, 106, 107))
  broken <- list(
    short = function(bars, params) bars$close[-1L],
    text = function(bars, params) as.character(bars$close),
    infinite = function(bars, params) c(NA, Inf, bars$close[-(1:2)]),
    nan = function(bars, params) c(NA, NaN, bars$close[-(1:2)]))
  for (case in names(broken)) {
    indicator <- ledgr::ledgr_indicator(case, fn = function(window) 0, requires_bars = 1, series_fn = broken[[case]])
    expect_s3_class(indicator_values(list(indicator), case), "ledgr_invalid_feature_output")
  }
  # Warm-up NaN becomes NA; a post-warmup NA is accepted.
  warm <- ledgr::ledgr_indicator("warm", fn = function(window) 0, requires_bars = 2,
                                 series_fn = function(bars, params) c(NaN, bars$close[-1L]))
  expect_identical(indicator_values(list(warm), "warm"), c(NA, 102, 103, 104, 105, 106, 107, 108))
  gap <- ledgr::ledgr_indicator("gap", fn = function(window) 0, requires_bars = 1,
                                series_fn = function(bars, params) ifelse(bars$close == 104, NA_real_, bars$close))
  expect_identical(indicator_values(list(gap), "gap"), c(101, 102, 103, NA, 105, 106, 107, 108))
})

test_that("requires_bars is the window handed to fn and stable_after, declared apart, its first-valid row", {
  # A mean of the last two closes, first valid at the fourth bar: closes 101
  # to 108 give (103 + 104) / 2 first.
  late <- ledgr::ledgr_indicator("late_mean", fn = function(window) mean(window$close), requires_bars = 2, stable_after = 4,
                                 history_class = "bounded", required_fields = "close")
  expect_identical(late$requires_bars, 2L)
  expect_identical(late$stable_after, 4L)
  expect_identical(indicator_values(list(late), "late_mean"), c(NA, NA, NA, 103.5, 104.5, 105.5, 106.5, 107.5))
  # The window's row count, never an expanding history.
  rows <- ledgr::ledgr_indicator("rows", fn = function(window) nrow(window), requires_bars = 3, history_class = "bounded",
                                 required_fields = "close")
  expect_identical(indicator_values(list(rows), "rows"), c(NA, NA, 3, 3, 3, 3, 3, 3))
})

test_that("post-warmup NA is accepted on the fn path, while NaN and Inf fail the run before any strategy call", {
  # The last close until it exceeds 103, then NA, NaN or Inf.
  probes <- list(
    na = function(window) if (tail(window$close, 1L) > 103) NA_real_ else tail(window$close, 1L),
    nan = function(window) if (tail(window$close, 1L) > 103) NaN else tail(window$close, 1L),
    inf = function(window) if (tail(window$close, 1L) > 103) Inf else tail(window$close, 1L))
  probe <- function(kind) {
    ledgr::ledgr_indicator("probe", fn = probes[[kind]], requires_bars = 1, history_class = "bounded", required_fields = "close")
  }
  expect_identical(indicator_values(list(probe("na")), "probe"), c(101, 102, 103, NA, NA, NA, NA, NA))
  for (value in c("nan", "inf")) {
    calls <- new.env()
    calls$n <- 0L
    withCallingHandlers({
      exp <- indicator_experiment(list(probe(value)), function(ctx, params) {
        signalCondition(structure(list(),
          class = c("strategy_called", "condition")))
        ctx$flat()
      })
      expect_error(ledgr::ledgr_run(exp, run_id = "bad-output"), class = "ledgr_invalid_feature_output")
      runs <- ledgr::ledgr_run_list(exp$snapshot)
      expect_identical(runs$status[runs$run_id == "bad-output"], "FAILED")
      expect_identical(calls$n, 0L)
      ledgr::ledgr_snapshot_close(exp$snapshot)
    }, strategy_called = function(event) {
      calls$n <- calls$n + 1L })
  }
})

test_that("equal captures give equal identity and a changed capture or series_fn another; an environment capture refuses", {
  scaled <- function(scale) {
    captured_scale <- scale
    ledgr::ledgr_indicator("scaled", fn = function(window) tail(window$close, 1L) * captured_scale, requires_bars = 1,
                           series_fn = function(bars, params) bars$close * captured_scale)
  }
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 100 + 1:4)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  feature_hash <- function(indicator, run_id) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(indicator),
                                   opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = run_id))
    ledgr::ledgr_run_info(snapshot, run_id)[c("feature_set_hash", "config_hash")]
  }
  one <- feature_hash(scaled(1), "one")
  expect_identical(feature_hash(scaled(1), "one-again"), one)
  two <- feature_hash(scaled(2), "two")
  expect_false(identical(two$feature_set_hash, one$feature_set_hash))
  expect_false(identical(two$config_hash, one$config_hash))

  captured_environment <- new.env(parent = emptyenv())
  captured_environment$scale <- 2
  held <- ledgr::ledgr_indicator(id = "captured_environment", fn = function(window) tail(window$close, 1L) * captured_environment$scale,
                                 requires_bars = 1L)
  error <- expect_error(ledgr:::ledgr_indicator_fingerprint(held),
                        class = "ledgr_invalid_parameter_capture")
  expect_identical(error$path, "capture captured_environment")
  expect_s3_class(error, "ledgr_config_non_deterministic")
  expect_error(feature_hash(held, "environment"), class = "ledgr_invalid_parameter_capture")
})

test_that("the R adapter wraps a function into an indicator and refuses a missing package", {
  mean3 <- ledgr::ledgr_adapter_r(base::mean, id = "mean3", requires_bars = 3)
  expect_s3_class(mean3, "ledgr_indicator")
  expect_identical(mean3$fn(data.frame(close = c(1, 2, 3))), 2)
  expect_error(ledgr::ledgr_adapter_r("NotAPkg::Nope", id = "nope", requires_bars = 1), class = "ledgr_invalid_args")
  expect_identical(indicator_values(list(mean3), "mean3"), c(NA, NA, 102, 103, 104, 105, 106, 107))
})

test_that("the CSV adapter looks values up by time and instrument, and a strategy reads them", {
  path <- tempfile(fileext = ".csv")
  ts <- format(as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:7, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  utils::write.csv(data.frame(ts_utc = ts, instrument_id = "AAA", signal = (1:8) / 100), path, row.names = FALSE)
  csv <- ledgr::ledgr_adapter_csv(path, value_col = "signal", id = "csv_signal")
  expect_identical(indicator_values(list(csv), "csv_signal"), (1:8) / 100)
  utils::write.csv(data.frame(ts_utc = ts, instrument_id = "AAA", signal = (1:8) / 10), path, row.names = FALSE)
  changed <- ledgr::ledgr_adapter_csv(path, value_col = "signal", id = "csv_signal")
  expect_false(identical(changed$params$data_hash, csv$params$data_hash))
  expect_identical(indicator_values(list(changed), "csv_signal"), (1:8) / 10)
  original_exp <- indicator_experiment(list(csv))
  changed_exp <- ledgr::ledgr_experiment(original_exp$snapshot, original_exp$strategy, features = list(changed),
    opening = original_exp$opening, cost_model = ledgr::ledgr_cost_zero())
  on.exit(ledgr::ledgr_snapshot_close(original_exp$snapshot), add = TRUE)
  original <- ledgr::ledgr_run(original_exp, run_id = "csv-original")
  on.exit(close(original), add = TRUE)
  updated <- ledgr::ledgr_run(changed_exp, run_id = "csv-changed")
  on.exit(close(updated), add = TRUE)
  expect_false(identical(ledgr::ledgr_run_info(original_exp$snapshot, "csv-original")$config_hash,
    ledgr::ledgr_run_info(original_exp$snapshot, "csv-changed")$config_hash))
  # A key the file does not hold reads as a typed NA, with a warning.
  missing_key <- data.frame(ts_utc = as.POSIXct("2021-01-01", tz = "UTC"), instrument_id = "AAA", close = 1)
  expect_warning(value <- csv$fn(missing_key), "No CSV value", fixed = TRUE)
  expect_identical(value, NA_real_)
})

test_that("required-field admission ignores an absent unrequired field and records every blocking required field", {
  days <- as.Date("2021-01-04") + 0:3
  bars <- constant_bars(list(AAA = c(10, 11, 12, 13)))
  bars$ts_utc <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  bars$volume[[2L]] <- NA_real_
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open",
    session_open = "14:30:00", session_close = "21:00:00", knowledge_time = as.POSIXct(days, tz = "UTC") - 1), venue_id = "X")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  price <- ledgr::ledgr_indicator("price", function(window) window$close[[1L]], 1,
    history_class = "bounded", required_fields = "close")
  both <- ledgr::ledgr_indicator("both", function(window) window$close[[1L]] + window$volume[[1L]], 1,
    history_class = "bounded", required_fields = c("close", "volume"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), features = list(price, both),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = days[[4L]])
  read <- function(id) ledgr::ledgr_history_frame(ctx, feature = id, lookback = Inf, min_observations = 0, layout = "long")
  expect_identical(read("price")$value, c(10, 11, 12, 13))
  cells <- read("both")
  expect_identical(cells$value, c(1010, NA, 1012, 1013))
  expect_identical(cells$missing_reason[[2L]], "required_input_missing")
  expect_identical(cells$calculated[[2L]], FALSE)
})

test_that("a post-warmup NA calculation is ready but invalid with calculation_non_finite evidence on both paths", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (series in list(NULL, function(bars, params) rep(NA_real_, nrow(bars)))) {
    feature <- ledgr::ledgr_indicator("missing_value", function(window) NA_real_, 2,
      series_fn = series, history_class = "bounded", required_fields = "close")
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), features = list(feature),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-07T21:00:00Z")
    cells <- ledgr::ledgr_history_frame(ctx, feature = "missing_value", lookback = Inf, layout = "long", min_observations = 0)
    expect_identical(cells$value, rep(NA_real_, 4))
    expect_identical(cells$ready, c(FALSE, TRUE, TRUE, TRUE))
    expect_identical(cells$calculation_valid, rep(FALSE, 4))
    expect_identical(cells$missing_reason, c("not_ready", rep("calculation_non_finite", 3)))
  }
})

test_that("the session registry registers, finds and removes, and never overwrites silently", {
  name <- "test_registry_sma"
  on.exit(suppressWarnings(ledgr::ledgr_indicator_remove(name)), add = TRUE)
  ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(2), name = name)
  expect_identical(ledgr::ledgr_indicator_get(name)$id, "sma_2")
  expect_true(name %in% ledgr::ledgr_indicator_list())
  # The same definition again is fine; a different one refuses.
  expect_error(ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(2), name = name), NA)
  expect_error(ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(3), name = name), "already registered", fixed = TRUE,
               class = "ledgr_invalid_args")
  expect_identical(ledgr::ledgr_indicator_get(name)$id, "sma_2")
  expect_true(ledgr::ledgr_indicator_remove(name))
  expect_identical(refusal_of(ledgr::ledgr_indicator_get("missing_coverage_indicator"))[["class"]],
                   refusal_record("features", "get_missing")[["class"]])
  for (id in c("register_empty_name", "get_empty_name", "list_empty_pattern")) {
    call <- switch(id, register_empty_name = function() ledgr::ledgr_indicator_register(ledgr::ledgr_ind_sma(2), name = ""),
                   get_empty_name = function() ledgr::ledgr_indicator_get(""), list_empty_pattern = function() ledgr::ledgr_indicator_list(""))
    expect_identical(refusal_of(call()), refusal_record("features", id), label = id)
  }
})
