ledgr_snapshot_write_availability <- function(con,
                                              snapshot_id,
                                              facts,
                                              quarantine,
                                              invalid_observations,
                                              off_session = NULL) {
  status <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT status FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$status
  if (length(status) != 1L || !identical(status[[1L]], "CREATED")) {
    rlang::abort(
      "Availability evidence can be written only to a CREATED snapshot.",
      class = "LEDGR_SNAPSHOT_IMMUTABLE"
    )
  }
  facts <- ledgr_facts_unwrap_validated(facts)
  append <- function(table, rows) {
    if (nrow(rows)) ledgr_store_append(con, table, cbind(snapshot_id = snapshot_id, rows))
  }
  for (family in facts$families) {
    tables <- ledgr_family_tables(family$family, family$scope_id, family$rows, family$headers, family$metadata)
    for (name in names(tables)) append(name, tables[[name]])
  }
  if (identical(invalid_observations, "quarantine")) {
    append("snapshot_fact_families", ledgr_family_header("observation_quarantine", "invalid_observations",
      list(disposition = "excluded", invalid_observations = "quarantine",
           acknowledged = TRUE, row_count = nrow(quarantine))))
  }
  levels <- NULL
  for (rows in list(quarantine, off_session)) {
    if (!is.null(rows) && nrow(rows)) {
      append("snapshot_observation_quarantine", rows)
      append("snapshot_observation_fields", attr(rows, "fields"))
      levels <- attr(rows, "levels")
    }
  }
  if (!is.null(levels)) append("snapshot_observation_levels", levels)

  DBI::dbExecute(
    con,
    ledgr_sql(con, "UPDATE {source}snapshots SET hash_rule_version = ? WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) AND status = 'CREATED'"),
    params = list(ledgr_snapshot_content_hash_rule_version, snapshot_id)
  )
  invisible(TRUE)
}

ledgr_snapshot_hash_rule_version <- function(con, snapshot_id) {
  value <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT hash_rule_version FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$hash_rule_version
  if (length(value) == 0L || is.na(value[[1L]])) {
    rlang::abort(
      "Snapshot hash rule version is missing.",
      class = c("ledgr_snapshot_hash_rule_unsupported", "ledgr_invalid_state")
    )
  }
  value <- as.integer(value[[1L]])
  if (!identical(value, ledgr_snapshot_content_hash_rule_version)) {
    rlang::abort(
      sprintf("Unsupported snapshot hash rule version: %s.", value),
      class = c("ledgr_snapshot_hash_rule_unsupported", "ledgr_invalid_state")
    )
  }
  value
}

ledgr_snapshot_require_current_hash_rule <- function(rule) {
  if (length(rule) != 1L || is.na(rule) ||
      !identical(as.integer(rule), ledgr_snapshot_content_hash_rule_version)) {
    shown <- if (length(rule) != 1L || is.na(rule)) "missing" else
      as.character(rule)
    rlang::abort(
      sprintf("Unsupported snapshot hash rule version: %s.", shown),
      class = c("ledgr_snapshot_hash_rule_unsupported", "ledgr_invalid_state")
    )
  }
  invisible(TRUE)
}

ledgr_snapshot_availability_tables <- function() {
  c(
    snapshot_fact_families = "family, scope_id",
    snapshot_source_metadata = "family, scope_id, source_metadata_id",
    snapshot_session_overrides = "venue_id, session_date",
    snapshot_membership_sets = "universe_id, set_id",
    snapshot_membership = "fact_id",
    snapshot_trading_status = "fact_id",
    snapshot_lifetime = "fact_id",
    snapshot_equity_corporate_actions = "fact_id",
    snapshot_sessions = "venue_id, session_date",
    snapshot_observation_quarantine = "quarantine_id"
  )
}

ledgr_snapshot_availability_read <- function(con, snapshot_id) {
  tables <- ledgr_snapshot_availability_tables()
  # One catalogue read finds which availability tables exist (LDG-3017).
  existing <- DBI::dbGetQuery(
    con,
    paste0(
      "SELECT table_name FROM system.information_schema.tables WHERE table_catalog = ",
      DBI::dbQuoteString(con, ledgr_source_database(con)$name),
      " AND table_schema = 'main' AND table_name IN (",
      paste(DBI::dbQuoteString(con, names(tables)), collapse = ", "),
      ")"
    )
  )$table_name
  out <- lapply(names(tables), function(table_name) {
    if (!table_name %in% existing) return(data.frame())
    DBI::dbGetQuery(
      con,
      sprintf(
        "SELECT * EXCLUDE (snapshot_id) FROM %s WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) ORDER BY %s",
        ledgr_relation(con, table_name),
        tables[[table_name]]
      ),
      params = list(snapshot_id)
    )
  })
  names(out) <- names(tables)
  out
}

ledgr_snapshot_quarantine_counted <- function(rows) {
  if (is.null(rows) || nrow(rows) == 0L || !"reason" %in% names(rows)) return(rows)
  rows[rows$reason != ledgr_off_session_reason, , drop = FALSE]
}

ledgr_snapshot_membership_set_abort <- function(message) {
  rlang::abort(
    message,
    class = c("ledgr_snapshot_membership_set_invalid", "ledgr_invalid_state")
  )
}

ledgr_snapshot_membership_time_equal <- function(left, right) {
  left <- as.numeric(left)
  right <- as.numeric(right)
  (is.na(left) & is.na(right)) |
    (!is.na(left) & !is.na(right) & left == right)
}

ledgr_snapshot_membership_sweep_rows <- function(membership,
                                                 membership_sets) {
  if (nrow(membership) == 0L) return(membership)
  set_rows <- !is.na(membership$set_id)
  if (!any(set_rows)) return(membership)

  if (any(!nzchar(membership$set_id[set_rows]))) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows require a non-empty set identity."
    )
  }
  if (any(is.na(membership$member[set_rows]) |
      !membership$member[set_rows])) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows must assert member = TRUE."
    )
  }
  if (nrow(membership_sets) == 0L ||
      anyNA(membership_sets$universe_id) ||
      anyNA(membership_sets$set_id) ||
      any(!nzchar(membership_sets$universe_id)) ||
      any(!nzchar(membership_sets$set_id)) ||
      anyNA(membership_sets$complete)) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set headers are malformed."
    )
  }
  identity_columns <- c("universe_id", "set_id")
  identity_rows <- rbind(
    membership_sets[, identity_columns, drop = FALSE],
    membership[set_rows, identity_columns, drop = FALSE]
  )
  identity_group <- ledgr_fact_scope_group(identity_rows, identity_columns)
  header_count <- nrow(membership_sets)
  header_group <- identity_group[seq_len(header_count)]
  row_group <- identity_group[header_count + seq_len(sum(set_rows))]
  if (anyDuplicated(header_group)) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set header identity is duplicated."
    )
  }
  header_index <- match(row_group, header_group)
  if (anyNA(header_index)) {
    rlang::abort(
      "Snapshot membership rows reference a missing membership-set header.",
      class = c("ledgr_snapshot_membership_set_missing", "ledgr_invalid_state")
    )
  }
  if (!all(ledgr_snapshot_membership_time_equal(
    membership$effective_from[set_rows],
    membership_sets$effective_from[header_index]
  ))) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows do not match their header effective time."
    )
  }
  if (any(!is.na(membership$effective_to[set_rows]))) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows must have an open effective interval."
    )
  }
  if (!all(ledgr_snapshot_membership_time_equal(
    membership$knowledge_time[set_rows],
    membership_sets$knowledge_time[header_index]
  ))) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows do not match their header knowledge time."
    )
  }
  for (key in c("source", "knowledge", "knowledge_reason",
                grep("^(effective_from|knowledge_time)_", names(membership_sets), value = TRUE))) {
    if (!identical(unname(membership[[key]][set_rows]), unname(membership_sets[[key]][header_index]))) {
      ledgr_snapshot_membership_set_abort("Membership clocks and sources must match the declared header.")
    }
  }
  member_columns <- c(identity_columns, "instrument_id")
  member_group <- ledgr_fact_scope_group(
    membership[set_rows, member_columns, drop = FALSE],
    member_columns
  )
  if (anyDuplicated(member_group)) {
    ledgr_snapshot_membership_set_abort(
      "Snapshot membership-set rows contain a duplicate member identity."
    )
  }

  interval_rows <- !set_rows
  if (!any(interval_rows)) return(membership[0, , drop = FALSE])
  scope <- ledgr_fact_scope_group(
    membership,
    c("instrument_id", "universe_id")
  )
  shared_scope <- set_rows & scope %in% scope[interval_rows]
  membership[interval_rows | shared_scope, , drop = FALSE]
}

ledgr_snapshot_validate_availability_for_seal <- function(con, snapshot_id) {
  data <- ledgr_snapshot_availability_read(con, snapshot_id)
  # Off-session records are derived and unhashed; the seal checks below cover
  # the hashed quarantine rows only.
  data$snapshot_observation_quarantine <- ledgr_snapshot_quarantine_counted(data$snapshot_observation_quarantine)
  families <- data$snapshot_fact_families
  if (nrow(families) == 0L) {
    row_count <- sum(vapply(
      data[setdiff(names(data), "snapshot_fact_families")],
      nrow,
      integer(1)
    ))
    if (row_count == 0L) return(invisible(TRUE))
    rlang::abort(
      "Snapshot fact rows require a declared fact-family header.",
      class = c("ledgr_snapshot_fact_family_missing", "ledgr_invalid_state")
    )
  }
  valid_families <- c(
    "membership", "trading_status", "lifetime",
    "equity_corporate_actions", "sessions", "observation_quarantine"
  )
  if (any(!families$family %in% valid_families) ||
      any(families$family_schema_version != ledgr_fact_schema_version)) {
    rlang::abort(
      "Snapshot contains an unsupported fact family or family schema version.",
      class = c("ledgr_snapshot_fact_family_invalid", "ledgr_invalid_state")
    )
  }
  ledgr_stored_facts_check(data)

  required_headers <- list(
    membership = unique(c(
      data$snapshot_membership$universe_id,
      data$snapshot_membership_sets$universe_id
    )),
    trading_status = if (nrow(data$snapshot_trading_status) > 0L) "instrument" else character(),
    lifetime = if (nrow(data$snapshot_lifetime) > 0L) "instrument" else character(),
    equity_corporate_actions = if (
      nrow(data$snapshot_equity_corporate_actions) > 0L
    ) "equity" else character(),
    sessions = unique(data$snapshot_sessions$venue_id)
  )
  for (family_name in names(required_headers)) {
    scopes <- required_headers[[family_name]]
    if (length(scopes) > 0L && any(!scopes %in% families$scope_id[families$family == family_name])) {
      rlang::abort(
        sprintf("Snapshot %s rows lack their fact-family header.", family_name),
        class = c("ledgr_snapshot_fact_family_missing", "ledgr_invalid_state")
      )
    }
  }

  instrument_tables <- c("snapshot_membership", "snapshot_trading_status", "snapshot_lifetime")
  known <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT instrument_id FROM {source}snapshot_instruments WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$instrument_id
  for (table_name in instrument_tables) {
    rows <- data[[table_name]]
    if (nrow(rows) > 0L && any(!rows$instrument_id %in% known)) {
      rlang::abort(
        sprintf("%s references an instrument absent from the snapshot master.", table_name),
        class = c("ledgr_snapshot_fact_referential_integrity", "ledgr_invalid_state")
      )
    }
  }
  corporate_actions <- data$snapshot_equity_corporate_actions
  if (nrow(corporate_actions) > 0L) {
    parent_unknown <- !corporate_actions$parent_instrument_id %in% known
    recipient_unknown <- !is.na(corporate_actions$recipient_instrument_id) &
      !corporate_actions$recipient_instrument_id %in% known
    if (any(parent_unknown) || any(recipient_unknown)) {
      rlang::abort(
        paste(
          "snapshot_equity_corporate_actions references an instrument",
          "absent from the snapshot master."
        ),
        class = c(
          "ledgr_snapshot_fact_referential_integrity",
          "ledgr_invalid_state"
        )
      )
    }
  }

  intervals <- c(instrument_tables, "snapshot_sessions")
  for (table_name in intervals) {
    rows <- data[[table_name]]
    if (nrow(rows) > 0L && any(!is.na(rows$effective_to) & rows$effective_to <= rows$effective_from)) {
      rlang::abort(
        sprintf("%s contains an invalid half-open interval.", table_name),
        class = c("ledgr_snapshot_fact_interval_invalid", "ledgr_invalid_state")
      )
    }
  }

  timestamp_columns <- list(
    snapshot_membership_sets = c("effective_from", "knowledge_time"),
    snapshot_membership = c("effective_from", "effective_to", "knowledge_time"),
    snapshot_trading_status = c("effective_from", "effective_to", "knowledge_time"),
    snapshot_lifetime = c("effective_from", "effective_to", "knowledge_time"),
    snapshot_equity_corporate_actions = c(
      "entitlement_time", "effective_time", "knowledge_time", "payment_time"
    ),
    snapshot_sessions = c(
      "effective_from", "effective_to", "knowledge_time", "session_open", "session_close"
    ),
    snapshot_observation_quarantine = "supplied_ts_utc"
  )
  for (table_name in names(timestamp_columns)) {
    rows <- data[[table_name]]
    for (column_name in timestamp_columns[[table_name]]) {
      values <- rows[[column_name]]
      keep <- !is.na(values)
      if (any(keep)) {
        ledgr_assert_whole_second_utc(
          values[keep],
          label = paste0(table_name, ".", column_name),
          class = c("ledgr_snapshot_fact_timestamp_invalid", "ledgr_invalid_state")
        )
      }
    }
  }

  membership <- data$snapshot_membership
  membership_sets <- data$snapshot_membership_sets
  if (nrow(membership) > 0L) {
    membership <- ledgr_snapshot_membership_sweep_rows(
      membership,
      membership_sets
    )
    ledgr_fact_validate_membership_conflicts(membership)
  }
  # The stored set declarations pass the same tie rule as constructed facts,
  # so rows appended below the constructors cannot seal an ambiguous universe.
  # It runs on set rows the sweep above has found valid and unique.
  ledgr_fact_validate_membership_ties(membership_sets, data$snapshot_membership)

  status_rows <- data$snapshot_trading_status
  if (nrow(status_rows) > 0L) {
    ledgr_fact_validate_status_rows(status_rows)
  }
  lifetime_rows <- data$snapshot_lifetime
  if (nrow(lifetime_rows) > 0L) {
    ledgr_fact_validate_lifetime_conflicts(lifetime_rows)
  }
  if (nrow(corporate_actions) > 0L) {
    ledgr_validate_equity_corporate_action_rows(
      corporate_actions,
      state = TRUE
    )
  }

  sessions <- data$snapshot_sessions
  if (nrow(sessions) > 0L) {
    by_venue <- split(sessions, sessions$venue_id)
    complete <- vapply(by_venue, function(rows) {
      expected <- seq(min(rows$session_date), max(rows$session_date), by = "day")
      identical(as.character(expected), as.character(sort(rows$session_date)))
    }, logical(1))
    open <- sessions$status == "open"
    times_ok <- !any(open & (is.na(sessions$session_open) | is.na(sessions$session_close))) &&
      !any(!open & (!is.na(sessions$session_open) | !is.na(sessions$session_close))) &&
      !any(open & sessions$session_open >= sessions$session_close, na.rm = TRUE)
    if (!all(complete) || !times_ok) {
      rlang::abort(
        "Snapshot session facts are incomplete or malformed.",
        class = c("ledgr_snapshot_sessions_invalid", "ledgr_invalid_state")
      )
    }
    session_headers <- families[families$family == "sessions", , drop = FALSE]
    coverage_ok <- vapply(seq_len(nrow(session_headers)), function(i) {
      meta <- ledgr_header_metadata(session_headers[i, , drop = FALSE], overrides = data$snapshot_session_overrides)
      rows <- sessions[sessions$venue_id == session_headers$scope_id[[i]], , drop = FALSE]
      timezone <- as.character(meta$timezone %||% "")
      bounds_ok <- FALSE
      knowledge_ok <- FALSE
      if (nrow(rows) > 0L && length(timezone) == 1L && timezone %in% OlsonNames()) {
        expected_from <- as.POSIXct(paste(rows$session_date, "00:00:00"), tz = timezone)
        expected_to <- as.POSIXct(paste(rows$session_date + 1, "00:00:00"), tz = timezone)
        bounds_ok <- identical(as.numeric(rows$effective_from), as.numeric(expected_from)) &&
          identical(as.numeric(rows$effective_to), as.numeric(expected_to))
        open_rows <- rows$status == "open"
        late <- ifelse(
          open_rows,
          rows$knowledge_time > rows$session_open,
          rows$knowledge_time > rows$effective_from
        )
        late[is.na(late)] <- TRUE
        knowledge_ok <- !any(late)
      }
      nrow(rows) > 0L && bounds_ok && knowledge_ok &&
        identical(meta$venue_id, session_headers$scope_id[[i]]) &&
        identical(meta$coverage_start, as.character(min(rows$session_date))) &&
        identical(meta$coverage_end, as.character(max(rows$session_date))) &&
        length(timezone) == 1L && timezone %in% OlsonNames()
    }, logical(1))
    if (!all(coverage_ok)) {
      rlang::abort(
        "Snapshot session metadata does not match its persisted calendar coverage.",
        class = c("ledgr_snapshot_sessions_invalid", "ledgr_invalid_state")
      )
    }
  }

  quarantine <- data$snapshot_observation_quarantine
  q_header <- families[
    families$family == "observation_quarantine" & families$scope_id == "invalid_observations",
    ,
    drop = FALSE
  ]
  if (nrow(quarantine) > 0L && nrow(q_header) != 1L) {
    rlang::abort(
      "Quarantined observations require an explicit acknowledgement header.",
      class = c("ledgr_snapshot_quarantine_unacknowledged", "ledgr_invalid_state")
    )
  }
  if (nrow(q_header) == 1L) {
    meta <- q_header
    acknowledged <- isTRUE(meta$acknowledged) && identical(meta$invalid_observations, "quarantine") &&
      identical(as.integer(meta$row_count), nrow(quarantine))
    if (!acknowledged) {
      rlang::abort(
        "Observation quarantine acknowledgement does not match its retained rows.",
        class = c("ledgr_snapshot_quarantine_unacknowledged", "ledgr_invalid_state")
      )
    }
  }
  invisible(TRUE)
}
