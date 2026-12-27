# The registration owns the path-free record. Only the handle and the
# bound connection know where the current store lives.
ledgr_run_research_config <- function(cfg) {
  # Match restoration order when the two parameter owners are joined.
  cfg <- cfg[c(setdiff(names(cfg), c("params", "feature_params")), "params", "feature_params")]
  if (length(cfg$features$defs)) {
    cfg$features$defs <- lapply(cfg$features$defs, function(def) def[c(setdiff(names(def), "params"), "params")])
  }
  cfg$db_path <- NULL
  cfg$data$snapshot_db_path <- NULL
  attr(cfg, "ledgr_feature_indicators") <- NULL
  class(cfg) <- c("ledgr_config", "list")
  cfg
}

# Reuse the checked node relation for heterogeneous records. The
# single named root preserves field order below it. A storage binding
# covers even fields deliberately excluded from execution identity.
ledgr_run_record <- function(value) {
  tryCatch(ledgr_parameter_value(list(value = value), "indicator"),
    ledgr_invalid_parameter_value = function(e) {
      message <- sub("^indicator params", "run record", conditionMessage(e))
      rlang::abort(message, class = "ledgr_invalid_run", parent = e)
    })
}

ledgr_run_record_hash <- function(record, role) {
  ledgr_parameter_hex(ledgr_identity_hash(list("ledgr.run_record", 1L, role, record)))
}

ledgr_run_record_read <- function(con, id, role, hash) {
  ledgr_parameter_read(con, "run_record", id, 1L, role, hash)[[1L]]$value
}

ledgr_run_record_write <- function(con, id, cfg, context, evidence, versions) {
  records <- list(config = ledgr_parameter_residual(ledgr_run_research_config(cfg)),
                  context = ledgr_metric_context_record(context), versions = versions)
  if (!is.null(evidence)) records$identity <- evidence
  records <- lapply(records, ledgr_run_record)
  roles <- names(records)
  hashes <- vapply(roles, function(role) ledgr_run_record_hash(records[[role]], role), "")
  ledgr_parameter_write(con, "run_record", id, rep.int(1L, length(roles)),
                        roles, unname(hashes), records)
  as.list(hashes)
}

# Cheap projection used by discovery and handle checks. No node read.
ledgr_run_header_source <- function(row) {
  list(data = list(source = "snapshot", snapshot_id = row$config_snapshot_id[[1L]],
                   snapshot_hash = row$config_snapshot_hash[[1L]]))
}

ledgr_run_header_timing <- function(row, i) {
  active <- row$availability_active[[i]]
  if (is.na(active)) return(ledgr_execution_timing_provenance(NULL))
  ledgr_execution_timing_provenance(list(
    timing_model = list(type_id = row$timing_type[[i]]),
    availability = if (active) list(active = TRUE, provider_version = row$provider_version[[i]],
                                     execution_timing_version = row$execution_timing_version[[i]])
  ))
}

# Join the related roles in one bounded scan when a reader needs them
# together. On damaged storage distinguish a bad source from another bad
# binding without changing the refusal class of the individual reader.
ledgr_run_detail <- function(con, row, source = FALSE) {
  id <- row$run_id
  roles <- c("config", "versions")
  if (source && identical(row$strategy_type, "functional")) roles <- c(roles, "identity")
  hashes <- vapply(roles, function(role) row[[paste0(role, "_binding")]][[1L]], "")
  records <- tryCatch(
    ledgr_parameter_read(con, "run_record", id, rep.int(1L, length(roles)), roles, unname(hashes)),
    ledgr_parameter_evidence_invalid = function(e) {
      if ("identity" %in% roles) ledgr_run_attach_evidence(con, row)
      stop(e)
    })
  cfg <- ledgr_run_config_value(records[[1L]]$value)
  versions <- ledgr_run_versions_check(records[[2L]]$value, row)
  if (length(records) == 3L) row$evidence <- list(records[[3L]]$value)
  list(cfg = cfg, versions = versions, row = row)
}

ledgr_run_config_read <- function(con, id, row) {
  ledgr_run_config_value(ledgr_run_record_read(con, id, "config", row$config_binding[[1L]]))
}

ledgr_run_config_value <- function(cfg) {
  if (!is.list(cfg) || !is.null(cfg$db_path) || !is.null(cfg$data$snapshot_db_path)) {
    rlang::abort("Malformed run configuration.", class = "ledgr_invalid_run")
  }
  cfg
}

ledgr_run_config_check <- function(cfg, hash) {
  if (!identical(config_hash(cfg), hash)) {
    rlang::abort("Recorded run configuration does not match its hash.", class = "ledgr_run_hash_mismatch")
  }
  invisible(TRUE)
}

ledgr_run_check_fields <- function(con, id, cfg) {
  ledgr_run_check_feature_set(cfg)
  rows <- DBI::dbGetQuery(con, ledgr_sql(con,
    "SELECT feature_id, required_fields FROM {run}run_features WHERE run_id = ?"),
    params = list(id))
  ledgr_run_match_feature_fields(cfg$features$defs, rows)
  invisible(TRUE)
}

ledgr_run_check_feature_set <- function(cfg) {
  hash <- ledgr_feature_set_hash(vapply(cfg$features$defs, `[[`, "", "fingerprint"))
  if (!identical(hash, cfg$features$feature_set_hash)) {
    rlang::abort("Feature definitions disagree with their set hash.", class = "ledgr_invalid_run")
  }
}

ledgr_run_match_feature_fields <- function(defs, rows) {
  pos <- match(vapply(defs, `[[`, "", "id"), rows$feature_id)
  allowed <- ledgr_indicator_bar_fields()
  if (length(pos) != nrow(rows) || anyNA(pos) || anyDuplicated(pos) ||
      !all(vapply(seq_along(pos), function(i) {
        fields <- rows$required_fields[[pos[i]]]
        length(fields) > 0L && identical(fields, allowed[allowed %in% fields]) &&
          identical(fields, defs[[i]]$required_fields)
      }, TRUE))) {
    rlang::abort("Stored preparation fields disagree with the run definition.",
                 class = "ledgr_invalid_run")
  }
  pos
}

# A schedule has at most one argument. Store its actual type, including
# a vector of civil dates. Recompute the declaration hash independently.
ledgr_run_schedule_columns <- function(x) {
  list(schedule_type = x$type_id %||% NA_character_, schedule_version = x$version %||% NA_integer_,
       schedule_day = if (identical(x$type_id, "month_day")) x$args$day else NA_integer_,
       schedule_text = switch(x$type_id %||% "", weekday = x$args$day, param = x$args$name, NA_character_),
       schedule_dates = list(x$args$dates), schedule_hash = ledgr_strategy_schedule_hash(x) %||% NA_character_)
}

ledgr_run_schedule_read <- function(row, i = 1L) {
  invalid <- function() ledgr_schedule_abort("Stored strategy schedule disagrees with the run configuration.",
                                             "ledgr_schedule_identity_mismatch")
  kind <- row$schedule_type[[i]]
  x <- if (!is.na(kind)) {
    args <- switch(kind, month_day = list(day = row$schedule_day[[i]]),
      weekday = list(day = row$schedule_text[[i]]), param = list(name = row$schedule_text[[i]]),
      dates = list(dates = row$schedule_dates[[i]]), list())
    tryCatch(unclass(ledgr_schedule_validate(list(type_id = kind,
      version = row$schedule_version[[i]], args = args))),
      ledgr_invalid_strategy_schedule = function(e) invalid())
  }
  expected <- ledgr_run_schedule_columns(x)
  if (!ledgr_binding_text(row$config_binding[[i]]) ||
      !identical(expected$schedule_hash, row$config_schedule_hash[[i]]) ||
      !all(vapply(names(expected), function(key) identical(row[[key]][[i]], expected[[key]][[1L]]), TRUE))) invalid()
  x
}

ledgr_run_attach_evidence <- function(con, row) {
  if (nrow(row) == 1L && identical(row$strategy_type, "functional")) {
    row$evidence <- list(tryCatch(
      ledgr_run_record_read(con, row$run_id, "identity", row$identity_binding),
      ledgr_parameter_evidence_invalid = function(e) ledgr_strategy_mismatch()
    ))
  }
  row
}

ledgr_run_versions <- function(con, row) {
  ledgr_run_versions_check(ledgr_run_record_read(con, row$run_id, "versions", row$versions_binding), row)
}

ledgr_run_versions_check <- function(versions, row) {
  if (!identical(versions$R, row$R_version) || !identical(versions$ledgr, row$ledgr_version)) {
    rlang::abort("Recorded package versions disagree.", class = "ledgr_invalid_run")
  }
  versions
}
