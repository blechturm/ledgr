ledgr_promotion_context_version <- "ledgr_promotion_v4"

# Identities ledgr_promote() compares between a candidate's sweep and the
# promoting experiment (LDG-3005). They are hashes, so they survive a saved
# sweep's JSON round trip unchanged. Cost and risk are not compared: promotion
# replays the candidate's own.
ledgr_promotion_identities <- function(exp, strategy_hash = NULL) {
  hash <- function(x) digest::digest(canonical_json(x), algo = "sha256")
  out <- list(
    strategy_hash = strategy_hash %||% exp$strategy_admission$identity$digest,
    universe_hash = hash(list(
      instrument_ids = as.character(exp$universe),
      universe_rule = if (is.null(exp$universe_rule)) NULL else unclass(exp$universe_rule)
    )),
    valuation_policy_hash = hash(if (is.null(exp$valuation_policy)) NULL else unclass(exp$valuation_policy)),
    corporate_action_policy_hash = hash(ledgr_corporate_action_policy_identity(exp$corporate_action_policy)),
    opening_hash = hash(ledgr_config_normalize_opening(exp$opening, exp$opening$cash))
  )
  schedule_hash <- ledgr_strategy_schedule_hash(
    ledgr_strategy_schedule_declaration(exp$strategy)
  )
  if (!is.null(schedule_hash)) {
    out$schedule_hash <- schedule_hash
  }
  out
}

# Detached rows carry the same strategy components as a full sweep.
ledgr_promotion_identity_check <- function(candidate, promoting, selected, executed) {
  fields <- union(names(promoting), names(candidate))
  recorded <- vapply(fields, function(f) is.character(candidate[[f]]) && length(candidate[[f]]) == 1L, logical(1))
  differs <- vapply(fields, function(f) recorded[[f]] && !identical(candidate[[f]], promoting[[f]]), logical(1))
  if ("schedule_hash" %in% fields) {
    recorded[["schedule_hash"]] <- TRUE
    differs[["schedule_hash"]] <- !identical(
      candidate$schedule_hash,
      promoting$schedule_hash
    )
  }
  list(
    candidate = candidate[intersect(fields[recorded], names(candidate))],
    promoting = promoting,
    mismatched = fields[differs],
    not_recorded = fields[!recorded],
    selected_strategy = selected,
    executed_strategy = executed,
    strategy_differences = ledgr_strategy_differences(selected, executed)
  )
}

ledgr_strategy_differences <- function(a, b) {
  fields <- ledgr_strategy_component_names
  fields[unlist(a$components, use.names = FALSE) != unlist(b$components, use.names = FALSE)]
}

# S14. Read before execution. A committed result cannot retrospectively
# acquire a selection, even when publication stopped before DONE.
ledgr_promotion_prior <- function(snapshot, run_id, candidate, note, comparison) {
  # ledgr_promote_impl already holds the checked snapshot connection.
  con <- snapshot_state(snapshot)$con
  row <- DBI::dbGetQuery(con, ledgr_sql(con, "
    SELECT r.status, r.config_json, a.*, c.run_id AS completion_id
    FROM {run}runs r
    LEFT JOIN {run}run_promotion_context a ON r.run_id = a.run_id
    LEFT JOIN {run}run_completion c ON r.run_id = c.run_id
    WHERE r.run_id = ?"), params = list(run_id))
  if (!nrow(row)) return(FALSE)
  conflict <- function() {
    rlang::abort(sprintf("Run '%s' cannot accept this selection. Promote under a fresh run ID.", run_id),
                 class = "ledgr_selection_conflict")
  }
  if (nrow(row) != 1L) conflict()
  if (is.na(row$run_id[[1L]])) {
    if (!is.na(row$completion_id[[1L]]) || !row$status[[1L]] %in% c("CREATED", "FAILED", "RUNNING")) conflict()
    return(FALSE)
  }
  # The normal run admission will independently require the exact same
  # execution config, including its feature set, before reuse or restart.
  config <- ledgr_json_read_config(row$config_json[[1L]])
  check <- comparison(config$features$feature_set_hash)
  if (!identical(row$promotion_context_version[[1L]], ledgr_promotion_context_version) ||
      !identical(row$source[[1L]], "ledgr_promote") ||
      !identical(row$note[[1L]], note %||% NA_character_) ||
      !identical(row$selected_candidate_json[[1L]], as.character(ledgr_selected_candidate_json(candidate))) ||
      !identical(row$source_sweep_json[[1L]], as.character(ledgr_source_sweep_json(candidate, check))) ||
      !identical(row$candidate_summary_json[[1L]], as.character(ledgr_candidate_summary_json(candidate$selection_view)))) {
    conflict()
  }
  # An audit can only follow a successful commit. Never turn a lost
  # completion into permission to erase that run and start again.
  if (is.na(row$completion_id[[1L]]) || !row$status[[1L]] %in% c("DONE", "INCOMPLETE", "FAILED", "RUNNING")) {
    conflict()
  }
  # The runner validates other terminal evidence on entry. Its DONE
  # fast return skips this check, so prove that case here before reuse.
  if (identical(row$status[[1L]], "DONE")) {
    if (!identical(config$data$snapshot_id, snapshot$snapshot_id)) conflict()
    window <- config$backtest
    provider <- if (ledgr_availability_config_active(config)) {
      ledgr_availability_session_source(con, snapshot$snapshot_id)
    } else {
      # Read the same distinct axis as execution without hydrating bars.
      axis <- ledgr_bar_axis(snapshot, config$universe$instrument_ids, window$start_ts_utc,
                             window$final_execution_ts_utc %||% window$end_ts_utc)
      list(sessions = ledgr_bar_native_sessions(axis))
    }
    calendar <- ledgr_availability_run_calendar(provider, window$start_ts_utc,
                                                window$end_ts_utc, window$final_execution_ts_utc)
    completion <- ledgr_run_completion_validate(
      ledgr_run_completion_read(con, run_id, required = TRUE), run_id, calendar
    )
    if (!identical(completion$intended_terminal_status[[1L]], "DONE")) conflict()
  }
  TRUE
}

ledgr_promote_write_context_or_warn <- function(bt, candidate, note = NULL, identity_check = NULL) {
  tryCatch(
    {
      ledgr_write_promotion_context(bt, candidate, note = note, identity_check = identity_check)
      invisible(TRUE)
    },
    error = function(e) {
      rlang::warn(
        sprintf(
          "Committed run '%s' succeeded, but promotion context was not written: %s",
          bt$run_id,
          conditionMessage(e)
        ),
        class = "ledgr_promotion_context_write_failed"
      )
      invisible(FALSE)
    }
  )
}

ledgr_write_promotion_context <- function(bt, candidate, note = NULL, identity_check = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_args")
  }
  if (!inherits(candidate, "ledgr_sweep_candidate")) {
    rlang::abort("`candidate` must be a ledgr_sweep_candidate object.", class = "ledgr_invalid_args")
  }

  opened <- ledgr_run_store_open(bt$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  con <- opened$con
  DBI::dbExecute(
    con,
    ledgr_sql(con, "
    INSERT INTO {run}run_promotion_context (
      run_id,
      promotion_context_version,
      source,
      promoted_at_utc,
      note,
      selected_candidate_json,
      source_sweep_json,
      candidate_summary_json
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    "),
    params = list(
      bt$run_id,
      ledgr_promotion_context_version,
      "ledgr_promote",
      as.POSIXct(Sys.time(), tz = "UTC"),
      note %||% NA_character_,
      ledgr_selected_candidate_json(candidate),
      ledgr_source_sweep_json(candidate, identity_check),
      ledgr_candidate_summary_json(candidate$selection_view)
    )
  )
  invisible(TRUE)
}

ledgr_selected_candidate_json <- function(candidate) {
  canonical_json(ledgr_candidate_summary_record(candidate$row[1, , drop = FALSE])[[1]])
}

ledgr_source_sweep_json <- function(candidate, identity_check = NULL) {
  meta <- candidate$sweep_meta
  if (!is.list(meta)) {
    meta <- list()
  }
  metric_context <- meta$metric_context
  metric_context_record <- if (inherits(metric_context, "ledgr_metric_context")) {
    ledgr_metric_context_record(metric_context)
  } else if (is.list(metric_context)) {
    metric_context
  } else {
    NULL
  }
  out <- list(
    sweep_id = meta$sweep_id,
    snapshot_id = meta$snapshot_id,
    snapshot_hash = meta$snapshot_hash %||% candidate$provenance$snapshot_hash,
    scoring_range = meta$scoring_range,
    universe = meta$universe,
    master_seed = meta$master_seed %||% candidate$provenance$master_seed,
    seed_contract = meta$seed_contract %||% candidate$provenance$seed_contract,
    evaluation_scope = meta$evaluation_scope %||% candidate$provenance$evaluation_scope,
    strategy_hash = meta$strategy_hash %||% candidate$provenance$strategy_hash,
    strategy_name = meta$strategy_name,
    strategy_source_capture_method = meta$strategy_source_capture_method,
    feature_union_hash = meta$feature_union_hash,
    metric_context = metric_context_record,
    metric_context_hash = meta$metric_context_hash,
    metric_context_version = meta$metric_context_version,
    risk_chain_hash = meta$risk_chain_hash %||% candidate$provenance$risk_chain_hash,
    risk_plan_json = meta$risk_plan_json %||% candidate$provenance$risk_plan_json,
    identity_check = identity_check
  )
  # A walk-forward candidate names its pulse-seed rule beside `seed_contract`.
  pulse_seed_contract <- meta$pulse_seed_contract %||% candidate$provenance$pulse_seed_contract
  if (!is.null(pulse_seed_contract)) {
    out$pulse_seed_contract <- pulse_seed_contract
  }
  strategy_schedule <- meta$strategy_schedule %||% candidate$provenance$strategy_schedule
  if (!is.null(strategy_schedule)) {
    out$strategy_schedule <- strategy_schedule
    out$schedule_hash <- meta$strategy_schedule_hash %||% candidate$provenance$schedule_hash
    out$resolved_schedule <- candidate$provenance$resolved_schedule
    out$resolved_schedule_hash <- candidate$provenance$resolved_schedule_hash
  }
  canonical_json(out)
}

ledgr_candidate_summary_json <- function(selection_view) {
  canonical_json(ledgr_candidate_summary_records(selection_view))
}

ledgr_candidate_summary_records <- function(selection_view) {
  view <- tibble::as_tibble(selection_view)
  if (nrow(view) < 1L) {
    return(list())
  }
  lapply(seq_len(nrow(view)), function(i) {
    ledgr_candidate_summary_record(view[i, , drop = FALSE])[[1]]
  })
}

ledgr_candidate_summary_record <- function(row) {
  list(list(
    candidate_id = ledgr_summary_scalar(row, "candidate_id", NULL),
    candidate_row = ledgr_summary_scalar(row, "candidate_row", NULL),
    status = ledgr_summary_scalar(row, "status", NULL),
    final_equity = ledgr_summary_scalar(row, "final_equity", NULL),
    total_return = ledgr_summary_scalar(row, "total_return", NULL),
    annualized_return = ledgr_summary_scalar(row, "annualized_return", NULL),
    volatility = ledgr_summary_scalar(row, "volatility", NULL),
    sharpe_ratio = ledgr_summary_scalar(row, "sharpe_ratio", NULL),
    max_drawdown = ledgr_summary_scalar(row, "max_drawdown", NULL),
    n_trades = ledgr_summary_scalar(row, "n_trades", NULL),
    win_rate = ledgr_summary_scalar(row, "win_rate", NULL),
    avg_trade = ledgr_summary_scalar(row, "avg_trade", NULL),
    time_in_market = ledgr_summary_scalar(row, "time_in_market", NULL),
    execution_seed = ledgr_summary_scalar(row, "execution_seed", NULL),
    risk_chain_hash = ledgr_summary_scalar(row, "risk_chain_hash", NULL),
    risk_plan_json = ledgr_summary_provenance_scalar(row, "risk_plan_json", NULL),
    params_json = canonical_json(row$params[[1]]),
    feature_params_json = if ("feature_params" %in% names(row)) canonical_json(row$feature_params[[1]]) else canonical_json(list()),
    provenance_json = canonical_json(row$provenance[[1]]),
    n_warnings = length(ledgr_summary_warnings(row)),
    warning_classes = ledgr_warning_classes(ledgr_summary_warnings(row)),
    error_class = ledgr_summary_scalar(row, "error_class", NULL),
    error_msg = ledgr_summary_scalar(row, "error_msg", NULL)
  ))
}

ledgr_summary_scalar <- function(row, column, default) {
  if (!column %in% names(row)) {
    return(default)
  }
  value <- row[[column]][[1]]
  if (length(value) == 0L) {
    return(default)
  }
  ledgr_json_safe_scalar(value, default)
}

ledgr_summary_provenance_scalar <- function(row, name, default) {
  if (!"provenance" %in% names(row)) {
    return(default)
  }
  provenance <- row$provenance[[1]]
  if (!is.list(provenance)) {
    return(default)
  }
  value <- provenance[[name]]
  if (is.null(value)) {
    return(default)
  }
  ledgr_json_safe_scalar(value, default)
}

ledgr_json_safe_scalar <- function(value, default) {
  if (is.numeric(value)) {
    value <- as.numeric(value)
    if (length(value) != 1L || is.na(value) || !is.finite(value)) {
      return(default)
    }
    if (!is.null(default) && is.integer(default)) {
      return(as.integer(value))
    }
    return(value)
  }
  if (is.character(value)) {
    if (length(value) != 1L || is.na(value)) {
      return(default)
    }
    return(value)
  }
  if (is.logical(value)) {
    if (length(value) != 1L || is.na(value)) {
      return(default)
    }
    return(value)
  }
  rlang::abort(
    sprintf("Unsupported candidate-summary scalar type: %s.", paste(class(value), collapse = "/")),
    class = "ledgr_invalid_promotion_context_summary"
  )
}

ledgr_summary_warnings <- function(row) {
  if (!"warnings" %in% names(row)) {
    return(list())
  }
  warnings <- row$warnings[[1]]
  if (is.null(warnings)) {
    return(list())
  }
  warnings
}

ledgr_warning_classes <- function(warnings) {
  classes <- unique(unlist(lapply(warnings, class), use.names = FALSE))
  sort(as.character(classes), method = "radix")
}

#' Read promotion context for a promoted run
#'
#' @param bt A `ledgr_backtest`.
#' @return Parsed promotion context, or `NULL` for direct runs.
#' @details
#' Promotion context is compact selection-audit metadata written by
#' [ledgr_promote()]. It stores the selected candidate, source sweep metadata,
#' and the filtered/sorted candidate-summary view used at selection time. It is
#' not a full sweep artifact and does not store full ledger rows or equity
#' curves for all candidates. For sweep-promoted runs,
#' `ledgr_metric_context(ledgr_promotion_context(bt))` returns the source sweep
#' metric context used to rank the candidate. The committed run's own metric
#' context remains available from `ledgr_metric_context(bt)`.
#'
#' The current format is `ledgr_promotion_v4`. Its `identity_check` records
#' both sides of the comparison (`candidate`, `promoting`), the identities
#' that differed (`mismatched`) and those unavailable for comparison
#' (`not_recorded`). Compare `selected_strategy` and `executed_strategy` to
#' see which strategy was selected and which ran. `strategy_differences`
#' names the components that changed. The audit also preserves authored
#' and candidate-resolved strategy schedules.
#'
#' @section Articles:
#' Exploratory sweeps and promotion:
#' `vignette("sweeps", package = "ledgr")`
#' `system.file("doc", "sweeps.html", package = "ledgr")`
#' @export
ledgr_promotion_context <- function(bt) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_args")
  }
  opened <- ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  ledgr_fetch_promotion_context(opened$con, bt$run_id)
}

#' Read promotion context from an experiment store
#'
#' @param exp A `ledgr_experiment`.
#' @param run_id Run identifier.
#' @return Parsed promotion context, or `NULL` for direct runs.
#' @details
#' Reads the same compact promotion context as [ledgr_promotion_context()] from
#' the experiment store without executing strategy code. Source sweep metric
#' context and committed run metric context remain separate.
#'
#' @section Articles:
#' Exploratory sweeps and promotion:
#' `vignette("sweeps", package = "ledgr")`
#' `system.file("doc", "sweeps.html", package = "ledgr")`
#' @export
ledgr_run_promotion_context <- function(exp, run_id) {
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_args")
  }
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  opened <- ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  ledgr_fetch_promotion_context(opened$con, run_id)
}

ledgr_fetch_promotion_context <- function(con, run_id) {
  ledgr_store_assert_current(con)
  row <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT *
    FROM {run}run_promotion_context
    WHERE run_id = ?
    "),
    params = list(run_id)
  )
  if (nrow(row) == 0L) {
    return(NULL)
  }
  ledgr_parse_promotion_context(row[1, , drop = FALSE])
}

ledgr_parse_promotion_context <- function(row) {
  version <- as.character(row$promotion_context_version[[1L]])
  if (!identical(version, ledgr_promotion_context_version)) {
    rlang::abort(
      sprintf(
        "Stored promotion context version %s is not current; required %s.",
        version,
        ledgr_promotion_context_version
      ),
      class = "ledgr_invalid_store"
    )
  }
  source_sweep <- ledgr_parse_source_sweep_record(row$source_sweep_json[[1]])
  structure(list(
    run_id = as.character(row$run_id[[1]]),
    promotion_context_version = as.character(row$promotion_context_version[[1]]),
    source = as.character(row$source[[1]]),
    promoted_at_utc = as.POSIXct(row$promoted_at_utc[[1]], tz = "UTC"),
    note = if (is.na(row$note[[1]])) NULL else as.character(row$note[[1]]),
    selected_candidate = ledgr_parse_candidate_summary_record(row$selected_candidate_json[[1]]),
    source_sweep = source_sweep,
    candidate_summary = ledgr_parse_candidate_summary(row$candidate_summary_json[[1]]),
    identity_check = ledgr_parse_identity_check(source_sweep$identity_check)
  ), class = c("ledgr_promotion_context", "list"))
}

ledgr_parse_identity_check <- function(record) {
  if (!is.list(record)) ledgr_strategy_mismatch()
  ledgr_strategy_validate_identity(record$selected_strategy, record$candidate$strategy_hash)
  ledgr_strategy_validate_identity(record$executed_strategy, record$promoting$strategy_hash)
  differences <- ledgr_strategy_differences(record$selected_strategy, record$executed_strategy)
  if (!"strategy_differences" %in% names(record) ||
      !identical(differences, as.character(unlist(record$strategy_differences, use.names = FALSE)))) {
    ledgr_strategy_mismatch()
  }
  list(
    selected_strategy = record$selected_strategy,
    executed_strategy = record$executed_strategy,
    strategy_differences = differences,
    candidate = lapply(record$candidate, as.character),
    promoting = lapply(record$promoting, as.character),
    mismatched = as.character(unlist(record$mismatched, use.names = FALSE)),
    not_recorded = as.character(unlist(record$not_recorded, use.names = FALSE))
  )
}

ledgr_parse_json_field <- function(json) {
  ledgr_json_read_nested(json)
}

ledgr_parse_candidate_summary <- function(json) {
  records <- ledgr_parse_json_field(json)
  lapply(records, ledgr_normalize_candidate_summary_record)
}

ledgr_parse_candidate_summary_record <- function(json) {
  ledgr_normalize_candidate_summary_record(ledgr_parse_json_field(json))
}

ledgr_normalize_candidate_summary_record <- function(record) {
  if (!is.null(record$warning_classes)) {
    record$warning_classes <- as.character(unlist(record$warning_classes, use.names = FALSE))
  }
  if (!is.null(record$execution_seed)) {
    record$execution_seed <- as.integer(record$execution_seed)
  }
  if (!is.null(record$n_trades)) {
    record$n_trades <- as.integer(record$n_trades)
  }
  if (!is.null(record$n_warnings)) {
    record$n_warnings <- as.integer(record$n_warnings)
  }
  record
}

ledgr_parse_source_sweep_record <- function(json) {
  record <- ledgr_parse_json_field(json)
  if (!is.null(record$master_seed)) {
    record$master_seed <- as.integer(record$master_seed)
  }
  record
}
