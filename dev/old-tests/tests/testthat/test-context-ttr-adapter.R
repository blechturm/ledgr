# TTR adapter (contracts.md#contract-context-ttr-adapter): ledgr_ind_ttr()
# IDs and stored params, actionable constructor refusals, warmup inference for
# every listed rule, input mappings, parity with direct TTR output for every
# rule and documented output (MACD histogram by its derivation), aligned
# warmup NA on short samples, and multi-output bundles as ordinary
# indicators.
#
# Reference: direct TTR output after normalisation (NaN to NA, warmup rows
# masked), the rules table and literal IDs.
# Negative: unsupported functions, inputs, outputs and missing arguments
# refuse with the class chain and message the pin recorded
# (fixtures/features/refusals.csv), each naming the fix.
#
# Not tested here: catalogue declarations and hostile-fixture certification
# (test-context-indicator-computation.R), segment computation of TTR rows
# (test-context-strict-features.R), TTR bundles in feature maps
# (test-strategy-feature-maps.R) and the TTR version in rule-4 identity
# (test-context-indicator-computation.R).

ttr_cases <- function() {
  list(
    list(fn = "RSI", input = "close", output = NULL, args = list(n = 14), requires_bars = 15L, id = "ttr_rsi_14"),
    list(fn = "SMA", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_sma_20"),
    list(fn = "EMA", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_ema_20"),
    list(fn = "ATR", input = "hlc", output = "atr", args = list(n = 20), requires_bars = 21L, id = "ttr_atr_20_atr"),
    list(fn = "MACD", input = "close", output = "macd", args = list(nFast = 12, nSlow = 26, nSig = 9), requires_bars = 34L,
         id = "ttr_macd_12_26_9_macd"),
    list(fn = "WMA", input = "close", output = NULL, args = list(n = 10), requires_bars = 10L, id = "ttr_wma_10"),
    list(fn = "ROC", input = "close", output = NULL, args = list(n = 10), requires_bars = 11L, id = "ttr_roc_10"),
    list(fn = "momentum", input = "close", output = NULL, args = list(n = 10), requires_bars = 11L, id = "ttr_momentum_10"),
    list(fn = "CCI", input = "hlc", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_cci_20"),
    list(fn = "BBands", input = "close", output = "up", args = list(n = 20), requires_bars = 20L, id = "ttr_bbands_20_up"),
    list(fn = "aroon", input = "hl", output = "oscillator", args = list(n = 20), requires_bars = 21L, first_callable = 20L,
         id = "ttr_aroon_20_oscillator"),
    list(fn = "DonchianChannel", input = "hl", output = "mid", args = list(n = 20), requires_bars = 20L,
         id = "ttr_donchianchannel_20_mid"),
    list(fn = "MFI", input = "hlcv", output = NULL, args = list(n = 14), requires_bars = 15L, id = "ttr_mfi_14"),
    list(fn = "CMF", input = "hlcv", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_cmf_20"),
    list(fn = "runMean", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_runmean_20"),
    list(fn = "runSD", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_runsd_20"),
    list(fn = "runVar", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_runvar_20"),
    list(fn = "runMAD", input = "close", output = NULL, args = list(n = 20), requires_bars = 20L, id = "ttr_runmad_20")
  )
}

# Every rule, plus every further documented output of the multi-output rules.
ttr_parity_cases <- function() {
  c(ttr_cases(), list(
    list(fn = "ATR", input = "hlc", output = "tr", args = list(n = 20), requires_bars = 21L, id = "ttr_atr_20_tr"),
    list(fn = "ATR", input = "hlc", output = "trueHigh", args = list(n = 20), requires_bars = 21L, id = "ttr_atr_20_truehigh"),
    list(fn = "ATR", input = "hlc", output = "trueLow", args = list(n = 20), requires_bars = 21L, id = "ttr_atr_20_truelow"),
    list(fn = "MACD", input = "close", output = "signal", args = list(nFast = 12, nSlow = 26, nSig = 9), requires_bars = 34L,
         id = "ttr_macd_12_26_9_signal"),
    list(fn = "MACD", input = "close", output = "histogram", args = list(nFast = 12, nSlow = 26, nSig = 9),
         requires_bars = 34L, id = "ttr_macd_12_26_9_histogram"),
    list(fn = "BBands", input = "close", output = "dn", args = list(n = 20), requires_bars = 20L, id = "ttr_bbands_20_dn"),
    list(fn = "BBands", input = "close", output = "mavg", args = list(n = 20), requires_bars = 20L, id = "ttr_bbands_20_mavg"),
    list(fn = "BBands", input = "close", output = "pctB", args = list(n = 20), requires_bars = 20L, id = "ttr_bbands_20_pctb"),
    list(fn = "aroon", input = "hl", output = "aroonUp", args = list(n = 20), requires_bars = 21L, first_callable = 20L,
         id = "ttr_aroon_20_aroonup"),
    list(fn = "aroon", input = "hl", output = "aroonDn", args = list(n = 20), requires_bars = 21L, first_callable = 20L,
         id = "ttr_aroon_20_aroondn"),
    list(fn = "DonchianChannel", input = "hl", output = "high", args = list(n = 20), requires_bars = 20L,
         id = "ttr_donchianchannel_20_high"),
    list(fn = "DonchianChannel", input = "hl", output = "low", args = list(n = 20), requires_bars = 20L,
         id = "ttr_donchianchannel_20_low")
  ))
}

# MACD's three outputs with percent TRUE and FALSE.
ttr_macd_warmup_cases <- function() {
  unlist(lapply(c("macd", "signal", "histogram"), function(output) {
    lapply(c(TRUE, FALSE), function(percent) {
      args <- list(nFast = 12, nSlow = 26, nSig = 9, percent = percent)
      list(fn = "MACD", input = "close", output = output, percent = percent, args = args, requires_bars = 34L,
           id = ledgr:::ledgr_ttr_default_id("MACD", c("nFast", "nSlow", "nSig"), args, output))
    })
  }), recursive = FALSE)
}

ttr_bars <- function(n = 80L) {
  x <- seq_len(n)
  data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (x - 1L), instrument_id = "AAA", open = 100 + x,
             high = 101 + x, low = 99 + x, close = 100 + x, volume = 1000 + x)
}

ttr_case_label <- function(case) {
  sprintf("%s input=%s output=%s args=%s TTR=%s", case$fn, case$input, if (is.null(case$output)) "<vector>" else case$output,
          paste(sprintf("%s=%s", names(case$args), unlist(case$args, use.names = FALSE)), collapse = ","),
          as.character(utils::packageVersion("TTR")))
}

ttr_indicator <- function(case) do.call(ledgr_ind_ttr, c(list(case$fn, input = case$input, output = case$output), case$args))

ttr_raw_result <- function(bars, case) {
  x <- ledgr:::ledgr_ttr_build_input(bars, case$input)
  ttr_fn <- getExportedValue("TTR", case$fn)
  if (identical(case$input, "hlcv") && case$fn %in% c("MFI", "CMF")) {
    do.call(ttr_fn, c(list(x[, c("High", "Low", "Close"), drop = FALSE], x[, "Volume"]), case$args))
  } else {
    do.call(ttr_fn, c(list(x), case$args))
  }
}

# The case's output column of a direct TTR result; MACD histogram is its
# documented derivation, macd minus signal.
ttr_select_direct <- function(result, case) {
  if (is.null(dim(result))) {
    if (!is.null(case$output)) stop(sprintf("TTR::%s returned a vector for output %s.", case$fn, case$output))
    return(as.numeric(result))
  }
  cols <- colnames(result)
  if (is.null(cols) || any(!nzchar(cols))) cols <- as.character(seq_len(ncol(result)))
  if (identical(case$fn, "MACD") && identical(case$output, "histogram")) {
    return(as.numeric(result[, "macd"] - result[, "signal"]))
  }
  output <- case$output
  if (is.null(output)) {
    if (ncol(result) != 1L) stop(sprintf("TTR::%s returned multiple columns without an output.", case$fn))
    output <- cols[[1L]]
  }
  if (!output %in% cols) {
    stop(sprintf("Missing output %s from TTR::%s. Available: %s", output, case$fn, paste(cols, collapse = ", ")))
  }
  as.numeric(result[, output])
}

ttr_direct_values <- function(bars, case) {
  values <- ttr_select_direct(ttr_raw_result(bars, case), case)
  values[is.nan(values)] <- NA_real_
  unname(values)
}

# Direct TTR output with rows before requires_bars masked as warmup NA.
ttr_expected_values <- function(bars, case) {
  values <- ttr_direct_values(bars, case)
  if (case$requires_bars > 1L && length(values) > 0L) values[seq_len(min(case$requires_bars - 1L, length(values)))] <- NA_real_
  values
}

# The first sample length at which direct TTR returns a finite last value.
ttr_first_callable <- function(case, max_n = 80L) {
  for (n in seq_len(max_n)) {
    value <- tryCatch(utils::tail(ttr_direct_values(ttr_bars(n), case), 1L), error = function(e) NA_real_)
    if (is.numeric(value) && length(value) == 1L && !is.na(value) && is.finite(value)) return(n)
  }
  NA_integer_
}

# Needs the optional TTR package; review profile as the disposition decided.
# ledgr-test-profile: review
testthat::test_that("ledgr_ind_ttr builds IDs from the rule's ID arguments, then the other scalar arguments, and stores its params", {
  ledgr_test_claim("LCL-1730", block = "LTB-1730", rule = "contract-context-ttr-adapter", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  rsi <- ledgr_ind_ttr("RSI", input = "close", n = 14)
  atr <- ledgr_ind_ttr("ATR", input = "hlc", output = "atr", n = 20)
  macd <- ledgr_ind_ttr("MACD", input = "close", output = "macd", nFast = 12, nSlow = 26, nSig = 9)
  for (ind in list(rsi, atr, macd)) testthat::expect_s3_class(ind, "ledgr_indicator")
  testthat::expect_identical(rsi$id, "ttr_rsi_14")
  testthat::expect_identical(atr$id, "ttr_atr_20_atr")
  testthat::expect_identical(macd$id, "ttr_macd_12_26_9_macd")
  testthat::expect_identical(rsi$params$args, list(n = 14))
  testthat::expect_identical(atr$params$input, "hlc")
  testthat::expect_true(nzchar(atr$params$ttr_version))
  testthat::expect_identical(ledgr_ind_ttr("WMA", input = "close", n = 10)$id, "ttr_wma_10")
  testthat::expect_identical(ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20)$id, "ttr_bbands_20_up")
  testthat::expect_identical(ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20, sd = 3)$id, "ttr_bbands_20_3_up")
  # An explicit width is kept as given.
  explicit <- ledgr_ind_ttr("WMA", input = "close", n = 10, requires_bars = 10)
  testthat::expect_s3_class(explicit, "ledgr_indicator")
  testthat::expect_identical(explicit$id, "ttr_wma_10")
  testthat::expect_identical(explicit$requires_bars, 10L)
})

# Needs the optional TTR package; review profile as the disposition decided.
# ledgr-test-profile: review
testthat::test_that("the TTR constructor refuses missing widths, unlisted functions, unsupported inputs and unknown outputs, naming the fix", {
  ledgr_test_claim("LCL-1731", block = "LTB-1731", rule = "contract-context-ttr-adapter", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  # Class chains and messages recorded on the pin (fixtures/features/refusals.csv).
  ledgr_test_expect_refusal("features", "ttr_rsi_without_n", ledgr_ind_ttr("RSI", input = "close"))
  ledgr_test_expect_refusal("features", "ttr_bbands_without_n", ledgr_ind_ttr("BBands", input = "close", output = "up"))
  ledgr_test_expect_refusal("features", "ttr_unlisted_dema", ledgr_ind_ttr("DEMA", input = "close", n = 10))
  ledgr_test_expect_refusal("features", "ttr_rsi_hlc", ledgr_ind_ttr("RSI", input = "hlc", n = 14))
  ledgr_test_expect_refusal("features", "ttr_aroon_hlc", ledgr_ind_ttr("aroon", input = "hlc", output = "oscillator", n = 20))
  ledgr_test_expect_refusal("features", "ttr_atr_without_output", ledgr_ind_ttr("ATR", input = "hlc", n = 20))
  ledgr_test_expect_refusal("features", "ttr_atr_unknown_output", ledgr_ind_ttr("ATR", input = "hlc", output = "missing", n = 20))
})

testthat::test_that("warmup inference gives every listed rule its catalogue width, and the rules table has its documented columns", {
  ledgr_test_claim("LCL-1732", block = "LTB-1732", rule = "contract-context-ttr-adapter", kind = "reference")
  rules <- ledgr_ind_ttr_warmup_rules()
  testthat::expect_s3_class(rules, "tbl_df")
  testthat::expect_true(all(c("ttr_fn", "input", "formula", "required_args", "id_args") %in% names(rules)))
  testthat::expect_true(is.list(rules$required_args))
  testthat::expect_true(is.list(rules$id_args))
  testthat::expect_setequal(rules$ttr_fn, unique(vapply(ttr_cases(), `[[`, character(1), "fn")))
  for (case in ttr_cases()) {
    testthat::expect_identical(ledgr:::ledgr_ttr_infer_requires_bars(case$fn, case$args, output = case$output),
                               case$requires_bars, info = case$id)
  }
  macd_args <- list(nFast = 12, nSlow = 26, nSig = 9)
  for (output in c("macd", "signal", "histogram")) {
    testthat::expect_identical(ledgr:::ledgr_ttr_infer_requires_bars("MACD", macd_args, output = output), 34L, info = output)
  }
})

testthat::test_that("TTR input mappings build TTR's own column names", {
  ledgr_test_claim("LCL-1742", block = "LTB-1742", rule = "contract-context-ttr-adapter", kind = "reference")
  shapes <- data.frame(open = 1:3, high = 2:4, low = 0:2, close = 1:3, volume = 10:12)
  testthat::expect_identical(colnames(ledgr:::ledgr_ttr_build_input(shapes, "hl")), c("High", "Low"))
  testthat::expect_identical(colnames(ledgr:::ledgr_ttr_build_input(shapes, "hlc")), c("High", "Low", "Close"))
  testthat::expect_identical(colnames(ledgr:::ledgr_ttr_build_input(shapes, "ohlc")), c("Open", "High", "Low", "Close"))
  testthat::expect_identical(colnames(ledgr:::ledgr_ttr_build_input(shapes, "hlcv")), c("High", "Low", "Close", "Volume"))
})

# Every rule and output against direct TTR on an 80-row series.
# ledgr-test-profile: review
testthat::test_that("ledgr's TTR values equal direct TTR output for every listed rule, every documented output and both MACD percent forms", {
  ledgr_test_claim("LCL-1733", block = "LTB-1733", rule = "contract-context-ttr-adapter", kind = "reference")
  testthat::skip_if_not_installed("TTR")

  # The cases cover every listed rule and every documented output.
  cases <- ttr_parity_cases()
  fns <- vapply(cases, `[[`, character(1), "fn")
  outputs <- function(fn) vapply(cases[fns == fn], `[[`, character(1), "output")
  testthat::expect_setequal(unique(fns), ledgr_ind_ttr_warmup_rules()$ttr_fn)
  testthat::expect_setequal(outputs("ATR"), c("atr", "tr", "trueHigh", "trueLow"))
  testthat::expect_setequal(outputs("BBands"), c("up", "dn", "mavg", "pctB"))
  testthat::expect_setequal(outputs("MACD"), c("macd", "signal", "histogram"))
  testthat::expect_setequal(outputs("aroon"), c("oscillator", "aroonUp", "aroonDn"))
  testthat::expect_setequal(outputs("DonchianChannel"), c("mid", "high", "low"))

  bars <- ttr_bars()
  for (case in c(cases, ttr_macd_warmup_cases())) {
    label <- ttr_case_label(case)
    ind <- ttr_indicator(case)
    values_from_ttr <- ttr_expected_values(bars, case)
    values_from_ledgr <- indicator_bars_feature_values(bars, ind)
    testthat::expect_identical(ind$id, case$id, info = label)
    testthat::expect_identical(ind$requires_bars, case$requires_bars, info = label)
    # requires_bars is the dependency width. TTR aroon returns a
    # partial-window value at row n but depends on n + 1 rows, so its first
    # callable row is recorded separately from its declared width.
    testthat::expect_identical(ttr_first_callable(case, max_n = nrow(bars)),
                               if (is.null(case$first_callable)) case$requires_bars else case$first_callable, info = label)
    testthat::expect_identical(which(!is.na(values_from_ledgr))[1], case$requires_bars, info = label)
    # Rows before requires_bars are warmup on both sides. Full-series MACD has
    # finite macd values at rows 26-33, but TTR::MACD cannot be called on
    # fewer than nSlow + nSig - 1 rows, so those rows are warmup NA in ledgr.
    testthat::expect_equal(values_from_ledgr, values_from_ttr, tolerance = 1e-12, info = label)
    testthat::expect_equal(ind$fn(bars), utils::tail(values_from_ledgr, 1), tolerance = 1e-12, info = label)
  }
})

# Needs the optional TTR package and computes eleven cases at three sample lengths.
# ledgr-test-profile: review
testthat::test_that("a supported TTR indicator returns aligned warmup NA on a short sample instead of a TTR error", {
  ledgr_test_claim("LCL-1734", block = "LTB-1734", rule = "contract-context-ttr-adapter", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  cases <- c(ttr_macd_warmup_cases(), list(
    list(fn = "RSI", input = "close", output = NULL, args = list(n = 14), requires_bars = 15L, id = "ttr_rsi_14"),
    list(fn = "ATR", input = "hlc", output = "atr", args = list(n = 20), requires_bars = 21L, id = "ttr_atr_20_atr"),
    list(fn = "BBands", input = "close", output = "up", args = list(n = 20), requires_bars = 20L, id = "ttr_bbands_20_up"),
    list(fn = "aroon", input = "hl", output = "oscillator", args = list(n = 20), requires_bars = 21L, first_callable = 20L,
         id = "ttr_aroon_20_oscillator"),
    list(fn = "DonchianChannel", input = "hl", output = "mid", args = list(n = 20), requires_bars = 20L,
         id = "ttr_donchianchannel_20_mid")
  ))
  for (case in cases) {
    ind <- ttr_indicator(case)
    for (n in unique(pmax(1L, c(case$requires_bars - 1L, case$requires_bars, case$requires_bars + 1L)))) {
      values <- indicator_bars_feature_values(ttr_bars(n), ind)
      label <- paste(ttr_case_label(case), "n=", n)
      testthat::expect_equal(length(values), n, info = label)
      if (n < case$requires_bars) {
        testthat::expect_true(all(is.na(values)), info = label)
      } else {
        testthat::expect_false(is.na(utils::tail(values, 1L)), info = label)
      }
    }
  }
})

# Needs the optional TTR package; review profile as the disposition decided.
# ledgr-test-profile: review
testthat::test_that("a TTR output bundle materializes one ordinary indicator per selected output under stable names", {
  ledgr_test_claim("LCL-1735", block = "LTB-1735", rule = "contract-context-ttr-adapter", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  bundle <- ledgr_ind_ttr_outputs("BBands", input = "close", n = 20)
  indicators <- ledgr:::ledgr_indicator_bundle_indicators(bundle)
  testthat::expect_s3_class(bundle, "ledgr_indicator_bundle")
  testthat::expect_true(all(vapply(indicators, inherits, logical(1), "ledgr_indicator")))
  testthat::expect_identical(ledgr_feature_id(bundle), c("bbands_dn", "bbands_mavg", "bbands_up", "bbands_pctb"))
  testthat::expect_identical(ledgr_feature_id(indicators), c("bbands_dn", "bbands_mavg", "bbands_up", "bbands_pctb"))
  testthat::expect_identical(vapply(indicators, function(ind) ind$params$output, character(1)), c("dn", "mavg", "up", "pctB"))
  fingerprints <- vapply(indicators, ledgr:::ledgr_indicator_fingerprint, character(1))
  testthat::expect_length(unique(fingerprints), length(fingerprints))

  # MACD's bundle includes the derived histogram output.
  macd <- ledgr_ind_ttr_outputs("MACD", input = "close", nFast = 12, nSlow = 26, nSig = 9, percent = FALSE)
  testthat::expect_identical(ledgr_feature_id(macd), c("macd_macd", "macd_signal", "macd_histogram"))
  testthat::expect_identical(vapply(ledgr:::ledgr_indicator_bundle_indicators(macd), function(ind) ind$params$output,
                                    character(1)), c("macd", "signal", "histogram"))

  # Outputs can be filtered, prefixed, unprefixed or renamed; naming renames
  # selected outputs and never filters.
  testthat::expect_identical(ledgr_feature_id(ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 20)),
                             c("bbands_dn", "bbands_up"))
  testthat::expect_identical(
    ledgr_feature_id(ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), prefix = "bb", n = 20)),
    c("bb_dn", "bb_up")
  )
  testthat::expect_identical(
    ledgr_feature_id(ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "pctB"), prefix = NULL, n = 20)),
    c("dn", "pctb")
  )
  testthat::expect_identical(
    ledgr_feature_id(ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"),
                                           naming = c(dn = "lower_band", up = "upper_band"), n = 20)),
    c("lower_band", "upper_band")
  )
  testthat::expect_error(ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("missing"), n = 20),
                         "Available outputs: dn, mavg, up, pctB", class = "ledgr_invalid_args")
  testthat::expect_error(
    ledgr_ind_ttr_outputs("BBands", input = "close", naming = c(dn = "lower_band", up = "upper_band"), n = 20),
    "`naming` renames selected outputs; it does not filter outputs", fixed = TRUE, class = "ledgr_invalid_args"
  )
})
