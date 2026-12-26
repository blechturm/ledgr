# Selection position is local to this ordered view. A detached table need
# not know which rows its author kept from the original grid.
ledgr_view_features <- function(view) {
  if ("feature_params" %in% names(view)) return(unname(view$feature_params))
  # Verify every empty record against its independent binding below.
  rep(list(list()), nrow(view))
}

ledgr_selection_invalid <- function() {
  rlang::abort("The selected candidate, its row and the ordered view must agree on admitted inputs.",
               class = c("ledgr_invalid_sweep_candidate_input", "ledgr_invalid_args"))
}

ledgr_validate_selection <- function(candidate, exp = NULL) {
  view <- candidate$selection_view
  pos <- candidate$selected_position
  invalid <- ledgr_selection_invalid
  if (!is.data.frame(view) || !is.integer(pos) || length(pos) != 1L || is.na(pos) ||
      pos < 1L || pos > nrow(view) ||
      !all(c("candidate_id", "params", "provenance", "execution_seed") %in% names(view)) ||
      !identical(candidate$row, view[pos, , drop = FALSE], num.eq = FALSE)) invalid()
  feature <- ledgr_view_features(view)
  original <- if ("candidate_row" %in% names(view)) as.integer(view$candidate_row[[pos]])
  status <- if ("status" %in% names(view)) as.character(view$status[[pos]]) else NA_character_
  if (!identical(candidate$candidate_id, as.character(view$candidate_id[[pos]])) ||
      !identical(candidate$candidate_row, original) || !identical(candidate$status, status) ||
      !identical(candidate$provenance, view$provenance[[pos]], num.eq = FALSE) ||
      !identical(candidate$params, view$params[[pos]], num.eq = FALSE) ||
      !identical(candidate$feature_params, feature[[pos]], num.eq = FALSE) ||
      !identical(candidate$execution_seed, view$execution_seed[[pos]])) invalid()

  # Detached alternatives have no parent map. Check each heterogeneous pair
  # against its own admitted hashes, including unseeded and failed members.
  for (i in seq_len(nrow(view))) {
    p <- view$provenance[[i]]
    if (!is.list(p)) invalid()
    if (identical(p$evaluation_scope, "walk_forward")) {
      wf <- p$walk_forward
      if (!is.list(wf) || !setequal(names(wf), names(.ledgr_selection_fields)) ||
          !identical(wf$test_run_id, ledgr_walk_forward_test_run_id(
            wf$session_id, wf$fold_seq, wf$test_candidate_key))) invalid()
    } else if (!identical(p$evaluation_scope, "exploratory") || !is.null(p$walk_forward)) invalid()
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
  selection <- as.list(m[names(.ledgr_selection_fields)])
  # Materialize each public list record once after the grouped owner read.
  records <- lapply(seq_len(n), function(i) {
    row <- summaries[[i]]$value
    present <- row$metric_fields
    row$metric_fields <- NULL
    row[present] <- lapply(metrics[present], `[[`, i)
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
    } else if (!identical(p$evaluation_scope, "exploratory") ||
               any(!is.na(unlist(lapply(selection, `[[`, i), use.names = FALSE)))) invalid()
    if (!is.na(m$candidate_row[i])) row$candidate_row <- m$candidate_row[i]
    row$params <- strategy[[i]]
    row$feature_params <- feature[[i]]
    row
  })
  list(members = m, records = records, params = strategy, feature_params = feature)
}
