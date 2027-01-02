# Selection position is local to this ordered view. A detached table need
# not know which rows its author kept from the original grid.
ledgr_view_features <- function(view) {
  if ("feature_params" %in% names(view)) return(unname(view$feature_params))
  # Verify every empty record against its independent binding below.
  rep(list(list()), nrow(view))
}

ledgr_selection_invalid <- function() {
  rlang::abort(
    paste("Keep full sweep rows with consistent status, completion, errors and inputs for every member.",
          "The selected row and position must match the candidate."),
    class = c("ledgr_invalid_sweep_candidate_input", "ledgr_invalid_args")
  )
}

ledgr_selection_evidence <- function(view) {
  invalid <- ledgr_selection_invalid
  fields <- c("candidate_id", "params", "provenance", "execution_seed")
  if (!is.data.frame(view) || nrow(view) < 1L || anyDuplicated(names(view)) ||
      !all(fields %in% names(view))) invalid()
  for (field in c(fields, intersect(c("candidate_row", "feature_params"), names(view)))) {
    x <- view[[field]]
    type <- switch(field, candidate_id = "character", candidate_row = , execution_seed = "integer", "list")
    if (typeof(x) != type || is.object(x) || !is.null(dim(x)) || length(x) != nrow(view)) invalid()
  }
  if (anyNA(view$candidate_id) || any(!nzchar(view$candidate_id)) ||
      ("candidate_row" %in% names(view) && (anyNA(view$candidate_row) || any(view$candidate_row < 1L)))) invalid()
  # A single test can have a final carried execution. Its source, fold and
  # draw are bound in ledgr_validate_selection before either operation succeeds.
  p <- view$provenance[[1L]]
  fill <- attr(view, "walk_forward_boundary_fill", exact = TRUE)
  carry <- !is.null(fill) && nrow(view) == 1L && is.list(p) &&
    identical(p[["evaluation_scope"]], "walk_forward") &&
    identical(fill, view[["last_executed_ts_utc"]])
  ledgr_evaluation_eligible(view, invalid, allow_carry = carry)
}

# Only an admitted single-test selection has the compact walk-forward
# encoding. Bind both full keys to the recorded pair and each window's draw.
ledgr_validate_test_selection <- function(candidate, p) {
  invalid <- ledgr_selection_invalid
  wf <- p[["walk_forward"]]
  meta <- candidate$sweep_meta
  if (nrow(candidate$selection_view) != 1L || !identical(candidate$status, "DONE") ||
      !is.list(wf) || anyDuplicated(names(wf)) || !setequal(names(wf), names(.ledgr_selection_fields)) ||
      !identical(meta[["evaluation_scope"]], "walk_forward") ||
      !identical(meta[["sweep_id"]], wf$session_id) || !identical(wf$fold_seq, candidate$candidate_row)) invalid()
  for (field in names(.ledgr_selection_fields)) {
    value <- wf[[field]]
    if (field == "selection_rationale" && is.null(value)) next
    if (length(value) != 1L || !is.vector(value, typeof(.ledgr_selection_fields[[field]])) ||
        (!is.double(value) && is.na(value)) || (is.character(value) && !nzchar(value))) invalid()
  }
  if (!identical(wf$test_run_id, ledgr_walk_forward_test_run_id(
        wf$session_id, wf$fold_seq, wf$test_candidate_key)) ||
      !wf$selection_source %in% c("train", "previous") || wf$selection_source_fold_seq < 1L ||
      wf$selection_source_fold_seq > wf$fold_seq ||
      (wf$selection_source == "train") != (wf$selection_source_fold_seq == wf$fold_seq)) invalid()
  schedule <- ledgr_strategy_schedule_identity(p[["strategy_schedule"]], candidate$params)
  key <- function(seed) {
    ledgr_walk_forward_candidate_key(
      p$params_hash, p$feature_params_hash, p$strategy_hash, p$feature_set_hash, p$alias_map_hash,
      meta[["metric_context_hash"]], p$cost_model_hash, p$risk_chain_hash, seed, schedule, p[["quantity_step"]])
  }
  train_seed <- ledgr_walk_forward_execution_seed(p$master_seed, wf$fold_seq, "train",
                                                  p$params_hash, p$feature_params_hash)
  if (!identical(key(candidate$execution_seed), wf$test_candidate_key) ||
      !identical(key(train_seed), wf$train_candidate_key)) invalid()
}

ledgr_validate_selection <- function(candidate, exp = NULL) {
  view <- candidate$selection_view
  pos <- candidate$selected_position
  invalid <- ledgr_selection_invalid
  if (!is.vector(pos, "integer") || length(pos) != 1L || is.na(pos) ||
      pos < 1L || pos > nrow(view) ||
      !identical(candidate$row, view[pos, , drop = FALSE], num.eq = FALSE)) invalid()
  feature <- ledgr_view_features(view)
  original <- if ("candidate_row" %in% names(view)) view$candidate_row[[pos]]
  if (!identical(candidate$candidate_id, view$candidate_id[[pos]]) ||
      !identical(candidate$candidate_row, original) || !identical(candidate$status, view$status[[pos]]) ||
      !identical(candidate$provenance, view$provenance[[pos]], num.eq = FALSE) ||
      !identical(candidate$params, view$params[[pos]], num.eq = FALSE) ||
      !identical(candidate$feature_params, feature[[pos]], num.eq = FALSE) ||
      !identical(candidate$execution_seed, view$execution_seed[[pos]])) invalid()

  # Detached alternatives have no parent map. Check each heterogeneous pair
  # against its own admitted hashes, including unseeded and failed members.
  meta <- candidate$sweep_meta
  for (i in seq_len(nrow(view))) {
    p <- view$provenance[[i]]
    if (!is.list(p) || anyDuplicated(names(p)) ||
        !all(c("provenance_version", "strategy_hash", "strategy_identity", "snapshot_hash") %in% names(p))) invalid()
    scope <- p[["evaluation_scope"]]
    if (!is.null(meta) && (!identical(scope, meta[["evaluation_scope"]]) ||
        !identical(p[["snapshot_hash"]], meta[["snapshot_hash"]]))) invalid()
    if (identical(scope, "walk_forward")) {
      ledgr_validate_test_selection(candidate, p)
    } else {
      if (!identical(scope, "exploratory") || "walk_forward" %in% names(p)) invalid()
      if (i != pos) {
        identity <- candidate$provenance$strategy_identity
        if (is.null(meta) && !identical(identity, p$strategy_identity)) {
          identity <- p$strategy_identity
          ledgr_strategy_validate_identity(identity, p$strategy_hash)
        }
        ledgr_strategy_check_row(p, identity)
      }
    }
    strategy <- view$params[[i]]
    settings <- feature[[i]]
    if (!identical(ledgr_parameter_value(strategy, "strategy"), strategy, num.eq = FALSE) ||
        !identical(ledgr_parameter_value(settings, "feature"), settings, num.eq = FALSE)) invalid()
    ledgr_candidate_validate_seed_rule(list(provenance = p, params = strategy,
      feature_params = settings, execution_seed = view$execution_seed[[i]]))
  }
  # The promoting experiment can own a different set of scalar keys.
  if (!is.null(exp) && !identical(ledgr_effective_features(exp$features, candidate$feature_params),
                                 candidate$feature_params, num.eq = FALSE)) invalid()
  invisible(TRUE)
}

# Both nullable scores stay outside the residual summary codec.
.ledgr_selection_fields <- list(
  session_id = NA_character_, fold_id = NA_character_, fold_seq = NA_integer_,
  train_candidate_key = NA_character_, test_candidate_key = NA_character_, test_run_id = NA_character_,
  selection_metric = NA_character_, selected_train_metric_value = NA_real_,
  selected_test_metric_value = NA_real_, selection_rationale = NA_character_,
  selection_source = NA_character_, selection_source_fold_seq = NA_integer_
)

ledgr_promotion_members <- function(run_id, view) {
  n <- nrow(view)
  original <- if ("candidate_row" %in% names(view)) as.integer(view$candidate_row) else rep(NA_integer_, n)
  # One heterogeneous summary per view member. Publish all owners in a batch.
  records <- lapply(seq_len(n), function(i) ledgr_run_record(ledgr_candidate_summary_record(view, i)))
  bindings <- vapply(records, ledgr_run_record_hash, "", role = "summary")
  members <- data.frame(
    run_id = rep.int(run_id, n), member = seq_len(n), candidate_row = original,
    strategy_hash = vapply(view$provenance, `[[`, "", "params_hash", USE.NAMES = FALSE),
    feature_hash = vapply(view$provenance, `[[`, "", "feature_params_hash", USE.NAMES = FALSE),
    summary_binding = bindings, stringsAsFactors = FALSE
  )
  for (field in .ledgr_sweep_metrics) {
    missing <- if (field == "n_trades") NA_integer_ else NA_real_
    members[[field]] <- view[[field]] %||% rep.int(missing, n)
  }
  walk <- lapply(view$provenance, `[[`, "walk_forward")
  for (key in names(.ledgr_selection_fields)) {
    missing <- .ledgr_selection_fields[[key]]
    members[[key]] <- vapply(walk, function(x) x[[key]] %||% missing, missing, USE.NAMES = FALSE)
  }
  list(members = members, records = records)
}

ledgr_promotion_read_members <- function(con, parent) {
  id <- parent$run_id[[1L]]
  m <- DBI::dbGetQuery(con, ledgr_sql(con, "
    SELECT * FROM {run}run_promotion_members WHERE run_id = ? ORDER BY member"), params = list(id))
  n <- nrow(m)
  invalid <- function() ledgr_parameter_invalid("promotion", "Missing or inconsistent selection evidence.")
  if (!n || !identical(parent$member_count[[1L]], n) ||
      !identical(m$member, seq_len(n)) || !parent$selected_position[[1L]] %in% m$member) invalid()
  values <- ledgr_parameter_read(con, "promotion", id, rep(m$member, 2L),
                                 rep(c("strategy", "feature"), each = n),
                                 c(m$strategy_hash, m$feature_hash))
  strategy <- values[seq_len(n)]
  feature <- values[n + seq_len(n)]
  summaries <- ledgr_parameter_read(con, "promotion_record", id, m$member, rep.int("summary", n),
                                     m$summary_binding)
  metrics <- as.list(m[.ledgr_sweep_metrics])
  # One selection table supplies the same columns for all members.
  # The binding covers their names. Check the separate values as well.
  recorded <- summaries[[1L]]$value$metric_fields
  supplied <- rep(FALSE, n)
  for (field in .ledgr_horizon_rates) {
    present <- ledgr_rate_present(metrics[[field]])
    if (!field %in% recorded && any(present)) invalid()
    supplied <- supplied | present
  }
  selection <- as.list(m[names(.ledgr_selection_fields)])
  # Materialize each public list record once after the grouped owner read.
  records <- lapply(seq_len(n), function(i) {
    row <- summaries[[i]]$value
    if (!identical(row$metric_fields, recorded) ||
        (supplied[i] && identical(row$status, "INCOMPLETE"))) invalid()
    row$metric_fields <- NULL
    row[recorded] <- lapply(metrics[recorded], `[[`, i)
    p <- row$provenance
    ledgr_check_seed_markers(p)
    if (!identical(p$params_hash, m$strategy_hash[i]) ||
        !identical(p$feature_params_hash, m$feature_hash[i])) invalid()
    if (identical(p$evaluation_scope, "walk_forward")) {
      fields <- lapply(selection, `[[`, i)
      optional <- c("selection_rationale", "selected_train_metric_value", "selected_test_metric_value")
      if (anyNA(fields[setdiff(names(fields), optional)], recursive = TRUE)) invalid()
      if (!identical(ledgr_walk_forward_test_run_id(fields$session_id, fields$fold_seq,
                                                      fields$test_candidate_key), fields$test_run_id)) invalid()
      if (is.na(fields$selection_rationale)) fields["selection_rationale"] <- list(NULL)
      row$provenance$walk_forward <- fields
    } else {
      if (!identical(p$evaluation_scope, "exploratory") ||
          any(!is.na(unlist(lapply(selection, `[[`, i), use.names = FALSE)))) invalid()
    }
    if (!is.na(m$candidate_row[i])) row$candidate_row <- m$candidate_row[i]
    row$params <- strategy[[i]]
    row$feature_params <- feature[[i]]
    row
  })
  list(members = m, records = records, params = strategy, feature_params = feature)
}
