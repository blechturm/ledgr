# The TTR adapter: ledgr_ind_ttr() IDs and stored params, constructor
# refusals, the warm-up rule of every listed function, input mappings as
# required fields, parity with direct TTR output for every rule and
# documented output, aligned warm-up NA on short samples, output bundles and
# the feature-ID discovery helper. TTR is optional: every test skips without
# it.
# contracts.md#contract-context-ttr-adapter
#
# Independent references: TTR's own functions called directly (rows before the warm-up width masked, MACD's histogram as macd minus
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

# TTR's own output for a case, with only rows before the width masked.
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

# LDG-3388. ATR siblings need today's bar and the previous close, ROC
# and momentum a close pair, aroon and Donchian the window extremes.
# For the three run statistics and WMA >= 2 we rely on shared checks only.
ttr_bounded <- function(case) {
  case$fn %in% c("ROC", "momentum", "aroon", "DonchianChannel", "runSD", "runVar", "runMAD") ||
    (case$fn == "ATR" && case$output != "atr") || (case$fn == "WMA" && case$args$n >= 2)
}

test_that("TTR catalogue declarations distinguish provider history and exclude return and dispersion inputs", {
  skip_if_not_installed("TTR")
  for (case in ttr_cases()) {
    definition <- ttr_indicator(case)
    bounded <- ttr_bounded(case)
    excluded <- case$fn %in% c("RSI", "ROC", "momentum", "CCI", "MFI", "runSD", "runVar", "runMAD", "ATR", "BBands")
    # The middle band is a price-level moving average; the other outputs
    # depend on dispersion.
    if (case$fn == "BBands" && identical(case$output, "mavg")) excluded <- FALSE
    expect_identical(definition$history_source, "catalogue", label = definition$id)
    expect_identical(definition$history_class, if (bounded) "bounded" else "history_dependent", label = definition$id)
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

# One period at a time at the constructor minimum (1), plus WMA's
# smallest bounded period (2). The rule for MACD covers either order.
ttr_period_cases <- function() {
  cases <- ttr_cases()
  for (case in ttr_cases()) {
    for (p in intersect(names(case$args), c("n", "nFast", "nSlow", "nSig"))) {
      z <- case
      z$args[[p]] <- 1L
      z$width <- if (p == "n") as.integer(case$width - case$args$n + 1) else
        as.integer(max(z$args$nFast, z$args$nSlow) + z$args$nSig - 1)
      cases[[length(cases) + 1L]] <- z
      if (case$fn == "WMA") {
        z$args$n <- z$width <- 2L
        cases[[length(cases) + 1L]] <- z
      }
    }
  }
  cases
}

# One real segment call per span, with raw and carried prices supplied
# separately. The reference selects its own spans and never uses the cache.
ttr_check_segments <- function(case, bars, gaps = integer(), cache = NULL) {
  def <- ttr_indicator(case)
  w <- case$width
  expect_identical(def$requires_bars, w, label = def$id)
  expect_identical(def$history_class, if (ttr_bounded(case)) "bounded" else "history_dependent", label = def$id)
  n <- nrow(bars)
  raw <- as.list(bars[3:7])
  treated <- raw
  if (length(gaps)) {
    for (field in names(raw)) {
      raw[[field]][gaps] <- treated[[field]][gaps] <- NA_real_
      if (field != "volume") treated[[field]][41L] <- raw[[field]][40L]
    }
  }
  inputs <- list(axis = bars$ts_utc, instrument_id = "AAA", expected = rep(TRUE, n),
                 terminal = rep(FALSE, n), terminal_asserted = rep(FALSE, n), raw = raw, treated = treated)
  cert <- ledgr:::ledgr_feature_certify(def)
  expect_identical(cert$certification, "catalogue", label = def$id)
  calculate <- function() ledgr:::ledgr_history_feature_calculate(cert, inputs, 1L, output_carry = 1L, cache = cache)
  ref <- rep(NA_real_, n)
  ready <- rep(FALSE, n)
  spans <- list(seq_len(n))
  if (length(gaps)) {
    # Carry one price at 41. No volume is carried. A second gap at 46
    # splits all rows, with a four-bar segment for excluded families.
    carry <- case$fn %in% c("SMA", "EMA", "WMA", "MACD", "runMean", "aroon", "DonchianChannel") ||
      identical(case$output, "mavg")
    if (carry) bars[41, 3:6] <- bars[40, 3:6]
    spans <- if (carry) list(1:45, 47:n) else list(1:40, 42:45, 47:n)
  }
  for (ix in spans) {
    if (length(ix) < w) next
    ready[ix[w:length(ix)]] <- TRUE
    ref[ix] <- if (ttr_bounded(case)) {
      c(rep(NA_real_, w - 1L), vapply(w:length(ix), function(i) {
        ttr_direct(case, bars[ix[(i - w + 1L):i], ])[[w]]
      }, numeric(1)))
    } else {
      ttr_direct(case, bars[ix, ])
    }
  }
  if (any(is.nan(ref) | is.infinite(ref))) {
    err <- expect_error(calculate(), class = "ledgr_invalid_feature_output")
    if (any(is.nan(ref)) && !any(is.infinite(ref))) {
      expect_match(conditionMessage(err), paste("AAA", format(bars$ts_utc[which(is.nan(ref))[1L]], "%Y-%m-%d"), sep = ".*"))
    }
    return(invisible(NULL))
  }
  got <- calculate()
  expect_identical(got$ready, ready, label = def$id)
  expect_identical(got$calculated, ready & is.finite(ref), label = def$id)
  expect_identical(got$raw, ref, label = def$id)
  if (length(gaps)) {
    from <- if (carry) 45L else c(40L, 45L)
    from <- from[is.finite(ref[from])]
    ref[from + 1L] <- ref[from]
    expect_identical(which(got$output_carry$output_carried), from + 1L, label = def$id)
    expect_identical(got$value, ref, label = def$id)
  }
}

test_that("every TTR row follows its own inputs and width at ordinary and minimum periods", {
  skip_if_not_installed("TTR")
  rows <- ledgr:::ledgr_indicator_history_catalogue()
  rows <- rows[rows$source == "TTR", ]
  expect_identical(length(unique(rows$family)), 18L)
  expect_identical(sum(rows$history_class == "bounded"), 18L)
  expect_identical(sum(rows$history_class == "history_dependent"), 27L)
  bars <- ttr_bars(88L)
  cache <- new.env(parent = emptyenv())
  check <- function(case) {
    ttr_check_segments(case, bars, c(41L, 46L), cache)
    # Appending future rows leaves the entire provider prefix unchanged.
    def <- ttr_indicator(case)
    series <- function(d) def$series_fn(d, def$params)
    expect_identical(series(bars)[1:60], series(bars[1:60, ]), label = def$id)
    if (ttr_bounded(case)) {
      # 23 is coprime to every bounded width in the table.
      other <- bars
      other[1:23, 3:7] <- other[1:23, 3:7] + 0.17
      at <- (23 + case$width):88
      expect_identical(series(bars)[at], series(other)[at], label = def$id)
      expect_identical(series(bars)[at], series(bars[-(1:23), ])[at - 23], label = def$id)
    }
  }
  for (case in ttr_period_cases()) {
    withCallingHandlers(check(case), warning = function(w) {
      if (case$fn %in% c("runSD", "runVar", "BBands") && case$args$n == 1 &&
          grepl("variance is not defined for one observation", conditionMessage(w), fixed = TRUE)) {
        invokeRestart("muffleWarning")
      }
    })
  }
})

test_that("flat prices and zero volume preserve provider NA or refuse invalid output at its session", {
  skip_if_not_installed("TTR")
  bars <- ttr_bars(52L)
  bars[21:52, 3:6] <- 100.1
  bars$volume <- 0
  for (case in ttr_cases()) {
    if (case$fn %in% c("RSI", "CCI", "BBands", "MFI", "CMF")) ttr_check_segments(case, bars)
  }
})

# LDG-3391. Explicit defaults used to reach calculation and could fall
# through to the sampled checks for a custom definition.
test_that("the adapter refuses non-causal names before resolving parameters and accepts a default custom export", {
  skip_if_not_installed("TTR")
  for (fn in c("DPO", "SAR", "ZigZag")) {
    input <- if (fn == "DPO") "close" else "hl"
    defaults <- switch(fn, DPO = list(n = 10), SAR = list(accel = c(0.02, 0.2)), ZigZag = list(change = 10))
    alternate <- switch(fn, DPO = list(n = 5), SAR = list(accel = c(0.01, 0.1)), ZigZag = list(change = 5))
    for (ctor in list(ledgr::ledgr_ind_ttr, ledgr::ledgr_ind_ttr_outputs)) {
      for (args in list(list(), defaults, c(alternate, list(requires_bars = 10)), list(n = ledgr::ledgr_param("period")))) {
        for (name in c(fn, tolower(fn))) {
          expect_error(do.call(ctor, c(list(name, input = input), args)), "causal.*ledgr_indicator", class = "ledgr_invalid_args")
        }
      }
    }
  }
  other <- ledgr::ledgr_ind_ttr("DEMA", input = "close", requires_bars = 20)
  expect_identical(other$id, "ttr_dema")
  expect_identical(ledgr:::ledgr_feature_certify(other)$certification, "custom")
  other$params$ttr_version <- "0.0.0"
  expect_error(ledgr:::ledgr_feature_certify(other), class = "ledgr_indicator_provider_version_mismatch")
  bundle <- ledgr::ledgr_ind_ttr_outputs("BBands", "close", n = 3)
  stale <- bundle$indicators[[1]]
  stale$params$ttr_version <- "0.0.0"
  expect_error(ledgr:::ledgr_feature_certify(stale), class = "ledgr_indicator_provider_version_mismatch")
})

test_that("a saved catalogue claim cannot switch history when its fingerprint includes the clock", {
  skip_if_not_installed("TTR")
  # LDG-3391. Former catalogue declarations could silently run as custom
  # on one path and use a different segment on inspection.
  sma <- ledgr::ledgr_ind_ttr("SMA", "close", n = 3)
  sma$history_class <- "bounded"
  sma$gap_contract <- "strict_window"
  macd <- ledgr::ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9)
  macd$requires_bars <- macd$stable_after <- 20L
  # A previously custom override can also become a registered width.
  explicit <- ledgr::ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9,
                                  maType = "SMA", requires_bars = 34)
  explicit$history_source <- "declared"
  excluded <- explicit
  excluded$input_carry <- "excluded"
  explicit$history_class <- "bounded"
  explicit$gap_contract <- "strict_window"
  for (indicator in list(sma, macd, explicit, excluded)) {
    def <- ledgr:::ledgr_precompute_feature_def_from_indicator(indicator)
    expect_error(ledgr:::ledgr_feature_certify(def), class = "ledgr_indicator_history_contradiction")
    def$fingerprint <- ledgr:::ledgr_active_feature_fingerprint(def)
    expect_error(ledgr:::ledgr_feature_certify(def), class = "ledgr_indicator_history_contradiction")
  }
})

test_that("WMA resolves at the period boundary and restarts only on the promised barriers", {
  skip_if_not_installed("TTR")
  wma <- function(n, ...) ledgr::ledgr_ind_ttr("WMA", input = "close", n = n, ...)
  for (n in list(1, 1L)) {
    def <- wma(n)
    expect_identical(def$id, "ttr_wma_1")
    expect_identical(def$history_class, "history_dependent")
    expect_identical(def$input_carry, "eligible")
    expect_identical(def$required_fields, "close")
    expect_identical(def$stable_after, 1L)
    expect_identical(def$requires_bars, 1L)
    expect_error(wma(n, history_class = "bounded"), class = "ledgr_indicator_history_contradiction")
  }
  expect_error(wma(2, history_class = "history_dependent"), class = "ledgr_indicator_history_contradiction")
  days <- as.Date("2021-01-04") + 0:9
  axis <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  x <- c(10, 11, 12, 99, NA, NA, 17, 18, 19, 20)
  for (terminal in c(FALSE, TRUE)) local({
    life <- data.frame(instrument_id = "AAA", effective_from = axis[4], effective_to = axis[7],
                       knowledge_time = axis[1] - 3600, assertion = "known_inactive")
    if (terminal) life$terminal_event <- "delisted"
    snap <- session_snapshot(list(AAA = x), days = days, lifetime = life)
    on.exit(ledgr::ledgr_snapshot_close(snap))
    exp <- ledgr::ledgr_experiment(snap, function(ctx, params) ctx$hold(),
      features = ledgr::ledgr_feature_map(one = wma(1), two = wma(2)),
      universe = ledgr::ledgr_universe_members("u"), valuation_policy = ledgr::ledgr_valuation_stale(10),
      opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-13T21:00:00Z")
    for (n in 1:2) {
      f <- c("one", "two")[n]
      cells <- ledgr::ledgr_history_frame(ctx, feature = f, layout = "long", lookback = Inf,
                                          instruments = "decision_axis", min_observations = 0)
      ref <- rep(NA_real_, 10)
      spans <- if (terminal || n == 1) list(1:3, 7:10) else list(c(1:3, 7:10))
      ready <- rep(FALSE, 10)
      for (ix in spans) {
        ref[ix] <- as.numeric(TTR::WMA(x[ix], n = n))
        ready[ix[n:length(ix)]] <- TRUE
      }
      expect_identical(cells$value, ref)
      expect_identical(cells$ready, ready)
      expect_identical(cells$calculation_valid, is.finite(ref))
      expect_true(all(cells$missing_reason[ready & is.na(ref)] == "calculation_non_finite"))
    }
  })
})

test_that("wide and long history report selection counts and reach for both WMA variants", {
  skip_if_not_installed("TTR")
  x <- c(10, 11, 12, NA, NA, 16, 17, 18, NA, 20)
  snap <- session_snapshot(list(AAA = x), days = as.Date("2021-01-04") + 0:9)
  on.exit(ledgr::ledgr_snapshot_close(snap))
  exp <- ledgr::ledgr_experiment(snap, function(ctx, params) ctx$hold(),
    features = lapply(1:2, function(n) ledgr::ledgr_ind_ttr("WMA", input = "close", n = n)),
    universe = ledgr::ledgr_universe_members("u"), valuation_policy = ledgr::ledgr_valuation_stale(10),
    history_policy = ledgr::ledgr_history_policy(price_carry = 1, output_carry = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-13T21:00:00Z")
  for (n in 1:2) {
    ref <- c(as.numeric(TTR::WMA(c(10, 11, 12, 12), n = n)), NA_real_,
             as.numeric(TTR::WMA(c(16, 17, 18, 18, 20), n = n)))
    ref[5] <- ref[4]
    for (lookback in c(Inf, 5)) for (layout in c("wide", "long")) {
      h <- ledgr::ledgr_history_frame(ctx, feature = paste0("ttr_wma_", n), layout = layout, lookback = lookback,
                                      instruments = "decision_axis", min_observations = 0)
      info <- ledgr::ledgr_history_info(h)
      ix <- if (is.infinite(lookback)) 1:10 else 6:10
      expect_identical(if (layout == "long") h$value else h$AAA, ref[ix])
      expect_identical(info$selection$required_input_count, length(ix))
      expect_identical(info$selection$carried_input_count, sum(ix %in% c(4, 9)))
      expect_identical(info$selection$carried_input_share, 0.2)
      expect_identical(info$used_before_window, n == 1 && lookback == 5)
      if (layout == "long") {
        expect_identical(h$output_carried, ix == 5)
        expect_identical(h$input_carried, ix %in% c(4, 9))
      }
    }
  }
})

# LDG-3389. The old slow-only width admitted a reversed MACD 14 bars early.
test_that("MACD keeps period order and waits for the longer average plus the signal", {
  skip_if_not_installed("TTR")
  rules <- ledgr::ledgr_ind_ttr_warmup_rules()
  expect_identical(rules$formula[rules$ttr_fn == "MACD"], "max(nFast, nSlow) + nSig - 1")
  bars <- ttr_bars()
  for (period in list(c(12, 26, 9), c(26, 12, 9), c(12, 12, 9), c(1, 2, 1))) {
    for (sma in c(FALSE, TRUE)) for (percent in c(FALSE, TRUE)) {
      args <- list(nFast = period[1], nSlow = period[2], nSig = period[3], percent = percent)
      if (sma) args$maType <- "SMA"
      w <- as.integer(max(period[1:2]) + period[3] - 1)
      bundle <- do.call(ledgr::ledgr_ind_ttr_outputs, c(list("MACD", "close"), args))
      for (i in 1:3) {
        def <- bundle$indicators[[i]]
        case <- list(fn = "MACD", input = "close", output = c("macd", "signal", "histogram")[i], args = args, width = w)
        expect_identical(def$params$args, args)
        expect_identical(def$params$output, case$output)
        expect_identical(def$requires_bars, w)
        expect_identical(def$stable_after, w)
        expect_identical(def$history_class, "history_dependent")
        expect_identical(def$series_fn(bars)[w:80], ttr_direct(case, bars)[w:80])
        if (w == 34L && period[1] == 26) {
          ttr_check_segments(case, bars[1:33, ])
          ttr_check_segments(case, bars, c(41L, 46L))
        }
      }
    }
  }
  for (ctor in list(ledgr::ledgr_ind_ttr, ledgr::ledgr_ind_ttr_outputs)) {
    base <- list(ttr_fn = "MACD", input = "close", nFast = 26, nSlow = 12, nSig = 9)
    if (identical(ctor, ledgr::ledgr_ind_ttr)) base$output <- "signal"
    for (p in c("nFast", "nSlow", "nSig")) for (bad in list(0, -1, 1.5, Inf, NA_real_, 2^31, .Machine$integer.max)) {
      args <- base
      args[[p]] <- bad
      expect_error(do.call(ctor, args), class = "ledgr_invalid_args")
    }
    custom <- do.call(ctor, c(base, list(requires_bars = 36L)))
    for (def in if (is.null(base$output)) custom$indicators else list(custom)) {
      expect_identical(def$requires_bars, 36L)
      expect_identical(def$history_source, "default")
    }
  }
})

test_that("parameterized WMA and reversed MACD resolve on sweep and explicit precompute", {
  skip_if_not_installed("TTR")
  bars <- ttr_bars()
  snap <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snap))
  pending <- ledgr::ledgr_ind_ttr("WMA", "close", n = ledgr::ledgr_param("n"))
  expect_null(pending$params$ttr_version)
  signals <- ledgr::ledgr_ind_ttr_outputs("MACD", "close", nFast = ledgr::ledgr_param("fast"), nSlow = 12, nSig = 9)
  exp <- ledgr::ledgr_experiment(snap, function(ctx, params) {
    if (ctx$ts_utc %in% c("2020-02-02T00:00:00Z", "2020-02-03T00:00:00Z")) {
      signalCondition(structure(list(value = c(ctx$weighted[[1]], ctx$macd_macd[[1]], ctx$macd_signal[[1]],
                                              ctx$macd_histogram[[1]])), class = c("observed", "condition")))
    }
    ctx$hold()
  }, features = ledgr::ledgr_feature_map(weighted = pending, signals), opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list(), feature = list(n = 1, fast = 26)),
                                 two = list(strategy = list(), feature = list(n = 2L, fast = 26)))
  ref <- TTR::MACD(bars$close, nFast = 26, nSlow = 12, nSig = 9)
  for (payload in list(NULL, ledgr::ledgr_precompute_features(exp, grid))) {
    seen <- list()
    sweep <- withCallingHandlers(ledgr::ledgr_sweep(exp, grid, precomputed_features = payload, stop_on_error = TRUE),
      observed = function(e) seen[[length(seen) + 1L]] <<- e$value)
    expect_identical(sweep$status, c("DONE", "DONE"))
    expect_length(seen, 4L)
    for (n in 1:2) {
      y <- TTR::WMA(bars$close, n = n)
      expect_identical(seen[[2 * n - 1]], c(y[33], NA, NA, NA))
      expect_identical(seen[[2 * n]], c(y[34], as.numeric(ref[34, ]), unname(ref[34, 1] - ref[34, 2])))
    }
  }
})

test_that("sealed decisions and fills use each history's own provider value", {
  skip_if_not_installed("TTR")
  check <- function(bars, def, direct, at, rule) {
    snap <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted")
    on.exit(ledgr::ledgr_snapshot_close(snap))
    strategy <- function(ctx, params) {
      y <- ctx$flat()
      if (ctx$ts_utc == params$at) {
        z <- ctx$indicator[["AAA"]]
        signalCondition(structure(list(value = z), class = c("provider_seen", "condition")))
        if (isTRUE(switch(params$rule, rsi = z > 50, wma = z > 101, macd = z < 5))) y[] <- 1
      }
      y
    }
    exp <- ledgr::ledgr_experiment(snap, strategy, features = ledgr::ledgr_feature_map(indicator = def),
      opening = ledgr::ledgr_opening(10000), cost_model = ledgr::ledgr_cost_zero(),
      history_policy = ledgr::ledgr_history_policy(price_carry = NULL, output_carry = NULL))
    tick <- sprintf("%sT00:00:00Z", at)
    want <- as.numeric(direct[match(as.Date(at), as.Date(bars$ts_utc))])
    trade <- isTRUE(switch(rule, rsi = want > 50, wma = want > 101, macd = want < 5))
    seen <- NULL
    bt <- withCallingHandlers(ledgr::ledgr_run(exp, params = list(at = tick, rule = rule)),
                               provider_seen = function(e) seen <<- e$value)
    on.exit(close(bt), add = TRUE, after = FALSE)
    expect_identical(seen, want)
    expect_identical(ledgr::ledgr_run_fills(bt)$side, if (trade) c("BUY", "SELL") else character())
  }
  path <- function(x, spread) {
    bars <- ttr_bars(length(x))
    bars$close <- bars$open <- as.numeric(x)
    bars$high <- x + spread
    bars$low <- x - spread
    bars$volume <- 1000
    bars
  }
  a <- c(56.45, 51.82, 71, 78.31, 65.61, 51.58, 66.58, 53.87, 50.2, 56.27,
         67.63, 79.25, 51.57, 54.98, 72.7, 51.82, 52, 53, 54, 55)
  for (x in list(a, replace(a, 1, 51.82))) for (spread in 0:1) {
    check(path(x, spread), ledgr::ledgr_ind_ttr("RSI", "close", n = 14, maType = "SMA"),
          TTR::RSI(x, n = 14, maType = "SMA"), "2020-01-16", "rsi")
  }
  for (ix in list(1:10, 2:10)) {
    bars <- path(101:110, 1)[ix, ]
    check(bars, ledgr::ledgr_ind_ttr("WMA", "close", n = 1), TTR::WMA(bars$close, n = 1), "2020-01-02", "wma")
  }
  for (change in c(0, 10)) {
    bars <- ttr_bars()
    bars[40, 3:6] <- bars[40, 3:6] + change
    def <- ledgr::ledgr_ind_ttr("MACD", "close", output = "signal", nFast = 26, nSlow = 12, nSig = 9, maType = "SMA")
    ref <- TTR::MACD(bars$close, nFast = 26, nSlow = 12, nSig = 9, maType = "SMA")
    check(bars, def, ref[, "signal"], "2020-02-29", "macd")
  }
})
