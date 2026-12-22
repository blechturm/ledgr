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

  parent <- ledgr_sweep_storage_parent_row(sweep, sweep_id = sweep_id, note = note)
  candidates <- ledgr_sweep_storage_candidate_rows(sweep, sweep_id = sweep_id)
  returns <- ledgr_sweep_storage_return_rows(sweep, sweep_id = sweep_id)
  trades <- ledgr_sweep_storage_trade_rows(sweep, sweep_id = sweep_id)

  DBI::dbWithTransaction(opened$con, {
    ledgr_store_append(opened$con, "sweeps", parent)
    ledgr_store_append(opened$con, "sweep_candidates", candidates)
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
#'   rows were retained. Only the current saved-sweep format (8) is supported.
#' @return `ledgr_sweep_open()` returns a `ledgr_sweep_results`-compatible
#'   tibble.
#' @export
ledgr_sweep_open <- function(snapshot, sweep_id) {
  db_path <- ledgr_run_store_snapshot_path(snapshot)
  sweep_id <- ledgr_sweep_normalize_id(sweep_id)

  opened <- ledgr_run_store_open(db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  parent <- ledgr_sweep_read_parent(opened$con, snapshot, sweep_id)
  candidates <- ledgr_sweep_fetch_candidates(opened$con, sweep_id)
  returns <- ledgr_sweep_fetch_returns(opened$con, sweep_id, candidates)
  trades <- ledgr_sweep_fetch_trades(opened$con, sweep_id, candidates)
  universe <- ledgr_sweep_fetch_universe(opened$con, as.character(parent$snapshot_id[[1]]))
  out <- ledgr_sweep_reconstruct(parent, candidates, returns, trades, universe = universe)
  out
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
      s.retention_json,
      s.note
    FROM {run}sweeps s
    LEFT JOIN {run}sweep_candidates c
      ON s.sweep_id = c.sweep_id
    WHERE s.snapshot_id = ?
    GROUP BY
      s.sweep_id, s.created_at_utc, s.engine_version,
      s.sweep_schema_version, s.retention_json, s.note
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
  rows$retention_returns <- vapply(rows$retention_json, ledgr_sweep_retention_returns_from_json, character(1))
  rows$retention_trades <- vapply(rows$retention_json, ledgr_sweep_retention_trades_from_json, character(1))
  rows$retention_json <- NULL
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
    cost_plan_json = attr(x, "cost_plan_json", exact = TRUE),
    risk_chain_hash = attr(x, "risk_chain_hash", exact = TRUE),
    risk_plan_json = attr(x, "risk_plan_json", exact = TRUE),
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
    INNER JOIN {run}sweep_candidates c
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
    INNER JOIN {run}sweep_candidates c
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

ledgr_sweep_fetch_universe <- function(con, snapshot_id) {
  rows <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT instrument_id FROM {source}snapshot_instruments WHERE snapshot_id = ? ORDER BY instrument_id"),
    params = list(snapshot_id)
  )
  as.character(rows$instrument_id)
}

ledgr_sweep_reconstruct_feature_fingerprints <- function(json) {
  value <- ledgr_json_read_nested(json)
  if (inherits(value, "AsIs")) {
    class(value) <- setdiff(class(value), "AsIs")
  }
  value
}

ledgr_sweep_strategy_record <- function(parent) {
  execution_assumptions <- ledgr_json_read_nested(
    parent$execution_assumptions_json[[1]]
  )
  source <- parent$strategy_source[[1L]]
  json <- parent$strategy_identity_json[[1L]]
  evidence <- ledgr_strategy_evidence(source, json, execution_assumptions$promotion_identities$strategy_hash)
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

ledgr_sweep_reconstruct <- function(parent, candidates, returns, trades, universe = character()) {
  record <- ledgr_sweep_strategy_record(parent)
  execution_assumptions <- record$assumptions
  evidence <- record$evidence
  parent_schedule <- record$schedule
  parent_schedule_hash <- record$schedule_hash
  risk_identity <- ledgr_sweep_reconstruct_risk_identity(parent, candidates)
  distinct <- unique(candidates$provenance_json)
  decoded <- lapply(distinct, ledgr_json_read_nested)
  provenance <- Map(
    ledgr_sweep_reconstruct_provenance_risk,
    decoded[match(candidates$provenance_json, distinct)],
    risk_identity$candidate_hashes,
    risk_identity$candidate_plans
  )
  versions <- vapply(
    provenance,
    function(record) as.character(record$provenance_version %||% NA_character_),
    character(1)
  )
  if (anyNA(versions) || any(versions != ledgr_sweep_provenance_version)) {
    received <- unique(ifelse(is.na(versions), "<missing>", versions))
    rlang::abort(
      sprintf(
        "Saved sweep candidate provenance version %s is not current; required %s.",
        paste(received, collapse = ", "),
        ledgr_sweep_provenance_version
      ),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  out <- tibble::tibble(
    candidate_id = as.character(candidates$candidate_id),
    candidate_row = as.integer(candidates$candidate_row),
    status = as.character(candidates$status),
    completion_json = as.character(candidates$completion_json),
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
    params = lapply(candidates$params_json, ledgr_json_read_nested),
    feature_params = lapply(candidates$feature_params_json, ledgr_json_read_nested),
    warnings = lapply(candidates$warnings_json, ledgr_json_read_nested),
    feature_fingerprints = lapply(
      candidates$feature_fingerprints_json,
      ledgr_sweep_reconstruct_feature_fingerprints
    ),
    risk_chain_hash = risk_identity$candidate_hashes,
    provenance = provenance
  )
  out <- ledgr_add_completion_columns(out)
  for (i in seq_len(nrow(out))) {
    ledgr_strategy_check_row(out$provenance[[i]], evidence$identity)
    ledgr_strategy_schedule_identity_assert(
      out$provenance[[i]],
      parent_schedule,
      out$params[[i]],
      sprintf("Saved sweep candidate %s", out$candidate_id[[i]]),
      allow_unresolved = identical(out$status[[i]], "FAILED")
    )
  }
  first_provenance <- ledgr_sweep_first_reconstructed_provenance(out)

  attr(out, "sweep_id") <- as.character(parent$sweep_id[[1]])
  attr(out, "snapshot_id") <- as.character(parent$snapshot_id[[1]])
  attr(out, "snapshot_hash") <- as.character(parent$snapshot_hash[[1]])
  attr(out, "identity_rule_version") <- as.integer(
    parent$identity_rule_version[[1]]
  )
  attr(out, "scoring_range") <- ledgr_sweep_stored_scoring_range(parent)
  attr(out, "universe") <- as.character(universe)
  attr(out, "master_seed") <- first_provenance$master_seed
  attr(out, "seed_contract") <- first_provenance$seed_contract
  attr(out, "metric_context") <- ledgr_json_read_nested(parent$metric_context_json[[1]])
  attr(out, "metric_context_hash") <- as.character(parent$metric_context_hash[[1]])
  attr(out, "metric_context_version") <- as.integer(parent$metric_context_version[[1]])
  attr(out, "cost_model_hash") <- as.character(parent$cost_model_hash[[1]])
  attr(out, "cost_plan_json") <- as.character(parent$cost_plan_json[[1]])
  attr(out, "risk_chain_hash") <- risk_identity$parent_hash
  attr(out, "risk_plan_json") <- risk_identity$parent_plan
  attr(out, "strategy_hash") <- first_provenance$strategy_hash
  if (!is.null(parent_schedule)) {
    attr(out, "strategy_schedule") <- parent_schedule
    attr(out, "strategy_schedule_hash") <- parent_schedule_hash
  }
  attr(out, "strategy_identity") <- evidence$identity
  attr(out, "strategy_source") <- evidence$source
  attr(out, "strategy_identity_json") <- parent$strategy_identity_json[[1L]]
  attr(out, "strategy_source_capture_method") <- evidence$capture_method
  attr(out, "strategy_preflight") <- NULL
  attr(out, "feature_union_hash") <- as.character(parent$feature_union_hash[[1]])
  attr(out, "feature_engine_version") <- as.character(parent$feature_engine_version[[1]])
  attr(out, "candidate_features") <- ledgr_sweep_records_tibble(
    ledgr_json_read_nested(parent$candidate_features_json[[1]])
  )
  attr(out, "sweep_retention") <- ledgr_sweep_retention_from_json(parent$retention_json[[1]])
  attr(out, "execution_assumptions") <- execution_assumptions
  attr(out, "evaluation_scope") <- "exploratory"
  attr(out, "sweep_returns") <- returns
  attr(out, "sweep_trades") <- trades
  attr(out, "saved_sweep") <- list(
    saved = TRUE,
    created_at_utc = as.POSIXct(parent$created_at_utc[[1]], tz = "UTC"),
    engine_version = as.character(parent$engine_version[[1]]),
    sweep_schema_version = as.integer(parent$sweep_schema_version[[1]]),
    note = ledgr_sweep_optional_chr(parent$note[[1]])
  )
  attr(out, "ledgr_complete_names") <- names(out)
  # Cross-table checks read risk identity from the assembled object's attrs.
  ledgr_sweep_validate_reconstructed_identity(parent, candidates, out)
  class(out) <- c("ledgr_saved_sweep_results", "ledgr_sweep_results", class(out))
  out
}

ledgr_sweep_reconstruct_risk_identity <- function(parent, candidates) {
  parent_has_risk <- all(c("risk_chain_hash", "risk_plan_json") %in% names(parent))
  candidate_has_risk <- all(c("risk_chain_hash", "risk_plan_json") %in% names(candidates))
  if (!parent_has_risk || !candidate_has_risk) {
    rlang::abort(
      sprintf(
        "Saved sweep schema %s requires risk_chain_hash and risk_plan_json columns.",
        ledgr_saved_sweep_schema_version
      ),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  parent_hash <- ledgr_sweep_required_chr(parent$risk_chain_hash[[1]], "parent risk_chain_hash")
  parent_plan <- ledgr_sweep_required_chr(parent$risk_plan_json[[1]], "parent risk_plan_json")
  parent_plan <- as.character(canonical_json(parent_plan))
  if (!identical(digest::digest(parent_plan, algo = "sha256"), parent_hash)) {
    rlang::abort(
      "Saved sweep parent risk_chain_hash does not match risk_plan_json.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  candidate_hashes <- candidates$risk_chain_hash
  plans <- candidates$risk_plan_json
  if (anyNA(candidate_hashes) || any(candidate_hashes != parent_hash)) {
    rlang::abort("Saved sweep candidate risk_chain_hash does not match parent sweep.",
                 class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
  }
  unique_plans <- unique(plans)
  decoded <- vapply(unique_plans, function(value) {
    as.character(canonical_json(ledgr_sweep_required_chr(value, "candidate risk_plan_json")))
  }, character(1), USE.NAMES = FALSE)
  candidate_plans <- decoded[match(plans, unique_plans)]
  if (any(candidate_plans != parent_plan)) {
    rlang::abort("Saved sweep candidate risk_plan_json does not match parent sweep.",
                 class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
  }
  list(
    parent_hash = parent_hash,
    parent_plan = parent_plan,
    candidate_hashes = candidate_hashes,
    candidate_plans = candidate_plans
  )
}

ledgr_sweep_required_chr <- function(x, label) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    rlang::abort(
      sprintf("Saved sweep is missing %s.", label),
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  as.character(x)
}

ledgr_sweep_reconstruct_provenance_risk <- function(provenance, risk_chain_hash, risk_plan_json) {
  if (!is.list(provenance)) {
    rlang::abort(
      "Saved sweep candidate provenance is incompatible.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  if (!is.null(provenance$risk_chain_hash) &&
      !identical(as.character(provenance$risk_chain_hash), as.character(risk_chain_hash))) {
    rlang::abort(
      "Saved sweep candidate provenance risk_chain_hash does not match candidate row.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  if (!is.null(provenance$risk_plan_json) &&
      !identical(as.character(canonical_json(provenance$risk_plan_json)), as.character(risk_plan_json))) {
    rlang::abort(
      "Saved sweep candidate provenance risk_plan_json does not match candidate row.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  provenance$risk_chain_hash <- as.character(risk_chain_hash)
  provenance$risk_plan_json <- as.character(risk_plan_json)
  provenance
}

ledgr_sweep_first_reconstructed_provenance <- function(out) {
  for (provenance in out$provenance) {
    if (is.list(provenance)) {
      return(provenance)
    }
  }
  list()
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

ledgr_sweep_validate_reconstructed_identity <- function(parent, candidates, out) {
  parent_metric_hash <- as.character(parent$metric_context_hash[[1]])
  parent_cost_hash <- as.character(parent$cost_model_hash[[1]])
  parent_cost_plan <- as.character(parent$cost_plan_json[[1]])
  parent_risk_hash <- attr(out, "risk_chain_hash", exact = TRUE)
  parent_risk_plan <- attr(out, "risk_plan_json", exact = TRUE)
  # The saved quantity-step policy is read strictly from both JSON columns,
  # and every candidate must record its sweep's (quantity-step.R).
  parent_quantity_step <- ledgr_quantity_step_recorded(
    attr(out, "execution_assumptions", exact = TRUE),
    "Saved sweep quantity-step policy"
  )
  for (i in seq_len(nrow(candidates))) {
    provenance <- out$provenance[[i]]
    if (!identical(
      ledgr_quantity_step_recorded(provenance, "Saved sweep candidate quantity-step policy"),
      parent_quantity_step
    )) {
      rlang::abort("Saved sweep candidate quantity-step policy does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!identical(as.character(candidates$feature_set_hash[[i]]), as.character(provenance$feature_set_hash))) {
      rlang::abort("Saved sweep candidate feature_set_hash does not match provenance.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!identical(as.character(candidates$metric_context_hash[[i]]), parent_metric_hash)) {
      rlang::abort("Saved sweep candidate metric_context_hash does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!identical(as.character(candidates$cost_model_hash[[i]]), parent_cost_hash)) {
      rlang::abort("Saved sweep candidate cost_model_hash does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!is.null(provenance$cost_plan_json) &&
        !identical(ledgr_sweep_storage_json(provenance$cost_plan_json), ledgr_sweep_storage_json(parent_cost_plan))) {
      rlang::abort("Saved sweep candidate cost_plan_json does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!identical(as.character(out$risk_chain_hash[[i]]), parent_risk_hash) ||
        !identical(as.character(provenance$risk_chain_hash), parent_risk_hash)) {
      rlang::abort("Saved sweep candidate risk_chain_hash does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
    if (!identical(as.character(canonical_json(provenance$risk_plan_json)), parent_risk_plan)) {
      rlang::abort("Saved sweep candidate risk_plan_json does not match parent sweep.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
    }
  }
  invisible(TRUE)
}

ledgr_sweep_retention_from_json <- function(json) {
  record <- ledgr_json_read_nested(json)
  required <- c("retention_schema_version", "returns", "trades")
  if (is.list(record) &&
      length(record) == length(required) &&
      setequal(names(record), required)) {
    class(record) <- c("ledgr_sweep_retention", "list")
    return(tryCatch(
      ledgr_sweep_retention_normalize(record),
      error = function(e) {
        rlang::abort(
          "Saved sweep retention_json is incompatible.",
          class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"),
          parent = e
        )
      }
    ))
  }
  rlang::abort("Saved sweep retention_json is incompatible.", class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store"))
}

ledgr_sweep_records_tibble <- function(records) {
  if (!is.list(records) || length(records) == 0L) {
    return(tibble::tibble())
  }
  record_names <- names(records[[1L]])
  if (is.null(record_names)) {
    rlang::abort(
      "Saved sweep record JSON is incompatible.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_store")
    )
  }
  out <- stats::setNames(vector("list", length(record_names)), record_names)
  for (name in record_names) {
    values <- lapply(records, function(record) record[[name]])
    scalar <- vapply(
      values,
      function(value) {
        is.null(value) || (is.atomic(value) && length(value) == 1L)
      },
      logical(1)
    )
    if (all(scalar)) {
      out[[name]] <- vapply(
        values,
        function(value) {
          if (is.null(value) || length(value) == 0L || is.na(value)) {
            return(NA_character_)
          }
          as.character(value[[1]])
        },
        character(1)
      )
    } else {
      out[[name]] <- values
    }
  }
  tibble::as_tibble(out)
}

ledgr_sweep_retention_returns_from_json <- function(json) {
  tryCatch(
    ledgr_sweep_retention_from_json(json)$returns,
    error = function(e) NA_character_
  )
}

ledgr_sweep_retention_trades_from_json <- function(json) {
  tryCatch(
    ledgr_sweep_retention_from_json(json)$trades,
    error = function(e) NA_character_
  )
}

ledgr_sweep_optional_chr <- function(x) {
  if (length(x) != 1L || is.na(x)) {
    return(NA_character_)
  }
  as.character(x)
}
