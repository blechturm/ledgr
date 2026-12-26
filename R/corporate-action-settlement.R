ledgr_corporate_action_rows <- function(con, snapshot_id) {
  DBI::dbGetQuery(
    con,
    paste(
      ledgr_sql(con, "SELECT * FROM {source}snapshot_equity_corporate_actions"),
      "WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) ORDER BY entitlement_time ASC NULLS LAST,",
      "system.main.encode(parent_instrument_id) ASC NULLS LAST, system.main.encode(subtype) ASC NULLS LAST,",
      "effective_time ASC NULLS LAST, knowledge_time ASC NULLS LAST, payment_time ASC NULLS LAST,",
      "gross_cash_per_parent_unit ASC NULLS LAST, system.main.signbit(gross_cash_per_parent_unit) DESC NULLS LAST,",
      "system.main.encode(recipient_instrument_id) ASC NULLS LAST, recipient_quantity_per_parent_unit ASC NULLS LAST,",
      "system.main.signbit(recipient_quantity_per_parent_unit) DESC NULLS LAST, complete ASC NULLS LAST,",
      "gross_cash_validated ASC NULLS LAST, recipient_identity_validated ASC NULLS LAST,",
      "recipient_quantity_validated ASC NULLS LAST, system.main.encode(refusal_reason) ASC NULLS LAST,",
      "system.main.encode(fact_id) ASC NULLS LAST"
    ),
    params = list(snapshot_id)
  )
}

# The quantity each selected fact is entitled to, recounted from the ledger as
# the fresh fold binds it. The fold binds pulse e's entitlement while it
# processes pulse e - 1, after that pulse's dispositions and the fills decided
# earlier, and before the fills decided at e - 1, which execute at pulse e's
# session open (or bar, in a dense run). So the recount is the position after
# every event at or before pulse e - 1 (`cum_boundaries`); an entitlement on
# the run's first pulse (NA boundary) binds the opening positions. Only the
# facts' parent instruments are read from the one canonical typed replay.
ledgr_corporate_action_past_quantities <- function(replay,
                                                   rows,
                                                   selected,
                                                   instrument_ids,
                                                   cum_boundaries) {
  out <- rep(0, length(selected))
  if (length(selected) == 0L || length(replay$prepared$event_seq) == 0L) {
    return(out)
  }
  ids <- as.character(rows$parent_instrument_id[selected])
  cum_boundaries <- as.POSIXct(cum_boundaries, tz = "UTC")
  known <- ids %in% instrument_ids

  later <- which(known & !is.na(cum_boundaries))
  if (length(later) > 0L) {
    out[later] <- ledgr_accounting_positions_at_pairs(
      replay,
      ids[later],
      cum_boundaries[later]
    )
  }

  first <- which(known & is.na(cum_boundaries))
  if (length(first) > 0L) {
    prepared <- replay$prepared
    opening <- prepared$operation == .ledgr_lot_opening
    opening_position <- rowsum(
      prepared$position_delta[opening],
      group = prepared$instrument_id[opening],
      reorder = FALSE
    )
    value <- if (nrow(opening_position) == 0L) rep(NA_real_, length(first)) else
      opening_position[match(ids[first], rownames(opening_position)), 1L]
    out[first] <- ifelse(is.na(value), 0, value)
  }
  out
}

# A settlement the policy refuses, for held parents of `rows`: a typed stop
# consumed by the common completion boundary.
ledgr_corporate_action_refusal <- function(rows, kind) {
  reason <- switch(kind,
    cash = "corporate_action_cash_refused",
    quantity = "corporate_action_quantity_refused"
  )
  list(
    kind = kind,
    ids = unique(as.character(rows$parent_instrument_id)),
    reason_code = reason,
    reasons = reason,
    source_fact_ids = as.character(rows$fact_id)
  )
}

# Subtypes whose effect binds an entitled parent quantity: dispositions and
# quantity effects (Cut 16 decision 28) and the cash dividend (decision 33).
# A complete row of one of them without an entitlement clock refuses.
ledgr_corporate_action_entitled_subtypes <- function() {
  c(
    "ordinary_cash_dividend", "cash_acquisition", "stock_acquisition",
    "mixed_acquisition", "spin_off"
  )
}

# Subtypes some settlement path models; any other sealed subtype is unmodeled.
ledgr_corporate_action_supported_subtypes <- function() {
  c("ordinary_cash_dividend", "cash_acquisition", "stock_acquisition", "mixed_acquisition", "spin_off")
}

ledgr_corporate_action_clock_index <- function(clock,
                                               pulses_posix,
                                               label) {
  clock <- as.POSIXct(clock, tz = "UTC")
  idx <- match(as.numeric(clock), as.numeric(pulses_posix))
  inside <- !is.na(clock) & clock >= min(pulses_posix) &
    clock <= max(pulses_posix)
  if (any(inside & is.na(idx))) {
    rlang::abort(
      sprintf("Corporate-action %s time must match a run pulse.", label),
      class = c(
        "ledgr_corporate_action_clock_mismatch",
        "ledgr_invalid_state"
      )
    )
  }
  as.integer(idx)
}

ledgr_corporate_action_knowledge_index <- function(knowledge_time,
                                                   pulses_posix) {
  pulse_number <- as.numeric(pulses_posix)
  knowledge_number <- as.numeric(as.POSIXct(knowledge_time, tz = "UTC"))
  idx <- findInterval(knowledge_number, pulse_number)
  exact <- idx > 0L & pulse_number[pmax(idx, 1L)] == knowledge_number
  idx <- idx + as.integer(!exact)
  idx[idx < 1L | idx > length(pulses_posix)] <- NA_integer_
  as.integer(idx)
}

ledgr_corporate_action_plan <- function(rows,
                                        policy_identity,
                                        pulses_posix,
                                        instrument_ids,
                                        existing_events = data.frame(),
                                        existing_postings = NULL,
                                        start_idx = 1L,
                                        dispositions_active = TRUE,
                                        carried = NULL) {
  if (is.null(rows) || nrow(rows) == 0L) {
    return(NULL)
  }
  settings <- ledgr_corporate_action_policy_settings(policy_identity)
  if (anyDuplicated(rows$fact_id)) {
    rlang::abort(
      "Corporate-action source fact identifiers must be unique.",
      class = c("ledgr_duplicate_corporate_action_fact", "ledgr_invalid_state")
    )
  }
  clock_missing <- !is.na(rows$knowledge_time) &
    is.na(rows$entitlement_time) & is.na(rows$effective_time)
  cash_eligible <- rows$subtype == "ordinary_cash_dividend" & rows$complete
  cash_eligible <- cash_eligible &
    if (all(c(
      "gross_cash_validated",
      "gross_cash_per_parent_unit"
    ) %in% names(rows))) {
      rows$gross_cash_validated & is.finite(rows$gross_cash_per_parent_unit)
    } else {
      rep(FALSE, nrow(rows))
    }
  acquisition <- rows$subtype %in% c(
    "cash_acquisition", "stock_acquisition", "mixed_acquisition"
  )
  disposition_eligible <- acquisition & rows$complete & isTRUE(dispositions_active)
  # Effects ledgr does not model take the unsupported-quantity route (Cut 12
  # decision 5): a subtype outside the supported vocabulary, an acquisition
  # in a run where no disposition acts (dense), and a refused
  # (complete = FALSE) fact, which settles nothing (Cut 17 decision 12). A
  # held one is refused under `unsupported_quantity = "refuse"` and reported
  # otherwise.
  unmodeled <- !rows$complete |
    !rows$subtype %in% ledgr_corporate_action_supported_subtypes() |
    (acquisition & !isTRUE(dispositions_active))
  quantity_eligible <- (rows$subtype %in% c(
    "stock_acquisition", "mixed_acquisition", "spin_off"
  ) & rows$complete) | unmodeled
  # Cut 16 decisions (28), (33) and (35): a complete cash-dividend,
  # disposition or quantity-effect row with an effective clock but no
  # entitlement clock has no entitled quantity to bind. It refuses at the
  # pulse it would act on instead of acting or never posting, in every
  # execution mode.
  entitlement_missing <- rows$complete &
    rows$subtype %in% ledgr_corporate_action_entitled_subtypes() &
    is.na(rows$entitlement_time) & !is.na(rows$effective_time)
  if (!any(cash_eligible | disposition_eligible | quantity_eligible |
      clock_missing | entitlement_missing)) {
    return(NULL)
  }

  entitlement_idx <- ledgr_corporate_action_clock_index(
    rows$entitlement_time,
    pulses_posix,
    "entitlement"
  )
  effective_idx <- ledgr_corporate_action_clock_index(
    rows$effective_time,
    pulses_posix,
    "effective"
  )
  knowledge_idx <- ledgr_corporate_action_knowledge_index(
    rows$knowledge_time,
    pulses_posix
  )
  posting_idx <- entitlement_idx
  if (identical(settings[["cash_posting"]], "next_open")) {
    posting_idx <- posting_idx + 1L
    posting_idx[posting_idx > length(pulses_posix)] <- NA_integer_
  }
  late <- !is.na(posting_idx) & !is.na(knowledge_idx) & knowledge_idx > posting_idx
  # A carried test window continues the rows its predecessor bound but did
  # not settle (`carry_out()` below), with the quantity bound there
  # (LDG-3064). An event clock that passed before this window counts as
  # reached on its first pulse, a cash posting instant that passed maps to
  # the first pulse at or after it, and the knowledge clock is resolved here
  # as in one run, so each row becomes due on the pulse one run would use.
  carried_rows <- integer()
  carried_quantity <- numeric()
  if (is.data.frame(carried) && nrow(carried) > 0L) {
    hit <- match(as.character(carried$fact_id), as.character(rows$fact_id))
    carried_rows <- hit[!is.na(hit)]
    carried_quantity <- as.numeric(carried$quantity[!is.na(hit)])
    first_number <- as.numeric(pulses_posix[[1L]])
    posting_text <- as.character(carried$posting_ts_utc[!is.na(hit)])
    posting_number <- rep(NA_real_, length(posting_text))
    has_posting <- !is.na(posting_text) & nzchar(posting_text)
    if (any(has_posting)) {
      posting_number[has_posting] <- as.numeric(ledgr_history_utc_many(posting_text[has_posting]))
    }
    passed_posting <- is.na(entitlement_idx[carried_rows]) & !is.na(posting_number)
    carried_posting <- ledgr_corporate_action_knowledge_index(
      .POSIXct(posting_number, tz = "UTC"),
      pulses_posix
    )
    carried_posting[!is.na(posting_number) & posting_number < first_number] <- 1L
    posting_idx[carried_rows[passed_posting]] <- as.integer(carried_posting[passed_posting])
    knowledge_number <- as.numeric(as.POSIXct(rows$knowledge_time[carried_rows], tz = "UTC"))
    late[carried_rows[passed_posting]] <- !is.na(knowledge_number[passed_posting]) &
      knowledge_number[passed_posting] > posting_number[passed_posting]
    effective_number <- as.numeric(as.POSIXct(rows$effective_time[carried_rows], tz = "UTC"))
    passed_effective <- is.na(effective_idx[carried_rows]) & !is.na(effective_number) &
      effective_number < first_number
    effective_idx[carried_rows[passed_effective]] <- 1L
    entitlement_idx[carried_rows] <- NA_integer_
  }
  cash_due_idx <- pmax(posting_idx, knowledge_idx, na.rm = FALSE)
  cash_due_idx[!cash_eligible] <- NA_integer_
  disposition_due_idx <- pmax(effective_idx, knowledge_idx, na.rm = FALSE)
  disposition_due_idx[!disposition_eligible] <- NA_integer_
  quantity_due_idx <- pmax(effective_idx, knowledge_idx, na.rm = FALSE)
  quantity_due_idx[!quantity_eligible] <- NA_integer_
  entitlement_missing_idx <- pmax(effective_idx, knowledge_idx, na.rm = FALSE)
  entitlement_missing_idx[!entitlement_missing] <- NA_integer_

  # Rows by the pulse they are due on: one slot per pulse position, rows in
  # their own order, and a row with no due pulse (NA) in no slot.
  n_pulse <- length(pulses_posix)
  by_pulse <- function(row, due) {
    slots <- vector("list", n_pulse)
    groups <- split(row, due)
    slots[as.integer(names(groups))] <- groups
    slots
  }
  # The rows of pulse `index`; none for an index that is not a pulse
  # position (zero, past the last pulse, NA or fractional).
  rows_at <- function(slots, index) {
    if (is.na(index) || index < 1L || index > n_pulse || index != trunc(index)) return(integer())
    slots[[index]] %||% integer()
  }

  state <- new.env(parent = emptyenv())
  state$rows <- rows
  state$entitlement_idx <- as.integer(entitlement_idx)
  state$posting_idx <- as.integer(posting_idx)
  state$effective_idx <- as.integer(effective_idx)
  state$knowledge_idx <- as.integer(knowledge_idx)
  state$cash_eligible <- cash_eligible
  state$disposition_eligible <- disposition_eligible
  state$quantity_eligible <- quantity_eligible
  state$cash_due_idx <- as.integer(cash_due_idx)
  state$disposition_due_idx <- as.integer(disposition_due_idx)
  state$quantity_due_idx <- as.integer(quantity_due_idx)
  state$clock_missing <- clock_missing
  state$clock_missing_by_pulse <- by_pulse(
    seq_len(nrow(rows))[clock_missing],
    knowledge_idx[clock_missing]
  )
  state$entitlement_missing <- entitlement_missing
  state$entitlement_missing_by_pulse <- by_pulse(
    seq_len(nrow(rows)),
    entitlement_missing_idx
  )
  state$late <- as.logical(late)
  state$quantity <- rep(NA_real_, nrow(rows))
  state$bound <- rep(FALSE, nrow(rows))
  state$cash_posted <- rep(FALSE, nrow(rows))
  state$disposition_posted <- rep(FALSE, nrow(rows))
  state$quantity_checked <- rep(FALSE, nrow(rows))
  state$settings <- settings
  state$policy <- ledgr_corporate_action_identity_decode(policy_identity)$policy
  state$identity <- policy_identity
  state$instrument_ids <- instrument_ids
  state$entitlement_by_pulse <- by_pulse(seq_len(nrow(rows)), entitlement_idx)
  state$cash_due_by_pulse <- by_pulse(seq_len(nrow(rows)), cash_due_idx)
  state$disposition_due_by_pulse <- by_pulse(
    seq_len(nrow(rows)),
    disposition_due_idx
  )
  state$quantity_due_by_pulse <- by_pulse(seq_len(nrow(rows)), quantity_due_idx)

  if (is.null(existing_postings)) {
    existing_postings <- if (all(c("source", "source_fact_id") %in% names(existing_events))) {
      keep <- !is.na(existing_events$source_fact_id)
      existing_events[keep, c("source", "source_fact_id"), drop = FALSE]
    } else {
      data.frame(source = character(), source_fact_id = character())
    }
  }
  cash_fact_ids <- ifelse(
    existing_postings$source == "corporate_action_cash",
    existing_postings$source_fact_id,
    ""
  )
  cash_fact_ids <- cash_fact_ids[!is.na(cash_fact_ids) & nzchar(cash_fact_ids)]
  disposition_fact_ids <- ifelse(
    existing_postings$source == "corporate_action_disposition",
    existing_postings$source_fact_id,
    ""
  )
  disposition_fact_ids <- disposition_fact_ids[
    !is.na(disposition_fact_ids) & nzchar(disposition_fact_ids)
  ]
  duplicated_effect <- intersect(cash_fact_ids, disposition_fact_ids)
  if (length(duplicated_effect) > 0L) {
    rlang::abort(
      paste(
        "A corporate-action source fact cannot credit a supplied cash leg",
        "and modeled disposition proceeds."
      ),
      class = c(
        "ledgr_corporate_action_double_credit",
        "ledgr_invalid_state"
      ),
      source_fact_ids = duplicated_effect
    )
  }
  if (anyDuplicated(cash_fact_ids) || anyDuplicated(disposition_fact_ids)) {
    rlang::abort(
      "A corporate-action source fact was posted more than once.",
      class = c("ledgr_duplicate_corporate_action_event", "ledgr_invalid_state")
    )
  }
  prepared_existing <- ledgr_prepare_accounting_events(existing_events, instrument_ids)
  replay_existing <- ledgr_replay_accounting_events(prepared_existing)
  state$cash_posted <- rows$fact_id %in% cash_fact_ids
  state$disposition_posted <- rows$fact_id %in% disposition_fact_ids
  if (length(carried_rows) > 0L) {
    state$quantity <- replace(state$quantity, carried_rows, carried_quantity)
    state$bound <- replace(state$bound, carried_rows, TRUE)
  }

  past <- which(
    !is.na(entitlement_idx) &
      entitlement_idx <= as.integer(start_idx) &
      as.integer(start_idx) > 1L
  )
  if (length(past) > 0L) {
    previous_pulse <- entitlement_idx[past] - 1L
    cum_boundaries <- .POSIXct(
      ifelse(previous_pulse >= 1L, as.numeric(pulses_posix)[pmax(previous_pulse, 1L)], NA_real_),
      tz = "UTC"
    )
    past_quantity <- ledgr_corporate_action_past_quantities(
      replay_existing,
      rows,
      past,
      instrument_ids,
      cum_boundaries
    )
    state$quantity <- replace(state$quantity, past, past_quantity)
    state$bound <- replace(state$bound, past, TRUE)
  }

  # One state column written by index. The column is detached while written,
  # so the write does not copy it (optimization coding style, shape 7).
  set_rows <- function(field, at, value) {
    column <- state[[field]]
    state[[field]] <- NULL
    column[at] <- value
    state[[field]] <- column
  }

  bind_boundary <- function(index, positions) {
    selected <- rows_at(state$entitlement_by_pulse, index)
    selected <- selected[!state$bound[selected]]
    if (length(selected) > 0L) {
      ids <- as.character(state$rows$parent_instrument_id[selected])
      quantity <- as.numeric(positions[match(ids, names(positions))])
      quantity[is.na(quantity)] <- 0
      set_rows("quantity", selected, quantity)
      set_rows("bound", selected, TRUE)
    }
    invisible(TRUE)
  }

  check_clocks <- function(index) {
    missing_entitlement <- rows_at(state$entitlement_missing_by_pulse, index)
    selected <- rows_at(state$clock_missing_by_pulse, index)
    if (length(selected) == 0L && length(missing_entitlement) > 0L) {
      row <- state$rows[missing_entitlement[[1L]], , drop = FALSE]
      rlang::abort(
        paste(
          "A corporate-action cash, disposition or quantity effect requires an",
          "entitlement clock; supply the fact's entitlement time."
        ),
        class = c(
          "ledgr_corporate_action_entitlement_missing",
          "ledgr_invalid_corporate_action_event",
          "ledgr_invalid_state"
        ),
        fact_id = as.character(row$fact_id[[1L]]),
        parent_instrument_id = as.character(row$parent_instrument_id[[1L]]),
        subtype = as.character(row$subtype[[1L]]),
        effective_time = row$effective_time[[1L]],
        knowledge_time = row$knowledge_time[[1L]]
      )
    }
    if (length(selected) == 0L) return(invisible(TRUE))
    row <- state$rows[selected[[1L]], , drop = FALSE]
    rlang::abort(
      paste(
        "A knowable corporate-action fact requires an entitlement or",
        "effective event clock."
      ),
      class = c(
        "ledgr_corporate_action_clock_missing",
        "ledgr_invalid_corporate_action_event",
        "ledgr_invalid_state"
      ),
      fact_id = as.character(row$fact_id[[1L]]),
      parent_instrument_id = as.character(row$parent_instrument_id[[1L]]),
      knowledge_time = row$knowledge_time[[1L]],
      entitlement_time = row$entitlement_time[[1L]],
      effective_time = row$effective_time[[1L]]
    )
  }

  has_cashflow <- function() any(state$cash_eligible)
  # Eligibility is fixed when the plan is built.
  any_disposition <- any(disposition_eligible)
  has_disposition <- function() any_disposition
  event_kinds <- function() {
    c(
      if (has_cashflow()) "CASHFLOW",
      if (has_disposition()) "DISPOSITION"
    )
  }

  check_quantity_effects <- function(index) {
    selected <- rows_at(state$quantity_due_by_pulse, index)
    selected <- selected[
      !state$quantity_checked[selected] & state$bound[selected]
    ]
    if (length(selected) == 0L) {
      return(NULL)
    }
    held <- selected[state$quantity[selected] != 0]
    # A declared refusal returns a typed stop; the fold ends the run there.
    if (length(held) > 0L &&
      identical(state$settings[["unsupported_quantity"]], "refuse")) {
      return(ledgr_corporate_action_refusal(state$rows[held, , drop = FALSE], "quantity"))
    }
    set_rows("quantity_checked", selected, TRUE)
    NULL
  }

  post_cash <- function(index, run_id, event_seq, output_handler, state_value,
                        marks = NULL) {
    selected <- rows_at(state$cash_due_by_pulse, index)
    selected <- selected[!state$cash_posted[selected] & state$bound[selected]]
    if (length(selected) == 0L) {
      return(list(state = state_value, next_event_seq = as.integer(event_seq)))
    }
    held <- selected[state$quantity[selected] != 0]
    if (length(held) > 0L &&
      (identical(state$settings[["cash_amount"]], "refuse") ||
        identical(state$settings[["cash_posting"]], "refuse"))) {
      return(list(
        state = state_value,
        next_event_seq = as.integer(event_seq),
        stopped = ledgr_corporate_action_refusal(state$rows[held, , drop = FALSE], "cash")
      ))
    }
    if (length(held) == 0L) {
      set_rows("cash_posted", selected, TRUE)
      return(list(state = state_value, next_event_seq = as.integer(event_seq)))
    }
    ids <- as.character(state$rows$parent_instrument_id[held])
    quantity <- state$quantity[held]
    gross_cash <- as.numeric(state$rows$gross_cash_per_parent_unit[held])
    cash_delta <- quantity * gross_cash
    mark <- rep(NA_real_, length(held))
    if (!is.null(marks)) mark <- as.numeric(marks[match(ids, names(marks))])
    affected_exposure <- ifelse(is.finite(mark), abs(quantity * mark), 0)
    seq_value <- as.integer(event_seq) + seq_along(held) - 1L
    event_rows <- ledgr_accounting_rows(
      event_id = paste0(run_id, "_", sprintf("%08d", seq_value)),
      run_id = rep(run_id, length(held)),
      ts_utc = rep(pulses_posix[[index]], length(held)),
      event_type = rep("CASHFLOW", length(held)),
      instrument_id = ids,
      fee = rep(0, length(held)),
      event_seq = seq_value,
      cash_delta = cash_delta,
      position_delta = rep(0, length(held)),
      source = rep("corporate_action_cash", length(held)),
      source_fact_id = as.character(state$rows$fact_id[held]),
      entitled_quantity = quantity,
      gross_cash_per_parent_unit = gross_cash,
      amount_policy_id = rep(state$identity$cash_amount, length(held)),
      posting_policy_id = rep(state$identity$cash_posting, length(held)),
      late_arrival = as.logical(state$late[held]),
      affected_marked_exposure = affected_exposure
    )
    output_handler$append_event_rows(event_rows)
    # Match ledger replay: rounding once per credit can change the next decision.
    state_value$cash <- ledgr_cash_scan(state_value$cash, cash_delta)[[length(held)]]
    set_rows("cash_posted", selected, TRUE)
    list(
      state = state_value,
      next_event_seq = as.integer(event_seq) + nrow(event_rows)
    )
  }

  post_disposition <- function(index,
                               run_id,
                               event_seq,
                               output_handler,
                               state_value,
                               valuation) {
    none <- list(
      state = state_value,
      next_event_seq = as.integer(event_seq),
      dispositions = 0L,
      stopped = NULL
    )
    selected <- rows_at(state$disposition_due_by_pulse, index)
    selected <- selected[
      !state$disposition_posted[selected] & state$bound[selected]
    ]
    if (length(selected) == 0L) {
      return(none)
    }

    ids <- as.character(state$rows$parent_instrument_id[selected])
    position_names <- names(state_value$positions)
    if (is.null(position_names) &&
      length(state_value$positions) == length(state$instrument_ids)) {
      position_names <- state$instrument_ids
    }
    before <- as.numeric(state_value$positions[match(ids, position_names)])
    before[is.na(before)] <- 0
    held <- which(before != 0)
    if (length(held) == 0L) {
      state$disposition_posted <- replace(
        state$disposition_posted,
        selected,
        TRUE
      )
      return(none)
    }
    selected <- selected[held]
    ids <- ids[held]

    # Scheduled rows are settlement evidence. A refused or unpriceable row
    # stops typed, which also keeps the lifetime path from disposing the
    # holding on this pulse.
    resolved <- ledgr_terminal_resolve_scheduled(state$policy, ids, valuation)
    blocked <- resolved$outcome != "dispose"
    if (any(blocked)) {
      refused <- any(resolved$outcome == "refuse")
      return(c(none[c("state", "next_event_seq", "dispositions")], list(
        stopped = list(
          ids = ids[blocked],
          reason_code = if (refused) {
            "terminal_settlement_unsupported"
          } else {
            "terminal_mark_unavailable"
          },
          reasons = ifelse(
            resolved$outcome[blocked] == "refuse",
            "terminal_settlement_unsupported",
            paste("terminal_mark_unavailable", resolved$choice[blocked], sep = "|")
          )
        )
      )))
    }

    mark_meta <- ledgr_terminal_mark_meta(
      resolved,
      valuation,
      pulses_posix[[index]]
    )
    posted <- ledgr_disposition_post(
      ids = ids,
      price = resolved$price,
      source = rep("corporate_action_disposition", length(ids)),
      source_fact_id = as.character(state$rows$fact_id[selected]),
      disposition_policy_id = resolved$policy_id,
      disposition_choice = resolved$choice,
      disposition_basis = resolved$basis,
      mark_source = mark_meta$source,
      mark_source_ts_utc = mark_meta$source_ts,
      mark_age = mark_meta$age,
      ts = pulses_posix[[index]],
      run_id = run_id,
      event_seq = event_seq,
      output_handler = output_handler,
      state_value = state_value,
      instrument_ids = state$instrument_ids,
      exposure_mark = resolved$reference
    )
    state$disposition_posted <- replace(
      state$disposition_posted,
      selected,
      TRUE
    )
    list(
      state = posted$state,
      next_event_seq = posted$next_event_seq,
      dispositions = posted$dispositions,
      stopped = NULL
    )
  }

  # The rows a carried successor window continues (LDG-3064): bound by pulse
  # `last_idx + 1` and eligible, but with a posting, effective or knowledge
  # clock after `last_idx`, so one run would settle them later. A clock
  # before this plan's first pulse that no predecessor carried means one run
  # never settles the row, and it is not carried. Called on a plan rebuilt
  # from the predecessor's ledger (`start_idx` past its last pulse), whose
  # pulses end with the successor's first pulse.
  carry_out <- function(last_idx) {
    last_number <- as.numeric(pulses_posix[[last_idx]])
    after <- function(idx, clock) {
      (!is.na(idx) & idx > last_idx) | (is.na(idx) & !is.na(clock) & clock > last_number)
    }
    rows <- state$rows
    effective <- as.numeric(as.POSIXct(rows$effective_time, tz = "UTC"))
    knowledge <- as.numeric(as.POSIXct(rows$knowledge_time, tz = "UTC"))
    known_later <- after(state$knowledge_idx, knowledge)
    effective_later <- after(state$effective_idx, effective)
    effective_reached <- !is.na(state$effective_idx) | effective_later
    cash <- state$cash_eligible & !state$cash_posted &
      (is.na(state$posting_idx) | state$posting_idx > last_idx | known_later)
    effect <- (state$disposition_eligible & !state$disposition_posted) |
      state$quantity_eligible
    effect <- effect & effective_reached & (effective_later | known_later)
    # A decision (28) or (33) row whose effective clock this window reached but
    # which becomes known after it refuses in the successor, as in one run;
    # it carries with no entitled quantity.
    unentitled <- state$entitlement_missing & !is.na(state$effective_idx) &
      state$effective_idx <= last_idx & known_later
    selected <- which((state$bound & (cash | effect)) | unentitled)
    if (length(selected) == 0L) return(NULL)
    posting <- state$posting_idx[selected]
    posting_ts <- rep("", length(selected))
    inside <- !is.na(posting) & posting <= length(pulses_posix)
    posting_ts[inside] <- format(pulses_posix[posting[inside]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    quantity <- as.numeric(state$quantity[selected])
    quantity[state$entitlement_missing[selected]] <- 0
    data.frame(
      fact_id = as.character(rows$fact_id[selected]),
      quantity = quantity,
      posting_ts_utc = posting_ts,
      stringsAsFactors = FALSE
    )
  }

  structure(
    list(
      carry_out = carry_out,
      bind_boundary = bind_boundary,
      check_clocks = check_clocks,
      post = post_cash,
      post_cash = post_cash,
      post_disposition = post_disposition,
      check_quantity_effects = check_quantity_effects,
      has_cashflow = has_cashflow,
      has_disposition = has_disposition,
      event_kinds = event_kinds,
      state = state
    ),
    class = "ledgr_corporate_action_plan"
  )
}
