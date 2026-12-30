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

# These statistics describe the requested horizon. Keep the calculated
# prefix measures and the existing run disclosure on either projection.
.ledgr_horizon_rates <- c("annualized_return", "volatility", "sharpe_ratio")

ledgr_admissible_metrics <- function(metrics, completion) {
  if (isFALSE(completion[["complete_performance"]])) {
    for (field in .ledgr_horizon_rates) metrics[[field]] <- NA_real_
    attr(metrics, "withheld") <- .ledgr_horizon_rates
    attr(metrics, "withheld_reason") <- "achieved window is shorter than requested"
  }
  metrics
}

# NaN is a supplied number for this check. Only a native missing rate
# represents withholding. Detached views may omit the column entirely.
ledgr_rate_present <- function(x) !is.na(x) | is.nan(x)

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
  incomplete <- rows$complete_performance %in% FALSE
  if (any(incomplete)) {
    for (field in intersect(.ledgr_horizon_rates, names(rows))) {
      rate <- rows[[field]]
      if (!is.vector(rate, "double") || length(rate) != length(have) ||
          any(ledgr_rate_present(rate[incomplete]))) invalid()
    }
  }
  # Fixed-width field groups, independent of the number of evaluations.
  for (name in setdiff(.ledgr_completion_fields[2:15], "affected_instrument_ids")) {
    if (any(!is.na(rows[[name]][absent]))) invalid()
  }
  no_flags <- !rows$assumptions_available %in% TRUE
  for (name in .ledgr_completion_fields[16:20]) {
    if (any(!is.na(rows[[name]][no_flags]))) invalid()
  }
  invisible(done)
}

# Admission works on the supplied columns before a tibble can repair names
# or recycle a shortened field. Width is fixed by the producer, not the grid.
ledgr_evaluation_eligible <- function(rows, invalid, allow_carry = FALSE) {
  schema <- c(list(status = NA_character_), ledgr_evaluation_completion(),
              list(error_class = NA_character_, error_msg = NA_character_))
  if (!is.data.frame(rows) || anyNA(names(rows)) || any(!nzchar(names(rows))) ||
      anyDuplicated(names(rows)) || !all(names(schema) %in% names(rows))) invalid()
  n <- nrow(rows)
  for (field in names(schema)) {
    x <- rows[[field]]
    prototype <- schema[[field]]
    if (length(x) != n || !is.null(dim(x)) || typeof(x) != typeof(prototype) ||
        !identical(attr(x, "class", exact = TRUE), attr(prototype, "class", exact = TRUE))) invalid()
    if (inherits(prototype, "POSIXct") &&
        (!identical(attr(x, "tzone", exact = TRUE), "UTC") || any(is.infinite(x)) || any(is.nan(x)))) invalid()
  }

  ids <- rows$affected_instrument_ids
  if (any(collapse::vtypes(ids) != "character")) invalid()
  done <- ledgr_check_evaluation_completion(rows, invalid)
  failed <- rows$status == "FAILED"
  if (any(is.na(rows$error_class) == failed | is.na(rows$error_msg) == failed) ||
      any(!nzchar(rows$error_class[failed]))) invalid()

  # A carried test may execute the last decision at the next opening.
  executed <- rows$last_executed_ts_utc
  if (any(executed < rows$requested_start_utc, na.rm = TRUE) ||
      (!allow_carry && any(executed > rows$requested_end_utc, na.rm = TRUE))) invalid()

  # Valuation stops precede the missing close. Risk and affordability
  # follow a valued pulse. Only the latter has no instrument-level stop.
  stopped <- rows$completion_status %in% "INCOMPLETE"
  risk <- rows$stop_reason %in% "risk_mark_unavailable"
  cash <- rows$stop_reason %in% "affordability_reconciliation_failed"
  valuation <- rows$stop_reason %in% c("valuation_horizon_exhausted", "terminal_mark_unavailable",
    "terminal_settlement_unsupported", "corporate_action_cash_refused", "corporate_action_quantity_refused")
  affected <- risk | valuation
  exposure <- rows$affected_exposure
  at <- rows$affected_exposure_ts_utc
  basis <- rows$affected_exposure_basis
  end <- rows$achieved_end_utc
  if (any(stopped != (affected | cash)) ||
      any((risk | cash) & is.na(end)) ||
      any(affected != !is.na(at) | affected != !is.na(basis)) ||
      any(affected & !basis %in% "last_accepted_close_gross") ||
      any(is.nan(exposure) | is.infinite(exposure) | (!is.na(exposure) & (!affected | exposure < 0))) ||
      any(at < rows$requested_start_utc | at > rows$requested_end_utc | executed > at, na.rm = TRUE) ||
      any(risk & at != end) ||
      any(valuation & ifelse(is.na(end), at != rows$requested_start_utc, at <= end))) invalid()

  # Known none, unknown and one or more distinct instrument IDs have
  # different native list cells. Group only the actual stop IDs.
  have <- rows$completion_evidence_available
  empty <- have & !affected
  if (!identical(unname(ids[empty]), rep(list(character()), sum(empty))) ||
      !identical(unname(ids[!have]), rep(list(NA_character_), sum(!have)))) invalid()
  if (any(affected)) {
    groups <- unname(ids[affected])
    widths <- lengths(groups)
    values <- unlist(groups, use.names = FALSE)
    owner <- rep.int(seq_along(groups), widths)
    if (any(!widths) || !identical(groups, unname(split(values, owner))) ||
        collapse::any_duplicated(list(owner, values))) invalid()
  }

  flags <- rows$assumptions_available %in% TRUE
  frozen <- rows$valuation_state %in% "frozen"
  sessions <- rows$frozen_instrument_sessions
  value <- rows$frozen_at_end_value
  weight <- rows$max_frozen_equity_weight
  assumed <- rows$assumed_terminal_outcomes
  if (any(is.nan(value) | is.nan(weight)) ||
      any(flags & (!rows$valuation_state %in% c("current", "stale", "frozen") |
                   is.na(sessions) | sessions < 0L | frozen != (sessions > 0L) |
                   !is.finite(value) | value < 0 | is.na(weight) |
                   (!frozen & (weight != 0 | value != 0)) |
                   is.na(assumed) | assumed < 0L))) invalid()

  # A fully valued completion can still have a scoring failure.
  done & !failed
}

ledgr_sweep_invalid_completion <- function() {
  rlang::abort("Saved sweep completion disagrees with its evaluation.",
               class = c("ledgr_sweep_invalid_completion", "ledgr_invalid_store"))
}
