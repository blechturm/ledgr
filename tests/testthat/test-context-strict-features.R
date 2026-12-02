# Availability-aware strict features
# (contracts.md#contract-context-strict-features): bounded windows on the
# expected-session mask, history-dependent segments that restart, the
# separate raw, carry, admission, readiness, validity and output-carry planes,
# terminal intervals, values that reach strategies identically on every
# route, built-ins and catalogue rows computed with the package's own
# functions, stored built-in IDs rebuilt from the built-in, and the
# feature-engine version that binds every helper of the calculation; and
# post-warmup NA (contracts.md#contract-context-indicator-computation).
#
# Reference: hand-computed windows and segment oracles (base R or direct TTR
# over each segment), literal evidence planes, the recorded certification
# outcomes (fixtures/cut24-certification-outcomes.csv, recorded by
# dev/feature_parity/certification_outcomes.R).
# Invariant: the run, sweep, explicit precompute and worker routes read
# identical values and planes; replacing any bound helper moves the engine
# version.
# Negative: contradictions and invalid outputs refuse with their classes;
# malformed stored IDs with the class chain and message the pin recorded
# (fixtures/features/refusals.csv); a run's strategy never runs after a
# refusal.
#
# Not tested here: the declarations themselves and rule-4 identity
# (test-context-indicator-computation.R), the sampled causality checks
# (test-context-feature-path.R), the strict SMA matrices on every execution
# route and the history reader's used_before_window (test-fold-preparation.R),
# and TTR value parity (test-context-ttr-adapter.R).

# Two instruments on five declared sessions; both are known lifetime-inactive
# on 3 and 4 January. AAA has no prints there; BBB prints 24 and 26.
strict_session_axis_snapshot <- function() {
  dates <- as.Date("2020-01-01") + 0:4
  sessions <- ledgr_facts_sessions(
    data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
               knowledge_time = as.POSIXct("2019-12-01", tz = "UTC"), stringsAsFactors = FALSE),
    venue_id = "XNYS"
  )
  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = c("AAA", "BBB"),
    effective_from = as.POSIXct("2020-01-03 00:00:00", tz = "UTC"),
    effective_to = as.POSIXct("2020-01-05 00:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-02 23:00:00", tz = "UTC"),
    assertion = "known_inactive",
    source = "session_axis_fixture",
    stringsAsFactors = FALSE
  ))
  observations <- data.frame(instrument_id = c(rep("AAA", 3L), rep("BBB", 5L)), day = c(1L, 2L, 5L, 1L, 2L, 3L, 4L, 5L),
                             close = c(10, 12, 18, 20, 22, 24, 26, 28), stringsAsFactors = FALSE)
  observations$ts_utc <- as.POSIXct(paste(dates[observations$day], "16:00:00"), tz = "UTC")
  observations$open <- observations$close
  observations$high <- observations$close + 1
  observations$low <- observations$close - 1
  observations$volume <- 1000
  ledgr_snapshot_from_df(observations[, c("ts_utc", "instrument_id", "open", "high", "low", "close", "volume")],
                         instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
                         facts = ledgr_facts(sessions, lifetime), price_basis = "split_adjusted")
}

# Writes each pulse's signal values for AAA and BBB as a warning line.
strict_probe_strategy <- function(ctx, params) {
  encode <- function(value) if (is.na(value)) "NA" else format(value, digits = 17, trim = TRUE)
  values <- unname(ctx$signal[c("AAA", "BBB")])
  warning(sprintf("STRICT_MATRIX|%d|%s|%s|%s", as.integer(params$window), ctx$ts_utc, encode(values[[1L]]),
                  encode(values[[2L]])), call. = FALSE)
  ctx$hold()
}

strict_capture <- function(expr) {
  messages <- character()
  value <- withCallingHandlers(force(expr), warning = function(condition) {
    message <- conditionMessage(condition)
    if (startsWith(message, "STRICT_MATRIX|")) messages <<- c(messages, message)
    invokeRestart("muffleWarning")
  })
  list(value = value, messages = messages)
}

strict_matrix <- function(messages) {
  fields <- strsplit(messages[startsWith(messages, "STRICT_MATRIX|")], "|", fixed = TRUE)
  out <- data.frame(
    window = as.integer(vapply(fields, `[[`, character(1), 2L)),
    ts_utc = vapply(fields, `[[`, character(1), 3L),
    AAA = suppressWarnings(as.numeric(vapply(fields, `[[`, character(1), 4L))),
    BBB = suppressWarnings(as.numeric(vapply(fields, `[[`, character(1), 5L))),
    stringsAsFactors = FALSE
  )
  out[order(out$window, out$ts_utc), , drop = FALSE]
}

# Frame feature evidence read through the retained planes of one
# preparation, at the last session of a one-instrument substrate.
frame_evidence <- function(substrate, definition, calculation_start) {
  values <- ledgr:::ledgr_history_compute_feature_series(substrate, list(feature = definition),
                                                         calculation_start = calculation_start)
  projection <- ledgr:::ledgr_projection_from_feature_matrix(values, universe = substrate$instrument_ids,
                                                             pulses_posix = substrate$axis, feature_engine_version = "test")
  bound <- ledgr:::ledgr_history_substrate_bind_features(substrate, projection)
  n <- length(substrate$axis)
  ledgr:::ledgr_history_feature_evidence(bound, "feature", 1L, seq_len(n), n)
}

# The values of one definition on each segment of `close`, NA elsewhere.
segment_oracle <- function(close, segments, fn) {
  out <- rep(NA_real_, length(close))
  for (segment in segments) out[segment] <- fn(close[segment])
  out
}

feature_engine_version_with <- function(helper, replacement = function(...) stop("replaced")) {
  env <- new.env(parent = asNamespace("ledgr"))
  assign(helper, replacement, envir = env)
  version <- ledgr:::ledgr_feature_engine_version
  environment(version) <- env
  version()
}

# Builds a durable run its merges brought in; review profile by maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a bounded window counts only expected sessions, and prints inside a known-inactive interval enter no calculation", {
  ledgr_test_claim("LCL-0093", block = "LTB-0093", rule = "contract-context-strict-features", kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append",
                              "feat_value_perturbed", "reused_lookup", "targets_wrong_refusal"))
  snapshot <- strict_session_axis_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strict_probe_strategy,
                                 features = ledgr_feature_map(signal = ledgr_ind_sma(2L)),
                                 valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  captured <- strict_capture(ledgr_run(experiment, params = list(window = 2L), run_id = "lifetime-feature-session-axis"))
  on.exit(close(captured$value), add = TRUE)

  actual <- strict_matrix(captured$messages)
  expected <- data.frame(window = rep(2L, 5L), ts_utc = paste0(format(as.Date("2020-01-01") + 0:4, "%Y-%m-%d"), "T16:00:00Z"),
                         AAA = c(NA, 11, NA, NA, 15), BBB = c(NA, 21, NA, NA, 25), stringsAsFactors = FALSE)
  testthat::expect_identical(actual[, c("window", "ts_utc")], expected[, c("window", "ts_utc")])
  testthat::expect_equal(actual[, c("AAA", "BBB")], expected[, c("AAA", "BBB")])
  # The window after the interval counts expected sessions: 2 and 5 January.
  post_interval <- actual$ts_utc == "2020-01-05T16:00:00Z"
  testthat::expect_equal(actual$AAA[post_interval], (12 + 18) / 2)
  testthat::expect_equal(actual$BBB[post_interval], (22 + 28) / 2)
  inactive_interval <- actual$ts_utc %in% c("2020-01-03T16:00:00Z", "2020-01-04T16:00:00Z")
  testthat::expect_true(all(is.na(actual$BBB[inactive_interval])))
  explanation <- ledgr_run_explain(captured$value, "BBB", as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
  testthat::expect_true(explanation$target_restricted[[1L]])
  testthat::expect_identical(explanation$target_restriction_reason[[1L]], "lifetime_inactive")
})

strict_values <- function() c(10, 11, 9, 13, 12, 14, 17, 16, 19, 18, 21, 23)

strict_window_means <- function(close, width) {
  out <- rep(NA_real_, length(close))
  for (i in seq.int(width, length(close))) {
    window <- close[seq.int(i - width + 1L, i)]
    if (all(is.finite(window))) out[[i]] <- mean(window)
  }
  out
}

strict_window_returns <- function(close, lag) {
  out <- rep(NA_real_, length(close))
  for (i in seq.int(lag + 1L, length(close))) {
    # The bounded window is every session from i - lag to i.
    if (all(is.finite(close[seq.int(i - lag, i)]))) out[[i]] <- (close[[i]] - close[[i - lag]]) / close[[i - lag]]
  }
  out
}

testthat::test_that("built-in SMA and returns keep exact values and masks on their required close field, carried or strict", {
  ledgr_test_claim("LCL-0142", block = "LTB-0142", rule = "contract-context-strict-features", kind = "reference")
  # Built-in SMA and returns require only `close`, so a missing open, high or
  # low blanks no window; default price carry fills an SMA input but never a
  # returns input; an explicit no-carry policy keeps the strict values.
  close <- strict_values()
  strict <- ledgr_history_policy(price_carry = NULL)
  cases <- list(
    dense = list(close = close, fields = list()),
    open_gap = list(close = close, fields = list(open = replace(close, 6L, NA_real_))),
    high_gap = list(close = close, fields = list(high = replace(close + 1, 6L, NA_real_))),
    low_gap = list(close = close, fields = list(low = replace(close - 1, 6L, NA_real_))),
    close_gap = list(close = replace(close, 6L, NA_real_), fields = list()),
    consecutive = list(close = replace(close, 6:7, NA_real_), fields = list()),
    leading = list(close = replace(close, 1:4, NA_real_), fields = list())
  )
  for (case_name in names(cases)) {
    case <- cases[[case_name]]
    strict_substrate <- indicator_history_substrate(case$close, fields = case$fields, policy = strict)
    testthat::expect_identical(indicator_feature_values(strict_substrate, ledgr_ind_sma(3L)),
                               strict_window_means(case$close, 3L), info = paste(case_name, "strict SMA"))
    testthat::expect_identical(indicator_feature_values(strict_substrate, ledgr_ind_returns(2L)),
                               strict_window_returns(case$close, 2L), info = paste(case_name, "strict returns"))
    carried_substrate <- indicator_history_substrate(case$close, fields = case$fields)
    carried_close <- as.numeric(collapse::na_locf(case$close))
    testthat::expect_identical(indicator_feature_values(carried_substrate, ledgr_ind_sma(3L)),
                               strict_window_means(carried_close, 3L), info = paste(case_name, "carried SMA"))
    testthat::expect_identical(indicator_feature_values(carried_substrate, ledgr_ind_returns(2L)),
                               strict_window_returns(case$close, 2L),
                               info = paste(case_name, "returns never consume a carried price"))
  }
  short <- indicator_history_substrate(close[1:2], policy = strict)
  testthat::expect_identical(indicator_feature_values(short, ledgr_ind_sma(3L)), c(NA_real_, NA_real_))

  # The SMA is the scalar window mean exactly, not a rolling sum that drifts.
  set.seed(17L)
  floating <- stats::rnorm(40L)
  testthat::expect_false(identical(ledgr:::ledgr_strict_sma_series(floating, 5L), ledgr:::ledgr_rolling_mean(floating, 5L)))
  set.seed(7L)
  volatile <- 100 * exp(cumsum(stats::rnorm(1200L, 0, 0.20)))
  width <- 500L
  ends <- seq.int(width, length(volatile))
  scalar_mean <- c(rep(NA_real_, width - 1L), vapply(ends, function(i) mean(volatile[seq.int(i - width + 1L, i)]), numeric(1)))
  row_mean <- c(rep(NA_real_, width - 1L), rowMeans(embed(volatile, width)))
  testthat::expect_false(identical(row_mean, scalar_mean))
  testthat::expect_identical(ledgr:::ledgr_strict_sma_series(volatile, width), scalar_mean)
  testthat::expect_identical(indicator_feature_values(indicator_history_substrate(volatile), ledgr_ind_sma(width)), scalar_mean)
})

testthat::test_that("only canonical built-ins certify as built-in, and a claimed built-in identity runs the package's functions", {
  ledgr_test_claim("LCL-0143", block = "LTB-0143", rule = "contract-context-strict-features", kind = "negative")
  close <- strict_values()
  substrate <- indicator_history_substrate(close)
  custom <- ledgr_indicator(id = "sma_3", fn = function(window) mean(window$close) + 1, requires_bars = 3L,
                            params = list(n = 3L), source = "ledgr", gap_contract = "strict_window")
  external <- ledgr_indicator(id = "external_mean_3", fn = function(window) mean(window$close), requires_bars = 3L,
                              params = list(n = 3L), source = "custom", gap_contract = "strict_window")
  ttr_like <- ledgr_indicator(id = "ttr_sma_3", fn = function(window) mean(window$close), requires_bars = 3L,
                              params = list(n = 3L), source = "TTR", gap_contract = "strict_window")
  definitions <- list(ledgr_ind_sma(3L), ledgr_ind_returns(2L), custom, external, ttr_like)
  certified <- lapply(definitions, ledgr:::ledgr_feature_certify)
  testthat::expect_identical(vapply(certified, `[[`, character(1), "certification"),
                             c("builtin", "builtin", "custom", "custom", "custom"))
  testthat::expect_identical(certified[[1L]]$kind, "sma")
  testthat::expect_identical(certified[[2L]]$kind, "returns")

  # A definition that claims a built-in identity is computed with the
  # package constructor's own functions, never with a replaced function.
  tampered <- ledgr:::ledgr_precompute_feature_def_from_indicator(ledgr_ind_sma(3L))
  tampered$fn <- function(window) stop("tampered fn must not run")
  tampered$series_fn <- function(bars, params) stop("tampered series_fn must not run")
  tampered_returns <- ledgr:::ledgr_precompute_feature_def_from_indicator(ledgr_ind_returns(2L))
  tampered_returns$fn <- function(window) stop("tampered fn must not run")
  tampered_returns$series_fn <- function(bars, params) stop("tampered series_fn must not run")
  values <- lapply(c(definitions, list(tampered, tampered_returns)), function(definition) {
    indicator_feature_values(substrate, definition)
  })
  testthat::expect_identical(values[[7L]], values[[2L]])
  testthat::expect_identical(values[[3L]][[3L]], mean(close[1:3]) + 1)
  testthat::expect_identical(values[[6L]], values[[1L]])
  testthat::expect_identical(values[[4L]][[3L]], mean(close[1:3]))
})

# Needs the optional TTR package for its catalogue witnesses; review profile by
# maintainer decision (2026-12-02). LTB-1743 keeps the package-free rows fast.
# ledgr-test-profile: review
testthat::test_that("every catalogue row and hostile definition certifies or refuses exactly as recorded", {
  ledgr_test_claim("LCL-2000", block = "LTB-1720", rule = "contract-context-strict-features", kind = "reference")
  # The witnesses construct TTR indicators.
  testthat::skip_if_not_installed("TTR")
  testthat::skip_if(
    requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
    "Recorded fingerprints are normal-runtime invariants; covr instruments closures."
  )
  expected <- utils::read.csv(testthat::test_path("fixtures", "cut24-certification-outcomes.csv"),
                              stringsAsFactors = FALSE, colClasses = "character", na.strings = "NA")
  witnesses <- suppressWarnings(adapter_certification_witnesses())
  # The witness population is the recorded one: every catalogue row and the
  # hostile definitions.
  testthat::expect_identical(names(witnesses), expected$witness)
  testthat::expect_identical(sum(grepl("^row:", expected$witness)), 48L)
  observed <- adapter_certification_outcomes(witnesses)
  observed[] <- lapply(observed, as.character)
  testthat::expect_identical(observed, expected)
  # The adapter that matched computes the definition.
  cert <- ledgr:::ledgr_feature_certify(witnesses[["row:TTR:SMA:value:default"]])
  testthat::expect_identical(cert$segment, ledgr:::ledgr_feature_adapter_ttr_segment)
  cert <- ledgr:::ledgr_feature_certify(witnesses[["row:ledgr:sma:value:default"]])
  testthat::expect_identical(cert$segment, ledgr:::ledgr_feature_adapter_ledgr_segment)
  testthat::expect_null(ledgr:::ledgr_feature_certify(witnesses[["edited_id"]])$segment)
})

testthat::test_that("built-in catalogue rows and edited built-in claims certify or refuse as recorded without TTR", {
  ledgr_test_claim("LCL-1720", block = "LTB-1743", rule = "contract-context-strict-features", kind = "reference")
  testthat::skip_if(
    requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
    "Recorded fingerprints are normal-runtime invariants; covr instruments closures."
  )
  # The witnesses that need no optional package, so the certification claim
  # keeps a detector where TTR is not installed.
  expected <- utils::read.csv(testthat::test_path("fixtures", "cut24-certification-outcomes.csv"),
                              stringsAsFactors = FALSE, colClasses = "character", na.strings = "NA")
  def <- function(x) ledgr:::ledgr_precompute_feature_def_from_indicator(x)
  sma3 <- function() def(ledgr_ind_sma(3L))
  witnesses <- list(
    "row:ledgr:sma:value:default" = sma3(),
    "row:ledgr:ema:value:default" = def(ledgr_ind_ema(3L)),
    "row:ledgr:rsi:value:default" = def(ledgr_ind_rsi(3L)),
    "row:ledgr:returns:value:default" = def(ledgr_ind_returns(3L)),
    wrong_width = local({
      d <- sma3()
      d$params$n <- 5L
      d
    }),
    edited_id = local({
      d <- sma3()
      d$id <- "renamed_sma"
      d
    }),
    copied_functions = def(ledgr_indicator("copy_sma", fn = ledgr_ind_sma(3L)$fn, series_fn = ledgr_ind_sma(3L)$series_fn,
                                           requires_bars = 3L, params = list(n = 3L))),
    forged_functions = local({
      d <- sma3()
      d$fn <- function(window) stop("forged fn must not run")
      d$series_fn <- function(bars, params) stop("forged series_fn must not run")
      d
    })
  )
  observed <- adapter_certification_outcomes(witnesses)
  observed[] <- lapply(observed, as.character)
  recorded <- expected[match(names(witnesses), expected$witness), , drop = FALSE]
  rownames(recorded) <- NULL
  rownames(observed) <- NULL
  testthat::expect_identical(observed, recorded)
})

testthat::test_that("the feature-engine version moves when any value, evidence, refusal, representation or identity helper changes", {
  ledgr_test_claim("LCL-0105", block = "LTB-1723", rule = "contract-context-strict-features", kind = "invariant")
  base <- ledgr:::ledgr_feature_engine_version()
  for (helper in c(
    "ledgr_strict_sma_series",                # a value
    "ledgr_history_feature_window",           # the bounded fn window
    "ledgr_normalize_feature_scalar_output",  # output normalisation
    "ledgr_feature_plane_exceptions",         # evidence planes
    "ledgr_history_feature_refuse_lookahead", # a refusal
    "ledgr_projection_from_payload",          # the prepared representation
    "ledgr_history_lifetime_segments",        # a shared history producer
    "ledgr_function_fingerprint",             # the identity certification compares
    "ledgr_hydrate", "ledgr_prepare_bars", "ledgr_bar_axis", "ledgr_chunk_width",
    "ledgr_history_substrate_bar_matrices"    # the preparation helpers
  )) {
    testthat::expect_false(identical(feature_engine_version_with(helper), base), info = helper)
  }
})

# A reader-only change checked against an explicit precompute.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a change to a read-only evidence decoder leaves the engine version and an explicit precompute valid", {
  ledgr_test_claim("LCL-1724", block = "LTB-1724", rule = "contract-context-strict-features", kind = "invariant")
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:7)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot,
                          strategy = function(ctx, params) ctx$flat(), universe = c("AAA", "BBB"),
                          features = list(ledgr_ind_sma(3)), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)))
  precomputed <- ledgr_precompute_features(exp, grid)
  base <- ledgr:::ledgr_feature_engine_version()
  # The evidence decoder reads prepared planes; it prepares nothing.
  for (helper in c("ledgr_history_feature_evidence", "ledgr_history_feature_compact", "ledgr_history_plane_lookup",
                   "ledgr_history_plane_run", "ledgr_history_feature_planes", "ledgr_history_substrate_terminal_at")) {
    testthat::expect_identical(feature_engine_version_with(helper), base, info = helper)
  }
  testthat::local_mocked_bindings(
    ledgr_history_feature_evidence = function(...) stop("changed decoder"),
    # The bar-history reader of the terminal plane.
    ledgr_history_substrate_terminal_at = function(...) stop("changed reader"),
    .package = "ledgr"
  )
  testthat::expect_identical(ledgr:::ledgr_feature_engine_version(), base)
  testthat::expect_silent(ledgr:::ledgr_validate_precomputed_features(precomputed, exp, grid))
})

# Session 4 misses one bar (inside the five-session carry horizon); sessions
# 8 to 13 miss six bars, so the sixth is past the horizon and the input
# restarts at session 14.
strict_gap_close <- function() c(10, 11, 12, NA, 14, 15, 16, NA, NA, NA, NA, NA, NA, 24, 25, 26, 27, 28)

# Needs the optional TTR package for its segment oracles; review profile as the disposition decided.
# ledgr-test-profile: review
testthat::test_that("bounded and history-dependent indicators compute over treated segments with the lifetime mask knowable at each pulse", {
  ledgr_test_claim("LCL-0303", block = "LTB-0310", rule = "contract-context-strict-features", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  close <- strict_gap_close()
  carried_close <- c(10, 11, 12, 12, 14, 15, 16, 16, 16, 16, 16, 16, NA, 24, 25, 26, 27, 28)
  default <- indicator_history_substrate(close)
  strict <- indicator_history_substrate(close, policy = ledgr_history_policy(price_carry = NULL))

  # Built-in bounded SMA: default carry fills the one-session gap and five of
  # the six missing sessions; an explicit no-carry request keeps the strict
  # values, and the restart needs a complete new window.
  testthat::expect_identical(indicator_feature_values(default, ledgr_ind_sma(2L)),
                             c(NA, 10.5, 11.5, 12, 13, 14.5, 15.5, 16, 16, 16, 16, 16, NA, NA, 24.5, 25.5, 26.5, 27.5))
  testthat::expect_identical(indicator_feature_values(strict, ledgr_ind_sma(2L)),
                             c(NA, 10.5, 11.5, NA, NA, 14.5, 15.5, NA, NA, NA, NA, NA, NA, NA, 24.5, 25.5, 26.5, 27.5))

  # Returns never consume a carried price: identical with and without carry.
  strict_returns <- c(NA, (11 - 10) / 10, (12 - 11) / 11, NA, NA, (15 - 14) / 14, (16 - 15) / 15, rep(NA, 7),
                      (25 - 24) / 24, (26 - 25) / 25, (27 - 26) / 26, (28 - 27) / 27)
  returns_values <- indicator_feature_values(default, ledgr_ind_returns(1L))
  testthat::expect_identical(returns_values, strict_returns)
  testthat::expect_identical(returns_values, indicator_feature_values(strict, ledgr_ind_returns(1L)))

  # History-dependent TTR EMA runs once per treated segment and restarts.
  ema <- ledgr_ind_ttr("EMA", input = "close", n = 3L)
  testthat::expect_identical(indicator_feature_values(default, ema),
                             segment_oracle(carried_close, list(1:12, 14:18), function(x) TTR::EMA(x, n = 3L)))
  testthat::expect_identical(indicator_feature_values(strict, ema),
                             segment_oracle(close, list(1:3, 5:7, 14:18), function(x) TTR::EMA(x, n = 3L)))

  # Multi-output TTR rows: MACD signal (history-dependent, consumes carry) and
  # Bollinger upper band (bounded, volatility family: raw input only).
  macd <- ledgr_ind_ttr("MACD", input = "close", output = "signal", nFast = 2L, nSlow = 3L, nSig = 2L)
  macd_oracle <- function(x) {
    value <- TTR::MACD(x, nFast = 2L, nSlow = 3L, nSig = 2L)[, "signal"]
    value[seq_len(min(3L, length(x)))] <- NA_real_
    value
  }
  testthat::expect_identical(indicator_feature_values(default, macd), segment_oracle(carried_close, list(1:12, 14:18), macd_oracle))
  bbands <- ledgr_ind_ttr("BBands", input = "close", output = "up", n = 3L)
  testthat::expect_identical(indicator_feature_values(default, bbands),
                             segment_oracle(close, list(1:3, 5:7, 14:18), function(x) as.numeric(TTR::BBands(x, n = 3L)[, "up"])))

  # Algorithm variants: default RSI is history-dependent, maType = "SMA" is
  # bounded; both are return-family rows and use raw input.
  long_close <- c(10, 12, 11, 13, 12, 14, NA, 15, 13, 16, 14, 17, 15)
  long <- indicator_history_substrate(long_close)
  testthat::expect_identical(indicator_feature_values(long, ledgr_ind_ttr("RSI", input = "close", n = 2L)),
                             segment_oracle(long_close, list(1:6, 8:13), function(x) as.numeric(TTR::RSI(x, n = 2L))))
  testthat::expect_identical(
    indicator_feature_values(long, ledgr_ind_ttr("RSI", input = "close", n = 2L, maType = "SMA")),
    segment_oracle(long_close, list(1:6, 8:13), function(x) as.numeric(TTR::RSI(x, n = 2L, maType = "SMA")))
  )

  # A bounded fn receives exactly requires_bars rows; stable_after is the
  # first-valid boundary after each start or restart.
  width_probe <- ledgr_indicator("width_probe", function(window) nrow(window) * 1000 + window$close[[nrow(window)]],
                                 requires_bars = 2L, stable_after = 4L, history_class = "bounded",
                                 required_fields = "close")
  testthat::expect_identical(indicator_feature_values(default, width_probe),
                             c(NA, NA, NA, 2012, 2014, 2015, 2016, 2016, 2016, 2016, 2016, 2016, NA, NA, NA, NA, 2027, 2028))
  # An undeclared fn-only definition is history-dependent and also receives
  # exactly requires_bars rows.
  undeclared <- ledgr_indicator("undeclared_width", function(window) nrow(window), requires_bars = 3L)
  testthat::expect_identical(indicator_feature_values(default, undeclared), c(NA, NA, rep(3, 10), NA, NA, NA, 3, 3, 3))

  # A custom bounded fn/series_fn pair takes its values from series_fn on the
  # treated input; a history-dependent pair runs series_fn per segment.
  exact_pair <- ledgr_indicator("exact_pair", fn = function(window) window$close[[2L]] - window$close[[1L]],
                                series_fn = function(bars, params) c(NA, diff(bars$close)), requires_bars = 2L,
                                history_class = "bounded", required_fields = "close")
  testthat::expect_identical(indicator_feature_values(default, exact_pair), c(NA, 1, 1, 0, 2, 1, 1, 0, 0, 0, 0, 0, NA, NA, 1, 1, 1, 1))
  history_pair <- ledgr_indicator("history_pair", fn = function(window) -1,
                                  series_fn = function(bars, params) cumsum(bars$close), requires_bars = 1L)
  testthat::expect_identical(indicator_feature_values(default, history_pair),
                             segment_oracle(carried_close, list(1:12, 14:18), cumsum))

  # Lifetime-inactive sessions are structural: their prints enter no
  # calculation, bounded windows count only expected sessions, and
  # history-dependent segments restart after the interval.
  axis <- indicator_history_axis(10L)
  inactive <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = axis[[5L]],
                                              effective_to = axis[[7L]], knowledge_time = axis[[5L]] - 3600,
                                              assertion = "known_inactive", source = "fixture", stringsAsFactors = FALSE))
  interval <- indicator_history_substrate(c(10, 11, 12, 13, 99, 99, 16, 17, 18, 19), lifetime = inactive)
  testthat::expect_identical(indicator_feature_values(interval, ledgr_ind_sma(2L)), c(NA, 10.5, 11.5, 12.5, NA, NA, 14.5, 16.5, 17.5, 18.5))
  testthat::expect_identical(
    indicator_feature_values(interval, ledgr_ind_ttr("EMA", input = "close", n = 2L)),
    segment_oracle(c(10, 11, 12, 13, NA, NA, 16, 17, 18, 19), list(1:4, 7:10), function(x) TTR::EMA(x, n = 2L))
  )

  # A fact learned later changes only later pulses: sessions 4 and 5 are
  # learned at session 7 to be lifetime-inactive, so earlier pulses treat them
  # as expected sessions with missing bars.
  axis8 <- indicator_history_axis(8L)
  late <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = axis8[[4L]] - 3600,
                                          effective_to = axis8[[6L]] - 3600, knowledge_time = axis8[[7L]] - 3600,
                                          assertion = "known_inactive", source = "fixture", stringsAsFactors = FALSE))
  late_close <- c(10, 11, 20, NA, NA, 15, 16, 17)
  ema2 <- ledgr_ind_ttr("EMA", input = "close", n = 2L)
  values <- indicator_feature_values(indicator_history_substrate(late_close, lifetime = late), ema2)
  after <- as.numeric(TTR::EMA(c(15, 16, 17), n = 2L))
  testthat::expect_identical(values[1:6], as.numeric(TTR::EMA(c(10, 11, 20, 20, 20, 15), n = 2L)))
  testthat::expect_identical(values[7:8], after[2:3])
  # The same facts known from the start make session 6 a restart.
  early <- late
  early$rows$knowledge_time <- axis8[[1L]] - 7200
  known <- indicator_feature_values(indicator_history_substrate(late_close, lifetime = early), ema2)
  testthat::expect_true(is.na(known[[6L]]))
  testthat::expect_identical(known[7:8], after[2:3])

  # Required-field admission ignores an unrelated missing field.
  high_gap <- indicator_history_substrate(c(10, 11, 12, 13, 14), fields = list(high = c(11, 12, NA, 14, 15)))
  hl_range <- ledgr_indicator("hl_range", function(window) window$high[[2L]] - window$low[[2L]], requires_bars = 2L,
                              history_class = "bounded", required_fields = c("high", "low"))
  testthat::expect_identical(indicator_feature_values(high_gap, ledgr_ind_sma(2L)), c(NA, 10.5, 11.5, 12.5, 13.5))
  # Session 3 uses the high carried from session 2 (12) and its own low (11).
  testthat::expect_identical(indicator_feature_values(high_gap, hl_range, calculation_start = NULL), c(NA, 2, 1, 2, 2))
  strict_high <- indicator_history_substrate(c(10, 11, 12, 13, 14), fields = list(high = c(11, 12, NA, 14, 15)),
                                        policy = ledgr_history_policy(price_carry = NULL))
  # Without carry the high gap stays missing, and close-only SMA ignores it.
  testthat::expect_identical(indicator_feature_values(strict_high, ledgr_ind_sma(2L)), c(NA, 10.5, 11.5, 12.5, 13.5))
  testthat::expect_identical(indicator_feature_values(strict_high, hl_range), c(NA, 2, NA, NA, 2))
})

# Runs a history-reading strategy through a run, a sweep and an explicit precompute.
# ledgr-test-profile: review
testthat::test_that("raw missingness, input carry, admission, readiness, validity and output carry are separate planes on every route", {
  ledgr_test_claim("LCL-0304", block = "LTB-0311", rule = "contract-context-strict-features", kind = "reference",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
                              "fault_before_append", "feat_alias_swapped", "targets_wrong_refusal"))
  close <- c(10, 11, NA, 13, NA, NA, 16, 17)
  default <- indicator_history_substrate(close, fields = list(high = c(11, 12, NA, NA, NA, NA, 17, 18)))
  sma <- ledgr_ind_sma(2L)
  evidence <- ledgr:::ledgr_history_feature_planes(default, "AAA", sma)
  testthat::expect_identical(evidence$value, c(NA, 10.5, 11, 12, 13, 13, 14.5, 16.5))
  testthat::expect_identical(evidence$observed, c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, TRUE, TRUE))
  testthat::expect_identical(evidence$is_missing, !evidence$observed)
  testthat::expect_identical(evidence$input_carried, c(FALSE, FALSE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE))
  testthat::expect_identical(evidence$calculated, rep(TRUE, 8L))
  testthat::expect_identical(evidence$ready, c(FALSE, rep(TRUE, 7L)))
  testthat::expect_identical(evidence$calculation_valid, evidence$ready)
  testthat::expect_identical(evidence$output_carried, rep(FALSE, 8L))
  testthat::expect_identical(evidence$missing_reason, c("not_ready", rep("", 7L)))
  testthat::expect_identical(evidence$required_input_count, c(NA, rep(2L, 7L)))
  testthat::expect_identical(evidence$carried_input_count, c(NA, 0L, 1L, 1L, 1L, 2L, 1L, 0L))
  testthat::expect_identical(evidence$carried_input_share, c(NA, 0, 0.5, 0.5, 0.5, 1, 0.5, 0))

  # A high-and-close definition names the exact blocking field.
  high_close <- ledgr_indicator("high_close", function(window) window$high[[2L]] + window$close[[2L]], requires_bars = 2L,
                                history_class = "bounded", required_fields = c("high", "close"))
  strict <- indicator_history_substrate(close, fields = list(high = c(11, 12, NA, NA, NA, NA, 17, 18)),
                                   policy = ledgr_history_policy(price_carry = NULL))
  strict_evidence <- ledgr:::ledgr_history_feature_planes(strict, "AAA", high_close)
  testthat::expect_identical(strict_evidence$blocking_field, c("", "", "high,close", "high", "high,close", "high,close", "", ""))
  testthat::expect_identical(strict_evidence$input_carried, rep(FALSE, 8L))
  testthat::expect_identical(strict_evidence$calculated, c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE))
  testthat::expect_identical(strict_evidence$ready, c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE))
  testthat::expect_identical(strict_evidence$missing_reason, c("not_ready", "", "required_input_missing",
    "required_input_missing", "required_input_missing", "required_input_missing", "not_ready", ""))

  # The return family keeps raw missingness: a carried session is missing
  # input, disclosed as an excluded carried input.
  returns_evidence <- ledgr:::ledgr_history_feature_planes(default, "AAA", ledgr_ind_returns(1L))
  testthat::expect_identical(returns_evidence$input_carried, rep(FALSE, 8L))
  testthat::expect_identical(returns_evidence$missing_reason, c("not_ready", "", "carried_input_excluded", "not_ready",
                                                                "carried_input_excluded", "carried_input_excluded", "not_ready", ""))
  testthat::expect_identical(returns_evidence$value, c(NA, 0.1, NA, NA, NA, NA, NA, 17 / 16 - 1))

  # Output carry alone (input carry disabled) fills only sessions whose own
  # required input is unavailable, from the latest earlier valid output and
  # within its age; it never fills warm-up or re-warming sessions (4 and 7).
  output_only <- indicator_history_substrate(close, policy = ledgr_history_policy(price_carry = NULL, output_carry = 3L))
  output_evidence <- ledgr:::ledgr_history_feature_planes(output_only, "AAA", sma)
  testthat::expect_identical(output_evidence$value, c(NA, 10.5, 10.5, NA, 10.5, NA, NA, 16.5))
  testthat::expect_identical(output_evidence$output_carried, c(FALSE, FALSE, TRUE, FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(output_evidence$input_carried, rep(FALSE, 8L))
  testthat::expect_identical(output_evidence$calculation_valid, c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE))
  testthat::expect_identical(output_evidence$carry_age_sessions, c(NA, 0L, 1L, NA, 3L, NA, NA, 0L))
  testthat::expect_identical(output_evidence$missing_reason, c("not_ready", "", "output_carried", "not_ready",
                                                               "output_carried", "output_carry_expired", "not_ready", ""))
  # Without output carry every one of those sessions stays missing.
  no_output <- ledgr:::ledgr_history_feature_planes(
    indicator_history_substrate(close, policy = ledgr_history_policy(price_carry = NULL)), "AAA", sma)
  testthat::expect_identical(no_output$value, c(NA, 10.5, NA, NA, NA, NA, NA, 16.5))
  testthat::expect_identical(no_output$output_carried, rep(FALSE, 8L))

  # The frame reader separates every feature state. Sessions 1-2 have no
  # print, session 6 one missing print inside the carry horizon, sessions
  # 9-15 a seven-session gap (five carried, two beyond); the calculation
  # starts at session 2.
  gap_close <- c(NA, NA, 10, 11, 12, NA, 14, 15, rep(NA, 7L), 23, 24, 25)
  gap_axis <- indicator_history_axis(length(gap_close))
  output_gap <- indicator_history_substrate(gap_close, policy = ledgr_history_policy(output_carry = 1L))
  default_gap <- indicator_history_substrate(gap_close)
  start <- gap_axis[[2L]]
  ret <- ledgr_ind_returns(1L)
  row <- function(evidence, field) as.vector(evidence[[field]])
  ev <- frame_evidence(output_gap, sma, start)
  testthat::expect_identical(row(ev, "missing_reason"), c(
    "outside_calculation", "required_input_missing", "not_ready", "", "", "", "", "", "", "", "", "", "",
    "output_carried", "output_carry_expired", "not_ready", "", ""
  ))
  testthat::expect_identical(row(ev, "calculated"), c(FALSE, FALSE, rep(TRUE, 11L), FALSE, FALSE, TRUE, TRUE, TRUE))
  testthat::expect_identical(row(ev, "ready"), c(FALSE, FALSE, FALSE, rep(TRUE, 10L), FALSE, FALSE, FALSE, TRUE, TRUE))
  testthat::expect_identical(row(ev, "calculation_valid"), row(ev, "ready"))
  testthat::expect_identical(row(ev, "input_carried"), c(rep(FALSE, 5L), TRUE, FALSE, FALSE, rep(TRUE, 5L), rep(FALSE, 5L)))
  testthat::expect_identical(row(ev, "output_carried"), c(rep(FALSE, 13L), TRUE, rep(FALSE, 4L)))
  testthat::expect_identical(row(ev, "carry_age_sessions"), c(NA, NA, NA, rep(0L, 10L), 1L, NA, NA, 0L, 0L))
  testthat::expect_identical(row(ev, "source_ts_utc")[[14L]], as.numeric(gap_axis[[13L]]))
  # Without output carry the gap beyond the horizon is a missing input.
  testthat::expect_identical(row(frame_evidence(default_gap, sma, start), "missing_reason")[14:16],
                             c("required_input_missing", "required_input_missing", "not_ready"))
  # A return never consumes a carried price: a missing print inside the
  # horizon is carried_input_excluded, beyond it required_input_missing.
  ev <- frame_evidence(default_gap, ret, start)
  testthat::expect_identical(row(ev, "missing_reason"), c(
    "outside_calculation", "required_input_missing", "not_ready", "", "", "carried_input_excluded", "not_ready", "",
    rep("carried_input_excluded", 5L), "required_input_missing", "required_input_missing", "not_ready", "", ""
  ))
  testthat::expect_identical(row(ev, "input_carried"), rep(FALSE, 18L))
  # The internal per-instrument reader uses the same column meanings.
  for (case in list(list(output_gap, sma), list(default_gap, sma), list(default_gap, ret))) {
    frame <- frame_evidence(case[[1L]], case[[2L]], start)
    seam <- ledgr:::ledgr_history_feature_planes(case[[1L]], "AAA", case[[2L]], calculation_start = start)
    for (field in c("calculated", "ready", "calculation_valid", "input_carried", "output_carried",
                    "carry_age_sessions", "missing_reason")) {
      testthat::expect_identical(row(frame, field), seam[[field]], info = field)
    }
    testthat::expect_identical(row(frame, "source_ts_utc"), as.numeric(seam$source_ts_utc))
  }
  # A ready cell whose calculation is not finite reads calculation_non_finite,
  # so every cell that is not calculation_valid carries a reason.
  non_finite <- ledgr_indicator("non_finite", fn = function(window) if (window$close[[nrow(window)]] > 12) NA_real_ else 1,
                                requires_bars = 1L, history_class = "bounded", required_fields = "close")
  levels <- indicator_history_substrate(c(10, 11, 12, 13, 14))
  ev <- frame_evidence(levels, non_finite, NULL)
  testthat::expect_identical(row(ev, "missing_reason"), c("", "", "", "calculation_non_finite", "calculation_non_finite"))
  testthat::expect_identical(row(ev, "ready"), rep(TRUE, 5L))
  testthat::expect_identical(row(ev, "calculation_valid"), c(TRUE, TRUE, TRUE, FALSE, FALSE))
  testthat::expect_identical(ledgr:::ledgr_history_feature_planes(levels, "AAA", non_finite)$missing_reason,
                             row(ev, "missing_reason"))
  # Input carry is limited to the definition's own required fields.
  high_gap <- indicator_history_substrate(c(10, 11, 12, 13, 14), fields = list(high = c(11, 12, NA, 14, 15)))
  high_only <- ledgr_indicator("high_level", fn = function(window) window$high[[nrow(window)]], requires_bars = 1L,
                               history_class = "bounded", required_fields = "high")
  testthat::expect_identical(row(frame_evidence(high_gap, sma, NULL), "input_carried"), rep(FALSE, 5L))
  testthat::expect_identical(row(frame_evidence(high_gap, high_only, NULL), "input_carried"), c(FALSE, FALSE, TRUE, FALSE, FALSE))

  # A strategy's history frames report these planes, identically on the run,
  # sweep and explicit-precompute routes. BBB has no print on sessions 3 and
  # 4: default price carry fills the SMA's close there; the return carries
  # its session-2 value as output (output_carry = 2) and session 5 is past
  # that age.
  seen <- new.env()
  reader <- function(ctx) {
    list(
      level = ledgr_history_frame(ctx, feature = "level", lookback = Inf, min_observations = 0L, layout = "long"),
      ret = ledgr_history_frame(ctx, feature = "ret", lookback = Inf, min_observations = 0L, layout = "long"),
      values = ledgr_history_frame(ctx, feature = "ret", lookback = Inf, min_observations = 0L)
    )
  }
  fixture <- history_fixture(strategy = history_spy(seen, reader), policy = ledgr_history_policy(output_carry = 2L),
                                  features = ledgr_feature_map(level = ledgr_ind_sma(2L), ret = ledgr_ind_returns(1L)))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  axis <- fixture$axis
  close(ledgr_run(fixture$exp, params = list(tag = "run"), run_id = "planes"))
  ledgr_sweep(fixture$exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep"))))
  grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "precompute")))
  ledgr_sweep(fixture$exp, grid, precomputed_features = ledgr_precompute_features(fixture$exp, grid))
  at <- function(tag) seen[[paste(tag, history_iso(axis[[5L]]))]]
  run <- at("run")
  plane <- function(evidence, field, id = "BBB") {
    out <- evidence[[field]][evidence$instrument_id == id]
    if (identical(field, "source_ts_utc")) out <- as.numeric(out)
    unname(out)
  }
  testthat::expect_identical(plane(run$level, "input_carried"), c(FALSE, FALSE, TRUE, TRUE, FALSE))
  testthat::expect_identical(plane(run$level, "calculated"), rep(TRUE, 5L))
  testthat::expect_identical(plane(run$level, "ready"), c(FALSE, TRUE, TRUE, TRUE, TRUE))
  testthat::expect_identical(plane(run$level, "calculation_valid"), c(FALSE, TRUE, TRUE, TRUE, TRUE))
  testthat::expect_identical(plane(run$level, "output_carried"), rep(FALSE, 5L))
  testthat::expect_identical(plane(run$level, "input_carried", "AAA"), rep(FALSE, 5L))
  ret_2 <- (22 - 21) / 21
  testthat::expect_identical(run$values$BBB, c(NA, ret_2, ret_2, ret_2, NA))
  testthat::expect_identical(plane(run$ret, "input_carried"), rep(FALSE, 5L))
  testthat::expect_identical(plane(run$ret, "output_carried"), c(FALSE, FALSE, TRUE, TRUE, FALSE))
  # Sessions 1 and 5 are admitted but not ready (warm-up, then re-warming
  # after the gap); sessions 3 and 4 are not admitted and are output-carried.
  testthat::expect_identical(plane(run$ret, "calculated"), c(TRUE, TRUE, FALSE, FALSE, TRUE))
  testthat::expect_identical(plane(run$ret, "calculation_valid"), c(FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(plane(run$ret, "ready"), c(FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(plane(run$ret, "source_ts_utc"), c(NA, rep(as.numeric(axis[[2L]]), 3L), NA))
  testthat::expect_identical(plane(run$ret, "carry_age_sessions"), c(NA, 0L, 1L, 2L, NA))
  testthat::expect_identical(plane(run$ret, "missing_reason"),
                             c("not_ready", "", "output_carried", "output_carried", "not_ready"))
  testthat::expect_identical(plane(run$ret, "calculation_valid", "AAA"), c(FALSE, rep(TRUE, 4L)))
  for (tag in c("sweep", "precompute")) {
    testthat::expect_identical(at(tag)$level, run$level, info = tag)
    testthat::expect_identical(at(tag)$ret, run$ret, info = tag)
  }
})

# Two instruments on 14 declared sessions with gaps; AAA misses day 6, BBB
# days 4 to 9.
parity_snapshot <- function() {
  dates <- as.Date("2020-01-01") + 0:13
  sessions <- ledgr_facts_sessions(
    data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
               knowledge_time = as.POSIXct("2019-12-01", tz = "UTC"), stringsAsFactors = FALSE),
    venue_id = "XNYS"
  )
  days <- list(AAA = c(1:5, 7:14), BBB = c(1:3, 10:14))
  bars <- do.call(rbind, lapply(names(days), function(id) {
    day <- days[[id]]
    close <- (if (identical(id, "AAA")) 100 else 50) + day + sin(day)
    data.frame(ts_utc = as.POSIXct(paste(dates[day], "16:00:00"), tz = "UTC"), instrument_id = id, open = close,
               high = close + 1, low = close - 1, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
  ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
                         facts = ledgr_facts(sessions), price_basis = "split_adjusted")
}

# Writes every feature value the strategy reads as one warning line per pulse.
parity_strategy <- function(ctx, params) {
  ids <- c("sma_2", "ret", "ema", "macd_signal", "bb_up", "custom")
  values <- unlist(lapply(c("AAA", "BBB"), function(instrument) {
    vapply(ids, function(id) ctx[[id]][[instrument]], numeric(1))
  }))
  warning(sprintf("PARITY|%s|%s", ctx$ts_utc, paste(ifelse(is.na(values), "NA", sprintf("%.17g", values)), collapse = ",")),
          call. = FALSE)
  ctx$hold()
}

parity_lines <- function(messages) sort(messages[startsWith(messages, "PARITY|")], method = "radix")

# Starts two sweep workers.
# ledgr-test-profile: review
testthat::test_that("feature values reach strategies byte-identically, and a refusal keeps its class, in a run, a sweep and two workers", {
  ledgr_test_claim("LCL-0305", block = "LTB-0312", rule = "contract-context-strict-features", kind = "invariant",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
                              "fault_before_append", "feat_alias_swapped", "feat_value_perturbed", "reused_lookup",
                              "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  snapshot <- parity_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(
    sma_2 = ledgr_ind_sma(2L),
    ret = ledgr_ind_returns(1L),
    ema = ledgr_ind_ttr("EMA", input = "close", n = 3L),
    macd_signal = ledgr_ind_ttr("MACD", input = "close", output = "signal", nFast = 2L, nSlow = 3L, nSig = 2L),
    bb_up = ledgr_ind_ttr("BBands", input = "close", output = "up", n = 3L),
    custom = ledgr_indicator("custom_last", function(window) window$close[[nrow(window)]], requires_bars = 2L)
  )
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, parity_strategy, features = features,
                                 valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  run_messages <- character()
  bt <- withCallingHandlers(ledgr_run(experiment, run_id = "feature-parity"), warning = function(w) {
    run_messages <<- c(run_messages, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  on.exit(close(bt), add = TRUE)
  run_lines <- parity_lines(run_messages)
  testthat::expect_length(run_lines, 14L)

  grid <- ledgr_grid_named(one = list(strategy = list()))
  sweep_lines <- function(sweep) {
    parity_lines(unlist(lapply(sweep$warnings, function(conditions) vapply(conditions, conditionMessage, character(1))),
                        use.names = FALSE))
  }
  testthat::expect_identical(sweep_lines(ledgr_sweep(experiment, grid, stop_on_error = TRUE)), run_lines)

  # A mismatched custom bounded pair refuses with the same class on every
  # route and before any candidate runs.
  mismatch <- ledgr_indicator("mismatch_pair", fn = function(window) window$close[[2L]] - window$close[[1L]],
                              series_fn = function(bars, params) c(NA, diff(bars$close)) + 1e-9, requires_bars = 2L,
                              history_class = "bounded", required_fields = "close")
  refusing <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
                               function(ctx, params) stop("strategy must not run"), features = list(mismatch),
                               valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(refusing, run_id = "parity-refusal"), class = "ledgr_indicator_gap_parity")
  testthat::expect_error(ledgr_sweep(refusing, grid, stop_on_error = TRUE), class = "ledgr_indicator_gap_parity")

  if (requireNamespace("mirai", quietly = TRUE) && !ledgr_test_in_coverage()) {
    two <- ledgr_grid_named(one = list(strategy = list()), two = list(strategy = list()))
    parallel <- ledgr_sweep(experiment, two, workers = 2L, stop_on_error = TRUE)
    testthat::expect_identical(parallel$status, c("DONE", "DONE"))
    lines <- sweep_lines(parallel)
    testthat::expect_identical(lines[seq(1L, length(lines), by = 2L)], run_lines)
    testthat::expect_identical(lines[seq(2L, length(lines), by = 2L)], run_lines)
    testthat::expect_error(ledgr_sweep(refusing, two, workers = 2L, stop_on_error = TRUE),
                           class = "ledgr_indicator_gap_parity")
  }
})

# Kept in review as the suite disposition decided; its last case needs the optional TTR package.
# ledgr-test-profile: review
testthat::test_that("a terminal interval ends feature carry and bounded windows, after every relisting", {
  ledgr_test_claim("LCL-0312", block = "LTB-0320", rule = "contract-context-strict-features", kind = "reference")
  # A delisting makes sessions 4-6 terminal-inactive (its print at 4 is
  # structural), a relisting print arrives at session 7 and session 8 is
  # missing. The terminal carry barrier stays sticky after relisting, so
  # session 7's close is never carried; and a terminal interval ends bounded
  # windows as well as carry, so SMA(2) is not ready until two treated rows
  # after the relisting, never mean(12, 17).
  axis <- indicator_history_axis(10L)
  delisting <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = axis[[4L]], effective_to = axis[[7L]],
                                               knowledge_time = axis[[1L]] - 3600, assertion = "known_inactive",
                                               terminal_event = "delisted", source = "fixture", stringsAsFactors = FALSE))
  substrate <- indicator_history_substrate(c(10, 11, 12, 99, NA, NA, 17, NA, 19, 20), lifetime = delisting)
  sma <- ledgr_ind_sma(2L)
  testthat::expect_identical(indicator_feature_values(substrate, sma), c(NA, 10.5, 11.5, NA, NA, NA, NA, NA, NA, 19.5))
  ev <- frame_evidence(substrate, sma, NULL)
  testthat::expect_identical(as.vector(ev$input_carried), rep(FALSE, 10L))
  testthat::expect_identical(as.vector(ev$missing_reason)[7:10], c("not_ready", "required_input_missing", "not_ready", ""))
  testthat::expect_identical(as.vector(ev$barrier_reason)[3:4], c("", "terminal"))
  # The internal reader applies the same window rule to its carried-input
  # counts: no window spans the terminal interval.
  seam <- ledgr:::ledgr_history_feature_planes(substrate, "AAA", sma)
  testthat::expect_identical(seam$required_input_count[c(3L, 7L, 10L)], c(2L, NA, 2L))

  # Every relisting restarts, not only the first: two delisting cycles at
  # sessions 5-6 and 12-13 with relistings at 7 and 14. SMA(3) at session 14
  # is not ready, never mean(20, 21, 24); nothing is carried after either
  # relisting.
  axis20 <- indicator_history_axis(20L)
  cycles <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = c(axis20[[1L]] - 7200, axis20[c(5L, 7L, 12L, 14L)] - 3600),
    effective_to = as.POSIXct(c(axis20[c(5L, 7L, 12L, 14L)] - 3600, NA), origin = "1970-01-01", tz = "UTC"),
    knowledge_time = axis20[[1L]] - 7200,
    assertion = c("known_active", "known_inactive", "known_active", "known_inactive", "known_active"),
    terminal_event = c(NA, "delisting", NA, "delisting", NA),
    source = "fixture",
    stringsAsFactors = FALSE
  ))
  two <- indicator_history_substrate(c(10, 11, 12, 13, 99, 99, 17, 18, 19, 20, 21, 99, 99, 24, 25, 26, 27, 28, 29, 30),
                                lifetime = cycles)
  sma3 <- ledgr_ind_sma(3L)
  testthat::expect_identical(indicator_feature_values(two, sma3),
                             c(NA, NA, 11, 12, NA, NA, NA, NA, 18, 19, 20, NA, NA, NA, NA, 25, 26, 27, 28, 29))
  two_seam <- ledgr:::ledgr_history_feature_planes(two, "AAA", sma3)
  testthat::expect_identical(two_seam$missing_reason[14:16], c("not_ready", "not_ready", ""))
  testthat::expect_identical(is.na(two_seam$required_input_count[14:16]), c(TRUE, TRUE, FALSE))
  testthat::expect_identical(as.vector(frame_evidence(two, sma3, NULL)$ready)[14:16], c(FALSE, FALSE, TRUE))
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(indicator_feature_values(substrate, ledgr_ind_ttr("EMA", input = "close", n = 2L)),
                             c(NA, 10.5, 11.5, NA, NA, NA, NA, NA, NA, 19.5))
})

# Six durable runs per clock and a two-worker sweep.
# ledgr-test-profile: review
testthat::test_that("post-warmup NA is accepted on the fn and series_fn paths on both clocks, while NaN and Inf refuse", {
  ledgr_test_claim("LCL-0549", block = "LTB-0567", rule = "contract-context-indicator-computation", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append",
                              "feat_value_perturbed", "reused_lookup", "sizing_skip_recorded",
                              "targets_wrong_refusal", "worker_capacity_lowered"))
  # An indicator undefined at a cell says so with NA on either path; the
  # strategy reads NA and the evidence reports calculation_non_finite.
  probe <- function(path, kind) {
    scalar <- function(window, params) {
      x <- window$close[[nrow(window)]]
      if (x > 103) switch(params$bad, na = NA_real_, nan = NaN, inf = Inf) else x
    }
    if (identical(path, "fn")) return(ledgr_indicator("probe", fn = scalar, requires_bars = 1L, params = list(bad = kind)))
    ledgr_indicator("probe", fn = scalar, requires_bars = 1L, params = list(bad = kind),
      series_fn = function(bars, params) {
        ifelse(bars$close > 103, switch(params$bad, na = NA_real_, nan = NaN, inf = Inf), bars$close)
      })
  }
  bar_native <- function() {
    ts <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:7
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", close = 100 + 1:8)
    bars$open <- bars$high <- bars$low <- bars$close
    bars$volume <- 1000
    ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  }
  # One snapshot per clock; every case runs under its own run ID.
  for (clock in c("bar_native", "declared_sessions")) {
    snapshot <- if (identical(clock, "bar_native")) bar_native() else availability_runtime_fixture(days = 8L)
    for (path in c("fn", "series_fn")) {
      for (kind in c("na", "nan", "inf")) {
        label <- paste(clock, path, kind)
        seen <- new.env(parent = emptyenv())
        seen$x <- numeric()
        args <- list(snapshot, function(ctx, params) {
          seen$x <- c(seen$x, ctx[["probe"]][["AAA"]])
          ctx$hold()
        }, features = list(probe(path, kind)), opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
        if (identical(clock, "declared_sessions")) args$valuation_policy <- ledgr_valuation_stale(1L)
        exp <- do.call(ledgr_experiment, args)
        testthat::expect_identical(isTRUE(exp$availability$active), identical(clock, "declared_sessions"), info = label)
        run_id <- gsub(" ", "-", label)
        grid <- ledgr_grid_named(one = list(strategy = list()))
        if (identical(kind, "na")) {
          close(ledgr_run(exp, run_id = run_id))
          testthat::expect_identical(ledgr_run_info(snapshot, run_id)$status, "DONE", info = label)
          testthat::expect_identical(seen$x, c(101, 102, 103, rep(NA_real_, 5L)), info = label)
          testthat::expect_identical(ledgr_sweep(exp, grid, stop_on_error = TRUE)$status, "DONE", info = label)
        } else {
          testthat::expect_error(ledgr_run(exp, run_id = run_id), class = "ledgr_invalid_feature_output", info = label)
          testthat::expect_identical(ledgr_run_info(snapshot, run_id)$status, "FAILED", info = label)
          testthat::expect_identical(seen$x, numeric(), info = label)
          testthat::expect_error(ledgr_sweep(exp, grid, stop_on_error = TRUE), class = "ledgr_invalid_feature_output",
                                 info = label)
        }
      }
    }
    ledgr_snapshot_close(snapshot)
  }

  # The evidence of an accepted post-warmup NA, on either path: ready, not
  # calculation-valid, calculation_non_finite.
  levels <- indicator_history_substrate(c(100, 101, 102, 103, 104, 105))
  for (path in c("fn", "series_fn")) {
    ev <- frame_evidence(levels, probe(path, "na"), NULL)
    testthat::expect_identical(as.numeric(ev$value), c(100, 101, 102, 103, NA, NA), info = path)
    testthat::expect_identical(as.vector(ev$ready), rep(TRUE, 6L), info = path)
    testthat::expect_identical(as.vector(ev$calculation_valid), c(rep(TRUE, 4L), FALSE, FALSE), info = path)
    testthat::expect_identical(as.vector(ev$missing_reason), c("", "", "", "", "calculation_non_finite", "calculation_non_finite"),
                               info = path)
  }
  # A TTR row that is undefined after warmup completes with no
  # calculation-valid cell: runSD over one observation (TTR warns, as
  # variance over one observation is NA).
  ev <- suppressWarnings(frame_evidence(levels, ledgr_ind_ttr("runSD", input = "close", n = 1L), NULL))
  testthat::expect_true(all(is.na(as.numeric(ev$value))))
  testthat::expect_false(any(as.vector(ev$calculation_valid)))

  # The causality checks still refuse a prefix mismatch and a sampled pair
  # disagreement, and sample only finite calculated cells.
  plain <- indicator_history_substrate(10:15)
  prefix_na <- ledgr_indicator("prefix_na", fn = function(window) 1, requires_bars = 1L, required_fields = "close",
    series_fn = function(bars) {
      v <- rep(1, nrow(bars))
      if (nrow(bars) < 6L) v[[nrow(bars)]] <- NA_real_
      v
    })
  testthat::expect_error(ledgr:::ledgr_history_compute_feature_series(plain, list(feature = prefix_na)),
                         class = "ledgr_feature_lookahead_detected")
  parity_after_na <- ledgr_indicator("parity_after_na", fn = function(window) 0, requires_bars = 1L,
    gap_contract = "strict_window", required_fields = "close", series_fn = function(bars) ifelse(bars$close == 13, NA_real_, bars$close))
  testthat::expect_error(ledgr:::ledgr_history_compute_feature_series(plain, list(feature = parity_after_na)),
                         class = "ledgr_indicator_gap_parity")
  all_na <- ledgr_indicator("all_na", fn = function(window) 0, requires_bars = 1L, gap_contract = "strict_window",
                            required_fields = "close", series_fn = function(bars) rep(NA_real_, nrow(bars)))
  testthat::expect_identical(as.numeric(ledgr:::ledgr_history_compute_feature_series(plain, list(feature = all_na))[[1L]]),
                             rep(NA_real_, 6L))

  # An NA cell is neither filled by output carry nor a carry source; a later
  # missing input carries the earlier finite output within its age limit,
  # and the segment recovers. Retained-plane and recomputing evidence agree.
  gap <- indicator_history_substrate(c(10, 11, 12, 13, NA, 16, 17), policy = ledgr_history_policy(price_carry = NULL, output_carry = 3L))
  carry <- ledgr_indicator("carry", requires_bars = 1L, gap_contract = "strict_window", required_fields = "close",
    fn = function(window) if (utils::tail(window$close, 1L) == 13) NA_real_ else utils::tail(window$close, 1L),
    series_fn = function(bars) ifelse(bars$close == 13, NA_real_, bars$close))
  values <- ledgr:::ledgr_history_compute_feature_series(gap, list(feature = carry))
  testthat::expect_identical(as.numeric(values[[1L]]), c(10, 11, 12, NA, 12, 16, 17))
  frame <- frame_evidence(gap, carry, NULL)
  seam <- ledgr:::ledgr_history_feature_planes(gap, "AAA", carry)
  for (f in c("value", "calculated", "ready", "calculation_valid", "output_carried", "source_ts_utc",
              "carry_age_sessions", "missing_reason")) {
    testthat::expect_identical(as.vector(frame[[f]]), as.vector(seam[[f]]), info = f)
  }
  # The NA cell has no output source; the carried cell's source is session 3.
  testthat::expect_identical(as.numeric(frame$source_ts_utc), as.numeric(gap$axis)[c(1L, 2L, 3L, NA, 3L, 6L, 7L)])
  testthat::expect_identical(as.vector(frame$calculated), c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE))
  testthat::expect_identical(as.vector(frame$ready), c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE))
  testthat::expect_identical(as.vector(frame$calculation_valid), c(TRUE, TRUE, TRUE, FALSE, FALSE, TRUE, TRUE))
  testthat::expect_identical(as.vector(frame$output_carried), c(FALSE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE))
  testthat::expect_identical(as.vector(frame$carry_age_sessions), c(0L, 0L, 0L, NA, 2L, 0L, 0L))
  testthat::expect_identical(as.vector(frame$missing_reason), c("", "", "", "calculation_non_finite", "output_carried", "", ""))

  # Public paths on an NA-and-recovery fixture: the NA cell survives the
  # projection, the precompute payload, a sweep reusing it, pulse
  # inspection, both history-reader forms and worker execution.
  recover <- ledgr_indicator("gap", requires_bars = 1L,
    fn = function(window) {
      x <- window$close[[nrow(window)]]
      if (x == 104) NA_real_ else x
    },
    series_fn = function(bars) ifelse(bars$close == 104, NA_real_, bars$close))
  expected <- c(101, 102, 103, NA, 105, 106, 107, 108)
  snapshot <- availability_runtime_fixture(days = 8L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$flat <- numeric()
  reading <- function(ctx, params) {
    seen$flat <- c(seen$flat, ctx[["gap"]][["AAA"]])
    seen$wide <- ledgr_history_frame(ctx, feature = "gap", lookback = Inf, instruments = "decision_axis", min_observations = 0L)
    seen$long <- ledgr_history_frame(ctx, feature = "gap", lookback = Inf, instruments = "decision_axis",
                                     min_observations = 0L, layout = "long")
    c(AAA = if (is.na(ctx[["gap"]][["AAA"]])) 1 else 0)
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, reading, features = list(recover),
                          valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  testthat::expect_true(isTRUE(exp$availability$active))
  close(ledgr_run(exp, run_id = "na-recovery"))
  testthat::expect_identical(seen$flat, expected)
  testthat::expect_identical(as.numeric(seen$wide$AAA), expected)
  testthat::expect_identical(as.numeric(seen$long$value), expected)
  testthat::expect_identical(seen$long$calculation_valid, !is.na(expected))
  testthat::expect_identical(seen$long$missing_reason, ifelse(is.na(expected), "calculation_non_finite", ""))
  axis <- as.POSIXct(paste(as.Date("2020-01-01") + 0:7, "16:00:00"), tz = "UTC")
  for (k in c(4L, 5L)) {
    pulse <- ledgr_pulse_snapshot(exp, ts_utc = axis[[k]])
    testthat::expect_identical(unname(pulse[["gap"]][["AAA"]]), expected[[k]], info = k)
    close(pulse)
  }

  # The sweep strategy checks the literal value and the history evidence at
  # every pulse and stops on any difference, so serial, reused and worker
  # execution each prove what they read. It is self-contained for workers.
  acting <- function(ctx, params) {
    expected <- c(101, 102, 103, NA, 105, 106, 107, 108)
    k <- match(ctx$ts_utc, sprintf("2020-01-%02dT16:00:00Z", 1:8))
    if (is.na(k)) stop("unexpected pulse ", ctx$ts_utc)
    value <- unname(ctx[["gap"]][["AAA"]])
    if (!identical(value, expected[[k]])) {
      stop(sprintf("gap at pulse %d reads %s, expected %s", k, format(value), format(expected[[k]])))
    }
    long <- ledgr::ledgr_history_frame(ctx, feature = "gap", lookback = Inf, instruments = "decision_axis",
                                       min_observations = 0L, layout = "long")
    want <- expected[seq_len(k)]
    if (!identical(as.numeric(long$value), want) || !identical(long$calculation_valid, !is.na(want)) ||
        !identical(long$missing_reason, ifelse(is.na(want), "calculation_non_finite", ""))) {
      stop(sprintf("gap history evidence differs at pulse %d", k))
    }
    c(AAA = if (is.na(value)) 1 else 0)
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, acting, features = list(recover),
                          valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list()), two = list(strategy = list()))
  cols <- c("candidate_id", "status", "final_equity", "total_return", "n_trades", "time_in_market")
  serial <- as.data.frame(ledgr_sweep(exp, grid, stop_on_error = TRUE))[cols]
  testthat::expect_identical(serial$status, c("DONE", "DONE"))
  testthat::expect_identical(serial$n_trades, c(1L, 1L))
  pre <- ledgr_precompute_features(exp, grid)
  testthat::expect_identical(as.numeric(pre$projection$feature_values$gap[1L, ]), expected)
  testthat::expect_identical(as.numeric(pre$payload[[1L]]$values$AAA), expected)
  reused <- as.data.frame(ledgr_sweep(exp, grid, precomputed_features = pre, stop_on_error = TRUE))[cols]
  testthat::expect_identical(reused, serial)
  if (!requireNamespace("mirai", quietly = TRUE)) testthat::skip("the mirai worker backend is not installed")
  workers <- as.data.frame(ledgr_sweep(exp, grid, workers = 2L, stop_on_error = TRUE))[cols]
  testthat::expect_identical(workers, serial)
})

# The bar-native and declared-session configs a real run builds, captured at
# the rebuild of the stored definitions.
stored_builtins <- function() {
  list(sma_1 = ledgr_ind_sma(1L), sma_3 = ledgr_ind_sma(3L), sma_200 = ledgr_ind_sma(200L), return_1 = ledgr_ind_returns(1L))
}

dispatch_bar_native_snapshot <- function(n = 55L) {
  ts <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 86400 * (seq_len(n) - 1L)
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", close = 10 + seq_len(n))
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
}

stored_builtin_configs <- function() {
  rebuild <- ledgr:::ledgr_feature_defs_from_config
  capture <- function(snapshot, availability) {
    seen <- new.env(parent = emptyenv())
    testthat::local_mocked_bindings(
      ledgr_feature_defs_from_config = function(cfg) {
        seen$cfg <- cfg
        rebuild(cfg)
      },
      .package = "ledgr"
    )
    args <- list(snapshot, function(ctx, params) ctx$hold(), features = unname(stored_builtins()),
                 opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
    if (availability) args$valuation_policy <- ledgr_valuation_stale(1L)
    close(ledgr_run(do.call(ledgr_experiment, args), run_id = paste0("stored_builtin_", availability)))
    seen$cfg
  }
  dense <- dispatch_bar_native_snapshot()
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  active <- availability_runtime_fixture(days = 55L)
  on.exit(ledgr_snapshot_close(active), add = TRUE)
  list(bar_native = capture(dense, FALSE), availability = capture(active, TRUE))
}

# The expected rebuild: the constructor's conversion with each stored
# declaration and the stored fingerprint applied explicitly.
stored_builtin_expected <- function(builtin, stored) {
  def <- ledgr:::ledgr_precompute_feature_def_from_indicator(builtin)
  for (field in c("gap_contract", "history_class", "required_fields", "input_carry", "tolerance")) {
    if (!is.null(stored[[field]])) def[[field]] <- stored[[field]]
  }
  if (!is.null(stored$fingerprint)) def$fingerprint <- stored$fingerprint
  def
}

# Non-function fields exactly; functions by code, formals and captures.
expect_same_def <- function(actual, expected, info) {
  fp <- function(f) ledgr:::ledgr_function_fingerprint(f, include_captures = TRUE)
  testthat::expect_setequal(names(actual), names(expected))
  for (field in names(expected)) {
    if (is.function(expected[[field]])) {
      testthat::expect_true(is.function(actual[[field]]), info = paste(info, field))
      if (is.function(actual[[field]])) testthat::expect_identical(fp(actual[[field]]), fp(expected[[field]]), info = paste(info, field))
    } else {
      testthat::expect_identical(actual[[field]], expected[[field]], info = paste(info, field))
    }
  }
}

stored_rebuilt <- function(cfg) {
  out <- ledgr:::ledgr_feature_defs_from_config(cfg)
  stats::setNames(out, vapply(out, function(d) d$id, character(1)))
}

stored_defs <- function(cfg) stats::setNames(cfg$features$defs, vapply(cfg$features$defs, function(d) d$id, character(1)))

# Two durable runs, one per clock.
# ledgr-test-profile: review
testthat::test_that("a stored built-in ID rebuilds and certifies as the built-in with its stored overlay, fingerprint and width", {
  ledgr_test_claim("LCL-1721", block = "LTB-1721", rule = "contract-context-strict-features", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  configs <- stored_builtin_configs()
  builtins <- stored_builtins()
  widths <- c(sma_1 = 1L, sma_3 = 3L, sma_200 = 200L, return_1 = 2L)
  for (clock in names(configs)) {
    cfg <- configs[[clock]]
    stored <- stored_defs(cfg)
    rebuilt <- stored_rebuilt(cfg)
    testthat::expect_setequal(names(rebuilt), names(builtins))
    for (id in names(builtins)) {
      label <- paste(clock, id)
      expect_same_def(rebuilt[[id]], stored_builtin_expected(builtins[[id]], stored[[id]]), label)
      testthat::expect_identical(rebuilt[[id]]$fingerprint, stored[[id]]$fingerprint, info = label)
      # The rebuilt definition certifies as the canonical built-in under the
      # stored fingerprint.
      cert <- ledgr:::ledgr_feature_certify(rebuilt[[id]])
      canonical <- ledgr:::ledgr_precompute_feature_def_from_indicator(builtins[[id]])
      canonical$fingerprint <- stored[[id]]$fingerprint
      testthat::expect_identical(cert$certification, "builtin", info = label)
      expect_same_def(cert$def, canonical, label)
      testthat::expect_identical(cert$declarations, ledgr:::ledgr_feature_def_declarations(canonical), info = label)
    }
    # History reads keep the built-ins' widths.
    got <- vapply(names(widths), function(id) ledgr:::ledgr_history_feature_width(rebuilt[[id]]), integer(1))
    testthat::expect_identical(got, widths, info = clock)
    # Without a stored fingerprint the rebuild takes the built-in's own and
    # still certifies as the built-in.
    unfingerprinted <- cfg
    unfingerprinted$features$defs <- lapply(cfg$features$defs, function(d) {
      d$fingerprint <- NULL
      d
    })
    bare <- stored_rebuilt(unfingerprinted)
    for (id in names(builtins)) {
      label <- paste(clock, id, "without fingerprint")
      own <- ledgr:::ledgr_precompute_feature_def_from_indicator(builtins[[id]])$fingerprint
      testthat::expect_identical(bare[[id]]$fingerprint, own, info = label)
      expect_same_def(bare[[id]], stored_builtin_expected(builtins[[id]], stored_defs(unfingerprinted)[[id]]), label)
      testthat::expect_identical(ledgr:::ledgr_feature_certify(bare[[id]])$certification, "builtin", info = label)
    }
  }
  # The declared-session clock stores the active fingerprint, not the base one.
  stored <- stored_defs(configs$availability)
  for (id in names(builtins)) {
    testthat::expect_false(identical(stored[[id]]$fingerprint, ledgr:::ledgr_indicator_fingerprint(builtins[[id]])))
    testthat::expect_identical(stored[[id]]$fingerprint,
      ledgr:::ledgr_active_feature_fingerprint(ledgr:::ledgr_precompute_feature_def_from_indicator(builtins[[id]])))
  }
  # Non-default stored declarations are applied, so an omitted overlay fails.
  cfg <- configs$availability
  cfg$features$defs <- lapply(cfg$features$defs, function(d) {
    d$required_fields <- c("open", "close")
    d$tolerance <- 1e-9
    d
  })
  rebuilt <- stored_rebuilt(cfg)
  for (id in names(builtins)) {
    testthat::expect_identical(rebuilt[[id]]$required_fields, c("open", "close"), info = id)
    testthat::expect_identical(rebuilt[[id]]$tolerance, 1e-9, info = id)
    expect_same_def(rebuilt[[id]], stored_builtin_expected(builtins[[id]], stored_defs(cfg)[[id]]), paste("overlay", id))
  }
})

stored_config <- function(...) list(features = list(enabled = TRUE, defs = list(list(...))))

# Kept in review as the suite disposition decided, beside the stored built-in rebuild.
# ledgr-test-profile: review
testthat::test_that("a malformed stored SMA ID refuses as the constructor does, and an unknown fingerprint as a run-hash mismatch", {
  ledgr_test_claim("LCL-1722", block = "LTB-1722", rule = "contract-context-strict-features", kind = "negative")
  # Class chains and messages recorded on the pin (fixtures/features/refusals.csv).
  ledgr_test_expect_refusal("features", "stored_sma_0", ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_0")))
  testthat::expect_warning(
    ledgr_test_expect_refusal("features", "stored_sma_overflow",
                              ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_2147483648"))),
    "integer range"
  )
  # A fingerprint-bearing malformed ID keeps the same refusals.
  ledgr_test_expect_refusal("features", "stored_sma_0_fingerprint",
                            ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_0", fingerprint = "unknown")))
  testthat::expect_warning(
    ledgr_test_expect_refusal("features", "stored_sma_overflow_fingerprint",
      ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_2147483648", fingerprint = "unknown"))),
    "integer range"
  )
  ledgr_test_expect_refusal("features", "stored_sma_fraction",
                            ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_1.5")))
  ledgr_test_expect_refusal("features", "stored_sma_unknown_fingerprint",
    ledgr:::ledgr_feature_defs_from_config(stored_config(id = "sma_997", fingerprint = "not-the-builtin")))
})
