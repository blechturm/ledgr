#' Save, reopen, list, and inspect sweep artifacts
#'
#' `ledgr_sweep_save()` persists a compact saved-sweep artifact in the
#' snapshot's experiment store. Saved sweeps are candidate evidence, not
#' committed runs: they store scalar candidate rows and retained return rows
#' and retained closed-trade rows when present, but not ledgers, fills, or
#' per-instrument artifacts. Saving includes the strategy definition,
#' signal code, reachable helper definitions, settings, package requirements
#' and literal values. Review private code and data before saving or sharing.
#' [ledgr_sweep_strategy()] inspects the saved definition without running it.
#' [ledgr_promote()] evaluates the selected inputs under the experiment you
#' supply. It never recovers the saved strategy.
#'
#' A saved subset keeps the full candidate-to-feature mapping, including
#' settings used only by omitted candidates. Only the selected owners'
#' observations are saved. Reopening checks membership, achieved endpoints
#' and recorded sequences before returning results in original `candidate_row`
#' order. Review the entire grid before
#' sharing a file, even if you saved only a subset.
#'
#' Cost and risk plans are R records. Inspect them with `ledgr_sweep_info()`.
#' Saved warning sequences retain the original classes and messages as data.
#' Use `attr(x, "strategy_record")` and `attr(x, "reproducibility_level")`
#' on the parent sweep for the readable strategy evidence and its tier.
#'
#' @param sweep A `ledgr_sweep_results` object.
#' @param snapshot A sealed `ledgr_snapshot` object locating the experiment
#'   store.
#' @param sweep_id Optional saved sweep id. `NULL` uses the in-session sweep id.
#' @param note Optional length-one character note.
#' @return The saved `sweep_id`, invisibly.
#' @examples
#' bars <- data.frame(
#'   instrument_id = "AAA",
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:4,
#'   open = c(10, 11, 12, 11, 13),
#'   high = c(11, 12, 13, 12, 14),
#'   low = c(9, 10, 11, 10, 12),
#'   close = c(10, 11, 12, 11, 13),
#'   volume = 1000
#' )
#' snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- params$qty
#'   targets
#' }
#' exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
#' grid <- data.frame(qty = c(0, 1))
#' sweep <- ledgr_sweep(exp, grid, retain = ledgr_sweep_retention("completed"))
#'
#' saved_id <- ledgr_sweep_save(sweep, snapshot, sweep_id = "example_sweep")
#' ledgr_sweep_list(snapshot)
#' reopened <- ledgr_sweep_open(snapshot, saved_id)
#' ledgr_sweep_info(reopened)
#' ledgr_sweep_returns(reopened)
#'
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_sweep_save <- function(sweep, snapshot, sweep_id = NULL, note = NULL) {
  ledgr_sweep_storage_assert_sweep(sweep)
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  sweep_id <- ledgr_sweep_normalize_save_id(sweep_id, sweep)
  note <- ledgr_sweep_normalize_note(note)

  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_sweep_assert_schema_compatible(opened$con, write = TRUE)
  ledgr_sweep_assert_snapshot_matches(opened$con, sweep, snapshot)
  ledgr_sweep_assert_id_available(opened$con, sweep_id)

  inputs <- ledgr_sweep_inputs(sweep)
  parent <- ledgr_sweep_storage_parent_row(sweep, sweep_id = sweep_id, note = note)
  candidates <- ledgr_sweep_storage_candidate_rows(sweep, sweep_id = sweep_id)
  returns <- ledgr_sweep_storage_return_rows(sweep, sweep_id = sweep_id)
  trades <- ledgr_sweep_storage_trade_rows(sweep, sweep_id = sweep_id)

  ledgr_store_transaction(opened$con, function() {
    ledgr_save_sweep_inputs(opened$con, parent, candidates, inputs)
    if (nrow(returns) > 0L) {
      ledgr_store_append(opened$con, "sweep_returns", returns)
    }
    if (nrow(trades) > 0L) {
      ledgr_store_append(opened$con, "sweep_trades", trades)
    }
  })
  ledgr_checkpoint_duckdb(opened$con, strict = TRUE)
  invisible(sweep_id)
}

#' @describeIn ledgr_sweep_save Reopen a compact saved sweep from the snapshot
#'   experiment store. The scoring range is available even when no return
#'   rows were retained. Only the current saved-sweep format (10) is supported.
#' @return `ledgr_sweep_open()` returns a `ledgr_sweep_results`-compatible
#'   tibble.
#' @export
ledgr_sweep_open <- function(snapshot, sweep_id) {
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  sweep_id <- ledgr_sweep_normalize_id(sweep_id)

  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_store_transaction(opened$con, function() {
    parent <- ledgr_sweep_read_parent(opened$con, snapshot, sweep_id)
    parent <- ledgr_sweep_bound_records(opened$con, parent)
    inputs <- ledgr_read_sweep_inputs(opened$con, parent)
    candidates <- ledgr_sweep_fetch_candidates(opened$con, sweep_id)
    ledgr_evaluation_eligible(candidates, ledgr_sweep_invalid_completion)
    returns <- ledgr_sweep_fetch_returns(opened$con, sweep_id, candidates)
    trades <- ledgr_sweep_fetch_trades(opened$con, sweep_id, candidates)
    ledgr_sweep_reconstruct(parent, candidates, returns, trades, inputs)
  })
}

#' @describeIn ledgr_sweep_save List saved sweeps in a snapshot experiment
#'   store.
#' @return `ledgr_sweep_list()` returns a tibble with one row per saved sweep.
#' @export
ledgr_sweep_list <- function(snapshot) {
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_sweep_assert_schema_compatible(opened$con, write = FALSE)

  rows <- DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "
    SELECT
      s.sweep_id,
      s.created_at_utc,
      s.engine_version,
      s.sweep_schema_version,
      COUNT(c.candidate_row) AS n_candidates,
      SUM(CASE WHEN c.status = 'DONE' THEN 1 ELSE 0 END) AS n_completed,
      s.retention_returns, s.retention_trades,
      s.note
    FROM {run}sweeps s
    LEFT JOIN {run}sweep_candidates c
      ON s.sweep_id = c.sweep_id
    WHERE s.snapshot_id = ?
    GROUP BY
      s.sweep_id, s.created_at_utc, s.engine_version,
      s.sweep_schema_version, s.retention_returns, s.retention_trades, s.note
    ORDER BY s.created_at_utc DESC, s.sweep_id DESC
    "),
    params = list(ledgr_run_store_snapshot_id(snapshot))
  )
  if (nrow(rows) == 0L) {
    out <- tibble::tibble(
      sweep_id = character(),
      created_at_utc = as.POSIXct(character(), tz = "UTC"),
      engine_version = character(),
      sweep_schema_version = integer(),
      n_candidates = integer(),
      n_completed = integer(),
      retention_returns = character(),
      retention_trades = character(),
      note = character()
    )
    attr(out, "ledgr_complete_names") <- names(out)
    class(out) <- c("ledgr_sweep_list", class(out))
    return(out)
  }
  rows$created_at_utc <- as.POSIXct(rows$created_at_utc, tz = "UTC")
  rows$sweep_schema_version <- as.integer(rows$sweep_schema_version)
  rows$n_candidates <- as.integer(rows$n_candidates)
  rows$n_completed <- as.integer(rows$n_completed)
  rows <- rows[, c(
    "sweep_id", "created_at_utc", "engine_version", "sweep_schema_version",
    "n_candidates", "n_completed", "retention_returns", "retention_trades", "note"
  ), drop = FALSE]
  out <- tibble::as_tibble(rows)
  attr(out, "ledgr_complete_names") <- names(out)
  class(out) <- c("ledgr_sweep_list", class(out))
  out
}

#' @describeIn ledgr_sweep_save Inspect in-memory or reopened sweep metadata.
#' @param x A `ledgr_sweep_results` object.
#' @return `ledgr_sweep_info()` returns a classed named list.
#' @export
ledgr_sweep_info <- function(x) {
  if (!inherits(x, "ledgr_sweep_results")) {
    rlang::abort(
      "`x` must be an in-memory or reopened ledgr_sweep_results object, not a bare sweep id.",
      class = c("ledgr_invalid_args")
    )
  }
  status <- as.character(x$status)
  retention <- attr(x, "sweep_retention", exact = TRUE)
  saved <- attr(x, "saved_sweep", exact = TRUE)
  info <- list(
    sweep_id = attr(x, "sweep_id", exact = TRUE),
    snapshot_id = attr(x, "snapshot_id", exact = TRUE),
    snapshot_hash = attr(x, "snapshot_hash", exact = TRUE),
    n_candidates = nrow(x),
    n_completed = sum(status == "DONE", na.rm = TRUE),
    n_incomplete = sum(status == "INCOMPLETE", na.rm = TRUE),
    n_failed = sum(status == "FAILED", na.rm = TRUE),
    retention = retention,
    retention_returns = if (inherits(retention, "ledgr_sweep_retention")) retention$returns else NA_character_,
    retention_trades = if (inherits(retention, "ledgr_sweep_retention")) retention$trades else NA_character_,
    cost_model_hash = attr(x, "cost_model_hash", exact = TRUE),
    cost_plan = attr(x, "cost_plan", exact = TRUE),
    risk_chain_hash = attr(x, "risk_chain_hash", exact = TRUE),
    risk_plan = attr(x, "risk_plan", exact = TRUE),
    metric_context_hash = attr(x, "metric_context_hash", exact = TRUE),
    metric_context_version = attr(x, "metric_context_version", exact = TRUE),
    feature_union_hash = attr(x, "feature_union_hash", exact = TRUE),
    feature_engine_version = attr(x, "feature_engine_version", exact = TRUE),
    grid = list(
      n_candidates = nrow(x),
      candidate_ids = as.character(x$candidate_id),
      candidate_rows = as.integer(x$candidate_row)
    ),
    saved_artifact = saved %||% list(saved = FALSE)
  )
  structure(info, class = c("ledgr_sweep_info", "list"))
}

#' @export
print.ledgr_sweep_info <- function(x, ...) {
  if (!inherits(x, "ledgr_sweep_info")) {
    rlang::abort("`x` must be a ledgr_sweep_info object.", class = "ledgr_invalid_args")
  }
  value <- function(name, default = "NA") {
    val <- x[[name]]
    if (is.null(val) || length(val) == 0L || (is.atomic(val) && length(val) == 1L && is.na(val))) {
      return(default)
    }
    as.character(val[[1]])
  }
  saved <- x$saved_artifact
  cat("ledgr Sweep Info\n")
  cat("================\n\n")
  cat("Sweep ID:          ", value("sweep_id"), "\n", sep = "")
  cat("Snapshot:          ", value("snapshot_id"), "\n", sep = "")
  cat("Snapshot Hash:     ", value("snapshot_hash"), "\n", sep = "")
  cat("Candidates:        ", value("n_candidates", "0"), "\n", sep = "")
  cat("Completed:         ", value("n_completed", "0"), "\n", sep = "")
  cat("Failed:            ", value("n_failed", "0"), "\n", sep = "")
  cat("Retention returns: ", value("retention_returns"), "\n", sep = "")
  cat("Retention trades:  ", value("retention_trades"), "\n", sep = "")
  cat("Cost Model Hash:   ", value("cost_model_hash"), "\n", sep = "")
  cat("Metric Hash:       ", value("metric_context_hash"), "\n", sep = "")
  cat("Feature Union:     ", value("feature_union_hash"), "\n", sep = "")
  if (is.list(saved) && isTRUE(saved$saved)) {
    cat("\nSaved artifact\n")
    cat("Created At:        ", as.character(saved$created_at_utc %||% NA_character_), "\n", sep = "")
    cat("Schema Version:    ", as.character(saved$sweep_schema_version %||% NA_integer_), "\n", sep = "")
    cat("Engine Version:    ", as.character(saved$engine_version %||% NA_character_), "\n", sep = "")
    cat("Note:              ", as.character(saved$note %||% NA_character_), "\n", sep = "")
  }
  invisible(x)
}

#' @export
print.ledgr_sweep_list <- function(x, ...) {
  ledgr_print_curated_tibble(
    "# ledgr saved sweep list",
    x,
    cols = c(
      "sweep_id", "created_at_utc", "sweep_schema_version",
      "n_candidates", "n_completed", "retention_returns", "retention_trades", "note"
    ),
    footer = "Open one saved sweep with ledgr_sweep_open(snapshot, sweep_id).",
    ...
  )
}

ledgr_sweep_normalize_save_id <- function(sweep_id, sweep) {
  if (is.null(sweep_id)) {
    sweep_id <- attr(sweep, "sweep_id", exact = TRUE)
  }
  ledgr_sweep_normalize_id(sweep_id)
}

ledgr_sweep_normalize_id <- function(sweep_id) {
  if (!is.character(sweep_id) ||
      length(sweep_id) != 1L ||
      is.na(sweep_id) ||
      !nzchar(sweep_id) ||
      !nzchar(trimws(sweep_id)) ||
      nchar(sweep_id, type = "bytes") > 256L ||
      grepl("[^ -~]", sweep_id)) {
    rlang::abort(
      "`sweep_id` must be a non-empty, non-whitespace ASCII character scalar of at most 256 bytes.",
      class = c("ledgr_invalid_sweep_id", "ledgr_invalid_args")
    )
  }
  as.character(sweep_id)
}

ledgr_sweep_normalize_note <- function(note) {
  if (is.null(note)) {
    return(NA_character_)
  }
  if (!is.character(note) || length(note) != 1L || is.na(note)) {
    rlang::abort("`note` must be NULL or a length-one character scalar.", class = c("ledgr_invalid_args"))
  }
  as.character(note)
}

ledgr_sweep_assert_id_available <- function(con, sweep_id) {
  existing <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT sweep_id FROM {run}sweeps WHERE sweep_id = ?"),
    params = list(sweep_id)
  )
  if (nrow(existing) > 0L) {
    rlang::abort(
      sprintf("Saved sweep id already exists: %s", sweep_id),
      class = c("ledgr_sweep_id_exists", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_assert_schema_compatible <- function(con, write = FALSE) {
  ledgr_validate_schema_once(con)
  invisible(TRUE)
}

ledgr_sweep_assert_snapshot_matches <- function(con, sweep, snapshot) {
  snapshot_id <- attr(sweep, "snapshot_id", exact = TRUE)
  snapshot_hash <- attr(sweep, "snapshot_hash", exact = TRUE)
  ledgr_sweep_assert_snapshot_row(con, snapshot_id, snapshot_hash)
  if (!identical(as.character(snapshot$snapshot_id), as.character(snapshot_id))) {
    rlang::abort(
      sprintf(
        "Saved sweep belongs to snapshot '%s', but `snapshot` is '%s'.",
        snapshot_id,
        snapshot$snapshot_id
      ),
      class = c("ledgr_sweep_snapshot_hash_mismatch", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_assert_parent_snapshot <- function(parent, snapshot, con) {
  snapshot_id <- as.character(parent$snapshot_id[[1]])
  snapshot_hash <- as.character(parent$snapshot_hash[[1]])
  if (!identical(as.character(snapshot$snapshot_id), snapshot_id)) {
    rlang::abort(
      sprintf("Saved sweep '%s' belongs to snapshot '%s', not '%s'.", parent$sweep_id[[1]], snapshot_id, snapshot$snapshot_id),
      class = c("ledgr_sweep_snapshot_not_found", "ledgr_invalid_args")
    )
  }
  ledgr_sweep_assert_snapshot_row(con, snapshot_id, snapshot_hash)
  invisible(TRUE)
}

ledgr_sweep_assert_snapshot_row <- function(con, snapshot_id, snapshot_hash) {
  row <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT snapshot_id, snapshot_hash FROM {source}snapshots WHERE snapshot_id = ?"),
    params = list(snapshot_id)
  )
  if (nrow(row) != 1L) {
    rlang::abort(
      sprintf("Saved sweep snapshot is not present in this store: %s", snapshot_id),
      class = c("ledgr_sweep_snapshot_not_found", "ledgr_invalid_args")
    )
  }
  if (!identical(as.character(row$snapshot_hash[[1]]), as.character(snapshot_hash))) {
    rlang::abort(
      sprintf("Saved sweep snapshot hash mismatch for snapshot: %s", snapshot_id),
      class = c("ledgr_sweep_snapshot_hash_mismatch", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_assert_parent_schema_version <- function(parent) {
  version <- as.integer(parent$sweep_schema_version[[1]])
  if (is.na(version) || !identical(version, ledgr_saved_sweep_schema_version)) {
    rlang::abort(
      sprintf(
        "Saved sweep schema version %s is not current; required %s.",
        as.character(parent$sweep_schema_version[[1]]),
        ledgr_saved_sweep_schema_version
      ),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  identity_rule <- as.integer(parent$identity_rule_version[[1]])
  if (is.na(identity_rule) || !identical(identity_rule, ledgr_identity_rule_version)) {
    rlang::abort(
      sprintf(
        "Saved sweep identity rule %s is incompatible with this ledgr version.",
        as.character(parent$identity_rule_version[[1]])
      ),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_read_parent <- function(con, snapshot, sweep_id) {
  ledgr_sweep_assert_schema_compatible(con, write = FALSE)
  parent <- ledgr_sweep_fetch_parent(con, sweep_id)
  ledgr_sweep_assert_parent_snapshot(parent, snapshot, con)
  ledgr_sweep_assert_parent_schema_version(parent)
  ledgr_check_seed_markers(parent)
  ledgr_snapshot_ensure_verified(
    con, snapshot$snapshot_id,
    corruption_class = c("ledgr_sweep_snapshot_hash_mismatch", "ledgr_invalid_args"),
    corruption_message = sprintf("Saved sweep snapshot hash mismatch for snapshot: %s", snapshot$snapshot_id)
  )
  parent
}

ledgr_sweep_fetch_parent <- function(con, sweep_id) {
  row <- DBI::dbGetQuery(con, ledgr_sql(con, "SELECT * FROM {run}sweeps WHERE sweep_id = ?"), params = list(sweep_id))
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Saved sweep not found: %s", sweep_id), class = c("ledgr_sweep_not_found", "ledgr_invalid_args"))
  }
  row
}

ledgr_sweep_fetch_candidates <- function(con, sweep_id) {
  rows <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT * FROM {run}sweep_candidates WHERE sweep_id = ? ORDER BY candidate_row"),
    params = list(sweep_id)
  )
  if (nrow(rows) == 0L) {
    rlang::abort(
      sprintf("Saved sweep '%s' has no candidate rows.", sweep_id),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  rows
}

ledgr_sweep_fetch_returns <- function(con, sweep_id, candidates) {
  returns <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT r.*, c.candidate_id, c.status
    FROM {run}sweep_returns r
    LEFT JOIN {run}sweep_candidates c
      ON r.sweep_id = c.sweep_id
     AND r.candidate_row = c.candidate_row
    WHERE r.sweep_id = ?
    ORDER BY r.candidate_row, r.pulse_index
    "),
    params = list(sweep_id)
  )
  if (nrow(returns) == 0L) {
    return(ledgr_sweep_empty_returns(include_sweep_id = TRUE))
  }
  if (anyNA(returns$candidate_id) ||
      !identical(returns$pulse_index, sequence(rle(returns$candidate_row)$lengths))) {
    # Only on a broken sequence, distinguish a proved endpoint loss from
    # ambiguous index damage. Never fill gaps or infer a calendar.
    pulse <- returns$pulse_index
    if (!anyNA(returns$candidate_id) && is.integer(pulse) && !anyNA(pulse) && all(pulse > 0L) &&
        !any(diff(returns$candidate_row) == 0L & diff(pulse) <= 0L)) {
      attr(candidates, "sweep_id") <- sweep_id
      owner <- ledgr_sweep_observation_owners(candidates, returns, ledgr_sweep_stored_error, stored = TRUE)
      ledgr_sweep_history(candidates, returns, owner, ledgr_sweep_stored_error, stored = TRUE)
    }
    ledgr_sweep_stored_error("Saved returns need a saved owner and consecutive pulse indexes starting at one.")
  }
  tibble::tibble(
    sweep_id = as.character(returns$sweep_id),
    candidate_id = as.character(returns$candidate_id),
    candidate_row = as.integer(returns$candidate_row),
    status = as.character(returns$status),
    ts_utc = as.POSIXct(returns$ts_utc, tz = "UTC"),
    equity = as.numeric(returns$equity),
    period_return = as.numeric(returns$period_return)
  )
}

ledgr_sweep_fetch_trades <- function(con, sweep_id, candidates) {
  trades <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT t.*, c.candidate_id
    FROM {run}sweep_trades t
    LEFT JOIN {run}sweep_candidates c
      ON t.sweep_id = c.sweep_id
     AND t.candidate_row = c.candidate_row
    WHERE t.sweep_id = ?
    ORDER BY t.candidate_row, t.trade_seq
    "),
    params = list(sweep_id)
  )
  if (nrow(trades) == 0L) {
    return(ledgr_sweep_empty_trades(include_sweep_id = TRUE))
  }
  tibble::tibble(
    sweep_id = as.character(trades$sweep_id),
    candidate_id = as.character(trades$candidate_id),
    candidate_row = as.integer(trades$candidate_row),
    trade_seq = as.integer(trades$trade_seq),
    close_ts_utc = as.POSIXct(trades$close_ts_utc, tz = "UTC"),
    realized_pnl = as.numeric(trades$realized_pnl),
    win_loss = as.character(trades$win_loss)
  )
}

ledgr_sweep_bound_records <- function(con, parent, strategy_only = FALSE) {
  roles <- c("strategy", "execution")
  if (!strategy_only) roles <- c(roles, "parent", "definitions")
  hashes <- unname(unlist(parent[paste0(roles, "_binding")], use.names = FALSE))
  values <- ledgr_parameter_read(con, "sweep_record", parent$sweep_id, rep.int(1L, length(roles)),
                                 roles, hashes)
  parent <- as.list(parent)
  parent$records <- stats::setNames(lapply(values, `[[`, "value"), roles)
  parent
}

ledgr_sweep_strategy_record <- function(parent) {
  execution_assumptions <- parent$records$execution
  class(execution_assumptions$timing_model) <- class(ledgr_timing_next_open())
  class(execution_assumptions$opening) <- "ledgr_opening"
  evidence <- ledgr_strategy_verify_record(parent$strategy_source, parent$records$strategy,
                                            execution_assumptions$promotion_identities$strategy_hash)
  parent_schedule <- execution_assumptions$strategy_schedule %||% NULL
  if (!is.null(parent_schedule)) parent_schedule <- unclass(ledgr_schedule_validate(parent_schedule))
  parent_schedule_hash <- execution_assumptions$schedule_hash %||% NULL
  computed <- if (!is.null(parent_schedule)) ledgr_strategy_schedule_hash_validated(parent_schedule)
  if (!identical(computed, parent_schedule_hash) ||
      !identical(computed, execution_assumptions$promotion_identities$schedule_hash)) {
    ledgr_schedule_abort(
      "Saved sweep strategy schedule does not match its recorded hash.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  list(assumptions = execution_assumptions, evidence = evidence,
       schedule = parent_schedule, schedule_hash = parent_schedule_hash)
}

ledgr_sweep_reconstruct <- function(parent, candidates, returns, trades, inputs) {
  invalid <- function() ledgr_parameter_invalid("sweep", "Inconsistent saved candidate evidence.")
  record <- ledgr_sweep_strategy_record(parent)
  execution_assumptions <- record$assumptions
  evidence <- record$evidence
  parent_schedule <- record$schedule
  parent_schedule_hash <- record$schedule_hash
  details <- parent$records$parent
  context <- ledgr_metric_context_from_record(details$context)
  if (!identical(ledgr_metric_context_hash(context), parent$metric_context_hash) ||
      !identical(context$metric_context_version, parent$metric_context_version) ||
      !identical(ledgr_record_hash("ledgr.cost", details$cost), parent$cost_model_hash) ||
      !identical(parent$cost_model_hash, execution_assumptions$cost_model_hash) ||
      !identical(ledgr_record_hash("ledgr.risk", details$risk), parent$risk_chain_hash)) invalid()
  m <- inputs$mapping
  at <- candidates$map_position
  if (!all(candidates$candidate_seed_contract %in% parent$candidate_seed_contract) ||
      !all(candidates$pulse_seed_contract %in% parent$pulse_seed_contract)) ledgr_seed_mismatch()
  if (!all(candidates$provenance_version %in% ledgr_sweep_provenance_version) ||
      !all(candidates$metric_context_hash %in% parent$metric_context_hash) ||
      !all(candidates$cost_model_hash %in% parent$cost_model_hash) ||
      !all(candidates$risk_chain_hash %in% parent$risk_chain_hash) ||
      !identical(candidates$feature_set_hash, m$feature_set_hash[at])) invalid()
  seed <- if (!is.na(parent$master_seed)) parent$master_seed
  step <- ledgr_quantity_step_recorded(execution_assumptions, "Saved sweep quantity-step policy")
  # Materialize heterogeneous public records only at the return boundary.
  # Resolve built-in schedule data against checked parameters, never R code.
  provenance <- lapply(seq_along(at), function(i) {
    j <- at[i]
    schedule <- if (candidates$status[i] == "FAILED") {
      ledgr_strategy_schedule_identity_or_authored(parent_schedule, m$params[[j]])
    } else {
      ledgr_strategy_schedule_identity(parent_schedule, m$params[[j]])
    }
    if (!identical(schedule$resolved_schedule_hash %||% NA_character_,
                   candidates$resolved_schedule_hash[i])) invalid()
    ledgr_sweep_provenance(m, parent$snapshot_hash, evidence$identity$digest, evidence$identity,
                            m$feature_set_hash[j], m$alias_map_hash[j], m$alias_map_version[j],
                            parent$cost_model_hash, details$cost, parent$risk_chain_hash,
                            details$risk, seed, schedule, step, index = j)
  })
  warnings <- Map(function(widths, classes, messages) {
    if (length(widths) != length(messages) || anyNA(widths) || any(widths < 1L) ||
        sum(widths) != length(classes) || anyNA(classes) || anyNA(messages)) invalid()
    if (!length(widths)) return(list())
    ends <- cumsum(widths)
    Map(function(lo, hi, msg) list(class = classes[lo:hi], message = msg),
        ends - widths + 1L, ends, messages)
  }, candidates$warning_widths, candidates$warning_classes, candidates$warning_messages)
  out <- tibble::tibble(
    candidate_id = as.character(candidates$candidate_id),
    candidate_row = as.integer(candidates$candidate_row),
    status = as.character(candidates$status),
    !!!candidates[.ledgr_completion_fields],
    final_equity = as.numeric(candidates$final_equity),
    total_return = as.numeric(candidates$total_return),
    annualized_return = as.numeric(candidates$annualized_return),
    volatility = as.numeric(candidates$volatility),
    sharpe_ratio = as.numeric(candidates$sharpe_ratio),
    max_drawdown = as.numeric(candidates$max_drawdown),
    n_trades = as.integer(candidates$n_trades),
    win_rate = as.numeric(candidates$win_rate),
    avg_trade = as.numeric(candidates$avg_trade),
    time_in_market = as.numeric(candidates$time_in_market),
    execution_seed = as.integer(candidates$execution_seed),
    error_class = as.character(candidates$error_class),
    error_msg = as.character(candidates$error_msg),
    params = inputs$mapping$params[candidates$map_position],
    feature_params = inputs$mapping$feature_params[candidates$map_position],
    warnings = warnings,
    feature_fingerprints = m$feature_fingerprints[at],
    risk_chain_hash = candidates$risk_chain_hash,
    provenance = provenance
  )

  attr(out, "sweep_id") <- as.character(parent$sweep_id[[1]])
  attr(out, "snapshot_id") <- as.character(parent$snapshot_id[[1]])
  attr(out, "snapshot_hash") <- as.character(parent$snapshot_hash[[1]])
  attr(out, "identity_rule_version") <- as.integer(
    parent$identity_rule_version[[1]]
  )
  attr(out, "scoring_range") <- ledgr_sweep_stored_scoring_range(parent)
  attr(out, "universe") <- details$universe
  attr(out, "strategy_name") <- details$strategy_name
  if (!is.na(parent$master_seed)) attr(out, "master_seed") <- parent$master_seed
  attr(out, "candidate_seed_contract") <- parent$candidate_seed_contract
  attr(out, "pulse_seed_contract") <- parent$pulse_seed_contract
  attr(out, "metric_context") <- context
  attr(out, "metric_context_hash") <- as.character(parent$metric_context_hash[[1]])
  attr(out, "metric_context_version") <- as.integer(parent$metric_context_version[[1]])
  attr(out, "cost_model_hash") <- as.character(parent$cost_model_hash[[1]])
  attr(out, "cost_plan") <- details$cost
  attr(out, "risk_chain_hash") <- parent$risk_chain_hash
  attr(out, "risk_plan") <- details$risk
  attr(out, "strategy_hash") <- evidence$identity$digest
  if (!is.null(parent_schedule)) {
    attr(out, "strategy_schedule") <- parent_schedule
    attr(out, "strategy_schedule_hash") <- parent_schedule_hash
  }
  attr(out, "strategy_identity") <- evidence$identity
  attr(out, "strategy_source") <- evidence$source
  attr(out, "strategy_record") <- evidence$record
  attr(out, "reproducibility_level") <- evidence$tier
  attr(out, "strategy_source_capture_method") <- evidence$capture_method
  attr(out, "strategy_preflight") <- NULL
  attr(out, "feature_union_hash") <- as.character(parent$feature_union_hash[[1]])
  attr(out, "feature_engine_version") <- as.character(parent$feature_engine_version[[1]])
  attr(out, "candidate_features") <- inputs$mapping
  attr(out, "sweep_definitions") <- inputs$definitions
  attr(out, "feature_union") <- ledgr_sweep_feature_union(inputs$mapping)
  ledgr_sweep_inputs(out, stored = TRUE)
  retain <- tryCatch(ledgr_sweep_retention_normalize(structure(list(
    retention_schema_version = parent$retention_version,
    returns = parent$retention_returns, trades = parent$retention_trades
  ), class = c("ledgr_sweep_retention", "list"))), error = function(e) invalid())
  attr(out, "sweep_retention") <- retain
  attr(out, "execution_assumptions") <- execution_assumptions
  attr(out, "evaluation_scope") <- "exploratory"
  if (retain$returns == "completed") {
    owner <- ledgr_sweep_observation_owners(out, returns, ledgr_sweep_stored_error, stored = TRUE)
    ledgr_sweep_history(out, returns, owner, ledgr_sweep_stored_error, stored = TRUE)
    attr(out, "sweep_returns") <- returns
  } else {
    if (nrow(returns)) ledgr_sweep_stored_error("Unexpected history with retention disabled.")
  }
  if (retain$trades == "closed") {
    owner <- ledgr_sweep_observation_owners(out, trades, ledgr_sweep_stored_error, stored = TRUE)
    ledgr_sweep_closed_trades(out, trades, owner, ledgr_sweep_stored_error, stored = TRUE)
    attr(out, "sweep_trades") <- trades
  } else {
    if (nrow(trades)) ledgr_sweep_stored_error("Unexpected trades with retention disabled.")
  }
  attr(out, "saved_sweep") <- list(
    saved = TRUE,
    created_at_utc = as.POSIXct(parent$created_at_utc[[1]], tz = "UTC"),
    engine_version = as.character(parent$engine_version[[1]]),
    sweep_schema_version = as.integer(parent$sweep_schema_version[[1]]),
    note = ledgr_sweep_optional_chr(parent$note[[1]])
  )
  attr(out, "ledgr_complete_names") <- names(out)
  class(out) <- c("ledgr_saved_sweep_results", "ledgr_sweep_results", class(out))
  out
}

ledgr_sweep_stored_scoring_range <- function(parent) {
  start <- parent[["scoring_start_utc"]]
  end <- parent[["scoring_end_utc"]]
  if (length(start) != 1L || length(end) != 1L || !isTRUE(start <= end)) {
    rlang::abort("Saved sweep scoring range is invalid.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  list(
    start = ledgr_normalize_ts_utc(start),
    end = ledgr_normalize_ts_utc(end)
  )
}

ledgr_sweep_optional_chr <- function(x) {
  if (length(x) != 1L || is.na(x)) {
    return(NA_character_)
  }
  as.character(x)
}
