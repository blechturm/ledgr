# One ordered projection at evaluation scope. Missing evidence differs
# from a result with no stop and from a result without valuation flags.
ledgr_evaluation_completion <- function(completion = NULL, affected_instrument_ids = NULL,
                                        assumptions = NULL) {
  have <- !is.null(completion)
  instant <- .POSIXct(NA_real_, tz = "UTC")
  ids <- if (!have || is.null(affected_instrument_ids)) NA_character_ else as.character(affected_instrument_ids)
  list(
    completion_evidence_available = have,
    completion_status = completion$intended_terminal_status %||% NA_character_,
    requested_start_utc = completion$intended_start_utc %||% instant,
    requested_end_utc = completion$intended_end_utc %||% instant,
    achieved_start_utc = completion$achieved_start_utc %||% instant,
    achieved_end_utc = completion$achieved_end_utc %||% instant,
    stop_reason = completion$stop_reason %||% NA_character_,
    last_fully_valued_ts_utc = completion$last_fully_valued_ts_utc %||% instant,
    last_executed_ts_utc = completion$last_executed_ts_utc %||% instant,
    complete_performance = completion$complete_performance %||% NA,
    affected_instrument_ids = list(ids),
    affected_exposure = completion$affected_exposure %||% NA_real_,
    affected_exposure_ts_utc = completion$affected_exposure_ts_utc %||% instant,
    affected_exposure_basis = completion$affected_exposure_basis %||% NA_character_,
    assumptions_available = if (have) !is.null(assumptions) else NA,
    valuation_state = assumptions$valuation_state %||% NA_character_,
    frozen_instrument_sessions = assumptions$frozen_instrument_sessions %||% NA_integer_,
    max_frozen_equity_weight = assumptions$max_frozen_equity_weight %||% NA_real_,
    frozen_at_end_value = assumptions$frozen_at_end_value %||% NA_real_,
    assumed_terminal_outcomes = assumptions$assumed_terminal_outcomes %||% NA_integer_
  )
}

.ledgr_completion_fields <- c(
  "completion_evidence_available", "completion_status", "requested_start_utc",
  "requested_end_utc", "achieved_start_utc", "achieved_end_utc", "stop_reason",
  "last_fully_valued_ts_utc", "last_executed_ts_utc", "complete_performance",
  "affected_instrument_ids", "affected_exposure", "affected_exposure_ts_utc",
  "affected_exposure_basis", "assumptions_available", "valuation_state",
  "frozen_instrument_sessions", "max_frozen_equity_weight", "frozen_at_end_value",
  "assumed_terminal_outcomes"
)

ledgr_check_evaluation_completion <- function(rows, invalid) {
  have <- rows$completion_evidence_available
  if (!all(.ledgr_completion_fields %in% names(rows)) || anyNA(have) ||
      !all(rows$status %in% c("DONE", "INCOMPLETE", "FAILED"))) invalid()
  done <- rows$completion_status %in% "DONE"
  scoring_error <- rows$status == "FAILED"
  absent <- !have
  ids <- rows$affected_instrument_ids
  # A producer that returned completion always inspected its stop rows.
  # Only an absent evaluation record can have unknown affected IDs.
  known <- unlist(ids[have], use.names = FALSE)
  if (anyNA(known) || any(!nzchar(known)) ||
      any(absent & !scoring_error) ||
      any(have & !rows$completion_status %in% c("DONE", "INCOMPLETE")) ||
      any(have & !scoring_error & rows$status != rows$completion_status) ||
      any(have & (is.na(rows$assumptions_available) | is.na(rows$complete_performance) |
                    is.na(rows$requested_start_utc) | is.na(rows$requested_end_utc))) ||
      any(have & (rows$complete_performance != done | is.na(rows$stop_reason) != done |
                    rows$requested_start_utc > rows$requested_end_utc)) ||
      !identical(rows$achieved_end_utc, rows$last_fully_valued_ts_utc) ||
      !identical(is.na(rows$achieved_start_utc), is.na(rows$achieved_end_utc)) ||
      any(done & (is.na(rows$achieved_end_utc) |
                    rows$achieved_end_utc != rows$requested_end_utc)) ||
      any(rows$achieved_start_utc != rows$requested_start_utc |
          rows$achieved_end_utc > rows$requested_end_utc |
          rows$achieved_start_utc > rows$achieved_end_utc, na.rm = TRUE) ||
      any(lengths(ids)[absent] != 1L) || any(!is.na(unlist(ids[absent], use.names = FALSE)))) invalid()
  # Fixed-width field groups, independent of the number of evaluations.
  for (name in setdiff(.ledgr_completion_fields[2:15], "affected_instrument_ids")) {
    if (any(!is.na(rows[[name]][absent]))) invalid()
  }
  no_flags <- !rows$assumptions_available %in% TRUE
  for (name in .ledgr_completion_fields[16:20]) {
    if (any(!is.na(rows[[name]][no_flags]))) invalid()
  }
  invisible(TRUE)
}

ledgr_sweep_invalid_completion <- function() {
  rlang::abort("Saved sweep completion disagrees with its evaluation.",
               class = c("ledgr_sweep_invalid_completion", "ledgr_invalid_store"))
}
