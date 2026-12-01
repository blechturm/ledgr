# Scoring boundaries and feature state from the data start
# contracts.md#contract-execution-window-start
#
# Reference: literal equity paths and equivalent window inputs. Negative: a distinct execution start
# refuses.
#
# Not tested here: fold lifecycle (test-fold-sweeps-and-walk-forward.R); indicator calculation
# (test-fold-preparation.R).

feature_start_day <- function(d) {
  as.POSIXct(paste(as.Date("2020-01-01") + d - 1L, "00:00:00"), tz = "UTC")
}

feature_start_iso <- function(d) {
  format(feature_start_day(d), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
}

feature_start_snapshot <- function(closes) {
  ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA",
      ts_utc = feature_start_day(seq_along(closes)),
      open = closes,
      high = closes + 0.5,
      low = closes - 0.5,
      close = closes,
      volume = 1000
    ),
    db_path = tempfile(fileext = ".duckdb")
  )
}

# An availability snapshot of one instrument on ten venue sessions (closes at
# 21:00 UTC, opens at 14:30 UTC), with the bar open equal to its close.
feature_start_availability <- function(closes) {
  days <- as.Date("2021-01-04") + c(0:4, 7:11)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  bars <- data.frame(
    instrument_id = "AAA", ts_utc = utc(days), open = closes, high = closes,
    low = closes, close = closes, volume = 1000
  )
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(
    session_date = calendar, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)
  )
  membership <- data.frame(
    effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t"
  )
  membership$members <- I(list("AAA"))
  facts <- ledgr_facts(
    ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr_facts_membership_snapshots(
      membership,
      universe_id = "u", complete = TRUE, knowledge = "assume_effective"
    )
  )
  snapshot <- ledgr_snapshot_from_df(
    bars, data.frame(instrument_id = "AAA"),
    db_path = tempfile(fileext = ".duckdb"), facts = facts, price_basis = "split_adjusted"
  )
  experiment <- function(strategy, opening) {
    ledgr_experiment(
      snapshot, strategy,
      universe = ledgr_universe_members("u"),
      features = ledgr_feature_map(window = ledgr_ind_sma(3L)),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
      opening = opening
    )
  }
  list(snapshot = snapshot, days = days, axis = utc(days), experiment = experiment)
}

scoring_boundary_day <- function(d) {
  as.POSIXct(paste(as.Date("2020-01-01") + d - 1L, "00:00:00"), tz = "UTC")
}

scoring_boundary_iso <- function(d) {
  format(scoring_boundary_day(d), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
}

scoring_boundary_snapshot <- function() {
  ledgr_snapshot_from_df(
    data.frame(
      instrument_id = "AAA",
      ts_utc = scoring_boundary_day(1:10),
      open = as.numeric(1:10),
      high = 1:10 + 0.5,
      low = 1:10 - 0.5,
      close = as.numeric(1:10),
      volume = 1000
    ),
    db_path = tempfile(fileext = ".duckdb")
  )
}

scoring_boundary_equity <- function(x) {
  data.frame(
    ts_utc = as.Date(x$ts_utc),
    equity = as.numeric(x$equity)
  )
}

scoring_window_test_bars <- function() {
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:9
  data.frame(
    ts_utc = dates,
    instrument_id = "AAA",
    open = 100 + seq_along(dates),
    high = 101 + seq_along(dates),
    low = 99 + seq_along(dates),
    close = 100 + seq_along(dates),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

scoring_window_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    targets["AAA"] <- params$qty
  }
  targets
}

scoring_window_final_bar_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  if (identical(ctx$ts_utc, params$entry_ts)) {
    targets["AAA"] <- params$qty
  }
  targets
}

scoring_window_norm_table <- function(x) {
  out <- tibble::as_tibble(x)
  for (col in intersect(c("run_id", "event_id"), names(out))) {
    out[[col]] <- NULL
  }
  if ("ts_utc" %in% names(out)) {
    out$ts_utc <- vapply(out$ts_utc, ledgr:::ledgr_normalize_ts_utc, character(1))
  }
  out
}

scoring_window_sweep_cols <- function(x, cols) {
  as.data.frame(
    stats::setNames(lapply(cols, function(col) x[[col]]), cols),
    stringsAsFactors = FALSE
  )
}

# Several durable run, sweep and walk-forward paths check feature state at the scoring start.
# ledgr-test-profile: review
testthat::test_that("availability features carry their state from the data start into every scoring window", {
  ledgr_test_claim("LCL-0196", block = "LTB-0196",
    rule = "contract-execution-window-start", kind = "reference",
    faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "feat_value_perturbed", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered", "wrong_origin"))
  # Closes 30 on sessions 1-5, then 6..10; every path scores from session 6.
  # From the data start SMA(3) reads 22, 14.33, 7, 8, 9 on sessions 6-10;
  # restarted at session 6 it would read NA, NA, 7, 8, 9. (Availability
  fixture <- feature_start_availability(c(rep(30, 5), 6:10))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  days <- fixture$days
  axis <- fixture$axis
  # Hold one share while SMA(3) is above 10: from the data start the strategy
  # buys on session 6, fills at session 7's open of 7, sells on session 8
  # (SMA 7), fills at session 9's open of 9 and ends at 1002. Restarted, SMA(3)
  # never exceeds 10 and the run ends flat at 1000.
  level_strategy <- function(ctx, params) {
    value <- ctx[["window"]][["AAA"]]
    target <- ctx$flat()
    if (!is.na(value) && value > 10) target[["AAA"]] <- 1
    target
  }
  # Hold one share once SMA(3) exists: from the data start it exists on
  # session 6, fills at 7 and ends at 1003; restarted it would first exist on
  # session 8, fill at 9 and end at 1001.
  sma_strategy <- function(ctx, params) {
    value <- ctx[["window"]][["AAA"]]
    target <- ctx$flat()
    if (!is.na(value)) target[["AAA"]] <- 1
    target
  }
  grid <- ledgr_grid_named(only = list(strategy = list()))
  final <- function(bt) {
    equity <- ledgr_results(bt, "equity")
    equity$equity[[nrow(equity)]]
  }
  finals_for <- function(strategy, tag) {
    dated <- fixture$experiment(strategy, ledgr_opening(cash = 1000, date = days[[6L]]))
    undated <- fixture$experiment(strategy, ledgr_opening(cash = 1000))
    run <- ledgr_run(dated, run_id = paste0(tag, "-run"))
    on.exit(close(run), add = TRUE)
    sweep <- ledgr_sweep(dated, grid, workers = 1L, seed = 1L)
    precomputed <- ledgr_precompute_features(dated, grid)
    testthat::expect_identical(precomputed$history_axis$calculation_start_utc, history_iso(axis[[1L]]))
    precomputed_sweep <- ledgr_sweep(dated, grid, precomputed_features = precomputed, workers = 1L, seed = 1L)
    promoted <- ledgr_promote(dated, ledgr_candidate(sweep, 1L), run_id = paste0(tag, "-promote"))
    on.exit(close(promoted), add = TRUE)
    window <- ledgr:::ledgr_experiment_window(undated, days[[6L]], days[[10L]])
    window_run <- ledgr:::ledgr_run_window(undated, window = window, run_id = paste0(tag, "-window-run"))
    on.exit(close(window_run), add = TRUE)
    window_sweep <- ledgr:::ledgr_sweep_window(undated, grid, window = window, workers = 1L, seed = 1L)
    # Training on sessions 6-8 reads the same history: both strategies buy on
    # session 6, fill at 7 and are marked at 8 (1001), the session-8 decision
    # being the window's last; restarted neither could fill (1000).
    folds <- ledgr:::ledgr_fold_list(
      list(ledgr_fold(days[[6L]], days[[8L]], days[[9L]], days[[10L]], fold_seq = 1L)),
      constructor = list(type_id = "explicit")
    )
    walk_forward <- suppressWarnings(ledgr_walk_forward(
      undated, grid, folds,
      selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L
    ))
    on.exit(lapply(walk_forward$test_runs, close), add = TRUE)
    scores <- walk_forward$scores
    c(
      run = final(run),
      sweep = sweep$final_equity[[1L]],
      precomputed_sweep = precomputed_sweep$final_equity[[1L]],
      promoted = final(promoted),
      window_run = final(window_run),
      window_sweep = window_sweep$final_equity[[1L]],
      train = scores$metric_value[scores$window == "train" & scores$metric_name == "final_equity"][[1L]]
    )
  }
  expected <- function(scored) {
    c(
      run = scored, sweep = scored, precomputed_sweep = scored, promoted = scored,
      window_run = scored, window_sweep = scored, train = 1001
    )
  }
  testthat::expect_identical(finals_for(level_strategy, "level"), expected(1002))
  testthat::expect_identical(finals_for(sma_strategy, "sma"), expected(1003))

  # Inspection at the first scoring session reads the same carried state.
  inspected <- ledgr_pulse_snapshot(
    fixture$experiment(level_strategy, ledgr_opening(cash = 1000)),
    ts_utc = axis[[6L]]
  )
  testthat::expect_identical(inspected$window[["AAA"]], 22)

  local({
    # Fixed baskets use the same single history start as declared-session
    snapshot <- feature_start_snapshot(c(rep(30, 5), 6:10))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    features <- ledgr_feature_map(
      recursive = ledgr_ind_ttr("EMA", input = "close", n = 3L),
      window = ledgr_ind_sma(3L)
    )
    # Hold one share while the recursive EMA is at most 9: restarted, the
    # strategy buys on day 8, fills at the day-9 open of 9, still holds on day 10
    # (EMA 9) and ends at 1001; carrying the day-1 state it never trades.
    strategy <- function(ctx, params) {
      recursive <- ctx[["ttr_ema_3"]][["AAA"]]
      target <- ctx$flat()
      if (!is.na(recursive) && recursive <= 9) target[["AAA"]] <- 1
      target
    }
    dated <- ledgr_experiment(
      snapshot, strategy,
      features = features,
      opening = ledgr_opening(cash = 1000, date = feature_start_iso(6L)),
      cost_model = ledgr_cost_zero()
    )
    undated <- ledgr_experiment(
      snapshot, strategy,
      features = features,
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    )
    grid <- ledgr_grid_named(only = list(strategy = list()))
    data_start_final <- 1000

    run <- ledgr_run(dated, run_id = "feature-start-run")
    on.exit(close(run), add = TRUE)
    backtest <- ledgr_test_run(
      snapshot = snapshot, strategy = strategy, universe = "AAA",
      start = feature_start_iso(6L), initial_cash = 1000,
      features = list(ledgr_ind_ttr("EMA", input = "close", n = 3L), ledgr_ind_sma(3L)),
      cost_model = ledgr_cost_zero(), run_id = "feature-start-backtest"
    )
    on.exit(close(backtest), add = TRUE)
    sweep <- ledgr_sweep(dated, grid, workers = 1L, seed = 1L)
    precomputed <- ledgr_precompute_features(dated, grid)
    precomputed_sweep <- ledgr_sweep(dated, grid, precomputed_features = precomputed, workers = 1L, seed = 1L)
    promoted <- ledgr_promote(dated, ledgr_candidate(sweep, 1L), run_id = "feature-start-promote")
    on.exit(close(promoted), add = TRUE)
    window <- ledgr:::ledgr_experiment_window(undated, feature_start_iso(6L), feature_start_iso(10L))
    window_run <- ledgr:::ledgr_run_window(undated, window = window, run_id = "feature-start-window-run")
    on.exit(close(window_run), add = TRUE)
    window_sweep <- ledgr:::ledgr_sweep_window(undated, grid, window = window, workers = 1L, seed = 1L)

    final <- function(bt) {
      equity <- ledgr_results(bt, "equity")
      equity$equity[[nrow(equity)]]
    }
    finals <- c(
      run = final(run),
      backtest = final(backtest),
      sweep = sweep$final_equity[[1L]],
      precomputed_sweep = precomputed_sweep$final_equity[[1L]],
      promoted = final(promoted),
      window_run = final(window_run),
      window_sweep = window_sweep$final_equity[[1L]]
    )
    testthat::expect_identical(finals, stats::setNames(rep(data_start_final, 7L), names(finals)))
    # The payload scores at the requested start while feature state begins at
    # the substrate's data start.
    testthat::expect_identical(precomputed$scoring_range$start, feature_start_iso(6L))

    # Training on days 6-8 restarts too: its EMA first exists on day 8, so it
    # cannot fill inside the window, exactly like a test window restarting on 9.
    folds <- ledgr:::ledgr_fold_list(
      list(ledgr_fold(feature_start_iso(6L), feature_start_iso(8L),
        feature_start_iso(9L), feature_start_iso(10L),
        fold_seq = 1L
      )),
      constructor = list(type_id = "explicit")
    )
    walk_forward <- suppressWarnings(ledgr_walk_forward(
      undated, grid, folds,
      selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L
    ))
    on.exit(lapply(walk_forward$test_runs, close), add = TRUE)
    scores <- walk_forward$scores
    train_final <- scores$metric_value[scores$window == "train" & scores$metric_name == "final_equity"][[1L]]
    testthat::expect_identical(train_final, 1000)
    testthat::expect_false("hydration_start_utc" %in% names(walk_forward$folds))
    testthat::expect_identical(final(walk_forward$test_runs[[1L]]), 1000)

    # Fixed-window witness: hold one share once SMA(3) exists. From the data
    # start it exists on day 6, fills at 7 and ends at 1003. Training on days
    # 6-8 buys at 7 and closes at 8 (1001).
    sma_strategy <- function(ctx, params) {
      value <- ctx[["sma_3"]][["AAA"]]
      target <- ctx$flat()
      if (!is.na(value)) target[["AAA"]] <- 1
      target
    }
    sma_dated <- ledgr_experiment(
      snapshot, sma_strategy,
      features = features,
      opening = ledgr_opening(cash = 1000, date = feature_start_iso(6L)),
      cost_model = ledgr_cost_zero()
    )
    sma_undated <- ledgr_experiment(
      snapshot, sma_strategy,
      features = features,
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    )
    sma_run <- ledgr_run(sma_dated, run_id = "feature-start-sma-run")
    on.exit(close(sma_run), add = TRUE)
    sma_precomputed <- ledgr_precompute_features(sma_dated, grid)
    sma_finals <- c(
      run = final(sma_run),
      sweep = ledgr_sweep(sma_dated, grid, workers = 1L, seed = 1L)$final_equity[[1L]],
      precomputed_sweep = ledgr_sweep(
        sma_dated, grid,
        precomputed_features = sma_precomputed, workers = 1L, seed = 1L
      )$final_equity[[1L]],
      window_sweep = ledgr:::ledgr_sweep_window(
        sma_undated, grid,
        window = ledgr:::ledgr_experiment_window(sma_undated, feature_start_iso(6L), feature_start_iso(10L)),
        workers = 1L, seed = 1L
      )$final_equity[[1L]]
    )
    testthat::expect_identical(sma_finals, stats::setNames(rep(1003, 4L), names(sma_finals)))
    # A payload calculated from the common data start remains valid when its
    # scoring metadata is wider than the requested sweep window.
    stale <- sma_precomputed
    stale$scoring_range$start <- feature_start_iso(1L)
    widened <- ledgr_sweep(sma_dated, grid, precomputed_features = stale, workers = 1L, seed = 1L)
    testthat::expect_identical(widened$final_equity[[1L]], 1003)
    sma_walk_forward <- suppressWarnings(ledgr_walk_forward(
      sma_undated, grid, folds,
      selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L
    ))
    on.exit(lapply(sma_walk_forward$test_runs, close), add = TRUE)
    sma_scores <- sma_walk_forward$scores
    testthat::expect_identical(
      sma_scores$metric_value[sma_scores$window == "train" & sma_scores$metric_name == "final_equity"][[1L]],
      1001
    )
  })

  local({
    bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:9)
    db_path <- tempfile(fileext = ".duckdb")
    on.exit(unlink(db_path), add = TRUE)

    snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

    strategy <- function(ctx, params) ctx$flat()
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot = snapshot,
      strategy = strategy,
      universe = "AAA",
      features = list(ledgr_ind_sma(6)),
      cost_model = ledgr_cost_zero()
    )
    grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)))

    precomputed <- ledgr_precompute_features(
      exp,
      grid,
      start = "2020-01-05",
      end = "2020-01-08"
    )

    testthat::expect_identical(precomputed$scoring_range$start, "2020-01-05T00:00:00Z")
    testthat::expect_identical(precomputed$scoring_range$end, "2020-01-08T00:00:00Z")
    # Every prepared clock computes feature state from the data start while the
    # scoring range bounds decisions only.
    testthat::expect_null(precomputed$warmup_range)
    testthat::expect_equal(nrow(precomputed$warmup), 1L)
    testthat::expect_equal(precomputed$warmup$available_bars_at_scoring_start[[1]], 5L)
    testthat::expect_false(precomputed$warmup$warmup_achievable[[1]])
  })
})

# Several durable run, backtest, sweep, promotion and walk-forward calls compare scoring boundaries.
# ledgr-test-profile: review
testthat::test_that("run, backtest, sweep, promotion and walk-forward share the scoring start", {
  ledgr_test_claim("LCL-0192", block = "LTB-0192",
    rule = "contract-execution-window-start", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "marks_from_close", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered", "wrong_origin"))
  snapshot <- scoring_boundary_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  always_long <- function(ctx, params) {
    target <- ctx$flat()
    target[["AAA"]] <- 1
    target
  }
  dated <- ledgr_experiment(
    snapshot,
    always_long,
    opening = ledgr_opening(cash = 1000, date = scoring_boundary_iso(6L)),
    cost_model = ledgr_cost_zero()
  )
  undated <- ledgr_experiment(
    snapshot,
    always_long,
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(only = list(strategy = list()))
  retain <- ledgr_sweep_retention(returns = "completed")

  # Day 6 decides, day 7 fills at open 7, day 10 closes at 10.
  expected <- data.frame(
    ts_utc = as.Date("2020-01-01") + 5:9,
    equity = c(1000, 1000, 1001, 1002, 1003)
  )
  run <- ledgr_run(dated, run_id = "scoring-boundary-run")
  on.exit(close(run), add = TRUE)
  testthat::expect_identical(scoring_boundary_equity(ledgr_results(run, "equity")), expected)

  backtest <- ledgr_test_run(
    snapshot = snapshot, strategy = always_long, universe = "AAA",
    start = scoring_boundary_iso(6L), initial_cash = 1000,
    cost_model = ledgr_cost_zero(), run_id = "scoring-boundary-backtest"
  )
  on.exit(close(backtest), add = TRUE)
  testthat::expect_identical(scoring_boundary_equity(ledgr_results(backtest, "equity")), expected)

  sweep <- ledgr_sweep(dated, grid, retain = retain, workers = 1L, seed = 1L)
  testthat::expect_identical(attr(sweep, "scoring_range")$start, scoring_boundary_iso(6L))
  testthat::expect_identical(scoring_boundary_equity(ledgr_sweep_returns(sweep)), expected)
  testthat::expect_identical(sweep$final_equity[[1L]], 1003)

  precomputed <- ledgr_precompute_features(dated, grid)
  testthat::expect_identical(precomputed$scoring_range$start, scoring_boundary_iso(6L))
  precomputed_sweep <- ledgr_sweep(
    dated, grid,
    precomputed_features = precomputed,
    retain = retain, workers = 1L, seed = 1L
  )
  testthat::expect_identical(scoring_boundary_equity(ledgr_sweep_returns(precomputed_sweep)), expected)

  promoted <- ledgr_promote(dated, ledgr_candidate(sweep, 1L), run_id = "scoring-boundary-promote")
  on.exit(close(promoted), add = TRUE)
  testthat::expect_identical(scoring_boundary_equity(ledgr_results(promoted, "equity")), expected)

  window <- ledgr:::ledgr_experiment_window(undated, scoring_boundary_iso(6L), scoring_boundary_iso(10L))
  window_sweep <- ledgr:::ledgr_sweep_window(undated, grid, window = window, retain = retain, workers = 1L, seed = 1L)
  testthat::expect_identical(scoring_boundary_equity(ledgr_sweep_returns(window_sweep)), expected)

  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(scoring_boundary_iso(6L), scoring_boundary_iso(8L),
      scoring_boundary_iso(9L), scoring_boundary_iso(10L),
      fold_seq = 1L
    )),
    constructor = list(type_id = "explicit")
  )
  walk_forward <- suppressWarnings(ledgr_walk_forward(
    undated, grid, folds,
    selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 1L
  ))
  on.exit(lapply(walk_forward$test_runs, close), add = TRUE)
  scores <- walk_forward$scores
  train_score <- function(metric) {
    scores$metric_value[scores$window == "train" & scores$metric_name == metric][[1L]]
  }
  # Training over days 6-8: fill at open 7, close 8; held on two of three pulses.
  testthat::expect_identical(train_score("final_equity"), 1001)
  testthat::expect_equal(train_score("time_in_market"), 2 / 3, tolerance = 1e-12)
  test_equity <- ledgr_results(walk_forward$test_runs[[1L]], "equity")
  testthat::expect_identical(as.Date(min(test_equity$ts_utc)), as.Date("2020-01-09"))

  local({
    snapshot <- terminal_outcome_snapshot(list(
      AAA = c(1, 2, 3, 4, 5, 6, 7, NA, 9, 10)
    ))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr_experiment(
      snapshot,
      function(ctx, params) {
        target <- ctx$hold()
        target[["AAA"]] <- if (ctx$ts_utc < "2020-01-09") 2 else 0
        target
      },
      opening = ledgr_opening(
        cash = 1000,
        date = "2020-01-06",
        positions = c(AAA = 1),
        cost_basis = c(AAA = 1)
      ),
      valuation_policy = ledgr_valuation_stale(2L),
      cost_model = ledgr_cost_zero()
    )
    run <- ledgr_run(experiment, run_id = "scoring-boundary-availability")
    on.exit(close(run), add = TRUE)
    run_equity <- scoring_boundary_equity(ledgr_results(run, "equity"))
    # Day 6 decides; the next session opens at 7, so one more share costs 7.
    # Day 8 has no bar and is valued at the stale day-7 close. Day 9 decides to
    # sell both shares at the day-10 open of 10.
    testthat::expect_identical(run_equity$ts_utc, as.Date("2020-01-01") + 5:9)
    testthat::expect_identical(run_equity$equity, c(1006, 1007, 1007, 1011, 1013))
    fills <- ledgr_results(run, "fills")
    session_open <- function(d) as.POSIXct(paste0("2020-01-", sprintf("%02d", d), " 09:30:00"), tz = "UTC")
    testthat::expect_identical(as.numeric(fills$price), c(7, 10))
    testthat::expect_identical(as.numeric(fills$ts_utc), as.numeric(session_open(c(7L, 10L))))

    sweep <- ledgr_sweep(
      experiment,
      ledgr_grid_named(only = list(strategy = list())),
      retain = ledgr_sweep_retention(returns = "completed", trades = "closed"),
      workers = 1L,
      seed = 1L
    )
    testthat::expect_identical(sweep$status[[1L]], "DONE")
    testthat::expect_identical(scoring_boundary_equity(ledgr_sweep_returns(sweep)), run_equity)
    # The execution-opportunity vector times the fill: the closed trade must
    # carry the run's day-10 session-open timestamp, not a neighbouring session.
    trades <- ledgr_sweep_trades(sweep)
    testthat::expect_identical(as.numeric(trades$close_ts_utc), as.numeric(session_open(10L)))
    testthat::expect_identical(as.numeric(trades$realized_pnl), 12)
  })

  local({
    snapshot <- scoring_boundary_snapshot()
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    always_long <- function(ctx, params) {
      target <- ctx$flat()
      target[["AAA"]] <- 1
      target
    }
    dated <- function(date) {
      ledgr_experiment(
        snapshot,
        always_long,
        opening = ledgr_opening(cash = 1000, date = date),
        cost_model = ledgr_cost_zero()
      )
    }
    grid <- ledgr_grid_named(only = list(strategy = list()))
    retain <- ledgr_sweep_retention(returns = "completed")

    # An opening date before the snapshot starts at the first bar in both paths:
    # day 1 decides, day 2 fills at 2, day 10 closes at 10.
    early <- dated("2019-12-31")
    run <- ledgr_run(early, run_id = "scoring-boundary-early")
    on.exit(close(run), add = TRUE)
    sweep <- ledgr_sweep(early, grid, retain = retain, workers = 1L, seed = 1L)
    testthat::expect_identical(sweep$final_equity[[1L]], 1008)
    testthat::expect_identical(
      scoring_boundary_equity(ledgr_sweep_returns(sweep)),
      scoring_boundary_equity(ledgr_results(run, "equity"))
    )
    testthat::expect_identical(
      ledgr_precompute_features(early, grid)$scoring_range$start,
      scoring_boundary_iso(1L)
    )

    # One scoring pulse cannot fill at a next bar: both paths refuse.
    last <- dated(scoring_boundary_iso(10L))
    testthat::expect_error(ledgr_run(last, run_id = "scoring-boundary-last"),
      class = "ledgr_run_window_too_short"
    )
    testthat::expect_error(ledgr_sweep(last, grid, workers = 1L, seed = 1L),
      class = "ledgr_run_window_too_short"
    )

    # A start between bars scores from the next bar, in memory and after reopen.
    between <- ledgr_sweep(dated("2020-01-06T12:00:00Z"), grid, retain = retain, workers = 1L, seed = 1L)
    scored <- list(start = scoring_boundary_iso(7L), end = scoring_boundary_iso(10L))
    testthat::expect_identical(attr(between, "scoring_range"), scored)
    ledgr_sweep_save(between, snapshot, sweep_id = "scoring-boundary-between")
    reopened <- ledgr_sweep_open(snapshot, "scoring-boundary-between")
    testthat::expect_identical(attr(reopened, "scoring_range"), scored)
  })

  local({
    bars <- utils::head(scoring_window_test_bars(), 6L)
    window_rows <- bars[bars$ts_utc >= as.POSIXct("2020-01-02", tz = "UTC") &
      bars$ts_utc <= as.POSIXct("2020-01-06", tz = "UTC"), , drop = FALSE]

    snapshot_full <- ledgr_snapshot_from_df(bars)
    snapshot_slice <- ledgr_snapshot_from_df(window_rows)
    on.exit(ledgr_snapshot_close(snapshot_full), add = TRUE)
    on.exit(ledgr_snapshot_close(snapshot_slice), add = TRUE)

    exp_full <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot_full, scoring_window_strategy, cost_model = ledgr_cost_zero())
    exp_slice <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot_slice, scoring_window_strategy, cost_model = ledgr_cost_zero())
    window <- ledgr:::ledgr_experiment_window(exp_full, "2020-01-02", "2020-01-06")
    params <- list(qty = 1, threshold = 103)

    run_window <- ledgr:::ledgr_run_window(exp_full, params = params, window = window, run_id = "wf-window-run", seed = 11L)
    run_direct <- ledgr_run(exp_slice, params = params, run_id = "wf-direct-run", seed = 11L)
    on.exit(close(run_window), add = TRUE)
    on.exit(close(run_direct), add = TRUE)

    testthat::expect_equal(
      scoring_window_norm_table(ledgr_results(run_window, "fills")),
      scoring_window_norm_table(ledgr_results(run_direct, "fills")),
      tolerance = 1e-10
    )
    testthat::expect_equal(
      scoring_window_norm_table(ledgr_results(run_window, "equity")),
      scoring_window_norm_table(ledgr_results(run_direct, "equity")),
      tolerance = 1e-10
    )
    testthat::expect_equal(
      ledgr_compute_metrics(run_window),
      ledgr_compute_metrics(run_direct),
      tolerance = 1e-10
    )

    grid <- ledgr_grid_named(
      low = list(strategy = list(qty = 1, threshold = 102)),
      high = list(strategy = list(qty = 2, threshold = 105))
    )
    sweep_window <- ledgr:::ledgr_sweep_window(exp_full, grid, window = window, seed = 22L)
    sweep_direct <- ledgr_sweep(exp_slice, grid, seed = 22L)
    metric_cols <- c("candidate_id", "status", "final_equity", "total_return", "n_trades")
    testthat::expect_equal(
      scoring_window_sweep_cols(sweep_window, metric_cols),
      scoring_window_sweep_cols(sweep_direct, metric_cols),
      tolerance = 1e-10
    )
    testthat::expect_identical(attr(sweep_window, "scoring_range")$start, "2020-01-02T00:00:00Z")
    testthat::expect_identical(attr(sweep_window, "scoring_range")$end, "2020-01-06T00:00:00Z")
  })

  local({
    bars <- utils::head(scoring_window_test_bars(), 4L)
    snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, scoring_window_final_bar_strategy, cost_model = ledgr_cost_zero())
    window <- ledgr:::ledgr_experiment_window(exp, "2020-01-02", "2020-01-04")

    run <- ledgr:::ledgr_run_window(
      exp,
      params = list(qty = 1, entry_ts = "2020-01-04T00:00:00Z"),
      window = window,
      run_id = "wf-final-bar-no-fill",
      seed = 33L
    )
    on.exit(close(run), add = TRUE)
    testthat::expect_identical(ledgr_compute_metrics(run)$n_trades, 0L)
    testthat::expect_equal(nrow(ledgr_results(run, "fills")), 0)
    testthat::expect_true("final_pulse_no_execution" %in%
      ledgr_results(run, "diagnostics")$reason_code)
  })
})

testthat::test_that("a distinct execution start refuses before execution", {
  ledgr_test_claim("LCL-0194", block = "LTB-0194",
    rule = "contract-execution-window-start", kind = "negative")
  snapshot <- scoring_boundary_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$flat(),
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  )
  testthat::expect_error(
    ledgr:::ledgr_experiment_window(
      experiment, scoring_boundary_iso(6L), scoring_boundary_iso(10L),
      execution_start_utc = scoring_boundary_iso(7L)
    ),
    paste(
      "`execution_start_utc` (2020-01-07T00:00:00Z) differs from the scoring start",
      "(2020-01-06T00:00:00Z). Execution starts at the scoring start; omit",
      "`execution_start_utc` or set it equal to `start_utc`."
    ),
    class = "ledgr_unsupported_execution_start",
    fixed = TRUE
  )
  same <- ledgr:::ledgr_experiment_window(
    experiment, scoring_boundary_iso(6L), scoring_boundary_iso(10L),
    execution_start_utc = scoring_boundary_iso(6L)
  )
  testthat::expect_identical(same$execution_start_utc, same$scoring_start_utc)
})
