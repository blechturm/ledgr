ledgr_backtest_equity <- function(con, run_id) {
  DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT ts_utc, equity, cash, positions_value
    FROM {run}equity_curve
    WHERE run_id = ?
    ORDER BY ts_utc
    "),
    params = list(run_id)
  )
}

ledgr_backtest_returns <- function(con, run_id) {
  equity <- ledgr_backtest_equity(con, run_id)
  if (!is.data.frame(equity) || nrow(equity) == 0L) {
    return(tibble::tibble(
      ts_utc = as.POSIXct(character(), tz = "UTC"),
      equity = numeric(),
      period_return = numeric()
    ))
  }

  equity_values <- as.numeric(equity$equity)
  tibble::tibble(
    ts_utc = as.POSIXct(equity$ts_utc, tz = "UTC"),
    equity = equity_values,
    period_return = c(NA_real_, compute_period_returns(equity_values))
  )
}
ledgr_empty_equity_curve <- function() {
  tibble::tibble(
    ts_utc = as.POSIXct(character(), tz = "UTC"),
    equity = numeric(),
    cash = numeric(),
    positions_value = numeric(),
    running_max = numeric(),
    drawdown = numeric()
  )
}
compute_annualized_return <- function(equity, bars_per_year) {
  if (!is.data.frame(equity) || nrow(equity) < 2) return(NA_real_)
  if (!is.numeric(bars_per_year) || length(bars_per_year) != 1 || !is.finite(bars_per_year) || bars_per_year <= 0) {
    return(NA_real_)
  }
  initial_equity <- as.numeric(equity$equity[[1]])
  final_equity <- as.numeric(equity$equity[[nrow(equity)]])
  if (!is.finite(initial_equity) || initial_equity == 0 || !is.finite(final_equity)) {
    return(NA_real_)
  }

  n_periods <- nrow(equity) - 1
  years <- n_periods / bars_per_year
  if (years <= 0) return(NA_real_)

  total_return <- (final_equity / initial_equity) - 1
  (1 + total_return)^(1 / years) - 1
}

compute_max_drawdown <- function(equity_values) {
  if (length(equity_values) < 1) return(NA_real_)
  running_max <- cummax(equity_values)
  drawdown <- (equity_values / running_max) - 1
  min(drawdown, na.rm = TRUE)
}

compute_time_in_market <- function(equity) {
  if (!is.data.frame(equity) || nrow(equity) == 0) return(NA_real_)
  mean(abs(equity$positions_value) > 1e-6)
}

ledgr_metric_sd_epsilon <- function() .Machine$double.eps

compute_period_returns <- function(equity_values) {
  equity_values <- as.numeric(equity_values)
  if (length(equity_values) < 2L) return(numeric(0))
  prev <- equity_values[-length(equity_values)]
  cur <- equity_values[-1L]
  out <- rep(NA_real_, length(cur))
  ok <- is.finite(prev) & is.finite(cur) & prev != 0
  out[ok] <- (cur[ok] / prev[ok]) - 1
  out
}

compute_rf_period_return <- function(risk_free_rate, bars_per_year) {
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

compute_annualized_volatility <- function(returns, bars_per_year) {
  returns <- as.numeric(returns)
  if (length(returns) < 2L || any(!is.finite(returns))) return(NA_real_)
  if (!is.numeric(bars_per_year) || length(bars_per_year) != 1L ||
    !is.finite(bars_per_year) || bars_per_year <= 0) {
    return(NA_real_)
  }
  sd_returns <- stats::sd(returns)
  if (!is.finite(sd_returns)) {
    return(NA_real_)
  }
  sd_returns * sqrt(bars_per_year)
}

compute_sharpe_ratio <- function(returns,
                                 bars_per_year,
                                 risk_free_rate = 0,
                                 rf_period_return = NULL) {
  returns <- as.numeric(returns)
  if (length(returns) < 2L || any(!is.finite(returns))) return(NA_real_)
  if (!is.numeric(bars_per_year) || length(bars_per_year) != 1L ||
    !is.finite(bars_per_year) || bars_per_year <= 0) {
    return(NA_real_)
  }
  if (is.null(rf_period_return)) {
    rf_period_return <- compute_rf_period_return(risk_free_rate, bars_per_year)
  }
  if (!is.numeric(rf_period_return) || length(rf_period_return) != 1L) {
    return(NA_real_)
  }
  if (!is.finite(rf_period_return)) return(NA_real_)
  excess_returns <- returns - rf_period_return
  sd_excess <- stats::sd(excess_returns)
  if (!is.finite(sd_excess) || sd_excess <= ledgr_metric_sd_epsilon()) {
    return(NA_real_)
  }
  mean(excess_returns) / sd_excess * sqrt(bars_per_year)
}

snap_to_frequency <- function(median_seconds) {
  if (!is.numeric(median_seconds) || length(median_seconds) != 1 || !is.finite(median_seconds) || median_seconds <= 0) {
    return(NA_real_)
  }

  standard <- data.frame(
    seconds = c(60, 300, 900, 3600, 86400, 604800),
    bars_per_year = c(525600, 105120, 35040, 8760, 252, 52),
    stringsAsFactors = FALSE
  )
  raw <- (365.25 * 24 * 3600) / median_seconds
  idx <- which.min(abs(standard$seconds - median_seconds))
  distance <- abs(standard$seconds[[idx]] - median_seconds) / standard$seconds[[idx]]
  if (distance < 0.2) {
    return(standard$bars_per_year[[idx]])
  }
  message(sprintf("Frequency snap fallback to 252 (raw=%.2f).", raw))
  252
}

ledgr_metric_context_for_metrics <- function(bt,
                                             metric_context = NULL,
                                             risk_free_rate = NULL) {
  if (!is.null(metric_context) && !is.null(risk_free_rate)) {
    rlang::abort(
      "Supply either `metric_context` or `risk_free_rate`, not both.",
      class = "ledgr_invalid_args"
    )
  }
  if (!is.null(risk_free_rate)) {
    risk_free_rate <- ledgr_validate_annual_rate(risk_free_rate, "risk_free_rate")
    return(ledgr_metric_context(risk_free_rate = risk_free_rate))
  }
  if (!is.null(metric_context)) {
    return(ledgr_metric_context_resolve(metric_context))
  }
  ledgr_metric_context(bt)
}

ledgr_new_metrics <- function(values, metric_kernel) {
  context <- ledgr_metric_context_from_kernel(metric_kernel)
  structure(
    values,
    metric_context = context,
    metric_kernel = metric_kernel,
    class = c("ledgr_metrics", "list")
  )
}

ledgr_compute_metrics_internal <- function(bt,
                                           metrics = "standard",
                                           metric_context = NULL,
                                           risk_free_rate = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  if (!identical(metrics, "standard")) {
    rlang::abort(
      "Only metrics = 'standard' is supported.",
      class = "ledgr_invalid_args"
    )
  }
  metric_context <- ledgr_metric_context_for_metrics(
    bt,
    metric_context = metric_context,
    risk_free_rate = risk_free_rate
  )
  metric_kernel <- ledgr_metric_kernel(context = metric_context)

  opened <- ledgr_backtest_read_connection(bt)
  con <- opened$con
  on.exit(opened$close(), add = TRUE)
  equity <- ledgr_backtest_equity(con, bt$run_id)
  equity$equity <- as.numeric(equity$equity)
  equity$positions_value <- as.numeric(equity$positions_value)
  ledgr_calendar_warn_if_inconsistent(
    metric_context$calendar,
    observed_ts_utc = equity$ts_utc,
    context = "run metrics"
  )

  fills <- ledgr_extract_fills_impl(bt, con = con, recording_pulse = FALSE)
  trades <- ledgr_closed_trade_rows(fills)

  returns <- compute_period_returns(equity$equity)
  bars_per_year <- metric_kernel$bars_per_year
  initial_equity <- if (nrow(equity) > 0) as.numeric(equity$equity[[1]]) else NA_real_
  final_equity <- if (nrow(equity) > 0) as.numeric(equity$equity[[nrow(equity)]]) else NA_real_
  total_return <- if (nrow(equity) > 0 && is.finite(initial_equity) && initial_equity != 0 && is.finite(final_equity)) {
    (final_equity / initial_equity) - 1
  } else {
    NA_real_
  }

  ledgr_new_metrics(list(
    total_return = total_return,
    annualized_return = compute_annualized_return(equity, bars_per_year),
    volatility = compute_annualized_volatility(returns, bars_per_year),
    sharpe_ratio = compute_sharpe_ratio(
      returns,
      bars_per_year,
      rf_period_return = metric_kernel$rf_period_return
    ),
    max_drawdown = compute_max_drawdown(equity$equity),
    n_trades = nrow(trades),
    win_rate = if (nrow(trades) > 0) sum(trades$realized_pnl > 0, na.rm = TRUE) / nrow(trades) else NA_real_,
    avg_trade = if (nrow(trades) > 0) mean(trades$realized_pnl, na.rm = TRUE) else NA_real_,
    time_in_market = compute_time_in_market(equity)
  ), metric_kernel = metric_kernel)
}

#' Compute an equity curve from a backtest
#'
#' @param bt A `ledgr_backtest` object.
#' @return A tibble containing equity, running maximum, and drawdown.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' ledgr_compute_equity_curve(bt)
#' close(bt)
#' @noRd
ledgr_compute_equity_curve <- function(bt) {
  ledgr_compute_equity_curve_impl(bt)
}

ledgr_compute_equity_curve_impl <- function(bt, con = NULL) {
  if (is.null(con)) {
    opened <- ledgr_backtest_read_connection(bt)
    con <- opened$con
    on.exit(opened$close(), add = TRUE)
  }
  equity <- ledgr_backtest_equity(con, bt$run_id)
  if (nrow(equity) == 0) {
    return(ledgr_empty_equity_curve())
  }

  equity$equity <- as.numeric(equity$equity)
  equity$running_max <- cummax(equity$equity)
  equity$drawdown <- (equity$equity / equity$running_max - 1)
  tibble::as_tibble(equity)
}

#' Summarize run telemetry
#'
#' @param bt A `ledgr_backtest` object. This function does not accept a DuckDB
#'   file path; use `ledgr_run_info()` for persisted run-level telemetry.
#' @return A tibble with one row per clock (`t_pre`, `t_post`, `t_loop`) and
#'   its `mean`, `median` and `p99`. Each clock is one value per run, so the
#'   three columns agree.
#' @details
#' This is a diagnostic helper for engine profiling. It only reports
#' telemetry captured for runs executed in the current R session: the
#' preparation (`t_pre`), fold-loop (`t_loop`) and finalization (`t_post`)
#' clocks, in seconds. ledgr does not sample per-stage fold clocks.
#' The compact telemetry persisted in durable experiment stores is available
#' through `ledgr_run_info()`.
#'
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102),
#'   high = c(101, 102, 103),
#'   low = c(99, 100, 101),
#'   close = c(100, 101, 102),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' ledgr_backtest_bench(bt)
#' close(bt)
#' @export
ledgr_backtest_bench <- function(bt) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }

  telemetry <- ledgr_get_run_telemetry(bt$run_id)
  if (is.null(telemetry)) {
    rlang::abort("No telemetry found for this run_id. Run ledgr_run() to capture telemetry.", class = "ledgr_invalid_args")
  }

  summarize_vec <- function(x) {
    if (length(x) == 0) return(c(mean = NA_real_, median = NA_real_, p99 = NA_real_))
    c(
      mean = mean(x, na.rm = TRUE),
      median = stats::median(x, na.rm = TRUE),
      p99 = stats::quantile(x, 0.99, na.rm = TRUE, names = FALSE)
    )
  }

  components <- c(
    "t_pre",
    "t_post",
    "t_loop"
  )
  out <- lapply(components, function(name) summarize_vec(telemetry[[name]]))

  tibble::tibble(
    component = components,
    mean = vapply(out, `[[`, numeric(1), "mean"),
    median = vapply(out, `[[`, numeric(1), "median"),
    p99 = vapply(out, `[[`, numeric(1), "p99")
  )
}

#' Compute standard metrics from backtest results
#'
#' @param bt A `ledgr_backtest` object. This function does not accept an equity
#'   tibble directly.
#' @param metrics Only `"standard"` is supported.
#' @param metric_context Optional metric context override for this computation.
#'   When omitted, ledgr uses the metric context stored with the run.
#' @param risk_free_rate Optional scalar annual risk-free-rate override as a
#'   decimal. For example, `0.02` means two percent per year. Supply either
#'   `metric_context` or `risk_free_rate`, not both.
#' @return A list-like `ledgr_metrics` object.
#' @details Metrics cover the persisted equity prefix. When the run's achieved
#'   window is shorter than requested, `annualized_return`, `volatility` and
#'   `sharpe_ratio` are withheld (`NA`, named in the `withheld` attribute), as
#'   `summary(bt)` withholds them; `summary(bt)` also labels the achieved prefix.
#'
#' @details
#' Standard metrics are derived from the ledger and equity curve:
#' - `total_return`: last public equity row divided by the first public equity
#'   row minus 1.
#' - `annualized_return`: geometric annualized return from the first and last
#'   public equity rows using the metric context's annualization calendar.
#' - `volatility`: annualized standard deviation of adjacent public equity-row
#'   returns.
#' - `sharpe_ratio`: annualized Sharpe ratio over adjacent public equity-row
#'   excess returns, using the metric context's scalar annual risk-free rate
#'   converted to a per-period return. Flat, constant-return, invalid, or short
#'   return series return `NA_real_`.
#' - `max_drawdown`: maximum peak-to-trough percentage decline,
#'   `min(equity / cummax(equity) - 1)`.
#' - `n_trades`: number of closed trade rows. A closed trade row is a fill that
#'   closes quantity, fully or in part, so a rebalance that trims a position
#'   counts as one. Open-only fills do not count until a later fill closes
#'   quantity.
#' - `win_rate`: share of closed trade rows with strict realized P&L `> 0`;
#'   breakeven is not a win, and open-position gains remain in equity until
#'   closed.
#' - `avg_trade`: mean realized P&L across closed trade rows.
#' - `time_in_market`: share of equity timestamps with absolute
#'   `positions_value > 1e-6`.
#'
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' ledgr_compute_metrics(bt)
#' close(bt)
#' @export
ledgr_compute_metrics <- function(bt,
                                  metrics = "standard",
                                  metric_context = NULL,
                                  risk_free_rate = NULL) {
  release_validation <- ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_validation(), add = TRUE)
  out <- ledgr_compute_metrics_internal(
    bt,
    metrics = metrics,
    metric_context = metric_context,
    risk_free_rate = risk_free_rate
  )
  # Disclose the same achieved prefix as the candidate projection.
  opened <- ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  completion <- ledgr_run_completion_read(opened$con, bt$run_id)
  ledgr_admissible_metrics(out, completion)
}

#' @rdname ledgr_compute_metrics
#' @param x A `ledgr_metrics` object.
#' @param ... Unused.
#' @export
format.ledgr_metrics <- function(x, ...) {
  if (!inherits(x, "ledgr_metrics")) {
    rlang::abort("`x` must be a ledgr_metrics object.", class = "ledgr_invalid_args")
  }
  finite <- function(value, template, unavailable = "N/A") {
    if (length(value) == 1L && is.finite(value)) sprintf(template, value) else unavailable
  }
  withheld <- attr(x, "withheld") %||% character()
  shown <- function(field, value, template) {
    if (field %in% withheld) "withheld (achieved window is shorter than requested)" else finite(value, template)
  }
  values <- c(
    finite(x$total_return * 100, "%.2f%%"),
    shown("annualized_return", x$annualized_return * 100, "%.2f%%"),
    shown("volatility", x$volatility * 100, "%.2f%%"),
    shown("sharpe_ratio", x$sharpe_ratio, "%.3f"),
    finite(x$max_drawdown * 100, "%.2f%%"),
    if (length(x$n_trades) == 1L && is.finite(x$n_trades)) {
      sprintf("%d", as.integer(x$n_trades))
    } else {
      "N/A"
    },
    finite(x$win_rate * 100, "%.2f%%"),
    finite(x$avg_trade, "$%.2f"),
    finite(x$time_in_market * 100, "%.2f%%")
  )
  labels <- c(
    "Total Return:", "Annualized Return:", "Volatility (annual):",
    "Sharpe Ratio:", "Max Drawdown:", "Closed Trades:", "Win Rate:",
    "Avg Trade:", "Time in Market:"
  )
  context <- ledgr_metric_context(x)
  context_line <- sprintf(
    "Context: risk-free %s; %s; hash %s",
    ledgr_metric_summary_risk_free_display(context),
    ledgr_metric_summary_annualization_display(context),
    substr(ledgr_metric_context_hash(context), 1L, 12L)
  )
  scope_line <- paste(
    "Scope: persisted equity prefix; use summary(bt) for",
    "completion-aware reporting"
  )
  c(sprintf("  %-22s %s", labels, values), context_line, scope_line)
}

#' @rdname ledgr_compute_metrics
#' @export
print.ledgr_metrics <- function(x, ...) {
  cat("ledgr Metrics\n")
  cat("=============\n")
  cat(paste(format(x), collapse = "\n"), "\n", sep = "")
  invisible(x)
}

ledgr_headline_closed_trade_count <- function(events) {
  if (!is.data.frame(events) || nrow(events) == 0L) return(0L)
  replay <- ledgr_replay_accounting_events(
    ledgr_prepare_accounting_events(events)
  )
  as.integer(sum(
    replay$prepared$operation == .ledgr_lot_fill & replay$close_qty > 0
  ))
}

ledgr_backtest_headline_metrics <- function(con, run_id, completion, metric_context) {
  equity <- ledgr_backtest_equity(con, run_id)
  equity$equity <- as.numeric(equity$equity)
  ledgr_calendar_warn_if_inconsistent(metric_context$calendar,
    observed_ts_utc = equity$ts_utc, context = "run metrics")
  kernel <- ledgr_metric_kernel(context = metric_context)
  initial_equity <- if (nrow(equity)) as.numeric(equity$equity[[1L]]) else NA_real_
  final_equity <- if (nrow(equity)) as.numeric(utils::tail(equity$equity, 1L)) else NA_real_
  total_return <- if (is.finite(initial_equity) && initial_equity != 0 &&
      is.finite(final_equity)) {
    final_equity / initial_equity - 1
  } else {
    NA_real_
  }
  events <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT *
    FROM {run}ledger_events
    WHERE run_id = ?
      AND event_type IN ('CASHFLOW', 'DISPOSITION', 'FILL')
    ORDER BY event_seq
    "),
    params = list(run_id)
  )
  ledgr_admissible_metrics(list(
    start_ts_utc = equity$ts_utc[1L],
    end_ts_utc = utils::tail(equity$ts_utc, 1L),
    initial_equity = initial_equity,
    final_equity = final_equity,
    total_return = total_return,
    annualized_return = compute_annualized_return(equity, kernel$bars_per_year),
    sharpe_ratio = compute_sharpe_ratio(compute_period_returns(as.numeric(equity$equity)),
      kernel$bars_per_year, rf_period_return = kernel$rf_period_return),
    max_drawdown = compute_max_drawdown(equity$equity),
    n_trades = ledgr_headline_closed_trade_count(events)
  ), completion)
}

ledgr_run_schedule_evidence <- function(con, run_id) {
  row <- DBI::dbGetQuery(
    con,
    paste(
      "SELECT p.schedule_type, p.schedule_day, p.schedule_text, p.schedule_dates, p.schedule_version, p.schedule_hash, r.config_schedule_hash, r.config_binding,",
      "t.decision_pulse_count, t.scheduled_skip_count",
      ledgr_sql(con, "FROM {run}runs r"),
      ledgr_sql(con, "LEFT JOIN {run}run_provenance p ON p.run_id = r.run_id"),
      ledgr_sql(con, "LEFT JOIN {run}run_telemetry t ON t.run_id = r.run_id"),
      "WHERE r.run_id = ?"
    ),
    params = list(run_id)
  )
  if (nrow(row) != 1L) return(NULL)
  declaration <- ledgr_run_schedule_read(row)
  if (is.null(declaration)) return(NULL)
  counts <- ledgr_strategy_schedule_counts(
    row$decision_pulse_count[[1]],
    row$scheduled_skip_count[[1]]
  )
  list(
    label = ledgr_strategy_schedule_label(declaration),
    decision_pulse_count = counts$decision_pulse_count,
    scheduled_skip_count = counts$scheduled_skip_count
  )
}

#' Print a backtest result
#'
#' @param x A `ledgr_backtest` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @details After any assumption warning and its declaring arguments, the
#'   overview shows the run ID, status and valued period, then headline
#'   metrics, run outcomes and a separate Data limitations block when applicable.
#'   Initial equity is portfolio equity at the first recorded valuation and the
#'   denominator of total return. It can differ from wealth immediately before
#'   execution begins. Opening cash is shown separately when it differs.
#'   Annualized return and Sharpe use the same defaults and admissibility as
#'   [ledgr_compute_metrics()].
#'   A positive cash-refusal count includes an executable [ledgr_run_explain()]
#'   call and a diagnostics route. Incomplete runs name the focused completion
#'   view. Missing completion evidence is stated with the recorded status.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102),
#'   high = c(101, 102, 103),
#'   low = c(99, 100, 101),
#'   close = c(100, 101, 102),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' print(bt)
#' close(bt)
#' @export
print.ledgr_backtest <- function(x, ...) {
  if (!inherits(x, "ledgr_backtest")) {
    rlang::abort("`x` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  release_validation <- ledgr_backtest_diagnostic_validation_scope(x)
  on.exit(release_validation(), add = TRUE)

  cfg <- x$config
  initial_cash <- cfg$backtest$initial_cash

  opened <- ledgr_backtest_read_connection(x)
  con <- opened$con
  on.exit(opened$close(), add = TRUE)
  con <- ledgr_backtest_ensure_snapshot(con)
  if (!is.null(cfg$strategy_schedule)) ledgr_run_schedule_evidence(con, x$run_id)
  completion <- ledgr_completion_details(con, x$run_id)
  metric_context <- ledgr_run_metric_context_from_db(con, x$run_id)
  headline <- ledgr_backtest_headline_metrics(con, x$run_id, completion, metric_context)
  corporate_actions <- ledgr_backtest_corporate_actions(x)
  valuation <- ledgr_backtest_valuation(x)
  # Completion and applicable valuation both validate the diagnostic summary.
  if (!isTRUE(completion$completion_evidence_available) &&
      identical(valuation$valuation_state, "not_applicable")) {
    ledgr_diagnostic_summary_read(con, x$run_id)
  }
  width <- ledgr_display_width()
  prefix <- ledgr_summary_prefix_only(completion)

  warnings <- ledgr_result_warnings(completion, valuation, corporate_actions, width)
  ledgr_print_result_assumption_warning(valuation, corporate_actions, width)
  cat(c(ledgr_backtest_overview_header(x$run_id, completion, width),
    ledgr_result_window(completion, headline$start_ts_utc, headline$end_ts_utc, width),
    ledgr_result_stop_block(completion, width, valuation), "",
    if (prefix && !is.na(headline$start_ts_utc)) c("Performance through last valuation", ""),
    ledgr_print_capital(c(list(opening_cash = initial_cash), headline)),
    "", ledgr_financial_rows(c("Total Return" = headline$total_return,
      "Annualized Return" = headline$annualized_return, "Max Drawdown" = headline$max_drawdown,
      "Sharpe Ratio" = headline$sharpe_ratio), c("%", "%", "%", "ratio"),
      withheld = if (prefix) c("Annualized Return", "Sharpe Ratio")),
    "", ledgr_financial_rows(c("Closed Trades" = headline$n_trades), "count"),
    if (length(warnings)) c("", warnings),
    ledgr_cash_refusal_routes(completion, width),
    ledgr_result_data_limitations(completion, valuation, corporate_actions, width), "",
    if (!identical(completion$completion_status, "DONE")) {
      ledgr_wrap_text('Use summary(bt, what = "completion") for details.', indent = "  ", width = width)
    } else {
      "Use summary(bt) for metrics and evidence."
    }
  ), sep = "\n")
  invisible(x)
}

ledgr_backtest_overview_header <- function(run_id, completion, width) {
  status <- paste0(" | ", ledgr_backtest_status_label(completion))
  id <- encodeString(run_id)
  room <- width - ledgr_text_width(status)
  if (ledgr_text_width(id) <= room) return(paste0(id, status))
  c(paste0(strtrim(id, room - 3L), "...", status),
    ledgr_wrap_identifier(paste("Run ID:", id), width = width))
}

ledgr_backtest_overview_disclosures <- function(entries, width) {
  lines <- ledgr_wrap_text(entries, indent = "  ", width = width)
  long <- ledgr_text_width(lines) > width
  if (!any(long)) return(lines)
  chunks <- as.list(lines)
  chunks[long] <- lapply(sub("^  ", "", lines[long]), function(line) {
    paste0("  ", ledgr_wrap_identifier(line, width = width - 2L))
  })
  unlist(chunks, use.names = FALSE)
}

ledgr_backtest_action_refusals <- function(actions) {
  sealed <- actions$sealed_refusal_counts
  held <- actions$refusal_counts
  if (!length(sealed) && !length(held)) return(NULL)
  c(
    "Refusal reasons:",
    if (length(held)) sprintf("  %s: %s", names(held), ledgr_display_quantity(held)) else "  none declared: 0",
    "Sealed refusal reasons:",
    sprintf("  %s: %s", names(sealed), ledgr_display_quantity(sealed))
  )
}

ledgr_result_stop <- function(completion, ids = NULL) {
  reason <- completion$stop_reason
  if (length(reason) != 1L || is.na(reason) || !nzchar(reason)) return(NULL)
  valuation <- reason %in% c("valuation_horizon_exhausted", "terminal_mark_unavailable",
    "terminal_settlement_unsupported")
  sentence <- function(without_ids, with_ids) {
    if (is.null(ids)) without_ids else sprintf(with_ids, ids)
  }
  list(heading = if (valuation) "Valuation stopped" else "Run stopped",
    sentence = switch(reason,
      valuation_horizon_exhausted = sentence("No permissible price available", "No permissible price for %s"),
      terminal_mark_unavailable = sentence("The price needed for settlement was unavailable", "The price needed to settle %s was unavailable"),
      terminal_settlement_unsupported = sentence("No supported settlement applied", "No supported settlement applied to %s"),
      corporate_action_cash_refused = sentence("The corporate-action policy blocked a cash settlement", "The corporate-action policy blocked a cash settlement for %s"),
      corporate_action_quantity_refused = sentence("The corporate-action policy blocked an action", "The corporate-action policy blocked an action on %s"),
      risk_mark_unavailable = sentence("Risk checks found no permitted price for a new or larger position", "Risk checks found no permitted price for a new or larger position in %s"),
      affordability_reconciliation_failed = "Recorded cash differed from the expected balance by more than allowed",
      "The run stopped before completion"))
}

ledgr_backtest_status_label <- function(completion) {
  status <- completion$completion_status
  if (length(status) != 1L || is.na(status)) "unknown" else status
}

ledgr_result_period_label <- function(start, end) {
  values <- as.POSIXct(c(start, end), tz = "UTC")
  # A run that stopped on its first pulse valued nothing.
  if (length(values) != 2L || anyNA(values)) return("No portfolio valuation was possible.")
  paste(paste(ledgr_display_time(values), collapse = " to "), "UTC")
}

# Sealed bars of the run's snapshot that fall on no declared open-session
# close (LDG-3011); 0 for a snapshot without availability evidence.
ledgr_backtest_off_session_bar_count <- function(bt) {
  opened <- ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  con <- ledgr_backtest_ensure_snapshot(opened$con)
  as.integer(DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n FROM {source}snapshot_observation_quarantine WHERE snapshot_id = ? AND reason = ?"),
    params = list(bt$config$data$snapshot_id, ledgr_off_session_reason)
  )$n[[1L]])
}

ledgr_summary_prefix_only <- function(completion) {
  isTRUE(completion$completion_evidence_available) &&
    identical(completion$complete_performance, FALSE)
}

#' Summarize a backtest result
#'
#' Returns one run's account as a reusable value: the standard metrics and the
#' completion, valuation, corporate-action and sizing evidence behind them.
#' The value prints at top level; assigned, or inside a function or loop, it
#' prints nothing until printed explicitly.
#'
#' @param object A `ledgr_backtest` object.
#' @param metrics Only `"standard"` is supported, by name or by position, on
#'   every call.
#' @param metric_context Optional metric context override for the overview.
#'   When omitted, ledgr uses the metric context stored with the run. A focused
#'   read refuses a non-`NULL` value.
#' @param risk_free_rate Optional scalar annual risk-free-rate override as a
#'   decimal for the overview. Supply either `metric_context` or
#'   `risk_free_rate`, not both. A focused read refuses a non-`NULL` value.
#' @param ... Must be empty. `what` follows `...`, so it is matched by its full
#'   name only; a misspelt or abbreviated name is refused as unused.
#' @param what One of `"overview"` (the default), `"completion"`,
#'   `"valuation"`, `"actions"` or `"sizing"`.
#' @param x A `ledgr_backtest_summary` or `ledgr_sizing_summary` value.
#' @return With `what = "overview"`, a `ledgr_backtest_summary` list with
#'   `run_id`; `metrics`, the value [ledgr_compute_metrics()] returns for the
#'   same arguments, with its attributes; `capital` (opening cash, initial
#'   equity and final equity); `withheld` and `withheld_reason`,
#'   the two metric attributes repeated as fields (`character(0)` and
#'   `NA_character_` when nothing is withheld), so subsetting or flattening the
#'   metrics loses nothing; `completion`, `valuation`, `actions` and `sizing`,
#'   the four focused values below; `schedule` (the strategy schedule label and
#'   its decision-pulse and scheduled-skip counts, `NULL` for an unscheduled
#'   run); `warmup` (the warm-up diagnostics); `execution_timing` (the
#'   execution clock and the recorded fill-timing version, convention and
#'   source); `quantity_step` (the recorded quantity-step policy, `NULL` for
#'   whole units); and `off_session_bars` (the snapshot-wide off-session bar
#'   count, `0L` without a declared calendar).
#'
#'   A focused `what` returns that value alone, identical to the overview's
#'   component: `"completion"` a [ledgr_run_completion] value,
#'   `"valuation"` a [ledgr_valuation_summary] value, `"actions"` a
#'   [ledgr_corporate_action_summary] value and `"sizing"` a
#'   `ledgr_sizing_summary` list: `available`, `decision_clock`, `currency`,
#'   `aggregation`, `evidenced_decisions`, `unavailable_decisions`,
#'   `no_instruction_decisions`, `raw_intent_unavailable`,
#'   `rounded_to_zero_instructions`, the pooled, minimum-decision and
#'   last-decision coverages, the requested, post-guard, rounded and
#'   rounding-difference value diagnostics, `final_actual_invested_exposure`
#'   and `actual_exposure_clock`.
#'
#'   The print methods read nothing from the store and return `x` invisibly.
#'
#' @details
#' Refusals come before any read. A `what` that is not one of the five
#' strings refuses with `ledgr_invalid_summary_what`, which inherits
#' `ledgr_invalid_args`. Unused arguments, a `metrics` value other than
#' `"standard"` and a non-`NULL` `metric_context` or `risk_free_rate` on a
#' focused read refuse with `ledgr_invalid_args`.
#'
#' Each focused read calls only its own producer and keeps that producer's
#' refusals, so it can succeed where the overview refuses. The overview reads
#' every component inside one held connection. [ledgr_compute_metrics()] keeps
#' its own local evidence boundary.
#'
#' The print groups performance, risk, trading and exposure. It shows the
#' execution clock, quantity-step policy, annualization, warnings and a separate
#' Data limitations block when applicable.
#' Initial equity is portfolio equity at the first recorded valuation and the
#' denominator of total return. It can differ from wealth immediately before
#' execution begins. Opening cash is shown separately when it differs.
#' The standard summary displays:
#' - total return: last public equity row divided by the first public equity
#'   row minus 1;
#' - annualized return: geometric annualized return from the first and last
#'   public equity rows using the metric context's annualization calendar;
#' - max drawdown: maximum peak-to-trough decline,
#'   `min(equity / cummax(equity) - 1)`;
#' - annualized volatility: standard deviation of adjacent equity-row returns
#'   multiplied by `sqrt(bars_per_year)`;
#' - Sharpe ratio: annualized ratio of average period excess return to
#'   excess-return standard deviation, using the metric context's scalar annual
#'   risk-free rate converted to a per-period return;
#' - Closed Trades: number of closed trade rows, not number of fill rows;
#' - win rate: share of closed trade rows with strict `realized_pnl > 0`;
#' - average trade: mean `realized_pnl` across closed trade rows;
#' - time in market: share of equity rows with absolute
#'   `positions_value > 1e-6`.
#'
#' If there are no closed trade rows, Closed Trades is zero and win rate and
#' average trade print as unavailable (no closed trades). If registered features cannot
#' become usable because an instrument has fewer bars than the feature contract
#' requires, the summary prints a compact Warmup Diagnostics section naming the
#' feature ID, instrument ID, required bars, and available bars.
#' The cash refusal count comes from `summary(bt, what = "completion")`.
#' The print reports the requested and valued coverage and any recorded stop.
#' For explicitly incomplete performance it keeps return and drawdown through
#' the last valuation and withholds annualized return, volatility and Sharpe.
#' It names the focused completion, valuation (when applicable), actions,
#' sizing and diagnostics routes. A warning with declaring arguments and
#' any frozen-at-end return bound precedes the metrics.
#'
#' @section Articles:
#' Metrics and accounting:
#' `vignette("metrics-and-accounting", package = "ledgr")`
#' `system.file("doc", "metrics-and-accounting.html", package = "ledgr")`
#' Availability and durable explanations:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' summary(bt)
#' s <- summary(bt)
#' s$metrics$total_return
#' summary(bt, what = "completion")$insufficient_cash_count
#' close(bt)
#' @export
summary.ledgr_backtest <- function(object,
                                   metrics = "standard",
                                   metric_context = NULL,
                                   risk_free_rate = NULL,
                                   ...,
                                   what = "overview") {
  if (!inherits(object, "ledgr_backtest")) {
    rlang::abort("`object` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  # Every refusal comes before a connection opens. `what` follows the dots,
  # so a misspelt or abbreviated name lands there and is refused as unused.
  ledgr_refuse_dots(...names(), ...length(), "summary()")
  what <- ledgr_summary_what(what)
  if (!identical(metrics, "standard")) {
    rlang::abort("Only metrics = 'standard' is supported.", class = "ledgr_invalid_args")
  }
  if (!identical(what, "overview")) {
    if (!is.null(metric_context) || !is.null(risk_free_rate)) {
      rlang::abort(
        sprintf(paste(
          "`metric_context` and `risk_free_rate` apply to the overview;",
          "summary(bt, what = \"%s\") refuses them."
        ), what),
        class = "ledgr_invalid_args"
      )
    }
    return(ledgr_backtest_focused_summary(object, what))
  }
  ledgr_backtest_overview(object, metric_context = metric_context, risk_free_rate = risk_free_rate)
}

ledgr_summary_choices <- c("overview", "completion", "valuation", "actions", "sizing")

ledgr_summary_what <- function(what) {
  if (!is.character(what) || length(what) != 1L || is.na(what) || !what %in% ledgr_summary_choices) {
    rlang::abort(
      sprintf("`what` must be one of %s.", paste0("\"", ledgr_summary_choices, "\"", collapse = ", ")),
      class = c("ledgr_invalid_summary_what", "ledgr_invalid_args")
    )
  }
  # A selector forwarded from a named choices vector keeps its names; dispatch
  # compares the bare string.
  as.vector(unclass(what), "character")
}

# A focused read calls its own producer only, with that producer's own
# boundary and refusals, and never retries through the overview.
ledgr_backtest_focused_summary <- function(bt, what) {
  switch(
    what,
    completion = ledgr_backtest_completion(bt),
    valuation = ledgr_backtest_valuation(bt),
    actions = ledgr_backtest_corporate_actions(bt),
    sizing = {
      release_validation <- ledgr_backtest_diagnostic_validation_scope(bt)
      on.exit(release_validation(), add = TRUE)
      ledgr_run_sizing_summary(bt)
    }
  )
}

# The overview reads every component inside one held connection, in the order
# the reading summary used, and returns the value its print renders offline.
ledgr_backtest_overview <- function(object, metric_context = NULL, risk_free_rate = NULL) {
  release_validation <- ledgr_backtest_diagnostic_validation_scope(object)
  on.exit(release_validation(), add = TRUE)
  release <- ledgr_backtest_hold(object)
  on.exit(release(), add = TRUE)
  opened <- ledgr_backtest_read_connection(object)
  on.exit(opened$close(), add = TRUE)
  con <- ledgr_backtest_ensure_snapshot(opened$con)
  cfg <- object$config

  metrics <- ledgr_compute_metrics(
    object,
    metrics = "standard",
    metric_context = metric_context,
    risk_free_rate = risk_free_rate
  )
  capital <- DBI::dbGetQuery(con, ledgr_sql(con, "
    SELECT FIRST(equity ORDER BY ts_utc) AS initial_equity, LAST(equity ORDER BY ts_utc) AS final_equity
    FROM {run}equity_curve WHERE run_id = ?"), params = list(object$run_id))
  capital <- c(list(opening_cash = cfg$backtest$initial_cash), as.list(capital))
  schedule <- if (!is.null(cfg$strategy_schedule)) ledgr_run_schedule_evidence(con, object$run_id) else NULL
  actions <- ledgr_backtest_corporate_actions(object)
  valuation <- ledgr_backtest_valuation(object)
  sizing <- ledgr_run_sizing_summary(object, con = con)
  completion <- ledgr_backtest_completion(object)
  warmup <- ledgr_backtest_warmup_diagnostics(object)
  execution_timing <- c(
    list(execution_clock = ledgr_execution_clock_kind_from_config(cfg)),
    ledgr_execution_timing_provenance(cfg)
  )
  quantity_step <- ledgr_quantity_step_recorded(cfg[["sizing"]], "The run's recorded quantity-step policy")
  # Off-session bars exist only in snapshots with sessions; the count is
  # snapshot-wide. An earlier fixed-basket path refused such
  # snapshots (LDG-3001) used those bars as pulses, so it reports none.
  off_session_bars <- if (ledgr_availability_config_active(cfg)) {
    ledgr_backtest_off_session_bar_count(object)
  } else {
    0L
  }
  structure(
    list(
      run_id = object$run_id,
      metrics = metrics,
      capital = capital,
      withheld = attr(metrics, "withheld", exact = TRUE) %||% character(),
      withheld_reason = attr(metrics, "withheld_reason", exact = TRUE) %||% NA_character_,
      completion = completion,
      valuation = valuation,
      actions = actions,
      sizing = sizing,
      schedule = schedule,
      warmup = warmup,
      execution_timing = execution_timing,
      quantity_step = quantity_step,
      off_session_bars = off_session_bars
    ),
    class = c("ledgr_backtest_summary", "list")
  )
}

ledgr_result_window <- function(completion, start, end, width) {
  if (!isTRUE(completion$completion_evidence_available)) {
    return(c("", "Completion evidence unavailable.",
      ledgr_wrap_text("Coverage of the requested period cannot be verified.", indent = "  ", width = width),
      if (length(start) && length(end) && !anyNA(c(start, end))) {
        ledgr_wrap_text(paste("Recorded valuations:", ledgr_result_period_label(start, end)), indent = "  ", width = width)
      }))
  }
  valued <- ledgr_result_period_label(start, end)
  requested <- ledgr_result_period_label(completion$requested_start_utc, completion$requested_end_utc)
  ledgr_wrap_text(if (identical(valued, requested)) valued else c("", paste("Requested   ", requested),
    if (anyNA(c(start, end)) || !length(end)) valued else paste("Valued      ", valued)),
    indent = "  ", width = width)
}

ledgr_result_stop_block <- function(completion, width, valuation = NULL) {
  reason <- valuation$valuation_stop_reason
  if (isFALSE(completion$completion_evidence_available) && length(reason) == 1L && !is.na(reason)) {
    completion$stop_reason <- reason
    completion$affected_exposure_ts_utc <- valuation$valuation_stop_ts_utc
    completion$affected_instrument_ids <- valuation$valuation_stop_instruments
  }
  ids <- completion$affected_instrument_ids
  ids <- ids[!is.na(ids)]
  shown <- ledgr_clip_text(ledgr_result_id_labels(utils::head(ids, 3L)), max(10L, width - 18L))
  shown <- paste(shown, collapse = ", ")
  if (length(ids) > 3L) shown <- sprintf("%s and %d more", shown, length(ids) - 3L)
  stop <- ledgr_result_stop(completion, shown)
  if (is.null(stop)) return(NULL)
  at <- completion$affected_exposure_ts_utc
  timed <- length(at) == 1L && !is.na(at) && !identical(stop$sentence, "The run stopped before completion")
  c("", if (timed) sprintf("%s on %s.", stop$heading, ledgr_display_time(at)),
    ledgr_wrap_text(sprintf("%s (%s).", stop$sentence, completion$stop_reason), indent = "  ", width = width),
    if (identical(completion$stop_reason, "affordability_reconciliation_failed")) "Time not recorded.")
}

ledgr_financial_rows <- function(values, units, indent = "", withheld = NULL, sharpe_digits = 2L,
                                 unavailable = "unavailable") {
  units <- rep_len(units, length(values))
  shown <- vapply(seq_along(values), function(i) {
    value <- values[[i]]
    if (names(values)[i] %in% withheld) return("withheld")
    if (!is.finite(value)) return(if (units[i] == "ratio") "N/A" else unavailable)
    unit <- units[i]
    limit <- switch(unit, "%" = 1e10, "$" = 1e12, count = Inf, ratio = 1e8)
    if (abs(value) >= limit) {
      parts <- strsplit(sprintf("%.2e", value), "e", fixed = TRUE)[[1L]]
      exponent <- as.integer(parts[[2L]]) + if (unit == "%") 2L else 0L
      return(sprintf("%s%se%+03d%s", if (unit == "$") "$" else "", parts[[1L]],
        exponent, if (unit == "%") "%" else ""))
    }
    switch(unit,
      "$" = paste0("$", formatC(value, format = "f", digits = 2L, big.mark = ",", decimal.mark = ".")),
      "%" = sprintf("%.2f%%", value * 100),
      ratio = sprintf("%.*f", sharpe_digits, value),
      count = ledgr_display_quantity(value))
  }, character(1))
  before <- sub("\\..*$", "", shown)
  position <- max(7L, nchar(before[is.finite(values)]))
  padding <- pmax(0L, position - nchar(before))
  missing <- grepl("^(withheld|unavailable|N/A)($| )", shown)
  labels <- sub(" .*", "", shown[missing])
  padding[missing] <- pmax(0L, position + nchar(".00%") - nchar(labels))
  label_width <- if (nzchar(indent)) 25L else 19L
  if (any(missing)) label_width <- max(label_width, ledgr_text_width(names(values)))
  paste0(indent, ledgr_pad_text(names(values), label_width),
    strrep(" ", padding + 1L), shown)
}

ledgr_print_capital <- function(capital, indent = "") {
  ledgr_financial_rows(c(
    if (!isTRUE(capital$opening_cash == capital$initial_equity)) c("Opening Cash" = capital$opening_cash),
    "Initial Equity" = capital$initial_equity, "Final Equity" = capital$final_equity
  ), "$", indent)
}

ledgr_result_economic_lines <- function(actions) {
  c(switch(actions$corporate_action_fidelity,
      none = "Corporate actions supplied. None affected a held instrument.",
      modeled = "Economic events modeled. Configured settlement conventions were exercised.",
      unsupported = ledgr_corporate_action_unsupported_line),
    if (!identical(actions$price_basis, "undeclared")) sprintf("Price basis %s.",
      ledgr_price_basis_display(actions$price_basis, actions$price_basis_default)))
}

ledgr_result_data_limitations <- function(completion, valuation, actions, width) {
  supplied <- !identical(actions$corporate_action_fidelity, "not_supplied")
  adjustments <- ledgr_unknown_price_adjustment_lines(actions)
  basis <- ledgr_point_in_time_basis(valuation)
  terminal_stop <- any(c(completion$stop_reason, valuation$valuation_stop_reason) %in%
    c("terminal_mark_unavailable", "terminal_settlement_unsupported"))
  lines <- c(if (!supplied) ledgr_no_economic_events_line(terminal_stop), adjustments,
    if (identical(valuation$valuation_state, "not_applicable")) ledgr_corporate_action_knowledge_line(actions),
    if (!is.null(basis$assumed)) paste("Assumption-backed facts:", basis$assumed),
    if (!supplied || length(adjustments)) c("", ledgr_price_data_reminder))
  if (length(lines)) {
    c("", "Data limitations", ledgr_wrap_text(ifelse(nzchar(lines), paste0("  ", lines), ""),
      indent = "  ", width = width))
  }
}

ledgr_result_warnings <- function(completion, valuation, actions, width, indent = "",
                                  economic = ledgr_result_economic_lines(actions)) {
  ledgr_backtest_overview_disclosures(paste0(indent, c(
    if (ledgr_summary_prefix_only(completion)) "Annualized metrics withheld because the run is incomplete.",
    ledgr_cash_refusal_line(completion),
    economic,
    ledgr_backtest_action_refusals(actions),
    if (isTRUE(valuation$stale_instruments > 0L)) {
      marks <- valuation
      marks$valuation_state <- "stale"
      marks$valuation_stop_reason <- NA_character_
      ledgr_valuation_headline(marks)
    },
    if (isTRUE(valuation$frozen_instruments > 0L)) {
      marks <- valuation
      marks$valuation_state <- "frozen"
      marks$valuation_stop_reason <- NA_character_
      ledgr_valuation_headline(marks)
    }
  ), recycle0 = TRUE), width)
}

#' @rdname summary.ledgr_backtest
#' @export
print.ledgr_backtest_summary <- function(x, ...) {
  computed <- x$metrics
  computed_context <- ledgr_metric_context(computed)
  completion <- x$completion
  valuation <- x$valuation
  corporate_actions <- x$actions
  width <- ledgr_display_width()
  prefix <- ledgr_summary_prefix_only(completion)
  assumptions <- ledgr_result_assumption_report(valuation, corporate_actions)
  economic <- ledgr_result_economic_lines(corporate_actions)
  economic_warning <- economic == ledgr_corporate_action_unsupported_line
  warnings <- ledgr_result_warnings(completion, valuation, corporate_actions, width, "  ",
    economic[economic_warning])
  annualization <- sub(" [(]default[)][)]$", ", default)", ledgr_metric_summary_annualization_display(computed_context))
  rows <- function(values, units, withheld = NULL, unavailable = "unavailable") {
    ledgr_wrap_text(ledgr_financial_rows(values, units, "  ", withheld, sharpe_digits = 3L,
      unavailable = unavailable), indent = "    ", width = width)
  }
  cat(c(ledgr_backtest_overview_header(x$run_id, completion, width),
    ledgr_result_window(completion, completion$achieved_start_utc, completion$achieved_end_utc, width),
    ledgr_result_stop_block(completion, width, valuation),
    ledgr_wrap_text(ledgr_result_assumption_headline(assumptions$kinds), indent = "  ", width = width),
    if (length(assumptions$details)) c("Assumption details:",
      ledgr_wrap_text(assumptions$details, indent = "    ", width = width)),
    "", if (prefix && !is.na(completion$achieved_end_utc)) "Performance through last valuation" else "Performance",
    ledgr_print_capital(x$capital, "  "), "",
    rows(c("Total Return" = computed$total_return, "Annualized Return" = computed$annualized_return,
      "Max Drawdown" = computed$max_drawdown), "%", if (prefix) "Annualized Return"),
    "", "Risk",
    rows(c("Annualized Volatility" = computed$volatility, "Sharpe Ratio" = computed$sharpe_ratio,
      "Risk-Free Rate" = computed_context$risk_free_rate$annual_rate),
      c("%", "ratio", "%"), if (prefix) c("Annualized Volatility", "Sharpe Ratio")),
    if (!is.null(computed_context$risk_free_rate$label)) {
      ledgr_wrap_text(paste("  Risk-free rate basis:", computed_context$risk_free_rate$label),
        indent = "    ", width = width)
    },
    "", "Trading", rows(c("Closed Trades" = computed$n_trades, "Win Rate" = computed$win_rate,
      "Average Trade" = computed$avg_trade), c("count", "%", "$"),
      unavailable = if (computed$n_trades == 0L) "unavailable (no closed trades)" else "unavailable"),
    "", "Exposure", rows(c("Time in Market" = computed$time_in_market,
      "Final Invested Exposure" = x$sizing$final_actual_invested_exposure), "%"),
    "", "Execution", paste("  Execution Clock:", x$execution_timing$execution_clock),
    ledgr_wrap_text(paste0("  ", ledgr_quantity_step_describe(x$quantity_step)), indent = "    ", width = width),
    "", ledgr_wrap_text(paste("Annualization:", annualization), indent = "  ", width = width),
    ledgr_wrap_text(economic[!economic_warning], indent = "  ", width = width),
    if (length(warnings) || nrow(x$warmup) || x$off_session_bars > 0L) c("", "Warnings", warnings)
  ), sep = "\n")
  ledgr_print_warmup_diagnostics(x$warmup)
  off_session <- x$off_session_bars
  if (off_session > 0L) {
    cat(ledgr_wrap_text(sprintf(
      "Off-session bars: %d sealed bar%s in the snapshot on no declared session close, not a pulse of this run; see ledgr_snapshot_quarantine().\n",
      off_session, if (off_session == 1L) "" else "s"
    ), indent = "    ", width = width), sep = "\n")
  }
  cat(c(ledgr_cash_refusal_hint(completion, width),
    ledgr_result_data_limitations(completion, valuation, corporate_actions, width), "", "Further details:",
    '  summary(bt, what = "completion")',
    if (!identical(valuation$valuation_state, "not_applicable")) ledgr_wrap_text(
      '  summary(bt, what = "valuation") - prices and history policy', indent = "    ", width = width),
    '  summary(bt, what = "actions")', '  summary(bt, what = "sizing")',
    '  ledgr_results(bt, "diagnostics")',
    ledgr_wrap_text("  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule",
      indent = "    ", width = width)
  ), sep = "\n")
  invisible(x)
}

ledgr_empty_warmup_diagnostics <- function() {
  out <- tibble::tibble(
    feature_id = character(),
    instrument_id = character(),
    required_bars = integer(),
    stable_after = integer(),
    available_bars = integer()
  )
  class(out) <- unique(c("ledgr_warmup_diagnostics", class(out)))
  out
}

ledgr_warmup_diagnostics_from_counts <- function(feature_contracts, bar_counts) {
  if (!is.data.frame(feature_contracts) || nrow(feature_contracts) == 0L ||
    !is.data.frame(bar_counts) || nrow(bar_counts) == 0L) {
    return(ledgr_empty_warmup_diagnostics())
  }

  required_cols <- c("feature_id", "required_bars", "stable_after")
  if (!all(required_cols %in% names(feature_contracts))) {
    rlang::abort("`feature_contracts` must include feature_id, required_bars, and stable_after.", class = "ledgr_invalid_args")
  }
  if (!all(c("instrument_id", "available_bars") %in% names(bar_counts))) {
    rlang::abort("`bar_counts` must include instrument_id and available_bars.", class = "ledgr_invalid_args")
  }

  feature_idx <- rep(seq_len(nrow(feature_contracts)), each = nrow(bar_counts))
  count_idx <- rep(seq_len(nrow(bar_counts)), times = nrow(feature_contracts))
  pairs <- data.frame(
    feature_contracts[feature_idx, required_cols, drop = FALSE],
    bar_counts[count_idx, c("instrument_id", "available_bars"), drop = FALSE],
    row.names = NULL,
    stringsAsFactors = FALSE
  )
  pairs$required_bars <- as.integer(pairs$required_bars)
  pairs$stable_after <- as.integer(pairs$stable_after)
  pairs$available_bars <- as.integer(pairs$available_bars)
  needed_bars <- pairs$stable_after
  out <- pairs[pairs$available_bars < needed_bars, , drop = FALSE]
  if (nrow(out) == 0L) {
    return(ledgr_empty_warmup_diagnostics())
  }
  out <- out[order(out$instrument_id, out$feature_id), , drop = FALSE]
  out <- tibble::as_tibble(out[, c("feature_id", "instrument_id", "required_bars", "stable_after", "available_bars"), drop = FALSE])
  class(out) <- unique(c("ledgr_warmup_diagnostics", class(out)))
  out
}

ledgr_feature_contracts_from_backtest_config <- function(bt) {
  cfg <- bt$config
  feats <- cfg$features
  if (is.null(feats) || !isTRUE(feats$enabled) || !is.list(feats$defs) || length(feats$defs) == 0L) {
    return(tibble::tibble(feature_id = character(), required_bars = integer(), stable_after = integer()))
  }
  rows <- lapply(feats$defs, function(def) {
    feature_id <- def$id
    if (is.null(feature_id)) feature_id <- def$name
    if (is.null(feature_id) || !is.character(feature_id) || length(feature_id) != 1L || is.na(feature_id) || !nzchar(feature_id)) {
      return(NULL)
    }
    required_bars <- def$requires_bars
    stable_after <- def$stable_after
    if (is.null(stable_after)) stable_after <- required_bars
    if (is.null(required_bars) || is.null(stable_after)) {
      return(NULL)
    }
    data.frame(
      feature_id = feature_id,
      required_bars = as.integer(required_bars),
      stable_after = as.integer(stable_after),
      stringsAsFactors = FALSE
    )
  })
  rows <- Filter(Negate(is.null), rows)
  if (length(rows) == 0L) {
    return(tibble::tibble(feature_id = character(), required_bars = integer(), stable_after = integer()))
  }
  tibble::as_tibble(do.call(rbind, rows))
}

ledgr_backtest_bar_counts <- function(bt, con = NULL) {
  cfg <- bt$config
  instrument_ids <- cfg$universe$instrument_ids
  if (!is.character(instrument_ids) || length(instrument_ids) == 0L) {
    return(tibble::tibble(instrument_id = character(), available_bars = integer()))
  }

  snapshot_id <- cfg$data$snapshot_id
  if (is.null(con)) {
    opened <- ledgr_backtest_read_connection(bt)
    on.exit(opened$close(), add = TRUE)
    con <- opened$con
  }

  con <- ledgr_backtest_ensure_snapshot(con)
  start_iso <- ledgr_normalize_ts_utc(cfg$backtest$start_ts_utc)
  end_iso <- ledgr_normalize_ts_utc(cfg$backtest$end_ts_utc)
  start_str <- sub("Z$", "", sub("T", " ", start_iso))
  end_str <- sub("Z$", "", sub("T", " ", end_iso))
  ids_sql <- paste(DBI::dbQuoteString(con, instrument_ids), collapse = ", ")
  counts <- DBI::dbGetQuery(
    con,
    paste0(
      "SELECT instrument_id, COUNT(*) AS available_bars ",
      ledgr_sql(con, "FROM {source}snapshot_bars "),
      "WHERE snapshot_id = ? AND instrument_id IN (", ids_sql, ") ",
      "AND ts_utc >= CAST(? AS TIMESTAMP) AND ts_utc <= CAST(? AS TIMESTAMP) ",
      "GROUP BY instrument_id"
    ),
    params = list(snapshot_id, start_str, end_str)
  )

  out <- data.frame(instrument_id = instrument_ids, stringsAsFactors = FALSE)
  idx <- match(out$instrument_id, as.character(counts$instrument_id))
  out$available_bars <- ifelse(is.na(idx), 0L, as.integer(counts$available_bars[idx]))
  tibble::as_tibble(out)
}

ledgr_backtest_warmup_diagnostics <- function(bt, con = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  feature_contracts <- ledgr_feature_contracts_from_backtest_config(bt)
  if (nrow(feature_contracts) == 0L) {
    return(ledgr_empty_warmup_diagnostics())
  }
  opened <- NULL
  query_con <- con
  if (is.null(query_con) || !DBI::dbIsValid(query_con)) {
    opened <- ledgr_backtest_read_connection(bt)
    query_con <- opened$con
    on.exit(opened$close(), add = TRUE)
  }
  bar_counts <- ledgr_backtest_bar_counts(bt, con = query_con)
  ledgr_warmup_diagnostics_from_counts(feature_contracts, bar_counts)
}

ledgr_print_warmup_diagnostics <- function(diagnostics, max_rows = 5L) {
  if (!inherits(diagnostics, "ledgr_warmup_diagnostics") || nrow(diagnostics) == 0L) {
    return(invisible(FALSE))
  }
  cat("\nWarmup Diagnostics:\n")
  shown <- utils::head(diagnostics, max_rows)
  for (i in seq_len(nrow(shown))) {
    stable_note <- ""
    if (!identical(shown$stable_after[[i]], shown$required_bars[[i]])) {
      stable_note <- sprintf(", stable after %d", shown$stable_after[[i]])
    }
    cat(sprintf(
      "  Feature `%s` for `%s` never became usable: required bars %d%s, available bars %d.\n",
      shown$feature_id[[i]],
      shown$instrument_id[[i]],
      shown$required_bars[[i]],
      stable_note,
      shown$available_bars[[i]]
    ))
  }
  remaining <- nrow(diagnostics) - nrow(shown)
  if (remaining > 0L) {
    cat(sprintf("  ... %d more warmup diagnostics omitted.\n", remaining))
  }
  invisible(TRUE)
}

#' Extract tidy backtest tables
#'
#' @param x A `ledgr_backtest` object.
#' @param what Result table to extract: `"equity"`, `"returns"`, `"fills"`,
#'   `"trades"`, `"ledger"`, `"diagnostics"`, `"availability"` or `"reconciliation"`.
#' @param ... Must be empty.
#' @return A tibble with the requested result table.
#' @details
#' See [ledgr_results()] for the columns and verification requirements.
#' `"equity"`, `"returns"`, `"fills"`, `"trades"` and `"availability"` lead
#' with `run_id`, the run's ID as character, also on zero rows; the other
#' tables already carry it. A bind of several runs' tables keeps each run.
#' `c("run_id", "diagnostic_seq")` joins a `"reconciliation"` row to its own
#' reconciliation marker in `"diagnostics"`, not to decisions or executions.
#' For the cash at a decision, match the reconciliation `ts_utc` to the
#' decision time: an explanation's `ts_utc` or an execution row's
#' `decision_ts_utc`.
#'
#' `what = "fills"` returns execution fill rows, including opening and closing
#' actions. Fill rows include execution `side`, absolute `qty`, `price`, `fee`,
#' derived `action`, and `realized_pnl`. Opening fills have `action = "OPEN"`
#' and do not count as closed trades.
#'
#' `what = "trades"` returns closed trade rows only. This table has the same
#' zero-row schema as fills, but only rows with `action = "CLOSE"` are present.
#' It is the source for `n_trades`, `win_rate`, and `avg_trade`.
#'
#' `what = "equity"` returns the public equity curve used for return,
#' drawdown, volatility, and exposure metrics. Open positions can affect equity
#' through `positions_value` even when there are zero closed trade rows. The
#' final equity used by prints and comparisons is the last row of this table.
#'
#' `what = "returns"` returns the public equity curve as return evidence with
#' columns `run_id`, `ts_utc`, `equity`, and `period_return`. The first period
#' return is `NA_real_`; later rows use the same adjacent-equity return formula
#' as ledgr-owned metrics and retained sweep returns.
#'
#' `what = "ledger"` returns the complete ordered typed accounting table. Its
#' common columns identify the event and execution terms; `cash_delta` and
#' `position_delta` are the published effects; `source` and `source_fact_id`
#' identify non-fill postings; and the remaining columns hold typed
#' corporate-action and disposition evidence. Fields that do not apply to an
#' event kind are typed missing values. The table is the direct `SELECT *`
#' ledger surface. Amounts and quantities are typed columns.
#'
#' `ledgr_results()` does not support `what = "metrics"`. Metrics are derived
#' from the public result tables; use `summary(bt)` for printed interpretation
#' or `ledgr_compute_metrics(bt)` for a named list.
#' `ledgr_results()` also does not support `what = "features"`; inspect feature
#' values at pulse time with `ledgr_pulse_snapshot()` and
#' `ledgr_pulse_features()` or `ledgr_pulse_wide()`.
#'
#' @section Articles:
#' Metrics and accounting:
#' `vignette("metrics-and-accounting", package = "ledgr")`
#' `system.file("doc", "metrics-and-accounting.html", package = "ledgr")`
#' Availability and durable explanations:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(
#'   snapshot, strategy,
#'   opening = ledgr_opening(cash = 1000),
#'   cost_model = ledgr_cost_zero()
#' )
#' bt <- ledgr_run(exp)
#' tibble::as_tibble(bt, what = "trades")
#' tibble::as_tibble(bt, what = "returns")
#' tibble::as_tibble(bt, what = "equity")
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
as_tibble.ledgr_backtest <- function(x, what = "equity", ...) {
  rlang::check_dots_empty()
  if (!inherits(x, "ledgr_backtest")) {
    rlang::abort("`x` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }

  what <- ledgr_match_result_table(what)
  release_validation <- ledgr_backtest_diagnostic_validation_scope(x)
  on.exit(release_validation(), add = TRUE)
  opened <- ledgr_backtest_read_connection(x)
  con <- opened$con
  on.exit(opened$close(), add = TRUE)

  switch(
    what,
    equity = ledgr_result_with_run_id(ledgr_compute_equity_curve_impl(x, con = con), x$run_id),
    returns = ledgr_result_with_run_id(ledgr_backtest_returns(con, x$run_id), x$run_id),
    fills = ledgr_result_with_run_id(ledgr_extract_fills_impl(x, con = con), x$run_id),
    trades = ledgr_result_with_run_id(ledgr_extract_trades(x, con = con), x$run_id),
    diagnostics = {
      con <- ledgr_backtest_ensure_snapshot(con)
      ledgr_backtest_diagnostics(con, x$run_id)
    },
    reconciliation = {
      con <- ledgr_backtest_ensure_snapshot(con)
      tibble::as_tibble(ledgr_diagnostic_require_coverage(con, x$run_id, reconciliation = TRUE))
    },
    availability = ledgr_result_with_run_id(ledgr_backtest_availability(x, con), x$run_id),
    ledger = tibble::as_tibble(
      DBI::dbGetQuery(
        con,
        ledgr_sql(con, "
        SELECT *
        FROM {run}ledger_events
        WHERE run_id = ?
        ORDER BY event_seq
        "),
        params = list(x$run_id)
      )
    )
  )
}

# Maintainer decision M1 (Cut 58): equity, returns, fills, trades and
# availability lead with the run's ID, added here at the shared boundary of
# ledgr_results() and as_tibble() from the handle, without a read. Internal
# producers keep their own columns.
ledgr_result_with_run_id <- function(table, run_id) {
  columns <- c(list(run_id = rep.int(as.character(run_id), nrow(table))), as.list(table))
  out <- tibble::new_tibble(columns, nrow = nrow(table))
  class(out) <- class(table)
  out
}

#' Extract ledgr result tables
#'
#' Package-prefixed convenience wrapper around `tibble::as_tibble()` for
#' backtest result tables.
#'
#' The returned object is tibble-compatible. Its print method may compact
#' all-midnight UTC timestamps for EOD output according to
#' `options(ledgr.print_ts_utc)`, but programmatic access keeps `ts_utc` as
#' POSIXct UTC.
#'
#' `what = "fills"` returns execution fill rows, including opening and closing
#' actions. Fill rows include execution `side`, absolute `qty`, `price`, `fee`,
#' derived `action`, and `realized_pnl`. Opening fills have `action = "OPEN"`
#' and do not count as closed trades.
#'
#' `what = "trades"` returns closed trade rows only. This table has the same
#' zero-row schema as fills, but only rows with `action = "CLOSE"` are present.
#' It is the source for `n_trades`, `win_rate`, and `avg_trade`.
#'
#' `what = "equity"` returns the public equity curve used for return,
#' drawdown, volatility, and exposure metrics. Open positions can affect equity
#' through `positions_value` even when there are zero closed trade rows. The
#' final equity used by prints and comparisons is the last row of this table.
#'
#' `what = "returns"` returns the public equity curve as return evidence with
#' columns `run_id`, `ts_utc`, `equity`, and `period_return`. The first period
#' return is `NA_real_`; later rows use the same adjacent-equity return formula
#' as ledgr-owned metrics and retained sweep returns.
#'
#' `"equity"`, `"returns"`, `"fills"`, `"trades"` and `"availability"` lead
#' with `run_id`, the run's ID as character, also on zero rows, so a bind of
#' several runs' tables keeps each run. Ledger, diagnostics and
#' reconciliation already carry it.
#'
#' `what = "ledger"` returns the complete ordered typed accounting table. Its
#' common columns identify the event and execution terms; `cash_delta` and
#' `position_delta` are the published effects; `source` and `source_fact_id`
#' identify non-fill postings; and the remaining columns hold typed
#' corporate-action and disposition evidence. Fields that do not apply to an
#' event kind are typed missing values. The table is the direct `SELECT *`
#' ledger surface. Amounts and quantities are typed columns.
#'
#' `what = "diagnostics"` returns the ordered decision, risk, execution,
#' reconciliation and stop trace. `feature_identity` and `detail` are lists
#' of records. `NULL` means absent, `list()` explicitly empty. Each
#' reconciliation marker has `NULL` detail. Read `what = "reconciliation"`
#' for the six recorded cash and gross exposure amounts and their basis.
#' The rows follow diagnostic sequence and omit pulses with no reconciliation.
#' `c("run_id", "diagnostic_seq")` joins each row to its reconciliation
#' marker in the diagnostics, not to a decision or execution row. For the
#' cash at a decision, match the reconciliation `ts_utc` to the decision
#' time: an explanation's `ts_utc` or an execution row's `decision_ts_utc`.
#' These quantities describe affordability and exposure. Use the ledger for
#' posted effects.
#' Both reads and [ledgr_run_explain()]
#' require the verified snapshot even for one decision. The ledger, equity,
#' returns and [ledgr_compute_metrics()] use stored run evidence alone.
#' Nonempty session fills and trades also need the verified calendar.
#' A structured strategy result may add
#' `intent_reason`, one non-empty character scalar; when supplied it is
#' retained once at portfolio level for that invoked pulse. Runs without such
#' evidence return the same typed zero-row schema.
#' `what = "availability"` reconstructs the per-pulse availability plane from
#' sealed facts, the effective plan, and ledger holdings. It does not execute
#' strategy code or invent targets.
#'
#' `ledgr_results()` does not support `what = "metrics"`. Metrics are derived
#' from the public result tables; use `summary(bt)` for printed interpretation
#' or `ledgr_compute_metrics(bt)` for a named list.
#' `ledgr_results()` also does not support `what = "features"`; inspect feature
#' values at pulse time with `ledgr_pulse_snapshot()` and
#' `ledgr_pulse_features()` or `ledgr_pulse_wide()`.
#'
#' @section Articles:
#' Metrics and accounting:
#' `vignette("metrics-and-accounting", package = "ledgr")`
#' `system.file("doc", "metrics-and-accounting.html", package = "ledgr")`
#' Availability and durable explanations:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#'
#' @param bt A `ledgr_backtest` object.
#' @param what Result table to extract: `"equity"`, `"returns"`, `"fills"`,
#'   `"trades"`, `"ledger"`, `"diagnostics"`, `"availability"` or `"reconciliation"`.
#' @return A ledgr result table, which is a classed tibble with the requested
#'   result columns.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(
#'   snapshot, strategy,
#'   opening = ledgr_opening(cash = 1000),
#'   cost_model = ledgr_cost_zero()
#' )
#' bt <- ledgr_run(exp)
#' ledgr_results(bt, what = "trades")
#' ledgr_results(bt, what = "returns")
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_results <- function(bt, what = c(
    "equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability", "reconciliation"
)) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  release_validation <- ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_validation(), add = TRUE)
  what <- ledgr_match_result_table(what)
  ledgr_result_table(tibble::as_tibble(bt, what = what), what = what)
}

ledgr_match_result_table <- function(what) {
  choices <- c("equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability", "reconciliation")
  if (length(what) > 1L) {
    return(match.arg(what, choices))
  }
  if (!is.character(what) || length(what) != 1L || is.na(what) || !nzchar(what)) {
    rlang::abort(
      "`what` must be one of: equity, returns, fills, trades, ledger, diagnostics, availability, reconciliation.",
      class = "ledgr_invalid_result_table"
    )
  }
  if (identical(what, "metrics")) {
    rlang::abort(
      "`ledgr_results()` does not support `what = \"metrics\"`. Use `summary(bt)` for printed interpretation or `ledgr_compute_metrics(bt)` for a named list.",
      class = "ledgr_invalid_result_table"
    )
  }
  if (identical(what, "features")) {
    rlang::abort(
      "`ledgr_results()` does not support `what = \"features\"`. Feature values are pulse-time data; inspect them with `ledgr_pulse_snapshot()` and `ledgr_pulse_features()` or `ledgr_pulse_wide()`.",
      class = "ledgr_invalid_result_table"
    )
  }
  if (!(what %in% choices)) {
    rlang::abort(
      sprintf("Unknown ledgr result table `%s`. Use one of: %s.", what, paste(choices, collapse = ", ")),
      class = "ledgr_invalid_result_table"
    )
  }
  what
}
