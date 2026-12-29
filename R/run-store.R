ledgr_run_private_fields <- c(
  "config_binding", "config_schedule_hash", "versions_binding", "timing_type",
  "availability_active", "provider_version", "execution_timing_version",
  "schedule_type", "schedule_version", "schedule_day", "schedule_text", "schedule_dates"
)

ledgr_run_store_open <- function(db_path) {
  if (!is.character(db_path) || length(db_path) != 1 || is.na(db_path) || !nzchar(db_path)) {
    rlang::abort("`db_path` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  if (identical(db_path, ":memory:")) {
    rlang::abort("`db_path` cannot be ':memory:' for experiment-store discovery.", class = "ledgr_invalid_args")
  }
  if (!file.exists(db_path)) {
    rlang::abort(sprintf("DuckDB file does not exist: %s", db_path), class = "ledgr_db_not_found")
  }

  held <- ledgr_held_store(db_path)
  if (!is.null(held)) {
    ledgr_store_assert_current(held, db_path)
    return(list(con = held, drv = NULL, borrowed = TRUE))
  }
  opened <- ledgr_store_open(db_path, mode = "open")
  attr(opened$con, "ledgr_duckdb_drv") <- opened$drv
  opened
}

ledgr_run_store_snapshot_path <- function(snapshot, arg = "snapshot") {
  if (!inherits(snapshot, "ledgr_snapshot")) {
    if (is.character(snapshot) && length(snapshot) == 1L && !is.na(snapshot) && nzchar(snapshot)) {
      rlang::abort(
        sprintf(
          "`%s` must be a ledgr_snapshot object in v0.1.7. Resume from a DuckDB file with ledgr_snapshot_open(db_path, snapshot_id), then call this API with the snapshot.",
          arg
        ),
        class = "ledgr_snapshot_required"
      )
    }
    rlang::abort(
      sprintf("`%s` must be a ledgr_snapshot object.", arg),
      class = "ledgr_invalid_args"
    )
  }
  db_path <- snapshot$db_path
  if (!is.character(db_path) || length(db_path) != 1L || is.na(db_path) || !nzchar(db_path)) {
    rlang::abort("`snapshot$db_path` must be a non-empty character scalar.", class = "ledgr_invalid_snapshot")
  }
  if (!is.character(snapshot$snapshot_id) || length(snapshot$snapshot_id) != 1L ||
    is.na(snapshot$snapshot_id) || !nzchar(snapshot$snapshot_id)) {
    rlang::abort("`snapshot$snapshot_id` must be a non-empty character scalar.", class = "ledgr_invalid_snapshot")
  }
  if (identical(db_path, ":memory:")) {
    rlang::abort(
      "Snapshot-first experiment-store APIs require a durable DuckDB file, not ':memory:'.",
      class = "ledgr_invalid_snapshot"
    )
  }
  db_path
}

ledgr_run_store_snapshot_id <- function(snapshot) {
  snapshot$snapshot_id
}

ledgr_run_store_close <- function(opened) {
  # A borrowed connection is checkpointed but stays open for its holder.
  if (is.list(opened) && isTRUE(opened$borrowed)) {
    ledgr_checkpoint_duckdb(opened$con)
    return(invisible(TRUE))
  }
  if (is.list(opened) && !is.null(opened$con) && DBI::dbIsValid(opened$con)) {
    ledgr_checkpoint_duckdb(opened$con)
  }
  if (is.list(opened)) ledgr_close_duckdb(opened$con, opened$drv)
  invisible(TRUE)
}

ledgr_run_store_fetch <- function(con, include_archived = FALSE, run_id = NULL, snapshot_id = NULL) {
  ledgr_store_assert_current(con)
  quote_string <- function(x) {
    as.character(DBI::dbQuoteString(con, as.character(x)))
  }
  quote_values <- function(x) {
    paste(vapply(x, quote_string, character(1)), collapse = ", ")
  }

  where <- character()
  if (!isTRUE(include_archived)) {
    where <- c(where, "COALESCE(r.archived, FALSE) = FALSE")
  }
  if (!is.null(run_id)) {
    where <- c(where, if (length(run_id)) sprintf("r.run_id IN (%s)", quote_values(run_id)) else "FALSE")
  }
  if (!is.null(snapshot_id)) {
    where <- c(where, sprintf("r.snapshot_id = %s", quote_string(snapshot_id)))
  }
  where_sql <- if (length(where) > 0L) paste("WHERE", paste(where, collapse = " AND ")) else ""
  sql <- sprintf(
    ledgr_sql(con, paste(
      "SELECT r.*, s.status AS header_status, s.snapshot_hash AS header_root",
      "FROM {run}runs r LEFT JOIN {run}snapshots s",
      "ON r.snapshot_source = 'embedded' AND s.snapshot_id = r.snapshot_id",
      "%s ORDER BY r.created_at_utc, r.run_id"
    ), format = TRUE),
    where_sql
  )
  out <- DBI::dbGetQuery(con, sql)
  if (!"run_id" %in% names(out)) {
    out$run_id <- character(nrow(out))
  }

  ensure_col <- function(name, value = NA) {
    if (!name %in% names(out)) {
      out[[name]] <<- rep(value, nrow(out))
    }
  }
  canonical_cols <- c(
    "run_id", "label", "snapshot_id", "snapshot_hash", "created_at_utc",
    "status", "archived", "archived_at_utc", "archive_reason", "tags",
    "reproducibility_level", "strategy_type", "strategy_source_hash",
    "strategy_source_capture_method",
    "strategy_params_hash", "strategy_schedule", "schedule_hash",
    "ledgr_version", "R_version",
    "config_hash",
    "feature_set_hash",
    "elapsed_sec", "pulse_count", "decision_pulse_count",
    "scheduled_skip_count", "error_msg", "final_equity", "max_drawdown",
    "total_return", "n_trades", "schema_version", ledgr_run_private_fields
  )

  ensure_col("tags", NA_character_)
  for (col in setdiff(canonical_cols, names(out))) {
    ensure_col(col, NA)
  }
  # Compare only the immutable discovery projection. In particular this
  # must not read configuration, code, parameter nodes or metric records.
  agree <- !is.na(out$config_binding) & nzchar(out$config_binding) & !is.na(out$config_snapshot_id) & !is.na(out$config_snapshot_hash) &
    out$config_snapshot_id == out$snapshot_id & out$config_snapshot_hash == out$snapshot_hash
  out$snapshot_evidence_invalid <- !agree | ifelse(out$snapshot_source == "external", NA,
    is.na(out$header_status) | out$header_status != "SEALED" |
    is.na(out$header_root) | out$header_root != out$snapshot_hash)
  canonical_cols <- c(canonical_cols, "snapshot_source", "snapshot_evidence_invalid")
  out$archived[is.na(out$archived)] <- FALSE
  out$n_trades <- rep(0L, nrow(out))

  run_ids <- unique(as.character(out$run_id))
  if (length(run_ids) > 0L) {
    run_id_sql <- quote_values(run_ids)

    tags <- DBI::dbGetQuery(
      con,
      sprintf(
        ledgr_sql(con, "SELECT run_id, tag FROM {run}run_tags WHERE run_id IN (%s) ORDER BY run_id, tag", format = TRUE),
        run_id_sql
      )
    )
    if (nrow(tags) > 0L) {
      tags_split <- split(as.character(tags$tag), as.character(tags$run_id))
      out$tags <- vapply(
        as.character(out$run_id),
        function(id) {
          if (!id %in% names(tags_split)) return(NA_character_)
          paste(tags_split[[id]], collapse = ", ")
        },
        character(1)
      )
    }

    prov_cols <- c(
      "run_id", "reproducibility_level", "strategy_type",
      "strategy_source_hash", "strategy_source_capture_method",
      "strategy_params_hash", "schedule_type", "schedule_version", "schedule_day",
      "schedule_text", "schedule_dates", "schedule_hash", "ledgr_version",
      "R_version", "versions_binding"
    )
    provenance <- DBI::dbGetQuery(
      con,
      sprintf(
        ledgr_sql(con, "SELECT %s FROM {run}run_provenance WHERE run_id IN (%s)", format = TRUE),
        paste(prov_cols, collapse = ", "),
        run_id_sql
      )
    )
    prov_idx <- match(as.character(out$run_id), as.character(provenance$run_id))
    for (col in setdiff(prov_cols, "run_id")) {
      out[[col]] <- provenance[[col]][prov_idx]
    }

    telem_cols <- c(
      "run_id", "elapsed_sec", "pulse_count",
      "decision_pulse_count", "scheduled_skip_count"
    )
    telemetry <- DBI::dbGetQuery(
      con,
      sprintf(
        ledgr_sql(con, "SELECT %s FROM {run}run_telemetry WHERE run_id IN (%s)", format = TRUE),
        paste(telem_cols, collapse = ", "),
        run_id_sql
      )
    )
    telem_idx <- match(as.character(out$run_id), as.character(telemetry$run_id))
    for (col in setdiff(telem_cols, "run_id")) {
      out[[col]] <- telemetry[[col]][telem_idx]
    }

    # Return one row per run, including for long equity histories.
    equity_stats <- DBI::dbGetQuery(con, sprintf(ledgr_sql(con, paste(
      "WITH curve AS (SELECT run_id, ts_utc, equity, max(equity) OVER",
      "(PARTITION BY run_id ORDER BY ts_utc ROWS UNBOUNDED PRECEDING) AS peak",
      "FROM {run}equity_curve WHERE run_id IN (%s))",
      "SELECT run_id, first(equity ORDER BY ts_utc) AS first_equity,",
      "last(equity ORDER BY ts_utc) AS final_equity,",
      "min(equity / nullif(peak, 0) - 1) AS max_drawdown FROM curve GROUP BY run_id"
    ), format = TRUE), run_id_sql))
    if (nrow(equity_stats) > 0L) {
      eq_idx <- match(out$run_id, equity_stats$run_id)
      out$final_equity <- equity_stats$final_equity[eq_idx]
      out$max_drawdown <- equity_stats$max_drawdown[eq_idx]
      out$total_return <- ifelse(
        is.na(equity_stats$first_equity[eq_idx]) | equity_stats$first_equity[eq_idx] == 0,
        NA_real_,
        out$final_equity / equity_stats$first_equity[eq_idx] - 1
      )
    }
  }

  if ("created_at_utc" %in% names(out)) {
    out$created_at_utc <- vapply(out$created_at_utc, ledgr_run_store_format_ts, character(1))
  }
  if ("archived_at_utc" %in% names(out)) {
    out$archived_at_utc <- vapply(out$archived_at_utc, ledgr_run_store_format_ts, character(1))
  }
  if ("archived" %in% names(out)) out$archived <- as.logical(out$archived)
  if ("pulse_count" %in% names(out)) out$pulse_count <- as.integer(out$pulse_count)
  if ("decision_pulse_count" %in% names(out)) out$decision_pulse_count <- as.integer(out$decision_pulse_count)
  if ("scheduled_skip_count" %in% names(out)) out$scheduled_skip_count <- as.integer(out$scheduled_skip_count)
  if ("n_trades" %in% names(out)) out$n_trades <- as.integer(out$n_trades)
  if ("n_trades" %in% names(out)) {
    trade_stats <- ledgr_compare_runs_fill_stats(con, unique(as.character(out$run_id)))
    trade_idx <- match(as.character(out$run_id), trade_stats$run_id)
    out$n_trades <- as.integer(trade_stats$n_trades[trade_idx])
    out$n_trades[is.na(out$n_trades)] <- 0L
  }
  out <- out[, canonical_cols, drop = FALSE]
  tibble::as_tibble(out)
}

ledgr_run_store_format_ts <- function(x) {
  if (is.null(x) || length(x) != 1L || is.na(x)) return(NA_character_)
  ledgr_normalize_ts_utc(x)
}

ledgr_run_store_normalize_optional_text <- function(x, arg) {
  if (is.null(x)) {
    return(NA_character_)
  }
  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    rlang::abort(sprintf("`%s` must be NULL or a character scalar.", arg), class = "ledgr_invalid_args")
  }
  if (!nzchar(x)) {
    return(NA_character_)
  }
  x
}

ledgr_run_store_assert_run_exists <- function(con, run_id, snapshot_id = NULL) {
  where <- "run_id = ?"
  params <- list(run_id)
  if (!is.null(snapshot_id)) {
    where <- paste(where, "AND snapshot_id = ?")
    params <- c(params, list(snapshot_id))
  }
  row <- DBI::dbGetQuery(
    con,
    paste(ledgr_sql(con, "SELECT run_id FROM {run}runs WHERE"), where),
    params = params
  )
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
  }
  invisible(TRUE)
}

ledgr_compare_runs_fill_stats <- function(con, run_ids) {
  empty <- tibble::tibble(
    run_id = run_ids,
    n_trades = rep(0L, length(run_ids)),
    win_rate = rep(NA_real_, length(run_ids)),
    avg_trade = rep(NA_real_, length(run_ids))
  )
  if (length(run_ids) == 0L) {
    return(empty)
  }

  placeholders <- paste(rep("?", length(run_ids)), collapse = ", ")
  rows <- DBI::dbGetQuery(
    con,
    sprintf(
      ledgr_sql(con, "
      SELECT *
      FROM {run}ledger_events
      WHERE run_id IN (%s) AND event_type IN ('CASHFLOW', 'DISPOSITION', 'FILL')
      ORDER BY run_id, event_seq
      ", format = TRUE),
      placeholders
    ),
    params = as.list(run_ids)
  )
  if (nrow(rows) == 0L) {
    return(empty)
  }

  stats <- lapply(run_ids, function(run_id) {
    run_rows <- rows[rows$run_id == run_id, , drop = FALSE]
    if (nrow(run_rows) == 0L) {
      return(data.frame(run_id = run_id, n_trades = 0L, win_rate = NA_real_, avg_trade = NA_real_, stringsAsFactors = FALSE))
    }

    prepared <- ledgr_prepare_accounting_events(run_rows)
    replay <- ledgr_replay_accounting_events(prepared)
    realized <- replay$realized_close[replay$close_qty > 0]

    n_trades <- length(realized)
    data.frame(
      run_id = run_id,
      n_trades = as.integer(n_trades),
      win_rate = if (n_trades > 0L) sum(realized > 0, na.rm = TRUE) / n_trades else NA_real_,
      avg_trade = if (n_trades > 0L) mean(realized, na.rm = TRUE) else NA_real_,
      stringsAsFactors = FALSE
    )
  })

  tibble::as_tibble(do.call(rbind, stats))
}

ledgr_compare_runs_metric_stats <- function(con, run_ids, metric_kernel) {
  empty <- tibble::tibble(
    run_id = run_ids,
    annualized_return = rep(NA_real_, length(run_ids)),
    volatility = rep(NA_real_, length(run_ids)),
    sharpe_ratio = rep(NA_real_, length(run_ids)),
    time_in_market = rep(NA_real_, length(run_ids))
  )
  if (length(run_ids) == 0L) {
    return(empty)
  }

  select_cols <- c("run_id", "ts_utc", "equity", "positions_value")
  placeholders <- paste(rep("?", length(run_ids)), collapse = ", ")
  rows <- DBI::dbGetQuery(
    con,
    sprintf(
      ledgr_sql(con, "SELECT %s FROM {run}equity_curve WHERE run_id IN (%s) ORDER BY run_id, ts_utc", format = TRUE),
      paste(select_cols, collapse = ", "),
      placeholders
    ),
    params = as.list(run_ids)
  )
  if (nrow(rows) == 0L) {
    return(empty)
  }

  observed_bars_per_year <- vapply(run_ids, function(run_id) {
    run_rows <- rows[as.character(rows$run_id) == run_id, , drop = FALSE]
    if (nrow(run_rows) == 0L) return(NA_real_)
    ledgr_compare_runs_bars_per_year(run_rows$ts_utc)
  }, numeric(1))
  observed_bars_per_year <- observed_bars_per_year[is.finite(observed_bars_per_year)]
  if (length(unique(observed_bars_per_year)) > 1L) {
    rlang::abort(
      paste(
        "Cannot compare runs with mixed observed bar cadences in one comparison table.",
        "Pass run IDs with a single cadence or inspect the runs separately.",
        "A comparison table has exactly one metric_context."
      ),
      class = "ledgr_mixed_metric_cadence"
    )
  }

  comparison_context <- ledgr_metric_context_from_kernel(metric_kernel)
  ledgr_calendar_warn_if_inconsistent(
    comparison_context$calendar,
    observed_ts_utc = rows$ts_utc,
    context = "run comparison metrics"
  )

  stats <- lapply(run_ids, function(run_id) {
    run_rows <- rows[as.character(rows$run_id) == run_id, , drop = FALSE]
    if (nrow(run_rows) == 0L) {
      return(empty[match(run_id, empty$run_id), , drop = FALSE])
    }
    equity <- data.frame(equity = as.numeric(run_rows$equity))
    returns <- compute_period_returns(equity$equity)
    positions_value <- if ("positions_value" %in% names(run_rows)) as.numeric(run_rows$positions_value) else numeric(0)
    tibble::tibble(
      run_id = run_id,
      annualized_return = compute_annualized_return(equity, metric_kernel$bars_per_year),
      volatility = compute_annualized_volatility(returns, metric_kernel$bars_per_year),
      sharpe_ratio = compute_sharpe_ratio(
        returns,
        metric_kernel$bars_per_year,
        rf_period_return = metric_kernel$rf_period_return
      ),
      time_in_market = if (length(positions_value) > 0L) mean(abs(positions_value) > 1e-6) else NA_real_
    )
  })

  tibble::as_tibble(do.call(rbind, stats))
}

ledgr_compare_runs_bars_per_year <- function(ts_utc) {
  if (length(ts_utc) < 2L) return(252)
  ts <- suppressWarnings(as.POSIXct(ts_utc, tz = "UTC"))
  ts <- ts[is.finite(as.numeric(ts))]
  if (length(ts) < 2L) return(252)
  diffs <- diff(sort(ts))
  seconds <- as.numeric(diffs, units = "secs")
  seconds <- seconds[is.finite(seconds) & seconds > 0]
  if (length(seconds) == 0L) return(252)
  snap_to_frequency(stats::median(seconds))
}

ledgr_compare_runs_select <- function(rows,
                                      fill_stats,
                                      metric_stats = NULL,
                                      metric_context = NULL) {
  out <- rows
  timing <- lapply(seq_len(nrow(out)), function(i) ledgr_run_header_timing(out, i))
  out$execution_timing_version <- vapply(
    timing,
    function(x) as.integer(x$execution_timing_version),
    integer(1)
  )
  out$execution_timing_convention <- vapply(
    timing,
    function(x) as.character(x$execution_timing_convention),
    character(1)
  )
  timing_comparison <- ledgr_fill_timing_comparison(timing)
  out$n_trades <- NULL
  fill_idx <- match(out$run_id, fill_stats$run_id)
  out$n_trades <- fill_stats$n_trades[fill_idx]
  out$win_rate <- fill_stats$win_rate[fill_idx]
  out$avg_trade <- fill_stats$avg_trade[fill_idx]
  out$n_trades[is.na(out$n_trades)] <- 0L
  out$n_trades <- as.integer(out$n_trades)
  if (!is.null(metric_stats)) {
    metric_idx <- match(out$run_id, metric_stats$run_id)
    for (col in intersect(c("annualized_return", "volatility", "sharpe_ratio", "time_in_market"), names(metric_stats))) {
      out[[col]] <- metric_stats[[col]][metric_idx]
    }
  }
  cols <- c(
    "run_id",
    "label",
    "archived",
    "created_at_utc",
    "snapshot_id",
    "status",
    "final_equity",
    "total_return",
    "annualized_return",
    "volatility",
    "sharpe_ratio",
    "max_drawdown",
    "n_trades",
    "win_rate",
    "avg_trade",
    "time_in_market",
    "execution_timing_version",
    "execution_timing_convention",
    "elapsed_sec",
    "reproducibility_level",
    "strategy_source_hash",
    "strategy_params_hash",
    "config_hash",
    "snapshot_hash"
  )
  out <- out[, intersect(cols, names(out)), drop = FALSE]
  attrs <- list()
  if (!is.null(metric_context)) {
    attrs$metric_context <- metric_context
    attrs$metric_context_hash <- ledgr_metric_context_hash(metric_context)
    attrs$metric_context_version <- as.integer(metric_context$metric_context_version)
  }
  attrs$fill_timing_comparable <- isTRUE(timing_comparison$comparable)
  attrs$fill_timing_comparability_reason <- as.character(timing_comparison$reason)
  ledgr_classed_tibble(out, "ledgr_comparison", attrs = attrs)
}

ledgr_classed_tibble <- function(x, class_name, attrs = list()) {
  out <- tibble::as_tibble(x)
  attrs$ledgr_complete_names <- names(out)
  for (name in names(attrs)) {
    attr(out, name) <- attrs[[name]]
  }
  class(out) <- c(class_name, setdiff(class(out), class_name))
  out
}

ledgr_format_percent <- function(x, digits = 1L, signed = FALSE) {
  out <- rep(NA_character_, length(x))
  ok <- !is.na(x)
  fmt <- if (isTRUE(signed)) paste0("%+.", digits, "f%%") else paste0("%.", digits, "f%%")
  out[ok] <- sprintf(fmt, 100 * as.numeric(x[ok]))
  out
}

ledgr_print_curated_tibble <- function(title,
                                       x,
                                       cols,
                                       footer,
                                       footer_requires_complete = rep(FALSE, length(footer)),
                                       ...,
                                       wrap_footer = FALSE,
                                       lead = character(),
                                       keep = character(),
                                       prefer = character()) {
  complete_names <- attr(x, "ledgr_complete_names", exact = TRUE)
  complete <- !is.null(complete_names) && identical(names(x), complete_names)
  view <- if (complete) {
    tibble::as_tibble(x[, intersect(cols, names(x)), drop = FALSE])
  } else {
    tibble::as_tibble(x)
  }
  if (length(footer_requires_complete) != length(footer)) {
    rlang::abort(
      "`footer_requires_complete` must match `footer`.",
      class = "ledgr_internal_error"
    )
  }
  footer <- footer[complete | !footer_requires_complete]
  if ("total_return" %in% names(view)) view$total_return <- ledgr_format_percent(view$total_return, signed = TRUE)
  if ("max_drawdown" %in% names(view)) view$max_drawdown <- ledgr_format_percent(view$max_drawdown)
  if ("win_rate" %in% names(view)) view$win_rate <- ledgr_format_percent(view$win_rate)

  cat(title, "\n", sep = "")
  # Lead lines come before the rows, so they stay on the first screen.
  if (length(lead)) cat(ledgr_wrap_text(lead, prefix = "# i ", indent = "#   "), sep = "\n")
  if (length(keep)) ledgr_print_view(view, keep = keep, ..., prefer = prefer) else print(view, ...)
  cat("\n")
  if (isTRUE(wrap_footer)) {
    cat(ledgr_wrap_text(footer, prefix = "# i ", indent = "#   "), sep = "\n")
    return(invisible(x))
  }
  for (line in footer) {
    cat("# i ", line, "\n", sep = "")
  }
  invisible(x)
}

ledgr_run_info_from_row <- function(row, db_path, cfg) {
  if (nrow(row) != 1L) {
    rlang::abort("`row` must contain exactly one run.", class = "ledgr_internal_error")
  }
  info <- as.list(row[setdiff(names(row), ledgr_run_private_fields)])
  info$risk_chain_hash <- cfg$risk_chain$risk_chain_hash
  timing <- ledgr_run_header_timing(row, 1L)
  if (!identical(timing, ledgr_execution_timing_provenance(cfg))) {
    timing <- ledgr_execution_timing_provenance(NULL)
  }
  info$execution_timing_version <- timing$execution_timing_version
  info$execution_timing_convention <- timing$execution_timing_convention
  info$execution_timing_source <- timing$execution_timing_source
  info["strategy_schedule"] <- list(ledgr_strategy_schedule_from_record(row, cfg))
  if (!is.null(info$strategy_schedule) &&
      info$status %in% c("DONE", "INCOMPLETE")) {
    counts <- ledgr_strategy_schedule_counts(
      info$decision_pulse_count,
      info$scheduled_skip_count
    )
    info[names(counts)] <- counts
  }
  info$db_path <- db_path
  info$telemetry_missing <- all(vapply(
    info[c("elapsed_sec", "pulse_count")],
    function(x) is.null(x) || length(x) == 0L || is.na(x),
    logical(1)
  ))
  info$legacy_pre_provenance <- FALSE
  structure(info, class = c("ledgr_run_info", "list"))
}

#' Compare completed runs in a ledgr experiment store
#'
#' Reads stored run metadata, provenance, telemetry, and result artifacts from a
#' durable DuckDB experiment store. Strategies are not rerun, recovered source
#' is not evaluated, and the database is not mutated.
#' If selected completed runs have inconsistent local snapshot evidence,
#' `ledgr_run_snapshot_mismatch` names them together. Inspect
#' [ledgr_run_list()] and pass the IDs you want to compare. An unchecked
#' external source alone does not exclude a run.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_ids Optional character vector of run IDs. If supplied, output
#'   preserves this order, including duplicates, and may include archived
#'   completed runs. A named non-completed run raises
#'   `ledgr_run_not_complete`. If `NULL`, compares all non-archived completed
#'   runs and excludes other statuses; the excluded counts are disclosed in
#'   the `selection_counts` attribute and the print footer.
#' @param include_archived Logical scalar. Used only when `run_ids = NULL`.
#' @param metrics Metrics set. Only `"standard"` is supported.
#' @param metric_context Optional metric context for this comparison table.
#'   `NULL` uses the default context. To compare with an experiment's context,
#'   call `ledgr_run_compare(snapshot, metric_context = ledgr_metric_context(exp))`.
#' @return A `ledgr_comparison` object, which is a classed tibble with one row
#'   per completed run. Metric columns are raw numeric values for ranking and
#'   filtering; formatted percentages are a print-only concern. `n_trades`
#'   counts closed trade rows, not open-only fill rows; `win_rate` and
#'   `avg_trade` are computed over those closed trade rows. `final_equity` is
#'   read from the last stored equity row. `sharpe_ratio` uses the comparison
#'   metric context; the table has exactly one metric context, available through
#'   `ledgr_metric_context(comparison)`. Each row reports its fill-timing
#'   convention. The comparison attributes `fill_timing_comparable` and
#'   `fill_timing_comparability_reason` describe whether the selected run set
#'   can support a fill-equivalence claim; they never filter or alter metrics.
#'   Incomplete runs remain visible through [ledgr_run_list()] and
#'   [ledgr_run_info()], but cannot enter this ranking surface because a shorter
#'   horizon changes what return, Sharpe ratio, and drawdown mean.
#'   Completed runs that froze a holding or used an assumed terminal outcome
#'   stay comparable and carry `valuation_state`,
#'   `frozen_instrument_sessions`, `max_frozen_equity_weight`,
#'   `frozen_at_end_value`, and `assumed_terminal_outcomes` beside their
#'   metrics; these columns are `NA` for runs without availability evidence.
#'   The `selection_counts` attribute lists attempted, done, incomplete, and
#'   failed counts; it is disclosure only and never changes the metrics.
#'   Use `as.data.frame(comparison)` or
#'   tibble operations when exporting report-ready numeric columns.
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' Metrics and accounting:
#' `vignette("metrics-and-accounting", package = "ledgr")`
#' `system.file("doc", "metrics-and-accounting.html", package = "ledgr")`
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 30))
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["DEMO_01"] <- params$qty
#'   targets
#' }
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt_a <- ledgr_run(exp, params = list(qty = 1), run_id = "qty-1")
#' on.exit(close(bt_a), add = TRUE)
#' bt_b <- ledgr_run(exp, params = list(qty = 2), run_id = "qty-2")
#' on.exit(close(bt_b), add = TRUE)
#' ledgr_run_compare(snapshot, run_ids = c("qty-1", "qty-2"))
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_compare <- function(snapshot,
                               run_ids = NULL,
                               include_archived = FALSE,
                               metrics = c("standard"),
                               metric_context = NULL) {
  if (!is.character(metrics) || length(metrics) != 1L || !identical(metrics, "standard")) {
    rlang::abort("Only metrics = 'standard' is supported.", class = "ledgr_invalid_args")
  }
  if (!is.logical(include_archived) || length(include_archived) != 1L || is.na(include_archived)) {
    rlang::abort("`include_archived` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }
  if (!is.null(run_ids)) {
    if (!is.character(run_ids) || any(is.na(run_ids)) || any(!nzchar(run_ids))) {
      rlang::abort("`run_ids` must be NULL or a character vector of non-empty run IDs.", class = "ledgr_invalid_args")
    }
  }
  metric_context <- ledgr_metric_context_resolve(metric_context)
  metric_kernel <- ledgr_metric_kernel(context = metric_context)

  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)

  counts <- NULL
  if (is.null(run_ids)) {
    rows <- ledgr_run_store_fetch(opened$con, include_archived = include_archived, snapshot_id = snapshot_id)
    counts <- ledgr_selection_counts(rows$status)
    rows <- rows[rows$status == "DONE", , drop = FALSE]
  } else {
    unique_ids <- unique(run_ids)
    rows <- ledgr_run_store_fetch(opened$con, include_archived = TRUE,
                                  run_id = unique_ids, snapshot_id = snapshot_id)
    found <- as.character(rows$run_id)
    missing <- setdiff(unique_ids, found)
    if (length(missing) > 0L) {
      rlang::abort(
        sprintf("Run IDs not found: %s", paste(missing, collapse = ", ")),
        class = "ledgr_run_not_found"
      )
    }
    rows <- rows[match(unique_ids, rows$run_id), , drop = FALSE]
    bad <- rows[is.na(rows$status) | rows$status != "DONE", , drop = FALSE]
    if (nrow(bad) > 0L) {
      rlang::abort(
        sprintf(
          "Run '%s' has status %s and cannot be compared as a completed run. Use ledgr_run_info() for diagnostics.",
          bad$run_id[[1]],
          bad$status[[1]]
        ),
        class = "ledgr_run_not_complete"
      )
    }
    rows <- rows[match(run_ids, rows$run_id), , drop = FALSE]
  }

  invalid <- unique(rows$run_id[rows$snapshot_evidence_invalid %in% TRUE])
  if (length(invalid)) {
    rlang::abort(
      sprintf("Inconsistent snapshot evidence for runs: %s", paste(invalid, collapse = ", ")),
      class = "ledgr_run_snapshot_mismatch"
    )
  }
  if (nrow(rows) == 0L) {
    out <- ledgr_compare_runs_select(
      rows,
      tibble::tibble(run_id = character(), n_trades = integer(), win_rate = numeric(), avg_trade = numeric()),
      tibble::tibble(
        run_id = character(),
        annualized_return = numeric(),
        volatility = numeric(),
        sharpe_ratio = numeric(),
        time_in_market = numeric()
      ),
      metric_context = metric_context
    )
  } else {
    unique_run_ids <- as.character(unique(rows$run_id))
    fill_stats <- ledgr_compare_runs_fill_stats(opened$con, unique_run_ids)
    metric_stats <- ledgr_compare_runs_metric_stats(opened$con, unique_run_ids, metric_kernel = metric_kernel)
    out <- ledgr_compare_runs_select(rows, fill_stats, metric_stats, metric_context = metric_context)
  }
  flags <- ledgr_run_assumption_flags_many(opened$con, out$run_id)
  for (name in setdiff(names(flags), "run_id")) out[[name]] <- flags[[name]]
  attr(out, "ledgr_complete_names") <- names(out)
  attr(out, "selection_counts") <- counts %||% ledgr_selection_counts(out$status)
  out
}

#' Print a run comparison
#'
#' @param x A `ledgr_comparison` object returned by [ledgr_run_compare()].
#' @param ... Passed to the tibble print method for the curated view.
#' @return The input object, invisibly.
#' @export
print.ledgr_comparison <- function(x, ...) {
  counts <- attr(x, "selection_counts", exact = TRUE)
  count_lines <- if (is.null(counts)) character() else c(
    ledgr_selection_count_lines(counts, noun = "runs"),
    "Only DONE runs are compared; incomplete and failed runs stay listed by ledgr_run_list()."
  )
  comparable <- attr(x, "fill_timing_comparable", exact = TRUE)
  comparable_label <- if (isTRUE(comparable)) "yes" else "no"
  comparability_reason <- attr(x, "fill_timing_comparability_reason", exact = TRUE) %||% "unknown"
  ledgr_print_curated_tibble(
    "# ledgr comparison",
    x,
    cols = c(
      "run_id", "label", "final_equity", "total_return",
      "sharpe_ratio", "max_drawdown", "n_trades", "win_rate",
      "valuation_state", "assumed_terminal_outcomes", "reproducibility_level"
    ),
    footer = c(
      count_lines,
      sprintf(
        "Fill timing comparable: %s (%s).",
        comparable_label,
        comparability_reason
      ),
      "Full identity and telemetry columns remain available on this tibble.",
      "Inspect one run with ledgr_run_info(snapshot, run_id)."
    ),
    footer_requires_complete = c(rep(FALSE, length(count_lines) + 1L), TRUE, FALSE),
    ...
  )
}

#' List runs in a ledgr experiment store
#'
#' Discovers stored runs in a DuckDB experiment-store file without recomputing
#' or mutating runs. Archived runs are hidden by default.
#'
#' `snapshot_hash` is the hash recorded when the run was registered.
#' `snapshot_source` is `"embedded"` or `"external"`. A
#' `snapshot_evidence_invalid` value of `TRUE` flags inconsistent or
#' missing local evidence. `FALSE` means the recorded ID and hash agree
#' with the config and embedded sealed header. `NA` means the record and
#' config agree but the external source was not checked. Listing never
#' contacts that source or verifies market rows.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param include_archived Logical scalar. If `TRUE`, include archived runs.
#' @return A `ledgr_run_list` object, which is a classed tibble with run
#'   identity, including `feature_set_hash`, provenance, status, telemetry
#'   summary, and basic result summary columns. The logical
#'   `schedule_evidence_invalid` flags row-local schedule inconsistencies
#'   without blocking discovery or changing recorded values. It is not a
#'   validation certificate. [ledgr_run_info()] and [ledgr_run_open()] still
#'   refuse inconsistent schedule evidence. Print names flagged runs even
#'   when the table is truncated. Eleven appended completion
#'   columns distinguish requested and achieved windows, completion status,
#'   prefix-only performance, and affected instruments. Five further columns
#'   flag declared valuation assumptions: `valuation_state` (`"current"`,
#'   `"stale"`, or `"frozen"`), `frozen_instrument_sessions`,
#'   `max_frozen_equity_weight`, `frozen_at_end_value`, and
#'   `assumed_terminal_outcomes`; `summary(bt, what = "valuation")` gives the
#'   full evidence for one run. Typed missing values mean that completion or
#'   availability evidence is unavailable.
#'   Print adds attempted, done, incomplete, and failed counts. The prefix
#'   footer appears if the supplied `status` column contains `INCOMPLETE`,
#'   even beyond the displayed rows. A `FAILED` run can retain incomplete
#'   completion evidence without triggering the footer. See
#'   [ledgr_identity_fields] for hash-field semantics.
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(), run_id = "flat")
#' ledgr_run_list(snapshot)
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_list <- function(snapshot, include_archived = FALSE) {
  if (!is.logical(include_archived) || length(include_archived) != 1L || is.na(include_archived)) {
    rlang::abort("`include_archived` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  out <- ledgr_run_store_fetch(opened$con, include_archived = include_archived, snapshot_id = snapshot_id)
  schedules <- vector("list", nrow(out))
  invalid <- logical(nrow(out))
  for (i in seq_len(nrow(out))) {
    schedules[i] <- list(tryCatch({
      schedule <- ledgr_run_schedule_read(out, i)
      if (!is.null(schedule) && out$status[[i]] %in% c("DONE", "INCOMPLETE")) {
        ledgr_strategy_schedule_counts(out$decision_pulse_count[[i]], out$scheduled_skip_count[[i]])
      }
      schedule
    }, ledgr_schedule_identity_mismatch = function(cnd) {
      invalid[[i]] <<- TRUE
      NULL
    }))
  }
  out$strategy_schedule <- schedules
  out$schedule_evidence_invalid <- invalid
  out <- out[setdiff(names(out), ledgr_run_private_fields)]
  completion <- ledgr_run_completion_info_many(opened$con, out$run_id)
  out$completion_evidence_available <- vapply(
    completion, `[[`, logical(1), "completion_evidence_available"
  )
  out$completion_status <- vapply(completion, `[[`, character(1), "completion_status")
  for (name in c(
    "requested_start_utc", "requested_end_utc", "achieved_start_utc",
    "achieved_end_utc"
  )) {
    out[[name]] <- as.POSIXct(
      vapply(completion, function(info) as.numeric(info[[name]]), numeric(1)),
      origin = "1970-01-01",
      tz = "UTC"
    )
  }
  out$stop_reason <- vapply(completion, `[[`, character(1), "stop_reason")
  for (name in c("last_fully_valued_ts_utc", "last_executed_ts_utc")) {
    out[[name]] <- as.POSIXct(
      vapply(completion, function(info) as.numeric(info[[name]]), numeric(1)),
      origin = "1970-01-01",
      tz = "UTC"
    )
  }
  out$complete_performance <- vapply(completion, `[[`, logical(1), "complete_performance")
  out$affected_instrument_ids <- unname(lapply(completion, `[[`, "affected_instrument_ids"))
  flags <- ledgr_run_assumption_flags_many(opened$con, out$run_id)
  for (name in setdiff(names(flags), "run_id")) out[[name]] <- flags[[name]]
  ledgr_classed_tibble(out, "ledgr_run_list")
}

#' Print a run list
#'
#' @param x A `ledgr_run_list` object returned by [ledgr_run_list()].
#' @param ... Passed to the tibble print method for the curated view.
#' @return The input object, invisibly.
#' @export
print.ledgr_run_list <- function(x, ...) {
  count_lines <- ledgr_selection_table_lines(x, noun = "runs")
  evidence <- x[["snapshot_evidence_invalid"]]
  invalid <- x[["run_id"]][evidence %in% TRUE]
  unchecked <- x[["run_id"]][is.na(evidence)]
  if (length(invalid)) {
    count_lines <- c(count_lines, paste("Invalid snapshot evidence:", paste(invalid, collapse = ", ")))
  }
  if (length(unchecked)) {
    count_lines <- c(count_lines, paste("External snapshot unchecked:", paste(unchecked, collapse = ", ")))
  }
  flagged <- x[["run_id"]][x[["schedule_evidence_invalid"]] %in% TRUE]
  if (length(flagged)) {
    count_lines <- c(count_lines, paste("Invalid schedule evidence:", paste(flagged, collapse = ", ")))
  }
  if ("INCOMPLETE" %in% x[["status"]]) {
    count_lines <- c(count_lines, "INCOMPLETE metrics describe the achieved prefix only.")
  }
  cols <- c(
    "run_id", "label", "tags", "status", "final_equity",
    "total_return", "complete_performance", "achieved_end_utc",
    "valuation_state", "reproducibility_level"
  )
  if ("archived" %in% names(x) && any(as.logical(x$archived), na.rm = TRUE)) {
    cols <- c(
      "run_id", "label", "archived", "tags", "status", "final_equity",
      "total_return", "complete_performance", "achieved_end_utc"
    )
  }
  args <- c(
    list(
      title = "# ledgr run list",
      x = x,
      cols = cols,
      footer = c(
        count_lines,
        "Full identity and telemetry columns remain available on this tibble.",
        "Inspect one run with ledgr_run_info(snapshot, run_id)."
      ),
      footer_requires_complete = c(rep(FALSE, length(count_lines)), TRUE, FALSE)
    ),
    list(...)
  )
  if (is.null(args$width)) args$width <- Inf
  do.call(ledgr_print_curated_tibble, args)
}

#' Inspect one run in a ledgr experiment store
#'
#' Returns a structured `ledgr_run_info` object for a stored run. This function
#' reads local run evidence without executing strategy code. The registered
#' `snapshot_hash`, `snapshot_source` and `snapshot_evidence_invalid` have
#' the same meaning as in [ledgr_run_list()]. A local match does not
#' certify the snapshot contents.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier.
#' @return A `ledgr_run_info` object. Important fields include `run_id`,
#'   `params` (verified strategy settings), `config` (including `params`,
#'   `feature_params` and each feature definition's `params`),
#'   `status`, `snapshot_id`, `snapshot_hash`, `strategy_source_hash`,
#'   `strategy_params_hash`, `feature_set_hash`, `risk_chain_hash`, `config_hash`,
#'   `execution_timing_version`, `execution_timing_convention`,
#'   `reproducibility_level`, `elapsed_sec`, `pulse_count`,
#'   `promotion_context` (the stored promotion audit), and `error_msg` for
#'   failed runs. `promotion_context` is `NULL` when no promotion audit is
#'   stored, including direct runs and promotions for which [ledgr_promote()]
#'   warned with `ledgr_promotion_context_write_failed`.
#'   `NULL` alone does not establish a direct run. When terminal completion
#'   evidence exists, the object also reports requested
#'   and achieved windows, stop reason, last fully valued and executed times,
#'   whether performance is complete, and affected instrument identifiers.
#'   Runs without that evidence report those fields as unknown. See
#'   [ledgr_identity_fields] for hash-field semantics.
#' @details `dependency_versions` describes the registering session. It
#'   includes `R`, `ledgr`, `engine` (collapse, duckdb, DBI, digest and tibble),
#'   and `providers` (each attested adapter package's version, direct imports'
#'   versions and attested definition IDs). Retries retain this record. Use
#'   [ledgr_run_preparation()] for the exposed attempt and
#'   [ledgr_run_strategy()] for the strategy's direct package requirements.
#'   Use renv or an equivalent tool to capture the whole environment.
#' @seealso [ledgr_run_preparation()] for recorded feature preparation.
#' @section Articles:
#' Exploratory sweeps and promotion:
#' `vignette("sweeps", package = "ledgr")`
#' `system.file("doc", "sweeps.html", package = "ledgr")`
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(), run_id = "flat")
#' ledgr_run_info(snapshot, bt$run_id)
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_info <- function(snapshot, run_id) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  run_id <- enc2utf8(as.character(run_id))
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)

  row <- ledgr_run_store_fetch(opened$con, include_archived = TRUE, run_id = run_id, snapshot_id = snapshot_id)
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
  }

  fields <- c("snapshot_source", "snapshot_evidence_invalid")
  if (!ledgr_binding_text(row$config_binding)) ledgr_run_schedule_read(row)
  detail <- ledgr_run_detail(opened$con, row)
  cfg <- detail$cfg
  info <- ledgr_run_info_from_row(row[setdiff(names(row), fields)], db_path, cfg)
  if (!identical(row$feature_set_hash, cfg$features$feature_set_hash)) {
    rlang::abort("Stored feature set disagrees with configuration.", class = "ledgr_invalid_run")
  }
  info$config <- ledgr_run_research_config(ledgr_run_parameters(opened$con, run_id, cfg))
  if (!identical(info$strategy_params_hash, info$config$strategy_params_hash)) ledgr_strategy_mismatch()
  ledgr_run_config_check(info$config, info$config_hash)
  info$params <- info$config$params
  info$dependency_versions <- detail$versions
  if (info$status %in% c("DONE", "INCOMPLETE")) ledgr_run_check_fields(opened$con, run_id, cfg)
  info$promotion_context <- ledgr_fetch_promotion_context(opened$con, run_id)
  info[fields] <- as.list(row[fields])
  ledgr_diagnostic_discovery_summary(opened$con, run_id)
  completion <- ledgr_run_completion_info(opened$con, run_id)
  info[names(completion)] <- completion
  info
}

#' Print run information
#'
#' @param x A `ledgr_run_info` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @export
print.ledgr_run_info <- function(x, ...) {
  if (!inherits(x, "ledgr_run_info")) {
    rlang::abort("`x` must be a ledgr_run_info object.", class = "ledgr_invalid_args")
  }

  value <- function(name, default = "NA") {
    val <- x[[name]]
    if (is.null(val) || length(val) == 0L || is.na(val)) return(default)
    as.character(val[[1]])
  }
  line <- function(label, field) {
    cat(sprintf("%-18s%s\n", paste0(label, ":"), field))
  }

  cat("ledgr Run Info\n")
  cat("==============\n\n")
  line("Run ID", value("run_id"))
  line("Label", value("label"))
  line("Status", value("status"))
  line("Archived", value("archived", "FALSE"))
  line("Tags", value("tags"))
  if (isTRUE(x$completion_evidence_available)) {
    cat("\n")
    ledgr_print_completion_info(x)
  }
  line("Snapshot", value("snapshot_id"))
  line("Snapshot Hash", value("snapshot_hash"))
  line("Snapshot source", value("snapshot_source"))
  line("Snapshot evidence", if (is.na(x$snapshot_evidence_invalid)) "unchecked" else
    if (x$snapshot_evidence_invalid) "invalid" else "local match")
  line("Feature Set Hash", value("feature_set_hash"))
  line("Risk Chain Hash", value("risk_chain_hash"))
  line("Config Hash", value("config_hash"))
  line("Source Hash", value("strategy_source_hash"))
  line("Params Hash", value("strategy_params_hash"))
  if (!is.null(x$strategy_schedule)) {
    cat(
      "Strategy schedule: ",
      ledgr_strategy_schedule_label(x$strategy_schedule),
      "\n",
      sep = ""
    )
    cat(
      "Decision pulses: ", value("decision_pulse_count"),
      "; scheduled skips: ", value("scheduled_skip_count"),
      "\n",
      sep = ""
    )
  }
  line("Preflight tier", value("reproducibility_level"))
  line("Fill Timing", value("execution_timing_convention"))
  line("Timing Version", value("execution_timing_version", "N/A"))
  elapsed <- x$elapsed_sec
  elapsed <- if (
    is.null(elapsed) || length(elapsed) == 0L || is.na(elapsed[[1]])
  ) {
    "NA"
  } else {
    sprintf("%.3f", as.numeric(elapsed[[1]]))
  }
  line("Elapsed Sec", elapsed)
  error_msg <- x$error_msg
  if (
    length(error_msg) == 1L && !is.na(error_msg) &&
      is.character(error_msg) && nzchar(error_msg)
  ) {
    cat("\nDiagnostics: ", error_msg, "\n", sep = "")
  }
  cat("Inspect feature preparation with ledgr_run_preparation(snapshot, run_id).\n")
  invisible(x)
}

#' Reopen a terminal run from a ledgr experiment store
#'
#' Returns a `ledgr_backtest`-compatible handle over an existing `DONE` or
#' `INCOMPLETE` run. The run is not recomputed and strategy code is not
#' executed. `INCOMPLETE` runs retain only their achieved evidence prefix.
#' Opening checks the registered snapshot ID and hash against the config
#' and, for an embedded run, the sealed header. An incomplete run also
#' needs a verified calendar to validate its prefix.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier. The run must have status `DONE` or
#'   `INCOMPLETE`.
#' @return A `ledgr_backtest` object.
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(), run_id = "flat")
#' run_id <- bt$run_id
#' close(bt)
#' reopened <- ledgr_run_open(snapshot, run_id)
#' summary(reopened)
#' close(reopened)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_open <- function(snapshot, run_id) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  run_id <- enc2utf8(as.character(run_id))
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)

  row <- DBI::dbGetQuery(
    opened$con,
    paste(
      "SELECT r.run_id, r.status, r.config_binding, r.config_hash, r.config_schedule_hash, p.strategy_params_hash,",
      "p.schedule_type, p.schedule_version, p.schedule_day, p.schedule_text, p.schedule_dates, p.schedule_hash,",
      "p.strategy_source, p.strategy_source_hash, p.identity_binding, p.versions_binding, p.R_version, p.ledgr_version,",
      "p.strategy_type, p.strategy_source_capture_method, p.reproducibility_level,",
      "r.snapshot_id, r.snapshot_hash, r.snapshot_source, r.snapshot_locator, r.config_snapshot_id, r.config_snapshot_hash,",
      "t.decision_pulse_count, t.scheduled_skip_count",
      ledgr_sql(opened$con, "FROM {run}runs r"),
      ledgr_sql(opened$con, "LEFT JOIN {run}run_provenance p ON p.run_id = r.run_id"),
      ledgr_sql(opened$con, "LEFT JOIN {run}run_telemetry t ON t.run_id = r.run_id"),
      "WHERE r.run_id = ? AND r.snapshot_id = ?"
    ),
    params = list(run_id, snapshot_id)
  )
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
  }
  status <- row$status[[1]]
  if (!status %in% c("DONE", "INCOMPLETE")) {
    rlang::abort(
      sprintf("Run '%s' has status %s and cannot be opened as a completed backtest. Use ledgr_run_info() for diagnostics.", run_id, status),
      class = "ledgr_run_not_complete"
    )
  }
  detail <- ledgr_run_detail(opened$con, row, source = TRUE)
  cfg <- detail$cfg
  row <- detail$row
  if (identical(cfg$strategy$id, "functional") || identical(row$strategy_type[[1L]], "functional")) {
    ledgr_strategy_run_evidence(row, cfg)
  }
  stored_schedule <- ledgr_strategy_schedule_from_record(row, cfg)
  if (!is.null(stored_schedule)) {
    ledgr_strategy_schedule_counts(
      row$decision_pulse_count[[1]],
      row$scheduled_skip_count[[1]]
    )
  }
  record <- ledgr_recorded_source(row, cfg)
  cfg <- ledgr_run_parameters(opened$con, run_id, cfg)
  if (!identical(row$strategy_params_hash[[1L]], cfg$strategy_params_hash)) ledgr_strategy_mismatch()
  cfg$db_path <- ledgr_store_path(opened$con)
  cfg$data$snapshot_db_path <- if (record$kind == "external") record$locator else cfg$db_path
  required_config_fields <- c(
    "db_path", "engine", "universe", "backtest", "timing_model",
    "cost_model", "risk_chain", "corporate_actions", "strategy"
  )
  missing_config_fields <- setdiff(required_config_fields, names(cfg))
  if (length(missing_config_fields) > 0L) {
    rlang::abort(
      sprintf(
        "Run '%s' has incomplete configuration and cannot be reopened. Use ledgr_run_info() to inspect available metadata.",
        run_id
      ),
      class = "ledgr_invalid_run"
    )
  }
  class(cfg) <- unique(c("ledgr_config", class(cfg)))
  tryCatch(
    validate_ledgr_config(cfg),
    error = function(e) {
      rlang::abort(sprintf("Run '%s' has invalid configuration and cannot be reopened.", run_id), class = "ledgr_invalid_run", parent = e)
    }
  )
  ledgr_run_config_check(cfg, row$config_hash)
  ledgr_run_check_fields(opened$con, run_id, cfg)
  if (identical(status, "DONE")) ledgr_check_embedded_header(opened$con, record)
  if (identical(status, "INCOMPLETE")) {
    if (!ledgr_availability_config_active(cfg)) {
      ledgr_run_terminal_evidence_abort(
        sprintf("Run '%s' is INCOMPLETE without an availability-aware terminal contract.", run_id)
      )
    }
    bound <- ledgr_bind_source(opened$con, record)
    on.exit(bound$release(), add = TRUE, after = FALSE)
    ledgr_prove_source(bound$con)
    calendar <- ledgr_availability_run_calendar(
      ledgr_availability_session_source(bound$con, record$id),
      cfg$backtest$start_ts_utc,
      cfg$backtest$end_ts_utc,
      cfg$backtest$final_execution_ts_utc
    )
    completion <- ledgr_run_completion_read(bound$con, run_id, required = TRUE)
    completion <- ledgr_run_completion_validate(
      completion,
      run_id,
      calendar,
      stored_status = status
    )
    ledgr_run_completion_validate_finalized(
      bound$con,
      completion,
      run_id,
      calendar
    )
  }
  new_ledgr_backtest(run_id = run_id, db_path = db_path, config = cfg)
}

#' Set a human-readable label for a run
#'
#' Updates only the mutable label metadata for a stored run. The immutable
#' `run_id` and experiment identity hashes are not changed.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier.
#' @param label Human-readable label. Use `NULL` or `""` to clear the label.
#' @return The input `ledgr_snapshot`, invisibly.
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(), run_id = "flat")
#' ledgr_run_label(snapshot, bt$run_id, "baseline")
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_label <- function(snapshot, run_id, label = NULL) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  label <- ledgr_run_store_normalize_optional_text(label, "label")

  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_run_store_assert_run_exists(opened$con, run_id, snapshot_id = snapshot_id)

  DBI::dbExecute(
    opened$con,
    ledgr_sql(opened$con, "UPDATE {run}runs SET label = ? WHERE run_id = ? AND snapshot_id = ?"),
    params = list(label, run_id, snapshot_id)
  )
  ledgr_checkpoint_duckdb(opened$con, strict = TRUE)
  invisible(snapshot)
}

#' Archive a run without deleting artifacts
#'
#' Marks a stored run as archived so it is hidden from default run lists while
#' remaining inspectable and, if completed, reopenable. Archiving is
#' idempotent and does not rewrite existing archive metadata.
#'
#' @param snapshot A sealed `ledgr_snapshot` object. Use
#'   `ledgr_snapshot_open(db_path, snapshot_id)` to resume from a durable
#'   DuckDB file in a new R session.
#' @param run_id Run identifier.
#' @param reason Optional archive reason. Empty strings are stored as `NULL`.
#' @return The input `ledgr_snapshot`, invisibly.
#' @examples
#' bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_01")
#' snapshot <- ledgr_snapshot_from_df(utils::head(bars, 10))
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
#' bt <- ledgr_run(exp, params = list(), run_id = "flat")
#' ledgr_run_archive(snapshot, bt$run_id, reason = "example cleanup")
#' close(bt)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_run_archive <- function(snapshot, run_id, reason = NULL) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  reason <- ledgr_run_store_normalize_optional_text(reason, "reason")

  db_path <- ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_run_store_assert_run_exists(opened$con, run_id, snapshot_id = snapshot_id)

  DBI::dbExecute(
    opened$con,
    ledgr_sql(opened$con, "
    UPDATE {run}runs
    SET archived = TRUE,
        archived_at_utc = CASE
          WHEN COALESCE(archived, FALSE) = TRUE THEN archived_at_utc
          ELSE ?
        END,
        archive_reason = CASE
          WHEN COALESCE(archived, FALSE) = TRUE THEN archive_reason
          ELSE ?
        END
    WHERE run_id = ? AND snapshot_id = ?
    "),
    params = list(as.POSIXct(Sys.time(), tz = "UTC"), reason, run_id, snapshot_id)
  )
  ledgr_checkpoint_duckdb(opened$con, strict = TRUE)
  invisible(snapshot)
}
