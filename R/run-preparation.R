#' Read a run's recorded feature preparation
#'
#' Returns one row per prepared feature definition in stored definition order.
#' Reads the run's evidence without executing a strategy, computing features
#' or loading their providers. The evidence records preparation for the
#' exposed attempt. It cannot establish which values a strategy consulted.
#'
#' @inheritParams ledgr_run_info
#' @return A tibble with the recorded run status in the `status` attribute
#'   and print header. Columns in order are:
#'   - `run_id`, `feature_id`, `kind`, `history_class`, `input_carry` and
#'     `required_fields` from the preparation rows. `kind` records certification
#'     as `"native"`, `"verified_adapter"` or `"custom"`. The
#'     `required_fields` list-column holds ordered character vectors.
#'   - `params`, `output`, `requires_bars`, `stable_after`, `fingerprint`,
#'     `params_hash` and `provider_version` from the checked, concrete
#'     definitions. `params` is a list-column of effective parameter records.
#'     `output` and `provider_version` are character columns. They show the
#'     selected output and provider version parameter (for example
#'     `params$ttr_version`) recorded in those definitions, with `NA_character_`
#'     where absent.
#'   - `provider_attested` is `TRUE` when the registering session's versions
#'     record lists the definition ID for a provider. This includes adapter
#'     closures classified as `"custom"`. It is `FALSE` for unverified provider
#'     parameters and for definitions without provider parameters.
#' @details Without definitions and preparation rows, the result has typed
#'   zero rows on every status. When definitions exist, a CREATED run reports
#'   `ledgr_run_preparation_unavailable` even with a complete set. A RUNNING
#'   or FAILED run without rows reports the same condition. RUNNING, FAILED,
#'   DONE and INCOMPLETE runs with a complete set return the evidence.
#'   Contradictory rows and missing rows on DONE or INCOMPLETE runs with
#'   definitions raise `ledgr_invalid_run`.
#'   The provider version is checked during concrete declared-session
#'   admission and when a fresh attempt enters feature preparation. Returning
#'   a completed ID, recovering a committed fold, or returning an INCOMPLETE
#'   run skips that preparation check. A retry retains the versions record
#'   from registration. The preparation rows describe the exposed attempt.
#' @seealso [ledgr_run_info()]
#' @export
ledgr_run_preparation <- function(snapshot, run_id) {
  if (!is.character(run_id) || length(run_id) != 1L || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  run_id <- enc2utf8(as.character(run_id))
  ledgr_run_store_snapshot_path(snapshot)
  snapshot_id <- ledgr_run_store_snapshot_id(snapshot)
  opened <- ledgr_snapshot_connection(snapshot)
  if (isTRUE(opened$opened_new)) on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- opened$con

  read <- function() {
    row <- DBI::dbGetQuery(con, ledgr_sql(con, "
      SELECT r.run_id, r.status, r.config_binding, r.config_hash, r.feature_set_hash,
             r.snapshot_id, r.snapshot_hash, r.snapshot_source, r.snapshot_locator,
             r.config_snapshot_id, r.config_snapshot_hash,
             p.versions_binding, p.R_version, p.ledgr_version
      FROM {run}runs r LEFT JOIN {run}run_provenance p USING (run_id)
      WHERE r.run_id = ? AND r.snapshot_id = ?"),
      params = list(run_id, snapshot_id))
    if (nrow(row) != 1L) {
      rlang::abort(sprintf("Run not found: %s", run_id), class = "ledgr_run_not_found")
    }
    cfg <- ledgr_run_config_read(con, run_id, row)
    cfg <- ledgr_run_parameters(con, run_id, cfg)
    ledgr_run_config_check(cfg, row$config_hash)
    source <- ledgr_recorded_source(row, cfg)
    if (identical(source$kind, "embedded")) {
      ledgr_snapshot_ensure_verified(con, snapshot_id, expected_root = source$root)
    }
    if (!identical(row$feature_set_hash, cfg$features$feature_set_hash)) {
      rlang::abort("Stored feature set disagrees with configuration.", class = "ledgr_invalid_run")
    }
    ledgr_run_check_feature_set(cfg)

    rows <- DBI::dbGetQuery(con, ledgr_sql(con, "
      SELECT run_id, feature_id, kind, history_class, input_carry, required_fields
      FROM {run}run_features WHERE run_id = ?"), params = list(run_id))
    defs <- cfg$features$defs
    status <- row$status[[1L]]
    pos <- integer()
    if (nrow(rows) || status %in% c("DONE", "INCOMPLETE")) {
      pos <- ledgr_run_match_feature_fields(defs, rows)
      if (!all(rows$run_id %in% run_id) ||
          !all(rows$kind %in% c("native", "verified_adapter", "custom")) ||
          !all(rows$history_class %in% ledgr_indicator_history_classes()) ||
          !all(rows$input_carry %in% c("eligible", "excluded"))) {
        rlang::abort("Invalid stored feature preparation fields.", class = "ledgr_invalid_run")
      }
    }
    if (length(defs) && (status == "CREATED" || !nrow(rows))) {
      rlang::abort(
        sprintf("Recorded feature preparation is unavailable for run '%s' (%s).", run_id, status),
        class = "ledgr_run_preparation_unavailable",
        run_id = run_id, status = status
      )
    }

    cols <- lapply(as.list(rows), `[`, pos)
    params <- lapply(defs, `[[`, "params")
    recorded_text <- function(params, field) {
      value <- params[[field]]
      if (ledgr_binding_text(value)) value else NA_character_
    }
    cols$params <- params
    cols$output <- vapply(params, recorded_text, "", field = "output")
    cols$requires_bars <- vapply(defs, `[[`, 0L, "requires_bars")
    cols$stable_after <- vapply(defs, `[[`, 0L, "stable_after")
    cols$fingerprint <- vapply(defs, `[[`, "", "fingerprint")
    cols$params_hash <- vapply(defs, `[[`, "", "params_hash")
    cols$provider_version <- vapply(params, recorded_text, "", field = "ttr_version")
    attested_ids <- if (length(defs)) {
      versions <- ledgr_run_versions(con, row)
      unlist(lapply(versions$providers, `[[`, "definition_ids"), use.names = FALSE)
    }
    cols$provider_attested <- cols$feature_id %in% attested_ids
    tibble::new_tibble(cols, nrow = length(defs), status = status, class = "ledgr_run_preparation")
  }
  if (ledgr_diagnostic_explicit_transaction(con)) read() else ledgr_store_transaction(con, read)
}

#' @export
print.ledgr_run_preparation <- function(x, ...) {
  cat("Run status: ", attr(x, "status", exact = TRUE), "\n", sep = "")
  NextMethod()
}
