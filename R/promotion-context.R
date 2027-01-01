ledgr_promotion_context_version <- "ledgr_promotion_v6"

# Identities ledgr_promote() compares between a candidate's sweep and the
# promoting experiment (LDG-3005). Saved sweeps retain these hashes.
# Promotion replays the candidate's own cost and risk plans.
ledgr_promotion_identities <- function(exp, strategy_hash = NULL) {
  out <- list(
    strategy_hash = strategy_hash %||% exp$strategy_admission$identity$digest,
    universe_hash = ledgr_record_hash("ledgr.universe", list(
      instrument_ids = as.character(exp$universe),
      universe_rule = if (is.null(exp$universe_rule)) NULL else unclass(exp$universe_rule)
    )),
    valuation_policy_hash = ledgr_record_hash("ledgr.valuation_policy", if (is.null(exp$valuation_policy)) NULL else unclass(exp$valuation_policy)),
    corporate_action_policy_hash = ledgr_record_hash("ledgr.corporate_action_policy", ledgr_corporate_action_policy_identity(exp$corporate_action_policy)),
    opening_hash = ledgr_record_hash("ledgr.opening", ledgr_config_normalize_opening(exp$opening, exp$opening$cash))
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
    SELECT r.status, r.feature_set_hash, r.config_binding, a.*, c.run_id AS completion_id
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
  check <- comparison(row$feature_set_hash[[1L]])
  if (!identical(row$promotion_context_version[[1L]], ledgr_promotion_context_version) ||
      !identical(row$source[[1L]], "ledgr_promote") ||
      !identical(row$note[[1L]], note %||% NA_character_) ||
      !identical(row$selected_position[[1L]], candidate$selected_position) ||
      !identical(ledgr_promotion_source_read(con, row), ledgr_promotion_source(candidate, check)$value,
                 num.eq = FALSE)) {
    conflict()
  }
  stored <- ledgr_promotion_read_members(con, row)
  expected <- ledgr_promotion_members(run_id, candidate$selection_view)$members
  if (!identical(as.list(stored$members), as.list(expected), num.eq = FALSE) ||
      !identical(stored$params, unname(candidate$selection_view$params), num.eq = FALSE) ||
      !identical(stored$feature_params, ledgr_view_features(candidate$selection_view), num.eq = FALSE)) {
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
    config <- ledgr_run_config_read(con, run_id, row)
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
  view <- candidate$selection_view
  audit <- ledgr_promotion_members(bt$run_id, view)
  members <- audit$members
  source <- ledgr_promotion_source(candidate, identity_check)
  binding <- ledgr_run_record_hash(source, "source")
  ledgr_store_transaction(con, function() {
    ledgr_store_append(con, "run_promotion_members", members)
    ledgr_parameter_write(con, "promotion", bt$run_id, rep(members$member, 2L),
                          rep(c("strategy", "feature"), each = nrow(view)),
                          c(members$strategy_hash, members$feature_hash),
                          c(unname(view$params), ledgr_view_features(view)))
    ledgr_parameter_write(con, "promotion_record", bt$run_id, c(1L, members$member),
                          c("source", rep.int("summary", nrow(members))),
                          c(binding, members$summary_binding), c(list(source), audit$records))
    # Publish the pointer last. A late refusal rolls back all audit evidence
    # without disturbing the committed run or its independent parameter owners.
    DBI::dbExecute(con, ledgr_sql(con, "
      INSERT INTO {run}run_promotion_context (
        run_id, promotion_context_version, source, promoted_at_utc,
        note, selected_position, source_binding, member_count
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"),
      params = list(bt$run_id, ledgr_promotion_context_version, "ledgr_promote",
                    as.POSIXct(Sys.time(), tz = "UTC"), note %||% NA_character_,
                    candidate$selected_position, binding,
                    nrow(view)))
  })
  invisible(TRUE)
}

ledgr_promotion_source <- function(candidate, identity_check = NULL) {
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
    candidate_seed_contract = candidate$provenance$candidate_seed_contract,
    pulse_seed_contract = candidate$provenance$pulse_seed_contract,
    evaluation_scope = meta$evaluation_scope %||% candidate$provenance$evaluation_scope,
    strategy_hash = meta$strategy_hash %||% candidate$provenance$strategy_hash,
    strategy_name = meta$strategy_name,
    strategy_source_capture_method = meta$strategy_source_capture_method,
    feature_union_hash = meta$feature_union_hash,
    metric_context = metric_context_record,
    metric_context_hash = meta$metric_context_hash,
    metric_context_version = meta$metric_context_version,
    risk_chain_hash = meta$risk_chain_hash %||% candidate$provenance$risk_chain_hash,
    risk_plan = meta$risk_plan %||% candidate$provenance$risk_plan,
    identity_check = identity_check
  )
  strategy_schedule <- meta$strategy_schedule %||% candidate$provenance$strategy_schedule
  if (!is.null(strategy_schedule)) {
    out$strategy_schedule <- strategy_schedule
    out$schedule_hash <- meta$strategy_schedule_hash %||% candidate$provenance$schedule_hash
    out$resolved_schedule <- candidate$provenance$resolved_schedule
    out$resolved_schedule_hash <- candidate$provenance$resolved_schedule_hash
  }
  ledgr_run_record(out)
}

ledgr_candidate_summary_record <- function(view, i) {
  provenance <- view$provenance[[i]]
  # Only the verified single-test source has absent errors in its compact
  # record. Its full selection view still owes both typed missing values.
  test <- !is.null(provenance[["walk_forward"]])
  if (test) provenance["walk_forward"] <- list(NULL)
  warnings <- view[["warnings"]][[i]] %||% list()
  field <- function(key) {
    value <- view[[key]][[i]]
    if (length(value)) ledgr_summary_value(value)
  }
  list(
    candidate_id = field("candidate_id"),
    metric_fields = intersect(.ledgr_sweep_metrics, names(view)),
    status = field("status"),
    execution_seed = field("execution_seed"),
    risk_chain_hash = field("risk_chain_hash"),
    risk_plan = provenance$risk_plan,
    provenance = provenance,
    n_warnings = length(warnings),
    warning_classes = ledgr_warning_classes(warnings),
    error_class = if (!test) field("error_class"),
    error_msg = if (!test) field("error_msg")
  )
}

ledgr_summary_value <- function(value) {
  if (!is.numeric(value) && !is.character(value) && !is.logical(value)) {
    rlang::abort(
      sprintf("Unsupported candidate-summary scalar type: %s.", paste(class(value), collapse = "/")),
      class = "ledgr_invalid_promotion_context_summary"
    )
  }
  if (length(value) == 1L) value
}

ledgr_warning_classes <- function(warnings) {
  classes <- unlist(lapply(warnings, function(x) ledgr_warning_record(x)$class), use.names = FALSE)
  sort(unique(as.character(classes)), method = "radix")
}

#' Read promotion context for a promoted run
#'
#' @param bt A `ledgr_backtest`.
#' @return Parsed promotion context, or `NULL` when no promotion audit is
#'   stored. This includes direct runs and promotions for which
#'   [ledgr_promote()] warned with `ledgr_promotion_context_write_failed`.
#'   `NULL` alone does not establish a direct run.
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
#' `selected_position` indexes `candidate_summary` in the order supplied to
#' `ledgr_candidate()`. Each member holds native `params`, `feature_params`
#' and `provenance`. For a walk-forward selection, see
#' `selected_candidate$provenance$walk_forward` for the source fold and
#' training and test scores. A missing score is `NA_real_`.
#' The one-member view has `selected_position` 1. Its `candidate_row` is the
#' tested fold number, even when an earlier fold supplied the selection.
#' The original training grid position is unknown.
#'
#' The current format is `ledgr_promotion_v6`. Its `identity_check` records
#' both sides of the comparison (`candidate`, `promoting`), the identities
#' that differed (`mismatched`) and those unavailable for comparison
#' (`not_recorded`). Compare `selected_strategy` and `executed_strategy` to
#' see which strategy was selected and which ran. `strategy_differences`
#' names the components that changed. The audit also preserves authored
#' and candidate-resolved strategy schedules.
#'
#' Printing is bounded to about a dozen lines read from the value alone: run,
#' source and promotion time, note, the selected candidate with compact
#' settings, the selection rationale and scores by role, and the identity
#' check. `unclass(x)` shows the full record; printing returns `x` invisibly.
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

#' @rdname ledgr_promotion_context
#' @param x A `ledgr_promotion_context` object.
#' @param ... Unused.
#' @export
print.ledgr_promotion_context <- function(x, ...) {
  width <- ledgr_display_width()
  label <- function(name) ledgr_pad_text(paste0(name, ":"), 11L)
  # Every value line is bounded in physical lines: embedded line breaks split
  # the text before wrapping, and each kept line fits the width.
  emit <- function(name, text, max_lines = 1L) {
    pieces <- strsplit(text, "\r?\n")[[1L]]
    if (!length(pieces)) pieces <- ""
    lines <- ledgr_wrap_text(pieces, width = width - 12L)
    lines <- paste0(c(paste0(label(name), " "), rep(strrep(" ", 12L), length(lines) - 1L)), lines)
    if (length(lines) > max_lines) {
      lines <- lines[seq_len(max_lines)]
      lines[[max_lines]] <- paste0(ledgr_clip_text(lines[[max_lines]], width - 4L), " ...")
    }
    cat(ledgr_clip_text(lines, width), sep = "\n")
  }
  scalar <- function(value, missing = "-") {
    if (length(value) == 1L && !is.na(value) && nzchar(as.character(value))) as.character(value) else missing
  }
  # Scores in the sweep print's units; a missing score reads unavailable.
  score <- function(value, metric) {
    if (length(value) != 1L || !is.numeric(value) || is.na(value)) return("unavailable")
    ledgr_format_metric(value, metric)
  }
  # Identifiers keep their start and end when they pass the line.
  ident <- function(value, room) ledgr_clip_middle(scalar(value), max(12L, room))
  selected <- x$selected_candidate %||% list()
  source <- x$source_sweep %||% list()
  provenance <- selected$provenance %||% list()
  walk <- provenance$walk_forward
  cat("ledgr promotion context\n")
  emit("Run", ident(x$run_id, width - 12L))
  if (is.list(walk)) {
    emit("Source", sprintf("walk-forward session %s, fold %s",
                           ledgr_clip_middle(scalar(walk$session_id), 19L), scalar(walk$fold_seq)))
  } else {
    scope <- scalar(source$evaluation_scope %||% provenance$evaluation_scope)
    emit("Source", sprintf("sweep %s (%s)", ident(source$sweep_id, width - 12L - 9L - nchar(scope)), scope))
  }
  promoted <- x$promoted_at_utc
  emit("Promoted", if (length(promoted) == 1L && !is.na(promoted)) {
    format(promoted, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")
  } else {
    "-"
  })
  emit("Note", scalar(x$note, "none"), max_lines = 3L)
  members <- length(x$candidate_summary)
  member <- sprintf(", member %s of %d", scalar(x$selected_position), members)
  emit("Selected", paste0(ident(selected$candidate_id, width - 12L - nchar(member)), member))
  emit("Strategy", ledgr_settings_text(selected$params %||% list()))
  emit("Features", ledgr_settings_text(selected$feature_params %||% list()))
  if (is.list(walk)) {
    source_text <- if (identical(walk$selection_source, "previous")) {
      sprintf("reused from training fold %s", scalar(walk$selection_source_fold_seq))
    } else {
      sprintf("selected on training fold %s", scalar(walk$fold_seq))
    }
    rationale <- scalar(walk$selection_rationale, "")
    emit("Rationale", if (nzchar(rationale)) paste0(source_text, ": ", rationale) else source_text, max_lines = 2L)
    metric <- scalar(walk$selection_metric)
    emit("Scores", sprintf("%s train %s, test %s", metric,
                           score(walk$selected_train_metric_value, metric),
                           score(walk$selected_test_metric_value, metric)))
  } else {
    shown <- intersect(c("sharpe_ratio", "total_return"), names(selected))
    parts <- vapply(shown, function(name) paste(name, score(selected[[name]], name)), character(1))
    emit("Scores", if (length(parts)) paste0("sweep ", paste(parts, collapse = ", ")) else "none recorded")
  }
  check <- x$identity_check %||% list()
  differs <- c(check$mismatched, check$strategy_differences)
  identity <- if (length(differs)) {
    sprintf("differs in %s", paste(unique(differs), collapse = ", "))
  } else {
    sprintf("all %d recorded identities match", length(check$candidate))
  }
  if (length(check$not_recorded)) {
    identity <- sprintf("%s; not recorded: %s", identity, paste(check$not_recorded, collapse = ", "))
  }
  emit("Identity", identity, max_lines = 2L)
  cat(ledgr_wrap_text("Full record: unclass(x); every member in x$candidate_summary.",
                      width = width), sep = "\n")
  invisible(x)
}

#' Read promotion context from an experiment store
#'
#' @param exp A `ledgr_experiment`.
#' @param run_id Run identifier in the experiment's snapshot.
#' @return Parsed promotion context, or `NULL` when no promotion audit is
#'   stored. This includes direct runs and promotions for which
#'   [ledgr_promote()] warned with `ledgr_promotion_context_write_failed`.
#'   `NULL` alone does not establish a direct run.
#' @details
#' Reads the same compact promotion context as [ledgr_promotion_context()] from
#' the experiment store without executing strategy code. Archived runs are
#' included. An unknown run ID, a run from another snapshot, or an audit with no
#' owning run signals `ledgr_run_not_found`. Source sweep metric context and
#' committed run metric context remain separate.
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
  run_id <- enc2utf8(as.character(run_id))
  opened <- ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  row <- ledgr_run_store_fetch(opened$con, include_archived = TRUE, run_id = run_id,
    snapshot_id = exp$snapshot$snapshot_id)
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
  }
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
  ledgr_parse_promotion_context(con, row)
}

ledgr_parse_promotion_context <- function(con, row) {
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
  source_sweep <- ledgr_promotion_source_read(con, row)
  audit <- ledgr_promotion_read_members(con, row)
  selected <- row$selected_position[[1L]]
  structure(list(
    run_id = as.character(row$run_id[[1]]),
    promotion_context_version = as.character(row$promotion_context_version[[1]]),
    source = as.character(row$source[[1]]),
    promoted_at_utc = as.POSIXct(row$promoted_at_utc[[1]], tz = "UTC"),
    note = if (is.na(row$note[[1]])) NULL else as.character(row$note[[1]]),
    selected_position = selected,
    selected_candidate = audit$records[[selected]],
    source_sweep = source_sweep,
    candidate_summary = audit$records,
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

ledgr_promotion_source_read <- function(con, row) {
  source <- ledgr_parameter_read(con, "promotion_record", row$run_id, 1L, "source", row$source_binding)[[1L]]$value
  ledgr_check_seed_markers(source)
  source
}
