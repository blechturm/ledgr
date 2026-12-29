# Fixed format contracts only. Dynamic engine and dependency evidence
# belongs to the recorded experiment. Never infer membership from names.
ledgr_store_format_bindings <- function() {
  list(
    ledgr_alias_map_version = ledgr_alias_map_version(),
    ledgr_availability_execution_timing_rule_version = ledgr_availability_execution_timing_rule_version,
    ledgr_availability_provider_version = ledgr_availability_provider_version(),
    ledgr_business_objective_schema_version = ledgr_business_objective_schema_version,
    ledgr_candidate_reproduction_key_version = ledgr_candidate_reproduction_key_version,
    ledgr_candidate_seed_rule_version = ledgr_candidate_seed_rule_version,
    ledgr_corporate_action_policy_schema_version = ledgr_corporate_action_policy_schema_version,
    ledgr_cost_schema_version = ledgr_cost_schema_version,
    ledgr_diagnostic_codec_rule_version = ledgr_diagnostic_codec_rule_version,
    ledgr_execution_spec_version = ledgr_execution_spec_version(),
    ledgr_experiment_store_schema_version = ledgr_experiment_store_schema_version,
    ledgr_fact_schema_version = ledgr_fact_schema_version,
    ledgr_feature_history_rule_version = ledgr_feature_history_rule_version,
    ledgr_fold_list_schema_version = ledgr_fold_list_schema_version,
    ledgr_fold_schema_version = ledgr_fold_schema_version,
    ledgr_history_axis_rule_version = ledgr_history_axis_rule_version,
    ledgr_history_cutoff_rule_version = ledgr_history_cutoff_rule_version,
    ledgr_history_policy_schema_version = ledgr_history_policy_schema_version,
    ledgr_history_substrate_version = ledgr_history_substrate_version,
    ledgr_history_treatment_rule_version = ledgr_history_treatment_rule_version,
    ledgr_identity_encoding_rule_version = ledgr_identity_encoding_rule_version,
    ledgr_identity_rule_version = ledgr_identity_rule_version,
    ledgr_metric_context_version = ledgr_metric_context_version(),
    ledgr_objective_criterion_schema_version = ledgr_objective_criterion_schema_version,
    ledgr_parameter_value_rule_version = ledgr_parameter_value_rule_version,
    ledgr_promotion_context_version = ledgr_promotion_context_version,
    ledgr_pulse_seed_rule_version = ledgr_pulse_seed_rule_version,
    ledgr_quantity_step_rule_version = ledgr_quantity_step_rule_version,
    ledgr_risk_schema_version = ledgr_risk_schema_version,
    ledgr_saved_sweep_schema_version = ledgr_saved_sweep_schema_version,
    ledgr_schedule_version = ledgr_schedule_version,
    ledgr_selection_rule_schema_version = ledgr_selection_rule_schema_version,
    ledgr_signal_mapping_rule_version = ledgr_signal_mapping_rule_version,
    ledgr_sizing_evidence_rule_version = ledgr_sizing_evidence_rule_version,
    ledgr_snapshot_content_hash_rule_version = ledgr_snapshot_content_hash_rule_version,
    ledgr_strategy_binding_rule_version = ledgr_strategy_binding_rule_version,
    ledgr_strategy_identity_rule_version = ledgr_strategy_identity_rule_version,
    ledgr_strategy_state_rule_version = ledgr_strategy_state_rule_version,
    ledgr_sweep_filter_schema_version = ledgr_sweep_filter_schema_version,
    ledgr_sweep_provenance_version = ledgr_sweep_provenance_version,
    ledgr_sweep_retention_schema_version = ledgr_sweep_retention_schema_version,
    ledgr_timing_schema_version = ledgr_timing_schema_version,
    ledgr_universe_rule_schema_version = ledgr_universe_rule_schema_version,
    ledgr_valuation_policy_schema_version = ledgr_valuation_policy_schema_version,
    ledgr_walk_forward_candidate_schema_version = ledgr_walk_forward_candidate_schema_version,
    ledgr_walk_forward_schema_version = ledgr_walk_forward_schema_version
  )
}

.ledgr_store_format_cache <- new.env(parent = emptyenv())

ledgr_store_expected_markers <- function() {
  cached <- .ledgr_store_format_cache$markers
  if (!is.null(cached)) return(cached)
  bindings <- ledgr_store_format_bindings()
  key <- names(bindings)
  key[key == "ledgr_experiment_store_schema_version"] <- "experiment_store_schema_version"
  int <- vapply(bindings, is.integer, TRUE)
  if (anyDuplicated(key) || any(lengths(bindings) != 1L) ||
      !all(int | vapply(bindings, is.character, TRUE)) ||
      any(vapply(bindings, anyNA, TRUE))) {
    rlang::abort("Invalid store format declaration.", class = "ledgr_internal_error")
  }
  value <- rep.int(NA_integer_, length(key))
  text <- rep.int(NA_character_, length(key))
  value[int] <- unlist(bindings[int], use.names = FALSE)
  text[!int] <- unlist(bindings[!int], use.names = FALSE)
  rows <- data.frame(key, value, text_value = text)
  assign("markers", rows, envir = .ledgr_store_format_cache)
  rows
}

ledgr_store_path <- function(con, path = NULL) {
  if (!is.null(path)) {
    candidate <- path
  } else {
    info <- tryCatch(DBI::dbGetInfo(con), error = function(e) list())
    candidate <- info$dbname
  }
  if (!is.character(candidate) || length(candidate) != 1L ||
      is.na(candidate) || !nzchar(candidate)) {
    candidate <- ":memory:"
  }
  if (identical(candidate, ":memory:")) return(candidate)
  normalizePath(candidate, winslash = "/", mustWork = FALSE)
}

ledgr_store_rebuild_abort <- function(cause,
                                      path,
                                      recorded_version = NA_integer_,
                                      differing_constants = character()) {
  labels <- c(
    older = "uses an older store format",
    newer = "uses a newer store format",
    missing_marker = "is missing a required store-format marker",
    invalid_marker = "has an invalid store-format marker",
    fingerprint_mismatch = "has different store-format bindings"
  )
  rlang::abort(
    sprintf(
      "The ledgr store at `%s` %s; rebuild it with this ledgr version.",
      path,
      unname(labels[[cause]])
    ),
    class = c("ledgr_store_rebuild_required", "ledgr_invalid_store"),
    cause = cause,
    path = path,
    recorded_version = as.integer(recorded_version),
    differing_constants = as.character(differing_constants)
  )
}

ledgr_store_catalog <- function(catalog = NULL) {
  if (is.null(catalog)) return(NULL)
  if (!is.character(catalog) || length(catalog) != 1L ||
      is.na(catalog) || !nzchar(catalog)) {
    rlang::abort(
      "`catalog` must be NULL or a non-empty character scalar.",
      class = "ledgr_internal_error"
    )
  }
  catalog
}

# Three DuckDB settings change what a statement means: the direction and the
# null placement of an ORDER BY that names neither, and the collation of every
# text comparison, key and ordering. They are instance-wide unless a
# connection sets its own (Cut 70 LDG-3459). ledgr pins them on the
# connections it opens and refuses a supplied connection that has another
# value in force: at the store gate, and again before a return or a commit
# that statements issued after the gate decide.
ledgr_store_settings <- c("default_order", "default_null_order", "default_collation")
ledgr_store_settings_select <- paste0(
  "current_setting('", ledgr_store_settings, "') AS ledgr_", ledgr_store_settings,
  collapse = ", "
)

# SESSION scope: a peer on the same instance keeps its own values. The three
# statements go to the driver in one call, which costs about 1 ms on every
# open; three calls cost more than twice that.
ledgr_store_settings_pin <- function(con) {
  DBI::dbExecute(con, paste(
    "SET SESSION default_order = 'ASC';",
    "SET SESSION default_null_order = 'NULLS_LAST';",
    "SET SESSION default_collation = ''"
  ))
  invisible(TRUE)
}

# A plain RESET would reset the instance's value and change the peer's.
ledgr_store_settings_release <- function(con) {
  DBI::dbExecute(con, paste0("RESET SESSION ", ledgr_store_settings, collapse = "; "))
  invisible(TRUE)
}

# `found` holds the three values as the gate statement or the check read them.
# DuckDB reports its default order as ASCENDING and a set one as ASC. A null
# order of NULLS_LAST_ON_ASC_FIRST_ON_DESC puts nulls first under an explicit
# DESC, so only NULLS_LAST passes; so does only the empty collation.
ledgr_store_settings_refuse <- function(found, parent = NULL) {
  value <- c(
    as.character(found$ledgr_default_order[[1L]]),
    as.character(found$ledgr_default_null_order[[1L]]),
    as.character(found$ledgr_default_collation[[1L]])
  )
  ok <- !is.na(value) & c(
    toupper(value[[1L]]) %in% c("ASC", "ASCENDING"),
    identical(toupper(value[[2L]]), "NULLS_LAST"),
    !nzchar(value[[3L]])
  )
  if (all(ok)) return(invisible(TRUE))
  bad <- which(!ok)[[1L]]
  rlang::abort(
    sprintf(
      paste(
        "DuckDB setting `%s` is '%s' on this connection.",
        "ledgr reads and writes a store only under `default_order = 'ASC'`,",
        "`default_null_order = 'NULLS_LAST'` and an empty `default_collation`,",
        "because other values change sort order and text comparison.",
        "Set the three for this connection with `SET SESSION`, or reset the setting.",
        "`ledgr_snapshot_list()` also accepts the store's path."
      ),
      ledgr_store_settings[[bad]], value[[bad]]
    ),
    class = c("ledgr_duckdb_setting_unsupported", "ledgr_invalid_con"),
    setting = ledgr_store_settings[[bad]],
    value = value[[bad]],
    parent = parent
  )
}

# One statement. For the points after the gate where a setting left changed
# during the call would otherwise decide a return or a commit.
ledgr_store_settings_check <- function(con, parent = NULL) {
  ledgr_store_settings_refuse(
    DBI::dbGetQuery(con, paste("SELECT", ledgr_store_settings_select)),
    parent
  )
}

ledgr_store_assert_current <- function(con, path = NULL, catalog = NULL) {
  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  path <- ledgr_store_path(con, path)
  catalog <- ledgr_store_catalog(catalog)
  prefix <- if (is.null(catalog)) ledgr_run_database(con)$prefix else
    paste0(DBI::dbQuoteIdentifier(con, catalog), '."main".')
  # One catalogue-qualified read, including the actual SQL types. DBI
  # alone maps both SMALLINT and INTEGER to R integer. Select by wildcard
  # so a prior schema can report its version before current shape checks.
  # The same statement reads the three settings, so the check adds none.
  rows <- tryCatch(
    DBI::dbGetQuery(con, paste0(
      "SELECT *, typeof(COLUMNS(*)) AS 'type_\\0', ", ledgr_store_settings_select,
      " FROM ", prefix, "ledgr_schema_metadata"
    )),
    error = function(e) {
      if (inherits(e, "duckdb_error") && identical(e$error_type, "CATALOG") &&
          identical(unname(e$extra_info["error_subtype"]), "MISSING_ENTRY") &&
          identical(unname(e$extra_info["type"]), "Table") &&
          identical(unname(e$extra_info["name"]), "ledgr_schema_metadata")) {
        ledgr_store_rebuild_abort("missing_marker", path)
      }
      stop(e)
    }
  )
  setting <- names(rows) %in% paste0("ledgr_", ledgr_store_settings)
  settings <- rows[setting]
  rows <- rows[!setting]
  schema <- "experiment_store_schema_version"
  if (!is.character(rows[["key"]])) {
    ledgr_store_rebuild_abort("invalid_marker", path)
  }
  at <- which(rows$key == schema)
  if (!length(at)) ledgr_store_rebuild_abort("missing_marker", path)
  if (length(at) != 1L || !(is.integer(rows[["value"]]) || is.character(rows[["value"]]))) {
    ledgr_store_rebuild_abort("invalid_marker", path, differing_constants = schema)
  }
  marker <- rows[["value"]][at]
  version <- suppressWarnings(as.integer(marker))
  if (is.na(version) || !identical(as.character(version), as.character(marker))) {
    ledgr_store_rebuild_abort("invalid_marker", path, differing_constants = schema)
  }
  if (version < ledgr_experiment_store_schema_version) {
    ledgr_store_rebuild_abort("older", path, version)
  }
  if (version > ledgr_experiment_store_schema_version) {
    ledgr_store_rebuild_abort("newer", path, version)
  }

  expected <- ledgr_store_expected_markers()
  columns <- c(names(expected), "updated_at_utc")
  if (!identical(names(rows), c(columns, paste0("type_", columns))) ||
      !identical(rows$type_key[1L], "VARCHAR") ||
      !identical(rows$type_value[1L], "INTEGER") ||
      !identical(rows$type_text_value[1L], "VARCHAR") ||
      !identical(rows$type_updated_at_utc[1L], "TIMESTAMP")) {
    ledgr_store_rebuild_abort("invalid_marker", path, version)
  }
  key <- rows$key
  bad <- is.na(key) | !nzchar(key) | duplicated(key) | is.na(rows$updated_at_utc) |
    (is.na(rows$value) == is.na(rows$text_value)) |
    (!is.na(rows$text_value) & !nzchar(rows$text_value))
  if (any(bad)) {
    ledgr_store_rebuild_abort("invalid_marker", path, version, unique(key[bad]))
  }
  i <- match(expected$key, key)
  if (length(key) == length(i) && identical(rows$value[i], expected$value) &&
      identical(rows$text_value[i], expected$text_value)) {
    # The format is current. A setting in force is refused last, after every
    # format refusal above.
    ledgr_store_settings_refuse(settings)
    return(invisible(TRUE))
  }

  differs <- function(x, y) (is.na(x) != is.na(y)) | (!is.na(x) & !is.na(y) & x != y)
  wrong <- is.na(i) | differs(rows$value[i], expected$value) |
    differs(rows$text_value[i], expected$text_value)
  changed <- c(expected$key[wrong], setdiff(key, expected$key))
  ledgr_store_rebuild_abort("fingerprint_mismatch", path, version,
                            sort(changed, method = "radix"))
}

ledgr_store_create_current <- function(con, path = NULL) {
  path <- ledgr_store_path(con, path)
  # A database with data outside main (or only a sequence, type or
  # macro) is not empty. Attached databases and temporary objects do not
  # belong to this store.
  occupied <- DBI::dbGetQuery(con, paste(
    "SELECT EXISTS (SELECT 1 FROM (",
    "SELECT table_catalog AS db FROM system.information_schema.tables",
    "UNION ALL SELECT database_name FROM system.main.duckdb_schemas() WHERE NOT internal",
    "UNION ALL SELECT database_name FROM system.main.duckdb_sequences()",
    "UNION ALL SELECT database_name FROM system.main.duckdb_types() WHERE NOT internal",
    "UNION ALL SELECT database_name FROM system.main.duckdb_functions() WHERE NOT internal",
    ") objects WHERE db = ?) AS occupied"
  ), params = list(ledgr_run_database(con)$name))$occupied
  if (occupied) {
    ledgr_store_assert_current(con, path)
    return(invisible(FALSE))
  }
  DBI::dbWithTransaction(con, {
    ledgr_schema_render_current(con)
    markers <- ledgr_store_expected_markers()
    markers$updated_at_utc <- as.POSIXct(Sys.time(), tz = "UTC")
    ledgr_store_append(con, "ledgr_schema_metadata", markers)
  })
  invisible(TRUE)
}

ledgr_store_open <- function(path, mode = c("open", "create"),
                             attempts = 50L, sleep_s = 0.05) {
  mode <- match.arg(mode)
  if (identical(mode, "open") && !identical(path, ":memory:") &&
      !file.exists(path)) {
    ledgr_store_rebuild_abort(
      "missing_marker",
      normalizePath(path, winslash = "/", mustWork = FALSE)
    )
  }
  opened <- ledgr_open_duckdb_with_retry(path, attempts, sleep_s)
  ok <- FALSE
  on.exit(if (!ok) ledgr_close_duckdb(opened$con, opened$drv), add = TRUE)
  attr(opened$con, "ledgr_database") <- ledgr_database(opened$con)
  # Stopgap for a DuckDB 2.0.1 fault: it can write a Roaring-compressed
  # null-marker segment that it then rejects as corrupt. Add Roaring to the
  # instance's disabled compression methods, keeping any a caller disabled.
  # This covers segments compressed after this point through this instance.
  # It does not rewrite existing segments, and it does not cover recovery of
  # a write-ahead log at open, an instance the caller opened without ledgr
  # (a raw connection passed to snapshot creation or sealing), or a later
  # change of the setting by the caller. Remove when DESCRIPTION's duckdb
  # floor reaches a release that fixes the fault.
  DBI::dbExecute(opened$con, paste0(
    "SET disabled_compression_methods = concat_ws(',', ",
    "nullif(current_setting('disabled_compression_methods'), ''), 'roaring')"
  ))
  # Every statement ledgr issues on a connection it opened runs under the
  # pinned values, whatever a peer set on the instance before or sets later.
  ledgr_store_settings_pin(opened$con)
  if (identical(mode, "create")) {
    opened$created_current <- isTRUE(
      ledgr_store_create_current(opened$con, path)
    )
  } else {
    ledgr_store_assert_current(opened$con, path)
    opened$created_current <- FALSE
  }
  ok <- TRUE
  opened
}
