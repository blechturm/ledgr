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
    lapply(c("high", "mid", "low"), function(o) case("DonchianChannel", "hl", o, list(n = 20), 20L)),
    # The registered algorithm variants (maType and wilder).
    list(case("RSI", "close", NULL, list(n = 14, maType = "SMA"), 15L),
         case("EMA", "close", NULL, list(n = 20, wilder = TRUE), 20L),
         case("EMA", "close", NULL, list(n = 3, wilder = TRUE), 3L),
         case("CCI", "hlc", NULL, list(n = 20, maType = "EMA"), 20L)),
    lapply(c("tr", "atr", "trueHigh", "trueLow"), function(o) case("ATR", "hlc", o, list(n = 20, maType = "SMA"), 21L)),
    lapply(c("macd", "signal", "histogram"), function(o) {
      case("MACD", "close", o, list(nFast = 12, nSlow = 26, nSig = 9, maType = "SMA"), 34L)
    }),
    lapply(c("dn", "mavg", "up", "pctB"), function(o) case("BBands", "close", o, list(n = 20, maType = "EMA"), 20L)))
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

test_that("TTR catalogue declarations distinguish recursive algorithms and exclude return and dispersion inputs", {
  skip_if_not_installed("TTR")
  for (case in ttr_cases()) {
    definition <- ttr_indicator(case)
    recursive <- case$fn %in% c("EMA", "RSI", "MACD") && !identical(case$args$maType, "SMA")
    recursive <- recursive || (case$fn == "ATR" && identical(case$output, "atr") && !identical(case$args$maType, "SMA"))
    recursive <- recursive || (case$fn %in% c("CCI", "BBands") && identical(case$args$maType, "EMA"))
    excluded <- case$fn %in% c("RSI", "ROC", "momentum", "CCI", "MFI", "runSD", "runVar", "runMAD", "ATR", "BBands")
    # The middle band is a price-level moving average; the other outputs
    # depend on dispersion.
    if (case$fn == "BBands" && identical(case$output, "mavg")) excluded <- FALSE
    expect_identical(definition$history_source, "catalogue", label = definition$id)
    expect_identical(definition$history_class, if (recursive) "history_dependent" else "bounded", label = definition$id)
    expect_identical(definition$input_carry, if (excluded) "excluded" else "eligible", label = definition$id)
  }
  # A noncatalogue argument and an explicitly changed dependency width follow
  # the undeclared custom defaults, rather than inheriting certification.
  for (definition in list(ledgr::ledgr_ind_ttr("SMA", input = "close", n = 3, requires_bars = 4),
                          ledgr::ledgr_ind_ttr("RSI", input = "close", n = 3, maType = "EMA"))) {
    expect_identical(definition$history_source, "default")
    expect_identical(definition$history_class, "history_dependent")
    expect_identical(definition$input_carry, "eligible")
  }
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

test_that("the wilder variant of EMA gives direct TTR's value, not the plain EMA's", {
  skip_if_not_installed("TTR")
  close <- c(10, 11, 9, 13, 12, 14, 17, 16)
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:7, instrument_id = "AAA", open = close,
                     high = close, low = close, close = close, volume = 1000)
  cases <- list(list(fn = "EMA", input = "close", output = NULL, args = list(n = 3, wilder = TRUE), width = 3L),
                list(fn = "EMA", input = "close", output = NULL, args = list(n = 3), width = 3L))
  series <- ttr_feature_series(bars, cases)
  expect_identical(series[[1L]], ttr_direct(cases[[1L]], bars))
  expect_identical(series[[2L]], ttr_direct(cases[[2L]], bars))
  # The plain EMA ends at 15.46875; the wilder form does not.
  expect_identical(series[[2L]][[8L]], 15.46875)
  expect_false(identical(series[[1L]][[8L]], 15.46875))
})

test_that("a history-dependent TTR row restarts on each segment as direct TTR on that segment gives", {
  skip_if_not_installed("TTR")
  # Closes 10, 11, 12, -, 14, 15, 16, six missing, 24 to 28 on declared
  # sessions. With the default five-session carry the segments are sessions
  # 1 to 12 (session 4 and 8 to 12 carried) and 14 to 18; with no carry they
  # are 1 to 3, 5 to 7 and 14 to 18. EMA(3) restarts in each.
  close <- c(10, 11, 12, NA, 14, 15, 16, rep(NA, 6L), 24, 25, 26, 27, 28)
  days <- as.Date("2021-01-04") + seq_along(close) - 1L
  snapshot <- session_snapshot(list(AAA = close), days = days)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  ema <- function(policy) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
      features = ledgr::ledgr_feature_map(ema = ledgr::ledgr_ind_ttr("EMA", input = "close", n = 3)), history_policy = policy,
      valuation_policy = ledgr::ledgr_valuation_stale(10), opening = ledgr::ledgr_opening(cash = 100),
      cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-21T21:00:00Z")
    ledgr::ledgr_history_frame(ctx, feature = "ema", lookback = Inf, instruments = "decision_axis", min_observations = 0)$AAA
  }
  segments <- function(values, spans) {
    out <- rep(NA_real_, length(values))
    for (span in spans) out[span] <- as.numeric(TTR::EMA(values[span], n = 3))
    out
  }
  carried <- c(10, 11, 12, 12, 14, 15, 16, 16, 16, 16, 16, 16, NA, 24, 25, 26, 27, 28)
  expect_identical(ema(ledgr::ledgr_history_policy()), segments(carried, list(1:12, 14:18)))
  expect_identical(ema(ledgr::ledgr_history_policy(price_carry = NULL)), segments(close, list(1:3, 5:7, 14:18)))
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
