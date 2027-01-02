ledgr_backtest_terminal_evidence <- function(bt, con = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  opened <- if (is.null(con)) ledgr_backtest_read_connection(bt) else list(
    con = con,
    close = function() invisible(FALSE)
  )
  on.exit(opened$close(), add = TRUE)
  opened$con <- ledgr_backtest_ensure_snapshot(opened$con)
  status <- DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "SELECT status FROM {run}runs WHERE run_id = ?"),
    params = list(bt$run_id)
  )
  completion <- ledgr_run_completion_read(opened$con, bt$run_id, required = FALSE)
  list(
    status = if (nrow(status) == 1L) as.character(status$status[[1L]]) else NA_character_,
    completion = completion,
    evaluation = ledgr_evaluation_completion(
      completion,
      affected_instrument_ids = ledgr_stopped_instrument_ids(
        ledgr_diagnostic_decode(opened$con, bt$run_id, outcome = "stopped")
      ),
      assumptions = if (ledgr_availability_config_active(bt$config)) {
        ledgr_assumption_flags_for_run(bt, opened$con)
      } else {
        NULL
      }
    )
  )
}

ledgr_backtest_diagnostics <- function(con, run_id) {
  ledgr_diagnostic_decode(con, run_id)
}

ledgr_backtest_diagnostics_filtered <- function(con,
                                                 run_id,
                                                 instrument_id,
                                                 ts_utc = NULL,
                                                 include_strategy_intent = FALSE) {
  ledgr_diagnostic_decode(
    con,
    run_id,
    instrument_id = instrument_id,
    explain_ts_utc = ts_utc,
    include_strategy_intent = include_strategy_intent
  )
}

ledgr_run_completion_info_empty <- function() {
  missing_time <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  list(
    completion_evidence_available = FALSE,
    completion_status = NA_character_,
    requested_start_utc = missing_time,
    requested_end_utc = missing_time,
    achieved_start_utc = missing_time,
    achieved_end_utc = missing_time,
    stop_reason = NA_character_,
    last_fully_valued_ts_utc = missing_time,
    last_executed_ts_utc = missing_time,
    complete_performance = NA,
    affected_instrument_ids = NA_character_
  )
}

ledgr_run_completion_info <- function(con, run_id,
                                      completion = ledgr_run_completion_read(con, run_id, required = FALSE)) {
  if (is.null(completion) || nrow(completion) == 0L) {
    return(ledgr_run_completion_info_empty())
  }
  affected_ids <- ledgr_diagnostic_stopped_ids(con, run_id)[[run_id]] %||% character()
  ledgr_run_completion_info_from_rows(completion, affected_ids)
}

ledgr_run_completion_info_from_rows <- function(completion, affected_ids = character()) {
  time_value <- function(name) {
    as.POSIXct(completion[[name]][[1L]], tz = "UTC")
  }
  list(
    completion_evidence_available = TRUE,
    completion_status = as.character(completion$intended_terminal_status[[1L]]),
    requested_start_utc = time_value("intended_start_utc"),
    requested_end_utc = time_value("intended_end_utc"),
    achieved_start_utc = time_value("achieved_start_utc"),
    achieved_end_utc = time_value("achieved_end_utc"),
    stop_reason = as.character(completion$stop_reason[[1L]]),
    last_fully_valued_ts_utc = time_value("last_fully_valued_ts_utc"),
    last_executed_ts_utc = time_value("last_executed_ts_utc"),
    complete_performance = isTRUE(completion$complete_performance[[1L]]),
    affected_instrument_ids = affected_ids
  )
}

ledgr_run_completion_info_many <- function(con, run_ids) {
  run_ids <- as.character(run_ids)
  out <- stats::setNames(
    lapply(run_ids, function(run_id) ledgr_run_completion_info_empty()),
    run_ids
  )
  if (length(run_ids) == 0L) {
    return(out)
  }
  quoted_ids <- paste(DBI::dbQuoteString(con, unique(run_ids)), collapse = ", ")
  completion <- DBI::dbGetQuery(
    con,
    sprintf(
      ledgr_sql(con, "SELECT * FROM {run}run_completion WHERE run_id IN (%s) ORDER BY run_id", format = TRUE),
      quoted_ids
    )
  )
  if (anyDuplicated(completion$run_id)) {
    id <- completion$run_id[anyDuplicated(completion$run_id)]
    ledgr_run_terminal_evidence_abort(sprintf("Run '%s' has ambiguous completion evidence.", id))
  }
  if (!nrow(completion)) return(out)
  stopped <- ledgr_diagnostic_stopped_ids(con, completion$run_id)
  for (i in seq_len(nrow(completion))) {
    id <- completion$run_id[[i]]
    out[[id]] <- ledgr_run_completion_info_from_rows(
      completion[i, , drop = FALSE], stopped[[id]] %||% character()
    )
  }
  out
}

#' A run's completion evidence
#'
#' The `ledgr_run_completion` value that `summary(bt, what = "completion")`
#' returns and `summary(bt)$completion` holds: the persisted answer to whether
#' a run covered its requested window, including the valued window, stop
#' reason, and affected exposure recorded at an incomplete boundary. Reading it
#' performs no new completion judgement.
#'
#' @section Fields:
#' The value includes the run's `run_id`.
#' When the run has no completion row, `completion_evidence_available` is
#' `FALSE`, `completion_status` is the run's persisted status (as
#' [ledgr_run_info()] reports it) and every evidence field carries a typed
#' missing value.
#'
#' `insufficient_cash_count` is the integer number of execution no-fills
#' whose primary `reason_code` is `insufficient_cash`. Each rejected fill
#' counts once, including repeated attempts for one instrument. A halt
#' already prevents execution, so `trading_halted|insufficient_cash` in
#' `reasons` contributes zero. The count is `0L` with no matches and
#' `NA_integer_` without completion evidence. A run can finish with
#' status `DONE` even when some purchases were refused.
#'
#' `first_insufficient_cash_instrument_id` and
#' `first_insufficient_cash_decision_ts_utc` name the first counted refusal,
#' by decision time and then diagnostic sequence, from the same rows. They
#' are `NA_character_` and a missing UTC time when the count is `0L` or
#' unavailable. The print offers `ledgr_run_explain()` with both keys and
#' returns `x` invisibly. With completion evidence, the print shows requested
#' and valued periods, the last execution or `none recorded`, and any stop in
#' plain language with its reason code. Zero cash refusals
#' are silent. A missing count prints `Cash refusal count unavailable.`
#' @seealso [summary.ledgr_backtest()]
#' @name ledgr_run_completion
NULL

# The completion producer behind summary(bt, what = "completion").
ledgr_backtest_completion <- function(bt) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  release_validation <- ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_validation(), add = TRUE)
  opened <- ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  ledgr_completion_details(opened$con, bt$run_id)
}

# Only the three single-run displays need cash refusals. Keep this read
# separate from the completion fields shared with metrics and run info.
ledgr_completion_details <- function(con, run_id) {
  completion <- ledgr_run_completion_read(con, run_id, required = FALSE)
  if (!is.null(completion)) con <- ledgr_backtest_ensure_snapshot(con)
  info <- ledgr_run_completion_info(con, run_id, completion)
  missing_time <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  first_id <- NA_character_
  first_ts <- missing_time
  if (is.null(completion) || nrow(completion) == 0L) {
    # Without completion evidence the status is the run's persisted status,
    # carried on the read connection from the run row it already loaded.
    run_status <- attr(con, "ledgr_run_status", exact = TRUE)
    if (length(run_status) == 1L && is.character(run_status)) info$completion_status <- run_status
    info$affected_exposure <- NA_real_
    info$affected_exposure_ts_utc <- missing_time
    info$affected_exposure_basis <- NA_character_
    info$insufficient_cash_count <- NA_integer_
  } else {
    info$affected_exposure <- as.numeric(completion$affected_exposure[[1L]])
    info$affected_exposure_ts_utc <- as.POSIXct(
      completion$affected_exposure_ts_utc[[1L]],
      tz = "UTC"
    )
    info$affected_exposure_basis <- as.character(
      completion$affected_exposure_basis[[1L]]
    )
    refused <- ledgr_diagnostic_decode(
      con, run_id, stage = "execution", outcome = "no_fill", reason_code = "insufficient_cash"
    )
    info$insufficient_cash_count <- nrow(refused)
    # The point hint names the first counted row, by decision time and then
    # diagnostic sequence, from the rows already decoded for the count.
    if (nrow(refused) > 0L) {
      decided <- as.numeric(as.POSIXct(refused$decision_ts_utc, tz = "UTC"))
      first <- order(decided, refused$diagnostic_seq, method = "radix")[[1L]]
      first_id <- as.character(refused$instrument_id[[first]])
      first_ts <- as.POSIXct(decided[[first]], origin = "1970-01-01", tz = "UTC")
    }
  }
  info$first_insufficient_cash_instrument_id <- first_id
  info$first_insufficient_cash_decision_ts_utc <- first_ts
  structure(c(list(run_id = run_id), info), class = c("ledgr_run_completion", "list"))
}

# The executable point hint for the first counted cash refusal: an
# explanation call keyed by its instrument and decision time, or NULL.
ledgr_cash_refusal_hint <- function(completion, width) {
  id <- completion$first_insufficient_cash_instrument_id
  at <- completion$first_insufficient_cash_decision_ts_utc
  if (!isTRUE(completion$insufficient_cash_count > 0L) || length(id) != 1L || is.na(id) ||
      length(at) != 1L || is.na(at)) {
    return(NULL)
  }
  first <- "  ledgr_run_explain(bt,"
  instrument <- paste0(encodeString(id, quote = "\""), ",")
  time <- sprintf('"%s")', ledgr_display_time(at))
  line <- paste(first, instrument, time)
  if (ledgr_text_width(line) <= width) return(c("", "First cash refusal:", line))
  with_instrument <- paste(first, instrument)
  if (ledgr_text_width(with_instrument) <= width) {
    return(c("", "First cash refusal:", with_instrument, paste0("    ", time)))
  }
  c("", "First cash refusal:", first, paste0("    ", instrument), paste0("    ", time))
}

ledgr_cash_refusal_line <- function(completion) {
  count <- completion$insufficient_cash_count
  if (isTRUE(count == 0L)) return(NULL)
  if (is.na(count)) return("Cash refusal count unavailable.")
  paste0(ledgr_display_quantity(count), " cash refusal",
    if (count == 1L) "" else "s", " (insufficient_cash)")
}

ledgr_cash_refusal_routes <- function(completion, width) {
  if (!isTRUE(completion$insufficient_cash_count > 0L)) return(NULL)
  c(ledgr_cash_refusal_hint(completion, width), 'See ledgr_results(bt, "diagnostics").')
}

ledgr_result_id_labels <- function(ids) {
  quoted <- grepl('[,"\\\\]|[[:cntrl:]]|^ | $', ids)
  ids[quoted] <- encodeString(ids[quoted], quote = '"')
  ids
}

ledgr_focused_affected_ids <- function(ids, width) {
  label <- "Affected IDs"
  ids <- ids[!is.na(ids) & nzchar(ids)]
  ids <- if (length(ids)) ledgr_result_id_labels(ids) else "none recorded"
  tokens <- paste0(ids, c(rep(",", length(ids) - 1L), ""))
  sizes <- ledgr_text_width(tokens)
  if (nchar(label) + sum(sizes + 1L) <= width) {
    return(ledgr_display_entry(label, paste(tokens, collapse = " "), width,
                               label_width = 18L, indent = "", wrap = FALSE))
  }

  room <- width - 2L
  # Reserve slots once. Each pass splits one prefix from every remaining long ID.
  slots <- ifelse(sizes > room, ceiling(sizes / (room - 1L)), 1L)
  ends <- cumsum(slots)
  starts <- ends - slots + 1L
  pieces <- character(sum(slots))
  pieces[starts] <- tokens
  long <- starts[sizes > room]
  while (length(long)) {
    prefix <- strtrim(pieces[long], room)
    next_slot <- long + 1L
    pieces[next_slot] <- substring(pieces[long], nchar(prefix) + 1L)
    pieces[long] <- prefix
    long <- next_slot[ledgr_text_width(pieces[next_slot]) > room]
  }
  used <- nzchar(pieces)
  continuation <- rep(TRUE, length(pieces))
  continuation[starts] <- FALSE
  pieces <- pieces[used]

  # Batch adjacent pieces in fixed-width buckets. A piece crossing a bucket
  # boundary takes its own line, so every line fits without padding the IDs.
  sizes <- ledgr_text_width(pieces) + 1L
  ends <- cumsum(sizes)
  bucket <- (ends - sizes) %/% (room + 1L)
  crosses <- bucket != (ends - 1L) %/% (room + 1L)
  last <- length(pieces)
  breaks <- diff(bucket) != 0L | crosses[-1L] | crosses[-last] | continuation[used][-1L]
  gaps <- c(ifelse(breaks, "\n  ", " "), "")
  lines <- paste0("  ", paste0(pieces, gaps, collapse = ""))
  c(label, strsplit(lines, "\n", fixed = TRUE)[[1L]])
}

#' @rdname ledgr_run_completion
#' @param x A `ledgr_run_completion` object.
#' @param ... Unused.
#' @export
print.ledgr_run_completion <- function(x, ...) {
  if (!inherits(x, "ledgr_run_completion")) {
    rlang::abort("`x` must be a ledgr_run_completion object.", class = "ledgr_invalid_args")
  }
  width <- ledgr_display_width()
  status <- ledgr_backtest_status_label(x)
  cat(ledgr_backtest_overview_header(x$run_id, x, width), sep = "\n")
  if (!isTRUE(x$completion_evidence_available)) {
    cat(c(ledgr_result_window(x, NULL, NULL, width), ledgr_cash_refusal_line(x)), sep = "\n")
    return(invisible(x))
  }

  instants <- c(x$requested_start_utc, x$requested_end_utc, x$achieved_start_utc,
                x$achieved_end_utc, x$last_executed_ts_utc)
  labels <- ledgr_display_time(instants)
  labels[is.na(instants)] <- "unknown"
  date_width <- max(7L, ledgr_text_width(labels[1:4]))
  if (11L + 2L * date_width <= width) {
    gap <- if (15L + 2L * date_width <= width) "   " else " "
    windows <- paste(ledgr_pad_text(c("UTC", "Requested", "Valued"), 9L),
      ledgr_pad_text(c("From", labels[1L], labels[3L]), date_width),
      c("Through", labels[2L], labels[4L]), sep = gap)
  } else if (9L + 2L * date_width <= width) {
    windows <- paste(ledgr_pad_text(c("UTC", "From", "Through"), 7L),
      ledgr_pad_text(c("Requested", labels[1L], labels[2L]), date_width),
      if (!anyNA(instants[3:4])) c("Valued", labels[3L], labels[4L]) else c("", "", ""), sep = " ")
    windows <- trimws(windows, which = "right")
  } else {
    windows <- c("UTC", ledgr_display_entry("Requested From:", labels[1L], width, indent = ""),
      ledgr_display_entry("Requested Through:", labels[2L], width, indent = ""),
      if (!anyNA(instants[3:4])) c(ledgr_display_entry("Valued From:", labels[3L], width, indent = ""),
        ledgr_display_entry("Valued Through:", labels[4L], width, indent = "")))
  }
  valued <- !anyNA(instants[3:4])
  if (!valued) windows <- c(windows[!grepl("^Valued ", windows)], "No portfolio valuation was possible.")
  entry <- function(label, value, indent = "") {
    ledgr_display_entry(label, value, width, label_width = 18L, indent = indent)
  }
  execution <- if (is.na(x$last_executed_ts_utc)) "none recorded" else labels[5L]
  cat(c("", windows, "", entry("Last Execution", execution)), sep = "\n")
  if (!identical(status, "DONE")) {
    stop <- ledgr_result_stop(x)
    reason_prefix <- paste0("  ", ledgr_pad_text("Reason", 18L), " ")
    at <- x$affected_exposure_ts_utc
    basis <- x$affected_exposure_basis
    cat(c("", stop$heading %||% "Run stopped",
      entry("Time", if (is.na(at)) "not recorded" else paste(ledgr_display_time(at), "UTC"), "  "),
      ledgr_wrap_text(stop$sentence %||% "not recorded", prefix = reason_prefix,
        indent = strrep(" ", nchar(reason_prefix)), width = width),
      entry("Reason Code", if (is.null(stop)) "not recorded" else x$stop_reason, "  "),
      paste0("  ", ledgr_focused_affected_ids(x$affected_instrument_ids, width - 2L)),
      entry("Affected Exposure", if (is.finite(x$affected_exposure)) {
        paste0("$", formatC(x$affected_exposure, format = "f", digits = 2L, big.mark = ",", decimal.mark = "."))
      } else {
        if (is.na(basis)) "N/A" else "unknown"
      }, "  "),
      entry("Exposure Basis", if (is.na(basis)) "N/A" else "Last accepted close (gross)", "  "),
      if (ledgr_summary_prefix_only(x)) c("", ledgr_wrap_text(
        "Annualized return, volatility and Sharpe ratio withheld.", indent = "  ", width = width))
    ), sep = "\n")
  }
  cash <- ledgr_cash_refusal_line(x)
  if (length(cash)) cat(c("", cash), sep = "\n")
  cat(c(ledgr_cash_refusal_hint(x, width), "",
    ledgr_wrap_text('See ledgr_results(bt, "diagnostics") for details.', indent = "  ", width = width)), sep = "\n")
  invisible(x)
}

ledgr_completion_time_label <- function(x) {
  if (length(x) != 1L || is.na(x)) return("unknown")
  format(as.POSIXct(x, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
}

# `stop_reason = FALSE` leaves the stop reason to a status line the caller
# already printed, so the print states it once.
ledgr_print_completion_info <- function(info, trailing_blank = TRUE, stop_reason = TRUE) {
  if (!isTRUE(info$completion_evidence_available)) return(invisible(FALSE))
  requested <- paste(
    ledgr_completion_time_label(info$requested_start_utc),
    ledgr_completion_time_label(info$requested_end_utc),
    sep = " to "
  )
  achieved <- paste(
    ledgr_completion_time_label(info$achieved_start_utc),
    ledgr_completion_time_label(info$achieved_end_utc),
    sep = " to "
  )
  show_stop <- isTRUE(stop_reason)
  stop_reason <- info$stop_reason
  if (length(stop_reason) != 1L || is.na(stop_reason) || !nzchar(stop_reason)) {
    stop_reason <- "none"
  }
  affected <- info$affected_instrument_ids
  affected <- affected[!is.na(affected) & nzchar(affected)]
  affected <- if (length(affected) == 0L) "none recorded" else paste(affected, collapse = ", ")
  performance <- if (isTRUE(info$complete_performance)) "complete" else "incomplete"

  cat("Completion Evidence:\n")
  cat("  Status:           ", info$completion_status, "\n", sep = "")
  cat("  Requested Window: ", requested, "\n", sep = "")
  cat("  Achieved Window:  ", achieved, "\n", sep = "")
  if (show_stop) cat("  Stop Reason:      ", stop_reason, "\n", sep = "")
  cat(
    "  Last Fully Valued: ",
    ledgr_completion_time_label(info$last_fully_valued_ts_utc),
    "\n",
    sep = ""
  )
  cat(
    "  Last Executed:    ",
    ledgr_completion_time_label(info$last_executed_ts_utc),
    "\n",
    sep = ""
  )
  cat("  Performance:       ", performance, "\n", sep = "")
  ending <- if (isTRUE(trailing_blank)) "\n\n" else "\n"
  cat("  Affected IDs:      ", affected, ending, sep = "")
  invisible(TRUE)
}

ledgr_availability_result_empty <- function() {
  tibble::tibble(
    ts_utc = as.POSIXct(character(), tz = "UTC"),
    instrument_id = character(),
    member = logical(),
    held = logical(),
    target_restricted = logical(),
    admissible = logical(),
    target_restriction_reason = character(),
    target_restriction_reasons = character(),
    priced = logical(),
    mark_source = character(),
    mark_age = integer(),
    status = character()
  )
}

ledgr_availability_feature_identity <- function(config) {
  if (is.null(config$features)) return(NULL)
  defs <- config$features$defs
  if (is.null(defs) || !is.list(defs) || length(defs) == 0L) {
    return(list(feature_set_hash = ledgr_feature_set_hash(character()), feature_fingerprints = character()))
  }
  fingerprints <- vapply(defs, function(def) {
    value <- def$fingerprint
    if (is.null(value)) value <- ledgr_feature_def_fingerprint(def)
    as.character(value)
  }, character(1))
  list(
    feature_set_hash = ledgr_feature_set_hash(fingerprints),
    feature_fingerprints = sort(
      unique(unname(fingerprints)),
      method = "radix"
    )
  )
}

# Each instrument's position at each requested time, from one ledger read and
# one replay: the position after its last event at or before that time. Event
# timestamps never decrease in event order, so the events at or before a time
# are a prefix of the ledger and the replay's sequential `position_after`
# values are exactly what replaying that prefix produces (the per-time reader
# above). ledgr_accounting_positions_at_pulses() uses the same replayed
# position_after vector for an instrument-by-pulse matrix. One findInterval()
# over sorted (instrument, event position) keys
# resolves every instrument and time pair. The preparer refuses a decreasing
# event timestamp, so no per-time fallback exists.
#
# `anchors = TRUE` is the explanation's read (the diagnostic-records
# amendment, Section 2.5): the same lookup over the run's stored position
# anchors, one per position boundary, in place of the replay. It is used only
# where each anchor is exactly what the replay gives at its boundary's last
# event: a P1 or P4 anchor is the book net the kernel left there, and an
# opening anchor is the configured position, which equals the replay only
# when the instrument has one opening posting of exactly that quantity. A run
# with any other opening (a carried window's lots) keeps the replay. Every
# event of a boundary carries one timestamp, so a time takes each boundary
# whole. The caller has validated the run's diagnostic evidence, anchors
# included, before this read.
ledgr_availability_positions_timeline <- function(con, run_id, times, anchors = FALSE) {
  n_times <- length(times)
  if (isTRUE(anchors)) {
    unproved <- DBI::dbGetQuery(
      con,
      paste(
        "SELECT COUNT(*) AS n FROM (SELECT a.instrument_id, a.net, COUNT(*) AS postings,",
        ledgr_sql(con, "MIN(e.position_delta) AS delta FROM {run}run_diagnostic_anchors a JOIN {run}ledger_events e"),
        "ON e.run_id = a.run_id AND e.instrument_id = a.instrument_id AND e.source = 'opening_position'",
        "WHERE a.run_id = ? AND a.phase = 0 GROUP BY a.instrument_id, a.net) o",
        "WHERE postings <> 1 OR delta IS DISTINCT FROM net"
      ),
      params = list(run_id)
    )$n[[1L]]
    if (unproved == 0) {
      rows <- DBI::dbGetQuery(
        con,
        paste(
          ledgr_sql(con, "SELECT a.instrument_id, a.net, e.ts_utc FROM {run}run_diagnostic_anchors a JOIN {run}ledger_events e"),
          "ON e.run_id = a.run_id AND e.event_seq = a.event_seq WHERE a.run_id = ? ORDER BY a.event_seq"
        ),
        params = list(run_id)
      )
      if (nrow(rows) == 0L) {
        return(list(ids = character(), position = matrix(0, 0L, n_times)))
      }
      ids <- unique(as.character(rows$instrument_id))
      return(ledgr_availability_positions_lookup(
        ids, match(as.character(rows$instrument_id), ids),
        as.numeric(as.POSIXct(rows$ts_utc, tz = "UTC")), as.numeric(rows$net), times
      ))
    }
  }
  events <- DBI::dbGetQuery(
    con,
    paste(
      paste(
        ledgr_sql(con, "SELECT * FROM {run}ledger_events")
      ),
      "WHERE run_id = ? ORDER BY event_seq"
    ),
    params = list(run_id)
  )
  if (nrow(events) == 0L) {
    return(list(ids = character(), position = matrix(0, 0L, n_times)))
  }
  prepared <- ledgr_prepare_accounting_events(events)
  replay <- ledgr_replay_accounting_events(prepared)
  ledgr_availability_positions_lookup(
    prepared$instrument_ids, prepared$instrument_index,
    as.numeric(prepared$ts_utc), replay$position_after, times
  )
}

# The position of each of `ids` at each of `times`: `after` of its last row
# at or before that time. The rows are in event order with nondecreasing
# times `event_num`; `inst` is each row's index into `ids` (NA for none).
ledgr_availability_positions_lookup <- function(ids, inst, event_num, after, times) {
  n_times <- length(times)
  has <- !is.na(inst)
  big <- length(event_num) + 1
  key <- as.numeric(inst[has]) * big + which(has)
  ord <- order(key)
  key <- key[ord]
  key_inst <- inst[has][ord]
  after <- after[has][ord]
  prefix <- findInterval(as.numeric(as.POSIXct(times, tz = "UTC")), event_num)
  q_inst <- rep(seq_along(ids), times = n_times)
  hit <- findInterval(q_inst * big + rep(prefix, each = length(ids)), key)
  found <- hit > 0L
  found[found] <- key_inst[hit[found]] == q_inst[found]
  position <- numeric(length(q_inst))
  position[found] <- after[hit[found]]
  list(ids = ids, position = matrix(position, nrow = length(ids), ncol = n_times, dimnames = list(ids, NULL)))
}

ledgr_availability_marks_rows <- function(con,
                                          snapshot_id,
                                          instrument_ids,
                                          cutoff) {
  instrument_ids <- unique(as.character(instrument_ids))
  if (length(instrument_ids) == 0L) {
    return(data.frame(
      instrument_id = character(),
      ts_utc = as.POSIXct(character(), tz = "UTC"),
      close = numeric(),
      stringsAsFactors = FALSE
    ))
  }
  placeholders <- paste(rep("?", length(instrument_ids)), collapse = ", ")
  DBI::dbGetQuery(
    con,
    paste0(
      ledgr_sql(con, "SELECT instrument_id, ts_utc, close FROM {source}snapshot_bars "),
      "WHERE snapshot_id = ? AND instrument_id IN (", placeholders, ") ",
      "AND ts_utc <= ? ORDER BY instrument_id, ts_utc"
    ),
    params = c(
      list(snapshot_id),
      as.list(instrument_ids),
      list(as.POSIXct(cutoff, tz = "UTC"))
    )
  )
}

ledgr_availability_marks_state <- function(con,
                                           snapshot_id,
                                           instrument_ids,
                                           calendar,
                                           final_pulse_idx,
                                           max_sessions,
                                           exhausted = "refuse") {
  instrument_ids <- ledgr_availability_stable_ids(instrument_ids)
  pulses <- as.POSIXct(calendar$pulses_posix, tz = "UTC")
  final_pulse_idx <- as.integer(final_pulse_idx)
  if (length(final_pulse_idx) != 1L || is.na(final_pulse_idx) ||
      final_pulse_idx < 1L || final_pulse_idx > length(pulses)) {
    rlang::abort(
      "Availability result marks require a final pulse inside the sealed calendar.",
      class = "ledgr_invalid_run"
    )
  }
  pulses <- pulses[seq_len(final_pulse_idx)]
  rows <- ledgr_availability_marks_rows(
    con,
    snapshot_id,
    instrument_ids,
    pulses[[final_pulse_idx]]
  )
  close <- matrix(
    NA_real_,
    nrow = length(instrument_ids),
    ncol = final_pulse_idx,
    dimnames = list(instrument_ids, NULL)
  )
  if (nrow(rows) > 0L) {
    row_index <- match(as.character(rows$instrument_id), instrument_ids)
    column_index <- match(
      as.numeric(as.POSIXct(rows$ts_utc, tz = "UTC")),
      as.numeric(pulses)
    )
    keep <- !is.na(row_index) & !is.na(column_index)
    close[cbind(row_index[keep], column_index[keep])] <- as.numeric(rows$close[keep])
  }
  ledgr_availability_valuation_state(
    bars_mat = list(close = close),
    instrument_ids = instrument_ids,
    pulses_posix = pulses,
    max_sessions = as.integer(max_sessions),
    exhausted = exhausted
  )
}

# The committed decision headers of a run against the times of an R
# availability view: each time's header row (missing where the pulse has
# none), its cells and its member digest. Read-only; the caller's
# transaction stays the caller's. `decided` marks the times at which the
# trace just decoded holds an instrument decision: such a pulse had a header
# in that read, so one missing here is a missing operand and refuses.
ledgr_availability_headers <- function(con, run_id, times, decided) {
  headers <- ledgr_diagnostic_db_get_query(con, paste0(
    ledgr_sql(con, "SELECT ts_utc, cells, member_digest FROM {run}run_diagnostic_pulses WHERE run_id = "),
    ledgr_diagnostic_key(con, run_id)
  ))
  at <- match(as.numeric(times), as.numeric(headers$ts_utc))
  lost <- which(is.na(at) & decided)
  if (length(lost) > 0L) ledgr_diagnostic_require_axis(times[[lost[[1L]]]], run_id)
  list(at = at, cells = headers$cells, digest = headers$member_digest)
}

# A decision view's member and held flags as the projection publishes them:
# read by instrument ID on the unfiltered axis, with the held flags the
# decision-time positions give. `sound` is FALSE when a flag is missing or
# ambiguous for an axis ID, or a held flag is not its position's. The names
# of one pulse are nearly always those of the pulse before: `last` carries
# them with the indexes they give, worked out once per run of identical names.
ledgr_availability_view_flags <- function(view, positions, last) {
  axis <- as.character(view$axis)
  ids <- list(axis, names(view$member), names(view$held), names(positions))
  if (!identical(ids, last$ids)) {
    last$ids <- ids
    last$member_at <- match(axis, ids[[2L]])
    last$held_at <- match(axis, ids[[3L]])
    last$position_at <- match(axis, ids[[4L]])
    last$unambiguous <- anyDuplicated(ids[[2L]]) == 0L && anyDuplicated(ids[[3L]]) == 0L
  }
  member <- unname(view$member)[last$member_at]
  held <- unname(view$held)[last$held_at]
  quantity <- as.numeric(positions)[last$position_at]
  sound <- last$unambiguous && !anyNA(member) && !anyNA(held) &&
    identical(held, !is.na(quantity) & quantity != 0)
  list(axis = axis, member = member, held = held, sound = sound)
}

# One pulse's projected decision axis against its committed header, on the
# very axis and flags the view publishes: the flags are sound, the members
# come first and have the header's digest; what follows is held, and the
# whole axis is unique, in byte order after the members, and fills the
# header's cells. `last` carries the previous axis with its member count,
# whether it is unique and ordered, and the previous member list with its
# digest: a consecutive run of identical lists is digested once, and a run of
# identical axes is examined once.
ledgr_availability_require_view <- function(flags, cells, digest, last, run_id, ts_utc) {
  if (!flags$sound) ledgr_diagnostic_require_axis(ts_utc, run_id)
  axis <- flags$axis
  n <- sum(flags$member)
  if (!identical(n, last$n) || !identical(axis, last$axis)) {
    last$n <- n
    last$axis <- axis
    last$after <- seq_along(axis) > n
    last$shaped <- anyDuplicated(axis) == 0L &&
      identical(axis[last$after], sort(axis[last$after], method = "radix"))
    members <- axis[!last$after]
    if (!identical(members, last$members)) {
      last$members <- members
      last$digest <- ledgr_member_digest(members)
    }
  }
  after <- last$after
  proved <- last$shaped && all(flags$member[!after]) && identical(last$digest, digest) &&
    length(axis) == cells && all(flags$held[after])
  if (!proved) ledgr_diagnostic_require_axis(ts_utc, run_id)
  invisible(TRUE)
}

ledgr_backtest_availability_declared <- function(bt,
                                                 con,
                                                 diagnostics = NULL,
                                                 instrument_ids = NULL,
                                                 anchors = FALSE) {
  if (is.null(diagnostics)) {
    diagnostics <- ledgr_backtest_diagnostics(con, bt$run_id)
  }
  if (nrow(diagnostics) == 0L) return(ledgr_availability_result_empty())

  snapshot_id <- as.character(bt$config$data$snapshot_id)
  provider <- ledgr_availability_provider(con, bt$config, bt$config$data$snapshot_hash)
  calendar <- ledgr_availability_calendar(
    provider,
    bt$config$backtest$start_ts_utc,
    bt$config$backtest$end_ts_utc
  )
  pulses <- as.POSIXct(calendar$pulses_posix, tz = "UTC")

  times <- sort(unique(as.POSIXct(diagnostics$ts_utc, tz = "UTC")))
  pulse_idx <- match(as.numeric(times), as.numeric(pulses))
  if (anyNA(pulse_idx)) {
    rlang::abort(
      "Recorded diagnostics contain a timestamp outside the sealed session calendar.",
      class = "ledgr_invalid_run"
    )
  }
  timeline <- ledgr_availability_positions_timeline(con, bt$run_id, times, anchors = anchors)
  positions_at <- function(i) {
    timeline$position[, i]
  }
  # A full trace names its instrument-decision pulses; an explanation's times
  # are all such pulses. Each of them had a header when the trace was decoded.
  decided <- if (all(c("stage", "instrument_id") %in% names(diagnostics))) {
    as.numeric(times) %in% as.numeric(diagnostics$ts_utc[diagnostics$stage == "decision" & nzchar(diagnostics$instrument_id)])
  } else {
    rep(TRUE, length(times))
  }
  headers <- ledgr_availability_headers(con, bt$run_id, times, decided)
  last <- new.env(parent = emptyenv())
  # The decision view and the valuation state are sequential per pulse, as in
  # the fold; everything else is read once. At a committed header the view is
  # proved on the axis and flags it goes on to publish, before any filter.
  views <- lapply(seq_along(times), function(i) {
    positions <- positions_at(i)
    view <- provider$decision_view(times[[i]], positions)
    flags <- ledgr_availability_view_flags(view, positions, last)
    h <- headers$at[[i]]
    if (!is.na(h)) {
      ledgr_availability_require_view(flags, headers$cells[[h]], headers$digest[[h]], last, bt$run_id, times[[i]])
    }
    list(view = view, flags = flags)
  })
  # The checked flags are the published ones: every later step reads them.
  flags <- lapply(views, `[[`, "flags")
  views <- lapply(views, `[[`, "view")
  axes <- lapply(flags, function(f) {
    if (is.null(instrument_ids)) return(f$axis)
    f$axis[!is.na(match(f$axis, instrument_ids))]
  })
  # Mark history starts at the data start, as in the fold: the marks state
  # runs on the session calendar from the snapshot's first bar.
  history_calendar <- ledgr_availability_calendar(
    provider,
    ledgr_run_snapshot_history_start(con, snapshot_id),
    bt$config$backtest$end_ts_utc
  )
  history_idx <- match(as.numeric(times), as.numeric(history_calendar$pulses_posix))
  valuation_state <- ledgr_availability_marks_state(
    con,
    snapshot_id,
    unlist(axes, use.names = FALSE),
    history_calendar,
    max(history_idx),
    provider$valuation_policy$max_sessions,
    ledgr_availability_exhausted_choice(provider$valuation_policy)
  )
  parts <- lapply(seq_along(times), function(i) {
    ids <- axes[[i]]
    view <- views[[i]]
    at <- match(ids, flags[[i]]$axis)
    held <- flags[[i]]$held[at]
    valuation <- valuation_state$advance(history_idx[[i]], ids, held = held)
    view <- ledgr_availability_restrict_frozen(view, valuation)
    list(
      member = flags[[i]]$member[at],
      held = held,
      target_restricted = as.logical(view$target_restricted[ids]),
      target_restriction_reason = as.character(view$target_restriction_reason[ids]),
      target_restriction_reasons = as.character(view$target_restriction_reasons[ids]),
      priced = as.logical(valuation$priced[ids]),
      mark_source = as.character(valuation$source[ids]),
      mark_age = as.integer(valuation$age[ids]),
      status = as.character(view$status[ids])
    )
  })
  column <- function(name) unlist(lapply(parts, `[[`, name), use.names = FALSE)
  member <- column("member")
  target_restricted <- column("target_restricted")
  tibble::as_tibble(data.frame(
    ts_utc = .POSIXct(rep(as.numeric(times), lengths(axes)), tz = "UTC"),
    instrument_id = unlist(axes, use.names = FALSE),
    member = member,
    held = column("held"),
    target_restricted = target_restricted,
    admissible = member & !target_restricted,
    target_restriction_reason = column("target_restriction_reason"),
    target_restriction_reasons = column("target_restriction_reasons"),
    priced = column("priced"),
    mark_source = column("mark_source"),
    mark_age = column("mark_age"),
    status = column("status"),
    stringsAsFactors = FALSE
  ))
}

ledgr_backtest_availability_bar_native <- function(bt,
                                                   con,
                                                   instrument_ids = NULL,
                                                   times = NULL,
                                                   anchors = FALSE) {
  # One configured vector: proved below, and filtered here for the projection.
  axis <- as.character(bt$config$universe$instrument_ids)
  ids <- if (is.null(instrument_ids)) axis else axis[!is.na(match(axis, instrument_ids))]
  explained <- !is.null(times)
  if (is.null(times)) {
    equity <- ledgr_compute_equity_curve_impl(bt, con = con)
    if (nrow(equity) == 0L) return(ledgr_availability_result_empty())
    times <- as.POSIXct(equity$ts_utc, tz = "UTC")
  } else {
    times <- as.POSIXct(times, tz = "UTC")
  }
  # The projected axis is the configured vector, every instrument a member,
  # before any instrument filter: at each committed header in scope it has the
  # header's digest and fills its cells. Times given by an explanation are
  # decision pulses, so each has a header.
  headers <- ledgr_availability_headers(con, bt$run_id, times, rep(explained, length(times)))
  at <- headers$at
  wrong <- which(!is.na(at))
  if (length(wrong) > 0L) {
    wrong <- wrong[headers$digest[at[wrong]] != ledgr_member_digest(axis) | headers$cells[at[wrong]] != length(axis)]
    if (length(wrong) > 0L) ledgr_diagnostic_require_axis(times[[wrong[[1L]]]], bt$run_id)
  }
  if (length(ids) == 0L || length(times) == 0L) {
    return(ledgr_availability_result_empty())
  }
  timeline <- ledgr_availability_positions_timeline(con, bt$run_id, times, anchors = anchors)
  quantity <- matrix(0, nrow = length(ids), ncol = length(times))
  row <- match(ids, timeline$ids)
  quantity[!is.na(row), ] <- timeline$position[row[!is.na(row)], , drop = FALSE]
  n <- length(ids) * length(times)
  tibble::as_tibble(data.frame(
    ts_utc = .POSIXct(rep(as.numeric(times), each = length(ids)), tz = "UTC"),
    instrument_id = rep(ids, times = length(times)),
    member = rep(TRUE, n),
    held = as.vector(quantity != 0),
    target_restricted = rep(FALSE, n),
    admissible = rep(TRUE, n),
    target_restriction_reason = rep("", n),
    target_restriction_reasons = rep("", n),
    priced = rep(TRUE, n),
    mark_source = rep("current_close", n),
    mark_age = rep(0L, n),
    status = rep("active", n),
    stringsAsFactors = FALSE
  ))
}

ledgr_backtest_availability <- function(bt, con) {
  declared <- identical(ledgr_execution_clock_kind_from_config(bt$config), "declared_sessions")
  if (declared) con <- ledgr_backtest_ensure_snapshot(con)
  # Only the declared view decodes the trace, so only it validates first.
  ledgr_diagnostic_consistent_read(con, bt$run_id, validate = declared, function() {
    if (declared) ledgr_backtest_availability_declared(bt, con) else ledgr_backtest_availability_bar_native(bt, con)
  })
}

# The explanation's availability rows. Its position lookup reads the run's
# stored anchors where they are exact (ledgr_availability_positions_timeline);
# the standalone availability result above keeps the ledger replay.
ledgr_backtest_availability_filtered <- function(bt,
                                                 con,
                                                 instrument_ids,
                                                 times) {
  if (identical(ledgr_execution_clock_kind_from_config(bt$config), "declared_sessions")) {
    diagnostics <- data.frame(ts_utc = as.POSIXct(times, tz = "UTC"))
    ledgr_backtest_availability_declared(
      bt,
      con,
      diagnostics = diagnostics,
      instrument_ids = instrument_ids,
      anchors = TRUE
    )
  } else {
    ledgr_backtest_availability_bar_native(
      bt,
      con,
      instrument_ids = instrument_ids,
      times = times,
      anchors = TRUE
    )
  }
}

#' Explain one recorded availability-aware run decision
#'
#' Joins the durable decision trace, execution diagnostics, completion evidence,
#' and the availability plane reconstructed from sealed facts. Strategy code is
#' never executed. Runs without a retained decision trace fail explicitly.
#'
#' @param bt A `ledgr_backtest` object.
#' @param instrument_id One stable instrument identifier.
#' @param ts_utc Optional decision timestamp coercible to POSIXct UTC. When
#'   omitted, every retained decision for `instrument_id` is returned in pulse
#'   order.
#' @return A `ledgr_run_explanation` tibble with one row for a requested timestamp or one row per
#'   retained decision when `ts_utc` is omitted. An instrument absent from the
#'   retained trace returns a zero-row tibble in history mode. Columns are:
#' - identifiers: `run_id`, `ts_utc`, and `instrument_id`;
#' - availability: `member`, `held`, `target_restricted`,
#'   `target_restriction_reason`, and `target_restriction_reasons`;
#' - decision evidence: `feature_identity`, `feature_identity_source`, `quantity`,
#'   `target_before_risk`, and `target_after_risk`; `intent_reason` is the
#'   optional portfolio-level note returned by the strategy at that decision
#'   pulse and is `NA_character_` when none was supplied;
#' - execution evidence: `execution_ts_utc`, `execution_outcome`, `execution_reason`,
#'   `execution_reasons`, and `resulting_position`;
#' - valuation evidence: `mark_source` and `mark_age`; and
#' - terminal evidence: `completion_status` and `complete_performance`.
#'
#' When no execution diagnostic exists for an unchanged target,
#' `execution_outcome` is `"no_action"` and the two execution-reason fields
#' are `"no_target_change"`. These are explain-time values, not durable
#' diagnostic reason codes.
#'
#' `ts_utc` is the decision time. `execution_ts_utc` is the linked attempt
#' time. It is missing for no action and for a final-pulse refusal with no
#' execution opportunity. Use `execution_outcome` and `execution_reason`
#' to distinguish them. Multiple attempts for the same instrument
#' and decision refuse with `ledgr_run_explanation_unavailable`. To find
#' attempts at `t` use `at <- why$execution_ts_utc` then
#' `why[!is.na(at) & at == t, ]`. Fills also have a recording pulse.
#' Feature evidence is a record. Its source is `"recorded"`, `"configured"`
#' for the configured fallback, or `"absent"`. Configuration cannot establish
#' actual use. Printing works offline and shows exact recorded codes. A full
#' single decision prints as a record. Histories preview eight decisions and
#' tally outcomes when further rows exist. Selections preview eight rows with
#' their own column names and order, with list columns as compact text. Empty
#' values report that they contain no decisions. Use `tibble::as_tibble(x)`
#' for all row values and `names(x)` for the field names.
#' @section Articles:
#' Point-in-time universe workflow:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' @export
ledgr_run_explain <- function(bt, instrument_id, ts_utc = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  release_validation <- ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_validation(), add = TRUE)
  if (!is.character(instrument_id) || length(instrument_id) != 1L ||
      is.na(instrument_id) || !nzchar(instrument_id)) {
    rlang::abort("`instrument_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  history <- missing(ts_utc) || is.null(ts_utc)
  ts <- NULL
  if (!history) {
    ts <- tryCatch(as.POSIXct(ts_utc, tz = "UTC"), error = function(e) as.POSIXct(NA, tz = "UTC"))
    if (length(ts) != 1L || is.na(ts)) {
      rlang::abort("`ts_utc` must be one parseable timestamp.", class = "ledgr_invalid_args")
    }
  }
  opened <- ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  con <- ledgr_backtest_ensure_snapshot(opened$con)
  ledgr_diagnostic_consistent_read(con, bt$run_id, validate = TRUE, function() {
    ledgr_run_explanation_read(bt, con, instrument_id, ts, history)
  })
}

# The explanation's reads and projection, on one connection and, through its
# caller, one committed state of the store.
ledgr_run_explanation_read <- function(bt, con, instrument_id, ts, history) {
  diagnostics <- ledgr_backtest_diagnostics_filtered(
    con,
    bt$run_id,
    instrument_id,
    ts,
    include_strategy_intent = TRUE
  )
  decision_idx <- diagnostics$stage == "decision" &
    diagnostics$instrument_id == instrument_id
  if (!history) {
    decision_idx <- decision_idx &
      as.POSIXct(diagnostics$ts_utc, tz = "UTC") == ts
  }
  decision <- diagnostics[decision_idx, , drop = FALSE]
  if (!history && nrow(decision) != 1L) {
    rlang::abort(
      "No retained decision trace exists for that instrument and timestamp.",
      class = "ledgr_run_explanation_unavailable"
    )
  }
  if (history && nrow(decision) > 1L) {
    decision <- decision[
      order(as.numeric(as.POSIXct(decision$ts_utc, tz = "UTC"))),
      ,
      drop = FALSE
    ]
  }
  decision_time <- as.POSIXct(decision$ts_utc, tz = "UTC")
  intent <- diagnostics[
    diagnostics$stage == "decision" &
      diagnostics$instrument_id == "" &
      diagnostics$reason_code == "strategy_intent",
    ,
    drop = FALSE
  ]
  intent_time <- as.numeric(as.POSIXct(intent$ts_utc, tz = "UTC"))
  if (anyDuplicated(intent_time)) {
    rlang::abort(
      "The retained decision trace has duplicate strategy intent evidence.",
      class = "ledgr_run_explanation_unavailable"
    )
  }
  intent_idx <- match(as.numeric(decision_time), intent_time)
  intent_reason <- rep(NA_character_, length(intent_idx))
  found_intent <- !is.na(intent_idx)
  if (any(found_intent)) {
    intent_reason[found_intent] <- as.character(
      intent$reasons[intent_idx[found_intent]]
    )
    if (anyNA(intent_reason[found_intent]) ||
        any(!nzchar(intent_reason[found_intent]))) {
      rlang::abort(
        "The retained strategy intent evidence is malformed.",
        class = "ledgr_run_explanation_unavailable"
      )
    }
  }
  available <- if (nrow(decision) == 0L) {
    ledgr_availability_result_empty()
  } else {
    ledgr_backtest_availability_filtered(
      bt,
      con,
      instrument_ids = instrument_id,
      times = decision_time
    )
  }
  available_time <- as.POSIXct(available$ts_utc, tz = "UTC")
  available_idx <- match(as.numeric(decision_time), as.numeric(available_time))
  if (anyNA(available_idx) || anyDuplicated(as.numeric(available_time))) {
    rlang::abort(
      "The retained decision trace has no matching availability evidence.",
      class = "ledgr_run_explanation_unavailable"
    )
  }
  available <- available[available_idx, , drop = FALSE]
  execution <- diagnostics[
    diagnostics$stage == "execution" &
      diagnostics$instrument_id == instrument_id,
    ,
    drop = FALSE
  ]
  linked <- match(as.numeric(execution$decision_ts_utc), as.numeric(decision_time))
  if (anyDuplicated(linked[!is.na(linked)])) {
    rlang::abort("The decision has multiple recorded execution attempts.",
                 class = "ledgr_run_explanation_unavailable")
  }
  execution_idx <- match(seq_along(decision_time), linked)
  terminal <- ledgr_backtest_terminal_evidence(bt, con)
  completion <- terminal$completion
  complete_performance <- if (is.null(completion) || nrow(completion) == 0L) {
    identical(terminal$status, "DONE")
  } else {
    isTRUE(completion$complete_performance[[1L]])
  }
  execution_value <- function(column, default) {
    out <- default
    found <- !is.na(execution_idx)
    out[found] <- execution[[column]][execution_idx[found]]
    out
  }
  feature_identity <- decision$feature_identity
  missing_identity <- lengths(feature_identity) == 0L
  source <- rep("recorded", nrow(decision))
  if (any(missing_identity)) {
    fallback <- ledgr_availability_feature_identity(bt$config)
    feature_identity[missing_identity] <- list(fallback)
    source[missing_identity] <- if (is.null(fallback)) "absent" else "configured"
  }
  out <- tibble::tibble(
    run_id = rep(bt$run_id, nrow(decision)),
    ts_utc = decision_time,
    instrument_id = rep(instrument_id, nrow(decision)),
    member = as.logical(available$member),
    held = as.logical(available$held),
    target_restricted = as.logical(available$target_restricted),
    target_restriction_reason = as.character(available$target_restriction_reason),
    target_restriction_reasons = as.character(available$target_restriction_reasons),
    feature_identity = feature_identity,
    feature_identity_source = source,
    intent_reason = intent_reason,
    quantity = as.numeric(decision$quantity),
    target_before_risk = as.numeric(decision$target_before_risk),
    target_after_risk = as.numeric(decision$target_after_risk),
    execution_ts_utc = execution_value("execution_ts_utc", .POSIXct(rep(NA_real_, nrow(decision)), tz = "UTC")),
    execution_outcome = as.character(execution_value("outcome", rep("no_action", nrow(decision)))),
    execution_reason = as.character(execution_value("reason_code", rep("no_target_change", nrow(decision)))),
    execution_reasons = as.character(execution_value("reasons", rep("no_target_change", nrow(decision)))),
    resulting_position = as.numeric(execution_value("position_after", as.numeric(decision$position_after))),
    mark_source = as.character(available$mark_source),
    mark_age = as.integer(available$mark_age),
    completion_status = rep(terminal$status, nrow(decision)),
    complete_performance = rep(complete_performance, nrow(decision))
  )
  class(out) <- c("ledgr_run_explanation", class(out))
  out
}

# The returned explanation schema, in order. Only a value with exactly these
# columns prints the curated view; any selection prints its own columns.
.ledgr_run_explanation_columns <- c(
  "run_id", "ts_utc", "instrument_id", "member", "held", "target_restricted",
  "target_restriction_reason", "target_restriction_reasons", "feature_identity",
  "feature_identity_source", "intent_reason", "quantity", "target_before_risk",
  "target_after_risk", "execution_ts_utc", "execution_outcome", "execution_reason",
  "execution_reasons", "resulting_position", "mark_source", "mark_age",
  "completion_status", "complete_performance"
)

#' @export
print.ledgr_run_explanation <- function(x, ...) {
  n <- nrow(x)
  full <- identical(names(x), .ledgr_run_explanation_columns)
  width <- ledgr_display_width()
  if (!n) {
    cat("No decisions in this result.\nFields: names(x)\n")
  } else if (full && n == 1L) {
    ledgr_print_decision_record(x, width)
  } else {
    shown <- seq_len(min(n, 8L))
    rest <- n - length(shown)
    instruments <- if (full) unique(x$instrument_id) else character()
    if (full && length(instruments) == 1L) {
      cat(ledgr_wrap_identifier(instruments, sprintf("| %d decisions (UTC)", n), width), sep = "\n")
    } else if (full) {
      cat(sprintf("%d instruments | %d decisions (UTC)\n", length(instruments), n))
    } else {
      cat(sprintf("%d row%s\n", n, if (n == 1L) "" else "s"))
    }
    if (rest && "execution_outcome" %in% names(x)) {
      cat(ledgr_explanation_tally(x, width), sep = "\n")
    }
    preview <- x[shown, , drop = FALSE]
    if (full) ledgr_print_decision_history(preview, length(instruments) > 1L, width) else
      ledgr_print_explanation_selection(preview, width)
    if (rest) cat(sprintf("%d more %s%s\n", rest, if (full) "decision" else "row", if (rest == 1L) "" else "s"))
    if (full || rest) cat("All rows and columns: tibble::as_tibble(x).\n")
  }
  invisible(x)
}

ledgr_explanation_tally <- function(x, width) {
  outcome <- as.character(x$execution_outcome)
  tally <- table(outcome, useNA = "ifany")
  if (!length(tally)) return(character())
  tally <- tally[order(-tally, names(tally), method = "radix")]
  entries <- sprintf("%d %s", as.integer(tally), replace(names(tally), is.na(names(tally)), "NA"))
  if ("execution_reasons" %in% names(x)) {
    reasons <- as.character(x$execution_reasons)
    # Keep default no-action rows bare, while showing any other combination.
    show <- !is.na(reasons) & nzchar(reasons) &
      !(outcome %in% "no_action" & reasons == "no_target_change")
    group <- match(outcome[show], names(tally))
    by_outcome <- split(reasons[show], factor(group, levels = seq_along(tally)))
    for (i in which(lengths(by_outcome) > 0L)) {
      counts <- table(by_outcome[[i]])
      counts <- counts[order(-counts, names(counts), method = "radix")]
      label <- if (length(counts) == 1L && counts[[1L]] == tally[[i]]) names(counts) else
        sprintf("%d %s", as.integer(counts), names(counts))
      entries[i] <- paste0(entries[i], " (", paste(label, collapse = ", "), ")")
    }
  }
  indent <- "  "
  lines <- ledgr_wrap_text(paste0("Outcomes: ", paste(entries, collapse = ", "), "."),
                          indent = indent, width = width)
  long <- ledgr_text_width(lines) > width
  if (any(long)) {
    chunks <- as.list(lines)
    chunks[long] <- lapply(substring(lines[long], 3L), function(line) {
      paste0(indent, ledgr_wrap_identifier(line, width = width - 2L))
    })
    lines <- unlist(chunks, use.names = FALSE)
  }
  lines
}

ledgr_print_decision_record <- function(x, width) {
  entry <- function(label, value, wrap = FALSE) {
    ledgr_display_entry(label, replace(value, is.na(value), "unavailable"), width, label_width = 19L, wrap = wrap)
  }
  outcome <- x$execution_outcome
  instrument <- if (is.na(x$instrument_id)) "unavailable" else x$instrument_id
  reason <- x$execution_reason
  reasons <- x$execution_reasons
  time <- ledgr_display_time(c(x$ts_utc, x$execution_ts_utc))
  before <- x$target_before_risk
  after <- x$target_after_risk
  default <- identical(outcome, "no_action") && identical(reason, "no_target_change") &&
    identical(reasons, reason) && is.na(time[2L])
  cat(c(
    ledgr_wrap_identifier(instrument, paste("|", if (is.na(outcome)) "unavailable" else outcome), width),
    if (!identical(reason, "")) entry("Reason", reason),
    if (!identical(reasons, reason)) entry("All reasons", reasons),
    "",
    entry("Decision (UTC)", time[1L]),
    if (!default) entry("Attempt (UTC)", if (is.na(time[2L])) "none recorded" else time[2L]),
    "",
    entry("Position before", ledgr_display_quantity(x$quantity)),
    if (isTRUE(before == after)) entry("Target position", ledgr_display_quantity(after)) else
      c(entry("Strategy target", ledgr_display_quantity(before)),
        entry("After risk checks", ledgr_display_quantity(after))),
    entry("Position after", ledgr_display_quantity(x$resulting_position))
  ), sep = "\n")
  if (isTRUE(x$target_restricted)) {
    restriction <- x$target_restriction_reasons
    if (is.na(restriction) || !nzchar(restriction)) restriction <- x$target_restriction_reason
    cat(entry("Restricted", restriction), sep = "\n")
  }
  if (!identical(x$mark_source, "current_close")) {
    mark <- if (is.na(x$mark_source)) "unavailable" else x$mark_source
    age <- if (is.na(x$mark_age)) "unavailable" else ledgr_display_quantity(x$mark_age)
    cat(entry("Mark", paste0(mark, " (age ", age, ")"), wrap = TRUE), sep = "\n")
  }
  if (!identical(x$completion_status, "DONE") || !isTRUE(x$complete_performance)) {
    status <- if (is.na(x$completion_status)) "unavailable" else x$completion_status
    performance <- if (is.na(x$complete_performance)) "performance unavailable" else
      if (x$complete_performance) "complete performance" else "incomplete performance"
    cat(entry("Run", paste(status, performance, sep = " | "), wrap = TRUE), sep = "\n")
  }
}

ledgr_print_decision_history <- function(x, mixed, width) {
  n <- nrow(x)
  time <- ledgr_display_time(c(x$ts_utc, x$execution_ts_utc))
  attempt <- time[n + seq_len(n)]
  attempt[is.na(attempt)] <- "-"
  reason <- x$execution_reasons
  reason[!is.na(reason) & !nzchar(reason)] <- "-"
  cells <- c(if (mixed) list(instrument = x$instrument_id),
             list(decision = time[seq_len(n)], attempt = attempt, outcome = x$execution_outcome,
                  target = ledgr_display_quantity(x$target_after_risk),
                  position = ledgr_display_quantity(x$resulting_position)),
             if (any(x$target_before_risk != x$target_after_risk, na.rm = TRUE) ||
                 any(xor(is.na(x$target_before_risk), is.na(x$target_after_risk))))
               list(`strategy target` = ledgr_display_quantity(x$target_before_risk)),
             list(reason = reason))
  cells <- lapply(cells, function(cell) replace(cell, is.na(cell), "NA"))
  widths <- ledgr_explanation_column_widths(cells)
  move_reason <- sum(widths + 1L) > width
  table_cells <- if (move_reason) cells[names(cells) != "reason"] else cells
  ledgr_print_explanation_table(table_cells, width,
                                right = names(table_cells) %in% c("target", "position", "strategy target"),
                                identifier = if (mixed) 1L else 0L)
  if (move_reason) {
    print_reason <- function(label, code) {
      lines <- if (ledgr_text_width(code) > width) {
        c(label, ledgr_wrap_identifier(code, width = width))
      } else {
        ledgr_display_entry(label, code, width, indent = "", wrap = FALSE)
      }
      cat(lines, sep = "\n")
    }
    reason <- cells$reason
    if (length(unique(reason)) == 1L) {
      print_reason("Reason", reason[1L])
    } else {
      for (i in seq_len(n)) {
        print_reason(paste("Row", i), reason[i])
      }
    }
  }
}

ledgr_print_explanation_selection <- function(x, width) {
  times <- vapply(x, inherits, logical(1), "POSIXt")
  seconds <- any(!vapply(x[times], ledgr_ts_utc_all_midnight, logical(1)))
  right <- vapply(x, function(value) is.numeric(value) && !is.object(value) && length(dim(value)) != 2L, logical(1))
  cells <- Map(function(value, quantity) {
    # A matrix or packed data-frame column also has one cell per preview row.
    if (length(dim(value)) == 2L) {
      value <- as.data.frame(value)
      value <- lapply(seq_len(nrow(value)), function(i) as.list(value[i, , drop = FALSE]))
    }
    out <- if (inherits(value, "POSIXt")) {
      ledgr_display_time(value, seconds)
    } else if (quantity) {
      ledgr_display_quantity(value)
    } else if (is.list(value)) {
      vapply(value, function(v) {
        if (is.null(v)) "NULL" else if (is.list(v)) ledgr_settings_text(v) else ledgr_settings_value_text(list(v))
      }, character(1))
    } else {
      as.character(value)
    }
    out[is.na(out)] <- "NA"
    out[!nzchar(out)] <- "-"
    out
  }, x, right)
  if (any(times)) cat("Times in UTC\n")
  ledgr_print_explanation_table(cells, width, right = right, clip = TRUE)
}

ledgr_explanation_column_widths <- function(cells) {
  vapply(seq_along(cells), function(i) max(ledgr_text_width(c(names(cells)[i], cells[[i]]))), integer(1))
}

ledgr_print_explanation_table <- function(cells, width, right, clip = FALSE, identifier = 0L) {
  if (!length(cells)) return(invisible(NULL))
  widths <- ledgr_explanation_column_widths(cells)
  indent <- if (clip) "  " else " "
  room <- width - nchar(indent)
  continued <- length(cells) > 1L && sum(widths + 1L) - 1L > room
  if (continued) room <- room - 4L
  if (clip) {
    cells <- lapply(cells, ledgr_clip_middle, width = room)
    widths <- ledgr_explanation_column_widths(cells)
  }
  # Pack columns in order. Only the displayed rows enter each block.
  rows <- seq_along(cells[[1L]])
  first <- 1L
  while (first <= length(cells)) {
    last <- first
    used <- widths[first]
    while (last < length(cells) && used + 1L + widths[last + 1L] <= room) {
      last <- last + 1L
      used <- used + 1L + widths[last]
    }
    if (widths[first] > room) {
      cat(names(cells)[first], "\n", sep = "")
      for (i in rows) {
        value <- cells[[first]][i]
        if (first == identifier) {
          cat(paste("Row", i), ledgr_wrap_identifier(value, width = width), sep = "\n")
        } else {
          cat(ledgr_display_entry(paste("Row", i), value, width, indent = "", wrap = FALSE), sep = "\n")
        }
      }
    } else {
      block <- first:last
      padding <- widths[block]
      if (!right[last]) padding[length(padding)] <- 0L
      parts <- Map(function(values, size, align_right) {
        if (align_right) ledgr_pad_left(values, size) else ledgr_pad_text(values, size)
      }, Map(c, names(cells)[block], cells[block]), padding, right[block])
      if (continued) parts <- c(list(ledgr_pad_text(c("row", rows), 3L)), parts)
      cat(paste0(indent, do.call(paste, parts)), sep = "\n")
    }
    first <- last + 1L
    if (first <= length(cells)) cat("\n")
  }
  invisible(NULL)
}
