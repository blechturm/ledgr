# Feature path: the sampled causality checks refuse look-ahead and fn and
# series_fn disagreement before any side effect; feature computation is one
# uncached path, so a changed capture recomputes; explicit precompute
# payloads are deduplicated and validated before reuse; later bars never
# change earlier prepared values.
# contracts.md#contract-context-feature-path
#
# ctx$flat() and ctx$hold() are tested in test-context-pulse-data.R, and the
# read-only interactive tools in test-context-inspection.R.
#
# Independent references: hand arithmetic on literal closes and the pin's
# recorded refusals (fixtures/features/refusals.csv; PROVENANCE.md there).

# AAA on `days` declared XNYS sessions from 2020-01-01 (closes at 16:00 UTC)
# closing `close` (100 + k by default).
path_snapshot <- function(days = 8L, close = 100 + seq_len(days)) {
  dates <- as.Date("2020-01-01") + seq_len(days) - 1L
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  ts <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = close, high = close + 1, low = close - 1, close = close,
                     volume = 1000)
  ledgr::ledgr_snapshot_from_df(bars[!is.na(close), ], instruments_df = data.frame(instrument_id = "AAA"),
                                facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted",
                                db_path = tempfile(fileext = ".duckdb"))
}

path_experiment <- function(snapshot, features, strategy = function(ctx, params) ctx$hold()) {
  ledgr::ledgr_experiment(snapshot, strategy, features = features, valuation_policy = ledgr::ledgr_valuation_stale(1L),
                          opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
}

# The close minus the mean of the whole series: its first value reads the
# future.
demeaned <- function() {
  ledgr::ledgr_indicator("demeaned_close", fn = function(window) 0, requires_bars = 1L,
                         series_fn = function(bars, params) bars$close - mean(bars$close))
}

test_that("preparation refuses a look-ahead definition as recorded before any payload, candidate or strategy call", {
  snapshot <- path_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env()
  calls$n <- 0L
  withCallingHandlers({
    exp <- path_experiment(snapshot, list(demeaned()), function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$hold()
    })
    grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
    # The first session's value on the full history is 101 - 104.5 = -3.5; on
    # the history ending there it is 0.
    expect_identical(refusal_of(ledgr::ledgr_precompute_features(exp, grid)), refusal_record("features", "lookahead_precompute"))
    expect_identical(refusal_of(ledgr::ledgr_sweep(exp, grid, stop_on_error = TRUE)), refusal_record("features", "lookahead_sweep"))
    expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
    expect_identical(refusal_of(ledgr::ledgr_run(exp, run_id = "lookahead-refusal")), refusal_record("features", "lookahead_run"))
    expect_identical(calls$n, 0L)
    # The durable run was registered first and is left FAILED, with no ledger
    # or equity row.
    runs <- ledgr::ledgr_run_list(snapshot)
    expect_identical(runs$status[runs$run_id == "lookahead-refusal"], "FAILED")
    con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    for (table in c("ledger_events", "equity_curve")) {
      expect_identical(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s WHERE run_id = 'lookahead-refusal'", table))$n, 0,
                       label = table)
    }
  }, strategy_called = function(event) { calls$n <- calls$n + 1L })
})

test_that("a series_fn that leaks the final close is refused and its causal twin passes", {
  close <- 110 + (1:8) * 0.1 + 0.2
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = close)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  pulse <- function(series_fn) {
    feature <- ledgr::ledgr_indicator("last_close", fn = function(window) tail(window$close, 1L), requires_bars = 1L,
                                      series_fn = series_fn)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(feature),
                                   opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-08T00:00:00Z")
  }
  expect_error(pulse(function(bars, params) rep(tail(bars$close, 1L), nrow(bars))), class = "ledgr_feature_lookahead_detected")
  causal <- pulse(function(bars, params) bars$close)
  expect_identical(causal$last_close, c(AAA = close[[8L]]))
})

test_that("the causality check probes the instrument with the most calculated cells at no more than four fixed positions", {
  expect_identical(ledgr:::ledgr_history_feature_causality_positions(400L), c(1L, 134L, 267L, 400L))
  expect_identical(ledgr:::ledgr_history_feature_causality_positions(2L), 1:2)
  expect_identical(ledgr:::ledgr_history_feature_causality_positions(0L), integer())
  # AAA prints only on the last ten of twenty days, BBB on all of them: the
  # refusal names BBB.
  days <- 20L
  snapshot <- session_snapshot(list(AAA = c(rep(NA, 10L), 101:110), BBB = round(50 + sin(seq_len(days)), 4)),
                               days = as.Date("2021-01-04") + seq_len(days) - 1L)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = list(demeaned()), valuation_policy = ledgr::ledgr_valuation_stale(20),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  e <- tryCatch(ledgr::ledgr_precompute_features(exp, ledgr::ledgr_grid_named(one = list(strategy = list()))), error = identity)
  expect_s3_class(e, "ledgr_feature_lookahead_detected")
  expect_match(conditionMessage(e), "for instrument 'BBB'", fixed = TRUE)
})

test_that("a custom bounded fn and series_fn pair is refuted at a sampled position unless a tolerance is declared", {
  close <- round(100 + (1:18) + 3 * sin(1:18), 4)
  snapshot <- path_snapshot(18L, close)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # The session-to-session change, with series_fn off by 1e-9 at session 17
  # (the last calculated cell with later history, a sampled position).
  late <- function(bars, params) {
    out <- c(NA, diff(bars$close))
    hit <- format(bars$ts_utc, "%Y-%m-%d", tz = "UTC") == "2020-01-17"
    out[hit] <- out[hit] + 1e-9
    out
  }
  pair <- function(tolerance = NULL, history_class = "bounded") {
    ledgr::ledgr_indicator("late_mismatch", fn = function(window) window$close[[2L]] - window$close[[1L]], series_fn = late,
                           requires_bars = 2L, required_fields = "close", history_class = history_class, tolerance = tolerance)
  }
  pulse <- function(feature) {
    ledgr::ledgr_pulse_snapshot(path_experiment(snapshot, list(feature)), ts_utc = "2020-01-18T16:00:00Z")
  }
  e <- tryCatch(pulse(pair()), error = identity)
  expect_s3_class(e, "ledgr_indicator_gap_parity")
  expect_match(conditionMessage(e), "late_mismatch", fixed = TRUE)
  expect_match(conditionMessage(e), "AAA", fixed = TRUE)
  expect_match(conditionMessage(e), "2020-01-17", fixed = TRUE)
  # A declared tolerance admits the difference; it is not used for values.
  tolerant <- pulse(pair(tolerance = 1e-6))
  expect_identical(tolerant$late_mismatch, c(AAA = close[[18L]] - close[[17L]]))
  # A history-dependent pair is not refuted.
  expect_s3_class(pulse(pair(history_class = "history_dependent")), "ledgr_pulse_context")
})

test_that("feature computation is uncached: a changed direct capture recomputes values and changes config identity", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(100, 101, 102, 103))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # Buys 1 whenever the scaled close exceeds 150: never at scale 1, always at 2.
  run <- function(scale, run_id) {
    captured_scale <- scale
    feature <- ledgr::ledgr_indicator("scaled_close", fn = function(window) tail(window$close, 1L) * captured_scale,
                                      requires_bars = 1L)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      targets <- ctx$flat()
      targets[["AAA"]] <- if (ctx$scaled_close[["AAA"]] > 150) 1 else 0
      targets
    }, features = list(feature), opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = run_id)
    on.exit(close(bt), add = TRUE)
    list(fills = nrow(as.data.frame(ledgr::ledgr_results(bt, "fills"))), hash = ledgr::ledgr_run_info(snapshot, run_id)$config_hash)
  }
  one <- run(1, "scale-1")
  two <- run(2, "scale-2")
  expect_identical(one$fills, 0L)
  expect_identical(two$fills, 1L)
  expect_false(identical(one$hash, two$hash))
})

test_that("a precompute payload resolves factories per candidate, dedupes by fingerprint and serves each candidate its feature", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:5, BBB = 120 + 1:5)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  # Each candidate reads its own SMA and holds floor(SMA) - 110 of AAA.
  withCallingHandlers({
    strategy <- function(ctx, params) {
      value <- ctx[[paste0("sma_", params$n)]][["AAA"]]
      signalCondition(structure(list(key = paste(params$tag, ctx$ts_utc), value = value),
        class = c("decision_observed", "condition")))
      targets <- ctx$flat()
      if (!is.na(value)) targets[["AAA"]] <- floor(value) - 110
      targets
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, features = function(params) list(ledgr::ledgr_ind_sma(params$n)),
                                   opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
    grid <- ledgr::ledgr_grid_named(a = list(strategy = list(n = 2, tag = "a")), b = list(strategy = list(n = 2, tag = "b")),
                                    c = list(strategy = list(n = 4, tag = "c")))
    payload <- ledgr::ledgr_precompute_features(exp, grid)
    expect_s3_class(payload, "ledgr_precomputed_features")
    # Two candidates share SMA(2); the union holds two definitions.
    expect_identical(nrow(payload$feature_union), 2L)
    expect_identical(sort(payload$feature_union$feature_id), c("sma_2", "sma_4"))
    sweep <- ledgr::ledgr_sweep(exp, grid, precomputed_features = payload)
    expect_identical(sweep$status, c("DONE", "DONE", "DONE"))
    read <- function(tag) unname(unlist(mget(sprintf("%s 2020-01-%02dT00:00:00Z", tag, 1:5), envir = seen)))
    # AAA closes 110 + d on day d: SMA(2) is 109.5 + d from day 2, SMA(4)
    # 108.5 + d from day 4.
    expect_identical(read("a"), c(NA, 111.5, 112.5, 113.5, 114.5))
    expect_identical(read("b"), read("a"))
    expect_identical(read("c"), c(NA, NA, NA, 112.5, 113.5))
    # SMA(2): targets 1, 2, 3 fill at the opens of days 3 to 5 (113, 114, 115),
    # so cash is 100000 - 342 with three held at 115. SMA(4): 2 bought at 115.
    expect_identical(sweep$final_equity, c(100003, 100003, 100000))
    rm(list = ls(seen), envir = seen)
    expect_identical(ledgr::ledgr_sweep(exp, grid)$final_equity, sweep$final_equity)
    expect_identical(read("c"), c(NA, NA, NA, 112.5, 113.5))
  }, decision_observed = function(event) { seen[[event$key]] <- event$value })
})

test_that("a precompute payload is refused for another snapshot, universe, labels, engine or feature set as recorded", {
  bars <- constant_bars(list(AAA = 110 + 1:5, BBB = 120 + 1:5))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- function(snap, universe) {
    ledgr::ledgr_experiment(snap, function(ctx, params) ctx$flat(), universe = universe,
                            features = function(params) list(ledgr::ledgr_ind_sma(params$n)),
                            opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  }
  exp <- experiment(snapshot, c("AAA", "BBB"))
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)), b = list(strategy = list(n = 3)))
  payload <- ledgr::ledgr_precompute_features(exp, grid)
  changed <- bars
  changed[1L, c("open", "high", "low", "close")] <- changed[1L, c("open", "high", "low", "close")] + 1
  other <- ledgr::ledgr_snapshot_from_df(changed, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
  stale <- payload
  stale$feature_engine_version <- "stale-feature-engine"
  validate <- ledgr:::ledgr_validate_precomputed_features
  expect_identical(refusal_of(validate(payload, experiment(other, c("AAA", "BBB")), grid)),
                   refusal_record("features", "precomputed_mismatch_snapshot"))
  expect_identical(refusal_of(validate(payload, experiment(snapshot, "AAA"), grid)),
                   refusal_record("features", "precomputed_mismatch_universe"))
  expect_identical(refusal_of(validate(payload, exp, ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)),
                                                                            c = list(strategy = list(n = 3))))),
                   refusal_record("features", "precomputed_mismatch_grid"))
  expect_identical(refusal_of(validate(stale, exp, grid)), refusal_record("features", "precomputed_mismatch_engine"))
  expect_identical(refusal_of(validate(payload, exp, ledgr::ledgr_grid_named(a = list(strategy = list(n = 2)),
                                                                            b = list(strategy = list(n = 4))))),
                   refusal_record("features", "precomputed_mismatch_feature"))
  # A sweep refuses the mismatched payload before any candidate runs.
  expect_error(ledgr::ledgr_sweep(experiment(other, c("AAA", "BBB")), grid, precomputed_features = payload),
               class = "ledgr_precomputed_snapshot_mismatch")
  # Changing only the authored alias map must invalidate the reusable payload.
  mapped <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr::ledgr_feature_map(first = ledgr::ledgr_ind_sma(2)),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  single <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  mapped_payload <- ledgr::ledgr_precompute_features(mapped, single)
  renamed <- ledgr::ledgr_experiment(snapshot, mapped$strategy,
    features = ledgr::ledgr_feature_map(second = ledgr::ledgr_ind_sma(2)),
    opening = mapped$opening, cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_sweep(renamed, single, precomputed_features = mapped_payload),
    class = "ledgr_precomputed_feature_mismatch")
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
  expect_identical(ledgr::ledgr_run_list(other)$run_id, character())
  for (snap in list(snapshot, other)) {
    con <- ledgr:::get_connection(snap)
    for (table in c("ledger_events", "equity_curve", "run_diagnostics")) {
      expect_identical(DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n FROM", table))$n, 0, label = table)
    }
  }
})

test_that("precomputing bar-native features refuses an in-range instrument gap without writing a run", {
  bars <- constant_bars(list(AAA = 10 + 1:5, BBB = 20 + 1:5))
  bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct("2020-01-03", tz = "UTC")), ]
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(ledgr::ledgr_ind_sma(2)),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_identical(refusal_of(ledgr::ledgr_precompute_features(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))),
    refusal_record("features", "precompute_coverage_gap"))
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
  con <- ledgr:::get_connection(snapshot)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events")$n, 0)
})

test_that("changing only later bars leaves every earlier prepared feature value unchanged", {
  bars <- constant_bars(list(AAA = 100 + 1:5))
  later <- bars
  later[4:5, c("open", "high", "low", "close")] <- later[4:5, c("open", "high", "low", "close")] + 100
  sma3 <- function(b) {
    snapshot <- ledgr::ledgr_snapshot_from_df(b, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(ledgr::ledgr_ind_sma(3)),
                                   opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-05T00:00:00Z")
    ledgr::ledgr_history_frame(ctx, feature = "sma_3", lookback = Inf, min_observations = 0)$AAA
  }
  base <- sma3(bars)
  shifted <- sma3(later)
  expect_identical(base, c(NA, NA, 102, 103, 104))
  expect_identical(shifted[1:3], base[1:3])
  # Day 4: (102 + 103 + 204) / 3.
  expect_identical(shifted[[4L]], 409 / 3)
})

test_that("a grid of more than twenty candidates without a precompute payload warns with its class", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:3)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(ledgr::ledgr_ind_sma(2)),
                                 opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_warning(ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:21)), class = "ledgr_missing_precomputed_features_warning")
  expect_no_warning(ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:20)))
})
