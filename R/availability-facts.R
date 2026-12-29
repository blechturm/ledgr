ledgr_fact_schema_version <- 2L

#' Point-in-time availability facts
#'
#' These constructors normalize point-in-time membership, trading-status,
#' session-calendar, lifetime, and equity corporate-action evidence before
#' snapshot creation. Effective intervals are half-open: `effective_from` is
#' included and `effective_to` is excluded. A membership, trading-status or
#' lifetime row without a knowledge time is accepted and kept in sealed
#' evidence, but every run, sweep, feature precompute, walk-forward session or
#' pulse inspection that prepares availability from that snapshot refuses with
#' `ledgr_fact_knowledge_missing` until the row has a knowledge time.
#' `knowledge = "assume_effective"` fills a missing knowledge time from the
#' effective time; a supplied knowledge time is always kept.
#' Date-backed fact clocks are civil labels: [ledgr_facts()] resolves each to exactly one
#' declared open session and retains the civil date, UTC instant, venue zone
#' and calendar identity in sealed evidence. Corporate-action entitlement,
#' effective, and payment dates resolve to session close; their knowledge
#' dates resolve to session open. POSIXct values remain exact.
#'
#' @param df A data frame containing one fact row per assertion. See Details.
#' @param source_metadata Optional data frame of shared evidence for one
#'   family and scope. Supply a unique nonblank character `source_metadata_id`
#'   per record and reference each record from a row or set in that scope.
#'   Optional character fields are `canonical_build_id`, `adapter_policy_version`,
#'   `translation_policy_version`, `source_membership_policy_version`,
#'   `source_lifecycle_policy_version`, `source_lineage_hash`,
#'   `knowledge_policy` and `representation_limit`. `availability_lag_days`
#'   takes nonnegative integers.
#' @param universe_id A non-empty identifier for the membership universe.
#' @param complete Logical scalar or one value per input row. Complete
#'   membership snapshots establish omitted instruments as non-members;
#'   partial snapshots leave omission unknown. Values must agree within each
#'   dated snapshot group.
#' @param venue_id A non-empty venue identifier.
#' @param knowledge Either `"evidenced"` or `"assume_effective"`.
#' @param timezone An IANA timezone used to interpret session dates and times.
#' @param ... Fact-family objects returned by these constructors.
#'
#' @details
#' Use `source` to name the feed, `source_text` for a verbatim note and
#' `source_metadata_id` for a shared record. Empty text differs from missing.
#' These fields are sealed. They do not prove the provider's claims.
#' Membership snapshots keep `set_source_text` and `set_source_metadata_id`
#' on the set. Repeat the same set values on every member row. With a
#' `members` list-column, supply aligned character vectors for member notes
#' and links. Member notes never fill set fields. Contradictory statements
#' about one set or member refuse at construction. For Date inputs inspect
#' `civil_time` to see the original date and resolved clock.
#'
#' Two membership sets of one universe with the same effective time and the
#' same knowledge time must not disagree, because no order between them is
#' given. Partial sets combine. If one of them is complete, every other
#' complete set for those two times must list the same members and every
#' partial set must stay inside that list; otherwise the family refuses with
#' `ledgr_fact_membership_tie_conflict`, naming the universe, the two times
#' and the sets. To resolve it, give the lists different knowledge times if
#' one was known later, or declare them as separate universes. Date-labelled
#' sets are checked once [ledgr_facts()] has resolved their sessions.
#'
#' Membership intervals require `instrument_id`, `effective_from`, and
#' `member`; `effective_to` and `knowledge_time` are optional. Membership
#' snapshots require `effective_from` plus either row-wise `instrument_id` or
#' a `members` list-column. `character(0)` records an empty set without a dummy
#' instrument; the two input shapes cannot be mixed. An `NA` row-wise
#' `instrument_id` records an empty set header. Trading-status rows require
#' `instrument_id`, `effective_from`, `status`, and `source`. Status is one of
#' `active`, `halted`, or `quotation_only`; optional columns are
#' `effective_to`, `knowledge_time`, `precedence`, `fact_id`, `revision_id`,
#' and `supersedes_fact_id`. Lifetime rows require `instrument_id`,
#' `effective_from`, and `assertion`, where assertion is `known_active`,
#' `known_inactive`, or `unknown`.
#'
#' Equity corporate-action rows require `subtype`, `parent_instrument_id`,
#' `complete`, and `provenance_tier`. The optional clocks are
#' `entitlement_time`, `effective_time`, `knowledge_time`, and `payment_time`.
#' Optional normalized terms are `gross_cash_per_parent_unit`,
#' `recipient_instrument_id`, and `recipient_quantity_per_parent_unit`; each
#' supplied term requires its matching `*_validated` flag. Incomplete rows
#' require one lower-snake-case `refusal_reason`. Provenance is either
#' `snapshot_bound`, with no upstream identifiers, or
#' `upstream_vintage_bound`, with both `upstream_build_id` and
#' `bar_vintage_id`.
#' A row with an event clock (the effective time, else the entitlement time)
#' and no `knowledge_time` is known when that event becomes effective: a
#' POSIXct event at its instant, a Date event at the declared open of its venue
#' session, while the event itself stays at that session's close. Such a
#' row's knowledge provenance reads `assumed`, with reason
#' `knowledge_assume_effective`, and results of an availability-aware run list
#' `equity_corporate_actions` among their assumption-backed families. A supplied
#' `knowledge_time` is never replaced and reads `evidenced`. A row with no event or knowledge clock is
#' audit-only. A knowable row with neither an entitlement nor effective clock
#' refuses only once its knowledge cutoff is reached during execution. A
#' complete `ordinary_cash_dividend`, `cash_acquisition`, `stock_acquisition`,
#' `mixed_acquisition` or `spin_off` row with an effective clock but no
#' entitlement clock refuses with `ledgr_corporate_action_entitlement_missing`
#' at the pulse it would act on, in runs, sweeps and walk-forward alike.
#' Clock order and interval bounds are checked on resolved instants, so a Date
#' field is compared only after it resolves to its session.
#'
#' Session rows require `session_date`, `status`, `session_open`, and
#' `session_close`; `knowledge_time` is required under evidenced knowledge and
#' may be omitted only with `knowledge = "assume_effective"`. Every civil date
#' in the declared range appears exactly once. Open-session times may be
#' POSIXct timestamps or local `HH:MM:SS` strings; closed rows have missing open
#' and close times. A POSIXct open or close must fall on its `session_date` in
#' the venue zone (`ledgr_session_instant_off_date`), and no two open sessions
#' may share an open or a close instant (`ledgr_session_instant_duplicate`).
#'
#' @section Errors:
#' Structural input failures inherit from `ledgr_invalid_args`. The primary
#' classes are `ledgr_fact_invalid_shape`, `ledgr_fact_invalid_interval`,
#' `ledgr_fact_identity_conflict`, `ledgr_fact_structural_conflict` (with its
#' subclass `ledgr_fact_membership_tie_conflict`),
#' `ledgr_fact_invalid_supersession`, `ledgr_fact_invalid_completeness`,
#' `ledgr_fact_unvalidated_term`, `ledgr_session_invalid`,
#' `ledgr_session_time_ambiguous`, and `ledgr_session_time_nonexistent`.
#' Civil dates that do not match exactly one declared open session use
#' `ledgr_fact_civil_date_unresolved`.
#'
#' @return A classed fact-family object, or a `ledgr_facts` bundle.
#' @section Articles:
#' Point-in-time universe workflow:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' @examples
#' membership <- ledgr_facts_membership_snapshots(
#'   data.frame(
#'     effective_from = as.POSIXct("2020-01-02", tz = "UTC"),
#'     knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"),
#'     instrument_id = "AAA"
#'   ),
#'   universe_id = "example"
#' )
#' facts <- ledgr_facts(membership)
#' facts
#' @name ledgr_facts
NULL

#' @rdname ledgr_facts
#' @export
ledgr_facts_membership_intervals <- function(df,
                                             universe_id,
                                             knowledge = c("evidenced", "assume_effective"), source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  universe_id <- ledgr_fact_scalar_id(universe_id, "universe_id")
  df <- ledgr_fact_data_frame(df, "membership intervals")
  ledgr_fact_require_columns(df, c("instrument_id", "effective_from", "member"), "membership intervals")
  instrument_id <- ledgr_fact_instrument_ids(df$instrument_id, allow_missing = FALSE)
  effective_from <- ledgr_fact_time(df$effective_from, "effective_from", allow_missing = FALSE)
  effective_to <- ledgr_fact_optional_time(df, "effective_to")
  labels <- ledgr_fact_civil_labels(
    df,
    c("effective_from", "effective_to", "knowledge_time")
  )
  ledgr_fact_check_exact_intervals(labels, effective_from, effective_to, "membership intervals")
  member <- ledgr_fact_logical(df$member, "member")
  known <- ledgr_fact_knowledge_time(df, effective_from, knowledge, labels)
  knowledge_time <- known$knowledge_time
  source <- ledgr_fact_source(df)
  supplied_id <- ledgr_fact_optional_character(df, "fact_id")

  rows <- data.frame(
    fact_id = character(nrow(df)),
    instrument_id = instrument_id,
    universe_id = rep(universe_id, nrow(df)),
    set_id = rep(NA_character_, nrow(df)),
    effective_from = effective_from,
    effective_to = effective_to,
    knowledge_time = knowledge_time,
    member = member,
    source = source,
    stringsAsFactors = FALSE
  )
  rows <- ledgr_fact_evidence(rows, df, knowledge, known$labels)
  rows$fact_id <- ledgr_fact_ids("membership", rows, supplied_id)
  rows <- ledgr_fact_deduplicate(rows, "membership")

  ledgr_fact_family_build(
    source_metadata = source_metadata,
    "membership",
    universe_id,
    rows,
    headers = ledgr_empty_membership_sets(),
    metadata = c(
      list(shape = "intervals", universe_id = universe_id),
      ledgr_fact_knowledge_metadata(knowledge)
    )
  )
}

#' @rdname ledgr_facts
#' @export
ledgr_facts_membership_snapshots <- function(df,
                                             universe_id,
                                             complete = TRUE,
                                             knowledge = c("evidenced", "assume_effective"), source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  universe_id <- ledgr_fact_scalar_id(universe_id, "universe_id")
  df <- ledgr_fact_data_frame(df, "membership snapshots")
  if (!is.logical(complete) || !length(complete) %in% c(1L, nrow(df)) || anyNA(complete)) {
    rlang::abort(
      "`complete` must be TRUE/FALSE or one logical value per input row.",
      class = c("ledgr_fact_invalid_complete", "ledgr_invalid_args")
    )
  }
  complete <- rep(complete, length.out = nrow(df))
  normalized <- ledgr_membership_snapshot_input(df, complete)
  df <- normalized$df
  complete <- normalized$complete
  ledgr_fact_require_columns(df, c("instrument_id", "effective_from"), "membership snapshots")
  effective_from <- ledgr_fact_time(df$effective_from, "effective_from", allow_missing = FALSE)
  known <- ledgr_fact_knowledge_time(
    df,
    effective_from,
    knowledge,
    ledgr_fact_civil_labels(df, c("effective_from", "knowledge_time"))
  )
  knowledge_time <- known$knowledge_time
  instrument_id <- ledgr_fact_instrument_ids(df$instrument_id, allow_missing = TRUE)
  source <- ledgr_fact_source(df)
  supplied_set_id <- ledgr_fact_optional_character(df, "set_id")

  group <- ledgr_fact_scope_group(data.frame(effective_from, knowledge_time, source),
                                  c("effective_from", "knowledge_time", "source"))
  first <- !duplicated(group)
  representative <- which(first)[match(group, group[first])]
  check_group <- function(x) identical(unname(x), unname(x[representative]))
  if (!check_group(complete)) {
    rlang::abort("Membership snapshot completeness must agree within each group.",
                 class = c("ledgr_fact_invalid_complete", "ledgr_invalid_args"))
  }
  declarations <- c(known$labels, list(supplied_set_id, ledgr_source_column(df, "set_source_text"),
                                      ledgr_source_column(df, "set_source_metadata_id")))
  if (!all(vapply(declarations, check_group, TRUE))) ledgr_bad_set()
  set_id <- supplied_set_id
  missing_set <- which(first & is.na(set_id))
  if (length(missing_set)) {
    set_id[missing_set] <- ledgr_set_ids(data.frame(effective_from, knowledge_time, source)[missing_set, ])
    set_id <- set_id[representative]
  }
  headers <- data.frame(
    universe_id = rep(universe_id, sum(first)),
    set_id = set_id[first],
    effective_from = effective_from[first],
    knowledge_time = knowledge_time[first],
    complete = complete[first],
    source = source[first],
    stringsAsFactors = FALSE
  )
  headers <- ledgr_fact_evidence(headers, df[first, , drop = FALSE], knowledge,
    lapply(known$labels, `[`, first), prefix = "set_")
  if (anyDuplicated(headers$set_id)) {
    rlang::abort(
      "Membership snapshot `set_id` values must be unique within a universe.",
      class = c("ledgr_fact_invalid_membership_set", "ledgr_invalid_args")
    )
  }
  rows_keep <- !is.na(instrument_id)
  rows <- data.frame(
    fact_id = character(sum(rows_keep)),
    instrument_id = instrument_id[rows_keep],
    universe_id = rep(universe_id, sum(rows_keep)),
    set_id = set_id[rows_keep],
    effective_from = effective_from[rows_keep],
    effective_to = as.POSIXct(rep(NA_real_, sum(rows_keep)), origin = "1970-01-01", tz = "UTC"),
    knowledge_time = knowledge_time[rows_keep],
    member = rep(TRUE, sum(rows_keep)),
    source = source[rows_keep],
    stringsAsFactors = FALSE
  )
  if (any(!rows_keep & (!is.na(ledgr_source_column(df, "source_text")) |
                        !is.na(ledgr_source_column(df, "source_metadata_id"))))) ledgr_bad_set()
  labels <- lapply(known$labels, `[`, rows_keep)
  labels$effective_to <- rep(NA_character_, nrow(rows))
  rows <- ledgr_fact_evidence(rows, df[rows_keep, , drop = FALSE], knowledge, labels)
  if (nrow(rows) > 0L) {
    rows$fact_id <- ledgr_fact_ids("membership", rows, rep(NA_character_, nrow(rows)))
    rows <- ledgr_fact_deduplicate(rows, "membership")
    if (anyDuplicated(ledgr_fact_scope_group(rows, c("set_id", "instrument_id")))) ledgr_bad_set()
  }

  ledgr_fact_family_build(
    source_metadata = source_metadata,
    "membership",
    universe_id,
    rows,
    headers = headers,
    metadata = c(
      list(shape = "snapshots", universe_id = universe_id),
      ledgr_fact_knowledge_metadata(knowledge)
    )
  )
}

#' @rdname ledgr_facts
#' @export
ledgr_facts_trading_status <- function(df,
                                       knowledge = c("evidenced", "assume_effective"), source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  df <- ledgr_fact_data_frame(df, "trading status")
  ledgr_fact_require_columns(df, c("instrument_id", "effective_from", "status", "source"), "trading status")
  instrument_id <- ledgr_fact_instrument_ids(df$instrument_id, allow_missing = FALSE)
  effective_from <- ledgr_fact_time(df$effective_from, "effective_from", allow_missing = FALSE)
  effective_to <- ledgr_fact_optional_time(df, "effective_to")
  labels <- ledgr_fact_civil_labels(
    df,
    c("effective_from", "effective_to", "knowledge_time")
  )
  ledgr_fact_check_exact_intervals(labels, effective_from, effective_to, "trading status")
  status <- tolower(as.character(df$status))
  allowed <- c("active", "halted", "quotation_only")
  if (anyNA(status) || any(!status %in% allowed)) {
    rlang::abort(
      sprintf("Trading `status` must be one of: %s.", paste(allowed, collapse = ", ")),
      class = c("ledgr_fact_invalid_status", "ledgr_invalid_args")
    )
  }
  source <- ledgr_fact_source(df, required = TRUE)
  precedence <- if ("precedence" %in% names(df)) suppressWarnings(as.integer(df$precedence)) else rep(0L, nrow(df))
  if (anyNA(precedence) || any(as.numeric(precedence) != suppressWarnings(as.numeric(df$precedence %||% precedence)))) {
    rlang::abort("Trading-status `precedence` must contain whole numbers.", class = c("ledgr_fact_invalid_precedence", "ledgr_invalid_args"))
  }
  known <- ledgr_fact_knowledge_time(df, effective_from, knowledge, labels)
  knowledge_time <- known$knowledge_time
  supplied_id <- ledgr_fact_optional_character(df, "fact_id")
  supplied_supersedes <- ledgr_fact_optional_character(df, "supersedes_fact_id")

  rows <- data.frame(
    fact_id = character(nrow(df)),
    instrument_id = instrument_id,
    effective_from = effective_from,
    effective_to = effective_to,
    knowledge_time = knowledge_time,
    status = status,
    source = source,
    precedence = precedence,
    revision_id = ledgr_fact_optional_character(df, "revision_id"),
    supersedes_fact_id = supplied_supersedes,
    stringsAsFactors = FALSE
  )
  rows <- ledgr_fact_evidence(rows, df, knowledge, known$labels)
  rows$fact_id <- ledgr_fact_ids("trading_status", rows, supplied_id)
  rows$supersedes_fact_id <- ledgr_fact_status_link_ids(
    rows$supersedes_fact_id,
    supplied_id,
    source,
    rows$fact_id
  )
  rows <- ledgr_fact_deduplicate(rows, "trading_status")

  ledgr_fact_family_build(
    source_metadata = source_metadata,
    "trading_status",
    "instrument",
    rows,
    metadata = ledgr_fact_knowledge_metadata(knowledge)
  )
}

#' @rdname ledgr_facts
#' @export
ledgr_facts_lifetime <- function(df,
                                 knowledge = c("evidenced", "assume_effective"), source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  df <- ledgr_fact_data_frame(df, "lifetime")
  ledgr_fact_require_columns(df, c("instrument_id", "effective_from", "assertion"), "lifetime")
  instrument_id <- ledgr_fact_instrument_ids(df$instrument_id, allow_missing = FALSE)
  effective_from <- ledgr_fact_time(df$effective_from, "effective_from", allow_missing = FALSE)
  effective_to <- ledgr_fact_optional_time(df, "effective_to")
  labels <- ledgr_fact_civil_labels(
    df,
    c("effective_from", "effective_to", "knowledge_time")
  )
  ledgr_fact_check_exact_intervals(labels, effective_from, effective_to, "lifetime")
  assertion <- tolower(as.character(df$assertion))
  allowed <- c("known_active", "known_inactive", "unknown")
  if (anyNA(assertion) || any(!assertion %in% allowed)) {
    rlang::abort(
      sprintf("Lifetime `assertion` must be one of: %s.", paste(allowed, collapse = ", ")),
      class = c("ledgr_fact_invalid_lifetime", "ledgr_invalid_args")
    )
  }
  source <- ledgr_fact_source(df)
  known <- ledgr_fact_knowledge_time(df, effective_from, knowledge, labels)
  knowledge_time <- known$knowledge_time
  supplied_id <- ledgr_fact_optional_character(df, "fact_id")
  terminal_event <- ledgr_fact_optional_character(df, "terminal_event")

  rows <- data.frame(
    fact_id = character(nrow(df)),
    instrument_id = instrument_id,
    effective_from = effective_from,
    effective_to = effective_to,
    knowledge_time = knowledge_time,
    assertion = assertion,
    terminal_event = terminal_event,
    source = source,
    stringsAsFactors = FALSE
  )
  rows <- ledgr_fact_evidence(rows, df, knowledge, known$labels)
  rows$fact_id <- ledgr_fact_ids("lifetime", rows, supplied_id)
  rows <- ledgr_fact_deduplicate(rows, "lifetime")

  ledgr_fact_family_build(
    source_metadata = source_metadata,
    "lifetime",
    "instrument",
    rows,
    metadata = ledgr_fact_knowledge_metadata(knowledge)
  )
}

ledgr_equity_corporate_action_abort <- function(message,
                                                 subclass,
                                                 state = FALSE) {
  rlang::abort(
    message,
    class = c(
      subclass,
      if (isTRUE(state)) "ledgr_invalid_state" else "ledgr_invalid_args"
    )
  )
}

ledgr_validate_equity_corporate_action_rows <- function(rows,
                                                         state = FALSE,
                                                         clocks = TRUE) {
  required <- c(
    "fact_id", "subtype", "parent_instrument_id", "entitlement_time",
    "effective_time", "knowledge_time", "payment_time", "complete",
    "refusal_reason", "provenance_tier", "upstream_build_id",
    "bar_vintage_id", "gross_cash_per_parent_unit",
    "gross_cash_validated", "recipient_instrument_id",
    "recipient_identity_validated", "recipient_quantity_per_parent_unit",
    "recipient_quantity_validated"
  )
  missing <- setdiff(required, names(rows))
  if (length(missing) > 0L) {
    ledgr_equity_corporate_action_abort(
      sprintf(
        "Equity corporate-action rows are missing required field(s): %s.",
        paste(missing, collapse = ", ")
      ),
      "ledgr_fact_invalid_shape",
      state
    )
  }

  valid_code <- function(x) {
    !is.na(x) & grepl("^[a-z][a-z0-9_]*$", x)
  }
  if (anyNA(rows$fact_id) || any(!nzchar(rows$fact_id)) ||
      anyDuplicated(rows$fact_id)) {
    ledgr_equity_corporate_action_abort(
      "Equity corporate-action `fact_id` values must be non-empty and unique.",
      "ledgr_fact_identity_conflict",
      state
    )
  }
  if (any(!valid_code(rows$subtype))) {
    ledgr_equity_corporate_action_abort(
      "Equity corporate-action `subtype` must be a stable lower-snake-case code.",
      "ledgr_fact_invalid_subtype",
      state
    )
  }
  if (anyNA(rows$parent_instrument_id) ||
      any(!nzchar(rows$parent_instrument_id))) {
    ledgr_equity_corporate_action_abort(
      "Equity corporate-action parent identities must be non-empty strings.",
      "ledgr_fact_invalid_instrument",
      state
    )
  }

  logical_fields <- c(
    "complete", "gross_cash_validated", "recipient_identity_validated",
    "recipient_quantity_validated"
  )
  logical_ok <- vapply(logical_fields, function(field) {
    is.logical(rows[[field]]) && !anyNA(rows[[field]])
  }, logical(1))
  if (!all(logical_ok)) {
    ledgr_equity_corporate_action_abort(
      "Equity corporate-action completeness and validation flags must be logical.",
      "ledgr_fact_invalid_logical",
      state
    )
  }

  refusal <- as.character(rows$refusal_reason)
  has_refusal <- !is.na(refusal) & nzchar(refusal)
  invalid_reason <- has_refusal & !valid_code(refusal)
  if (any(rows$complete & has_refusal) ||
      any(!rows$complete & !has_refusal) || any(invalid_reason)) {
    ledgr_equity_corporate_action_abort(
      paste(
        "Complete corporate-action facts must have no refusal reason;",
        "incomplete facts require one stable lower-snake-case reason."
      ),
      "ledgr_fact_invalid_completeness",
      state
    )
  }

  allowed_tiers <- c("snapshot_bound", "upstream_vintage_bound")
  tier <- as.character(rows$provenance_tier)
  build <- as.character(rows$upstream_build_id)
  vintage <- as.character(rows$bar_vintage_id)
  has_build <- !is.na(build) & nzchar(build)
  has_vintage <- !is.na(vintage) & nzchar(vintage)
  weak <- tier == "snapshot_bound"
  strong <- tier == "upstream_vintage_bound"
  invalid_tier <- is.na(tier) | !tier %in% allowed_tiers |
    (weak & (has_build | has_vintage)) |
    (strong & (!has_build | !has_vintage))
  if (any(invalid_tier)) {
    ledgr_equity_corporate_action_abort(
      paste(
        "`snapshot_bound` facts omit upstream build and bar vintage;",
        "`upstream_vintage_bound` facts require both."
      ),
      "ledgr_fact_invalid_provenance_tier",
      state
    )
  }

  if (isTRUE(clocks)) ledgr_validate_equity_corporate_action_clocks(rows, state)

  check_term <- function(value, validated, label, valid_value) {
    present <- !is.na(value)
    if (any(present != validated) || any(present & !valid_value(value))) {
      ledgr_equity_corporate_action_abort(
        sprintf("Corporate-action term `%s` must be valid and independently validated.", label),
        "ledgr_fact_unvalidated_term",
        state
      )
    }
  }
  check_term(
    rows$gross_cash_per_parent_unit,
    rows$gross_cash_validated,
    "gross_cash_per_parent_unit",
    function(x) is.finite(x) & x >= 0
  )
  check_term(
    rows$recipient_instrument_id,
    rows$recipient_identity_validated,
    "recipient_instrument_id",
    function(x) nzchar(x)
  )
  check_term(
    rows$recipient_quantity_per_parent_unit,
    rows$recipient_quantity_validated,
    "recipient_quantity_per_parent_unit",
    function(x) is.finite(x) & x > 0
  )
  invisible(TRUE)
}

# Clock order on resolved instants. A constructor defers it to
# ledgr_fact_family_settle() so a civil date is never compared through a
# UTC-midnight stand-in.
ledgr_validate_equity_corporate_action_clocks <- function(rows, state = FALSE) {
  entitlement <- rows$entitlement_time
  effective <- rows$effective_time
  payment <- rows$payment_time
  bad_order <- (!is.na(entitlement) & !is.na(effective) &
    entitlement > effective) |
    (!is.na(effective) & !is.na(payment) & effective > payment) |
    (!is.na(entitlement) & !is.na(payment) & entitlement > payment)
  if (any(bad_order)) {
    ledgr_equity_corporate_action_abort(
      "Corporate-action clocks must preserve entitlement <= effective <= payment when supplied.",
      "ledgr_fact_invalid_clock_order",
      state
    )
  }
  invisible(TRUE)
}

# Cut 16 decisions (11) and (27), the one known-when-effective rule. A
# corporate-action row with an event clock and no knowledge clock is known
# when its event becomes effective; the event clock is the effective time,
# else the entitlement time. A POSIXct event is known at that instant. A
# Date event is a civil session label whose event edge is the session close
# (decision 12); its knowledge label is the same civil date, which civil
# resolution places at that session's declared open (decision 27). A
# supplied knowledge time, Date or POSIXct, is never replaced. `assumed`
# marks the filled rows, whose knowledge provenance reads assumed (Cut 17
# decision 6, register D1-F7).
ledgr_corporate_action_assumed_knowledge <- function(rows, labels) {
  event <- rows$effective_time
  event_label <- labels$effective_time
  from_entitlement <- is.na(event) & !is.na(rows$entitlement_time)
  event[from_entitlement] <- rows$entitlement_time[from_entitlement]
  event_label[from_entitlement] <- labels$entitlement_time[from_entitlement]
  assume <- is.na(rows$knowledge_time) & !is.na(event)
  knowledge_time <- rows$knowledge_time
  knowledge_time[assume] <- event[assume]
  knowledge_label <- labels$knowledge_time
  knowledge_label[assume] <- event_label[assume]
  list(knowledge_time = knowledge_time, knowledge_label = knowledge_label, assumed = assume)
}

ledgr_equity_corporate_action_optional_numeric <- function(df, field) {
  if (!field %in% names(df)) return(rep(NA_real_, nrow(df)))
  raw <- df[[field]]
  out <- suppressWarnings(as.numeric(raw))
  invalid <- !is.na(raw) & is.na(out)
  if (any(invalid)) {
    ledgr_equity_corporate_action_abort(
      sprintf("Corporate-action term `%s` must be numeric when supplied.", field),
      "ledgr_fact_unvalidated_term"
    )
  }
  out
}

ledgr_equity_corporate_action_validation_flag <- function(df, field) {
  if (!field %in% names(df)) return(rep(FALSE, nrow(df)))
  ledgr_fact_logical(df[[field]], field)
}

#' @rdname ledgr_facts
#' @export
ledgr_facts_equity_corporate_actions <- function(df, source_metadata = NULL) {
  df <- ledgr_fact_data_frame(df, "equity corporate actions")
  ledgr_fact_require_columns(
    df,
    c("subtype", "parent_instrument_id", "complete", "provenance_tier"),
    "equity corporate actions"
  )
  source <- ledgr_fact_source(df)
  labels <- ledgr_fact_civil_labels(
    df,
    c(
      "entitlement_time", "effective_time", "knowledge_time",
      "payment_time"
    )
  )
  rows <- data.frame(
    fact_id = rep("", nrow(df)),
    subtype = tolower(enc2utf8(as.character(df$subtype))),
    parent_instrument_id = ledgr_fact_instrument_ids(
      df$parent_instrument_id,
      allow_missing = FALSE
    ),
    entitlement_time = ledgr_fact_optional_time(df, "entitlement_time"),
    effective_time = ledgr_fact_optional_time(df, "effective_time"),
    knowledge_time = ledgr_fact_optional_time(df, "knowledge_time"),
    payment_time = ledgr_fact_optional_time(df, "payment_time"),
    complete = ledgr_fact_logical(df$complete, "complete"),
    refusal_reason = ledgr_fact_optional_character(df, "refusal_reason"),
    provenance_tier = tolower(enc2utf8(as.character(df$provenance_tier))),
    upstream_build_id = ledgr_fact_optional_character(df, "upstream_build_id"),
    bar_vintage_id = ledgr_fact_optional_character(df, "bar_vintage_id"),
    gross_cash_per_parent_unit =
      ledgr_equity_corporate_action_optional_numeric(
        df,
        "gross_cash_per_parent_unit"
      ),
    gross_cash_validated = ledgr_equity_corporate_action_validation_flag(
      df,
      "gross_cash_validated"
    ),
    recipient_instrument_id = ledgr_fact_optional_character(
      df,
      "recipient_instrument_id"
    ),
    recipient_identity_validated =
      ledgr_equity_corporate_action_validation_flag(
        df,
        "recipient_identity_validated"
      ),
    recipient_quantity_per_parent_unit =
      ledgr_equity_corporate_action_optional_numeric(
        df,
        "recipient_quantity_per_parent_unit"
      ),
    recipient_quantity_validated =
      ledgr_equity_corporate_action_validation_flag(
        df,
        "recipient_quantity_validated"
      ),
    source = source,
    stringsAsFactors = FALSE
  )
  known <- ledgr_corporate_action_assumed_knowledge(rows, labels)
  rows$knowledge_time <- known$knowledge_time
  labels$knowledge_time <- known$knowledge_label
  # One knowledge label per row, computed once as a vector: a filled
  # knowledge time is assumed, a supplied one stays evidenced.
  rows <- ledgr_fact_evidence(rows, df,
    ifelse(known$assumed, "assumed", "evidenced"), labels,
    ifelse(known$assumed, "knowledge_assume_effective", NA_character_))
  supplied_id <- ledgr_fact_optional_character(df, "fact_id")
  rows$fact_id <- ledgr_fact_ids(
    "equity_corporate_actions",
    rows,
    supplied_id
  )
  ledgr_validate_equity_corporate_action_rows(rows, clocks = FALSE)

  ledgr_fact_family_build(
    source_metadata = source_metadata,
    "equity_corporate_actions",
    "equity",
    rows,
    metadata = c(
      list(
        contract = "vendor_neutral_normalized_terms_v1",
        provenance_tiers = sort(unique(rows$provenance_tier), method = "radix")
      ),
      # A family with any assumed knowledge time is disclosed as assumption
      # backed; an all-evidenced family keeps its metadata unchanged.
      if (any(known$assumed)) ledgr_fact_knowledge_metadata("assume_effective")
    )
  )
}

#' @rdname ledgr_facts
#' @export
ledgr_facts_sessions <- function(df,
                                 venue_id,
                                 knowledge = c("evidenced", "assume_effective"),
                                 timezone = "UTC", source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  venue_id <- ledgr_fact_scalar_id(venue_id, "venue_id")
  timezone <- ledgr_fact_timezone(timezone)
  df <- ledgr_fact_data_frame(df, "sessions")
  ledgr_fact_require_columns(
    df,
    c("session_date", "status", "session_open", "session_close"),
    "sessions"
  )
  session_date <- ledgr_fact_dates(df$session_date)
  if (anyDuplicated(session_date)) {
    rlang::abort("Session calendar contains duplicate `session_date` values.", class = c("ledgr_session_invalid", "ledgr_invalid_args"))
  }
  expected_dates <- seq(min(session_date), max(session_date), by = "day")
  missing_dates <- setdiff(as.character(expected_dates), as.character(session_date))
  if (length(missing_dates) > 0L) {
    rlang::abort(
      sprintf("Session calendar is incomplete; missing civil date(s): %s.", paste(missing_dates, collapse = ", ")),
      class = c("ledgr_session_coverage_incomplete", "ledgr_session_invalid", "ledgr_invalid_args"),
      missing_dates = missing_dates
    )
  }
  status <- tolower(as.character(df$status))
  if (anyNA(status) || any(!status %in% c("open", "closed"))) {
    rlang::abort("Session `status` must be `open` or `closed`.", class = c("ledgr_session_invalid", "ledgr_invalid_args"))
  }
  session_open <- ledgr_session_times(df$session_open, session_date, timezone, "session_open")
  session_close <- ledgr_session_times(df$session_close, session_date, timezone, "session_close")
  is_open <- status == "open"
  if (any(is_open & (is.na(session_open) | is.na(session_close))) ||
      any(!is_open & (!is.na(session_open) | !is.na(session_close)))) {
    rlang::abort(
      "Open sessions require open/close times and closed sessions require both times to be missing.",
      class = c("ledgr_session_invalid", "ledgr_invalid_args")
    )
  }
  if (any(is_open & session_open >= session_close, na.rm = TRUE)) {
    rlang::abort("Every session open must precede its close.", class = c("ledgr_session_invalid", "ledgr_invalid_args"))
  }
  # POSIXct instants are taken as given, so they are checked against their
  # session_date in the venue zone; two sessions sharing an instant (a shifted
  # vendor row) would make one pulse two sessions.
  if (anyDuplicated(session_open[is_open]) || anyDuplicated(session_close[is_open])) {
    rlang::abort(
      "Open sessions must not share a session open or close instant.",
      class = c("ledgr_session_instant_duplicate", "ledgr_session_invalid", "ledgr_invalid_args")
    )
  }
  local_date <- function(x) format(x[is_open], "%Y-%m-%d", tz = timezone)
  off_date <- local_date(session_open) != as.character(session_date[is_open]) |
    local_date(session_close) != as.character(session_date[is_open])
  if (any(off_date)) {
    rlang::abort(
      sprintf(
        "Session open and close must fall on their session_date in %s; off-date session(s): %s.",
        timezone,
        paste(utils::head(as.character(session_date[is_open][off_date]), 5L), collapse = ", ")
      ),
      class = c("ledgr_session_instant_off_date", "ledgr_session_invalid", "ledgr_invalid_args")
    )
  }
  effective_from <- ledgr_session_times(
    rep("00:00:00", length(session_date)),
    session_date,
    timezone,
    "session_date boundary"
  )
  effective_to <- ledgr_session_times(
    rep("00:00:00", length(session_date)),
    session_date + 1,
    timezone,
    "next session_date boundary"
  )
  knowledge_time <- ledgr_fact_knowledge_time(df, effective_from, knowledge)$knowledge_time
  late <- ifelse(is_open, knowledge_time > session_open, knowledge_time > effective_from)
  late[is.na(late)] <- TRUE
  if (any(late)) {
    rlang::abort(
      "Session knowledge is late: open sessions must be knowable by open and closures before the civil day starts.",
      class = c("ledgr_session_knowledge_late", "ledgr_session_invalid", "ledgr_invalid_args")
    )
  }
  source <- ledgr_fact_source(df)
  rows <- data.frame(
    venue_id = rep(venue_id, nrow(df)),
    session_date = session_date,
    effective_from = effective_from,
    effective_to = effective_to,
    knowledge_time = knowledge_time,
    status = status,
    session_open = session_open,
    session_close = session_close,
    source = source,
    stringsAsFactors = FALSE
  )
  rows <- ledgr_fact_evidence(rows, df, knowledge)
  rows <- rows[order(rows$session_date), , drop = FALSE]
  rownames(rows) <- NULL
  ledgr_new_fact_family(
    source_metadata = source_metadata,
    "sessions",
    venue_id,
    rows,
    metadata = c(list(
      venue_id = venue_id,
      calendar_id = venue_id,
      timezone = timezone,
      coverage_start = as.character(min(session_date)),
      coverage_end = as.character(max(session_date))
    ), ledgr_fact_knowledge_metadata(knowledge))
  )
}

#' Build session facts from an explicit qlcal calendar
#'
#' Materializes an inclusive civil-date schedule from an explicit qlcal
#' calendar object, then delegates normalization and local-time validation to
#' [ledgr_facts_sessions()]. The qlcal object is never retained.
#'
#' @param calendar An explicit calendar object returned by
#'   `qlcal::getCalendar()`.
#' @param from,to Inclusive civil `Date` bounds.
#' @param venue_id A non-empty venue identifier.
#' @param timezone An IANA timezone for the declared session hours.
#' @param session_open,session_close Local `HH:MM:SS` times used on business
#'   days.
#' @param knowledge Either `"evidenced"` or `"assume_effective"`.
#' @param knowledge_time An optional full UTC instant applied to generated
#'   rows. It is required with evidenced knowledge.
#' @param overrides Optional complete replacement rows with `session_date`,
#'   `status`, `session_open`, and `session_close`.
#' @param source Schedule source. Required for evidenced schedules.
#'   Defaults to `"qlcal"` for assumed knowledge.
#' @param source_text Optional verbatim character note.
#' @param source_metadata_id Optional character key into `source_metadata`.
#' @param source_metadata Shared records as in [ledgr_facts()]. Overrides
#'   inherit omitted source fields. An explicit missing note or link clears
#'   that field for the date. Use blank or missing times for closures.
#'
#' @return A `ledgr_facts_sessions` fact-family object whose materialized rows
#'   no longer depend on qlcal.
#' @section Errors:
#' Missing qlcal raises `ledgr_missing_package`. Invalid calendar objects or
#' overrides raise `ledgr_session_adapter_invalid`.
#' @export
ledgr_facts_sessions_qlcal <- function(calendar,
                                       from,
                                       to,
                                       venue_id,
                                       timezone,
                                       session_open,
                                       session_close,
                                       knowledge = c("assume_effective", "evidenced"),
                                       knowledge_time = NULL,
                                       overrides = NULL,
                                       source = NULL, source_text = NA_character_,
                                       source_metadata_id = NA_character_, source_metadata = NULL) {
  knowledge <- match.arg(knowledge)
  if (!requireNamespace("qlcal", quietly = TRUE)) {
    rlang::abort(
      "Package `qlcal` is required; install it with install.packages(\"qlcal\").",
      class = c("ledgr_missing_package", "ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  if (is.character(calendar) || !inherits(calendar, "qlcalendar")) {
    rlang::abort(
      "`calendar` must be an explicit object returned by `qlcal::getCalendar()`.",
      class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  from <- ledgr_fact_date_scalar(from, "from")
  to <- ledgr_fact_date_scalar(to, "to")
  if (to < from) {
    rlang::abort(
      "`to` must be on or after `from`.",
      class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  venue_id <- ledgr_fact_scalar_id(venue_id, "venue_id")
  timezone <- ledgr_fact_timezone(timezone)
  session_open <- ledgr_session_hour(session_open, "session_open")
  session_close <- ledgr_session_hour(session_close, "session_close")
  if (is.null(source) && knowledge == "assume_effective") source <- "qlcal"
  if (!is.character(source) || length(source) != 1L || is.na(source) || !nzchar(trimws(source)) ||
      !is.character(source_text) || length(source_text) != 1L ||
      !is.character(source_metadata_id) || length(source_metadata_id) != 1L) {
    rlang::abort("Supply a scalar schedule source and optional text and link.",
                 class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args"))
  }
  if (is.null(knowledge_time)) {
    if (identical(knowledge, "evidenced")) {
      rlang::abort(
        "Evidenced generated schedules require `knowledge_time`.",
        class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
      )
    }
    knowledge_value <- NULL
  } else {
    knowledge_value <- ledgr_fact_time(knowledge_time, "knowledge_time", allow_missing = FALSE)
    if (length(knowledge_value) != 1L) {
      rlang::abort(
        "`knowledge_time` must be NULL or one full UTC instant.",
        class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
      )
    }
  }

  dates <- seq(from, to, by = "day")
  business <- tryCatch(
    qlcal::isBusinessDay(dates, xp = calendar),
    error = function(error) {
      rlang::abort(
        "`calendar` is not a usable qlcal calendar object.",
        class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args"),
        parent = error
      )
    }
  )
  rows <- data.frame(
    session_date = dates,
    status = ifelse(business, "open", "closed"),
    session_open = ifelse(business, session_open, NA_character_),
    session_close = ifelse(business, session_close, NA_character_),
    knowledge_time = as.POSIXct(
      rep(if (is.null(knowledge_value)) NA_real_ else as.numeric(knowledge_value), length(dates)),
      origin = "1970-01-01",
      tz = "UTC"
    ),
    source = rep(source, length(dates)),
    stringsAsFactors = FALSE
  )
  rows$source_text <- source_text
  rows$source_metadata_id <- source_metadata_id
  normalized_overrides <- ledgr_session_adapter_overrides(
    overrides, dates, knowledge_value, source, source_text, source_metadata_id)
  if (nrow(normalized_overrides)) {
    normalized_overrides$venue_id <- venue_id
    normalized_overrides <- normalized_overrides[order(normalized_overrides$session_date),
      names(ledgr_snapshot_layout$snapshot_session_overrides), drop = FALSE]
    rownames(normalized_overrides) <- NULL
  } else normalized_overrides <- ledgr_native_empty(ledgr_snapshot_layout$snapshot_session_overrides)
  if (nrow(normalized_overrides) > 0L) {
    replace_at <- match(normalized_overrides$session_date, rows$session_date)
    for (field in intersect(names(rows), names(normalized_overrides))) {
      rows[[field]][replace_at] <- normalized_overrides[[field]]
    }
  }

  # Validate the effective rows with the same session constructor. The
  # complete owner (including a fully overridden schedule) binds links below.
  effective <- rows
  effective$source_metadata_id <- NULL
  family <- ledgr_facts_sessions(effective, venue_id, knowledge, timezone)
  family$rows$source_metadata_id <- rows$source_metadata_id
  metadata <- c(family$metadata, list(
    schedule_basis = "generated",
    provider = "qlcal",
    provider_version = as.character(utils::packageVersion("qlcal")),
    calendar_name = as.character(qlcal::getName(xp = calendar)),
    adapter_normalization_version = 1L,
    declared_session_open = session_open,
    declared_session_close = session_close,
    overrides = normalized_overrides, schedule_source = source,
    schedule_source_text = source_text, schedule_source_metadata_id = source_metadata_id
  ))
  metadata$calendar_id <- as.character(qlcal::getId(xp = calendar))
  ledgr_new_fact_family(
    family$family,
    family$scope_id,
    family$rows,
    family$headers,
    metadata, source_metadata = source_metadata
  )
}

#' @rdname ledgr_facts
#' @export
ledgr_facts <- function(...) {
  families <- list(...)
  if (length(families) == 0L) {
    rlang::abort("`ledgr_facts()` requires at least one fact family.", class = c("ledgr_invalid_facts", "ledgr_invalid_args"))
  }
  valid <- vapply(families, inherits, logical(1), "ledgr_fact_family")
  if (!all(valid)) {
    rlang::abort("Every input to `ledgr_facts()` must be a ledgr fact-family object.", class = c("ledgr_invalid_facts", "ledgr_invalid_args"))
  }
  ledgr_check_families(families)
  keys <- vapply(families, function(x) paste(x$family, x$scope_id, sep = ":"), character(1))
  if (anyDuplicated(keys)) {
    rlang::abort(
      sprintf("Fact family scopes must be unique: %s.", paste(unique(keys[duplicated(keys)]), collapse = ", ")),
      class = c("ledgr_duplicate_fact_family", "ledgr_invalid_facts", "ledgr_invalid_args")
    )
  }
  ord <- order(keys, method = "radix")
  families <- unname(families[ord])
  families <- ledgr_fact_resolve_civil_families(families)
  bundle_hash <- ledgr_bundle_hash(families)
  structure(
    list(
      schema_version = ledgr_fact_schema_version,
      families = families,
      bundle_hash = bundle_hash
    ),
    class = c("ledgr_facts", "list")
  )
}

# Civil labels of the Date-valued `fields` of `df`: one character vector per
# field, NA where the field is absent or not a Date. Each distinct date is
# formatted once.
ledgr_fact_civil_labels <- function(df, fields) {
  count <- nrow(df)
  # Iterates the fixed clock-field vocabulary, not rows.
  labels <- lapply(fields, function(field) {
    value <- if (field %in% names(df)) df[[field]] else NULL
    if (is.null(value) || !inherits(value, "Date") || inherits(value, "POSIXt")) {
      return(rep(NA_character_, count))
    }
    distinct <- unique(value)
    as.character(distinct)[match(value, distinct)]
  })
  names(labels) <- fields
  labels
}


# Resolves every family that still holds civil labels against the bundle's
# declared open sessions, then validates and orders that family on the
# resolved instants and rehashes it. A family without pending labels,
# including one resolved by an earlier bundle, is returned untouched with its
# own hash, so an edit to it is refused by ledgr_facts_assert() whatever else
# the bundle holds. Every family resolution reads is checked first, the
# families about to be rehashed and the session families whose instants they
# take, so resolution never launders an edit made after construction (close
# review 45 F2).
ledgr_fact_resolve_civil_families <- function(families) {
  # Iterates the bundle's fact families, not rows.
  pending <- vapply(families, function(family) {
    ledgr_fact_frame_pending_civil(family$rows) ||
      ledgr_fact_frame_pending_civil(family$headers)
  }, logical(1))
  if (!any(pending)) return(families)
  sessions <- ledgr_fact_civil_sessions(families)
  for (i in which(pending)) {
    family <- families[[i]]
    rows <- ledgr_fact_resolve_civil_frame(family$rows, sessions)
    headers <- ledgr_fact_resolve_civil_frame(family$headers, sessions)
    settled <- ledgr_fact_family_settle(
      family$family,
      rows,
      headers,
      family$metadata,
      intervals = TRUE
    )
    families[[i]] <- ledgr_new_fact_family(
      family$family,
      family$scope_id,
      settled$rows,
      settled$headers,
      family$metadata
    )
  }
  families
}

# Every declared open session in the bundle, prepared once: its civil date,
# open and close instants, how many open sessions share that date, and the
# resolved evidence for each edge (calendar, civil date, instant, zone and
# venue) encoded once per session. Rows read it by session index.
ledgr_fact_civil_sessions <- function(families) {
  # Iterates the bundle's session families (one per venue), not rows.
  frames <- lapply(families, function(family) {
    if (!identical(family$family, "sessions")) return(NULL)
    rows <- family$rows[family$rows$status == "open", , drop = FALSE]
    count <- nrow(rows)
    data.frame(
      civil_date = as.character(rows$session_date),
      session_open = rows$session_open,
      session_close = rows$session_close,
      venue_id = as.character(rows$venue_id),
      timezone = rep(family$metadata$timezone %||% "UTC", count),
      calendar_id = rep(
        family$metadata$calendar_id %||% family$scope_id,
        count
      ),
      stringsAsFactors = FALSE
    )
  })
  frames <- Filter(Negate(is.null), frames)
  table <- if (length(frames) == 0L) NULL else do.call(rbind, frames)
  if (is.null(table) || nrow(table) == 0L) {
    return(list(civil_date = character(), date_count = integer()))
  }
  key <- match(table$civil_date, unique(table$civil_date))
  table$date_count <- tabulate(key)[key]
  table
}

ledgr_fact_resolve_civil_frame <- function(frame, sessions) {
  if (is.null(frame)) return(NULL)
  for (field in ledgr_civil_fields(frame)) {
    date <- frame[[paste0(field, "_civil_date")]]
    has <- !is.na(date) & is.na(frame[[paste0(field, "_venue_id")]])
    if (any(has)) {
      civil <- as.character(date[has])
      session <- match(civil, sessions$civil_date)
      match_count <- sessions$date_count[session]
      match_count[is.na(match_count)] <- 0L
      invalid <- which(match_count != 1L)
      if (length(invalid) > 0L) {
        first <- invalid[[1L]]
        rlang::abort(
          sprintf(
            "Fact `%s` Date %s must resolve to exactly one declared open session; found %d.",
            field, civil[[first]], match_count[[first]]
          ),
          class = c(
            "ledgr_fact_civil_date_unresolved",
            "ledgr_invalid_facts",
            "ledgr_invalid_args"
          ),
          field = field,
          civil_date = civil[[first]],
          match_count = match_count[[first]]
        )
      }
      row_index <- which(has)
      # Event clocks name the session close (Cut 16 decision 12); starts,
      # ends and knowledge name the session open.
      if (field %in% c("entitlement_time", "effective_time", "payment_time")) {
        frame[[field]][row_index] <- sessions$session_close[session]
      } else {
        frame[[field]][row_index] <- sessions$session_open[session]
      }
      for (suffix in c("calendar_id", "timezone", "venue_id")) {
        frame[[paste0(field, "_", suffix)]][row_index] <- sessions[[suffix]][session]
      }
    }
  }
  frame
}

# Validates and orders one fact family on resolved instants. A constructor
# calls it when no civil label awaits resolution (POSIXct input is already
# exact); ledgr_facts() calls it once the bundle's sessions have resolved the
# family's labels. It is the only place a family's time comparisons run and
# its row order is fixed, so neither ever reads a UTC-midnight stand-in for a
# civil date.
ledgr_fact_family_settle <- function(family,
                                     rows,
                                     headers,
                                     metadata,
                                     intervals = TRUE) {
  if (identical(family, "membership")) {
    if (identical(metadata$shape, "snapshots")) {
      # Snapshot rows are open, member-only assertions: interval and
      # opposing-state validation cannot fire on them.
      if (!is.null(headers) && nrow(headers) > 0L) {
        headers <- headers[order(
          headers$effective_from,
          headers$knowledge_time,
          headers$set_id,
          na.last = TRUE,
          method = "radix"
        ), , drop = FALSE]
      }
      rows <- rows[order(
        rows$effective_from,
        rows$set_id,
        rows$instrument_id,
        method = "radix"
      ), , drop = FALSE]
      ledgr_fact_validate_membership_ties(headers, rows)
    } else {
      if (isTRUE(intervals)) {
        ledgr_fact_validate_intervals(
          rows$effective_from,
          rows$effective_to,
          "membership intervals"
        )
      }
      ledgr_fact_validate_membership_conflicts(rows)
      rows <- rows[order(
        rows$universe_id,
        rows$instrument_id,
        rows$effective_from,
        rows$fact_id,
        method = "radix"
      ), , drop = FALSE]
    }
  } else if (identical(family, "trading_status")) {
    ledgr_fact_validate_status_rows(rows, intervals = intervals)
    rows <- rows[order(
      rows$instrument_id,
      rows$effective_from,
      -rows$precedence,
      rows$source,
      rows$fact_id,
      method = "radix"
    ), , drop = FALSE]
  } else if (identical(family, "lifetime")) {
    if (isTRUE(intervals)) {
      ledgr_fact_validate_intervals(
        rows$effective_from,
        rows$effective_to,
        "lifetime"
      )
    }
    ledgr_fact_validate_lifetime_conflicts(rows)
    rows <- rows[order(
      rows$instrument_id,
      rows$effective_from,
      rows$source,
      rows$fact_id,
      method = "radix"
    ), , drop = FALSE]
  } else if (identical(family, "equity_corporate_actions")) {
    ledgr_validate_equity_corporate_action_clocks(rows)
    rows <- rows[order(
      rows$parent_instrument_id,
      rows$entitlement_time,
      rows$effective_time,
      rows$fact_id
    ), , drop = FALSE]
  }
  rownames(rows) <- NULL
  if (!is.null(headers)) rownames(headers) <- NULL
  list(rows = rows, headers = headers)
}

# A constructor's last step: settle the family now when nothing awaits civil
# resolution, otherwise leave validation and order to ledgr_facts(). Such a
# family has exact interval bounds, which the constructor already checked
# (ledgr_fact_check_exact_intervals()) where the accepted refusal order puts
# that check, ahead of identity conflicts.
ledgr_fact_family_build <- function(family,
                                    scope_id,
                                    rows,
                                    headers = NULL,
                                    metadata = list(), source_metadata = NULL) {
  if (!ledgr_fact_frame_pending_civil(rows) &&
      !ledgr_fact_frame_pending_civil(headers)) {
    settled <- ledgr_fact_family_settle(
      family,
      rows,
      headers,
      metadata,
      intervals = FALSE
    )
    rows <- settled$rows
    headers <- settled$headers
  }
  ledgr_new_fact_family(family, scope_id, rows, headers, metadata, source_metadata)
}

#' Validate point-in-time facts without writing
#'
#' Produces a source-aware dry-run report. Accepted rows, retained runtime
#' conflicts, rejected rows, quarantine candidates, and audit-only facts stay
#' distinct. This function never creates or modifies a snapshot. A membership,
#' trading-status or lifetime row reported `audit_only` with reason
#' `knowledge_time_missing` is sealed, but availability preparation then
#' refuses it with `ledgr_fact_knowledge_missing`.
#'
#' @param facts A `ledgr_facts` bundle.
#' @param bars_df Bars intended for [ledgr_snapshot_from_df()].
#' @param instruments_df Optional instrument master intended for the snapshot.
#' @param invalid_observations Either `"error"` or `"quarantine"`.
#' @return A `ledgr_facts_report` object with `summary`, `facts`, and
#'   `observations` tibbles plus a logical `can_seal` field.
#' @section Articles:
#' Point-in-time universe workflow:
#' `vignette("survivorship-bias", package = "ledgr")`
#' `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' @section Errors:
#' Invalid or mutated bundles raise `ledgr_invalid_facts`. Snapshot creation
#' raises `ledgr_availability_validation_failed` with this report attached when
#' accepted input cannot be sealed.
#' @examples
#' sessions <- data.frame(
#'   session_date = as.Date("2020-01-01") + 0:1,
#'   status = c("closed", "open"),
#'   session_open = c(NA, "09:30:00"),
#'   session_close = c(NA, "16:00:00"),
#'   knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")
#' )
#' facts <- ledgr_facts(ledgr_facts_sessions(sessions, "example", timezone = "UTC"))
#' bars <- data.frame(
#'   instrument_id = "AAA",
#'   ts_utc = as.Date("2020-01-02"),
#'   open = 10, high = 11, low = 9, close = 10
#' )
#' ledgr_facts_validate(facts, bars)
#' @export
ledgr_facts_validate <- function(facts,
                                 bars_df,
                                 instruments_df = NULL,
                                 invalid_observations = c("error", "quarantine")) {
  invalid_observations <- match.arg(invalid_observations)
  facts <- ledgr_facts_assert(facts)
  report <- ledgr_availability_validate_inputs(facts, bars_df, instruments_df, invalid_observations)
  report$prepared_bars <- NULL
  report$prepared_instruments <- NULL
  report$quarantine_rows <- NULL
  report$off_session_rows <- NULL
  structure(report, class = c("ledgr_facts_report", "list"))
}

#' @export
print.ledgr_fact_family <- function(x, ...) {
  cat("ledgr fact family\n")
  cat("Family: ", x$family, "\n", sep = "")
  cat("Scope:  ", x$scope_id, "\n", sep = "")
  cat("Rows:   ", nrow(x$rows), "\n", sep = "")
  if (identical(x$family, "membership") && nrow(x$headers) > 0L) {
    composition <- if (all(x$headers$complete)) {
      "complete replacement lists"
    } else if (!any(x$headers$complete)) {
      "partial assertions"
    } else {
      "mixed complete replacements and partial assertions"
    }
    cat("Sets:   ", composition, "\n", sep = "")
  }
  invisible(x)
}

#' @export
print.ledgr_facts <- function(x, ...) {
  x <- ledgr_facts_assert(x)
  cat("ledgr facts\n")
  cat("Families: ", length(x$families), "\n", sep = "")
  for (family in x$families) {
    cat("- ", family$family, " [", family$scope_id, "]: ", nrow(family$rows), " row(s)\n", sep = "")
  }
  invisible(x)
}

#' @export
print.ledgr_facts_report <- function(x, ...) {
  cat("ledgr facts validation\n")
  cat("Can seal: ", if (isTRUE(x$can_seal)) "yes" else "no", "\n", sep = "")
  print(x$summary)
  invisible(x)
}

ledgr_new_fact_family <- function(family, scope_id, rows, headers = NULL, metadata = list(),
                                  source_metadata = NULL) {
  if (!is.null(source_metadata)) {
    sources <- ledgr_source_dictionary(source_metadata)
    if (nrow(sources)) metadata$source_metadata <- sources
  }
  rows <- rows[names(ledgr_snapshot_layout[[paste0("snapshot_", family)]])]
  if (!is.null(headers)) headers <- headers[names(ledgr_snapshot_layout$snapshot_membership_sets)]
  rows$civil_time <- ledgr_civil_view(rows)
  if (!is.null(headers)) headers$civil_time <- ledgr_civil_view(headers)
  fact_hash <- ledgr_fact_family_hash(family, scope_id, rows, headers, metadata)
  structure(
    list(
      schema_version = ledgr_fact_schema_version,
      family = family,
      scope_id = scope_id,
      metadata = metadata,
      rows = rows,
      headers = headers,
      fact_hash = fact_hash
    ),
    class = c(paste0("ledgr_facts_", family), "ledgr_fact_family", "list")
  )
}

ledgr_facts_assert <- function(x) {
  if (!inherits(x, "ledgr_facts") || !is.list(x) ||
      !identical(x[["schema_version"]], ledgr_fact_schema_version) ||
      !identical(names(x), c("schema_version", "families", "bundle_hash")) ||
      !is.list(x$families) || length(x$families) == 0L ||
      !all(vapply(x$families, inherits, logical(1), "ledgr_fact_family"))) {
    rlang::abort("`facts` must be an untampered ledgr_facts object.", class = c("ledgr_invalid_facts", "ledgr_invalid_args"))
  }
  ledgr_check_families(x$families)
  keys <- vapply(x$families, function(f) paste(f$family, f$scope_id, sep = ":"), "")
  if (anyDuplicated(keys) || !identical(order(keys, method = "radix"), seq_along(keys)) ||
      !identical(x[["bundle_hash"]], ledgr_bundle_hash(x$families))) {
    rlang::abort("`facts` must be an untampered ledgr_facts object.", class = c("ledgr_invalid_facts", "ledgr_invalid_args"))
  }
  x
}

# One integrity rule for a fact family: its recorded hash equals the hash of
# its current family, scope, rows, headers and metadata.
ledgr_fact_family_intact <- function(family) {
  tryCatch({
    if (!identical(names(family), c("schema_version", "family", "scope_id", "metadata",
                                     "rows", "headers", "fact_hash"))) return(FALSE)
    f <- family$family
    meta <- family$metadata
    scope <- family$scope_id
    if (!identical(class(family), c(paste0("ledgr_facts_", f), "ledgr_fact_family", "list")) ||
        !f %in% c("membership", "trading_status", "lifetime", "equity_corporate_actions", "sessions") ||
        !is.character(scope) || length(scope) != 1L || is.na(scope) || !nzchar(trimws(scope))) return(FALSE)
    valid_frame <- function(x, layout) {
      if (!is.data.frame(x)) return(FALSE)
      civil <- ledgr_civil_view(x)
      identical(names(x), c(names(layout), if (!is.null(civil)) "civil_time")) &&
        identical(x[["civil_time"]], civil) &&
        all(vapply(names(layout), function(key) {
          field <- x[[key]]
          switch(layout[[key]], t = inherits(field, "POSIXct"), d = inherits(field, "Date"),
            n = is.double(field) && !is.object(field), s = is.character(field),
            i = is.integer(field) && !is.object(field), l = is.logical(field))
        }, TRUE))
    }
    if (!valid_frame(family$rows, ledgr_snapshot_layout[[paste0("snapshot_", f)]]) ||
        !(if (f == "membership") valid_frame(family$headers, ledgr_snapshot_layout$snapshot_membership_sets)
          else is.null(family$headers))) return(FALSE)
    header <- ledgr_family_header(f, scope, meta)
    expected <- ledgr_header_metadata(header, overrides = meta[["overrides"]])
    if (!is.null(header$schedule_basis) && !is.na(header$schedule_basis)) {
      for (key in c("schedule_source_text", "schedule_source_metadata_id")) expected[[key]] <- header[[key]]
    }
    sources <- meta[["source_metadata"]]
    if (!is.null(sources) && nrow(sources)) expected$source_metadata <- ledgr_source_dictionary(sources)
    !anyDuplicated(names(meta)) && setequal(names(meta), names(expected)) &&
      identical(meta[names(expected)], expected) &&
      identical(family$fact_hash, ledgr_fact_family_hash(f, scope, family$rows, family$headers, meta))
  }, ledgr_snapshot_hash_engine_incompatible = function(e) stop(e),
     duckdb_error = function(e) stop(e), error = function(e) FALSE)
}

ledgr_facts_validated <- function(x) {
  structure(
    list(facts = ledgr_facts_assert(x)),
    class = "ledgr_validated_facts"
  )
}

ledgr_facts_unwrap_validated <- function(x) {
  if (inherits(x, "ledgr_validated_facts")) return(x$facts)
  ledgr_facts_assert(x)
}

ledgr_fact_time_tokens_distinct <- function(x) {
  out <- rep(NA_character_, length(x))
  keep <- !is.na(x)
  if (!any(keep)) return(out)
  values <- x[keep]
  distinct <- unique(values)
  tokens <- ledgr_fact_time_token(distinct)
  out[keep] <- tokens[match(values, distinct)]
  out
}

ledgr_fact_data_frame <- function(df, label) {
  if (!is.data.frame(df) || nrow(df) == 0L) {
    rlang::abort(sprintf("%s input must be a non-empty data frame.", label), class = c("ledgr_fact_invalid_shape", "ledgr_invalid_args"))
  }
  ledgr_evidence_input(df)
  as.data.frame(df, stringsAsFactors = FALSE)
}

ledgr_fact_require_columns <- function(df, required, label) {
  missing <- setdiff(required, names(df))
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf("%s input is missing required column(s): %s.", label, paste(missing, collapse = ", ")),
      class = c("ledgr_fact_invalid_shape", "ledgr_invalid_args"),
      missing_columns = missing
    )
  }
  invisible(TRUE)
}

ledgr_fact_scalar_id <- function(x, arg) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x))) {
    rlang::abort(sprintf("`%s` must be a non-empty character scalar.", arg), class = c("ledgr_fact_invalid_id", "ledgr_invalid_args"))
  }
  enc2utf8(as.character(x))
}

ledgr_fact_instrument_ids <- function(x, allow_missing) {
  out <- enc2utf8(as.character(x))
  missing <- is.na(x) | is.na(out) | !nzchar(trimws(out))
  if (!isTRUE(allow_missing) && any(missing)) {
    rlang::abort("Fact `instrument_id` values must be non-empty strings.", class = c("ledgr_fact_invalid_instrument", "ledgr_invalid_args"))
  }
  out[missing] <- NA_character_
  out
}

ledgr_fact_time <- function(x, field, allow_missing = TRUE) {
  if (inherits(x, "Date") && !inherits(x, "POSIXt")) {
    out <- as.POSIXct(x, tz = "UTC")
  } else if (inherits(x, "POSIXt")) {
    out <- as.POSIXct(x, tz = "UTC")
  } else {
    raw <- as.character(x)
    raw[raw == ""] <- NA_character_
    out <- as.POSIXct(raw, tz = "UTC", tryFormats = c(
      "%Y-%m-%dT%H:%M:%SZ", "%Y-%m-%dT%H:%M:%S", "%Y-%m-%d %H:%M:%S", "%Y-%m-%d"
    ))
  }
  if (!isTRUE(allow_missing) && anyNA(out)) {
    rlang::abort(sprintf("Fact `%s` must contain valid timestamps.", field), class = c("ledgr_fact_invalid_time", "ledgr_invalid_args"))
  }
  if (any(!is.na(out))) {
    out[!is.na(out)] <- ledgr_assert_whole_second_utc(
      out[!is.na(out)],
      label = paste0("fact `", field, "`"),
      class = c("ledgr_fact_invalid_time", "ledgr_invalid_args")
    )
  }
  # DuckDB rejects valid POSIXct vectors backed by integer epoch seconds.
  # Preserve the validated instants while canonicalizing their storage once.
  storage.mode(out) <- "double"
  out
}

ledgr_fact_optional_time <- function(df, field) {
  if (!field %in% names(df)) {
    return(as.POSIXct(rep(NA_real_, nrow(df)), origin = "1970-01-01", tz = "UTC"))
  }
  ledgr_fact_time(df[[field]], field, allow_missing = TRUE)
}

# Cut 16 decision (32), the one assume-effective rule: under
# knowledge = "assume_effective" a missing knowledge time is filled from the
# effective time and a supplied one, Date or POSIXct, is always kept. The
# filled rows also take the effective field's civil label, so an assumed
# knowledge time of a Date effective_from resolves with it to the session
# open. `labels` is NULL for families without civil labels (sessions).
ledgr_fact_knowledge_time <- function(df, effective_from, knowledge, labels = NULL) {
  out <- ledgr_fact_optional_time(df, "knowledge_time")
  assume <- identical(knowledge, "assume_effective") & is.na(out)
  out[assume] <- effective_from[assume]
  if (!is.null(labels)) {
    labels$knowledge_time[assume] <- labels$effective_from[assume]
  }
  list(knowledge_time = out, labels = labels)
}

ledgr_fact_knowledge_metadata <- function(knowledge) {
  out <- list(knowledge = knowledge)
  if (identical(knowledge, "assume_effective")) {
    out$knowledge_assumption <- "effective"
  }
  out
}

# Interval bounds that carry no civil label are exact instants, so the
# constructor checks them where the accepted refusal order expects it. A
# civil bound is checked only after resolution, in ledgr_fact_family_settle().
ledgr_fact_check_exact_intervals <- function(labels, from, to, label) {
  if (all(is.na(labels$effective_from)) && all(is.na(labels$effective_to))) {
    ledgr_fact_validate_intervals(from, to, label)
  }
  invisible(TRUE)
}

ledgr_fact_validate_intervals <- function(from, to, label) {
  bad <- !is.na(to) & to <= from
  if (any(bad)) {
    rlang::abort(
      sprintf("%s effective intervals must be half-open with `effective_to > effective_from`.", label),
      class = c("ledgr_fact_invalid_interval", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_fact_logical <- function(x, field) {
  if (!is.logical(x) || anyNA(x)) {
    rlang::abort(sprintf("Fact `%s` must contain TRUE or FALSE.", field), class = c("ledgr_fact_invalid_logical", "ledgr_invalid_args"))
  }
  as.logical(x)
}

ledgr_fact_source <- function(df, required = FALSE) {
  out <- if ("source" %in% names(df)) enc2utf8(as.character(df$source)) else rep("user", nrow(df))
  bad <- is.na(out) | !nzchar(trimws(out))
  if (any(bad) || (isTRUE(required) && !"source" %in% names(df))) {
    rlang::abort("Fact `source` must contain non-empty strings.", class = c("ledgr_fact_invalid_source", "ledgr_invalid_args"))
  }
  out
}

ledgr_fact_optional_character <- function(df, field) {
  if (!field %in% names(df)) return(rep(NA_character_, nrow(df)))
  out <- enc2utf8(as.character(df[[field]]))
  out[is.na(df[[field]]) | !nzchar(out)] <- NA_character_
  out
}

ledgr_bad_set <- function() {
  rlang::abort("Conflicting set declarations or member evidence.",
               class = c("ledgr_fact_invalid_membership_set", "ledgr_invalid_args"))
}

ledgr_fact_deduplicate <- function(rows, family) {
  if (!anyDuplicated(rows$fact_id)) return(rows)
  prepared <- rows
  prepared$civil_time <- NULL
  for (key in names(rows)[vapply(rows, is.double, TRUE)]) {
    if (!is.object(rows[[key]])) prepared[[paste0(key, "_negative_zero")]] <-
      !is.na(rows[[key]]) & rows[[key]] == 0 & 1 / rows[[key]] < 0
  }
  distinct_ids <- rows$fact_id[!duplicated(ledgr_fact_scope_group(prepared, names(prepared)))]
  incompatible <- sort(
    unique(distinct_ids[duplicated(distinct_ids)]),
    method = "radix"
  )
  if (length(incompatible) > 0L) {
    rlang::abort(
      sprintf("%s contains incompatible payloads for the same canonical fact identity.", family),
      class = c("ledgr_fact_identity_conflict", "ledgr_invalid_args"),
      fact_ids = incompatible
    )
  }
  rows[!duplicated(rows$fact_id), , drop = FALSE]
}

ledgr_fact_time_token <- function(x) {
  out <- rep(NA_character_, length(x))
  keep <- !is.na(x)
  out[keep] <- format(as.POSIXct(x[keep], tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  out
}

ledgr_fact_timezone <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x) || !x %in% OlsonNames()) {
    rlang::abort("`timezone` must be one IANA timezone name.", class = c("ledgr_session_invalid_timezone", "ledgr_invalid_args"))
  }
  x
}

ledgr_fact_dates <- function(x) {
  raw <- as.character(x)
  out <- as.Date(raw, format = "%Y-%m-%d")
  if (anyNA(out) || any(format(out, "%Y-%m-%d") != raw)) {
    rlang::abort("`session_date` must contain valid ISO civil dates.", class = c("ledgr_session_invalid", "ledgr_invalid_args"))
  }
  out
}

ledgr_session_times <- function(x, session_date, timezone, field) {
  if (inherits(x, "POSIXt")) return(ledgr_fact_time(x, field, allow_missing = TRUE))
  raw <- as.character(x)
  raw[is.na(x) | !nzchar(raw)] <- NA_character_
  out <- as.POSIXct(rep(NA_character_, length(raw)), tz = timezone)
  keep <- !is.na(raw)
  if (any(keep)) {
    valid <- grepl("^([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$", raw[keep])
    if (!all(valid)) {
      rlang::abort(sprintf("`%s` must use HH:MM:SS local times.", field), class = c("ledgr_session_invalid", "ledgr_invalid_args"))
    }
    labels <- paste(session_date[keep], raw[keep])
    resolved <- ledgr_local_times_resolve(labels, timezone)
    counts <- resolved$counts
    if (any(counts == 0L)) {
      rlang::abort(
        sprintf("`%s` contains a nonexistent local wall time.", field),
        class = c("ledgr_session_time_nonexistent", "ledgr_session_invalid", "ledgr_invalid_args")
      )
    }
    if (any(counts > 1L)) {
      rlang::abort(
        sprintf(
          "`%s` contains an ambiguous local wall time; supply an explicit POSIXct instant.",
          field
        ),
        class = c("ledgr_session_time_ambiguous", "ledgr_session_invalid", "ledgr_invalid_args")
      )
    }
    out[keep] <- resolved$values
  }
  as.POSIXct(out, tz = "UTC")
}

ledgr_local_times_resolve <- function(labels, timezone) {
  wall <- as.POSIXct(
    labels,
    tz = "UTC",
    format = "%Y-%m-%d %H:%M:%S"
  )
  shifts <- seq.int(-2L, 2L) * 86400
  probes <- as.POSIXct(
    rep(as.numeric(wall), times = length(shifts)) +
      rep(shifts, each = length(wall)),
    origin = "1970-01-01",
    tz = "UTC"
  )
  offsets <- unique(format(probes, "%z", tz = timezone))
  offset_seconds <- vapply(offsets, ledgr_utc_offset_seconds, numeric(1))
  candidates <- outer(as.numeric(wall), offset_seconds, `-`)
  roundtrip <- matrix(
    format(
      as.POSIXct(as.vector(candidates), origin = "1970-01-01", tz = "UTC"),
      "%Y-%m-%d %H:%M:%S",
      tz = timezone
    ),
    nrow = length(labels),
    ncol = length(offsets)
  )
  matches <- roundtrip == labels
  counts <- as.integer(rowSums(matches))
  values <- as.POSIXct(
    rep(NA_real_, length(labels)),
    origin = "1970-01-01",
    tz = "UTC"
  )
  unique_match <- counts == 1L
  if (any(unique_match)) {
    columns <- max.col(matches[unique_match, , drop = FALSE], ties.method = "first")
    values[unique_match] <- as.POSIXct(
      candidates[cbind(which(unique_match), columns)],
      origin = "1970-01-01",
      tz = "UTC"
    )
  }
  list(values = values, counts = counts)
}

ledgr_local_time_resolve <- function(label, timezone) {
  wall <- as.POSIXct(label, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")
  probes <- wall + seq.int(-2L, 2L) * 86400
  offsets <- unique(format(probes, "%z", tz = timezone))
  offset_seconds <- vapply(offsets, ledgr_utc_offset_seconds, numeric(1))
  candidates <- as.POSIXct(
    as.numeric(wall) - offset_seconds,
    origin = "1970-01-01",
    tz = "UTC"
  )
  roundtrip <- format(candidates, "%Y-%m-%d %H:%M:%S", tz = timezone)
  unique(candidates[roundtrip == label])
}

ledgr_utc_offset_seconds <- function(x) {
  normalized <- gsub(":", "", x, fixed = TRUE)
  if (!grepl("^[+-][0-9]{4}$", normalized)) {
    rlang::abort(
      "Timezone offset could not be normalized.",
      class = c("ledgr_session_invalid_timezone", "ledgr_invalid_args")
    )
  }
  sign <- if (substr(normalized, 1L, 1L) == "-") -1 else 1
  hours <- as.integer(substr(normalized, 2L, 3L))
  minutes <- as.integer(substr(normalized, 4L, 5L))
  sign * (hours * 3600 + minutes * 60)
}

ledgr_membership_snapshot_input <- function(df, complete) {
  has_rows <- "instrument_id" %in% names(df)
  has_lists <- "members" %in% names(df)
  if (has_rows && has_lists) {
    rlang::abort(
      paste(
        "Membership snapshots must use either `instrument_id` rows or a",
        "`members` list-column, not both."
      ),
      class = c(
        "ledgr_fact_ambiguous_membership_shape",
        "ledgr_fact_invalid_shape",
        "ledgr_invalid_args"
      )
    )
  }
  if (!has_lists) return(list(df = df, complete = complete))
  if (!is.list(df$members)) {
    rlang::abort(
      "Membership snapshot `members` must be a list-column of character vectors.",
      class = c(
        "ledgr_fact_invalid_membership_list",
        "ledgr_fact_invalid_shape",
        "ledgr_invalid_args"
      )
    )
  }
  valid <- vapply(df$members, function(ids) {
    is.character(ids) && !anyNA(ids) && all(nzchar(trimws(ids))) && !anyDuplicated(ids)
  }, logical(1))
  if (!all(valid)) {
    rlang::abort(
      paste(
        "Every `members` value must be a unique character vector without",
        "missing or empty identifiers."
      ),
      class = c(
        "ledgr_fact_invalid_membership_list",
        "ledgr_fact_invalid_shape",
        "ledgr_invalid_args"
      )
    )
  }
  size <- lengths(df$members)
  index <- rep(seq_len(nrow(df)), pmax(size, 1L))
  expanded <- df[index, setdiff(names(df), "members"), drop = FALSE]
  for (field in intersect(c("members", "source_text", "source_metadata_id"), names(df))) {
    value <- df[[field]]
    if (!is.list(value) || any(lengths(value) != size) || !all(vapply(value, is.character, TRUE))) {
      rlang::abort("Member evidence needs one aligned character vector per declaration.",
                   class = c("ledgr_fact_invalid_membership_list", "ledgr_invalid_args"))
    }
    out <- rep(NA_character_, length(index))
    out[size[index] > 0L] <- unlist(value, use.names = FALSE)
    expanded[[if (field == "members") "instrument_id" else field]] <- out
  }
  rownames(expanded) <- NULL
  list(df = expanded, complete = complete[index])
}

ledgr_fact_date_scalar <- function(x, arg) {
  if (length(x) != 1L || inherits(x, "POSIXt")) {
    rlang::abort(
      sprintf("`%s` must be one ISO civil Date.", arg),
      class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  raw <- as.character(x)
  value <- as.Date(raw, format = "%Y-%m-%d")
  if (is.na(value) || !identical(format(value, "%Y-%m-%d"), raw)) {
    rlang::abort(
      sprintf("`%s` must be one ISO civil Date.", arg),
      class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  value
}

ledgr_session_hour <- function(x, arg) {
  if (!is.character(x) || length(x) != 1L || is.na(x) ||
      !grepl("^([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$", x)) {
    rlang::abort(
      sprintf("`%s` must be one local HH:MM:SS time.", arg),
      class = c("ledgr_session_adapter_invalid", "ledgr_invalid_args")
    )
  }
  x
}

ledgr_session_adapter_overrides <- function(overrides,
                                            dates,
                                            knowledge_time,
                                            source,
                                            source_text, source_metadata_id) {
  if (is.null(overrides)) return(data.frame())
  overrides <- as.data.frame(overrides, stringsAsFactors = FALSE)
  ledgr_evidence_input(overrides)
  required <- c("session_date", "status", "session_open", "session_close")
  missing <- setdiff(required, names(overrides))
  if (nrow(overrides) == 0L || length(missing) > 0L) {
    rlang::abort(
      sprintf(
        "`overrides` must contain complete replacement rows with: %s.",
        paste(required, collapse = ", ")
      ),
      class = c(
        "ledgr_session_override_invalid",
        "ledgr_session_adapter_invalid",
        "ledgr_invalid_args"
      ),
      missing_columns = missing
    )
  }
  overrides$session_date <- ledgr_fact_dates(overrides$session_date)
  if (anyDuplicated(overrides$session_date)) {
    rlang::abort(
      "`overrides` contains duplicate session dates.",
      class = c(
        "ledgr_session_override_invalid",
        "ledgr_session_adapter_invalid",
        "ledgr_invalid_args"
      )
    )
  }
  outside <- !overrides$session_date %in% dates
  if (any(outside)) {
    rlang::abort(
      "`overrides` contains a session date outside the requested range.",
      class = c(
        "ledgr_session_override_invalid",
        "ledgr_session_adapter_invalid",
        "ledgr_invalid_args"
      ),
      session_dates = as.character(overrides$session_date[outside])
    )
  }
  if (!"source" %in% names(overrides)) overrides$source <- source
  if ("knowledge_time" %in% names(overrides)) {
    overrides$knowledge_time <- ledgr_fact_time(
      overrides$knowledge_time,
      "knowledge_time",
      allow_missing = TRUE
    )
  }
  if (!"knowledge_time" %in% names(overrides)) {
    overrides$knowledge_time <- rep(knowledge_time %||% as.POSIXct(NA_character_, tz = "UTC"), nrow(overrides))
  }
  if (!"source_text" %in% names(overrides)) overrides$source_text <- source_text
  if (!"source_metadata_id" %in% names(overrides)) overrides$source_metadata_id <- source_metadata_id
  for (field in c("source", "source_text", "source_metadata_id")) {
    overrides[[field]] <- ledgr_source_column(overrides, field, required = field == "source")
  }
  # Match ledgr_session_times before binding the override owner. A blank
  # CSV cell on a closure denotes the same absence as NA.
  for (field in c("session_open", "session_close")) {
    clock <- as.character(overrides[[field]])
    clock[is.na(overrides[[field]]) | !nzchar(clock)] <- NA_character_
    overrides[[field]] <- clock
  }
  overrides$status <- tolower(as.character(overrides$status))
  overrides
}

ledgr_empty_membership_sets <- function() {
  ledgr_native_empty(ledgr_snapshot_layout$snapshot_membership_sets)
}

# A supplied `supersedes_fact_id` names a supplied `fact_id` of the same
# source. When exactly one row carries that supplied id and source, the
# link is rewritten to that row's canonical fact id; otherwise it is kept as
# supplied (and later refused as unknown if it names no fact). One keyed
# match replaces a scan of every row per link.
ledgr_fact_status_link_ids <- function(links, supplied_id, source, fact_id) {
  linked <- which(!is.na(links))
  if (length(linked) == 0L) return(links)
  key <- function(id, src) {
    paste0(nchar(id, type = "bytes"), ":", id, "\r", src)
  }
  supplied_key <- key(supplied_id, source)
  supplied_key[is.na(supplied_id)] <- NA_character_
  repeated <- supplied_key[!is.na(supplied_key) & duplicated(supplied_key)]
  target <- match(key(links[linked], source[linked]), supplied_key)
  unique_target <- !is.na(target) & !supplied_key[target] %in% repeated
  links[linked[unique_target]] <- fact_id[target[unique_target]]
  links
}

# The one trading-status validator: half-open intervals, the correction
# graph and tied-source conflicts, on resolved instants. The correction
# lineage is built once here and shared by both graph checks; a family
# without supersession builds none.
ledgr_fact_validate_status_rows <- function(rows, intervals = TRUE) {
  if (isTRUE(intervals)) {
    ledgr_fact_validate_intervals(
      rows$effective_from,
      rows$effective_to,
      "trading status"
    )
  }
  lineage <- ledgr_fact_validate_status_supersession(rows)
  ledgr_fact_validate_source_conflicts(rows, lineage)
  invisible(TRUE)
}

# Validates every supersession link at once and returns the correction
# lineage, or NULL when no row supersedes another.
ledgr_fact_validate_status_supersession <- function(rows) {
  superseded <- rows$supersedes_fact_id
  supplied <- !is.na(superseded)
  if (!any(supplied)) return(invisible(NULL))
  successor <- which(supplied)
  target <- match(superseded[successor], rows$fact_id)
  if (anyNA(target)) {
    rlang::abort("Trading-status supersession references an unknown fact.", class = c("ledgr_fact_invalid_supersession", "ledgr_invalid_args"))
  }
  if (any(rows$source[successor] != rows$source[target]) ||
      any(rows$instrument_id[successor] != rows$instrument_id[target])) {
    rlang::abort(
      "Trading-status supersession must stay within one source and instrument.",
      class = c("ledgr_fact_invalid_supersession", "ledgr_invalid_args")
    )
  }
  successor_known <- as.numeric(rows$knowledge_time[successor])
  predecessor_known <- as.numeric(rows$knowledge_time[target])
  if (anyNA(successor_known) || anyNA(predecessor_known) ||
      any(successor_known < predecessor_known)) {
    rlang::abort(
      "A trading-status successor cannot be knowable before its predecessor.",
      class = c("ledgr_fact_invalid_supersession", "ledgr_invalid_args")
    )
  }
  predecessor_end <- as.numeric(rows$effective_to[target])
  successor_end <- as.numeric(rows$effective_to[successor])
  open_predecessor <- is.na(predecessor_end)
  begins_in_time <- open_predecessor |
    as.numeric(rows$effective_from[successor]) <= predecessor_end
  covers_end <- is.na(successor_end) |
    (!open_predecessor & successor_end >= predecessor_end)
  if (!all(begins_in_time & covers_end)) {
    rlang::abort(
      paste(
        "A trading-status successor must start no later than its",
        "predecessor ends and cover the predecessor through that end."
      ),
      class = c("ledgr_fact_invalid_supersession", "ledgr_invalid_args")
    )
  }
  ledgr_status_lineage(rows)
}

# Correction-chain lineage: the parent row of each fact and preorder
# entry/exit numbers, so `a` is an ancestor of `d` when a's interval
# encloses d's (ledgr_status_is_ancestor()). Children are held in CSR form
# (`child`, offsets `child_start`, counts `child_count`) and read by integer
# index. Roots and children are visited in increasing row order. A family
# without supersession returns its trivial numbering without a walk.
ledgr_status_lineage <- function(rows) {
  count <- nrow(rows)
  parent <- match(rows$supersedes_fact_id, rows$fact_id)
  if (count == 0L) {
    return(list(parent = parent, entry = integer(), exit = integer()))
  }
  has_parent <- !is.na(parent)
  if (!any(has_parent)) {
    trivial <- seq_len(count)
    return(list(parent = parent, entry = trivial, exit = trivial))
  }
  child <- which(has_parent)
  child <- child[order(parent[child], method = "radix")]
  child_count <- tabulate(parent[has_parent], nbins = count)
  child_start <- cumsum(c(1L, child_count[-count]))

  # Breadth-first levels from the roots. The loop runs once per level of
  # the deepest correction chain, not per row; each level is one vectorised
  # step. Every level holds its nodes grouped by parent in row order.
  levels <- vector("list", count)
  depth_count <- 0L
  level <- which(!has_parent)
  reached <- logical(count)
  while (length(level) > 0L) {
    reached[level] <- TRUE
    depth_count <- depth_count + 1L
    levels[[depth_count]] <- level
    parents <- level[child_count[level] > 0L]
    level <- child[sequence(child_count[parents], from = child_start[parents])]
  }
  if (!all(reached)) {
    rlang::abort(
      "Trading-status supersession must be acyclic.",
      class = c("ledgr_fact_invalid_supersession", "ledgr_invalid_args")
    )
  }
  levels <- levels[seq_len(depth_count)]

  # Subtree sizes bottom-up, then preorder entry numbers top-down; both
  # read each level as runs of siblings that share a parent.
  size <- rep(1L, count)
  for (depth in rev(seq_along(levels))[-length(levels)]) {
    nodes <- levels[[depth]]
    run_end <- c(parent[nodes][-1L] != parent[nodes][-length(nodes)], TRUE)
    total <- cumsum(size[nodes])[run_end]
    size[parent[nodes][run_end]] <- size[parent[nodes][run_end]] +
      diff(c(0L, total))
  }
  entry <- integer(count)
  roots <- levels[[1L]]
  entry[roots] <- cumsum(size[roots]) - size[roots] + 1L
  for (depth in seq_along(levels)[-1L]) {
    nodes <- levels[[depth]]
    owner <- parent[nodes]
    run_start <- c(TRUE, owner[-1L] != owner[-length(owner)])
    before <- cumsum(size[nodes]) - size[nodes]
    sibling_offset <- before - before[run_start][cumsum(run_start)]
    entry[nodes] <- entry[owner] + 1L + sibling_offset
  }
  list(parent = parent, entry = entry, exit = entry + size - 1L)
}

ledgr_status_is_ancestor <- function(lineage, ancestor, descendant) {
  ancestor != descendant &
    lineage$entry[ancestor] <= lineage$entry[descendant] &
    lineage$exit[ancestor] >= lineage$exit[descendant]
}

ledgr_fact_scope_group <- function(rows, columns, already_sorted = FALSE) {
  count <- nrow(rows)
  if (count == 0L) return(integer())
  order_index <- if (isTRUE(already_sorted)) {
    seq_len(count)
  } else {
    do.call(
      order,
      c(
        unname(as.list(rows[, columns, drop = FALSE])),
        list(na.last = TRUE, method = "radix")
      )
    )
  }
  ordered <- rows[order_index, columns, drop = FALSE]
  starts_group <- c(TRUE, rep(FALSE, count - 1L))
  if (count > 1L) {
    differs <- rep(FALSE, count - 1L)
    for (column in columns) {
      left <- ordered[[column]][-count]
      right <- ordered[[column]][-1L]
      equal <- (is.na(left) & is.na(right)) |
        (!is.na(left) & !is.na(right) & left == right)
      differs <- differs | !equal
    }
    starts_group[-1L] <- differs
  }
  ordered_group <- cumsum(starts_group)
  group <- integer(count)
  group[order_index] <- ordered_group
  group
}

ledgr_fact_nonmissing_states <- function(rows, state_column) {
  states <- as.character(rows[[state_column]])
  if (anyNA(states)) {
    rlang::abort(
      sprintf(
        "Fact conflict validation requires non-missing `%s` states.",
        state_column
      ),
      class = c("ledgr_fact_structural_conflict", "ledgr_invalid_args")
    )
  }
  states
}

ledgr_fact_opposing_state_overlap <- function(rows,
                                              scope_columns,
                                              state_column,
                                              stable_column = "fact_id") {
  states <- ledgr_fact_nonmissing_states(rows, state_column)
  if (nrow(rows) < 2L) return(FALSE)
  starts <- as.numeric(rows$effective_from)
  ends <- as.numeric(rows$effective_to)
  ends[is.na(ends)] <- Inf
  stable <- if (stable_column %in% names(rows)) {
    as.character(rows[[stable_column]])
  } else {
    sprintf("%012d", seq_len(nrow(rows)))
  }
  order_index <- do.call(
    order,
    c(
      unname(as.list(rows[, scope_columns, drop = FALSE])),
      list(
        starts, ends, states, stable,
        na.last = TRUE, method = "radix"
      )
    )
  )
  rows <- rows[order_index, , drop = FALSE]
  starts <- starts[order_index]
  ends <- ends[order_index]
  states <- states[order_index]
  group <- ledgr_fact_scope_group(
    rows,
    scope_columns,
    already_sorted = TRUE
  )
  state_levels <- sort(unique(states), method = "radix")
  previous_end <- matrix(
    -Inf,
    nrow = nrow(rows),
    ncol = length(state_levels)
  )
  for (index in seq_along(state_levels)) {
    state_end <- ifelse(states == state_levels[[index]], ends, -Inf)
    previous_end[, index] <- stats::ave(
      state_end,
      group,
      FUN = function(value) c(-Inf, utils::head(cummax(value), -1L))
    )
  }
  opposing_end <- rep(-Inf, nrow(rows))
  for (index in seq_along(state_levels)) {
    opposing <- states != state_levels[[index]]
    opposing_end[opposing] <- pmax(
      opposing_end[opposing],
      previous_end[opposing, index]
    )
  }
  any(starts < opposing_end)
}

# One source may not assert different statuses over overlapping intervals at
# one precedence unless one row supersedes the other. Rows outside every
# correction chain take the grouped opposing-state sweep. When chains exist,
# all rows are checked by counting instead of pairing:
# ledgr_fact_status_unrelated_overlap(). `lineage` is
# ledgr_status_lineage(rows) when the caller already built it.
ledgr_fact_validate_source_conflicts <- function(rows, lineage = NULL) {
  states <- ledgr_fact_nonmissing_states(rows, "status")
  if (nrow(rows) < 2L) return(invisible(TRUE))
  superseded <- as.character(rows$supersedes_fact_id)
  supplied <- !is.na(superseded) & nzchar(superseded)
  involved <- supplied | rows$fact_id %in% superseded[supplied]
  scope_columns <- c("instrument_id", "source", "precedence")
  conflict <- ledgr_fact_opposing_state_overlap(
    rows[!involved, , drop = FALSE],
    scope_columns,
    "status"
  )
  if (!conflict && any(involved)) {
    if (is.null(lineage)) lineage <- ledgr_status_lineage(rows)
    conflict <- ledgr_fact_status_unrelated_overlap(
      rows,
      states,
      scope_columns,
      lineage
    )
  }
  if (conflict) {
    rlang::abort(
      paste(
        "One trading-status source cannot assert conflicting tied",
        "statuses over the same interval."
      ),
      class = c("ledgr_fact_structural_conflict", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

# TRUE when two rows of one (instrument, source, precedence) scope assert
# different statuses over overlapping intervals without either superseding
# the other. Every ordered pair with different statuses that overlaps is
# counted by binary search over sorted interval bounds; the ordered pairs in
# which one row is an ancestor of the other are counted by walking each
# correction chain once; an unrelated pair exists exactly when the first
# count exceeds the second. Intervals must already be valid half-open
# intervals.
ledgr_fact_status_unrelated_overlap <- function(rows,
                                               states,
                                               scope_columns,
                                               lineage) {
  count <- nrow(rows)
  scope <- ledgr_fact_scope_group(rows, scope_columns)
  starts <- as.numeric(rows$effective_from)
  ends <- as.numeric(rows$effective_to)
  ends[is.na(ends)] <- Inf
  levels <- sort(unique(states), method = "radix")
  state <- match(states, levels)

  # Interval bounds become integer ranks so a (scope, state, bound) key is
  # one exactly representable number: key = group * width + rank.
  bounds <- sort(unique(c(starts, ends)), method = "radix")
  start_rank <- match(starts, bounds)
  end_rank <- match(ends, bounds)
  width <- length(bounds) + 1
  group <- (scope - 1) * length(levels) + state
  start_key <- sort(group * width + start_rank, method = "radix")
  end_key <- sort(group * width + end_rank, method = "radix")

  # Ordered pairs (i, j) in one scope with different states that overlap:
  # j starts before i ends, minus those j that end at or before i starts.
  # The loop runs over the fixed status vocabulary, not over rows.
  opposing <- 0
  for (other in seq_along(levels)) {
    query <- which(state != other)
    if (length(query) == 0L) next
    base <- ((scope[query] - 1) * length(levels) + other) * width
    begun <- findInterval(base + end_rank[query] - 0.5, start_key) -
      findInterval(base + 0.5, start_key)
    ended <- findInterval(base + start_rank[query], end_key) -
      findInterval(base + 0.5, end_key)
    opposing <- opposing + sum(as.numeric(begun - ended))
  }
  if (opposing == 0) return(FALSE)

  # Ordered pairs related by supersession with the same properties. Each
  # step moves every row one link up its correction chain, so the loop runs
  # once per level of the deepest chain and visits each ancestor pair once.
  # Its total work is the sum over rows of their chain depth: linear in rows
  # for bounded correction depth, but D(D - 1) / 2 for one chain of D
  # corrections (about 14 s at D = 32,000; close review 45 F3). Real
  # correction chains are short; an O(n log n) count via preorder intervals
  # is possible if deep chains appear.
  related <- 0
  descendant <- which(!is.na(lineage$parent))
  ancestor <- lineage$parent[descendant]
  while (length(descendant) > 0L) {
    counted <- scope[ancestor] == scope[descendant] &
      state[ancestor] != state[descendant] &
      starts[ancestor] < ends[descendant] &
      starts[descendant] < ends[ancestor]
    related <- related + 2 * sum(counted)
    ancestor <- lineage$parent[ancestor]
    keep <- !is.na(ancestor)
    descendant <- descendant[keep]
    ancestor <- ancestor[keep]
  }
  opposing > related
}

# Set declarations of one universe that share both resolved clocks are one
# authority, so their result must not depend on the order they are applied
# in (membership authority, MA1). With only partial sets in a tied group their
# union holds. With a complete set, every complete set in the group must hold
# the same members and every partial set must stay inside them. A declaration
# without a resolved knowledge time joins no group. Tied groups are found on
# the headers, which are few; member lists are compared only inside those
# groups, with grouped operations and no loop over sets, instruments or pairs.
ledgr_fact_validate_membership_ties <- function(headers, rows) {
  if (is.null(headers) || nrow(headers) < 2L) return(invisible(TRUE))
  known <- !is.na(headers$knowledge_time) & !is.na(headers$effective_from)
  if (sum(known) < 2L) return(invisible(TRUE))
  sets <- headers[known, c("universe_id", "set_id", "effective_from", "knowledge_time", "complete"), drop = FALSE]
  group <- ledgr_fact_scope_group(sets, c("universe_id", "effective_from", "knowledge_time"))
  complete <- sets$complete %in% TRUE
  n_groups <- max(group)
  tied <- (tabulate(group, n_groups) > 1L & tabulate(group[complete], n_groups) > 0L)[group]
  if (!any(tied)) return(invisible(TRUE))
  sets <- sets[tied, , drop = FALSE]
  group <- group[tied]
  complete <- complete[tied]

  # The reference list of a group is its first complete set in byte order.
  by_reference <- order(group, !complete, sets$set_id, method = "radix")
  first_of_group <- by_reference[!duplicated(group[by_reference])]
  reference <- integer(n_groups)
  reference[group[first_of_group]] <- first_of_group

  # A row finds its set by universe and set ID, compared column by column: a
  # pasted key would alias identifiers that hold its separator.
  in_set <- which(!is.na(rows$set_id) & rows$universe_id %in% sets$universe_id)
  identity <- ledgr_fact_scope_group(
    data.frame(
      universe_id = c(sets$universe_id, rows$universe_id[in_set]),
      set_id = c(sets$set_id, rows$set_id[in_set]),
      stringsAsFactors = FALSE
    ),
    c("universe_id", "set_id")
  )
  set_of_row <- match(identity[nrow(sets) + seq_along(in_set)], identity[seq_len(nrow(sets))])
  in_set <- in_set[!is.na(set_of_row)]
  set_of_row <- set_of_row[!is.na(set_of_row)]
  group_of_row <- group[set_of_row]
  instrument <- match(rows$instrument_id[in_set], unique(rows$instrument_id[in_set]))
  member_key <- group_of_row * (length(in_set) + 1) + instrument
  reference_rows <- set_of_row == reference[group_of_row]
  outside <- is.na(match(member_key, member_key[reference_rows]))
  size <- tabulate(set_of_row, nrow(sets))
  unequal <- complete & size != size[reference[group]]
  conflict <- c(group_of_row[outside], group[unequal])
  if (length(conflict) == 0L) return(invisible(TRUE))

  first <- which(group == min(conflict))
  stamp <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  set_ids <- sort(sets$set_id[first], method = "radix")
  rlang::abort(
    sprintf(
      paste(
        "Membership universe '%s' has %d set declarations effective %s and known %s, and they do not all agree: %s.",
        "A complete list must equal every other complete list declared for the same two times,",
        "and a partial list must stay inside it.",
        "Give the lists different knowledge times if one was known later, or declare them as separate universes."
      ),
      sets$universe_id[[first[[1L]]]], length(set_ids),
      stamp(sets$effective_from[[first[[1L]]]]), stamp(sets$knowledge_time[[first[[1L]]]]),
      paste(set_ids, collapse = ", ")
    ),
    class = c("ledgr_fact_membership_tie_conflict", "ledgr_fact_structural_conflict", "ledgr_invalid_args"),
    universe_id = sets$universe_id[[first[[1L]]]],
    effective_from = sets$effective_from[[first[[1L]]]],
    knowledge_time = sets$knowledge_time[[first[[1L]]]],
    set_ids = set_ids
  )
}

ledgr_fact_validate_membership_conflicts <- function(rows) {
  if (ledgr_fact_opposing_state_overlap(
    rows,
    c("instrument_id", "universe_id"),
    "member"
  )) {
    rlang::abort(
      "Membership facts cannot assert incompatible overlapping states.",
      class = c("ledgr_fact_structural_conflict", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_fact_validate_lifetime_conflicts <- function(rows) {
  if (ledgr_fact_opposing_state_overlap(
    rows,
    "instrument_id",
    "assertion"
  )) {
    rlang::abort(
      "Lifetime facts cannot assert incompatible overlapping states.",
      class = c("ledgr_fact_structural_conflict", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_status_runtime_conflicts <- function(rows) {
  if (nrow(rows) < 2L) return(character())

  effective_start <- as.numeric(rows$effective_from)
  knowledge_start <- as.numeric(rows$knowledge_time)
  ends <- as.numeric(rows$effective_to)
  ends[is.na(ends)] <- Inf
  usable <- is.finite(effective_start) & is.finite(knowledge_start) &
    effective_start < ends
  if (sum(usable) < 2L) return(character())

  lineage <- ledgr_status_lineage(rows)
  conflicting <- logical(nrow(rows))
  for (instrument_id in unique(rows$instrument_id[usable])) {
    candidates <- which(usable & rows$instrument_id == instrument_id)
    boundaries <- sort(unique(c(
      effective_start[candidates],
      knowledge_start[candidates],
      ends[candidates][is.finite(ends[candidates])]
    )))
    for (boundary in boundaries) {
      active <- candidates[
        effective_start[candidates] <= boundary &
          knowledge_start[candidates] <= boundary &
          boundary < ends[candidates]
      ]
      if (length(active) < 2L) next
      superseded <- vapply(active, function(candidate) {
        any(ledgr_status_is_ancestor(lineage, candidate, active))
      }, logical(1))
      active <- active[!superseded]
      if (length(active) < 2L) next
      top <- active[rows$precedence[active] == max(rows$precedence[active])]
      if (length(unique(rows$status[top])) > 1L) {
        conflicting[top] <- TRUE
      }
    }
  }
  unique(rows$fact_id[conflicting])
}

ledgr_facts_family <- function(facts, family) {
  Filter(function(x) identical(x$family, family), facts$families)
}

ledgr_session_family <- function(facts) {
  families <- ledgr_facts_family(facts, "sessions")
  if (length(families) == 0L) return(NULL)
  if (length(families) != 1L) {
    rlang::abort("v0.2.0.0 supports exactly one session venue per snapshot.", class = c("ledgr_session_multiple_venues", "ledgr_invalid_facts"))
  }
  families[[1L]]
}

ledgr_session_open_rows <- function(facts) {
  ledgr_session_open_rows_validated(ledgr_facts_assert(facts))
}

ledgr_session_open_rows_validated <- function(facts) {
  family <- ledgr_session_family(facts)
  if (is.null(family)) return(NULL)
  family$rows[family$rows$status == "open", , drop = FALSE]
}

ledgr_session_decision_pulses <- function(facts) {
  rows <- ledgr_session_open_rows(facts)
  if (is.null(rows)) return(as.POSIXct(character(), tz = "UTC"))
  as.POSIXct(rows$session_close, tz = "UTC")
}

ledgr_session_execution_opportunities <- function(session_rows) {
  if (is.null(session_rows) || nrow(session_rows) < 2L) {
    return(as.POSIXct(character(), tz = "UTC"))
  }
  as.POSIXct(session_rows$session_open[-1L], tz = "UTC")
}
