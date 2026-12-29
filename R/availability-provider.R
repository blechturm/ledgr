ledgr_availability_provider_version <- function() {
  "ledgr_availability_provider_v1"
}

ledgr_availability_config_active <- function(config) {
  is.list(config$availability) && isTRUE(config$availability$active)
}

ledgr_availability_stable_ids <- function(ids) {
  ids <- unique(as.character(ids))
  ids <- ids[!is.na(ids) & nzchar(ids)]
  ids[order(enc2utf8(ids), method = "radix")]
}

ledgr_availability_read_table <- function(con, table, snapshot_id, order_by, evidence = TRUE) {
  fields <- ledgr_snapshot_layout[[table]]
  if (!evidence && table != "snapshot_fact_families") {
    fields <- fields[!grepl("_(civil_date|calendar_id|timezone|venue_id)$|^(knowledge|knowledge_reason|source_text|source_metadata_id)$",
                            names(fields))]
  }
  order <- strsplit(order_by, ", ", fixed = TRUE)[[1L]]
  DBI::dbGetQuery(
    con,
    sprintf(
      "SELECT %s FROM %s WHERE %s ORDER BY %s",
      paste(ledgr_r5_identifier(names(fields)), collapse = ", "),
      ledgr_relation(con, table), ledgr_r5_snapshot_filter,
      paste(ledgr_r5_key_expr(order, fields), "ASC NULLS LAST", collapse = ", ")
    ),
    params = list(snapshot_id)
  )
}

ledgr_availability_provider_data <- function(con, snapshot_id) {
  read <- function(con, table, snapshot_id, order) {
    ledgr_availability_read_table(con, table, snapshot_id, order, evidence = FALSE)
  }
  list(
    families = read(
      con, "snapshot_fact_families", snapshot_id, "family, scope_id"
    ),
    membership_sets = read(
      con, "snapshot_membership_sets", snapshot_id, "effective_from, knowledge_time, set_id"
    ),
    membership = read(
      con, "snapshot_membership", snapshot_id, "effective_from, knowledge_time, fact_id"
    ),
    status = read(
      con, "snapshot_trading_status", snapshot_id, "effective_from, knowledge_time, fact_id"
    ),
    lifetime = read(
      con, "snapshot_lifetime", snapshot_id, "effective_from, knowledge_time, fact_id"
    ),
    sessions = read(
      con, "snapshot_sessions", snapshot_id, "session_date"
    )
  )
}

ledgr_availability_applicable <- function(rows, cutoff, knowledge_cutoff = cutoff) {
  if (nrow(rows) == 0L) return(logical())
  effective <- !is.na(rows$effective_from) & rows$effective_from <= cutoff
  knowable <- !is.na(rows$knowledge_time) & rows$knowledge_time <= knowledge_cutoff
  before_end <- is.na(rows$effective_to) | cutoff < rows$effective_to
  effective & knowable & before_end
}

ledgr_membership_resolve_prepared <- function(data,
                                              universe_id,
                                              cutoff,
                                              instruments = NULL,
                                              knowledge_cutoff = cutoff) {
  headers <- data$membership_sets
  headers <- headers[headers$universe_id == universe_id, , drop = FALSE]
  if (nrow(headers) > 0L) {
    eligible <- !is.na(headers$effective_from) & headers$effective_from <= cutoff &
      !is.na(headers$knowledge_time) & headers$knowledge_time <= knowledge_cutoff
    headers <- headers[eligible, , drop = FALSE]
    header_order <- order(
      headers$effective_from,
      headers$knowledge_time,
      headers$set_id,
      method = "radix"
    )
    headers <- headers[header_order, , drop = FALSE]
  }
  set_index <- ledgr_membership_index_set_rows(
    data$membership,
    universe_id,
    headers$set_id
  )
  rows <- data$membership
  interval_rows <- rows[
    rows$universe_id == universe_id & is.na(rows$set_id),
    ,
    drop = FALSE
  ]
  interval_rows <- interval_rows[
    ledgr_availability_applicable(interval_rows, cutoff, knowledge_cutoff),
    ,
    drop = FALSE
  ]
  if (nrow(interval_rows) > 0L) {
    interval_rows <- interval_rows[
      order(
        interval_rows$effective_from,
        interval_rows$knowledge_time,
        interval_rows$fact_id,
        method = "radix"
      ),
      ,
      drop = FALSE
    ]
  }
  all_ids <- unique(c(
    as.character(set_index$rows$instrument_id),
    as.character(interval_rows$instrument_id)
  ))
  known <- rep(FALSE, length(all_ids))
  state <- rep(FALSE, length(all_ids))
  reason <- rep("", length(all_ids))
  support <- rep(list(character()), length(all_ids))
  interval_instrument_index <- match(interval_rows$instrument_id, all_ids)
  complete_refs <- NULL
  if (nrow(headers) > 0L) {
    # Declarations that share both clocks are one authority: admission refuses
    # the ones that could disagree (ledgr_fact_validate_membership_ties()). The
    # latest clock group that speaks for an instrument therefore decides its
    # state, and every declaration of that group that asserts it is cited.
    clock <- ledgr_fact_scope_group(
      headers, c("effective_from", "knowledge_time"), already_sorted = TRUE
    )
    complete <- which(headers$complete %in% TRUE)
    latest_complete <- 0L
    if (length(complete) > 0L) {
      latest_complete <- clock[[complete[[length(complete)]]]]
      complete_refs <- paste0("set:", headers$set_id[complete[clock[complete] == latest_complete]])
    }
    row_index <- unlist(set_index$by_header, use.names = FALSE)
    if (length(row_index) > 0L) {
      row_header <- rep(seq_len(nrow(headers)), lengths(set_index$by_header))
      row_instrument <- match(set_index$rows$instrument_id[row_index], all_ids)
      # Rows are in header order: an instrument's last row is in its latest group.
      last <- !duplicated(row_instrument, fromLast = TRUE)
      latest <- integer(length(all_ids))
      latest[row_instrument[last]] <- clock[row_header[last]]
      known <- latest > 0L
      state <- known & latest >= latest_complete
      reason[known] <- "omitted_from_complete_set"
      reason[state] <- "member_asserted"
      support[known & !state] <- list(complete_refs)
      cited <- which(state[row_instrument] & clock[row_header] == latest[row_instrument])
      evidence <- ledgr_membership_citations(
        row_instrument[cited],
        headers$set_id[row_header[cited]],
        set_index$rows$fact_id[row_index[cited]]
      )
      support[state] <- unname(split(evidence$id, evidence$cell))
    }
  }
  if (nrow(interval_rows) > 0L) {
    for (i in seq_len(nrow(interval_rows))) {
      instrument_index <- interval_instrument_index[[i]]
      known[[instrument_index]] <- TRUE
      if (isTRUE(interval_rows$member[[i]])) {
        state[[instrument_index]] <- TRUE
        reason[[instrument_index]] <- "member_asserted"
      } else {
        state[[instrument_index]] <- FALSE
        reason[[instrument_index]] <- "nonmember_asserted"
      }
      support[[instrument_index]] <- paste0("fact:", interval_rows$fact_id[[i]])
    }
  }
  members <- ledgr_availability_stable_ids(all_ids[known & state])
  requested <- if (is.null(instruments)) {
    members
  } else {
    unique(as.character(instruments))
  }
  requested_index <- match(requested, all_ids)
  resolved <- lapply(seq_along(requested), function(row) {
    id <- requested[[row]]
    instrument_index <- requested_index[[row]]
    if (!is.na(instrument_index) && known[[instrument_index]]) {
      return(list(
        instrument_id = id,
        member = state[[instrument_index]],
        reason = reason[[instrument_index]],
        evidence_ids = support[[instrument_index]] %||% character()
      ))
    }
    if (!is.null(complete_refs)) {
      return(list(
        instrument_id = id,
        member = FALSE,
        reason = "omitted_from_complete_set",
        evidence_ids = complete_refs
      ))
    }
    list(
      instrument_id = id,
      member = NA,
      reason = "unknown_no_usable_evidence",
      evidence_ids = character()
    )
  })
  resolution_rows <- data.frame(
    instrument_id = vapply(resolved, `[[`, character(1), "instrument_id"),
    member = vapply(resolved, function(x) x$member, logical(1)),
    reason = vapply(resolved, `[[`, character(1), "reason"),
    evidence_ids = vapply(
      resolved,
      function(x) paste(x$evidence_ids, collapse = "|"),
      character(1)
    ),
    stringsAsFactors = FALSE
  )
  list(
    members = members,
    rows = resolution_rows,
    support = lapply(resolved, `[[`, "evidence_ids"),
    applicable_headers = headers,
    applicable_rows = interval_rows
  )
}

ledgr_membership_resolve_at <- function(data,
                                        universe_id,
                                        cutoff,
                                        instruments = NULL,
                                        knowledge_cutoff = cutoff) {
  ledgr_membership_resolve_prepared(
    data = data,
    universe_id = universe_id,
    cutoff = cutoff,
    instruments = instruments,
    knowledge_cutoff = knowledge_cutoff
  )
}

# The citations of each cell, where a cell is the declarations of one clock
# group that assert one instrument: every `fact:` and `set:` reference,
# unique and in byte order. One element per citation, sorted by cell.
ledgr_membership_citations <- function(cell, set_id, fact_id) {
  if (length(cell) == 0L) return(list(cell = integer(), id = character()))
  cell <- c(cell, cell)
  id <- c(paste0("fact:", fact_id), paste0("set:", set_id))
  by <- order(cell, id, method = "radix")
  cell <- cell[by]
  id <- id[by]
  repeated <- c(FALSE, cell[-1L] == cell[-length(cell)] & id[-1L] == id[-length(id)])
  list(cell = cell[!repeated], id = id[!repeated])
}

# One text per cell, its citations joined by "|". Cells are coded 1..n. The
# loop runs once per distinct citation count, not once per cell.
ledgr_membership_citation_text <- function(citations, n) {
  size <- tabulate(citations$cell, n)
  first <- cumsum(size) - size
  text <- character(n)
  for (width in unique(size[size > 0L])) {
    of <- which(size == width)
    parts <- lapply(seq_len(width), function(k) citations$id[first[of] + k])
    text[of] <- do.call(paste, c(parts, sep = "|"))
  }
  text
}

ledgr_membership_index_set_rows <- function(rows, universe_id, set_ids) {
  scoped <- rows$universe_id == universe_id & !is.na(rows$set_id)
  rows <- rows[scoped, , drop = FALSE]
  header_index <- match(rows$set_id, set_ids)
  keep <- !is.na(header_index)
  rows <- rows[keep, , drop = FALSE]
  header_index <- header_index[keep]
  by_header <- split(
    seq_len(nrow(rows)),
    factor(header_index, levels = seq_along(set_ids)),
    drop = FALSE
  )
  list(rows = rows, by_header = unname(by_header))
}

ledgr_availability_restrictions <- function(status, lifetime, status_declared, lifetime_declared) {
  ids <- names(status)
  restricted <- stats::setNames(rep(FALSE, length(ids)), ids)
  reason <- stats::setNames(rep("", length(ids)), ids)
  reasons <- stats::setNames(rep("", length(ids)), ids)
  if (isTRUE(status_declared)) {
    map <- c(
      halted = "trading_halted",
      quotation_only = "quotation_only",
      unknown = "status_unknown",
      conflicting = "status_unknown_or_conflicting"
    )
    hit <- status %in% names(map)
    restricted[hit] <- TRUE
    reason[hit] <- unname(map[status[hit]])
    reasons[hit] <- reason[hit]
  }
  if (isTRUE(lifetime_declared)) {
    hit <- lifetime == "known_inactive"
    if (anyNA(hit) || any(hit)) {   # no inactive entry: nothing below writes
      restricted[hit] <- TRUE
      reason[hit & !nzchar(reason)] <- "lifetime_inactive"
      reasons[hit] <- ifelse(
        nzchar(reasons[hit]),
        paste(reasons[hit], "lifetime_inactive", sep = "|"),
        "lifetime_inactive"
      )
    }
  }
  list(restricted = restricted, reason = reason, reasons = reasons)
}

ledgr_availability_provider <- function(con, config, snapshot_hash) {
  if (!ledgr_availability_config_active(config)) return(NULL)
  snapshot_id <- as.character(config$data$snapshot_id)
  data <- ledgr_availability_provider_data(con, snapshot_id)
  ledgr_availability_provider_build(data, config, snapshot_hash)
}

ledgr_availability_provider_build <- function(data, config, snapshot_hash) {
  ledgr_availability_provider_build_prepared(data, config, snapshot_hash)
}

# Cut 16 decision (23): preparation refuses membership, trading-status and
# lifetime facts whose knowledge time is missing. `missing` holds the number
# of such rows per family. Decision (27) keeps this refusal; only
# knowledge = "assume_effective" fills a missing knowledge time, and never
# replaces a supplied one (decision 32).
ledgr_fact_knowledge_refuse <- function(missing) {
  missing <- missing[missing > 0]
  if (length(missing) == 0L) return(invisible(TRUE))
  rlang::abort(
    sprintf(
      paste0(
        "Availability preparation refuses facts with no knowledge time (%s). ",
        "Supply `knowledge_time`, or construct the facts with ",
        "`knowledge = \"assume_effective\"`."
      ),
      paste(sprintf("%s: %d", names(missing), as.integer(missing)), collapse = ", ")
    ),
    class = c("ledgr_fact_knowledge_missing", "ledgr_invalid_snapshot"),
    missing_knowledge = stats::setNames(as.integer(missing), names(missing))
  )
}

# The decision (23) check on a snapshot's stored facts, run on the durable
# run's connection before the run is registered. Dense snapshots hold no such
# facts; every other entry point refuses in ledgr_history_substrate() before
# its first side effect.
ledgr_availability_require_fact_knowledge <- function(con, snapshot_id) {
  tables <- c(
    membership_sets = "snapshot_membership_sets",
    membership = "snapshot_membership",
    trading_status = "snapshot_trading_status",
    lifetime = "snapshot_lifetime"
  )
  sql <- paste(
    sprintf(
      "SELECT '%s' AS family, COUNT(*) AS n FROM %s WHERE snapshot_id = ? AND knowledge_time IS NULL",
      names(tables), ledgr_relation(con, tables)
    ),
    collapse = " UNION ALL "
  )
  counts <- DBI::dbGetQuery(
    con, sql, params = as.list(rep(as.character(snapshot_id), length(tables)))
  )
  ledgr_fact_knowledge_refuse(stats::setNames(as.numeric(counts$n), counts$family))
}

# The same check on fact tables already in memory (history preparation).
ledgr_availability_data_require_fact_knowledge <- function(data) {
  frames <- list(
    membership_sets = data$membership_sets,
    membership = data$membership,
    trading_status = data$status,
    lifetime = data$lifetime
  )
  missing <- vapply(frames, function(rows) {
    if (!is.data.frame(rows) || nrow(rows) == 0L) return(0)
    as.numeric(sum(is.na(rows$knowledge_time)))
  }, numeric(1))
  ledgr_fact_knowledge_refuse(missing)
}

# The declared session calendar alone, in the shape the calendar helpers read
# (`$sessions`). Readers that only need pulses or coverage use it instead of a
# provider, so no membership, status or lifetime plan is compiled for them.
ledgr_availability_session_source <- function(con, snapshot_id) {
  list(sessions = ledgr_availability_read_table(
    con, "snapshot_sessions", as.character(snapshot_id), "session_date"
  ))
}

# The declared calendar must cover the sealed bars a run is asked to run,
# which execution entry points (run, sweep, run window, walk-forward fold)
# check before they build a calendar; readers of a stored run do not. The
# first and last sealed bar inside the requested range (one aggregate over
# the bars, ledgr_snapshot_bar_range()) must fall on the calendar's civil
# days in the venue zone: from the first session row's effective_from to the
# last row's (exclusive) effective_to. A shorter calendar would otherwise
# truncate the run silently. A range with no sealed bar is left to the pulse
# checks. The bar range is snapshot-wide, not limited to the universe.
ledgr_availability_require_coverage <- function(provider, bar_range) {
  start <- bar_range$first
  end <- bar_range$last
  if (length(start) != 1L || length(end) != 1L || is.na(start) || is.na(end)) return(invisible(TRUE))
  declared <- provider$sessions
  covered_from <- if (nrow(declared) > 0L) min(as.POSIXct(declared$effective_from, tz = "UTC")) else NA
  covered_to <- if (nrow(declared) > 0L) max(as.POSIXct(declared$effective_to, tz = "UTC")) else NA
  if (!isTRUE(start >= covered_from) || !isTRUE(end < covered_to)) {
    rlang::abort(
      sprintf(
        "The declared session calendar (%s to %s) does not cover the requested sealed bars, %s to %s.",
        if (nrow(declared) > 0L) as.character(min(declared$session_date)) else "none",
        if (nrow(declared) > 0L) as.character(max(declared$session_date)) else "none",
        ledgr_normalize_ts_utc(start),
        ledgr_normalize_ts_utc(end)
      ),
      class = c("ledgr_sessions_incomplete", "ledgr_invalid_config")
    )
  }
  invisible(TRUE)
}

ledgr_availability_calendar <- function(provider, start_ts_utc, end_ts_utc) {
  sessions <- provider$sessions
  # `ledgr_normalize_ts_utc()` emits ISO8601 with `T`/`Z`, which base `as.POSIXct`
  # cannot parse without an explicit format: it falls back to `%Y-%m-%d` and
  # silently truncates the bound to midnight, dropping the final session close.
  start <- as.POSIXct(
    ledgr_normalize_ts_utc(start_ts_utc),
    tz = "UTC",
    format = "%Y-%m-%dT%H:%M:%SZ"
  )
  end <- as.POSIXct(
    ledgr_normalize_ts_utc(end_ts_utc),
    tz = "UTC",
    format = "%Y-%m-%dT%H:%M:%SZ"
  )
  sessions <- sessions[sessions$status == "open", , drop = FALSE]
  sessions <- sessions[
    !is.na(sessions$session_close) &
      sessions$session_close >= start &
      sessions$session_close <= end,
    ,
    drop = FALSE
  ]
  sessions <- sessions[order(sessions$session_close), , drop = FALSE]
  pulses_posix <- as.POSIXct(sessions$session_close, tz = "UTC")
  if (length(pulses_posix) < 2L) {
    rlang::abort(
      paste(
        "The declared session calendar must provide at least two open-session",
        "pulses in the run window."
      ),
      class = c("ledgr_run_window_too_short", "ledgr_invalid_config")
    )
  }
  execution_opportunities_posix <- ledgr_session_execution_opportunities(sessions)
  list(
    pulses = pulses_posix,
    pulses_posix = pulses_posix,
    pulses_iso = format(pulses_posix, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    execution_opportunities_posix = execution_opportunities_posix
  )
}

# The session whose open executes a continued carry window's final decision:
# exactly one declared open session must open at that instant.
ledgr_availability_continuation <- function(sessions, final_execution_ts_utc) {
  if (is.null(final_execution_ts_utc)) return(NULL)
  instant <- ledgr_history_utc(final_execution_ts_utc)
  open <- sessions[sessions$status == "open" & !is.na(sessions$session_open), , drop = FALSE]
  hit <- which(as.numeric(as.POSIXct(open$session_open, tz = "UTC")) == as.numeric(instant))
  if (length(hit) != 1L || is.na(instant)) {
    rlang::abort(
      "A continued window's final execution must be one declared session open.",
      class = c("ledgr_session_boundary_unresolved", "ledgr_invalid_config")
    )
  }
  list(
    open = as.POSIXct(open$session_open[[hit]], tz = "UTC"),
    close = as.POSIXct(open$session_close[[hit]], tz = "UTC")
  )
}

# The run calendar of an availability config. A continued carry window adds
# one execution opportunity, the following session's open, for its final
# pulse; every other run keeps the terminal rule.
ledgr_availability_run_calendar <- function(provider,
                                            start_ts_utc,
                                            end_ts_utc,
                                            final_execution_ts_utc = NULL) {
  calendar <- ledgr_availability_calendar(provider, start_ts_utc, end_ts_utc)
  continuation <- ledgr_availability_continuation(provider$sessions, final_execution_ts_utc)
  calendar$final_execution_posix <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  if (!is.null(continuation)) {
    last <- calendar$pulses_posix[[length(calendar$pulses_posix)]]
    closes <- as.POSIXct(provider$sessions$session_close[provider$sessions$status == "open"], tz = "UTC")
    closes <- closes[!is.na(closes) & closes > last]
    if (continuation$open <= last || length(closes) == 0L ||
        as.numeric(min(closes)) != as.numeric(continuation$close)) {
      rlang::abort(
        "A continued window's final execution must be the next session's open after its last pulse.",
        class = c("ledgr_session_boundary_unresolved", "ledgr_invalid_config")
      )
    }
    calendar$execution_opportunities_posix <- c(
      as.POSIXct(calendar$execution_opportunities_posix, tz = "UTC"),
      continuation$open
    )
    calendar$final_execution_posix <- continuation$open
  }
  calendar
}
