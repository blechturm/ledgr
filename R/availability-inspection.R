#' Inspect point-in-time fact evidence
#'
#' `ledgr_facts_history()` returns supplied assertions retrospectively.
#' `ledgr_facts_resolve()` returns only the state supported at one decision
#' cutoff. Both functions accept an in-memory fact family or bundle, or a
#' sealed snapshot. Results are eager and read-only.
#' Default prints show the columns needed to interpret the selected family and
#' operation, disclose omitted stored columns, and leave the complete `$rows`
#' and `$evidence` members unchanged. Session-resolution `knowledge_time` is a
#' presentation value derived from applicable `$evidence`; it is not stored in
#' `$rows`.
#'
#' @param facts A fact-family object, a `ledgr_facts` bundle, or a sealed
#'   `ledgr_snapshot`.
#' @param family Either `"membership"` or `"sessions"`.
#' @param scope_id The membership universe or session venue identifier.
#' @param instruments Optional instrument identifiers. Valid only for
#'   membership. History filters assertions; resolution retains each distinct
#'   requested identifier, including false and unknown states.
#' @param from,to Optional history bounds. Membership bounds are full UTC
#'   instants interpreted as `[from, to)`. Session bounds are inclusive civil
#'   dates.
#' @param at One full UTC cutoff for resolution. Bare dates are rejected.
#' @param x A `ledgr_facts_history` or `ledgr_facts_resolution` result.
#' @param ... Unused.
#'
#' @return A classed list with eager tibble `rows` and `evidence` members plus
#'   serializable `metadata`.
#' @section Information boundary:
#' History may include future-effective, future-known, and audit-only evidence.
#' Resolution excludes evidence not yet effective and knowable at `at`.
#' Neither result is a strategy context or a selection surface.
#' @section Errors:
#' Invalid argument combinations raise `ledgr_facts_inspection_invalid_args`.
#' Missing scopes raise `ledgr_facts_scope_not_found`. Snapshot inputs must be
#' sealed and hash-valid on every call.
#' @name ledgr_facts_inspection
NULL

#' @rdname ledgr_facts_inspection
#' @export
ledgr_facts_history <- function(facts,
                                family,
                                scope_id,
                                instruments = NULL,
                                from = NULL,
                                to = NULL) {
  family <- ledgr_facts_inspection_family(family)
  scope_id <- ledgr_fact_scalar_id(scope_id, "scope_id")
  source <- ledgr_facts_inspection_source(facts, family)
  family_row <- ledgr_facts_inspection_scope(source, family, scope_id)
  instruments <- ledgr_facts_inspection_instruments(instruments, family)

  if (identical(family, "membership")) {
    bounds <- ledgr_facts_history_time_bounds(from, to)
    full <- ledgr_membership_evidence(source$data, scope_id)
    selected <- ledgr_membership_history_select(full, instruments, bounds$from, bounds$to)
    rows <- selected[, setdiff(names(selected), c("knowledge", "knowledge_reason", "source_text", "source_metadata_id", "civil_time")), drop = FALSE]
    range_metadata <- list(from = bounds$from_label, to = bounds$to_label)
  } else {
    bounds <- ledgr_facts_history_date_bounds(from, to, family_row$metadata)
    selected <- source$data$sessions[
      source$data$sessions$venue_id == scope_id &
        source$data$sessions$session_date >= bounds$from &
        source$data$sessions$session_date <= bounds$to, ,
      drop = FALSE
    ]
    selected <- ledgr_session_evidence(selected)
    rows <- selected[, setdiff(names(selected), c("knowledge", "knowledge_reason", "source_text", "source_metadata_id", "civil_time")), drop = FALSE]
    range_metadata <- list(from = as.character(bounds$from), to = as.character(bounds$to))
  }

  ledgr_facts_inspection_result(
    class = "ledgr_facts_history",
    rows = rows,
    evidence = selected,
    metadata = c(
      list(
        operation = "history",
        family = family,
        scope_id = scope_id,
        normalization_version = 1L,
        knowledge = family_row$metadata$knowledge %||% NA_character_
      ),
      ledgr_selected_metadata(family_row$metadata, selected),
      range_metadata,
      source$metadata
    )
  )
}

#' @rdname ledgr_facts_inspection
#' @export
ledgr_facts_resolve <- function(facts,
                                family,
                                scope_id,
                                at,
                                instruments = NULL) {
  family <- ledgr_facts_inspection_family(family)
  scope_id <- ledgr_fact_scalar_id(scope_id, "scope_id")
  at <- ledgr_facts_inspection_cutoff(at, "at")
  source <- ledgr_facts_inspection_source(facts, family)
  family_row <- ledgr_facts_inspection_scope(source, family, scope_id)
  instruments <- ledgr_facts_inspection_instruments(instruments, family)

  if (identical(family, "membership")) {
    resolved <- ledgr_membership_resolve_at(
      source$data,
      universe_id = scope_id,
      cutoff = at,
      instruments = instruments
    )
    rows <- resolved$rows
    evidence_ids <- as.character(unique(unlist(resolved$support, use.names = FALSE)))
    evidence <- ledgr_membership_evidence(source$data, scope_id, evidence_ids)
  } else {
    resolved <- ledgr_session_resolve_at(
      source$data$sessions,
      scope_id,
      at,
      family_row$metadata
    )
    rows <- resolved$rows
    evidence <- resolved$evidence
  }

  ledgr_facts_inspection_result(
    class = "ledgr_facts_resolution",
    support = resolved$support,
    rows = rows,
    evidence = evidence,
    metadata = c(
      ledgr_selected_metadata(family_row$metadata, evidence),
      list(
        operation = "resolve",
        family = family,
        scope_id = scope_id,
        at = ledgr_fact_time_token(at),
        normalization_version = 1L,
        knowledge = family_row$metadata$knowledge %||% NA_character_
      ),
      source$metadata
    )
  )
}

#' @rdname ledgr_facts_inspection
#' @export
print.ledgr_facts_history <- function(x, ...) {
  cat("ledgr facts history\n")
  cat("Family: ", x$metadata$family, " [", x$metadata$scope_id, "]\n", sep = "")
  cat("Rows:   ", nrow(x$rows), "\n", sep = "")
  view <- ledgr_facts_inspection_print_view(x)
  print(utils::head(view, 10L), width = Inf)
  if (nrow(x$rows) > 10L) cat("# ... with ", nrow(x$rows) - 10L, " more row(s)\n", sep = "")
  ledgr_facts_inspection_print_disclosure(x, view)
  invisible(x)
}

#' @rdname ledgr_facts_inspection
#' @export
print.ledgr_facts_resolution <- function(x, ...) {
  cat("ledgr facts resolution\n")
  cat("Family: ", x$metadata$family, " [", x$metadata$scope_id, "]\n", sep = "")
  cat("At:     ", x$metadata$at, "\n", sep = "")
  cat("Rows:   ", nrow(x$rows), "\n", sep = "")
  view <- ledgr_facts_inspection_print_view(x)
  print(view, width = Inf)
  ledgr_facts_inspection_print_disclosure(x, view)
  invisible(x)
}

ledgr_facts_inspection_print_view <- function(x) {
  family <- x$metadata$family
  operation <- x$metadata$operation
  columns <- if (identical(family, "membership") && identical(operation, "history")) {
    c(
      "evidence_type", "instrument_id", "member", "effective_from",
      "knowledge_time", "complete"
    )
  } else if (identical(family, "membership")) {
    c("instrument_id", "member", "reason")
  } else if (identical(operation, "history")) {
    c("session_date", "status", "session_open", "session_close", "knowledge_time")
  } else {
    c("session_date", "status", "session_open", "session_close", "reason")
  }
  view <- tibble::as_tibble(x$rows[, intersect(columns, names(x$rows)), drop = FALSE])
  if (identical(family, "sessions") && identical(operation, "resolve")) {
    view$knowledge_time <- ledgr_facts_resolution_knowledge_time(x)
  }
  view
}

ledgr_facts_resolution_knowledge_time <- function(x) {
  missing_time <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  out <- rep(missing_time, nrow(x$rows))
  if (
    nrow(x$rows) == 0L || nrow(x$evidence) == 0L ||
      !all(c("evidence_ids") %in% names(x$rows)) ||
      !all(c("evidence_id", "knowledge_time") %in% names(x$evidence))
  ) {
    return(out)
  }
  support <- attr(x, "support", exact = TRUE)
  if (is.null(support)) {
    return(x$evidence$knowledge_time[match(x$rows$evidence_ids, x$evidence$evidence_id)])
  }
  index <- match(unlist(support, use.names = FALSE), x$evidence$evidence_id)
  if (length(index)) {
    at <- rep(seq_along(support), lengths(support))
    times <- x$evidence$knowledge_time[index]
    ord <- order(times, na.last = NA, method = "radix")
    out[at[ord]] <- times[ord]
  }
  out
}

ledgr_facts_inspection_print_disclosure <- function(x, view) {
  omitted <- setdiff(names(x$rows), names(view))
  label <- if (length(omitted) == 0L) "none" else paste(omitted, collapse = ", ")
  cat("# i Omitted stored columns: ", label, ".\n", sep = "")
  if ("knowledge_time" %in% setdiff(names(view), names(x$rows))) {
    cat("# i knowledge_time is derived from $evidence; it is not stored in $rows.\n")
  }
  cat("# i Full rows remain in $rows; supporting evidence remains in $evidence.\n")
  invisible(x)
}

ledgr_facts_inspection_result <- function(class, rows, evidence, metadata, support = NULL) {
  structure(
    list(
      schema_version = 1L,
      rows = tibble::as_tibble(rows),
      evidence = tibble::as_tibble(evidence),
      metadata = metadata
    ),
    support = support,
    class = c(class, "list")
  )
}

ledgr_facts_inspection_family <- function(family) {
  allowed <- c("membership", "sessions")
  if (!is.character(family) || length(family) != 1L || is.na(family) ||
    !family %in% allowed) {
    rlang::abort(
      sprintf("`family` must be one of: %s.", paste(allowed, collapse = ", ")),
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  family
}

ledgr_facts_inspection_instruments <- function(instruments, family) {
  if (is.null(instruments)) {
    return(NULL)
  }
  if (!identical(family, "membership")) {
    rlang::abort(
      "`instruments` is valid only for membership facts.",
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  if (!is.character(instruments) || length(instruments) == 0L) {
    rlang::abort(
      "`instruments` must be NULL or a non-empty character vector.",
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  ids <- ledgr_fact_instrument_ids(instruments, allow_missing = FALSE)
  unique(ids)
}

ledgr_facts_inspection_source <- function(x, family) {
  if (inherits(x, "ledgr_fact_family")) x <- ledgr_facts(x)
  if (inherits(x, "ledgr_facts")) {
    x <- ledgr_facts_assert(x)
    return(list(
      data = ledgr_facts_inspection_data(x),
      metadata = list(source = "facts", bundle_hash = x$bundle_hash)
    ))
  }
  if (!inherits(x, "ledgr_snapshot")) {
    rlang::abort(
      "`facts` must be a fact family, facts bundle, or sealed snapshot.",
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  opened <- ledgr_snapshot_connection(x)
  if (isTRUE(opened$opened_new)) on.exit(ledgr_snapshot_close(x), add = TRUE)
  stored_hash <- tryCatch(
    ledgr_snapshot_ensure_verified(
      opened$con,
      x$snapshot_id,
      corruption_class = c(
        "ledgr_facts_snapshot_hash_mismatch",
        "ledgr_invalid_snapshot"
      ),
      corruption_message = paste(
        "Snapshot hash mismatch; facts inspection refuses corrupted evidence."
      )
    ),
    LEDGR_SNAPSHOT_NOT_SEALED = function(e) {
      rlang::abort(
        "Facts inspection requires a SEALED snapshot.",
        class = c("ledgr_facts_snapshot_not_sealed", "LEDGR_SNAPSHOT_NOT_SEALED")
      )
    }
  )
  read <- function(table, order) ledgr_availability_read_table(opened$con, table, x$snapshot_id, order)
  data <- if (family == "sessions") {
    list(sessions = read("snapshot_sessions", "session_date"))
  } else {
    list(membership_sets = read("snapshot_membership_sets", "effective_from, knowledge_time, set_id"),
         membership = read("snapshot_membership", "effective_from, knowledge_time, fact_id"))
  }
  data$families <- ledgr_fact_headers_read(opened$con, x$snapshot_id)
  list(
    data = data,
    metadata = list(
      source = "snapshot",
      snapshot_id = x$snapshot_id,
      snapshot_hash = stored_hash,
      snapshot_hash_rule_version = ledgr_snapshot_hash_rule_version(opened$con, x$snapshot_id)
    )
  )
}

ledgr_facts_inspection_data <- function(facts) {
  data <- list(
    families = data.frame(),
    membership_sets = ledgr_empty_membership_sets(),
    membership = ledgr_empty_membership_rows(),
    status = data.frame(),
    lifetime = data.frame(),
    sessions = ledgr_empty_session_rows()
  )
  for (family in facts$families) {
    header <- data.frame(family = family$family, scope_id = family$scope_id,
                         family_schema_version = family$schema_version)
    header$metadata <- list(family$metadata)
    data$families <- rbind(data$families, header)
    if (identical(family$family, "membership")) {
      data$membership_sets <- rbind(data$membership_sets, family$headers)
      data$membership <- rbind(data$membership, family$rows)
    } else if (identical(family$family, "sessions")) {
      data$sessions <- rbind(data$sessions, family$rows)
    } else if (identical(family$family, "trading_status")) {
      data$status <- if (nrow(data$status) == 0L) family$rows else rbind(data$status, family$rows)
    } else if (identical(family$family, "lifetime")) {
      data$lifetime <- if (nrow(data$lifetime) == 0L) {
        family$rows
      } else {
        rbind(data$lifetime, family$rows)
      }
    }
  }
  data
}

ledgr_facts_inspection_scope <- function(source, family, scope_id) {
  row <- source$data$families[
    source$data$families$family == family & source$data$families$scope_id == scope_id, ,
    drop = FALSE
  ]
  if (nrow(row) != 1L) {
    rlang::abort(
      sprintf("Fact family '%s' does not declare scope '%s'.", family, scope_id),
      class = c("ledgr_facts_scope_not_found", "ledgr_invalid_args"),
      family = family,
      scope_id = scope_id
    )
  }
  list(row = row, metadata = row$metadata[[1L]])
}

ledgr_empty_membership_rows <- function() ledgr_native_empty(ledgr_snapshot_layout$snapshot_membership)
ledgr_empty_session_rows <- function() ledgr_native_empty(ledgr_snapshot_layout$snapshot_sessions)

ledgr_selected_metadata <- function(metadata, evidence) {
  source <- metadata[["source_metadata"]]
  if (is.null(source)) return(list())
  kept <- source[source$source_metadata_id %in% evidence$source_metadata_id, , drop = FALSE]
  rownames(kept) <- NULL
  if (nrow(kept)) list(source_metadata = kept) else list()
}

ledgr_membership_evidence <- function(data, scope_id, ids = NULL) {
  headers <- data$membership_sets[data$membership_sets$universe_id == scope_id, , drop = FALSE]
  rows <- data$membership[data$membership$universe_id == scope_id, , drop = FALSE]
  if (!is.null(ids)) {
    headers <- headers[paste0("set:", headers$set_id, recycle0 = TRUE) %in% ids, , drop = FALSE]
    rows <- rows[paste0("fact:", rows$fact_id, recycle0 = TRUE) %in% ids, , drop = FALSE]
  }
  header_evidence <- data.frame(
    evidence_type = rep("set_header", nrow(headers)),
    evidence_id = paste0("set:", headers$set_id, recycle0 = TRUE),
    instrument_id = rep(NA_character_, nrow(headers)),
    member = rep(NA, nrow(headers)),
    set_id = headers$set_id,
    effective_from = headers$effective_from,
    effective_to = as.POSIXct(rep(NA_real_, nrow(headers)), origin = "1970-01-01", tz = "UTC"),
    knowledge_time = headers$knowledge_time,
    complete = headers$complete,
    headers[c("source", "knowledge", "knowledge_reason", "source_text", "source_metadata_id")],
    stringsAsFactors = FALSE
  )
  row_evidence <- data.frame(
    evidence_type = rep("membership_assertion", nrow(rows)),
    evidence_id = paste0("fact:", rows$fact_id, recycle0 = TRUE),
    instrument_id = rows$instrument_id,
    member = rows$member,
    set_id = rows$set_id,
    effective_from = rows$effective_from,
    effective_to = rows$effective_to,
    knowledge_time = rows$knowledge_time,
    complete = rep(NA, nrow(rows)),
    rows[c("source", "knowledge", "knowledge_reason", "source_text", "source_metadata_id")],
    stringsAsFactors = FALSE
  )
  header_evidence$civil_time <- ledgr_civil_view(headers)
  row_evidence$civil_time <- ledgr_civil_view(rows)
  out <- rbind(header_evidence, row_evidence)
  out <- out[
    order(out$effective_from, out$knowledge_time, out$evidence_id, na.last = TRUE), ,
    drop = FALSE
  ]
  rownames(out) <- NULL
  out
}

ledgr_membership_history_select <- function(evidence, instruments, from, to) {
  keep <- rep(TRUE, nrow(evidence))
  if (!is.null(to)) keep <- keep & evidence$effective_from < to
  if (!is.null(from)) {
    is_header <- evidence$evidence_type == "set_header"
    is_set_row <- !is_header & !is.na(evidence$set_id)
    is_interval <- !is_header & is.na(evidence$set_id)
    overlaps <- is_interval & (is.na(evidence$effective_to) | evidence$effective_to > from)
    keep <- keep & (evidence$effective_from >= from | overlaps)
    headers_before <- which(
      is_header & evidence$effective_from < from &
        (is.null(to) | evidence$effective_from < to)
    )
    if (length(headers_before) > 0L) {
      ordered <- headers_before[order(
        evidence$effective_from[headers_before],
        evidence$knowledge_time[headers_before],
        evidence$evidence_id[headers_before],
        na.last = TRUE
      )]
      complete <- ordered[evidence$complete[ordered] %in% TRUE]
      anchor <- if (length(complete) > 0L) utils::tail(complete, 1L) else ordered[[1L]]
      context_headers <- ordered[match(anchor, ordered):length(ordered)]
      context_sets <- evidence$set_id[context_headers]
      keep[context_headers] <- TRUE
      keep[is_set_row & evidence$set_id %in% context_sets] <- TRUE
    }
  }
  if (!is.null(instruments)) {
    keep <- keep & (
      evidence$evidence_type == "set_header" |
        (!is.na(evidence$instrument_id) & evidence$instrument_id %in% instruments)
    )
  }
  evidence[keep, , drop = FALSE]
}

ledgr_session_evidence <- function(rows) {
  rows$evidence_type <- rep("session_assertion", nrow(rows))
  rows$evidence_id <- if (nrow(rows) == 0L) {
    character()
  } else {
    paste0("session:", rows$venue_id, ":", rows$session_date)
  }
  rows[, c(
    "evidence_type", "evidence_id", "venue_id", "session_date", "effective_from",
    "effective_to", "knowledge_time", "status", "session_open", "session_close",
    "source", "knowledge", "knowledge_reason", "source_text", "source_metadata_id"
  ), drop = FALSE]
}

ledgr_session_resolve_at <- function(rows, scope_id, at, metadata) {
  timezone <- metadata$timezone %||% "UTC"
  local_date <- as.Date(format(at, "%Y-%m-%d", tz = timezone))
  candidate <- rows[rows$venue_id == scope_id & rows$session_date == local_date, , drop = FALSE]
  evidence_id <- paste0("session:", scope_id, ":", local_date)
  if (nrow(candidate) == 0L) {
    result <- data.frame(
      venue_id = scope_id, session_date = local_date, status = NA_character_,
      session_open = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"),
      session_close = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"),
      reason = "missing_coverage", evidence_ids = "", stringsAsFactors = FALSE
    )
    return(list(rows = result, evidence = ledgr_session_evidence(candidate)))
  }
  usable <- !is.na(candidate$effective_from) & candidate$effective_from <= at &
    !is.na(candidate$knowledge_time) & candidate$knowledge_time <= at
  if (!any(usable)) {
    result <- data.frame(
      venue_id = scope_id, session_date = local_date, status = NA_character_,
      session_open = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"),
      session_close = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"),
      reason = "not_yet_knowable", evidence_ids = "", stringsAsFactors = FALSE
    )
    return(list(rows = result, evidence = ledgr_session_evidence(candidate[FALSE, , drop = FALSE])))
  }
  candidate <- candidate[which(usable)[[1L]], , drop = FALSE]
  result <- data.frame(
    venue_id = scope_id,
    session_date = local_date,
    status = as.character(candidate$status),
    session_open = as.POSIXct(candidate$session_open, tz = "UTC"),
    session_close = as.POSIXct(candidate$session_close, tz = "UTC"),
    reason = "session_asserted",
    evidence_ids = evidence_id,
    stringsAsFactors = FALSE
  )
  list(rows = result, evidence = ledgr_session_evidence(candidate))
}

ledgr_facts_inspection_cutoff <- function(x, arg) {
  if (inherits(x, "Date") && !inherits(x, "POSIXt")) {
    rlang::abort(
      sprintf("`%s` must be one full UTC instant, not a civil date.", arg),
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  full_utc <- "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"
  if (is.character(x) && (length(x) != 1L || !grepl(full_utc, x))) {
    rlang::abort(
      sprintf("`%s` must be one full UTC instant with a trailing Z.", arg),
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  value <- ledgr_fact_time(x, arg, allow_missing = FALSE)
  if (length(value) != 1L) {
    rlang::abort(
      sprintf("`%s` must be one full UTC instant.", arg),
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  value
}

ledgr_facts_history_time_bounds <- function(from, to) {
  from_value <- if (is.null(from)) NULL else ledgr_facts_inspection_cutoff(from, "from")
  to_value <- if (is.null(to)) NULL else ledgr_facts_inspection_cutoff(to, "to")
  if (!is.null(from_value) && !is.null(to_value) && to_value <= from_value) {
    rlang::abort(
      "Membership history requires `to > from`.",
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  list(
    from = from_value,
    to = to_value,
    from_label = if (is.null(from_value)) NA_character_ else ledgr_fact_time_token(from_value),
    to_label = if (is.null(to_value)) NA_character_ else ledgr_fact_time_token(to_value)
  )
}

ledgr_facts_history_date_bounds <- function(from, to, metadata) {
  from_value <- if (is.null(from)) {
    as.Date(metadata$coverage_start)
  } else {
    ledgr_fact_date_scalar(from, "from")
  }
  to_value <- if (is.null(to)) as.Date(metadata$coverage_end) else ledgr_fact_date_scalar(to, "to")
  if (to_value < from_value) {
    rlang::abort(
      "Session history requires `to >= from`.",
      class = c("ledgr_facts_inspection_invalid_args", "ledgr_invalid_args")
    )
  }
  list(from = from_value, to = to_value)
}
