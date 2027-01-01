ledgr_evidence_abort <- function(message) {
  rlang::abort(message, class = c("ledgr_fact_invalid_provenance", "ledgr_invalid_args"))
}

ledgr_evidence_input <- function(df) {
  if (anyDuplicated(names(df)) || any(c("provenance", "provenance_json", "meta_json", "metadata") %in% names(df))) {
    ledgr_evidence_abort("Use unique typed fields, source_text and source_metadata_id instead of encoded metadata.")
  }
}

ledgr_source_column <- function(df, key, required = FALSE) {
  x <- df[[key]]
  if (is.null(x)) x <- rep(NA_character_, nrow(df))
  if (!is.character(x) || !is.null(dim(x)) || any(!validEnc(x)) ||
      (required && anyNA(x)) || (endsWith(key, "_id") && any(!is.na(x) & !nzchar(trimws(x))))) {
    ledgr_evidence_abort(paste("Invalid character evidence in", key))
  }
  enc2utf8(x)
}

ledgr_source_dictionary <- function(df) {
  fields <- ledgr_snapshot_layout$snapshot_source_metadata[-(1:2)]
  if (is.null(df)) return(NULL)
  if (!is.data.frame(df) || anyDuplicated(names(df)) || !"source_metadata_id" %in% names(df) ||
      !all(names(df) %in% names(fields))) ledgr_evidence_abort("Supply a flat source_metadata table with unique keys.")
  out <- ledgr_native_empty(fields, nrow(df))
  for (name in names(df)) {
    if (name == "availability_lag_days") {
      lag <- df[[name]]
      if (!is.integer(lag) || is.object(lag) || !is.null(dim(lag)) || any(lag < 0L, na.rm = TRUE)) {
        ledgr_evidence_abort("availability_lag_days must be nonnegative integers.")
      }
      out[[name]] <- lag
    } else {
      out[[name]] <- ledgr_source_column(df, name, name == "source_metadata_id")
    }
  }
  if (anyDuplicated(out$source_metadata_id)) ledgr_evidence_abort("Duplicate source_metadata_id.")
  out <- out[order(out$source_metadata_id, method = "radix"), , drop = FALSE]
  rownames(out) <- NULL
  out
}

ledgr_fact_evidence <- function(rows, df, knowledge, labels = NULL, reason = NA_character_, prefix = "") {
  n <- nrow(rows)
  rows$knowledge <- rep_len(knowledge, n)
  rows$knowledge_reason <- rep_len(reason, n)
  rows$source_text <- ledgr_source_column(df, paste0(prefix, "source_text"))
  rows$source_metadata_id <- ledgr_source_column(df, paste0(prefix, "source_metadata_id"))
  for (field in names(labels)) {
    rows[[paste0(field, "_civil_date")]] <- as.Date(labels[[field]])
    for (suffix in c("_calendar_id", "_timezone", "_venue_id")) {
      rows[[paste0(field, suffix)]] <- rep(NA_character_, n)
    }
  }
  rows
}

ledgr_civil_fields <- function(rows) {
  sub("_civil_date$", "", grep("_civil_date$", names(rows), value = TRUE))
}

ledgr_fact_frame_pending_civil <- function(frame) {
  for (field in ledgr_civil_fields(frame)) {
    if (any(!is.na(frame[[paste0(field, "_civil_date")]]) & is.na(frame[[paste0(field, "_venue_id")]]))) return(TRUE)
  }
  FALSE
}

# One small public table per distinct combination of civil declarations.
# Instant-only rows share the empty table. Internal projections stay columnar.
ledgr_civil_view <- function(rows) {
  fields <- ledgr_civil_fields(rows)
  if (!length(fields)) return(NULL)
  empty <- data.frame(field = character(), civil_date = as.Date(character()),
    calendar_id = character(), timezone = character(), venue_id = character(),
    resolved_ts_utc = as.POSIXct(character(), tz = "UTC"))
  dates <- paste0(fields, "_civil_date")
  view <- rep(list(empty), nrow(rows))
  present <- which(Reduce(`|`, lapply(rows[dates], function(x) !is.na(x))))
  if (!length(present)) return(view)
  clocks <- lapply(fields, function(field) {
    date <- rows[[paste0(field, "_civil_date")]][present]
    value <- rows[[field]][present]
    value[is.na(date)] <- NA
    value
  })
  keys <- c(dates, paste0(fields, "_calendar_id"), paste0(fields, "_timezone"), paste0(fields, "_venue_id"))
  values <- c(as.list(rows[present, keys, drop = FALSE]), stats::setNames(clocks, fields))
  groups <- ledgr_fact_scope_group(list2DF(values), names(values))
  ix <- present[match(seq_len(max(groups)), groups)]
  parts <- lapply(fields, function(field) {
    take <- ix[!is.na(rows[[paste0(field, "_civil_date")]][ix])]
    venue <- rows[[paste0(field, "_venue_id")]][take]
    resolved <- rows[[field]][take]
    resolved[is.na(venue)] <- NA
    data.frame(group = match(take, ix), field = rep(field, length(take)),
      civil_date = rows[[paste0(field, "_civil_date")]][take],
      calendar_id = rows[[paste0(field, "_calendar_id")]][take],
      timezone = rows[[paste0(field, "_timezone")]][take], venue_id = venue,
      resolved_ts_utc = resolved)
  })
  all <- do.call(rbind, parts)
  # Canonical row names are local to the declaration, never the source vector.
  parts <- split(all[-1L], all$group)
  view[present] <- lapply(parts, function(x) {
    rownames(x) <- NULL
    x })[groups]
  view
}

ledgr_family_header <- function(family, scope_id, metadata) {
  out <- ledgr_native_empty(ledgr_snapshot_layout$snapshot_fact_families, 1L)
  out$family <- family
  out$scope_id <- scope_id
  out$family_schema_version <- ledgr_fact_schema_version
  for (key in intersect(names(metadata), names(out)[-(1:3)])) out[[key]] <- metadata[[key]]
  if (family == "sessions") {
    out$coverage_start <- as.Date(out$coverage_start)
    out$coverage_end <- as.Date(out$coverage_end)
  }
  if (family == "equity_corporate_actions") {
    out$snapshot_bound <- "snapshot_bound" %in% metadata$provenance_tiers
    out$upstream_vintage_bound <- "upstream_vintage_bound" %in% metadata$provenance_tiers
  }
  out
}

ledgr_header_metadata <- function(row, sources = NULL, overrides = NULL) {
  family <- row$family[[1L]]
  scope <- row$scope_id[[1L]]
  out <- as.list(row[1L, -(1:3), drop = FALSE])
  out <- out[!vapply(out, is.na, TRUE)]
  if (family == "membership") out$universe_id <- scope
  if (family == "sessions") {
    out$venue_id <- scope
    out$coverage_start <- as.character(out$coverage_start)
    out$coverage_end <- as.character(out$coverage_end)
    if (!is.null(out$schedule_basis)) {
      out$overrides <- overrides[overrides$venue_id == scope, , drop = FALSE]
      rownames(out$overrides) <- NULL
    }
  }
  if (family == "equity_corporate_actions") {
    tiers <- c("snapshot_bound", "upstream_vintage_bound")
    out$provenance_tiers <- tiers[unlist(out[tiers], use.names = FALSE)]
    out[tiers] <- NULL
  }
  if (!is.null(sources)) {
    src <- sources[sources$family == family & sources$scope_id == scope, -(1:2), drop = FALSE]
    rownames(src) <- NULL
    if (nrow(src)) out$source_metadata <- src
  }
  out
}

ledgr_family_tables <- function(family, scope_id, rows, headers, metadata) {
  table <- paste0("snapshot_", family)
  if (!table %in% names(ledgr_snapshot_layout)) ledgr_invalid_family()
  dictionary <- metadata[["source_metadata"]]
  sources <- ledgr_native_empty(ledgr_snapshot_layout$snapshot_source_metadata)
  if (!is.null(dictionary)) {
    sources <- cbind(family = rep(family, nrow(dictionary)), scope_id = rep(scope_id, nrow(dictionary)), dictionary)
  }
  out <- list(snapshot_fact_families = ledgr_family_header(family, scope_id, metadata),
              snapshot_source_metadata = sources)
  out[[table]] <- rows[names(ledgr_snapshot_layout[[table]])]
  if (family == "membership") out$snapshot_membership_sets <- headers[names(ledgr_snapshot_layout$snapshot_membership_sets)]
  if (family == "sessions") {
    out$snapshot_session_overrides <- metadata[["overrides"]] %||%
      ledgr_native_empty(ledgr_snapshot_layout$snapshot_session_overrides)
  }
  links <- c(rows$source_metadata_id, headers$source_metadata_id, metadata[["schedule_source_metadata_id"]],
             metadata[["overrides"]]$source_metadata_id)
  if (!setequal(links[!is.na(links)], sources$source_metadata_id)) {
    ledgr_evidence_abort("Each source_metadata_id must resolve once in its family and scope with no unused keys.")
  }
  out
}

ledgr_invalid_family <- function() {
  rlang::abort("`facts` must be an untampered ledgr_facts object.", class = c("ledgr_invalid_facts", "ledgr_invalid_args"))
}

ledgr_check_families <- function(families) {
  versioned <- function(x) {
    inherits(x, "ledgr_fact_family") && is.list(x) &&
      identical(x[["schema_version"]], ledgr_fact_schema_version)
  }
  if (!length(families) || !all(vapply(families, versioned, TRUE))) ledgr_invalid_family()
  if (!all(vapply(families, ledgr_fact_family_intact, TRUE))) ledgr_invalid_family()
}

ledgr_stored_facts_check <- function(data) {
  fail <- function() {
    rlang::abort("Stored fact evidence is incomplete or inconsistent.",
      class = c("ledgr_snapshot_fact_evidence_invalid", "ledgr_invalid_state"))
  }
  owners <- data$snapshot_fact_families
  sources <- data$snapshot_source_metadata
  overrides <- data$snapshot_session_overrides
  sessions <- data$snapshot_sessions
  session_headers <- owners[owners$family == "sessions", , drop = FALSE]
  calendar <- match(sessions$venue_id, session_headers$scope_id)
  open <- which(sessions$status == "open")
  open_days <- sessions$session_date[open]
  ambiguous <- open_days[duplicated(open_days)]
  if (anyDuplicated(ledgr_fact_scope_group(sources, c("family", "scope_id", "source_metadata_id"))) ||
      any(sources$availability_lag_days < 0L, na.rm = TRUE) || any(!nzchar(trimws(sources$source_metadata_id)))) fail()
  if (nrow(sources)) {
    keys <- rbind(owners[c("family", "scope_id")], sources[c("family", "scope_id")])
    ids <- ledgr_fact_scope_group(keys, names(keys))
    if (any(!ids[-seq_len(nrow(owners))] %in% ids[seq_len(nrow(owners))])) fail()
  }
  if (any(!overrides$venue_id %in% session_headers$scope_id)) fail()
  for (i in seq_len(nrow(owners))) {
    header <- owners[i, , drop = FALSE]
    family <- header$family
    scope <- header$scope_id
    expected <- switch(family, membership = , sessions = scope, equity_corporate_actions = "equity",
                       observation_quarantine = "invalid_observations", "instrument")
    if (scope != expected || !nzchar(trimws(scope))) fail()
    rows <- data[[paste0("snapshot_", family)]]
    sets <- NULL
    if (family == "membership") {
      rows <- rows[rows$universe_id == scope, , drop = FALSE]
      sets <- data$snapshot_membership_sets
      sets <- sets[sets$universe_id == scope, , drop = FALSE]
      if (!header$shape %in% c("intervals", "snapshots") ||
          (header$shape == "intervals" && (nrow(sets) || any(!is.na(rows$set_id)))) ||
          (header$shape == "snapshots" && anyNA(rows$set_id))) fail()
    }
    changes <- NULL
    if (family == "sessions") {
      rows <- rows[rows$venue_id == scope, , drop = FALSE]
      changes <- overrides[overrides$venue_id == scope, , drop = FALSE]
      if (!nrow(rows)) fail()
      if (nrow(changes)) {
        idx <- match(changes$session_date, rows$session_date)
        if (!identical(header$schedule_basis, "generated") || anyNA(idx)) fail()
        for (name in c("source", "source_text", "source_metadata_id", "status")) {
          if (!identical(rows[[name]][idx], changes[[name]])) fail()
        }
        for (name in c("session_open", "session_close")) {
          if (!identical(format(rows[[name]][idx], "%H:%M:%S", tz = header$timezone), changes[[name]])) fail()
        }
        supplied <- !is.na(changes$knowledge_time)
        if (!identical(changes$knowledge_time[supplied], rows$knowledge_time[idx[supplied]])) fail()
      }
    }
    if (family == "equity_corporate_actions") {
      for (tier in c("snapshot_bound", "upstream_vintage_bound")) {
        if (!identical(header[[tier]], tier %in% rows$provenance_tier)) fail()
      }
    }
    links <- c(rows$source_metadata_id, sets$source_metadata_id, changes$source_metadata_id,
               header$schedule_source_metadata_id)
    declared <- sources$source_metadata_id[sources$family == family & sources$scope_id == scope]
    if (!setequal(links[!is.na(links)], declared)) fail()
    if (family == "observation_quarantine") next
    for (frame in list(rows, sets)) {
      if (is.null(frame)) next
      if (any(!nzchar(trimws(frame$source))) ||
          any(!frame$knowledge %in% c("evidenced", "assumed", "assume_effective"))) fail()
      for (field in ledgr_civil_fields(frame)) {
        date <- frame[[paste0(field, "_civil_date")]]
        idx <- open[match(date, open_days)]
        event <- field %in% c("entitlement_time", "effective_time", "payment_time")
        time <- if (event) sessions$session_close else sessions$session_open
        if (any(!is.na(date) & (is.na(idx) | date %in% ambiguous | is.na(frame[[field]]) |
                               frame[[field]] != time[idx]))) fail()
        for (suffix in c("venue_id", "timezone", "calendar_id")) {
          expected <- if (suffix == "venue_id") sessions$venue_id[idx] else session_headers[[suffix]][calendar[idx]]
          if (!identical(frame[[paste0(field, "_", suffix)]], expected)) fail()
        }
      }
    }
  }
  invisible(TRUE)
}
