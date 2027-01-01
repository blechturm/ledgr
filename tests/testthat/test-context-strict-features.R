# Availability-aware strict features: bounded windows on the expected-session
# mask, carried and strict inputs, segments that restart, the separate
# evidence planes with output carry, terminal intervals, built-in identity,
# custom definitions with built-in IDs and stored IDs, and the same values on
# every route.
# contracts.md#contract-context-strict-features
#
# Independent references: hand window arithmetic on literal closes,
# isolated scalar windows, the mean of sealed closes and the pin's recorded refusals
# (fixtures/features/refusals.csv; PROVENANCE.md there).

# The long history of feature `name` for AAA at the last of `days`, on
# declared sessions with closes `close`, the history `policy` and optional
# lifetime facts. Every instrument is admitted (min_observations = 0).
strict_cells <- function(close, feature, policy = ledgr::ledgr_history_policy(), lifetime = NULL,
                         days = as.Date("2021-01-04") + seq_along(close) - 1L) {
  snapshot <- session_snapshot(list(AAA = close), days = days, lifetime = lifetime)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(f = feature), history_policy = policy,
    valuation_policy = ledgr::ledgr_valuation_stale(10), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  last <- format(as.POSIXct(paste(max(days), "21:00:00"), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = last)
  as.data.frame(ledgr::ledgr_history_frame(ctx, feature = "f", lookback = Inf, instruments = "decision_axis",
                                           layout = "long", min_observations = 0))
}

# LDG-3387: prefix sums leaked older bars into RSI and raw SMA. Expanded
# EMA weights changed rounding, even on a flat price. Use isolated windows.
test_that("native series agree exactly with isolated windows at their own widths", {
  x <- c(100.01, 98.42, 105.15, 98.99, 102.21, 100.1, 100.1, 100.1, 100.1, 100.1, 100.10000001, 101)
  for (n in c(1L, 3L)) {
    for (def in list(ledgr::ledgr_ind_sma(n), ledgr::ledgr_ind_ema(n), ledgr::ledgr_ind_rsi(n),
                     ledgr::ledgr_ind_returns(n))) {
      w <- def$requires_bars
      expect_identical(def$stable_after, w)
      series <- function(z) def$series_fn(data.frame(close = z), def$params)
      ref <- rep(NA_real_, length(x))
      for (i in seq.int(w, length(x))) {
        window <- x[seq.int(i - w + 1L, i)]
        ref[i] <- def$fn(data.frame(close = window))
      }
      expect_identical(series(x), ref, info = def$id)
      expect_identical(series(head(x, w - 1L)), rep(NA_real_, w - 1L))
      expect_identical(series(c(x, 500, 3))[seq_along(x)], ref)
      expect_identical(series(c(1e6, 10, x))[2L + seq.int(w, length(x))], ref[seq.int(w, length(x))])
      cells <- strict_cells(x, def, ledgr::ledgr_history_policy(output_carry = NULL))
      expect_identical(cells$value, ref, info = def$id)
      expect_identical(cells$ready, seq_along(x) >= w)
      expect_identical(cells$calculation_valid, !is.na(ref))
    }
  }

  # Three changes per window. Loss-free includes a completely flat window.
  rsi <- ledgr::ledgr_ind_rsi(3)
  expect_identical(rsi$series_fn(data.frame(close = c(1:4, 4, 4, 4, 3, 2, 1)), rsi$params),
                   c(NA, NA, NA, 100, 100, 100, 100, 0, 0, 0))
  ema <- ledgr::ledgr_ind_ema(3)
  expect_identical(ema$fn(data.frame(close = c(10, 14, 8, 11))), 10.5)
  # Even one step can drift when the two rounded products are added.
  flat <- data.frame(close = rep(99.99, 11))
  ema <- ledgr::ledgr_ind_ema(10)
  expect_identical(ema$fn(flat), 99.99)
  expect_identical(ema$series_fn(flat, ema$params)[11], 99.99)
  expect_identical(ema$params$calculation, 1L)
  expect_identical(rsi$params$calculation, 1L)
})

test_that("native windows forget earlier prices and ignore later sessions", {
  # Stage 4 history, a flat spell, the Stage 8 cancellation case and the
  # seed-37 tie. Offset 41 is coprime to all four window widths.
  path <- function(seed) withr::with_seed(seed, 100 * exp(cumsum(rnorm(900, 0, 0.016))))
  ticks <- withr::with_seed(37, (10000 + cumsum(sample(-2:2, 7200, replace = TRUE))) / 100)
  tail_prices <- c(rep(100.10, 25), 56.45, 51.82, 71, 78.31, 65.61, 51.58, 66.58, 53.87,
                   50.2, 56.27, 67.63, 79.25, 51.57, 54.98, 72.7, 51.82, 52, 53, 54, 55,
                   ticks[3257:3336])
  x <- path(17)
  changed <- replace(x, 1:41, path(234)[1:41])
  for (def in list(ledgr::ledgr_ind_sma(20), ledgr::ledgr_ind_ema(10), ledgr::ledgr_ind_rsi(14),
                   ledgr::ledgr_ind_returns(1))) {
    series <- function(z) def$series_fn(data.frame(close = z), def$params)
    all_prices <- c(x, tail_prices)
    w <- def$requires_bars
    expected <- vapply(seq.int(w, length(all_prices)), function(i) {
      def$fn(data.frame(close = all_prices[seq.int(i - w + 1L, i)]))
    }, 0)
    ref <- c(rep(NA_real_, w - 1L), expected)
    expect_identical(series(all_prices), ref, info = def$id)
    expect_identical(series(x), ref[seq_along(x)], info = def$id)
    retained <- seq.int(41L + w, length(x))
    expect_identical(series(changed)[retained], ref[retained], info = def$id)
    expect_identical(series(x[-(1:41)])[retained - 41L], ref[retained], info = def$id)
    # Change only the first price of the cancellation case, then remove
    # everything through that price. The next 15 closes nearly balance.
    from <- length(x) + 26L
    at <- seq.int(from + w, length(all_prices))
    expect_identical(series(replace(all_prices, from, 51.82))[at], ref[at], info = def$id)
    expect_identical(series(all_prices[-seq_len(from)])[at - from], ref[at], info = def$id)
  }
})

# LDG-3387: a changed bar outside RSI's window, or a constant price above
# a rounded-down EMA, used to buy and sell. Hold for one pulse only.
test_that("strict native comparisons trade only on real crosses on both clocks", {
  a <- c(withr::with_seed(1, round(runif(39, 90, 110), 2)), rep(c(100, 100.10), length.out = 21), rep(100, 20))
  a[39] <- 100.01
  b <- replace(a, 39, 100.04)
  ticks <- withr::with_seed(37, (10000 + cumsum(sample(-2:2, 7200, replace = TRUE))) / 100)
  prefix <- withr::with_seed(1, round(runif(26, 4.25, 5.75) * 20, 4))
  prices <- list(A = a, B = b, Flat = rep(100, 80), Decimal = rep(100.10, 80),
                 Cross = replace(rep(100, 80), 60, 100.00000001),
                 Tie = c(prefix, rep(c(99, 101), 16), rep(100, 22)),
                 Boundary = ticks[3257:3336])
  rsi <- ledgr::ledgr_ind_rsi(14)
  ema <- ledgr::ledgr_ind_ema(10)
  sma <- ledgr::ledgr_ind_sma(20)
  features <- ledgr::ledgr_feature_map(strength = rsi, smooth = ema, average = sma)
  strategy <- function(ctx, params) {
    y <- ctx$flat()
    if (ctx$ts_utc == params$at) {
      signalCondition(structure(list(rsi = ctx$strength, ema = ctx$smooth, sma = ctx$average),
                                class = c("decision_observed", "condition")))
      y[c("A", "B")] <- as.numeric(ctx$strength[c("A", "B")] > 50)
      for (id in c("Flat", "Decimal", "Cross")) y[id] <- as.numeric(ctx$close[[id]] > ctx$smooth[[id]])
      for (id in c("Tie", "Boundary")) y[id] <- as.numeric(ctx$close[[id]] > ctx$average[[id]])
    }
    y
  }
  check_clock <- function(declared) {
    days <- as.Date("2020-01-01") + 0:79
    if (declared) {
      snapshot <- session_snapshot(prices, days = days)
      universe <- ledgr::ledgr_universe_members("u")
    } else {
      bars <- constant_bars(prices)
      bars$high <- bars$close + 1
      bars$low <- bars$close - 1
      snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"),
                                                price_basis = "split_adjusted")
      universe <- names(prices)
    }
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    exp <- ledgr::ledgr_experiment(snapshot, strategy, features = features, universe = universe,
      opening = ledgr::ledgr_opening(10000), cost_model = ledgr::ledgr_cost_zero(),
      history_policy = ledgr::ledgr_history_policy(output_carry = NULL))
    at <- if (declared) "2020-02-29T21:00:00Z" else "2020-02-29T00:00:00Z"
    pulse <- NULL
    bt <- withCallingHandlers(ledgr::ledgr_run(exp, params = list(at = at), run_id = "threshold"),
                              decision_observed = function(e) pulse <<- e)
    on.exit(close(bt), add = TRUE, after = FALSE)
    fills <- ledgr::ledgr_run_fills(bt)
    expect_identical(unname(pulse$rsi[c("A", "B")]), c(50, 50))
    expect_identical(unname(pulse$ema[c("Flat", "Decimal")]), c(100, 100.10))
    expect_identical(unname(pulse$sma[c("Flat", "Tie")]), c(100, 100))
    for (id in names(prices)) {
      kind <- switch(id, A = , B = "rsi", Tie = , Boundary = "sma", "ema")
      def <- list(rsi = rsi, sma = sma, ema = ema)[[kind]]
      value <- pulse[[kind]]
      bars <- data.frame(close = prices[[id]])
      scalar <- def$fn(bars[(61L - def$requires_bars):60L, , drop = FALSE])
      expect_identical(def$series_fn(bars, def$params)[60], scalar, info = id)
      expect_identical(value[[id]], scalar, info = id)
    }
    # The seed-37 tie is in cents. Compare stored doubles on this runtime.
    stored <- DBI::dbGetQuery(ledgr:::get_connection(snapshot),
      "SELECT close FROM snapshot_bars WHERE instrument_id = 'Boundary' ORDER BY ts_utc")$close
    expect_identical(stored, prices$Boundary)
    limit <- mean(stored[41:60])
    expect_identical(pulse$sma[["Boundary"]], limit)
    expected <- c("Cross", if (stored[60] > limit) "Boundary")
    expect_identical(sort(fills$instrument_id[fills$side == "BUY"]), sort(expected))
    expect_identical(sort(fills$instrument_id[fills$side == "SELL"]), sort(expected))
  }
  check_clock(FALSE)
  check_clock(TRUE)
})

test_that("a volume-dependent feature never calculates with a carried volume across a missing print", {
  feature <- ledgr::ledgr_indicator("volume_sum", function(window) sum(window$volume), requires_bars = 2,
    history_class = "bounded", required_fields = c("close", "volume"))
  cells <- strict_cells(c(10, 11, NA, 13, 14), feature)
  expect_identical(cells$value, c(NA, 200, NA, NA, 200))
  expect_identical(cells$calculation_valid, c(FALSE, TRUE, FALSE, FALSE, TRUE))
  # The missing volume ends the segment; session 4 starts its two-row warmup.
  expect_identical(cells$missing_reason[3:4], c("required_input_missing", "not_ready"))
})

test_that("a bounded window counts only expected sessions, and prints inside a known-inactive interval enter no calculation", {
  # Sessions 3 and 4 are inactive for both, known from session 2. AAA has no
  # print there; BBB prints 24 and 26 anyway.
  days <- as.Date("2021-01-04") + 0:4
  axis <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  snapshot <- session_snapshot(list(AAA = c(10, 12, NA, NA, 18), BBB = c(20, 22, 24, 26, 28)), days = days,
    lifetime = data.frame(instrument_id = c("AAA", "BBB"), effective_from = axis[[3L]] - 6.5 * 3600,
                          effective_to = axis[[5L]] - 6.5 * 3600, knowledge_time = axis[[2L]] + 3600,
                          assertion = "known_inactive", terminal_event = NA_character_))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(sma = ledgr::ledgr_ind_sma(2)), valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-08T21:00:00Z")
  wide <- ledgr::ledgr_history_frame(ctx, feature = "sma", lookback = Inf, instruments = "decision_axis", min_observations = 0)
  # Session 5's window is sessions 2 and 5: (12 + 18) / 2 and (22 + 28) / 2.
  expect_identical(wide$AAA, c(NA, 11, NA, NA, 15))
  expect_identical(wide$BBB, c(NA, 21, NA, NA, 25))
})

test_that("built-in SMA and returns keep exact values on carried and strict inputs; returns never use a carried price", {
  close <- c(10, 11, NA, 13, 12, 14)
  carried <- strict_cells(close, ledgr::ledgr_ind_sma(3))
  # Session 3's close is carried from 11. Tolerance: the hand means sum in
  # another order than the package's window mean (at most a few ulps).
  expect_equal(carried$value, c(NA, NA, 32 / 3, 35 / 3, 12, 13), tolerance = 1e-12)
  expect_identical(carried$input_carried, c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE))
  strict <- strict_cells(close, ledgr::ledgr_ind_sma(3), policy = ledgr::ledgr_history_policy(price_carry = NULL))
  expect_equal(strict$value, c(NA, NA, NA, NA, NA, 13), tolerance = 1e-12)
  # A one-session return is (close - previous close) / previous close.
  returns <- c(NA, (11 - 10) / 10, NA, NA, (12 - 13) / 13, (14 - 12) / 12)
  expect_identical(strict_cells(close, ledgr::ledgr_ind_returns(1))$value, returns)
  expect_identical(strict_cells(close, ledgr::ledgr_ind_returns(1), policy = ledgr::ledgr_history_policy(price_carry = NULL))$value,
                   returns)
})

test_that("a history-dependent definition restarts after a gap beyond the carry horizon", {
  # Its value is the position within its segment. With a one-session carry
  # horizon, session 3 is carried and session 4 ends the segment.
  position <- ledgr::ledgr_indicator("seg_position", fn = function(window) 1, requires_bars = 1, history_class = "history_dependent",
                                     required_fields = "close", series_fn = function(bars, params) as.numeric(seq_len(nrow(bars))))
  cells <- strict_cells(c(10, 11, NA, NA, 14, 15), position, policy = ledgr::ledgr_history_policy(price_carry = 1))
  expect_identical(cells$value, c(1, 2, 3, NA, 1, 2))
})

test_that("stable_after is the first-valid boundary, separate from the window width, and applies again after a restart", {
  # A mean of the last two closes, first valid at the fourth row.
  late <- ledgr::ledgr_indicator("late_mean", fn = function(window) mean(window$close), requires_bars = 2, stable_after = 4,
                                 history_class = "bounded", required_fields = "close")
  cells <- strict_cells(c(10, 11, 12, 13), late)
  expect_identical(cells$value, c(NA, NA, NA, 12.5))
  expect_identical(cells$ready, c(FALSE, FALSE, FALSE, TRUE))
  expect_identical(cells$missing_reason, c("not_ready", "not_ready", "not_ready", ""))

  # The window handed to fn: its row count times 1000 plus its last close.
  # Closes 10, 11, 12, -, 14, 15, 16, then six missing, then 24 to 28; the
  # default policy carries up to five sessions, so session 13 ends the
  # segment and the new one is ready again at its fourth row (session 17).
  close <- c(10, 11, 12, NA, 14, 15, 16, rep(NA, 6L), 24, 25, 26, 27, 28)
  width <- ledgr::ledgr_indicator("width_probe", fn = function(window) nrow(window) * 1000 + tail(window$close, 1L),
                                  requires_bars = 2, stable_after = 4, history_class = "bounded", required_fields = "close")
  expect_identical(strict_cells(close, width)$value,
                   c(NA, NA, NA, 2012, 2014, 2015, 2016, 2016, 2016, 2016, 2016, 2016, NA, NA, NA, NA, 2027, 2028))
})

test_that("SMA and returns restart over carried and strict segments as hand arithmetic gives", {
  close <- c(10, 11, 12, NA, 14, 15, 16, rep(NA, 6L), 24, 25, 26, 27, 28)
  # Carried closes: 12 at session 4 and 16 at sessions 8 to 12; session 13
  # is beyond the horizon.
  expect_identical(strict_cells(close, ledgr::ledgr_ind_sma(2))$value,
                   c(NA, 10.5, 11.5, 12, 13, 14.5, 15.5, 16, 16, 16, 16, 16, NA, NA, 24.5, 25.5, 26.5, 27.5))
  expect_identical(strict_cells(close, ledgr::ledgr_ind_sma(2), policy = ledgr::ledgr_history_policy(price_carry = NULL))$value,
                   c(NA, 10.5, 11.5, NA, NA, 14.5, 15.5, rep(NA, 7L), 24.5, 25.5, 26.5, 27.5))
  returns <- c(NA, (11 - 10) / 10, (12 - 11) / 11, NA, NA, (15 - 14) / 14, (16 - 15) / 15, rep(NA, 7L),
               (25 - 24) / 24, (26 - 25) / 25, (27 - 26) / 26, (28 - 27) / 27)
  expect_identical(strict_cells(close, ledgr::ledgr_ind_returns(1))$value, returns)
  expect_identical(strict_cells(close, ledgr::ledgr_ind_returns(1), policy = ledgr::ledgr_history_policy(price_carry = NULL))$value,
                   returns)
})

test_that("raw missingness, input carry, readiness, validity and output carry are separate planes", {
  close <- c(10, 11, NA, 13, NA, NA, 16, 17)
  carried <- strict_cells(close, ledgr::ledgr_ind_sma(2))
  # Carried closes: 10, 11, 11, 13, 13, 13, 16, 17.
  expect_identical(carried$value, c(NA, 10.5, 11, 12, 13, 13, 14.5, 16.5))
  expect_identical(carried$observed, c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, TRUE, TRUE))
  expect_identical(carried$input_carried, c(FALSE, FALSE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE))
  expect_identical(carried$ready, c(FALSE, rep(TRUE, 7L)))
  expect_identical(carried$output_carried, rep(FALSE, 8L))
  expect_identical(carried$missing_reason, c("not_ready", rep("", 7L)))

  # Returns never consume a carried close.
  returns <- strict_cells(close, ledgr::ledgr_ind_returns(1))
  expect_identical(returns$missing_reason, c("not_ready", "", "carried_input_excluded", "not_ready", "carried_input_excluded",
                                             "carried_input_excluded", "not_ready", ""))

  # Strict input with outputs carried up to three sessions: session 3 and 5
  # take session 2's value (ages 1 and 3), session 6 is past the age limit,
  # and sessions 4 and 7 have their own input but re-warm.
  output <- strict_cells(close, ledgr::ledgr_ind_sma(2), policy = ledgr::ledgr_history_policy(price_carry = NULL, output_carry = 3))
  expect_identical(output$value, c(NA, 10.5, 10.5, NA, 10.5, NA, NA, 16.5))
  expect_identical(output$output_carried, c(FALSE, FALSE, TRUE, FALSE, TRUE, FALSE, FALSE, FALSE))
  expect_identical(as.numeric(output$carry_age_sessions), c(NA, 0, 1, NA, 3, NA, NA, 0))
  expect_identical(output$missing_reason, c("not_ready", "", "output_carried", "not_ready", "output_carried",
                                            "output_carry_expired", "not_ready", ""))
  expect_identical(output$calculation_valid, c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE))
})

test_that("a terminal interval ends carry and bounded windows, which restart after the relisting", {
  # Delisted from session 4 to session 7: its print of 99 at session 4 is
  # not used, session 8 has no print and nothing is carried past the barrier.
  days <- as.Date("2021-01-04") + c(0:4, 7:11)
  axis <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  delisting <- data.frame(instrument_id = "AAA", effective_from = axis[[4L]], effective_to = axis[[7L]],
                          knowledge_time = axis[[1L]] - 3600, assertion = "known_inactive", terminal_event = "delisted")
  cells <- strict_cells(c(10, 11, 12, 99, NA, NA, 17, NA, 19, 20), ledgr::ledgr_ind_sma(2), lifetime = delisting, days = days)
  expect_identical(cells$value, c(NA, 10.5, 11.5, NA, NA, NA, NA, NA, NA, 19.5))
  expect_identical(cells$input_carried, rep(FALSE, 10L))
  expect_identical(cells$barrier_reason[3:4], c("", "terminal"))
  expect_identical(cells$missing_reason[7:10], c("not_ready", "required_input_missing", "not_ready", ""))
})

# LDG-3334: a clipped write must not move overlaps or fill an uncovered cell.
test_that("contiguous fact planes agree with irregular reads of the same observations", {
  materialize <- ledgr:::ledgr_history_segments_materialize
  # AAA starts unknown. At cutoff 2 the newer [3, 5) assertion wins,
  # including its later row tied at the same two clocks.
  segments <- list(
    off = c(1L, 5L), count = c(4L, 1L),
    observation_from = c(1L, 2L, 3L, 3L, 1L),
    observation_to = c(7L, 7L, 5L, 5L, 7L),
    knowledge_from = c(0, 0, 2, 2, 0),
    state = c(1L, 2L, 3L, 4L, 1L),
    state_levels = c("unknown", "active", "inactive", "corrected")
  )
  read <- function(columns, cutoff = 2, ids = 1:2, facts = segments) {
    materialize(facts, cutoff, columns, ids)$state
  }
  expected <- rbind(c("active", "corrected", "corrected", "active", "active"),
                    rep("unknown", 5L))
  expect_identical(read(2:6), expected)
  expect_identical(read(2:6, cutoff = 1)[1L, ], rep("active", 5L))
  expect_identical(read(2:6), read(6:2)[, 5:1, drop = FALSE])
  expect_identical(read(3L), read(c(3L, 3L))[, 1L, drop = FALSE])
  expect_identical(read(c(2L, 5L, 3L, 4L, 6L)), expected[, c(1, 4, 2, 3, 5)])
  expect_identical(read(c(2L, 2L, 4L, 5L, 6L)), expected[, c(1, 1, 3, 4, 5)])
  expect_identical(read(integer()), matrix(character(), 2L, 0L))

  err <- function(columns, facts = segments) {
    tryCatch(read(columns, ids = 1L, facts = facts), error = identity)
  }
  error <- err(5:7)
  fallback_error <- err(7:5)
  expect_s3_class(error, "ledgr_history_segment_missing")
  expect_identical(class(error), class(fallback_error))
  message <- function(x) if (inherits(x, "error")) conditionMessage(x) else NULL
  expect_identical(message(error), message(fallback_error))
  expect_identical(message(error),
                   "History segments do not cover the requested observation plane.")
  uncovered <- segments
  uncovered$observation_to[1:2] <- 5L
  expect_s3_class(err(3:5, uncovered), "ledgr_history_segment_missing")
  expect_s3_class(err(c(-2147483647L, -2147483646L), segments), "ledgr_history_segment_missing")
})

# LDG-3334: a raw fact start can precede the first resolved terminal hit.
test_that("the first terminal barrier follows the resolved prefix after a correction", {
  axis <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 86400 * 0:5
  # Both facts start on day 2. At the early cutoff the delisting wins
  # through day 4. The later correction clears days 2-3, not day 4.
  life <- data.frame(instrument_id = c("AAA", "AAA"), fact_id = c("terminal", "correction"),
    effective_from = axis[c(2L, 2L)], effective_to = axis[c(5L, 4L)],
    knowledge_time = axis[c(1L, 3L)], assertion = c("known_inactive", "known_active"),
    terminal_event = c("delisted", NA_character_))
  terminal <- ledgr:::ledgr_history_terminal_segments(list(lifetime = life), c("AAA", "BBB"), axis, NULL)
  substrate <- structure(list(substrate_version = ledgr:::ledgr_history_substrate_version,
    axis = axis, instrument_ids = c("AAA", "BBB"), segments = list(lifetime_terminal = terminal)),
    class = c("ledgr_history_substrate", "list"))
  planes <- ledgr:::ledgr_history_substrate_terminal_planes
  early <- planes(substrate, axis[[2L]], instrument_idx = 1L)
  expect_identical(as.logical(early$asserted), c(FALSE, TRUE, TRUE, TRUE, FALSE, FALSE))
  expect_identical(as.logical(early$sticky), c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE))
  later <- planes(substrate, axis[[6L]], instrument_idx = 1L)
  expect_identical(as.logical(later$asserted), c(FALSE, FALSE, FALSE, TRUE, FALSE, FALSE))
  expect_identical(as.logical(later$sticky), c(FALSE, FALSE, FALSE, TRUE, TRUE, TRUE))
  late_window <- planes(substrate, axis[[6L]], 5:6, 1L)
  expect_identical(as.logical(late_window$asserted), c(FALSE, FALSE))
  expect_identical(as.logical(late_window$sticky), c(TRUE, TRUE))
  multi <- planes(substrate, axis[[6L]], instrument_idx = 1:2)
  expect_identical(multi$sticky[1L, , drop = FALSE], later$sticky)
  expect_identical(as.logical(multi$sticky[2L, ]), rep(FALSE, 6L))
})

test_that("only canonical built-ins certify as built-in, and a definition claiming that identity computes with the package's functions", {
  certify <- function(x) ledgr:::ledgr_feature_certify(x)$certification
  expect_identical(certify(ledgr::ledgr_ind_sma(3)), "builtin")
  expect_identical(certify(ledgr::ledgr_ind_returns(2)), "builtin")
  # An ID, a source label or a mean of its own claims nothing.
  claimed <- ledgr::ledgr_indicator(id = "sma_3", fn = function(window) mean(window$close) + 1, requires_bars = 3L,
                                    params = list(n = 3L), source = "ledgr", gap_contract = "strict_window")
  expect_identical(certify(claimed), "custom")
  expect_identical(certify(ledgr::ledgr_indicator(id = "ttr_sma_3", fn = function(window) mean(window$close), requires_bars = 3L,
                                                  params = list(n = 3L), source = "TTR")), "custom")
  # A prepared built-in definition whose functions were replaced keeps the
  # built-in's identity, so it is computed with the package's functions.
  tampered <- function(indicator) {
    def <- ledgr:::ledgr_precompute_feature_def_from_indicator(indicator)
    def$fn <- function(window) 999
    def$series_fn <- function(bars, params) rep(999, nrow(bars))
    def
  }
  sma <- tampered(ledgr::ledgr_ind_sma(2L))
  certified <- ledgr:::ledgr_feature_certify(sma)
  expect_identical(certified$certification, "builtin")
  expect_identical(certified$kind, "sma")
  # Computed through the shared feature calculation on closes 10 to 13, the
  # replaced functions never run: SMA(2) and the one-session return.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 100),
                                 cost_model = ledgr::ledgr_cost_zero())
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  series <- ledgr:::ledgr_history_compute_feature_series(substrate,
                                                         list(sma = sma, ret = tampered(ledgr::ledgr_ind_returns(1L))))
  expect_identical(series$sma[1L, ], c(NA, 10.5, 11.5, 12.5))
  expect_identical(series$ret[1L, ], c(NA, (11 - 10) / 10, (12 - 11) / 11, (13 - 12) / 12))
})

test_that("a custom indicator with a built-in ID runs its own function, in any order, and never touches the registry", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 100 + 1:5)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  custom <- ledgr::ledgr_indicator("sma_3", fn = function(window) 42, requires_bars = 3)
  registry <- ledgr::ledgr_indicator_list()
  read <- function(feature, run_id) {
    seen <- new.env()
    withCallingHandlers({
      exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
        signalCondition(structure(list(key = ctx$ts_utc, value = ctx[["sma_3"]][["AAA"]]),
          class = c("decision_observed", "condition")))
        ctx$flat()
      }, features = list(feature), opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
      close(ledgr::ledgr_run(exp, run_id = run_id))
      unname(unlist(mget(sort(ls(seen)), envir = seen)))
    }, decision_observed = function(event) {
      seen[[event$key]] <- event$value })
  }
  # Day 3 to 5: SMA(3) of 101 to 103, 102 to 104, 103 to 105.
  expect_identical(read(ledgr::ledgr_ind_sma(3), "builtin-first"), c(NA, NA, 102, 103, 104))
  expect_identical(read(custom, "custom"), c(NA, NA, 42, 42, 42))
  expect_identical(read(ledgr::ledgr_ind_sma(3), "builtin-again"), c(NA, NA, 102, 103, 104))
  expect_identical(ledgr::ledgr_indicator_list(), registry)
})

test_that("a stored feature ID rebuilds like the constructor, and a fingerprint matching nothing refuses as a run-hash mismatch", {
  stored <- function(...) ledgr:::ledgr_feature_defs_from_config(list(features = list(enabled = TRUE, defs = list(list(...)))))
  expect_identical(refusal_of(stored(id = "sma_0")), refusal_record("features", "stored_sma_0"))
  expect_identical(refusal_of(stored(id = "sma_1.5")), refusal_record("features", "stored_sma_fraction"))
  expect_identical(refusal_of(stored(id = "sma_997", fingerprint = "not-the-builtin")),
                   refusal_record("features", "stored_sma_unknown_fingerprint"))
})

test_that("feature values reach the strategy identically in a run and in a sweep", {
  # AAA misses its print on session 3 and BBB on sessions 2 to 4.
  snapshot <- session_snapshot(list(AAA = c(10, 11, NA, 13, 14, 15), BBB = c(20, NA, NA, NA, 24, 25)),
                               days = as.Date("2021-01-04") + c(0:4, 7))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(key = paste(params$route, ctx$ts_utc), value = c(ctx$sma, ctx$ret, ctx$last)),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(sma = ledgr::ledgr_ind_sma(2), ret = ledgr::ledgr_ind_returns(1),
      last = ledgr::ledgr_indicator("last_close", fn = function(window) tail(window$close, 1L), requires_bars = 2,
                                    history_class = "bounded", required_fields = "close")),
    valuation_policy = ledgr::ledgr_valuation_stale(5), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, params = list(route = "run"), run_id = "route-run"))
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(only = list(strategy = list(route = "sweep"))))
    keys <- sort(grep("^run ", ls(seen), value = TRUE))
    expect_length(keys, 6L)
    for (key in keys) {
      expect_identical(seen[[sub("^run ", "sweep ", key)]], seen[[key]], label = key)
    }
    # Session 4 (2021-01-07): AAA's SMA(2) of 11 carried and 13 is 12.
    expect_identical(seen[["run 2021-01-07T21:00:00Z"]][["AAA"]], 12)
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})
