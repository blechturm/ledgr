# The corporate-action topic's refusals whose literal message neither
# contracts.md nor a pin gate record carries, made on the pin by capture.R.
# Each case builds a carried opening's pending rows and normalizes them, as
# tests/testthat/test-fold-corporate-actions.R does (LTB-0823): one invalid
# posting instant between two valid ones, or a single invalid one.
carried <- function(posting) {
  list(pending = list(fact_id = paste0("f", seq_along(posting)), quantity = as.list(seq_along(posting)),
                      posting_ts_utc = as.list(posting)))
}
among_valid <- function(bad) ledgr:::ledgr_opening_carried_normalize(carried(c("2021-01-07T21:00:00Z", bad, "2021-01-11T21:00:00Z")))

cases <- list(
  carried_other_form = function() among_valid("2021-01-08 21:00:00"),
  carried_trailing_text = function() among_valid("2021-01-08T21:00:00Z+01"),
  carried_unpadded = function() among_valid("2021-1-8T21:00:00Z"),
  carried_nonexistent_date = function() among_valid("2021-02-30T21:00:00Z"),
  carried_hour_out_of_range = function() among_valid("2021-01-08T25:00:00Z"),
  carried_not_an_instant = function() among_valid("x"),
  carried_single_date = function() ledgr:::ledgr_opening_carried_normalize(carried("2021-01-08"))
)

# Additional independent module inputs.
corporate_action_cash_rows <- function(entitlement,
                                       knowledge = entitlement,
                                       effective = entitlement,
                                       amount = 1.25) {
  data.frame(
    fact_id = "dividend-1",
    subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA",
    entitlement_time = as.POSIXct(entitlement, tz = "UTC"),
    effective_time = as.POSIXct(effective, tz = "UTC"),
    knowledge_time = as.POSIXct(knowledge, tz = "UTC"),
    complete = TRUE,
    provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = amount,
    gross_cash_validated = TRUE,
    recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE,
    source = "cash_fixture",
    stringsAsFactors = FALSE
  )
}

corporate_action_cash_bars <- function() {
  ts <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  data.frame(
    instrument_id = "AAA",
    ts_utc = ts,
    open = c(100, 90, 45, 46),
    high = c(100, 90, 45, 46),
    low = c(100, 90, 45, 46),
    close = c(100, 90, 45, 46),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

corporate_action_cash_plan_fixture <- function(posting = "effective_close",
                                               knowledge_day = 1L) {
  pulses <- corporate_action_cash_bars()$ts_utc
  rows <- corporate_action_cash_rows(
    entitlement = pulses[[2L]],
    effective = pulses[[4L]],
    knowledge = pulses[[knowledge_day]]
  )
  rows$snapshot_id <- "snapshot-test"
  policy <- ledgr_corporate_actions(cash_posting = posting)
  plan <- ledgr:::ledgr_corporate_action_plan(
    rows = rows,
    policy_identity = ledgr:::ledgr_corporate_action_policy_identity(policy),
    pulses_posix = pulses,
    instrument_ids = "AAA",
    start_idx = 1L
  )
  list(plan = plan, pulses = pulses)
}

corporate_action_disposition_rows <- function(pulses,
                                              subtype = "cash_acquisition") {
  data.frame(
    fact_id = "acquisition-1",
    subtype = subtype,
    parent_instrument_id = "AAA",
    entitlement_time = pulses[[2L]],
    effective_time = pulses[[2L]],
    knowledge_time = pulses[[1L]],
    complete = TRUE,
    provenance_tier = "snapshot_bound",
    gross_cash_validated = FALSE,
    recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE,
    source = "disposition_fixture",
    stringsAsFactors = FALSE
  )
}

corporate_action_disposition_valuation <- function(mark = 90,
                                                   reference = mark,
                                                   age = 0L,
                                                   source = "current_close") {
  list(
    mark = c(AAA = mark),
    reference = c(AAA = reference),
    age = c(AAA = as.integer(age)),
    permissible = c(AAA = is.finite(mark)),
    frozen = c(AAA = FALSE),
    source = c(AAA = source),
    source_ts = stats::setNames(
      as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
      "AAA"
    )
  )
}

corporate_action_disposition_plan <- function(policy = ledgr_corporate_actions()) {
  pulses <- as.POSIXct(
    paste(as.Date("2020-01-01") + 0:2, "16:00:00"),
    tz = "UTC"
  )
  plan <- ledgr:::ledgr_corporate_action_plan(
    rows = corporate_action_disposition_rows(pulses),
    policy_identity = ledgr:::ledgr_corporate_action_policy_identity(policy),
    pulses_posix = pulses,
    instrument_ids = "AAA"
  )
  plan$bind_boundary(2L, c(AAA = 2))
  list(plan = plan, pulses = pulses)
}

# LDG-3164 (decision 10, category 1): the settlement state carries a typed
# lot book (AAA at book position 1).
corporate_action_disposition_state <- function() {
  list(
    cash = 1000,
    positions = c(AAA = 2),
    lot_state = ledgr:::ledgr_lot_book_from_opening(
      "AAA",
      positions = c(AAA = 2),
      cost_basis = c(AAA = 100)
    )
  )
}

cases$duplicate_cash_fact <- function() {

  fixture <- corporate_action_cash_plan_fixture()
  rows <- list()
  handler <- list(append_event_rows = function(value) rows[[length(rows) + 1L]] <<- value)
  state <- list(cash = 1000, positions = c(AAA = 2))
  fixture$plan$bind_boundary(1L, state$positions)
  fixture$plan$bind_boundary(2L, state$positions)
  state$positions[["AAA"]] <- 0
  result <- fixture$plan$post(
    2L, "plan-run", 1L, handler, state,
    marks = c(AAA = 90)
  )

  event <- rows[[1L]]

  again <- fixture$plan$post(
    2L, "plan-run", result$next_event_seq, handler, result$state,
    marks = c(AAA = 90)
  )

  delayed <- corporate_action_cash_plan_fixture(knowledge_day = 3L)
  delayed$plan$bind_boundary(2L, c(AAA = 2))
  no_post <- delayed$plan$post(2L, "late-run", 1L, handler, state)
  late <- delayed$plan$post(3L, "late-run", 1L, handler, state)

  next_open <- corporate_action_cash_plan_fixture(posting = "next_open")
  next_open$plan$bind_boundary(2L, c(AAA = 2))
  held <- next_open$plan$post(2L, "next-run", 1L, handler, state)
  posted <- next_open$plan$post(3L, "next-run", 1L, handler, state)

  buyer <- corporate_action_cash_plan_fixture()
  buyer$plan$bind_boundary(2L, c(AAA = 0))
  buyer_state <- list(cash = 1000, positions = c(AAA = 2))
  buyer_result <- buyer$plan$post(2L, "buyer-run", 1L, handler, buyer_state)

  strict <- corporate_action_cash_plan_fixture()
  strict$plan$state$settings[["cash_amount"]] <- "refuse"
  strict$plan$bind_boundary(2L, c(AAA = 2))
  # A declared refusal returns a typed stop and posts nothing (Cut 12 LDG-2997).
  refused <- strict$plan$post(2L, "strict-run", 1L, handler, state)

  duplicate_row <- rows[[1L]]
  duplicate_events <- rbind(duplicate_row, duplicate_row)
  duplicate_events$event_id <- c("duplicate-1", "duplicate-2")
  duplicate_events$event_seq <- 1:2
  ledgr:::ledgr_corporate_action_plan(
      rows = corporate_action_cash_plan_fixture()$plan$state$rows,
      policy_identity = corporate_action_cash_plan_fixture()$plan$state$identity,
      pulses_posix = fixture$pulses,
      instrument_ids = "AAA",
      existing_events = duplicate_events,
      start_idx = 3L
    )
}
cases$disposition_vendor_subtype <- function() {

  fixture <- corporate_action_disposition_plan()
  emitted <- list()
  handler <- list(
    append_event_rows = function(rows) emitted[[length(emitted) + 1L]] <<- rows
  )
  result <- fixture$plan$post_disposition(
    index = 2L,
    run_id = "disposition-core",
    event_seq = 1L,
    output_handler = handler,
    state_value = corporate_action_disposition_state(),
    valuation = corporate_action_disposition_valuation()
  )
  event <- emitted[[1L]]

  prepared <- ledgr:::ledgr_prepare_accounting_events(emitted[[1L]], "AAA")
  replay <- ledgr:::ledgr_replay_accounting_events(
    prepared,
    initial_cash = 1000,
    initial_positions = c(AAA = 2),
    lot_state = ledgr:::ledgr_lot_book_from_opening(
      "AAA",
      positions = c(AAA = 2),
      cost_basis = c(AAA = 100)
    )
  )

  forbidden <- emitted[[1L]]
  forbidden$vendor_subtype <- "MERGER"
  ledgr:::ledgr_prepare_accounting_events(forbidden, "AAA")
}
cases$double_credit <- function() {
  pulses <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  rows <- data.frame(
    fact_id = "acquisition-1",
    subtype = "mixed_acquisition",
    parent_instrument_id = "AAA",
    entitlement_time = pulses[[2L]],
    effective_time = pulses[[2L]],
    knowledge_time = pulses[[1L]],
    complete = TRUE,
    gross_cash_per_parent_unit = 65,
    gross_cash_validated = TRUE,
    recipient_instrument_id = "BBB",
    recipient_identity_validated = TRUE,
    recipient_quantity_per_parent_unit = 0.5,
    recipient_quantity_validated = TRUE,
    stringsAsFactors = FALSE
  )
  events <- rbind(
    ledgr:::ledgr_accounting_rows(
      event_id = "cash", run_id = "r",
      ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"),
      event_type = "CASHFLOW", instrument_id = "AAA", side = NA_character_,
      qty = NA_real_, price = NA_real_, fee = 0, event_seq = 1L,
      cash_delta = 1, position_delta = 0, source = "corporate_action_cash",
      source_fact_id = "acquisition-1", entitled_quantity = 1,
      gross_cash_per_parent_unit = 1, amount_policy_id = "gross",
      posting_policy_id = "effective_close", late_arrival = FALSE,
      affected_marked_exposure = 0
    ),
    ledgr:::ledgr_accounting_rows(
      event_id = "disposition", run_id = "r",
      ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
      event_type = "DISPOSITION", instrument_id = "AAA", side = NA_character_,
      qty = 1, price = 10, fee = 0, event_seq = 2L,
      cash_delta = 10, position_delta = -1,
      source = "corporate_action_disposition", source_fact_id = "acquisition-1",
      disposition_policy_id = "p", disposition_choice = "last_mark",
      disposition_basis = "evidence", mark_source = "current_close",
      mark_source_ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
      mark_age = 0L, affected_marked_exposure = 10,
      position_before = 1, realized_model_pnl = 0
    )
  )
  ledgr:::ledgr_corporate_action_plan(
      rows,
      ledgr:::ledgr_corporate_action_policy_identity(
        ledgr_corporate_actions_research()
      ),
      pulses,
      c("AAA", "BBB"),
      existing_events = events
    )
}
cases$invalid_fidelity <- function() ledgr:::ledgr_corporate_action_fidelity("evidenced")
