# Feature path (contracts.md#contract-context-feature-path): the sampled
# causality checks refuse look-ahead and fn/series_fn disagreement before any
# side effect, at a fixed bounded set of positions; feature computation is one
# uncached path, so a changed capture recomputes; explicit precompute payloads
# are deduplicated by fingerprint and validated against current identity
# before reuse; and a large grid without a payload warns. Also the grouping
# of a stored sweep's candidate feature rows
# (contracts.md#contract-promotion-candidate-evidence).
#
# Reference: hand-computed prepared values and refusal fields (feature,
# instrument, session, both values), the recorded sweep fingerprints and
# hashes, a plain-R oracle of the grouped candidate rows.
# Invariant: future-only bar changes leave earlier feature values unchanged;
# a payload built again equals the first; equal captures give equal results.
# Negative: look-ahead, pair disagreement and every precompute mismatch
# refuse before a strategy call, a candidate or a run row, with the class
# chain and message the pin recorded (fixtures/features/refusals.csv; the
# direct look-ahead and pair refusals are newer than the pin and assert their
# class and fields); a failed durable run is recorded FAILED with no ledger or
# equity row.
#
# Not tested here: the history declarations and identity
# (test-context-indicator-computation.R), segment values and evidence planes
# (test-context-strict-features.R), scoring start and warmup feasibility of a
# payload (test-scoring-boundary.R) and stale captured windows in a
# payload (test-fold-preparation.R).

# Closes with an interior maximum, so a running maximum and a whole-history
# statistic differ at every sampled position.
causality_close <- function(n = 18L) 100 + seq_len(n) + 3 * sin(seq_len(n))

count_calls <- function(name, expr) {
  calls <- 0L
  original <- get(name, envir = asNamespace("ledgr"))
  counted <- function(...) {
    calls <<- calls + 1L
    original(...)
  }
  do.call(testthat::local_mocked_bindings, c(stats::setNames(list(counted), name), list(.package = "ledgr")))
  force(expr)
  calls
}

# Two or more instruments on one axis; `close` is a named list of close
# vectors (NA marks a missing bar).
panel_substrate <- function(close) {
  n <- length(close[[1L]])
  axis <- ws43_history_axis(n)
  ids <- names(close)
  bars <- do.call(rbind, lapply(ids, function(id) {
    x <- close[[id]]
    keep <- is.finite(x)
    data.frame(instrument_id = id, ts_utc = axis[keep], open = x[keep], high = x[keep] + 1, low = x[keep] - 1,
               close = x[keep], volume = 1000, stringsAsFactors = FALSE)
  }))
  data <- list(
    families = data.frame(family = "sessions", stringsAsFactors = FALSE),
    lifetime = NULL,
    sessions = data.frame(venue_id = "V", session_date = as.Date(axis), status = "open", session_open = axis - 6 * 3600,
                          session_close = axis, knowledge_time = axis - 6 * 3600, stringsAsFactors = FALSE)
  )
  config <- list(
    universe = list(instrument_ids = ids),
    availability = list(universe_rule = NULL, valuation_policy = unclass(ledgr_valuation_stale())),
    history_policy = ledgr_history_policy(price_carry = NULL)
  )
  ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(bars, ids, axis), instrument_ids = ids, axis = axis,
                                  availability_data = data, availability_config = config, snapshot_hash = "panel")
}

# A run, a sweep and a precompute on one small availability snapshot.
# ledgr-test-profile: review
testthat::test_that("preparation refuses a definition that reads later history, before any strategy call, candidate or payload", {
  ledgr_test_claim("LCL-0307", block = "LTB-0315", rule = "contract-context-feature-path", kind = "negative")
  close <- causality_close()
  substrate <- ws43_history_substrate(close)
  axis <- ws43_history_axis(length(close))

  # Valid series_fn, fn-only and built-in definitions pass unchanged. A
  # bounded fn-only definition receives exactly its requires_bars window,
  # during preparation and during the check.
  last_close <- ledgr_indicator("last_close", fn = function(window) window$close[[nrow(window)]], requires_bars = 2L,
                                stable_after = 4L, history_class = "bounded", required_fields = "close")
  windows <- local({
    rows <- integer()
    original <- ledgr:::ledgr_call_feature_fn
    testthat::local_mocked_bindings(
      ledgr_call_feature_fn = function(fn, window, params) {
        rows <<- c(rows, nrow(window))
        original(fn, window, params)
      },
      .package = "ledgr"
    )
    testthat::expect_identical(ws43_feature_values(substrate, last_close), c(NA, NA, NA, close[4:18]))
    rows
  })
  # 15 prepared windows, 15 for the probe's structure and 1 + 5 + 10 + 14
  # for the four sampled prefixes (sessions 4, 8, 13 and 17).
  testthat::expect_identical(length(windows), 15L + 15L + 1L + 5L + 10L + 14L)
  testthat::expect_true(all(windows == 2L))
  causal_series <- ledgr_indicator("causal_mean", fn = function(window) mean(window$close), requires_bars = 1L,
                                   series_fn = function(bars, params) cumsum(bars$close) / seq_len(nrow(bars)))
  testthat::expect_identical(ws43_feature_values(substrate, causal_series), cumsum(close) / seq_along(close))
  testthat::expect_identical(ws43_feature_values(substrate, ledgr_ind_sma(3L)),
                             c(NA, NA, vapply(3:18, function(k) mean(close[(k - 2L):k]), numeric(1))))

  # A series_fn that de-means over the whole history reads later rows; the
  # first sampled position is the first calculated session with later
  # history, and the prepared and prefix values are both finite.
  demeaned <- ledgr_indicator("demeaned_close", fn = function(window) 0, requires_bars = 1L,
                              series_fn = function(bars, params) bars$close - mean(bars$close))
  refusal <- tryCatch(ws43_feature_values(substrate, demeaned), error = identity)
  testthat::expect_s3_class(refusal, "ledgr_feature_lookahead_detected")
  testthat::expect_s3_class(refusal, "ledgr_invalid_feature_output")
  testthat::expect_identical(refusal$feature_id, "demeaned_close")
  testthat::expect_identical(refusal$instrument_id, "AAA")
  testthat::expect_identical(refusal$ts_utc, axis[[1L]])
  testthat::expect_identical(refusal$full_value, close[[1L]] - mean(close))
  testthat::expect_identical(refusal$prefix_value, 0)

  # A fn-only definition that carries state between calls leaks later
  # history into earlier values once the history has been seen.
  seen <- new.env(parent = emptyenv())
  seen$max <- -Inf
  running_max <- ledgr_indicator("running_max", fn = function(window) {
    seen$max <- max(seen$max, window$close)
    seen$max
  }, requires_bars = 1L, history_class = "bounded", required_fields = "close")
  refusal <- tryCatch(ws43_feature_values(substrate, running_max), error = identity)
  testthat::expect_s3_class(refusal, "ledgr_feature_lookahead_detected")
  testthat::expect_identical(refusal$feature_id, "running_max")
  testthat::expect_identical(refusal$ts_utc, axis[[1L]])
  testthat::expect_identical(refusal$full_value, close[[1L]])
  testthat::expect_identical(refusal$prefix_value, max(close))

  # The refusal precedes every strategy call and every ledger, equity or
  # sweep/precompute artifact. Sweep and precompute write nothing; a durable
  # run registers before it prepares features, so it is recorded FAILED with
  # no ledger or equity row.
  snapshot <- availability_runtime_fixture(days = 8L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  ran <- new.env(parent = emptyenv())
  ran$n <- 0L
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) {
      ran$n <- ran$n + 1L
      ctx$hold()
    },
    features = list(demeaned), valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  con <- get_connection(snapshot)
  store_rows <- function(table, run_id = NULL) {
    if (!DBI::dbExistsTable(con, table)) return(0)
    sql <- sprintf("SELECT COUNT(*) AS n FROM %s", table)
    if (!is.null(run_id)) sql <- paste0(sql, sprintf(" WHERE run_id = '%s'", run_id))
    DBI::dbGetQuery(con, sql)$n
  }
  grid <- ledgr_grid_named(one = list(strategy = list()))
  ledgr_test_expect_refusal("features", "lookahead_precompute", ledgr_precompute_features(experiment, grid))
  ledgr_test_expect_refusal("features", "lookahead_sweep", ledgr_sweep(experiment, grid, stop_on_error = TRUE))
  for (table in c("runs", "ledger_events", "equity_curve")) {
    testthat::expect_identical(store_rows(table), 0, info = table)
  }
  ledgr_test_expect_refusal("features", "lookahead_run", ledgr_run(experiment, run_id = "lookahead-refusal"))
  testthat::expect_identical(ran$n, 0L)
  testthat::expect_identical(store_rows("runs"), 1)
  testthat::expect_identical(ledgr_run_info(snapshot, "lookahead-refusal")$status, "FAILED")
  for (table in c("ledger_events", "equity_curve")) {
    testthat::expect_true(DBI::dbExistsTable(con, table), info = table)
    testthat::expect_identical(store_rows(table, "lookahead-refusal"), 0, info = table)
  }
})

testthat::test_that("the causality probe refuses a series_fn that leaks the final close and passes its causal twin", {
  ledgr_test_claim("LCL-0003", block = "LTB-0003", rule = "contract-context-feature-path", kind = "negative")
  # One instrument on eight daily bars rising by 0.1.
  step <- seq_len(8L)
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + (step - 1L) * 86400,
                     open = 110 + step * 0.1, high = 110 + step * 0.1 + 0.5, low = 110 + step * 0.1 - 0.5,
                     close = 110 + step * 0.1 + 0.2, volume = 1000 + step, stringsAsFactors = FALSE)
  causal <- list(id = "causal_close", requires_bars = 1L, stable_after = 1L, fn = function(window) tail(window$close, 1L),
                 series_fn = function(x, params = list()) as.numeric(x$close), params = list())
  leaking <- causal
  leaking$id <- "leaking_final_close"
  leaking$series_fn <- function(x, params = list()) rep(as.numeric(tail(x$close, 1L)), nrow(x))
  # The preparation path runs the probe; a checker that never refuses is
  # itself refused, so the detection below cannot pass vacuously.
  detects_leak <- function(checker) {
    error <- tryCatch(checker(leaking, bars), error = identity)
    if (!inherits(error, "ledgr_feature_lookahead_detected")) stop("The leaking feature was not detected.", call. = FALSE)
    invisible(TRUE)
  }
  prepare <- function(definition, bars) invisible(ws43_bars_feature_values(bars, definition))
  testthat::expect_silent(prepare(causal, bars))
  testthat::expect_silent(detects_leak(prepare))
  testthat::expect_error(detects_leak(function(...) invisible(TRUE)), "The leaking feature was not detected.", fixed = TRUE)
})

# A resource witness: prefix recomputations on 400-session histories.
# ledgr-test-profile: review
testthat::test_that("the causality check probes one instrument per definition at no more than four fixed positions", {
  ledgr_test_claim("LCL-0308", block = "LTB-0316", rule = "contract-context-feature-path", kind = "invariant")
  # At most four prefix recomputations of one probe instrument per
  # definition, whatever the history length; never all prefixes.
  calc <- ledgr_indicator("causal_mean", fn = function(window) mean(window$close), requires_bars = 1L,
                          series_fn = function(bars, params) cumsum(bars$close) / seq_len(nrow(bars)))
  fn_only <- ledgr_indicator("last_close", fn = function(window) window$close[[nrow(window)]], requires_bars = 2L,
                             history_class = "bounded", required_fields = "close")
  prefixes <- function(n, definitions) {
    substrate <- ws43_history_substrate(causality_close(n))
    count_calls("ledgr_history_feature_inputs_prefix", ledgr:::ledgr_history_compute_feature_series(substrate, definitions))
  }
  testthat::expect_identical(prefixes(12L, list(calc)), 4L)
  testthat::expect_identical(prefixes(400L, list(calc)), 4L)
  testthat::expect_identical(prefixes(400L, list(calc, fn_only)), 8L)
  testthat::expect_identical(ledgr:::ledgr_history_feature_causality_positions(400L), c(1L, 134L, 267L, 400L))
  testthat::expect_identical(ledgr:::ledgr_history_feature_causality_positions(2L), 1:2)
  testthat::expect_identical(ledgr:::ledgr_history_feature_causality_positions(0L), integer())

  # With several instruments the probe is still one instrument per
  # definition: the one with the most calculated cells. BBB sits between
  # AAA and CCC, so probing the first, the last or every instrument fails;
  # the count does not grow with instruments and a refusal names the probe.
  panel <- panel_substrate(list(AAA = c(rep(NA, 10L), 100 + 1:10), BBB = 50 + sin(1:20), CCC = c(rep(NA, 5L), 70 + 1:15)))
  testthat::expect_identical(
    count_calls("ledgr_history_feature_inputs_prefix", ledgr:::ledgr_history_compute_feature_series(panel, list(calc))),
    4L
  )
  demeaned <- ledgr_indicator("demeaned_close", fn = function(window) 0, requires_bars = 1L,
                              series_fn = function(bars, params) bars$close - mean(bars$close))
  refusal <- tryCatch(ledgr:::ledgr_history_compute_feature_series(panel, list(demeaned)), error = identity)
  testthat::expect_s3_class(refusal, "ledgr_feature_lookahead_detected")
  testthat::expect_identical(refusal$instrument_id, "BBB")

  # Every concrete definition is probed, including catalogue rows; a
  # definition with no calculated cell has nothing to probe.
  substrate <- ws43_history_substrate(causality_close(30L))
  testthat::expect_identical(
    count_calls("ledgr_history_feature_inputs_prefix", ledgr:::ledgr_history_compute_feature_series(
      substrate, list(ledgr_ind_sma(3L), ledgr_ind_ema(3L), ledgr_ind_returns(1L))
    )),
    12L
  )
  testthat::expect_identical(
    count_calls("ledgr_history_feature_inputs_prefix",
                ledgr:::ledgr_history_compute_feature_series(substrate, list(ledgr_ind_sma(40L)))),
    0L
  )
})

# Kept in review as the suite disposition decided; it computes 18-session substrates per case.
# ledgr-test-profile: review
testthat::test_that("a custom bounded fn/series_fn pair is refuted at the sampled positions unless a tolerance is declared", {
  ledgr_test_claim("LCL-0309", block = "LTB-0317", rule = "contract-context-feature-path", kind = "negative")
  close <- causality_close()
  substrate <- ws43_history_substrate(close)
  axis <- ws43_history_axis(length(close))
  pair <- function(id, series_fn, ...) {
    ledgr_indicator(id, fn = function(window) window$close[[2L]] - window$close[[1L]], series_fn = series_fn,
                    requires_bars = 2L, required_fields = "close", ...)
  }
  differences <- function(bars, params) c(NA, diff(bars$close))
  testthat::expect_identical(ws43_feature_values(substrate, pair("exact", differences, history_class = "bounded")),
                             c(NA, diff(close)))

  # The pair disagrees only on session 17, the last sampled position (the
  # final calculated session with later history). The disagreement depends
  # on that row alone, so the pair stays prefix invariant.
  late_ts <- format(axis[[17L]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  late <- function(bars, params) {
    out <- c(NA, diff(bars$close))
    hit <- format(bars$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") == late_ts
    out[hit] <- out[hit] + 1e-9
    out
  }
  refusal <- tryCatch(ws43_feature_values(substrate, pair("late_mismatch", late, history_class = "bounded")),
                      error = identity)
  testthat::expect_s3_class(refusal, "ledgr_indicator_gap_parity")
  testthat::expect_identical(refusal$feature_id, "late_mismatch")
  testthat::expect_identical(refusal$instrument_id, "AAA")
  testthat::expect_identical(refusal$ts_utc, axis[[17L]])
  testthat::expect_identical(refusal$fn_value, close[[17L]] - close[[16L]])
  testthat::expect_identical(refusal$series_value, close[[17L]] - close[[16L]] + 1e-9)
  testthat::expect_identical(refusal$tolerance, 0)

  # A declared tolerance admits the difference and enters identity.
  tolerant <- pair("late_mismatch", late, history_class = "bounded", tolerance = 1e-6)
  testthat::expect_identical(ws43_feature_values(substrate, tolerant)[[17L]], close[[17L]] - close[[16L]] + 1e-9)
  active <- function(indicator) {
    ledgr:::ledgr_active_feature_fingerprint(ledgr:::ledgr_precompute_feature_def_from_indicator(indicator))
  }
  testthat::expect_false(identical(active(tolerant), active(pair("late_mismatch", late, history_class = "bounded"))))

  # A history-dependent pair is not refuted: its series_fn values stand.
  testthat::expect_identical(ws43_feature_values(substrate, pair("dependent_pair", function(bars, params) rep(1, nrow(bars)))),
                             c(NA, rep(1, 17L)))

  # Built-ins and catalogue rows never call fn for refutation at runtime.
  catalogue <- list(ledgr_ind_sma(3L), ledgr_ind_ema(3L), ledgr_ind_rsi(3L), ledgr_ind_returns(2L))
  if (requireNamespace("TTR", quietly = TRUE)) catalogue <- c(catalogue, list(ledgr_ind_ttr("SMA", input = "close", n = 3L)))
  testthat::expect_identical(
    count_calls("ledgr_call_feature_fn", ledgr:::ledgr_history_compute_feature_series(substrate, catalogue)),
    0L
  )
})

# Two durable runs on one snapshot.
# ledgr-test-profile: review
testthat::test_that("a changed direct capture recomputes feature values and changes config identity", {
  ledgr_test_claim("LCL-1725", block = "LTB-1725", rule = "contract-context-feature-path", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append",
                              "feat_value_perturbed", "fill_price_ulp", "reused_lookup", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, instrument_id = "AAA", open = 100:103,
                     high = 101:104, low = 99:102, close = 100:103, volume = 1000, stringsAsFactors = FALSE)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    value <- ctx[["captured_value"]][["AAA"]]
    if (is.finite(value) && value > params$threshold) targets[["AAA"]] <- 1
    targets
  }
  run <- function(scale, run_id) {
    ledgr_indicator_remove("captured_value", missing_ok = TRUE)
    indicator <- ledgr_indicator(id = "captured_value", fn = function(window) tail(window$close, 1L) * scale,
                                 series_fn = function(series, params) series$close * scale, requires_bars = 1L)
    result <- ledgr_run(ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
                                         features = list(indicator), cost_model = ledgr_cost_zero()),
                        params = list(threshold = 150), run_id = run_id)
    on.exit(close(result), add = TRUE)
    stored <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT config_json FROM runs WHERE run_id = ?",
                              params = list(run_id))
    stored_config <- ledgr:::ledgr_json_read_config(stored$config_json[[1L]])
    # No feature-retention switch exists in the run's or the stored config.
    testthat::expect_false("persist" %in% names(result$config$features))
    testthat::expect_false("persist" %in% names(stored_config$features))
    list(fills = ledgr_results(result, "fills")[c("ts_utc", "instrument_id", "side", "qty", "price")],
         config_hash = ledgr_run_info(snapshot, run_id)$config_hash[[1L]])
  }
  # Scale 1 keeps every close below the threshold; scale 2 crosses it.
  one <- run(1, "captured-one")
  two <- run(2, "captured-two")
  testthat::expect_identical(nrow(one$fills), 0L)
  testthat::expect_gt(nrow(two$fills), 0L)
  testthat::expect_false(identical(one$config_hash, two$config_hash))
})

# Reference implementation of grouped candidate feature rows: the rows of
# each requested candidate in request order, or the row at its position when
# the table has no candidate_row column.
candidate_feature_rows_oracle <- function(candidate_features, candidate_rows) {
  lapply(seq_along(candidate_rows), function(i) {
    candidate_row <- candidate_rows[[i]]
    if ("candidate_row" %in% names(candidate_features)) {
      candidate_features[candidate_features$candidate_row == candidate_row, , drop = FALSE]
    } else {
      candidate_features[i, , drop = FALSE]
    }
  })
}

body_occurrences <- function(fun, token) {
  hits <- gregexpr(token, paste(deparse(body(fun)), collapse = "\n"), fixed = TRUE)[[1L]]
  if (hits[[1L]] == -1L) 0L else length(hits)
}

testthat::test_that("stored candidate feature rows are grouped once, in request order, positionally and when empty", {
  ledgr_test_claim("LCL-0474", block = "LTB-0484", rule = "contract-promotion-candidate-evidence", kind = "reference")
  # Three candidate scales against the oracle; rows keep candidate order and
  # duplicate requests, fall back to position, and accept empty input.
  for (n_candidates in c(1L, 7L, 31L)) {
    candidate_rows <- rep(seq_len(n_candidates), each = 2L)
    candidate_features <- data.frame(candidate_row = rev(candidate_rows),
                                     feature_id = paste0("feature-", seq_along(candidate_rows)), stringsAsFactors = FALSE)
    requested <- c(seq_len(n_candidates), 1L)
    testthat::expect_identical(ledgr:::ledgr_sweep_storage_candidate_feature_rows(candidate_features, requested),
                               candidate_feature_rows_oracle(candidate_features, requested),
                               info = paste("candidate scale", n_candidates))
  }
  positional <- data.frame(value = c("first", "second"))
  testthat::expect_identical(ledgr:::ledgr_sweep_storage_candidate_feature_rows(positional, c(2L, 1L)),
                             candidate_feature_rows_oracle(positional, c(2L, 1L)))
  testthat::expect_identical(
    ledgr:::ledgr_sweep_storage_candidate_feature_rows(data.frame(candidate_row = integer(), value = character()), integer()),
    list()
  )
  testthat::expect_identical(body_occurrences(ledgr:::ledgr_sweep_storage_candidate_rows,
                                              "ledgr_sweep_storage_candidate_feature_rows"), 1L)
  testthat::expect_identical(body_occurrences(ledgr:::ledgr_sweep_storage_candidate_feature_rows, "split("), 1L)
  testthat::expect_identical(body_occurrences(ledgr:::ledgr_sweep_storage_candidate_feature_rows, "groups[["), 1L)
})

# Builds a snapshot and an explicit precompute of three candidates; heavy_protocol as before.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a precompute resolves feature factories per candidate and dedupes them by fingerprint", {
  ledgr_test_claim("LCL-1726", block = "LTB-1726", rule = "contract-context-feature-path", kind = "reference")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:7)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  feature_factory <- function(params) {
    calls$n <- calls$n + 1L
    list(ledgr_ind_sma(params$n))
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot,
                          strategy = function(ctx, params) ctx$flat(), universe = "AAA", features = feature_factory,
                          cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 2)), c = list(strategy = list(n = 4)))
  precomputed <- ledgr_precompute_features(exp, grid)

  testthat::expect_equal(calls$n, 3L)
  testthat::expect_equal(nrow(precomputed$feature_union), 2L)
  candidates <- precomputed$candidate_features
  testthat::expect_match(candidates$feature_set_hash[[1]], "^[0-9a-f]{64}$")
  testthat::expect_identical(candidates$feature_set_hash[[1]], candidates$feature_set_hash[[2]])
  testthat::expect_false(identical(candidates$feature_set_hash[[1]], candidates$feature_set_hash[[3]]))
  testthat::expect_identical(candidates$feature_fingerprints[[1]], candidates$feature_fingerprints[[2]])
  testthat::expect_false(identical(candidates$feature_fingerprints[[1]], candidates$feature_fingerprints[[3]]))
  # The payload binds the snapshot hash and holds the projection's values.
  testthat::expect_identical(precomputed$snapshot_hash, ledgr_snapshot_info(snapshot)$snapshot_hash[[1]])
  first_payload <- precomputed$payload[[candidates$feature_fingerprints[[1]][[1]]]]
  testthat::expect_equal(unname(precomputed$projection$feature_values[[first_payload$feature_id]]["AAA", ]),
                         as.numeric(first_payload$values$AAA))
  testthat::expect_silent(ledgr:::ledgr_validate_precomputed_features(precomputed, exp, grid))

})

testthat::test_that("a sweep validates a precompute payload against the factory's current output before its candidates run", {
  ledgr_test_claim("LCL-1741", block = "LTB-1741", rule = "contract-context-feature-path", kind = "reference",
                   faults = c("batch_fault", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  # AAA on three daily bars closing 100, 101 and 102.
  offsets <- 0:2
  snapshot <- ledgr_snapshot_from_df(data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets,
                                                instrument_id = "AAA", open = 100 + offsets, high = 101 + offsets,
                                                low = 99 + offsets, close = 100 + offsets, volume = 1000,
                                                stringsAsFactors = FALSE))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  features <- function(params) {
    calls$n <- calls$n + 1L
    list(ledgr_indicator("custom_close", function(window) tail(window$close, 1), requires_bars = 1))
  }
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- if (ctx[["custom_close"]][["AAA"]] > 101) 1 else 0
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = features,
                          cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list()), b = list(strategy = list()))
  precomputed <- ledgr_precompute_features(exp, grid)
  # The factory runs once per candidate to check the payload, and the
  # candidates complete.
  calls$n <- 0L
  out <- ledgr_sweep(exp, grid, precomputed_features = precomputed)
  testthat::expect_identical(out$status, c("DONE", "DONE"))
  testthat::expect_identical(calls$n, 2L)
})

# Builds four snapshots, five precomputes and four sweeps; heavy_protocol as before.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a precompute payload is reused only for its snapshot, universe, labels, engine and feature union", {
  ledgr_test_claim("LCL-1727", block = "LTB-1727", rule = "contract-context-feature-path", kind = "negative",
                   faults = c("sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:4)
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  feature_factory <- function(params) list(ledgr_ind_sma(params$n))
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
                          universe = c("AAA", "BBB"), features = feature_factory, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 3)))
  precomputed <- ledgr_precompute_features(exp, grid)

  changed_bars <- bars
  changed_bars[1L, c("open", "high", "low", "close")] <- changed_bars[1L, c("open", "high", "low", "close")] + 1
  other_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(other_path), add = TRUE)
  other_snapshot <- ledgr_snapshot_from_df(changed_bars, db_path = other_path)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  other_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = other_snapshot, strategy = strategy,
                                universe = c("AAA", "BBB"), features = feature_factory, cost_model = ledgr_cost_zero())
  # Class chains and messages recorded on the pin (fixtures/features/refusals.csv).
  ledgr_test_expect_refusal("features", "precomputed_mismatch_snapshot",
                            ledgr:::ledgr_validate_precomputed_features(precomputed, other_exp, grid))
  one_universe_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
                                       universe = "AAA", features = feature_factory, cost_model = ledgr_cost_zero())
  ledgr_test_expect_refusal("features", "precomputed_mismatch_universe",
                            ledgr:::ledgr_validate_precomputed_features(precomputed, one_universe_exp, grid))
  testthat::expect_no_error(ledgr:::ledgr_validate_precomputed_features(precomputed, exp, grid, start = "2020-01-02"))
  relabeled_grid <- ledgr_grid_named(a = list(strategy = list(n = 2)), c = list(strategy = list(n = 3)))
  ledgr_test_expect_refusal("features", "precomputed_mismatch_grid",
                            ledgr:::ledgr_validate_precomputed_features(precomputed, exp, relabeled_grid))
  stale_engine <- precomputed
  stale_engine$feature_engine_version <- "stale-feature-engine"
  ledgr_test_expect_refusal("features", "precomputed_mismatch_engine",
                            ledgr:::ledgr_validate_precomputed_features(stale_engine, exp, grid))
  changed_grid <- ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 4)))
  ledgr_test_expect_refusal("features", "precomputed_mismatch_feature",
                            ledgr:::ledgr_validate_precomputed_features(precomputed, exp, changed_grid))


  # A factory sweep records the fingerprints and hashes recorded for SMA 10
  # and SMA 20 (normal runtime only: covr instruments closures).
  if (!ledgr_test_in_coverage()) {
    pinned_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
      function(ctx, params) {
        targets <- ctx$flat()
        value <- ctx[[paste0("sma_", params$n)]][["AAA"]]
        if (!is.na(value) && value > 0) targets["AAA"] <- params$n
        targets
      },
      features = feature_factory, cost_model = ledgr_cost_zero())
    out <- ledgr_sweep(pinned_exp, ledgr_grid_named(short = list(strategy = list(n = 10L)), long = list(strategy = list(n = 20L))),
                       seed = 123L)
    testthat::expect_identical(out$status, c("DONE", "DONE"))
    union <- c("638fc7be8fb9fa707dc42739a571e55dd4d06da3439c673efce25fe11bbb70d7",
               "722be865c97f7cc5d2aa85b95d7ceef74959da6c754d643cde2063ed5d0366a0")
    testthat::expect_identical(unlist(out$feature_fingerprints, use.names = FALSE), union)
    testthat::expect_identical(vapply(out$provenance, `[[`, character(1), "feature_set_hash"),
                               c("ec1b4b596232f550fef2354b08230dcbebd52dba16b618a15be28c4bcba34c1f",
                                 "790156753ee13f87911742cd1a70cfcf05124271e95c0f352b4ca10370601860"))
    testthat::expect_identical(attr(out, "feature_union"), union)
    testthat::expect_identical(attr(out, "feature_union_hash"), "f7026cd02411bdc7b52beab150390fc3facb90a9dd7c5c0b419ac4ddee22ee69")
  }

  # A payload computed from the data start serves any contained scoring
  # window; the scoring range creates no second identity.
  window_bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:7)
  window_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(window_path), add = TRUE)
  window_snapshot <- ledgr_snapshot_from_df(window_bars, db_path = window_path)
  on.exit(ledgr_snapshot_close(window_snapshot), add = TRUE)
  window_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = window_snapshot,
    strategy = function(ctx, params) {
      targets <- ctx$flat()
      if (ctx[["custom_close"]][["AAA"]] > params$threshold) targets[["AAA"]] <- params$qty
      targets
    },
    universe = "AAA",
    features = list(ledgr_indicator(id = "custom_close", fn = function(window) tail(window$close, 1), requires_bars = 1L,
                                    stable_after = 1L)),
    cost_model = ledgr_cost_zero())
  window_grid <- ledgr_grid_named(low = list(strategy = list(qty = 1, threshold = 103)),
                                  high = list(strategy = list(qty = 2, threshold = 106)))
  window <- ledgr:::ledgr_experiment_window(window_exp, "2020-01-04", "2020-01-08")
  full_precomputed <- ledgr_precompute_features(window_exp, window_grid)
  exact_precomputed <- ledgr_precompute_features(window_exp, window_grid, start = "2020-01-04", end = "2020-01-08")
  testthat::expect_no_error(ledgr:::ledgr_sweep_window(window_exp, window_grid, window = window,
                                                       precomputed_features = full_precomputed, seed = 101L))
  plain_window <- ledgr:::ledgr_sweep_window(window_exp, window_grid, window = window, seed = 101L)
  exact_window <- ledgr:::ledgr_sweep_window(window_exp, window_grid, window = window,
                                             precomputed_features = exact_precomputed, seed = 101L)
  metric_cols <- c("candidate_id", "status", "final_equity", "total_return", "n_trades")
  testthat::expect_identical(
    as.data.frame(stats::setNames(lapply(metric_cols, function(col) plain_window[[col]]), metric_cols)),
    as.data.frame(stats::setNames(lapply(metric_cols, function(col) exact_window[[col]]), metric_cols))
  )
  short_scoring <- ledgr_precompute_features(window_exp, window_grid, start = "2020-01-05", end = "2020-01-08")
  testthat::expect_no_error(ledgr:::ledgr_validate_precomputed_features(short_scoring, window_exp, window_grid, window = window))
  earlier_start <- exact_precomputed
  earlier_start$scoring_range$start <- "2020-01-03T00:00:00Z"
  testthat::expect_no_error(ledgr:::ledgr_validate_precomputed_features(earlier_start, window_exp, window_grid, window = window))

  # A missing bar inside the scoring range aborts the precompute.
  gap_bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:5)
  gap_bars <- gap_bars[!(gap_bars$instrument_id == "BBB" & gap_bars$ts_utc == ledgr_utc("2020-01-03")), , drop = FALSE]
  gap_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(gap_path), add = TRUE)
  gap_snapshot <- ledgr_snapshot_from_df(gap_bars, db_path = gap_path)
  on.exit(ledgr_snapshot_close(gap_snapshot), add = TRUE)
  ledgr_test_expect_refusal("features", "precompute_coverage_gap",
    ledgr_precompute_features(
      ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = gap_snapshot, strategy = strategy,
                       universe = c("AAA", "BBB"), features = list(ledgr_ind_returns(1)), cost_model = ledgr_cost_zero()),
      ledgr_grid_named(a = list(strategy = list(qty = 1)))
    ))
})

testthat::test_that("a grid of more than twenty candidates without a precompute payload warns with its class", {
  ledgr_test_claim("LCL-1728", block = "LTB-1728", rule = "contract-context-feature-path", kind = "reference")
  grid <- ledgr:::ledgr_executable_grid_normalize(data.frame(qty = seq_len(21)))
  testthat::expect_warning(ledgr:::ledgr_warn_large_grid_without_precomputed_features(grid, NULL),
                           class = "ledgr_missing_precomputed_features_warning")
  testthat::expect_silent(ledgr:::ledgr_warn_large_grid_without_precomputed_features(grid, list()))
})

# Builds two snapshots and two precomputes; heavy_protocol as before.
# ledgr-test-profile: heavy_protocol
testthat::test_that("changing only later bars leaves every earlier prepared feature value unchanged", {
  ledgr_test_claim("LCL-1729", block = "LTB-1729", rule = "contract-context-feature-path", kind = "invariant")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  changed <- bars
  changed[4:5, c("open", "high", "low", "close")] <- changed[4:5, c("open", "high", "low", "close")] + 100
  make_precomputed <- function(input, path, snapshot_id) {
    snapshot <- ledgr_snapshot_from_df(input, db_path = path, snapshot_id = snapshot_id)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$flat(),
                            features = list(ledgr_ind_sma(3)), cost_model = ledgr_cost_zero())
    ledgr_precompute_features(exp, ledgr_grid_named(only = list(strategy = list(qty = 0))))
  }
  first_path <- tempfile(fileext = ".duckdb")
  second_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(first_path, second_path)), add = TRUE)
  first <- make_precomputed(bars, first_path, "causal-prefix-a")
  second <- make_precomputed(changed, second_path, "causal-prefix-b")
  feature_id <- ledgr_feature_id(ledgr_ind_sma(3))
  first_values <- first$projection$feature_values[[feature_id]]["AAA", ]
  second_values <- second$projection$feature_values[[feature_id]]["AAA", ]
  testthat::expect_false(identical(first$snapshot_hash, second$snapshot_hash))
  testthat::expect_identical(first_values[1:3], second_values[1:3])
  testthat::expect_false(identical(first_values[4:5], second_values[4:5]))
})
