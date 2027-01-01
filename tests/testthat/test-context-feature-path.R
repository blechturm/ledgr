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
  }, strategy_called = function(event) {
    calls$n <- calls$n + 1L })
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
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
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

# LDG-3391. Registration can precede feature refusal on either clock.
# Count strategy entries independently of the durable ledger.
path_attempt <- function(snapshot, features, holding = TRUE) {
  opening <- if (holding) ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)) else
    ledgr::ledgr_opening(1000)
  ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    signalCondition(structure(list(), class = c("strategy_called", "condition")))
    ctx$hold()
  }, features = features, opening = opening, cost_model = ledgr::ledgr_cost_zero())
}

path_attempt_rows <- function(snapshot, id) {
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  read <- function(columns, table) {
    DBI::dbGetQuery(con, paste("SELECT", columns, "FROM", table, "WHERE run_id = ? ORDER BY ALL"), params = list(id))
  }
  list(status = read("status", "runs")$status,
       features = read("feature_id, kind, history_class, required_fields, input_carry", "run_features"),
       events = read("event_seq, source, instrument_id, position_delta, ts_utc", "ledger_events"),
       anchors = read("event_seq, phase, instrument_id, net, ts_utc", "run_diagnostic_anchors"),
       equity = read("ts_utc, equity", "equity_curve"),
       coverage = read("logical_count", "run_diagnostic_coverage")$logical_count)
}

path_empty_attempt <- function(snapshot, id) {
  rows <- path_attempt_rows(snapshot, id)
  expect_identical(rows$status, "FAILED")
  expect_equal(rows$coverage, 0)
  expect_identical(nrow(rows$features), 0L)
  expect_identical(c(nrow(rows$events), nrow(rows$anchors), nrow(rows$equity)), c(0L, 0L, 0L))
}

test_that("a preparation refusal leaves no opening, even on a retry or after a failed fold", {
  for (declared in c(FALSE, TRUE)) local({
    snapshot <- if (declared) path_snapshot() else
      ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 101:108)), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    calls <- 0L
    run <- function(exp, id) {
      withCallingHandlers(ledgr::ledgr_run(exp, run_id = id),
        strategy_called = function(e) calls <<- calls + 1L)
    }
    for (holding in c(FALSE, TRUE)) {
      id <- if (holding) "shares" else "cash"
      exp <- path_attempt(snapshot, list(demeaned()), holding)
      for (attempt in 1:2) {
        expect_error(run(exp, id), class = "ledgr_feature_lookahead_detected")
        expect_identical(calls, 0L)
        path_empty_attempt(snapshot, id)
      }
    }

    exp <- path_attempt(snapshot, list(ledgr::ledgr_ind_sma(2)))
    # A fold error occurs after the opening transaction. Failing the
    # next anchor write must roll back both the deletion and new posting.
    local({
      testthat::local_mocked_bindings(ledgr_execute_fold = function(...) stop("fold refused"), .package = "ledgr")
      expect_error(run(exp, "retry"), "fold refused")
    })
    prior <- path_attempt_rows(snapshot, "retry")
    expect_identical(prior$events$source, "opening_position")
    expect_equal(prior$anchors$net, 1)
    fields <- data.frame(feature_id = "sma_2", kind = "native", history_class = "bounded",
                         required_fields = "close", input_carry = "eligible")
    fields$required_fields <- list("close")
    expect_identical(prior$features, fields)
    local({
      append <- DBI::dbAppendTable
      testthat::local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
        if (inherits(name, "Id") && identical(name@name[["table"]], "run_diagnostic_anchors")) stop("anchor write")
        append(conn, name, value, ...)
      }, .package = "DBI")
      expect_error(run(exp, "retry"), "anchor write")
    })
    expect_identical(path_attempt_rows(snapshot, "retry"), prior)
    local({
      testthat::local_mocked_bindings(ledgr_history_compute_feature_series = function(...) {
        rlang::abort("transient", class = "transient_preparation")
      }, .package = "ledgr")
      for (id in c("retry", "first")) {
        expect_error(run(exp, id), class = "transient_preparation")
        path_empty_attempt(snapshot, id)
      }
    })
    expect_identical(calls, 0L)
    # LDG-3392. A second strategy call proves one pulse finished. The
    # opening and preparation rows must already exist before strategy entry.
    for (id in c("retry", "replace")) {
      local({
        observer <- disposable_connection(snapshot$db_path)
        entries <- 0L
        call <- ledgr:::ledgr_call_strategy_fn
        testthat::with_mocked_bindings({
          expect_error(run(exp, id), "second pulse")
        }, ledgr_call_strategy_fn = function(...) {
          entries <<- entries + 1L
          if (entries == 2L) stop("second pulse")
          expect_identical(DBI::dbGetQuery(observer, "SELECT feature_id FROM run_features WHERE run_id = ?",
            params = list(id))$feature_id, "sma_2")
          call(...)
        }, .package = "ledgr")
        expect_identical(entries, 2L)
      })
      failed <- path_attempt_rows(snapshot, id)
      expect_identical(failed$status, "FAILED")
      expect_identical(failed$features, prior$features)
      expect_identical(failed$events, prior$events)
    }
    # Distinguish stale evidence from a successful replacement and make
    # the rollback check sensitive to a partial update.
    local({
      con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path)
      on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
      DBI::dbExecute(con, "UPDATE run_features SET kind = 'custom' WHERE run_id = 'replace'")
    })
    stale <- path_attempt_rows(snapshot, "replace")
    expect_identical(stale$features$kind, "custom")
    local({
      append <- DBI::dbAppendTable
      testthat::local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
        if (inherits(name, "Id") && identical(name@name[["table"]], "run_features")) stop("feature write")
        append(conn, name, value, ...)
      }, .package = "DBI")
      expect_error(run(exp, "replace"), "feature write")
      expect_identical(path_attempt_rows(snapshot, "replace"), stale)
      expect_error(run(exp, "initial"), "feature write")
      expect_identical(nrow(path_attempt_rows(snapshot, "initial")$events), 0L)
      expect_identical(nrow(path_attempt_rows(snapshot, "initial")$features), 0L)
    })
    testthat::with_mocked_bindings({
      expect_error(run(exp, "retry"), "preparation refused")
      path_empty_attempt(snapshot, "retry")
    }, ledgr_history_compute_feature_series = function(...) stop("preparation refused"), .package = "ledgr")
    for (id in c("first", "retry", "replace", "clean")) close(run(exp, id))
    clean <- path_attempt_rows(snapshot, "clean")
    expect_identical(clean$status, "DONE")
    expect_identical(clean$events$source, "opening_position")
    expect_equal(clean$events$position_delta, 1)
    expect_equal(clean$anchors$phase, 0)
    expect_equal(clean$anchors$net, 1)
    for (field in c("instrument_id", "ts_utc", "event_seq")) expect_identical(clean$events[[field]], clean$anchors[[field]])
    expect_identical(path_attempt_rows(snapshot, "retry"), clean)
    expect_identical(path_attempt_rows(snapshot, "first"), clean)
    expect_identical(path_attempt_rows(snapshot, "replace"), clean)
    expect_identical(clean$features, prior$features)
    expect_gt(calls, 0L)
  })
})

test_that("stale adapters refuse at admission or fresh preparation and never enter a strategy", {
  skip_if_not_installed("TTR")
  current <- ledgr::ledgr_ind_ttr("SMA", input = "close", n = 3)
  stale <- current
  stale$params$ttr_version <- "0.0.0"
  saved <- unserialize(serialize(stale, NULL))
  fingerprint <- ledgr:::ledgr_indicator_fingerprint
  expect_false(identical(fingerprint(saved), fingerprint(current)))
  mismatch <- "ledgr_indicator_provider_version_mismatch"
  for (declared in c(FALSE, TRUE)) local({
    snapshot <- if (declared) path_snapshot() else
      ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 101:108)), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    if (declared) {
      expect_error(path_attempt(snapshot, list(saved)), class = mismatch)
      expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
    }
    # The factory bypasses admission. Its concrete output still has to
    # match the provider before the first calculation.
    exp <- path_attempt(snapshot, function(params) list(saved))
    grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
    calls <- 0L
    store <- function() {
      con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
      on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
      tables <- sort(DBI::dbListTables(con))
      stats::setNames(vapply(tables, function(t) digest::digest(DBI::dbReadTable(con, t)), ""), tables)
    }
    before <- store()
    withCallingHandlers({
      expect_error(ledgr::ledgr_precompute_features(exp, grid), class = mismatch)
      expect_identical(store(), before)
      expect_error(ledgr::ledgr_sweep(exp, grid, stop_on_error = TRUE), class = mismatch)
      expect_identical(store(), before)
      at <- if (declared) "2020-01-08T16:00:00Z" else "2020-01-08T00:00:00Z"
      expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = at), class = mismatch)
      expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
      # A definition can become stale between admission and preparation.
      admitted <- path_attempt(snapshot, list(current))
      admitted$features[[1]] <- saved
      expect_error(ledgr::ledgr_run(admitted, run_id = "later"), class = mismatch)
      path_empty_attempt(snapshot, "later")
      for (attempt in 1:2) {
        e <- expect_error(ledgr::ledgr_run(exp, run_id = "stale"), class = mismatch)
        for (text in c(saved$id, "0.0.0", current$params$ttr_version)) expect_match(conditionMessage(e), text, fixed = TRUE)
        path_empty_attempt(snapshot, "stale")
      }
      info <- ledgr::ledgr_run_info(snapshot, "stale")
      expect_identical(info$dependency_versions$providers$TTR$definition_ids, saved$id)
      expect_identical(info$dependency_versions$providers$TTR$version, current$params$ttr_version)
      expect_error(ledgr::ledgr_run_preparation(snapshot, "stale"),
                   class = "ledgr_run_preparation_unavailable")
    }, strategy_called = function(e) calls <<- calls + 1L)
    expect_identical(calls, 0L)
    expect_identical(saved$params$ttr_version, "0.0.0")
    # Same ID, source and params, but author code: the ordinary sampled
    # lookahead check still runs instead of a provider refusal.
    custom <- ledgr::ledgr_indicator(saved$id, function(window) 0, requires_bars = 3,
      series_fn = function(bars, params) bars$close - mean(bars$close), params = saved$params, source = "TTR")
    expect_identical(ledgr:::ledgr_feature_certify(custom)$certification, "custom")
    expect_error(ledgr::ledgr_run(path_attempt(snapshot, list(custom)), run_id = "author"),
                 class = "ledgr_feature_lookahead_detected")
    path_empty_attempt(snapshot, "author")
  })
})

test_that("provider attestation follows adapter closures across preparation kinds and retries", {
  skip_if_not_installed("TTR")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 101:112)),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  sma <- ledgr::ledgr_ind_ttr("SMA", "close", n = 2L)
  dema <- ledgr::ledgr_ind_ttr("DEMA", "close", n = 2L, requires_bars = 6L)
  claimed <- ledgr::ledgr_indicator("claimed", function(window) mean(window$close),
    requires_bars = 2L, params = sma$params, source = "TTR")
  close(ledgr::ledgr_run(path_attempt(snapshot, list(claimed)), run_id = "claim"))
  expect_identical(ledgr::ledgr_run_info(snapshot, "claim")$dependency_versions$providers, list())
  expect_identical(ledgr::ledgr_run_preparation(snapshot, "claim")$provider_attested, FALSE)

  exp <- path_attempt(snapshot, list(sma, dema))
  run <- function() ledgr::ledgr_run(exp, run_id = "adapters")
  version <- as.character(utils::packageVersion("TTR"))
  installed <- utils::packageVersion
  # Register under a simulated TTR so the retained record differs from the retry.
  testthat::with_mocked_bindings({
    expect_error(run(), class = "ledgr_indicator_provider_version_mismatch")
  }, packageVersion = function(pkg, ...) {
    if (identical(pkg, "TTR")) return(package_version("999.0.0"))
    installed(pkg, ...)
  }, .package = "utils")
  prior <- ledgr::ledgr_run_info(snapshot, "adapters")
  expect_identical(prior$status, "FAILED")
  versions <- prior$dependency_versions
  expect_identical(names(versions$providers), "TTR")
  expect_identical(versions$providers$TTR$version, "999.0.0")
  expect_setequal(versions$providers$TTR$definition_ids, c(sma$id, dema$id))
  imports <- versions$providers$TTR$imports
  direct <- tools::package_dependencies("TTR", db = utils::installed.packages(),
    which = "Imports", recursive = FALSE)[[1L]]
  expect_setequal(names(imports), direct)
  for (pkg in direct) expect_identical(imports[[pkg]], as.character(utils::packageVersion(pkg)))
  expect_error(ledgr::ledgr_run_preparation(snapshot, "adapters"),
               class = "ledgr_run_preparation_unavailable")

  close(run())
  expect_identical(ledgr::ledgr_run_info(snapshot, "adapters")$dependency_versions, versions)
  expect_identical(ledgr::ledgr_run_strategy(snapshot, "adapters")$dependency_versions, versions)
  prepared <- ledgr::ledgr_run_preparation(snapshot, "adapters")
  expect_identical(prepared$feature_id, c(sma$id, dema$id))
  expect_identical(prepared$kind, c("verified_adapter", "custom"))
  expect_identical(prepared$provider_attested, c(TRUE, TRUE))
  expect_identical(prepared$provider_version, rep(version, 2L))
})

# LDG-3392. This strategy ignores every feature. Preparation evidence
# describes what was available, even when no signal was consulted.
test_that("a durable run records the actual resolved choices once on either clock", {
  skip_if_not_installed("TTR")
  version <- as.character(utils::packageVersion("TTR"))
  params <- ledgr::ledgr_ind_ttr("SMA", "close", n = 2)$params
  params$ttr_version <- "0.0.0"
  author <- ledgr::ledgr_indicator("ttr_sma_2", function(window) mean(window$close),
    requires_bars = 2, params = params, source = "TTR", required_fields = "close", history_class = "bounded")
  pair <- ledgr::ledgr_ind_ttr_outputs("ATR", "hlc", n = 2, outputs = c("atr", "tr"),
    naming = c(atr = "average", tr = "range_today"))
  map <- ledgr::ledgr_feature_map(weighted = ledgr::ledgr_ind_ttr("WMA", "close", n = ledgr::ledgr_param("n")),
    relative = ledgr::ledgr_ind_returns(1), purported = author, pair)
  expected <- data.frame(
    run_id = "choices",
    feature_id = c("average", "range_today", "return_1", "ttr_sma_2", "ttr_wma_1"),
    kind = c("verified_adapter", "verified_adapter", "native", "custom", "verified_adapter"),
    history_class = c("history_dependent", "bounded", "bounded", "bounded", "history_dependent"),
    required_fields = I(list(c("high", "low", "close"), c("high", "low", "close"), "close", "close", "close")),
    input_carry = c("excluded", "excluded", "excluded", "eligible", "eligible"))
  expected$required_fields <- unclass(expected$required_fields)
  for (declared in c(FALSE, TRUE)) local({
    snapshot <- if (declared) path_snapshot() else
      ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 101:108)), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    exp <- path_attempt(snapshot, map)
    run <- function(n) ledgr::ledgr_run(exp, run_id = "choices", feature_params = list(n = n))
    grid <- ledgr::ledgr_grid_named(one = list(strategy = list(), feature = list(n = 1)))
    payload <- ledgr::ledgr_precompute_features(exp, grid)
    sweep <- ledgr::ledgr_sweep(exp, grid, precomputed_features = payload, stop_on_error = TRUE)
    expect_identical(sweep$status, "DONE")
    close(ledgr::ledgr_run(path_attempt(snapshot, list()), run_id = "empty"))
    con <- disposable_connection(snapshot$db_path)
    rows <- function() DBI::dbGetQuery(con, "SELECT * FROM run_features ORDER BY feature_id")
    expect_identical(nrow(rows()), 0L)
    close(run(1))
    expect_identical(rows(), expected)
    record <- DBI::dbGetQuery(con, paste(
      "SELECT config_binding, config_hash, versions_binding FROM runs",
      "JOIN run_provenance USING (run_id) WHERE run_id = 'choices'"))
    cfg <- stored_record(con, "choices")
    expect_true(all(vapply(cfg$features$defs, function(d) {
      !"params" %in% names(d) && nzchar(d$params_hash)
    }, TRUE)))
    defs <- ledgr::ledgr_run_info(snapshot, "choices")$config$features$defs
    names(defs) <- vapply(defs, function(d) d$id, "")
    expect_setequal(names(defs), expected$feature_id)
    expect_identical(ledgr:::ledgr_alias_map_from_config(cfg)[["weighted"]], "ttr_wma_1")
    expect_true(all(nzchar(vapply(defs, function(d) d$fingerprint, ""))))
    expect_identical(defs$average$params$output, "atr")
    expect_identical(defs$range_today$params$output, "tr")
    expect_equal(defs$average$params$args$n, 2)
    expect_equal(defs$average$requires_bars, 3)
    expect_equal(defs$ttr_wma_1$stable_after, 1)
    expect_equal(cfg$history$price_carry, 5)
    expect_null(cfg$history$output_carry)
    expect_identical(defs$ttr_sma_2$params$ttr_version, "0.0.0")
    expect_identical(defs$ttr_wma_1$params$ttr_version, version)
    provider <- stored_record(con, "choices", "versions")$providers$TTR
    expect_identical(provider$version, version)
    expect_setequal(provider$definition_ids, c("average", "range_today", "ttr_wma_1"))
    expect_identical(ledgr:::config_hash(cfg),
                     record$config_hash)
    no_work <- function(...) stop("terminal run prepared again")
    testthat::with_mocked_bindings({
      close(run(1))
      expect_error(run(2), class = "ledgr_run_hash_mismatch")
    }, ledgr_history_compute_feature_series = no_work, ledgr_run_restart_nonterminal = no_work, .package = "ledgr")
    expect_identical(rows(), expected)
  })
})
