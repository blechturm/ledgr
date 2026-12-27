# Session identity uses the unordered set. This independent storage
# binding also protects the labels and their recorded admission order.
ledgr_walk_forward_grid_check <- function(session, members) {
  id <- session$session_id
  n <- nrow(members)
  invalid <- function() rlang::abort("Walk-forward grid does not match the session.",
                                      class = "ledgr_walk_forward_invalid_session")
  if (!n || !identical(members$member, seq_len(n)) ||
      anyNA(members) || any(!nzchar(members$candidate_label)) ||
      anyDuplicated(members$candidate_label) ||
      any(!grepl("^[0-9a-f]{64}$", members$params_hash)) ||
      any(!grepl("^[0-9a-f]{64}$", members$feature_params_hash)) ||
      anyDuplicated(paste0(members$params_hash, members$feature_params_hash))) invalid()
  grid_hash <- ledgr_walk_forward_param_grid_hash(members)
  if (!identical(grid_hash, session$param_grid_hash)) invalid()
  session$param_grid_hash <- grid_hash
  ledgr_walk_forward_verify_header(session, id, ledgr_walk_forward_session_meta(session))
  ledgr_parameter_hex(ledgr_identity_hash(list(
    "ledgr.walk_grid", 1L, id, session$strategy_hash, n, enc2utf8(members$candidate_label),
    members$params_hash, members$feature_params_hash
  )))
}

ledgr_walk_forward_publish_grid <- function(con, session, grid) {
  id <- session$session_id
  n <- nrow(grid)
  members <- data.frame(session_id = id, member = seq_len(n),
                        candidate_label = enc2utf8(grid$candidate_label),
                        params_hash = grid$params_hash, feature_params_hash = grid$feature_params_hash)
  session$grid_count <- n
  session$grid_binding <- ledgr_walk_forward_grid_check(session, members)
  DBI::dbExecute(con, ledgr_sql(con, "
    DELETE FROM {run}parameter_nodes WHERE owner_kind='walk_grid' AND parent_id=?"), params = list(id))
  DBI::dbExecute(con, ledgr_sql(con, "
    DELETE FROM {run}parameter_owners WHERE owner_kind='walk_grid' AND parent_id=?"), params = list(id))
  DBI::dbExecute(con, ledgr_sql(con, "
    DELETE FROM {run}walk_forward_grid WHERE session_id=?"), params = list(id))
  ledgr_store_append(con, "walk_forward_grid", members)
  ledgr_parameter_write(con, "walk_grid", id, rep(members$member, 2L),
                        rep(c("strategy", "feature"), each = n),
                        c(members$params_hash, members$feature_params_hash),
                        c(grid$params, grid$feature_params))
  session
}

#' Inspect all settings admitted to a walk-forward session
#'
#' A shared snapshot includes unsuccessful and never-selected settings,
#' even when the session stopped before recording any scores. Admission
#' alone says nothing about evaluation. See [ledgr_walk_forward_scores()]
#' for observed outcomes. Match by session and both full fingerprints.
#' Labels, printed settings and display order are for inspection.
#' Republishing the same session replaces the labels and order with those
#' of the latest publication.
#'
#' @inheritParams ledgr_walk_forward_open
#' @return A tibble in admission order with `session_id`, `candidate_label`,
#'   `params_hash`, `feature_params_hash`, and two list-columns, `params` and
#'   `feature_params`. Each holds the effective R records, including empty
#'   lists. The bounded print uses only the returned object.
#' @details Reads the verified snapshot without calling research code.
#'   Inconsistent membership or session identity raises
#'   `ledgr_walk_forward_invalid_session`. Damaged parameter evidence raises
#'   `ledgr_parameter_evidence_invalid`. Ordinary session reads skip this payload.
#' @export
ledgr_walk_forward_grid <- function(snapshot, session_id) {
  ledgr_walk_forward_validate_snapshot(snapshot)
  ledgr_walk_forward_check_id(session_id)
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  opened <- ledgr_run_store_open(ledgr_run_store_snapshot_path(snapshot))
  on.exit(ledgr_run_store_close(opened), add = TRUE)
  con <- opened$con
  read <- function() {
    session <- ledgr_walk_forward_header(con, snapshot, session_id)$session
    ledgr_snapshot_ensure_verified(con, snapshot$snapshot_id, expected_root = session$snapshot_hash)
    members <- DBI::dbGetQuery(con, ledgr_sql(con, "
      SELECT * FROM {run}walk_forward_grid WHERE session_id=? ORDER BY member"),
      params = list(session_id))
    n <- nrow(members)
    if (!identical(session$grid_count, n) ||
        !identical(session$grid_binding, ledgr_walk_forward_grid_check(session, members))) {
      rlang::abort("Incomplete or altered walk-forward membership.",
                   class = "ledgr_walk_forward_invalid_session")
    }
    # The parameter reader proves every requested slot. Reject unexpected
    # slots as well, without transferring their potentially oversized trees.
    extra <- DBI::dbGetQuery(con, ledgr_sql(con, "
      SELECT 1 FROM {run}parameter_owners WHERE owner_kind='walk_grid' AND parent_id=?
        AND (member NOT BETWEEN 1 AND ? OR role NOT IN ('strategy','feature'))
      UNION ALL
      SELECT 1 FROM {run}parameter_nodes WHERE owner_kind='walk_grid' AND parent_id=?
        AND (member NOT BETWEEN 1 AND ? OR role NOT IN ('strategy','feature')) LIMIT 1"),
      params = list(session_id, n, session_id, n))
    if (nrow(extra)) ledgr_parameter_invalid("walk_grid", "Unexpected grid owner or node.")
    outside <- DBI::dbGetQuery(con, ledgr_sql(con, "
      SELECT 1 FROM {run}walk_forward_evaluations e
      ANTI JOIN {run}walk_forward_grid g USING (session_id, params_hash, feature_params_hash)
      WHERE e.session_id=? AND e.\"window\"='train' LIMIT 1"), params = list(session_id))
    if (nrow(outside)) rlang::abort("Training settings are outside the admitted grid.",
                                   class = "ledgr_walk_forward_invalid_session")
    values <- ledgr_parameter_read(con, "walk_grid", session_id, rep(members$member, 2L),
                                   rep(c("strategy", "feature"), each = n),
                                   c(members$params_hash, members$feature_params_hash))
    members$member <- NULL
    members$params <- values[seq_len(n)]
    members$feature_params <- values[n + seq_len(n)]
    tibble::new_tibble(as.list(members), nrow = n, class = "ledgr_walk_forward_grid")
  }
  if (ledgr_diagnostic_explicit_transaction(con)) read() else ledgr_store_transaction(con, read)
}

# Print only bounded scalar previews. Never deparse the complete record.
ledgr_walk_forward_preview <- function(record) {
  if (!length(record)) return("{}")
  short <- function(x) encodeString(substr(x, 1L, 16L))
  i <- seq_len(min(2L, length(record)))
  fields <- vapply(i, function(j) {
    value <- record[[j]]
    text <- if (is.null(value)) "NULL" else if (is.list(value) || length(value) != 1L) {
      sprintf("<%s[%d]>", class(value)[1L], length(value))
    } else if (is.na(value)) "NA" else short(as.character(value))
    paste0(short(names(record)[j]), "=", text)
  }, "")
  paste0("{", paste(fields, collapse = ", "), if (length(record) > 2L) ", ...", "}")
}

#' @export
print.ledgr_walk_forward_grid <- function(x, ...) {
  required <- c("session_id", "candidate_label", "params_hash", "feature_params_hash",
                "params", "feature_params")
  if (!nrow(x) || !all(required %in% names(x)) ||
      length(unique(x$session_id)) != 1L) return(NextMethod())
  # One line per candidate within 80 columns: label, strategy settings and
  # feature settings. Fingerprints stay in the returned columns.
  cat(sprintf("Walk-forward grid: %d admitted candidates (label, strategy, features)\n", nrow(x)))
  cat("Session: ", x$session_id[[1L]], "\n", sep = "")
  i <- seq_len(min(6L, nrow(x)))
  settings <- function(record) ledgr_clip_text(ledgr_walk_forward_preview(record), 28L)
  strategy <- vapply(x$params[i], settings, character(1))
  features <- vapply(x$feature_params[i], settings, character(1))
  # Labels keep their full text when the line has room.
  room <- ledgr_display_width() - 6L - max(ledgr_text_width(strategy)) - max(ledgr_text_width(features))
  labels <- ledgr_clip_middle(encodeString(x$candidate_label[i]), max(18L, room))
  cat(sub(" +$", "", paste0("  ", ledgr_pad_text(labels, max(ledgr_text_width(labels))), "  ",
                            ledgr_pad_text(strategy, max(ledgr_text_width(strategy))), "  ", features)),
      sep = "\n")
  if (length(i) < nrow(x)) cat("  ... ", nrow(x) - length(i), " more\n", sep = "")
  invisible(x)
}
