# The TTR adapter: ledgr_ind_ttr() IDs and stored params, constructor
# refusals, the warm-up rule of every listed function, input mappings as
# required fields, parity with direct TTR output for every rule and
# documented output, aligned warm-up NA on short samples, output bundles and
# the feature-ID discovery helper. TTR is optional: every test skips without
# it.
# contracts.md#contract-context-ttr-adapter
#
# Independent references: TTR's own functions called directly (NaN read as
# NA, rows before the warm-up width masked, MACD's histogram as macd minus
# signal), the documented widths, and the pin's recorded refusals
# (fixtures/features/refusals.csv; PROVENANCE.md there).

# 80 daily bars of one instrument with an uneven path, at four decimals so
# the sealed snapshot holds exactly these values.
ttr_bars <- function(n = 80L) {
  x <- seq_len(n)
  close <- round(100 + 10 * sin(x / 5) + x / 10, 4)
  data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (x - 1), instrument_id = "AAA",
             open = round(close - 0.5 * cos(x), 4), high = round(close + 1 + abs(cos(x)), 4),
             low = round(close - 1 - abs(sin(x)), 4), close = close, volume = round(1000 + 100 * cos(x / 3), 4),
             stringsAsFactors = FALSE)
}

# One case per listed rule and documented output: function, input, output,
# arguments and the catalogue width.
ttr_cases <- function() {
  case <- function(fn, input, output, args, width) list(fn = fn, input = input, output = output, args = args, width = width)
  c(list(case("RSI", "close", NULL, list(n = 14), 15L), case("SMA", "close", NULL, list(n = 20), 20L),
         case("EMA", "close", NULL, list(n = 20), 20L), case("WMA", "close", NULL, list(n = 10), 10L),
         case("ROC", "close", NULL, list(n = 10), 11L), case("momentum", "close", NULL, list(n = 10), 11L),
         case("CCI", "hlc", NULL, list(n = 20), 20L), case("MFI", "hlcv", NULL, list(n = 14), 15L),
         case("CMF", "hlcv", NULL, list(n = 20), 20L), case("runMean", "close", NULL, list(n = 20), 20L),
         case("runSD", "close", NULL, list(n = 20), 20L), case("runVar", "close", NULL, list(n = 20), 20L),
         case("runMAD", "close", NULL, list(n = 20), 20L)),
    lapply(c("tr", "atr", "trueHigh", "trueLow"), function(o) case("ATR", "hlc", o, list(n = 20), 21L)),
    lapply(c("macd", "signal", "histogram"), function(o) case("MACD", "close", o, list(nFast = 12, nSlow = 26, nSig = 9), 34L)),
    list(case("MACD", "close", "macd", list(nFast = 12, nSlow = 26, nSig = 9, percent = FALSE), 34L)),
    lapply(c("dn", "mavg", "up", "pctB"), function(o) case("BBands", "close", o, list(n = 20), 20L)),
    # aroon depends on n + 1 rows although TTR answers at row n.
    lapply(c("aroonUp", "aroonDn", "oscillator"), function(o) case("aroon", "hl", o, list(n = 20), 21L)),
    lapply(c("high", "mid", "low"), function(o) case("DonchianChannel", "hl", o, list(n = 20), 20L)))
}

# TTR's own output for a case, with NaN as NA and rows before the width masked.
ttr_direct <- function(case, bars) {
  hl <- cbind(High = bars$high, Low = bars$low)
  hlc <- cbind(hl, Close = bars$close)
  fn <- getExportedValue("TTR", case$fn)
  out <- switch(case$input,
    close = do.call(fn, c(list(bars$close), case$args)),
    hl = do.call(fn, c(list(hl), case$args)),
    hlc = do.call(fn, c(list(hlc), case$args)),
    hlcv = do.call(fn, c(list(hlc, bars$volume), case$args)))
  if (identical(case$output, "histogram")) {
    out <- out[, "macd"] - out[, "signal"]
  } else if (!is.null(case$output)) {
    out <- out[, case$output]
  }
  out <- as.numeric(out)
  out[is.nan(out)] <- NA_real_
  out[seq_len(case$width - 1L)] <- NA_real_
  out
}

ttr_indicator <- function(case) {
  do.call(ledgr::ledgr_ind_ttr, c(list(case$fn, input = case$input, output = case$output), case$args))
}

# The strategy-visible series of each case's indicator on `bars`: a snapshot
# of the bars, an experiment declaring every indicator, and each feature's
# whole history at the last bar. Named by indicator ID.
ttr_feature_series <- function(bars, cases) {
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  indicators <- lapply(cases, ttr_indicator)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = indicators,
                                 opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = format(max(bars$ts_utc), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  ids <- vapply(indicators, `[[`, character(1), "id")
  stats::setNames(lapply(ids, function(id) {
    ledgr::ledgr_history_frame(ctx, feature = id, lookback = Inf, min_observations = 0)$AAA
  }), ids)
}

test_that("ledgr_ind_ttr builds IDs from the rule's ID arguments, then other scalar arguments, and stores its params", {
  skip_if_not_installed("TTR")
  rsi <- ledgr::ledgr_ind_ttr("RSI", input = "close", n = 14)
  expect_identical(rsi$id, "ttr_rsi_14")
  expect_identical(rsi$params$ttr_fn, "RSI")
  expect_identical(rsi$params$input, "close")
  expect_identical(rsi$params$args, list(n = 14))
  expect_identical(rsi$params$ttr_version, as.character(utils::packageVersion("TTR")))
  expect_identical(rsi$source, "TTR")
  expect_identical(ledgr::ledgr_ind_ttr("ATR", input = "hlc", output = "atr", n = 20)$id, "ttr_atr_20_atr")
  expect_identical(ledgr::ledgr_ind_ttr("MACD", input = "close", output = "macd", nFast = 12, nSlow = 26, nSig = 9)$id,
                   "ttr_macd_12_26_9_macd")
  expect_identical(ledgr::ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20)$id, "ttr_bbands_20_up")
  expect_identical(ledgr::ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20, sd = 3)$id, "ttr_bbands_20_3_up")
  expect_identical(ledgr::ledgr_ind_ttr("SMA", input = "close", n = 5, id = "fast")$id, "fast")
})

test_that("the TTR constructor refuses missing widths, unlisted functions, unsupported inputs and unknown outputs as recorded", {
  skip_if_not_installed("TTR")
  cases <- list(
    ttr_rsi_without_n = function() ledgr::ledgr_ind_ttr("RSI", input = "close"),
    ttr_bbands_without_n = function() ledgr::ledgr_ind_ttr("BBands", input = "close", output = "up"),
    ttr_unlisted_dema = function() ledgr::ledgr_ind_ttr("DEMA", input = "close", n = 10),
    ttr_rsi_hlc = function() ledgr::ledgr_ind_ttr("RSI", input = "hlc", n = 14),
    ttr_aroon_hlc = function() ledgr::ledgr_ind_ttr("aroon", input = "hlc", output = "oscillator", n = 20),
    ttr_atr_without_output = function() ledgr::ledgr_ind_ttr("ATR", input = "hlc", n = 20),
    ttr_atr_unknown_output = function() ledgr::ledgr_ind_ttr("ATR", input = "hlc", output = "missing", n = 20))
  for (id in names(cases)) expect_identical(refusal_of(cases[[id]]()), refusal_record("features", id), label = id)
})

test_that("every listed rule gives its documented width, and inputs map to their required fields", {
  skip_if_not_installed("TTR")
  rules <- ledgr::ledgr_ind_ttr_warmup_rules()
  expect_identical(names(rules), c("ttr_fn", "input", "formula", "required_args", "id_args"))
  cases <- ttr_cases()
  expect_setequal(rules$ttr_fn, unique(vapply(cases, `[[`, character(1), "fn")))
  for (case in cases) {
    indicator <- ttr_indicator(case)
    expect_identical(indicator$requires_bars, case$width, label = indicator$id)
  }
  fields <- function(fn, input, ...) ledgr::ledgr_ind_ttr(fn, input = input, ...)$required_fields
  expect_identical(fields("SMA", "close", n = 5), "close")
  expect_identical(fields("aroon", "hl", output = "oscillator", n = 5), c("high", "low"))
  expect_identical(fields("ATR", "hlc", output = "atr", n = 5), c("high", "low", "close"))
  expect_identical(fields("MFI", "hlcv", n = 5), c("high", "low", "close", "volume"))
})

test_that("ledgr's TTR values equal direct TTR output for every listed rule and documented output", {
  skip_if_not_installed("TTR")
  bars <- ttr_bars()
  cases <- ttr_cases()
  series <- ttr_feature_series(bars, cases)
  for (k in seq_along(cases)) {
    got <- series[[k]]
    expect_identical(got, ttr_direct(cases[[k]], bars), label = names(series)[[k]])
    expect_false(is.na(got[[cases[[k]]$width]]), label = names(series)[[k]])
  }
})

test_that("a supported TTR indicator returns aligned warm-up NA on a short sample instead of a TTR error", {
  skip_if_not_installed("TTR")
  cases <- ttr_cases()
  widths <- vapply(cases, `[[`, integer(1), "width")
  for (n in sort(unique(c(widths - 1L, widths, widths + 1L)))) {
    near <- cases[abs(widths - n) <= 1L]
    series <- ttr_feature_series(ttr_bars(n), near)
    for (k in seq_along(near)) {
      got <- series[[k]]
      label <- paste(names(series)[[k]], n)
      expect_length(got, n)
      expect_true(all(is.na(got[seq_len(min(n, near[[k]]$width - 1L))])), label = label)
      if (n >= near[[k]]$width) expect_false(is.na(got[[n]]), label = label)
    }
  }
})

test_that("a TTR output bundle materializes one ordinary indicator per selected output under stable names", {
  skip_if_not_installed("TTR")
  bands <- ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", n = 20)
  expect_s3_class(bands, "ledgr_indicator_bundle")
  expect_identical(ledgr::ledgr_feature_id(bands), c("bbands_dn", "bbands_mavg", "bbands_up", "bbands_pctb"))
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_ind_ttr_outputs("MACD", input = "close", nFast = 12, nSlow = 26, nSig = 9)),
                   c("macd_macd", "macd_signal", "macd_histogram"))
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 20)),
                   c("bbands_dn", "bbands_up"))
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"),
                                                                        prefix = "bb", n = 20)), c("bb_dn", "bb_up"))
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"),
    naming = c(dn = "lower_band", up = "upper_band"), n = 20)), c("lower_band", "upper_band"))
  expect_error(ledgr::ledgr_ind_ttr_outputs("BBands", input = "close", outputs = "missing", n = 20),
               "Available outputs: dn, mavg, up, pctB", fixed = TRUE, class = "ledgr_invalid_args")
  # Each output is an ordinary indicator with the single-output values.
  snapshot <- ledgr::ledgr_snapshot_from_df(ttr_bars(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = list(bands, ledgr::ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20)),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-03-20T00:00:00Z")
  expect_identical(ctx$bbands_up, ctx$ttr_bbands_20_up)
  expect_false(is.na(ctx$bbands_up[["AAA"]]))
})

test_that("ledgr_feature_id discovers IDs of existing indicators in list order and refuses anything else", {
  expect_identical(ledgr::ledgr_feature_id(list(ledgr::ledgr_ind_sma(20), ledgr::ledgr_ind_returns(5))), c("sma_20", "return_5"))
  expect_identical(ledgr::ledgr_feature_id(ledgr::ledgr_ind_sma(20)), "sma_20")
  expect_error(ledgr::ledgr_feature_id("sma_20"), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_feature_id(list(list(ledgr::ledgr_ind_sma(2)))), class = "ledgr_invalid_args")
})
