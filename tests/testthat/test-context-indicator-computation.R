# Indicator computation and identity
# (contracts.md#contract-context-indicator-computation): indicator
# definitions and their declarations, parameter references, the session
# registry, the R and CSV adapters, series_fn output rules, and the indicator
# and rule-4 feature fingerprints with their direct captures.
#
# Reference: literal IDs, declarations, catalogue rows, adapter values,
# feature values and the recorded rule-4 feature and config hashes.
# Invariant: fingerprints equal for equal definitions and different for any
# changed calculation-affecting input.
# Negative: invalid definitions, captures and identity inputs refuse with the
# class chain and message the pin recorded (fixtures/features/refusals.csv);
# invalid declarations and outputs refuse with their classes.
#
# Not tested here: values over gaps, carry and lifetime facts and the
# certification of built-ins (test-context-strict-features.R), the sampled
# causality checks and precompute validation (test-context-feature-path.R),
# TTR constructors and parity (test-context-ttr-adapter.R), and the
# feature-engine version (test-context-strict-features.R).

# One instrument's bars, `n` daily rows from `start`, rising by 0.1 a day.
computation_bars <- function(instrument_ids, start_ts_utc, n) {
  start <- as.POSIXct(start_ts_utc, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")
  if (is.na(start)) start <- as.POSIXct(start_ts_utc, tz = "UTC")
  ts <- as.POSIXct(start + (seq_len(n) - 1L) * 86400, origin = "1970-01-01", tz = "UTC")
  out <- do.call(rbind, lapply(seq_along(instrument_ids), function(i) {
    base <- 100 + i * 10
    data.frame(instrument_id = instrument_ids[[i]], ts_utc = ts, open = base + seq_len(n) * 0.1,
               high = base + seq_len(n) * 0.1 + 0.5, low = base + seq_len(n) * 0.1 - 0.5,
               close = base + seq_len(n) * 0.1 + 0.2, volume = 1000 + seq_len(n), stringsAsFactors = FALSE)
  }))
  out$ts_utc <- as.POSIXct(out$ts_utc, tz = "UTC")
  out
}

# One definition over a one-instrument frame through the live calculation
# (series_fn, else bounded fn windows, then the shared output normalisation).
live_feature_series <- function(bars, def) {
  substrate <- indicator_history_substrate(as.numeric(bars$close), fields = as.list(bars)[c("open", "high", "low", "volume")])
  n <- length(substrate$axis)
  cert <- ledgr:::ledgr_feature_certify(def)
  if (n < as.integer(cert$def$stable_after)) return(rep(NA_real_, n))
  inputs <- ledgr:::ledgr_history_feature_inputs(substrate, 1L, n, substrate$axis[[n]])
  ledgr:::ledgr_history_feature_segment(cert, inputs, inputs$treated, seq_len(n))
}

capture_identity_indicator <- function(value) {
  ledgr_indicator(
    id = "captured_scale",
    fn = function(window) tail(window$close, 1L) * value,
    series_fn = function(bars, params) bars$close * value,
    requires_bars = 1L
  )
}

capture_identity_def <- function(indicator) {
  list(id = indicator$id, fn = indicator$fn, series_fn = indicator$series_fn, requires_bars = indicator$requires_bars,
       stable_after = indicator$stable_after, params = indicator$params)
}

testthat::test_that("an indicator definition refuses invalid IDs, functions, widths, params and unstable payloads", {
  ledgr_test_claim("LCL-1710", block = "LTB-1710", rule = "contract-context-indicator-computation", kind = "negative")
  good <- ledgr:::ledgr_indicator(id = "good_indicator", fn = function(window) mean(window$close), requires_bars = 2L,
                                  params = list(n = 2, label = "stable"))
  testthat::expect_s3_class(good, "ledgr_indicator")
  testthat::expect_identical(good$stable_after, good$requires_bars)
  # Class chains and messages recorded on the pin (fixtures/features/refusals.csv).
  ledgr_test_expect_refusal("features", "indicator_time_param",
    ledgr:::ledgr_indicator(id = "bad_indicator", fn = function(window) mean(window$close), requires_bars = 2L,
                            params = list(loaded_at = Sys.time())))
  ledgr_test_expect_refusal("features", "indicator_stable_after",
    ledgr:::ledgr_indicator(id = "bad_stable", fn = function(window) mean(window$close), requires_bars = 3L,
                            stable_after = 2L))
  good_fn <- function(window) 1
  ledgr_test_expect_refusal("features", "indicator_empty_id", ledgr_indicator("", good_fn, 1))
  ledgr_test_expect_refusal("features", "indicator_fn_not_function", ledgr_indicator("x", 1, 1))
  ledgr_test_expect_refusal("features", "indicator_na_width", ledgr_indicator("x", good_fn, NA_real_))
  ledgr_test_expect_refusal("features", "indicator_zero_width", ledgr_indicator("x", good_fn, 0))
  ledgr_test_expect_refusal("features", "indicator_params_atomic", ledgr_indicator("x", good_fn, 1, params = 1))
  ledgr_test_expect_refusal("features", "indicator_params_unnamed", ledgr_indicator("x", good_fn, 1, params = list(1)))
  ledgr_test_expect_refusal("features", "indicator_superassignment", ledgr_indicator("x", function(window) {
    x <<- 1
    1
  }, 1))

  # The identity helpers refuse what they cannot hash deterministically.
  ledgr_test_expect_refusal("features", "signature_not_function", ledgr:::ledgr_static_function_signature(1))
  sig <- ledgr:::ledgr_static_function_signature(function(x) x + 1)
  testthat::expect_true(all(c("body", "formals", "environment_name") %in% names(sig)))
  testthat::expect_identical(ledgr:::ledgr_stable_payload(factor("a")), "a")
  testthat::expect_identical(names(ledgr:::ledgr_stable_payload(data.frame(a = 1, b = "x"))), c("a", "b"))
  ledgr_test_expect_refusal("features", "payload_date", ledgr:::ledgr_stable_payload(as.Date("2020-01-01")))
  ledgr_test_expect_refusal("features", "payload_environment", ledgr:::ledgr_stable_payload(new.env()))
  ledgr_test_expect_refusal("features", "payload_infinite", ledgr:::ledgr_stable_payload(Inf))
  ledgr_test_expect_refusal("features", "payload_call", ledgr:::ledgr_stable_payload(quote(runif(1))))
  ledgr_test_expect_refusal("features", "function_fingerprint_not_function", ledgr:::ledgr_function_fingerprint(1))
  ledgr_test_expect_refusal("features", "function_fingerprint_time", ledgr:::ledgr_function_fingerprint(function() Sys.time()))
  ledgr_test_expect_refusal("features", "indicator_fingerprint_list", ledgr:::ledgr_indicator_fingerprint(list()))

  # The registry refuses malformed registrations and lookups.
  ledgr_test_expect_refusal("features", "register_not_indicator", ledgr_indicator_register(1))
  ledgr_test_expect_refusal("features", "register_empty_name", ledgr_indicator_register(ledgr_ind_sma(2), name = ""))
  ledgr_test_expect_refusal("features", "register_na_overwrite",
                            ledgr_indicator_register(ledgr_ind_sma(2), name = "coverage_sma_2", overwrite = NA))
  ledgr_test_expect_refusal("features", "get_empty_name", ledgr_indicator_get(""))
  ledgr_test_expect_refusal("features", "list_empty_pattern", ledgr_indicator_list(""))
  # A missing name's message lists the registry, so that lookup runs on the
  # registry as the package's load hook fills it (the state the pin recorded
  # in a fresh session); the session's registry is put back afterwards.
  ns <- asNamespace("ledgr")
  registry <- get(".ledgr_indicator_registry", envir = ns)
  saved <- as.list(registry, all.names = TRUE)
  withr::defer({
    rm(list = ls(registry, all.names = TRUE), envir = registry)
    list2env(saved, envir = registry)
  })
  rm(list = ls(registry, all.names = TRUE), envir = registry)
  for (step in as.list(body(get(".onLoad", envir = ns)))) {
    # Under covr each statement is wrapped in a counter (helper-fold-probe.R).
    if (ledgr_test_probe_is_covr_trace(step)) step <- step[[3L]][[3L]]
    if (is.call(step) && identical(step[[1L]], as.name("ledgr_indicator_register"))) eval(step, ns)
  }
  ledgr_test_expect_refusal("features", "get_missing", ledgr_indicator_get("missing_coverage_indicator"))
})

testthat::test_that("the purity scan refuses a non-deterministic call in fn or series_fn", {
  ledgr_test_claim("LCL-1711", block = "LTB-1711", rule = "contract-context-indicator-computation", kind = "negative")
  ledgr_test_expect_refusal("features", "purity_fn",
    ledgr:::ledgr_indicator(id = "bad_fn", fn = function(window) Sys.time(), requires_bars = 1L))
  ledgr_test_expect_refusal("features", "purity_series_fn",
    ledgr:::ledgr_indicator(id = "bad_series_fn", fn = function(window) mean(window$close),
                            series_fn = function(bars, params) Sys.time(), requires_bars = 1L))
})

testthat::test_that("parameter references are accepted only in built-in scalar tuning arguments within integer range", {
  ledgr_test_claim("LCL-1712", block = "LTB-1712", rule = "contract-context-indicator-computation", kind = "reference")
  ref <- ledgr_param("fast_n")
  testthat::expect_s3_class(ref, "ledgr_param_ref")
  testthat::expect_identical(ref$name, "fast_n")
  testthat::expect_true(any(grepl("fast_n", utils::capture.output(print(ref)), fixed = TRUE)))
  testthat::expect_error(ledgr_param(character()), class = "ledgr_invalid_param_reference")
  testthat::expect_error(ledgr_param(""), class = "ledgr_invalid_param_reference")

  sma <- ledgr_ind_sma(ledgr_param("fast_n"))
  testthat::expect_s3_class(sma, "ledgr_parameterized_indicator")
  testthat::expect_s3_class(ledgr_ind_ema(ledgr_param("ema_n")), "ledgr_parameterized_indicator")
  testthat::expect_s3_class(ledgr_ind_rsi(ledgr_param("rsi_n")), "ledgr_parameterized_indicator")
  testthat::expect_s3_class(ledgr_ind_returns(ledgr_param("ret_n")), "ledgr_parameterized_indicator")
  testthat::expect_error(ledgr_feature_id(sma), class = "ledgr_unresolved_feature_id")
  testthat::expect_error(ledgr_feature_id(list(sma)), class = "ledgr_unresolved_feature_id")
  testthat::expect_error(
    ledgr_indicator(id = "custom_param", fn = function(window) tail(window$close, 1), requires_bars = 1L,
                    params = list(n = ledgr_param("n"))),
    class = "ledgr_unsupported_param_placement"
  )

  too_large <- .Machine$integer.max + 1
  for (constructor in list(ledgr_ind_sma, ledgr_ind_ema, ledgr_ind_rsi, ledgr_ind_returns)) {
    testthat::expect_error(constructor(too_large), class = "ledgr_invalid_args")
  }
})

testthat::test_that("the indicator registry registers, finds, lists and removes, and never overwrites silently", {
  ledgr_test_claim("LCL-1713", block = "LTB-1713", rule = "contract-context-indicator-computation", kind = "reference")
  local({
    ledgr_indicator_register(ledgr_ind_sma(2), "test_sma_2", overwrite = TRUE)
    fetched <- ledgr_indicator_get("test_sma_2")
    testthat::expect_s3_class(fetched, "ledgr_indicator")
    testthat::expect_identical(fetched$id, "sma_2")
    testthat::expect_true("test_sma_2" %in% ledgr_indicator_list("^test_"))
    testthat::expect_error(ledgr_indicator_get("missing_indicator"), class = "ledgr_invalid_args")
  })
  local({
    name <- "test_registry_remove"
    ledgr_indicator_remove(name, missing_ok = TRUE)
    on.exit(ledgr_indicator_remove(name, missing_ok = TRUE), add = TRUE)
    ledgr_indicator_register(ledgr_indicator(id = name, fn = function(window) mean(window$close), requires_bars = 2L))
    testthat::expect_true(name %in% ledgr_indicator_list("^test_registry_remove$"))
    testthat::expect_true(ledgr_indicator_remove(name))
    testthat::expect_false(name %in% ledgr_indicator_list("^test_registry_remove$"))
    testthat::expect_error(ledgr_indicator_get(name), class = "ledgr_invalid_args")
  })

  # The same definition registers again silently; a different one refuses
  # with a message naming the way out, and overwrite = TRUE replaces it.
  name <- "test_registry_duplicate"
  ind_a <- ledgr_indicator(id = "registry_dup_a", fn = function(window) mean(window$close), requires_bars = 2L,
                           params = list(kind = "a"))
  ind_b <- ledgr_indicator(id = "registry_dup_b", fn = function(window) sum(window$close), requires_bars = 2L,
                           params = list(kind = "b"))
  ledgr_indicator_register(ind_a, name, overwrite = TRUE)
  testthat::expect_silent(ledgr_indicator_register(ind_a, name))
  err <- testthat::capture_error(ledgr_indicator_register(ind_b, name))
  testthat::expect_s3_class(err, "ledgr_invalid_args")
  testthat::expect_match(conditionMessage(err), "already registered", fixed = TRUE)
  testthat::expect_match(conditionMessage(err), "Existing registration is unchanged", fixed = TRUE)
  testthat::expect_match(conditionMessage(err), "overwrite = TRUE", fixed = TRUE)
  testthat::expect_match(conditionMessage(err), "distinct indicator id/name", fixed = TRUE)
  testthat::expect_silent(ledgr_indicator_register(ind_b, name, overwrite = TRUE))

  missing <- "test_registry_missing"
  ledgr_indicator_remove(missing, missing_ok = TRUE)
  testthat::expect_false(ledgr_indicator_remove(missing, missing_ok = TRUE))
  testthat::expect_error(ledgr_indicator_remove(missing, missing_ok = FALSE), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_indicator_remove(character()), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_indicator_remove(missing, missing_ok = NA), class = "ledgr_invalid_args")
})

testthat::test_that("equal direct captures give equal fingerprints at every identity layer and changed ones do not", {
  ledgr_test_claim("LCL-1714", block = "LTB-1714", rule = "contract-context-indicator-computation", kind = "invariant")
  one_a <- capture_identity_indicator(1)
  one_b <- capture_identity_indicator(1)
  two <- capture_identity_indicator(2)
  indicator_fingerprints <- vapply(list(one_a, one_b, two), ledgr:::ledgr_indicator_fingerprint, character(1))
  testthat::expect_identical(indicator_fingerprints[[1L]], indicator_fingerprints[[2L]])
  testthat::expect_false(identical(indicator_fingerprints[[1L]], indicator_fingerprints[[3L]]))
  defs <- lapply(list(one_a, one_b, two), capture_identity_def)
  def_fingerprints <- vapply(defs, ledgr:::ledgr_feature_def_fingerprint, character(1))
  testthat::expect_identical(def_fingerprints[[1L]], def_fingerprints[[2L]])
  testthat::expect_false(identical(def_fingerprints[[1L]], def_fingerprints[[3L]]))
  active_fingerprints <- vapply(defs, ledgr:::ledgr_active_feature_fingerprint, character(1))
  testthat::expect_identical(active_fingerprints[[1L]], active_fingerprints[[2L]])
  testthat::expect_false(identical(active_fingerprints[[1L]], active_fingerprints[[3L]]))
  testthat::expect_false(identical(ledgr:::ledgr_feature_set_hash(def_fingerprints[[1L]]),
                                   ledgr:::ledgr_feature_set_hash(def_fingerprints[[3L]])))

  # A captured function enters by its own identity, not its captures.
  make_indicator <- function(scale) {
    helper <- (function(value) function(x) x * value)(scale)
    ledgr_indicator(id = "captured_helper", fn = function(window) helper(tail(window$close, 1L)), requires_bars = 1L)
  }
  testthat::expect_identical(ledgr:::ledgr_indicator_fingerprint(make_indicator(1)),
                             ledgr:::ledgr_indicator_fingerprint(make_indicator(2)))

  # series_fn is part of the fingerprint.
  series_a <- ledgr_indicator(id = "series_fingerprint", fn = function(window) tail(window$close, 1),
                              series_fn = function(bars, params) bars$close, requires_bars = 1L)
  series_b <- ledgr_indicator(id = "series_fingerprint", fn = function(window) tail(window$close, 1),
                              series_fn = function(bars, params) bars$close * 2, requires_bars = 1L)
  testthat::expect_true(is.function(series_a$series_fn))
  testthat::expect_false(identical(ledgr:::ledgr_indicator_fingerprint(series_a),
                                   ledgr:::ledgr_indicator_fingerprint(series_b)))
})

testthat::test_that("atomic and list captures are accepted and an environment capture refuses as non-deterministic", {
  ledgr_test_claim("LCL-1715", block = "LTB-1715", rule = "contract-context-indicator-computation", kind = "negative")
  captured_list <- list(scale = 2, label = "stable")
  list_indicator <- ledgr_indicator(id = "captured_list",
                                    fn = function(window) tail(window$close, 1L) * captured_list$scale,
                                    requires_bars = 1L)
  testthat::expect_match(ledgr:::ledgr_indicator_fingerprint(list_indicator), "^[0-9a-f]{64}$")
  captured_environment <- new.env(parent = emptyenv())
  captured_environment$scale <- 2
  environment_indicator <- ledgr_indicator(id = "captured_environment",
                                           fn = function(window) tail(window$close, 1L) * captured_environment$scale,
                                           requires_bars = 1L)
  ledgr_test_expect_refusal("features", "capture_environment_indicator",
                            ledgr:::ledgr_indicator_fingerprint(environment_indicator))
  ledgr_test_expect_refusal("features", "capture_environment_definition",
                            ledgr:::ledgr_feature_def_fingerprint(capture_identity_def(environment_indicator)))
})

testthat::test_that("a CSV adapter's identity is its params data_hash, and a CSV label alone authorizes nothing", {
  ledgr_test_claim("LCL-1716", block = "LTB-1716", rule = "contract-context-indicator-computation", kind = "invariant")
  make_csv <- function(values) {
    path <- tempfile(fileext = ".csv")
    utils::write.csv(data.frame(ts_utc = c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"), instrument_id = "AAA",
                                signal = values), path, row.names = FALSE)
    path
  }
  plain_path <- make_csv(c(1.5, 2.25))
  missing_path <- make_csv(c(1.5, NA_real_))
  on.exit(unlink(c(plain_path, missing_path)), add = TRUE)
  plain <- ledgr_adapter_csv(plain_path, value_col = "signal", id = "csv_signal")
  missing <- ledgr_adapter_csv(missing_path, value_col = "signal", id = "csv_signal")
  plain_fingerprint <- ledgr:::ledgr_indicator_fingerprint(plain)
  missing_fingerprint <- ledgr:::ledgr_indicator_fingerprint(missing)
  testthat::expect_identical(plain_fingerprint, ledgr:::ledgr_indicator_fingerprint(plain))
  testthat::expect_false(identical(plain_fingerprint, missing_fingerprint))

  # Editing the captured values does not move the identity: data_hash does.
  changed_capture <- ledgr_adapter_csv(missing_path, value_col = "signal", id = "csv_signal")
  captured_values <- environment(changed_capture$fn)$values
  captured_values[] <- c(99.75, -3.5)
  environment(changed_capture$fn)$values <- captured_values
  testthat::expect_identical(ledgr:::ledgr_indicator_fingerprint(changed_capture), missing_fingerprint)

  values <- c(1.5, NA_real_)
  labelled_only <- ledgr_indicator(id = "csv_signal", fn = function(window) values[[1L]], requires_bars = 1L,
                                   params = list(adapter = "csv", data_hash = missing$params$data_hash),
                                   source = "custom")
  testthat::expect_error(ledgr:::ledgr_indicator_fingerprint(labelled_only), class = "ledgr_config_non_deterministic")
})

testthat::test_that("the R adapter wraps a function into an indicator with that function's value, and refuses a missing package", {
  ledgr_test_claim("LCL-1717", block = "LTB-1739", rule = "contract-context-indicator-computation", kind = "reference")
  ind <- ledgr:::ledgr_adapter_r(base::mean, id = "mean_close", requires_bars = 3L)
  testthat::expect_s3_class(ind, "ledgr_indicator")
  window <- data.frame(ts_utc = sprintf("2020-01-%02dT00:00:00Z", 1:3), instrument_id = rep("TEST_A", 3),
                       open = c(1, 2, 3), high = c(1, 2, 3), low = c(1, 2, 3), close = c(1, 2, 3),
                       volume = c(1, 1, 1), stringsAsFactors = FALSE)
  testthat::expect_equal(ind$fn(window), 2)
  testthat::expect_error(ledgr:::ledgr_adapter_r("NotAPkg::Nope", id = "bad", requires_bars = 1L),
                         class = "ledgr_invalid_args")
})

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a package function named by string through the R adapter feeds a durable run with finite values", {
  ledgr_test_claim("LCL-1739", block = "LTB-1717", rule = "contract-context-indicator-computation", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "reused_lookup",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  # Every instrument's value is finite after warmup.
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snap <- ledgr_snapshot_from_df(ledgr_test_compact_bars(n_pulses = 16L), db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  seen <- new.env(parent = emptyenv())
  ledgr_test_run(
    snapshot = snap,
    strategy = function(ctx, params) {
      values <- ctx[[params$feature]]
      seen$finite <- is.finite(values)
      ledgr_strategy_result(ctx$flat(), finite = is.finite(values))
    },
    strategy_params = list(feature = "test_ttr_rsi"),
    universe = c("TEST_A", "TEST_B"),
    start = "2020-01-01",
    end = "2020-01-16",
    features = list(ledgr_adapter_r("TTR::RSI", id = "test_ttr_rsi", requires_bars = 15L, n = 14L)),
    db_path = db_path,
    cost_model = ledgr_cost_zero(),
    asset_state = list(finite = NA)
  )
  testthat::expect_setequal(names(seen$finite), c("TEST_A", "TEST_B"))
  testthat::expect_true(all(seen$finite))
})

testthat::test_that("the CSV adapter looks values up by time and instrument and returns typed NA with a warning for a missing key", {
  ledgr_test_claim("LCL-1718", block = "LTB-1740", rule = "contract-context-indicator-computation", kind = "reference")
  window <- data.frame(ts_utc = "2020-01-02T00:00:00Z", instrument_id = "TEST_A", open = 1, high = 1, low = 1,
                       close = 1, volume = 1, stringsAsFactors = FALSE)
  csv_adapter <- function(signal) {
    path <- tempfile(fileext = ".csv")
    utils::write.csv(data.frame(ts_utc = c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z")[seq_along(signal)],
                                instrument_id = "TEST_A", signal = signal, stringsAsFactors = FALSE),
                     path, row.names = FALSE)
    on.exit(unlink(path), add = TRUE)
    ledgr:::ledgr_adapter_csv(csv_path = path, value_col = "signal", id = "csv_signal")
  }
  testthat::expect_equal(csv_adapter(c(0.1, 0.2))$fn(window), 0.2)
  # A key with no row reads NA_real_ with a warning, also for a text column.
  testthat::expect_warning(result <- csv_adapter(0.1)$fn(window), "No CSV value")
  testthat::expect_true(is.na(result))
  testthat::expect_warning(result <- csv_adapter("alpha")$fn(window), "No CSV value")
  testthat::expect_true(is.double(result))
  testthat::expect_true(is.na(result))
})

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a run's strategy reads the CSV adapter's value for each instrument", {
  ledgr_test_claim("LCL-1740", block = "LTB-1718", rule = "contract-context-indicator-computation", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "feat_value_perturbed",
                              "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  csv_path <- tempfile(fileext = ".csv")
  on.exit(unlink(c(db_path, csv_path)), add = TRUE)
  bars <- ledgr_test_compact_bars()
  csv_df <- data.frame(ts_utc = vapply(bars$ts_utc, ledgr_iso_utc, character(1)), instrument_id = bars$instrument_id,
                       signal = seq_len(nrow(bars)) / 100, stringsAsFactors = FALSE)
  utils::write.csv(csv_df, csv_path, row.names = FALSE)
  snap <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  seen <- new.env(parent = emptyenv())
  ledgr_test_run(
    snapshot = snap,
    strategy = function(ctx, params) {
      values <- ctx[[params$feature]]
      seen$values <- values
      ledgr_strategy_result(ctx$flat(), values = values)
    },
    strategy_params = list(feature = "test_csv_signal"),
    universe = c("TEST_A", "TEST_B"),
    start = "2020-01-01",
    end = "2020-01-06",
    features = list(ledgr_adapter_csv(csv_path = csv_path, value_col = "signal", id = "test_csv_signal")),
    db_path = db_path,
    cost_model = ledgr_cost_zero(),
    asset_state = list(values = NA_real_)
  )
  testthat::expect_setequal(names(seen$values), c("TEST_A", "TEST_B"))
  last_rows <- bars$ts_utc == max(bars$ts_utc)
  last_keys <- paste(vapply(bars$ts_utc[last_rows], ledgr_iso_utc, character(1)), bars$instrument_id[last_rows],
                     sep = "||")
  expected_key <- paste(csv_df$ts_utc, csv_df$instrument_id, sep = "||")
  testthat::expect_equal(unname(seen$values[c("TEST_A", "TEST_B")]), csv_df$signal[match(last_keys, expected_key)])
})

testthat::test_that("series_fn output is used once in place of fn and must be numeric, aligned and finite after warmup", {
  ledgr_test_claim("LCL-1719", block = "LTB-1719", rule = "contract-context-indicator-computation", kind = "reference")
  local({
    bars <- computation_bars("AAA", "2020-01-01 00:00:00", n = 6)
    calls <- new.env(parent = emptyenv())
    calls$fn <- 0L
    calls$series_fn <- 0L
    def <- list(
      id = "series_path", requires_bars = 2L, stable_after = 2L,
      fn = function(window) {
        calls$fn <- calls$fn + 1L
        tail(window$close, 1)
      },
      series_fn = function(bars, params = list()) {
        calls$series_fn <- calls$series_fn + 1L
        bars$close
      },
      params = list()
    )
    values <- live_feature_series(bars, def)
    testthat::expect_identical(calls$series_fn, 1L)
    testthat::expect_identical(calls$fn, 0L)
    testthat::expect_true(is.na(values[[1]]))
    testthat::expect_equal(values[-1], bars$close[-1])
  })

  bars <- computation_bars("AAA", "2020-01-01 00:00:00", n = 4)
  base_def <- list(id = "bad_series", requires_bars = 2L, stable_after = 2L,
                   fn = function(window) tail(window$close, 1), params = list())
  with_series <- function(series_fn) {
    def <- base_def
    def$series_fn <- series_fn
    def
  }
  testthat::expect_error(live_feature_series(bars, with_series(function(bars, params = list()) bars$close[-1])),
                         "expected 4", fixed = TRUE)
  testthat::expect_error(live_feature_series(bars, with_series(function(bars, params = list()) as.character(bars$close))),
                         "non-numeric", fixed = TRUE)
  testthat::expect_error(live_feature_series(bars, with_series(function(bars, params = list()) c(NA_real_, 1, Inf, 2))),
                         "infinite", fixed = TRUE)
  # Warmup Inf and NaN normalize to NA_real_; post-warmup NaN refuses.
  values <- live_feature_series(bars, with_series(function(bars, params = list()) c(Inf, 1, 2, 3)))
  testthat::expect_true(is.na(values[[1]]))
  testthat::expect_equal(values[-1], c(1, 2, 3))
  values <- live_feature_series(bars, with_series(function(bars, params = list()) c(NaN, 1, 2, 3)))
  testthat::expect_true(is.na(values[[1]]))
  testthat::expect_false(is.nan(values[[1]]))
  testthat::expect_error(live_feature_series(bars, with_series(function(bars, params = list()) c(NA_real_, 1, NaN, 3))),
                         "NaN outside", fixed = TRUE)
  # Post-warmup NA is accepted and a later finite value recovers.
  values <- live_feature_series(bars, with_series(function(bars, params = list()) c(NA_real_, 1, NA_real_, 3)))
  testthat::expect_identical(values, c(NA_real_, 1, NA_real_, 3))
})

indicator_history_bars <- function(n = 80L, hostile = FALSE) {
  x <- seq_len(n)
  close <- 100 + cumsum(sin(x / 3) + cos(x / 7) / 2)
  if (isTRUE(hostile)) {
    # A 1e6-to-1 level shift: drift that is invisible on a smooth path
    # becomes visible, and retained state cannot hide behind small values.
    close <- ifelse(x <= n %/% 2, 1e6 + 1e4 * sin(x / 2), 1 + abs(sin(x / 3)))
  }
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (x - 1L),
    instrument_id = "AAA",
    open = c(close[[1L]], close[-n]),
    high = close * 1.01 + 0.05,
    low = close * 0.99 - 0.05,
    close = close,
    volume = 1000 + 100 * (x %% 7),
    stringsAsFactors = FALSE
  )
}

indicator_history_variant_args <- function(variant) {
  switch(variant, default = list(), "maType=SMA" = list(maType = "SMA"), "maType=EMA" = list(maType = "EMA"),
         "wilder=TRUE" = list(wilder = TRUE), stop("unknown catalogue variant"))
}

indicator_history_ttr_args <- function(family) {
  if (identical(family, "MACD")) return(list(nFast = 3L, nSlow = 6L, nSig = 3L))
  list(n = 5L)
}

indicator_history_ttr_input <- function(required_fields) {
  switch(required_fields, "close" = "close", "high,low" = "hl", "high,low,close" = "hlc",
         "high,low,close,volume" = "hlcv", stop("unknown input shape"))
}

# The catalogue row's public constructor at width 5 (MACD 3/6/3).
indicator_history_catalogue_indicator <- function(row) {
  if (identical(row$source, "ledgr")) {
    constructor <- switch(row$family, sma = ledgr_ind_sma, ema = ledgr_ind_ema, rsi = ledgr_ind_rsi,
                          returns = ledgr_ind_returns)
    return(constructor(5L))
  }
  do.call(ledgr_ind_ttr, c(
    list(row$family, input = indicator_history_ttr_input(row$required_fields),
         output = if (identical(row$output, "value")) NULL else row$output),
    indicator_history_ttr_args(row$family),
    indicator_history_variant_args(row$variant)
  ))
}

indicator_history_width <- function(row) {
  args <- c(list(n = 5L), list(nFast = 3L, nSlow = 6L, nSig = 3L))
  as.integer(eval(parse(text = row$width), envir = args))
}

# Catalogue rows, contradictions, defaults and one availability run.
# ledgr-test-profile: review
testthat::test_that("indicator history declarations are exact catalogue rows, refuse contradictions and default to history-dependent", {
  ledgr_test_claim("LCL-0301", block = "LTB-0307", rule = "contract-context-indicator-computation", kind = "reference",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
                              "fault_before_append", "feat_value_perturbed", "reused_lookup",
                              "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  catalogue <- ledgr:::ledgr_indicator_history_catalogue()
  testthat::expect_identical(sort(unique(catalogue$family[catalogue$source == "TTR"]), method = "radix"),
                             sort(ledgr_ind_ttr_warmup_rules()$ttr_fn, method = "radix"))
  testthat::expect_false(anyDuplicated(catalogue[, c("source", "family", "output", "variant")]) > 0L)

  # Every catalogue row is constructible from its public constructor and the
  # constructed declarations are exactly that row.
  for (i in seq_len(nrow(catalogue))) {
    row <- catalogue[i, , drop = FALSE]
    label <- paste(row$source, row$family, row$output, row$variant)
    indicator <- indicator_history_catalogue_indicator(row)
    testthat::expect_identical(indicator$history_class, row$history_class, info = label)
    testthat::expect_identical(indicator$history_source, "catalogue", info = label)
    testthat::expect_identical(paste(indicator$required_fields, collapse = ","), row$required_fields, info = label)
    testthat::expect_identical(indicator$input_carry, row$input_carry, info = label)
    testthat::expect_identical(indicator$requires_bars, indicator_history_width(row), info = label)
    testthat::expect_identical(indicator$gap_contract,
                               if (identical(row$history_class, "bounded")) "strict_window" else NULL, info = label)
    testthat::expect_identical(indicator$tolerance, 0, info = label)
  }

  # Contradictions and invalid declarations refuse with classed conditions.
  window_mean <- function(window) mean(window$close)
  testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, gap_contract = "strict_window",
                                         history_class = "history_dependent"),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_error(ledgr_indicator("bad", window_mean, 3L, stable_after = 2L, history_class = "bounded"),
                         class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_indicator("bad", window_mean, 0L, history_class = "bounded"), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, history_class = "recursive"),
                         class = "ledgr_invalid_indicator_declaration")
  for (fields in list("adj_close", character(), c("close", "close"), NA_character_)) {
    testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, required_fields = fields),
                           class = "ledgr_invalid_indicator_declaration")
  }
  testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, tolerance = -1),
                         class = "ledgr_invalid_indicator_declaration")
  testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, history_class = "bounded", tolerance = 1e-8),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_error(ledgr_indicator("bad", window_mean, 2L, series_fn = function(bars, params) bars$close,
                                         tolerance = 1e-8),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_error(ledgr_ind_ttr("EMA", input = "close", n = 5L, history_class = "bounded"),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_error(ledgr_ind_ttr("SMA", input = "close", n = 5L, tolerance = 1e-8),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_identical(ledgr_ind_ttr("SMA", input = "close", n = 5L, history_class = "bounded")$history_source,
                             "catalogue")

  # Undeclared custom definitions are disclosed as history-dependent; bounded
  # is declared, never inferred, even for a function that is in fact bounded.
  undeclared <- ledgr_indicator("custom_mean", window_mean, 2L)
  testthat::expect_identical(undeclared$history_class, "history_dependent")
  testthat::expect_identical(undeclared$history_source, "default")
  testthat::expect_identical(undeclared$required_fields, c("open", "high", "low", "close"))
  testthat::expect_null(undeclared$gap_contract)
  testthat::expect_true(any(grepl("History class: history_dependent (default for an undeclared definition)",
                                  utils::capture.output(print(undeclared)), fixed = TRUE)))
  strict <- ledgr_indicator("custom_strict", window_mean, 2L, gap_contract = "strict_window")
  declared <- ledgr_indicator("custom_bounded", window_mean, 2L, history_class = "bounded",
                              required_fields = c("close", "high"))
  testthat::expect_identical(strict$history_class, "bounded")
  testthat::expect_identical(declared$gap_contract, "strict_window")
  testthat::expect_identical(declared$required_fields, c("high", "close"))
  testthat::expect_identical(declared$history_source, "declared")

  # Unregistered TTR forms follow the custom rules, not the catalogue.
  unregistered <- list(
    ledgr_ind_ttr("RSI", input = "close", n = 5L, maType = "WMA"),
    ledgr_ind_ttr("SMA", input = "close", n = 5L, requires_bars = 6L),
    ledgr_ind_ttr("EMA", input = "close", n = 5L, wilder = 1),
    ledgr_ind_ttr("DEMA", input = "close", n = 5L, requires_bars = 10L),
    ledgr_ind_ttr("runMean", input = "close", n = 5L, cumulative = TRUE)
  )
  for (indicator in unregistered) {
    testthat::expect_identical(indicator$history_class, "history_dependent", info = indicator$id)
    testthat::expect_identical(indicator$history_source, "default", info = indicator$id)
    testthat::expect_identical(indicator$input_carry, "eligible", info = indicator$id)
  }
  declared_ttr <- ledgr_ind_ttr("SMA", input = "close", n = 5L, requires_bars = 6L, history_class = "bounded",
                                tolerance = 1e-10)
  testthat::expect_identical(declared_ttr$history_source, "declared")
  testthat::expect_identical(declared_ttr$tolerance, 1e-10)
  testthat::expect_identical(ledgr_ind_ttr("EMA", input = "close", n = 5L, wilder = FALSE)$history_source, "catalogue")

  # Existing constructors stay usable and no convergence field exists.
  testthat::expect_s3_class(ledgr_indicator("plain", window_mean, 2L), "ledgr_indicator")
  testthat::expect_false(any(grepl("converg", names(undeclared))))

  # Required-field admission tests only declared fields and names each
  # blocking field.
  fields <- list(open = c(1, NA, 3, 4, 5), high = c(1, 2, 3, NA, 5), low = c(1, 2, 3, 4, 5),
                 close = c(1, 2, NA, 4, NA), volume = c(NA, 2, 3, 4, 5))
  close_only <- ledgr:::ledgr_history_required_field_admission(fields, "close")
  testthat::expect_identical(close_only$available, c(TRUE, TRUE, FALSE, TRUE, FALSE))
  testthat::expect_identical(close_only$blocking_field, c("", "", "close", "", "close"))
  hlc <- ledgr:::ledgr_history_required_field_admission(fields, c("close", "high", "low"))
  testthat::expect_identical(hlc$available, c(TRUE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(hlc$blocking_field, c("", "", "close", "high", "close"))
  all_fields <- ledgr:::ledgr_history_required_field_admission(fields, c("open", "high", "low", "close", "volume"))
  testthat::expect_identical(all_fields$blocking_field, c("volume", "open", "close", "high", "close"))
  testthat::expect_error(ledgr:::ledgr_history_required_field_admission(fields["close"], "high"),
                         class = "ledgr_invalid_feature_input")

  # In an availability run the undeclared definition restarts its segment
  # after session 3, which has no bar, and warms up again.
  snapshot <- availability_runtime_fixture(days = 6L, bar_days = c(1L, 2L, 4L, 5L, 6L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$observed <- character()
  run <- ledgr_run(ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) {
      value <- ctx[["custom_mean"]][["AAA"]]
      observed <- if (is.na(value)) "NA" else format(value, digits = 17)
      seen$observed <- c(seen$observed, observed)
      ledgr_strategy_result(ctx$hold(), observed = observed)
    },
    features = list(undeclared), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
    history_policy = ledgr_history_policy(price_carry = NULL), portfolio_state = list(observed = "")))
  on.exit(close(run), add = TRUE)
  testthat::expect_identical(seen$observed, c("NA", "101.5", "NA", "NA", "104.5", "105.5"))
})

# Recomputes every catalogue row on two 80-row fixtures, prefix by prefix.
# ledgr-test-profile: review
testthat::test_that("every catalogue row is prefix-invariant on hostile fixtures, bounded rows window-exact and dependent rows stateful", {
  ledgr_test_claim("LCL-0301", block = "LTB-0308", rule = "contract-context-indicator-computation", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  catalogue <- ledgr:::ledgr_indicator_history_catalogue()
  fixtures <- list(smooth = indicator_history_bars(80L), hostile = indicator_history_bars(80L, hostile = TRUE))
  scaled <- function(a, b) abs(a - b) / pmax(1, abs(b))
  for (i in seq_len(nrow(catalogue))) {
    row <- catalogue[i, , drop = FALSE]
    label <- paste(row$source, row$family, row$output, row$variant)
    indicator <- indicator_history_catalogue_indicator(row)
    width <- indicator$requires_bars
    state_delta <- 0
    for (fixture_name in names(fixtures)) {
      bars <- fixtures[[fixture_name]]
      n <- nrow(bars)
      # Computed on the live calculation, bounded to the prefix 1..k and to
      # the window k - width + 1..k.
      full <- indicator_bars_feature_values(bars, indicator)
      for (k in unique(c(seq.int(indicator$stable_after, n, by = 7L), n))) {
        prefix <- indicator_bars_feature_values(bars, indicator, to = k)
        testthat::expect_identical(prefix[[k]], full[[k]], info = paste(label, fixture_name, "exact prefix invariance at", k))
        window <- indicator_bars_feature_values(bars, indicator, from = k - width + 1L, to = k)[[k]]
        delta <- scaled(window, full[[k]])
        if (identical(row$history_class, "bounded")) {
          testthat::expect_true(is.finite(delta) && delta <= 1e-4,
                                info = paste(label, fixture_name, "bounded window equals the full series at", k))
        } else if (is.finite(delta)) {
          state_delta <- max(state_delta, delta)
        }
      }
    }
    if (identical(row$history_class, "history_dependent")) {
      testthat::expect_gt(state_delta, 1e-3, label = paste(label, "retained state"))
    }
  }
})

indicator_history_active <- function(indicator) {
  ledgr:::ledgr_active_feature_fingerprint(ledgr:::ledgr_precompute_feature_def_from_indicator(indicator))
}

# One availability run whose stored config is mutated field by field.
# ledgr-test-profile: review
testthat::test_that("rule-4 feature identity binds every calculation-affecting declaration and matches the recorded hashes", {
  ledgr_test_claim("LCL-0302", block = "LTB-0309", rule = "contract-context-indicator-computation", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  window_mean <- function(window) mean(window$close)
  series_mean <- function(bars, params) stats::filter(bars$close, rep(1 / 3, 3), sides = 1)
  make <- function(...) {
    args <- utils::modifyList(list(id = "identity_probe", fn = window_mean, series_fn = series_mean, requires_bars = 3L,
                                   history_class = "bounded", required_fields = "close"), list(...))
    do.call(ledgr_indicator, args)
  }
  base <- make()
  base_active <- indicator_history_active(base)
  carry_excluded <- ledgr:::ledgr_indicator_apply_declarations(base, ledgr:::ledgr_indicator_declare(
    history_class = "bounded", required_fields = "close", input_carry = "excluded", has_series_fn = TRUE,
    history_source = "declared", required_fields_source = "declared"
  ))
  changed <- list(
    history_class = make(history_class = "history_dependent"),
    required_field = make(required_fields = c("close", "volume")),
    window = make(requires_bars = 4L),
    readiness = make(stable_after = 5L),
    tolerance = make(tolerance = 1e-9),
    input_carry = carry_excluded
  )
  for (name in names(changed)) {
    testthat::expect_false(identical(indicator_history_active(changed[[name]]), base_active), info = name)
  }
  # Gap behavior is fully determined by the class: strict windows are
  # bounded and history-dependent definitions restart per segment.
  testthat::expect_identical(ledgr:::ledgr_feature_def_declarations(changed$history_class)$gap_behavior,
                             "segment_restart")
  testthat::expect_identical(ledgr:::ledgr_feature_def_declarations(base)$gap_behavior, "strict_window")
  # The bar-native fingerprint omits the declarations.
  testthat::expect_identical(ledgr:::ledgr_indicator_fingerprint(changed$history_class),
                             ledgr:::ledgr_indicator_fingerprint(base))

  # Display-only metadata does not enter identity.
  same <- list(
    gap_contract_spelling = make(history_class = NULL, gap_contract = "strict_window"),
    source_label = make(source = "TTR"),
    default_fields_spelling = ledgr_indicator("undeclared_probe", window_mean, 3L,
                                              required_fields = c("open", "high", "low", "close"))
  )
  testthat::expect_identical(indicator_history_active(same$gap_contract_spelling), base_active)
  testthat::expect_identical(indicator_history_active(same$source_label), base_active)
  testthat::expect_identical(indicator_history_active(same$default_fields_spelling),
                             indicator_history_active(ledgr_indicator("undeclared_probe", window_mean, 3L)))
  relabelled <- base
  relabelled$history_source <- "catalogue"
  relabelled$required_fields_source <- "default"
  testthat::expect_identical(indicator_history_active(relabelled), base_active)

  # TTR version and algorithm-changing arguments change identity, the TTR
  # version also the bar-native fingerprint.
  ttr <- ledgr_ind_ttr("RSI", input = "close", n = 5L)
  older <- ttr
  older$params$ttr_version <- "0.0.1"
  testthat::expect_false(identical(indicator_history_active(older), indicator_history_active(ttr)))
  testthat::expect_false(identical(ledgr:::ledgr_indicator_fingerprint(older), ledgr:::ledgr_indicator_fingerprint(ttr)))
  testthat::expect_false(identical(indicator_history_active(ledgr_ind_ttr("RSI", input = "close", n = 5L, maType = "SMA")),
                                   indicator_history_active(ttr)))

  # The stored availability config carries exactly the calculation-affecting
  # declarations, so changing one changes config identity.
  snapshot <- availability_runtime_fixture(days = 6L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  golden_bounded <- ledgr_indicator("golden_bounded", function(window) mean(window$close), requires_bars = 3L,
                                    history_class = "bounded", required_fields = "close")
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$hold(),
                                 features = list(ledgr_ind_sma(2L), ledgr_ind_returns(1L), golden_bounded),
                                 cost_model = ledgr_cost_zero())
  bt <- ledgr_run(experiment, run_id = "golden-rule4")
  on.exit(close(bt), add = TRUE)
  stored <- bt$config$features$defs
  ids <- vapply(stored, `[[`, character(1), "id")
  stored_bounded <- stored[[match("golden_bounded", ids)]]
  testthat::expect_identical(
    sort(names(stored_bounded), method = "radix"),
    sort(c("id", "params", "requires_bars", "stable_after", "fingerprint", "gap_contract", "history_class",
           "required_fields", "input_carry", "tolerance"), method = "radix")
  )
  for (field in c("history_class", "required_fields", "input_carry", "tolerance")) {
    mutated <- bt$config
    mutated$features$defs[[match("golden_bounded", ids)]][[field]] <- switch(field,
      history_class = "history_dependent", required_fields = c("close", "volume"), input_carry = "excluded",
      tolerance = 1e-9)
    testthat::expect_false(identical(config_hash(mutated), config_hash(bt$config)), info = field)
  }

  # The recorded rule-4 feature fingerprints, feature set hash and config
  # hash under identity rule 6; the config differs from the pin's only in the
  # retired engine fields (dev/lean_core/parity/evidence/ldg3291/ltb0309_config_diff.txt).
  if (!ledgr_test_in_coverage()) {
    golden <- c(
      sma_20 = indicator_history_active(ledgr_ind_sma(20L)),
      return_5 = indicator_history_active(ledgr_ind_returns(5L)),
      ema_10 = indicator_history_active(ledgr_ind_ema(10L)),
      rsi_14 = indicator_history_active(ledgr_ind_rsi(14L)),
      golden_custom = indicator_history_active(ledgr_indicator("golden_custom", function(window) mean(window$close),
                                                               requires_bars = 3L))
    )
    testthat::expect_identical(golden, c(
      sma_20 = "e12f133395bfadbcd49fb2077ca6e38553d8926dce53f596b0385363636a98e4",
      return_5 = "f8af0b3d73692caef5fe5fae66d4f6a71a946e1cfed5644f9c76d9c784734c4e",
      ema_10 = "5438513a00599cdbebcca04e443f88a672f3ae8191b1753bb08ae586b8ade378",
      rsi_14 = "5a0f277d114d37e0f21d3a252df27657add5826fe5c36459595c7d6dc96ecb78",
      golden_custom = "f31d4b912ffccd148671fe724fb312e6c55c2e743d6df4e5fc67afdfb97749a6"
    ))
    if (identical(as.character(utils::packageVersion("TTR")), "0.24.4")) {
      testthat::expect_identical(indicator_history_active(ledgr_ind_ttr("EMA", input = "close", n = 10L)),
                                 "954ad303c233b3a69f66b10c5e996d3182eab61c6fe60369729239a228886a44")
      testthat::expect_identical(indicator_history_active(ledgr_ind_ttr("RSI", input = "close", n = 14L, maType = "SMA")),
                                 "3d4ac0edf6ee0c7f86be12517be7bbf20a294b24e352c4e105f1c9de4a51f381")
    }
    testthat::expect_identical(bt$config$features$feature_set_hash,
                               "3286cf4679b732aadc8b73f009e4c2f05806a04d92291cd609bfaf27e3cb3ea9")
    testthat::expect_identical(config_hash(bt$config), "b2b42019eec198c31bd00af286e36c534a5dbad889a0a62ca669349f5148eb06")
  }
})

# Builds an availability snapshot for the experiment-level refusal; review profile as the disposition decided.
# ledgr-test-profile: review
testthat::test_that("a custom input_carry = excluded declaration never consumes a carried price and enters rule-4 identity", {
  ledgr_test_claim("LCL-0306", block = "LTB-0314", rule = "contract-context-indicator-computation", kind = "reference")
  ratio <- function(window) window$close[[2L]] / window$close[[1L]] - 1
  make <- function(...) {
    ledgr_indicator("custom_ratio", ratio, requires_bars = 2L, history_class = "bounded", required_fields = "close", ...)
  }
  undeclared <- make()
  declared <- make(input_carry = "excluded")
  testthat::expect_identical(undeclared$input_carry, "eligible")
  testthat::expect_identical(undeclared$input_carry_source, "default")
  testthat::expect_true(any(grepl("Input carry:   eligible (default for an undeclared definition)",
                                  utils::capture.output(print(undeclared)), fixed = TRUE)))
  testthat::expect_identical(declared$input_carry_source, "declared")

  substrate <- indicator_history_substrate(c(10, 11, 12, NA, 14, 15))
  testthat::expect_identical(indicator_feature_values(substrate, undeclared),
                             c(NA, 11 / 10 - 1, 12 / 11 - 1, 12 / 12 - 1, 14 / 12 - 1, 15 / 14 - 1))
  testthat::expect_identical(indicator_feature_values(substrate, declared), c(NA, 11 / 10 - 1, 12 / 11 - 1, NA, NA, 15 / 14 - 1))
  evidence <- ledgr:::ledgr_history_feature_planes(substrate, "AAA", declared)
  testthat::expect_identical(evidence$missing_reason[[4L]], "carried_input_excluded")
  testthat::expect_false(evidence$input_carried[[4L]])

  # The declaration is calculation-affecting identity; spelling out the
  # default is not, and the bar-native fingerprint omits it.
  testthat::expect_false(identical(indicator_history_active(declared), indicator_history_active(undeclared)))
  testthat::expect_identical(indicator_history_active(make(input_carry = "eligible")), indicator_history_active(undeclared))
  testthat::expect_identical(ledgr:::ledgr_indicator_fingerprint(declared), ledgr:::ledgr_indicator_fingerprint(undeclared))

  # Built-ins and registered TTR rows take the family from the catalogue.
  testthat::expect_error(make(input_carry = "sometimes"), class = "ledgr_invalid_indicator_declaration")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_error(ledgr_ind_ttr("ROC", input = "close", n = 2L, input_carry = "excluded"),
                         class = "ledgr_indicator_history_contradiction")
  testthat::expect_identical(
    ledgr_ind_ttr("ROC", input = "close", n = 2L, na.pad = TRUE, input_carry = "excluded")$input_carry_source,
    "declared"
  )
  relabelled <- ledgr_ind_sma(2L)
  relabelled$input_carry <- "excluded"
  relabelled$input_carry_source <- "declared"
  testthat::expect_error(indicator_feature_values(substrate, relabelled), class = "ledgr_indicator_history_contradiction")
  snapshot <- availability_runtime_fixture(days = 4L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) stop("strategy must not run"),
                     features = list(relabelled), cost_model = ledgr_cost_zero()),
    class = "ledgr_indicator_history_contradiction"
  )
})
