# Standard metrics, calendars and recoverable metric policy
# contracts.md#contract-result-standard-metrics
#
# Reference: hand arithmetic over public tables, scalar policy and external numerical checks. Invariant:
# context labels and ephemeral overrides preserve identity. Negative: invalid policy refuses.
#
# Not tested here: validation diagnostics (test-result-validation-diagnostics.R); fills and lots
# (test-fold-accounting.R).

ledgr_metric_oracle_rf_period_return <- function(risk_free_rate, bars_per_year) {
  if (!is.numeric(risk_free_rate) || length(risk_free_rate) != 1L ||
    !is.finite(risk_free_rate) || risk_free_rate <= -1) {
    return(NA_real_)
  }
  if (!is.numeric(bars_per_year) || length(bars_per_year) != 1L ||
    !is.finite(bars_per_year) || bars_per_year <= 0) {
    return(NA_real_)
  }
  (1 + risk_free_rate)^(1 / bars_per_year) - 1
}

ledgr_metric_oracle_sharpe <- function(period_returns, bars_per_year, risk_free_rate = 0) {
  period_returns <- as.numeric(period_returns)
  if (length(period_returns) < 2L || any(!is.finite(period_returns))) {
    return(NA_real_)
  }
  rf_period_return <- ledgr_metric_oracle_rf_period_return(risk_free_rate, bars_per_year)
  if (!is.finite(rf_period_return)) return(NA_real_)
  excess_returns <- period_returns - rf_period_return
  sd_excess <- stats::sd(excess_returns)
  if (!is.finite(sd_excess) || sd_excess <= .Machine$double.eps) {
    return(NA_real_)
  }
  mean(excess_returns) / sd_excess * sqrt(bars_per_year)
}

ledgr_metric_oracle <- function(bt, bars_per_year = 252, risk_free_rate = 0) {
  equity <- tibble::as_tibble(ledgr_results(bt, what = "equity"))
  trades <- tibble::as_tibble(ledgr_results(bt, what = "trades"))

  eq <- as.numeric(equity$equity)
  pos_value <- as.numeric(equity$positions_value)
  initial_equity <- if (length(eq) > 0L) eq[[1]] else NA_real_
  final_equity <- if (length(eq) > 0L) eq[[length(eq)]] else NA_real_
  total_return <- if (length(eq) > 0L && is.finite(initial_equity) && initial_equity != 0 && is.finite(final_equity)) {
    final_equity / initial_equity - 1
  } else {
    NA_real_
  }

  annualized_return <- NA_real_
  if (length(eq) >= 2L && is.finite(total_return) && is.finite(bars_per_year) && bars_per_year > 0) {
    years <- (length(eq) - 1L) / bars_per_year
    if (years > 0) {
      annualized_return <- (1 + total_return)^(1 / years) - 1
    }
  }

  period_returns <- numeric()
  if (length(eq) > 1L) {
    prev <- eq[-length(eq)]
    cur <- eq[-1L]
    period_returns <- rep(NA_real_, length(cur))
    ok <- is.finite(prev) & is.finite(cur) & prev != 0
    period_returns[ok] <- cur[ok] / prev[ok] - 1
  }

  running_max <- cummax(eq)
  drawdown <- eq / running_max - 1
  max_drawdown <- if (length(drawdown) > 0L) suppressWarnings(min(drawdown, na.rm = TRUE)) else NA_real_
  if (is.infinite(max_drawdown)) max_drawdown <- NA_real_

  n_trades <- nrow(trades)
  realized <- as.numeric(trades$realized_pnl)

  list(
    total_return = total_return,
    annualized_return = annualized_return,
    volatility = if (length(period_returns) > 1L && all(is.finite(period_returns))) {
      sd_returns <- stats::sd(period_returns)
      if (is.finite(sd_returns)) sd_returns * sqrt(bars_per_year) else NA_real_
    } else {
      NA_real_
    },
    sharpe_ratio = ledgr_metric_oracle_sharpe(period_returns, bars_per_year, risk_free_rate = risk_free_rate),
    max_drawdown = max_drawdown,
    n_trades = as.integer(n_trades),
    win_rate = if (n_trades > 0L) sum(realized > 0, na.rm = TRUE) / n_trades else NA_real_,
    avg_trade = if (n_trades > 0L) mean(realized, na.rm = TRUE) else NA_real_,
    time_in_market = if (length(pos_value) > 0L) mean(abs(pos_value) > 1e-6) else NA_real_
  )
}

ledgr_expect_metric_list_equal <- function(actual, expected) {
  for (name in names(expected)) {
    if (is.na(expected[[name]])) {
      testthat::expect_true(is.na(actual[[name]]), info = name)
    } else if (identical(name, "n_trades")) {
      testthat::expect_identical(as.integer(actual[[name]]), expected[[name]], info = name)
    } else {
      testthat::expect_equal(actual[[name]], expected[[name]], tolerance = 1e-10, info = name)
    }
  }
}

ledgr_metric_bars <- function(prices, instrument_id = "AAA", start = "2020-01-01") {
  ts <- as.POSIXct(start, tz = "UTC") + 86400 * (seq_along(prices) - 1L)
  data.frame(
    ts_utc = ts,
    instrument_id = instrument_id,
    open = prices,
    high = prices,
    low = prices,
    close = prices,
    volume = 1,
    stringsAsFactors = FALSE
  )
}

ledgr_metric_fixture <- function(name) {
  switch(
    name,
    flat = list(
      bars = ledgr_metric_bars(c(100, 101, 102, 103, 104)),
      strategy = function(ctx, params) ctx$flat(),
      initial_cash = 1000
    ),
    open_only = list(
      bars = ledgr_metric_bars(c(100, 101, 105, 110, 108)),
      strategy = function(ctx, params) {
        targets <- ctx$flat()
        targets["AAA"] <- 2
        targets
      },
      initial_cash = 1000
    ),
    profit_roundtrip = list(
      bars = ledgr_metric_bars(c(100, 101, 105, 106, 106)),
      strategy = function(ctx, params) {
        targets <- ctx$flat()
        if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2020-01-01")) targets["AAA"] <- 1
        targets
      },
      initial_cash = 1000
    ),
    loss_roundtrip = list(
      bars = ledgr_metric_bars(c(100, 105, 101, 101, 101)),
      strategy = function(ctx, params) {
        targets <- ctx$flat()
        if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2020-01-01")) targets["AAA"] <- 1
        targets
      },
      initial_cash = 1000
    ),
    multi_instrument = {
      bars <- rbind(
        ledgr_metric_bars(c(100, 101, 103, 103, 103), "AAA"),
        ledgr_metric_bars(c(50, 52, 49, 49, 49), "BBB")
      )
      list(
        bars = bars,
        strategy = function(ctx, params) {
          targets <- ctx$flat()
          if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2020-01-01")) {
            targets["AAA"] <- 1
            targets["BBB"] <- 2
          }
          targets
        },
        initial_cash = 1000
      )
    },
    final_bar_no_fill = list(
      bars = ledgr_metric_bars(c(100, 101, 102, 103, 104)),
      strategy = function(ctx, params) {
        targets <- ctx$flat()
        if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2020-01-05")) targets["AAA"] <- 1
        targets
      },
      initial_cash = 1000,
      expect_warning = TRUE
    ),
    helper_flooring = list(
      bars = ledgr_metric_bars(c(100, 101, 101, 101, 101)),
      strategy = function(ctx, params) {
        weights <- ledgr_weights(c(AAA = 1))
        ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.255)
      },
      initial_cash = 1000
    ),
    stop(sprintf("Unknown metric fixture: %s", name), call. = FALSE)
  )
}

ledgr_run_metric_fixture <- function(name) {
  fixture <- ledgr_metric_fixture(name)
  db_path <- tempfile(fileext = ".duckdb")
  bt_expr <- quote(ledgr_test_run(
    data = fixture$bars,
    strategy = fixture$strategy,
    initial_cash = fixture$initial_cash,
    db_path = db_path,
    run_id = paste0("metric-", name),
  cost_model = ledgr_cost_zero()
  ))
  bt <- eval(bt_expr)
  if (isTRUE(fixture$expect_warning)) {
    testthat::expect_true("final_pulse_no_execution" %in%
      ledgr_results(bt, "diagnostics")$reason_code)
  }
  list(bt = bt, db_path = db_path)
}

ledgr_metric_context_table_bars <- function() {
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = "AAA",
    open = c(100, 101, 103, 102),
    high = c(100, 101, 103, 102),
    low = c(100, 101, 103, 102),
    close = c(100, 101, 103, 102),
    volume = 1,
    stringsAsFactors = FALSE
  )
}

ledgr_test_old_equity_stats <- function(equity, run_ids) {
  stats <- lapply(run_ids, function(id) {
    rows <- equity[as.character(equity$run_id) == id, , drop = FALSE]
    if (nrow(rows) == 0L) {
      return(data.frame(
        run_id = id,
        first_equity = NA_real_,
        final_equity = NA_real_,
        max_drawdown = NA_real_
      ))
    }
    eq <- as.numeric(rows$equity)
    running_max <- cummax(eq)
    drawdown <- ifelse(
      is.na(running_max) | running_max == 0,
      NA_real_,
      eq / running_max - 1
    )
    data.frame(
      run_id = id,
      first_equity = eq[[1L]],
      final_equity = eq[[length(eq)]],
      max_drawdown = suppressWarnings(min(drawdown, na.rm = TRUE))
    )
  })
  stats <- do.call(rbind, stats)
  stats$max_drawdown[is.infinite(stats$max_drawdown)] <- NA_real_
  stats
}

metric_body_occurrences <- function(fun, token) {
  text <- paste(deparse(body(fun)), collapse = "\n")
  hits <- gregexpr(token, text, fixed = TRUE)[[1L]]
  if (hits[[1L]] == -1L) 0L else length(hits)
}

# Several durable runs compare metric-context recovery and execution identity.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_run stores recoverable metric context outside execution identity", {
  ledgr_test_claim("LCL-1607", block = "LTB-1607",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2)
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  context <- ledgr_metric_us_equity(
    risk_free_rate = ledgr_risk_free_rate(0.04, label = "policy label", source = "manual", as_of = "2026-05-24")
  )
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    metric_context = context,
    cost_model = ledgr_cost_zero()
  )

  bt <- ledgr_run(exp, params = list(), run_id = "metric-context-run")
  on.exit(close(bt), add = TRUE)

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  row <- DBI::dbGetQuery(
    opened$con,
    "
    SELECT config_json, config_hash, metric_context_json, metric_context_hash,
           metric_context_version
    FROM runs
    WHERE run_id = 'metric-context-run'
    "
  )
  testthat::expect_identical(nrow(row), 1L)
  testthat::expect_false(grepl("metric_context", row$config_json[[1]], fixed = TRUE))
  testthat::expect_identical(row$metric_context_hash[[1]], ledgr_metric_context_hash(context))
  testthat::expect_identical(as.integer(row$metric_context_version[[1]]), 1L)
  testthat::expect_match(row$metric_context_json[[1]], "policy label", fixed = TRUE)

  recovered <- ledgr_metric_context(bt)
  testthat::expect_s3_class(recovered, "ledgr_metric_context")
  testthat::expect_identical(recovered$risk_free_rate$label, "policy label")
  testthat::expect_identical(recovered$risk_free_rate$as_of, as.Date("2026-05-24"))
  testthat::expect_identical(ledgr_metric_context_hash(recovered), ledgr_metric_context_hash(context))

  exp_zero <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    metric_context = ledgr_metric_context(risk_free_rate = 0),
    cost_model = ledgr_cost_zero()
  )
  exp_rf <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    metric_context = ledgr_metric_context(risk_free_rate = 0.05),
    cost_model = ledgr_cost_zero()
  )

  build_config <- function(exp) {
    ledgr_config(
      snapshot = exp$snapshot,
      universe = exp$universe,
      strategy = exp$strategy,
      strategy_params = list(),
      backtest = ledgr_backtest_config(
        start = exp$snapshot$metadata$start_date,
        end = exp$snapshot$metadata$end_date,
        initial_cash = exp$opening$cash
      ),
      features = ledgr_experiment_materialize_features(exp, list()),
      timing_model = exp$timing_model,
      cost_model_hash = exp$cost_model_hash,
      cost_plan_json = exp$cost_plan_json,
      db_path = exp$snapshot$db_path,
      opening = exp$opening,
      seed = 123L
    )
  }

  cfg_zero <- build_config(exp_zero)
  cfg_rf <- build_config(exp_rf)
  testthat::expect_identical(ledgr:::config_hash(cfg_zero), ledgr:::config_hash(cfg_rf))
  testthat::expect_false("metric_context" %in% names(cfg_zero))

  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 1000),
    metric_context = ledgr_metric_crypto(risk_free_rate = 0.03),
    cost_model = ledgr_cost_zero()
  )
  shorthand <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 1000),
    risk_free_rate = 0.03,
    cost_model = ledgr_cost_zero()
  )

  testthat::expect_s3_class(ledgr_metric_context(exp), "ledgr_metric_context")
  testthat::expect_identical(exp$metric_context$calendar$source, "crypto")
  testthat::expect_equal(shorthand$metric_context$risk_free_rate$annual_rate, 0.03)
  testthat::expect_error(
    ledgr_experiment(
      snapshot = snapshot,
      strategy = strategy,
      opening = ledgr_opening(cash = 1000),
      metric_context = ledgr_metric_context(),
      risk_free_rate = 0,
      cost_model = ledgr_cost_zero()
    ),
    class = "ledgr_invalid_experiment"
  )
})

# Several durable runs compare table contexts and explicit metric overrides.
# ledgr-test-profile: heavy_protocol
testthat::test_that("comparison tables carry exactly one metric context", {
  ledgr_test_claim("LCL-1608", block = "LTB-1608",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_metric_context_table_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    universe = "AAA",
    opening = ledgr_opening(cash = 1000),
    metric_context = ledgr_metric_context(risk_free_rate = 0.04),
    cost_model = ledgr_cost_zero()
  )
  bt_a <- ledgr_run(exp, params = list(qty = 1), run_id = "compare-context-a")
  on.exit(close(bt_a), add = TRUE)
  bt_b <- ledgr_run(exp, params = list(qty = 2), run_id = "compare-context-b")
  on.exit(close(bt_b), add = TRUE)

  default_cmp <- ledgr_run_compare(snapshot, run_ids = c("compare-context-a", "compare-context-b"))
  explicit_cmp <- ledgr_run_compare(
    snapshot,
    run_ids = c("compare-context-a", "compare-context-b"),
    metric_context = ledgr_metric_context(exp)
  )

  testthat::expect_s3_class(default_cmp, "ledgr_comparison")
  testthat::expect_equal(ledgr_metric_context(default_cmp)$risk_free_rate$annual_rate, 0)
  testthat::expect_equal(ledgr_metric_context(explicit_cmp)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_false(isTRUE(all.equal(
    default_cmp$sharpe_ratio,
    explicit_cmp$sharpe_ratio,
    tolerance = 1e-12
  )))

  con <- get_connection(snapshot)
  DBI::dbExecute(
    con,
    "
    UPDATE equity_curve AS e
    SET ts_utc = shifted.new_ts
    FROM (
      SELECT
        run_id,
        ts_utc AS old_ts,
        CAST('2020-01-01 00:00:00' AS TIMESTAMP) +
          (row_number() OVER (ORDER BY ts_utc) - 1) * INTERVAL 1 HOUR AS new_ts
      FROM equity_curve
      WHERE run_id = 'compare-context-b'
    ) shifted
    WHERE e.run_id = shifted.run_id
      AND e.ts_utc = shifted.old_ts
    "
  )

  testthat::expect_warning(
    hourly_cmp <- ledgr_run_compare(snapshot, run_ids = "compare-context-b"),
    class = "ledgr_metric_context_cadence_mismatch"
  )
  testthat::expect_equal(nrow(hourly_cmp), 1L)

  testthat::expect_error(
    ledgr_run_compare(snapshot, run_ids = c("compare-context-a", "compare-context-b")),
    "mixed observed bar cadences",
    class = "ledgr_mixed_metric_cadence"
  )
})

# Durable sweeps and promotion runs compare source and destination metric contexts.
# ledgr-test-profile: heavy_protocol
testthat::test_that("sweep and promotion disclose source sweep metric context separately", {
  ledgr_test_claim("LCL-1609", block = "LTB-1609",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("drop_hold"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_metric_context_table_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  sweep_exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    universe = "AAA",
    opening = ledgr_opening(cash = 1000),
    metric_context = ledgr_metric_context(
      risk_free_rate = ledgr_risk_free_rate(0.04, label = "source sweep")
    ),
    cost_model = ledgr_cost_zero()
  )
  run_exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    universe = "AAA",
    opening = ledgr_opening(cash = 1000),
    metric_context = ledgr_metric_context(
      risk_free_rate = ledgr_risk_free_rate(0.01, label = "committed run")
    ),
    cost_model = ledgr_cost_zero()
  )

  results <- ledgr_sweep(sweep_exp, ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2))), seed = 123L)
  testthat::expect_s3_class(results, "ledgr_sweep_results")
  testthat::expect_equal(ledgr_metric_context(results)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_identical(attr(results, "metric_context_hash"), ledgr_metric_context_hash(ledgr_metric_context(results)))

  selection <- results[c(2, 1), ]
  candidate <- ledgr_candidate(selection, 1)
  testthat::expect_equal(candidate$sweep_meta$metric_context$risk_free_rate$annual_rate, 0.04)

  promoted <- ledgr_promote(run_exp, candidate, run_id = "promoted-metric-context")
  on.exit(close(promoted), add = TRUE)
  promotion_context <- ledgr_promotion_context(promoted)

  testthat::expect_s3_class(promotion_context, "ledgr_promotion_context")
  testthat::expect_equal(ledgr_metric_context(promoted)$risk_free_rate$annual_rate, 0.01)
  testthat::expect_equal(ledgr_metric_context(promotion_context)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_identical(promotion_context$source_sweep$metric_context$risk_free_rate$label, "source sweep")
})

testthat::test_that("calendar constructors validate annualization policy", {
  ledgr_test_claim("LCL-1610", block = "LTB-1610",
    rule = "contract-result-standard-metrics", kind = "reference")
  daily <- ledgr_calendar_us_equity()
  testthat::expect_s3_class(daily, "ledgr_calendar")
  testthat::expect_identical(daily$source, "us_equity")
  testthat::expect_equal(daily$trading_days_per_year, 252)
  testthat::expect_equal(daily$bars_per_day, 1)
  testthat::expect_equal(daily$bars_per_year, 252)

  minute <- ledgr_calendar_us_equity(bars_per_day = 390L)
  testthat::expect_equal(minute$bars_per_year, 252 * 390)
  testthat::expect_match(
    paste(capture.output(print(minute)), collapse = "\n"),
    "Bars/year:\\s+98,280"
  )

  crypto <- ledgr_calendar_crypto()
  testthat::expect_identical(crypto$source, "crypto")
  testthat::expect_equal(crypto$bars_per_year, 365)

  custom <- ledgr_calendar(260, bars_per_day = 2, label = "custom half-day", source = "manual")
  testthat::expect_equal(custom$bars_per_year, 520)
  testthat::expect_match(paste(capture.output(print(custom)), collapse = "\n"), "custom half-day", fixed = TRUE)

  testthat::expect_error(ledgr_calendar(0), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_calendar_us_equity(bars_per_day = NA_real_), class = "ledgr_invalid_args")
})

testthat::test_that("calendar mismatch warning explains intraday fix", {
  ledgr_test_claim("LCL-1611", block = "LTB-1611",
    rule = "contract-result-standard-metrics", kind = "reference")
  hourly <- as.POSIXct("2020-01-02 09:00:00", tz = "UTC") + 3600 * 0:5
  daily <- as.POSIXct("2020-01-02", tz = "UTC") + 86400 * 0:5
  captured <- NULL
  withCallingHandlers(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = hourly,
      context = "run"
    ),
    ledgr_metric_context_cadence_mismatch = function(w) {
      captured <<- w
      invokeRestart("muffleWarning")
    }
  )
  testthat::expect_s3_class(captured, "ledgr_metric_context_cadence_mismatch")
  testthat::expect_identical(captured$context, "run")
  testthat::expect_equal(captured$calendar_bars_per_year, 252)
  testthat::expect_equal(captured$observed_median_seconds, 3600)
  testthat::expect_match(
    conditionMessage(captured),
    "ledgr_calendar_us_equity\\(bars_per_day = \\.\\.\\.\\)"
  )

  testthat::expect_no_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(bars_per_day = 390L),
      observed_ts_utc = hourly,
      context = "run"
    )
  )
  testthat::expect_no_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = daily,
      context = "run"
    )
  )
  testthat::expect_no_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = hourly[[1]],
      context = "run"
    )
  )
  testthat::expect_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = as.numeric(hourly),
      context = "run"
    ),
    class = "ledgr_metric_context_cadence_mismatch"
  )
  testthat::expect_no_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = list(not = "timestamps"),
      context = "run"
    )
  )
  threshold_seconds <- 86400 / 1.2
  testthat::expect_no_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = hourly[[1]] + threshold_seconds * 0:2,
      context = "run"
    )
  )
  testthat::expect_warning(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = hourly[[1]] + (threshold_seconds - 1) * 0:2,
      context = "run"
    ),
    class = "ledgr_metric_context_cadence_mismatch"
  )
  testthat::expect_error(
    ledgr:::ledgr_calendar_warn_if_inconsistent(
      ledgr_calendar_us_equity(),
      observed_ts_utc = hourly,
      context = ""
    ),
    class = "ledgr_invalid_args"
  )
})

testthat::test_that("risk-free-rate objects normalize manual scalar provenance", {
  ledgr_test_claim("LCL-1612", block = "LTB-1612",
    rule = "contract-result-standard-metrics", kind = "reference")
  rf <- ledgr_risk_free_rate(0.04, label = "T-bill", source = "manual", as_of = "2026-05-24")
  testthat::expect_s3_class(rf, "ledgr_risk_free_rate")
  testthat::expect_equal(rf$annual_rate, 0.04)
  testthat::expect_identical(rf$label, "T-bill")
  testthat::expect_identical(rf$source, "manual")
  testthat::expect_identical(rf$as_of, as.Date("2026-05-24"))
  testthat::expect_match(paste(capture.output(print(rf)), collapse = "\n"), "4.0000%")

  testthat::expect_error(ledgr_risk_free_rate(-1), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_risk_free_rate(Inf), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_risk_free_rate(0, as_of = "not-a-date"), class = "ledgr_invalid_args")
})

testthat::test_that("metric contexts validate reserved fields and templates", {
  ledgr_test_claim("LCL-1613", block = "LTB-1613",
    rule = "contract-result-standard-metrics", kind = "reference")
  ctx <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.02, source = "manual"),
    calendar = ledgr_calendar_us_equity()
  )
  testthat::expect_s3_class(ctx, "ledgr_metric_context")
  testthat::expect_identical(ctx$metric_context_version, 1L)
  testthat::expect_equal(ctx$risk_free_rate$annual_rate, 0.02)
  testthat::expect_equal(ctx$calendar$bars_per_year, 252)
  testthat::expect_null(ctx$benchmark)
  testthat::expect_null(ctx$market_factor)
  testthat::expect_null(ctx$mar)

  us <- ledgr_metric_us_equity(risk_free_rate = 0.03)
  testthat::expect_equal(us$risk_free_rate$annual_rate, 0.03)
  testthat::expect_identical(us$calendar$source, "us_equity")

  crypto <- ledgr_metric_crypto(risk_free_rate = 0.01)
  testthat::expect_identical(crypto$calendar$source, "crypto")
  testthat::expect_equal(crypto$calendar$bars_per_year, 365)

  testthat::expect_error(
    ledgr_metric_context(benchmark = list(provider = "not-yet")),
    "`benchmark` is reserved",
    class = "ledgr_invalid_args"
  )
  testthat::expect_error(
    ledgr_metric_context(calendar = list(bars_per_year = 252)),
    class = "ledgr_invalid_args"
  )

  default <- ledgr_metric_context_resolve(NULL)
  testthat::expect_s3_class(default, "ledgr_metric_context")
  testthat::expect_equal(default$risk_free_rate$annual_rate, 0)
  testthat::expect_identical(default$calendar$source, "us_equity")
  testthat::expect_identical(ledgr_metric_context(NULL), default)

  scalar <- ledgr_metric_context_resolve(0.05)
  testthat::expect_equal(scalar$risk_free_rate$annual_rate, 0.05)
  testthat::expect_equal(ledgr_metric_context(0.06)$risk_free_rate$annual_rate, 0.06)

  direct <- ledgr_metric_context(risk_free_rate = 0.01)
  testthat::expect_identical(ledgr_metric_context(direct), direct)

  testthat::expect_error(ledgr_metric_context_resolve("bad"), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_metric_context(structure(list(), class = "not_ledgr")), class = "ledgr_missing_metric_context")
})

testthat::test_that("metric context hashes are canonical and omit NULL reserved fields", {
  ledgr_test_claim("LCL-1614", block = "LTB-1614",
    rule = "contract-result-standard-metrics", kind = "invariant")
  ctx <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.04, source = "manual", as_of = "2026-05-24"),
    calendar = ledgr_calendar_us_equity()
  )
  hash <- ledgr_metric_context_hash(ctx)
  testthat::expect_type(hash, "character")
  testthat::expect_match(hash, "^[0-9a-f]{64}$")

  reordered <- ctx[c("mar", "market_factor", "benchmark", "calendar", "risk_free_rate", "metric_context_version")]
  class(reordered) <- class(ctx)
  testthat::expect_identical(ledgr_metric_context_hash(reordered), hash)

  default_payload <- ledgr:::ledgr_metric_context_payload(ledgr_metric_context())
  testthat::expect_false("benchmark" %in% names(default_payload))
  testthat::expect_false("market_factor" %in% names(default_payload))
  testthat::expect_false("mar" %in% names(default_payload))

  changed_rate <- ledgr_metric_context(risk_free_rate = 0.041)
  changed_calendar <- ledgr_metric_context(calendar = ledgr_calendar_us_equity(bars_per_day = 390L))
  testthat::expect_false(identical(ledgr_metric_context_hash(changed_rate), ledgr_metric_context_hash(ledgr_metric_context())))
  testthat::expect_false(identical(ledgr_metric_context_hash(changed_calendar), ledgr_metric_context_hash(ledgr_metric_context())))

  renamed <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.04, label = "renamed rf", source = "manual", as_of = "2026-05-24"),
    calendar = ledgr_calendar(252, label = "renamed calendar", source = "us_equity")
  )
  testthat::expect_identical(ledgr_metric_context_hash(renamed), hash)

  changed_source <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.04, source = "alternate", as_of = "2026-05-24"),
    calendar = ledgr_calendar_us_equity()
  )
  testthat::expect_false(identical(ledgr_metric_context_hash(changed_source), hash))
})

# Several durable runs compare cadence warnings and context-neutral identity.
# ledgr-test-profile: heavy_protocol
testthat::test_that("single-run cadence warning is honesty-only and identity-neutral", {
  ledgr_test_claim("LCL-1615", block = "LTB-1615",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  timestamps <- as.POSIXct("2020-01-02 09:00:00", tz = "UTC") + 3600 * 0:2
  bars <- data.frame(
    ts_utc = timestamps,
    instrument_id = "AAA",
    open = 100 + seq_along(timestamps),
    high = 101 + seq_along(timestamps),
    low = 99 + seq_along(timestamps),
    close = 100 + seq_along(timestamps),
    volume = 1000,
    stringsAsFactors = FALSE
  )
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    metric_context = ledgr_metric_us_equity(),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "intraday-metric-context-warning")
  on.exit(close(bt), add = TRUE)

  context_hash_before <- ledgr_metric_context_hash(ledgr_metric_context(bt))
  testthat::expect_warning(
    warned <- ledgr_compute_metrics(bt),
    class = "ledgr_metric_context_cadence_mismatch"
  )
  quiet_same_context <- suppressWarnings(ledgr_compute_metrics(bt))
  testthat::expect_identical(warned, quiet_same_context)
  testthat::expect_identical(
    ledgr_metric_context_hash(ledgr_metric_context(bt)),
    context_hash_before
  )
  testthat::expect_no_warning(
    ledgr_compute_metrics(
      bt,
      metric_context = ledgr_metric_us_equity(bars_per_day = 390L)
    )
  )
})

# Several durable runs compare stored risk-free policy and ephemeral overrides.
# ledgr-test-profile: heavy_protocol
testthat::test_that("single-run metrics use stored context by default and support ephemeral overrides", {
  ledgr_test_claim("LCL-1616", block = "LTB-1616",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = "AAA",
    open = c(100, 101, 103, 102),
    high = c(100, 101, 103, 102),
    low = c(100, 101, 103, 102),
    close = c(100, 101, 103, 102),
    volume = 1,
    stringsAsFactors = FALSE
  )
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- 1
    targets
  }
  stored_context <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.04, label = "stored policy")
  )
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    universe = "AAA",
    opening = ledgr_opening(cash = 1000),
    metric_context = stored_context,
  cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "metric-context-run")
  on.exit(close(bt), add = TRUE)

  stored_metrics <- ledgr_compute_metrics(bt)
  zero_metrics <- ledgr_compute_metrics(bt, risk_free_rate = 0)
  explicit_metrics <- ledgr_compute_metrics(
    bt,
    metric_context = ledgr_metric_context(risk_free_rate = 0.02)
  )

  testthat::expect_s3_class(stored_metrics, "ledgr_metrics")
  testthat::expect_equal(ledgr_metric_context(stored_metrics)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_equal(ledgr_metric_context(zero_metrics)$risk_free_rate$annual_rate, 0)
  testthat::expect_equal(ledgr_metric_context(explicit_metrics)$risk_free_rate$annual_rate, 0.02)
  testthat::expect_equal(ledgr_metric_context(bt)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_false(isTRUE(all.equal(
    stored_metrics$sharpe_ratio,
    zero_metrics$sharpe_ratio,
    tolerance = 1e-12
  )))
  testthat::expect_false(isTRUE(all.equal(
    stored_metrics$sharpe_ratio,
    explicit_metrics$sharpe_ratio,
    tolerance = 1e-12
  )))
  testthat::expect_error(
    ledgr_compute_metrics(
      bt,
      metric_context = ledgr_metric_context(risk_free_rate = 0.01),
      risk_free_rate = 0.02
    ),
    class = "ledgr_invalid_args"
  )
  testthat::expect_error(
    ledgr_compute_metrics(bt, risk_free_rate = -1),
    "risk_free_rate",
    class = "ledgr_invalid_args"
  )

  stored_out <- utils::capture.output(summary(bt))
  testthat::expect_true(any(grepl("Risk-Free Rate:      4.00% annual (stored policy)", stored_out, fixed = TRUE)))
  testthat::expect_true(any(grepl("Annualization:       252 periods/year (US equity daily (default))", stored_out, fixed = TRUE)))

  override_out <- utils::capture.output(summary(bt, risk_free_rate = 0))
  testthat::expect_true(any(grepl("Risk-Free Rate:      0.00% annual", override_out, fixed = TRUE)))
})

# Seven durable metric fixtures and a partial-close run supply independent public-table oracles.
# ledgr-test-profile: heavy_protocol
testthat::test_that("standard metrics match independent public-table oracles", {
  ledgr_test_claim("LCL-0011", block = "LTB-0011",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "raw_notice_with_evidence", "simple_close_sign", "sizing_rows_after_decisions", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  fixtures <- c(
    "flat",
    "open_only",
    "profit_roundtrip",
    "loss_roundtrip",
    "multi_instrument",
    "final_bar_no_fill",
    "helper_flooring"
  )

  for (fixture_name in fixtures) {
    local({
      name <- fixture_name
      run <- ledgr_run_metric_fixture(name)
      bt <- run$bt
      on.exit(close(bt), add = TRUE)
      on.exit(unlink(run$db_path), add = TRUE)

      # The deterministic fixtures use daily bars; ledgr's current estimator
      # snaps that cadence to the standard 252-bar trading-year constant.
      expected <- ledgr_metric_oracle(bt, bars_per_year = 252)
      actual <- ledgr_compute_metrics(bt)

      ledgr_expect_metric_list_equal(actual, expected)

      fills <- tibble::as_tibble(ledgr_results(bt, what = "fills"))
      trades <- tibble::as_tibble(ledgr_results(bt, what = "trades"))
      testthat::expect_identical(actual$n_trades, as.integer(nrow(trades)), info = name)
      testthat::expect_false(identical(actual$n_trades, as.integer(nrow(fills))) && nrow(fills) != nrow(trades), info = name)
      if (identical(name, "multi_instrument")) {
        snapshot <- ledgr_test_snapshot_for_run(run$db_path, bt)
        on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

        cmp <- ledgr_run_compare(snapshot, run_ids = bt$run_id)
        listed <- ledgr_run_list(snapshot)
        listed <- listed[match(bt$run_id, listed$run_id), , drop = FALSE]

        testthat::expect_equal(cmp$total_return[[1]], expected$total_return, tolerance = 1e-10)
        testthat::expect_equal(cmp$annualized_return[[1]], expected$annualized_return, tolerance = 1e-10)
        testthat::expect_equal(cmp$volatility[[1]], expected$volatility, tolerance = 1e-10)
        testthat::expect_equal(cmp$sharpe_ratio[[1]], expected$sharpe_ratio, tolerance = 1e-10)
        testthat::expect_equal(cmp$max_drawdown[[1]], expected$max_drawdown, tolerance = 1e-10)
        testthat::expect_identical(cmp$n_trades[[1]], expected$n_trades)
        testthat::expect_equal(cmp$win_rate[[1]], expected$win_rate, tolerance = 1e-10)
        testthat::expect_equal(cmp$avg_trade[[1]], expected$avg_trade, tolerance = 1e-10)
        testthat::expect_equal(cmp$time_in_market[[1]], expected$time_in_market, tolerance = 1e-10)

        testthat::expect_equal(listed$total_return[[1]], actual$total_return, tolerance = 1e-10)
        testthat::expect_equal(listed$max_drawdown[[1]], actual$max_drawdown, tolerance = 1e-10)
        testthat::expect_identical(listed$n_trades[[1]], actual$n_trades)
        testthat::expect_false("annualized_return" %in% names(listed))
        testthat::expect_false("volatility" %in% names(listed))
        testthat::expect_false("sharpe_ratio" %in% names(listed))
        testthat::expect_false("avg_trade" %in% names(listed))
        testthat::expect_false("time_in_market" %in% names(listed))
        expected_zero <- ledgr_metric_oracle(bt, bars_per_year = 252, risk_free_rate = 0)
        expected_rf <- ledgr_metric_oracle(bt, bars_per_year = 252, risk_free_rate = 0.02)
        actual_zero <- ledgr_compute_metrics(bt, risk_free_rate = 0)
        actual_rf <- ledgr_compute_metrics(bt, risk_free_rate = 0.02)

        testthat::expect_equal(actual_zero$sharpe_ratio, expected_zero$sharpe_ratio, tolerance = 1e-10)
        testthat::expect_equal(actual_rf$sharpe_ratio, expected_rf$sharpe_ratio, tolerance = 1e-10)
        testthat::expect_false(isTRUE(all.equal(actual_zero$sharpe_ratio, actual_rf$sharpe_ratio, tolerance = 1e-12)))

        summary_out <- capture.output(summary(bt, risk_free_rate = 0.02))
        testthat::expect_true(any(grepl("Sharpe Ratio", summary_out, fixed = TRUE)))
        testthat::expect_error(
          ledgr_compute_metrics(bt, risk_free_rate = -1),
          class = "ledgr_invalid_args"
        )
      }
      if (identical(name, "profit_roundtrip")) {
        testthat::expect_identical(nrow(fills), 2L)
        testthat::expect_identical(nrow(trades), 1L)
        testthat::expect_true(all(trades$action == "CLOSE"))
        testthat::expect_identical(actual$n_trades, 1L)
        testthat::expect_equal(actual$win_rate, 1)
        profit_snapshot <- ledgr_test_snapshot_for_run(run$db_path, bt)
        on.exit(ledgr_snapshot_close(profit_snapshot), add = TRUE)
        profit_comparison <- ledgr_run_compare(profit_snapshot, run_ids = bt$run_id)
        profit_list <- ledgr_run_list(profit_snapshot)
        testthat::expect_identical(profit_comparison$n_trades, 1L)
        testthat::expect_equal(profit_comparison$win_rate, 1)
        testthat::expect_identical(profit_list$n_trades[match(bt$run_id, profit_list$run_id)], 1L)
      }
      if (identical(name, "open_only")) {
        testthat::expect_identical(nrow(fills), 1L)
        testthat::expect_identical(fills$action[[1L]], "OPEN")
        testthat::expect_identical(nrow(trades), 0L)
        testthat::expect_identical(names(trades), names(fills))
        testthat::expect_identical(actual$n_trades, 0L)
        testthat::expect_true(is.na(actual$win_rate))
        snapshot <- ledgr_test_snapshot_for_run(run$db_path, bt)
        on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
        cmp <- ledgr_run_compare(snapshot, run_ids = bt$run_id)
        listed <- ledgr_run_list(snapshot)
        testthat::expect_identical(cmp$n_trades, 0L)
        testthat::expect_true(is.na(cmp$win_rate))
        testthat::expect_identical(listed$n_trades[match(bt$run_id, listed$run_id)], 0L)
      }
    })
  }

  local({
    db_path <- tempfile(fileext = ".duckdb")
    on.exit(unlink(db_path), add = TRUE)

    bars <- data.frame(
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:4,
      instrument_id = "AAA",
      open = c(100, 100, 110, 120, 120),
      high = c(100, 100, 110, 120, 120),
      low = c(100, 100, 110, 120, 120),
      close = c(100, 100, 110, 120, 120),
      volume = c(1, 1, 1, 1, 1),
      stringsAsFactors = FALSE
    )
    strategy <- function(ctx, params) {
      targets <- ctx$flat()
      ts_utc <- ledgr_utc(ctx$ts_utc)
      if (ts_utc == ledgr_utc("2020-01-01")) {
        targets["AAA"] <- 10
      } else if (ts_utc == ledgr_utc("2020-01-02")) {
        targets["AAA"] <- 5
      }
      targets
    }

    bt <- ledgr_test_run(
      data = bars,
      strategy = strategy,
      initial_cash = 2000,
      db_path = db_path,
      run_id = "compare-multi-fill",
    cost_model = ledgr_cost_zero()
    )
    on.exit(close(bt), add = TRUE)
    snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

    fills <- ledgr_results(bt, what = "fills")
    trades <- ledgr_results(bt, what = "trades")
    cmp <- ledgr_run_compare(snapshot, run_ids = "compare-multi-fill")

    testthat::expect_identical(nrow(fills), 3L)
    testthat::expect_identical(nrow(trades), 2L)
    testthat::expect_identical(cmp$n_trades, 2L)
    testthat::expect_equal(cmp$win_rate, 1)
  })


})

testthat::test_that("Run equity is grouped once with exact statistics", {
  ledgr_test_claim("LCL-0475", block = "LTB-0485",
    rule = "contract-result-standard-metrics", kind = "reference")
  for (n_runs in c(1L, 7L, 31L)) {
    run_ids <- paste0("run-", seq_len(n_runs))
    equity <- data.frame(
      run_id = rep(run_ids, each = 4L),
      ts_utc = rep(seq_len(4L), times = n_runs),
      equity = rep(c(100, 110, NA, 90), times = n_runs),
      stringsAsFactors = FALSE
    )
    requested <- c(run_ids, "empty-run")
    testthat::expect_identical(
      ledgr:::ledgr_run_store_equity_stats(equity, requested),
      ledgr_test_old_equity_stats(equity, requested),
      info = paste("equity scale", n_runs)
    )
  }
  testthat::expect_identical(
    metric_body_occurrences(
      ledgr:::ledgr_run_store_fetch,
      "ledgr_run_store_equity_stats"
    ),
    1L
  )
  testthat::expect_identical(
    metric_body_occurrences(
      ledgr:::ledgr_run_store_equity_stats,
      "split("
    ),
    1L
  )
  testthat::expect_identical(
    metric_body_occurrences(
      ledgr:::ledgr_run_store_equity_stats,
      "row_groups[["
    ),
    1L
  )
})

testthat::test_that("sharpe ratio edge cases return NA instead of Inf", {
  ledgr_test_claim("LCL-1617", block = "LTB-1617",
    rule = "contract-result-standard-metrics", kind = "reference")
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(numeric(0), 252)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(0.01, 252)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(c(0, 0, 0), 252)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(c(0.01, 0.01, 0.01), 252)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(c(0.01, NA_real_, 0.02), 252)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(c(0.01, 0.02, 0.03), NA_real_)))
  testthat::expect_true(is.na(ledgr:::compute_sharpe_ratio(c(0.01, 0.02, 0.03), 252, risk_free_rate = -1)))
})

# Optional PerformanceAnalytics supplies an external metric reference in review.
# ledgr-test-profile: review
testthat::test_that("optional PerformanceAnalytics parity matches aligned ledgr metric definitions", {
  ledgr_test_claim("LCL-1618", block = "LTB-1618",
    rule = "contract-result-standard-metrics", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("PerformanceAnalytics")
  testthat::skip_if_not_installed("xts")

  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
    instrument_id = "AAA",
    open = c(100, 101, 103, 102, 105, 106),
    high = c(100, 101, 103, 102, 105, 106),
    low = c(100, 101, 103, 102, 105, 106),
    close = c(100, 101, 103, 102, 105, 106),
    volume = 1,
    stringsAsFactors = FALSE
  )

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- 1
    targets
  }

  bt <- ledgr_test_run(
    data = bars,
    strategy = strategy,
    initial_cash = 1000,
    db_path = db_path,
    run_id = "pa-parity",
  cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)

  risk_free_rate <- 0.02
  scale <- 252
  metrics <- ledgr_compute_metrics(bt, risk_free_rate = risk_free_rate)
  equity <- ledgr_results(bt, what = "equity")
  equity_values <- as.numeric(equity$equity)
  period_returns <- equity_values[-1] / equity_values[-length(equity_values)] - 1
  pa_returns <- xts::xts(period_returns, order.by = as.Date(equity$ts_utc[-1]))
  rf_period_return <- (1 + risk_free_rate)^(1 / scale) - 1

  testthat::expect_equal(
    metrics$annualized_return,
    as.numeric(PerformanceAnalytics::Return.annualized(pa_returns, scale = scale, geometric = TRUE)),
    tolerance = 1e-10
  )
  testthat::expect_equal(
    metrics$volatility,
    as.numeric(PerformanceAnalytics::StdDev.annualized(pa_returns, scale = scale)),
    tolerance = 1e-10
  )
  testthat::expect_equal(
    metrics$sharpe_ratio,
    as.numeric(PerformanceAnalytics::SharpeRatio.annualized(
      pa_returns,
      Rf = rf_period_return,
      scale = scale,
      geometric = FALSE
    )),
    tolerance = 1e-10
  )
})
