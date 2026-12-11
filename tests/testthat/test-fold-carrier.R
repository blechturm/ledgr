# Typed fold carrier: the opening import, the typed lot book and its kernel
# operations, the code dictionaries, the debug-only group checks and stored
# replay.
# contracts.md#contract-execution-fold-carrier
#
# Independent references: the pin's recorded outcomes in fixtures/fold-carrier/
# (the old engine at 7f65733f; PROVENANCE.md there) and hand arithmetic beside
# each assertion. The pin's other lot streams and simple books are replayed by
# test-fold-accounting.R and are not repeated here.

# A fixture cell as numbers: elements joined by ";", an empty cell as an empty
# vector, "NA" as a missing element.
cell <- function(s) {
  parts <- if (nzchar(s)) strsplit(s, ";", fixed = TRUE)[[1L]] else character()
  out <- rep(NA_real_, length(parts))
  out[parts != "NA"] <- as.numeric(parts[parts != "NA"])
  out
}

book_fields <- c("offset", "capacity", "head", "tail", "lot_qty", "lot_price", "net_by_inst", "cost_basis_by_inst",
                 "total_cost_basis", "realized_pnl", "realized_comp")
applied_fields <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
                    "event_realized", "event_cost_basis")

# Compares a result (a list, or the refusal it raised) with a frozen row:
# the refusal's first class and message, or each named field as numbers.
expect_pinned <- function(got, frozen, fields, label) {
  if (inherits(got, "error")) {
    testthat::expect_identical(c(class(got)[[1L]], conditionMessage(got)),
                               c(frozen$refusal_class, frozen$refusal_message), label = label)
    return(invisible())
  }
  testthat::expect_true(is.na(frozen$refusal_class), label = paste(label, "is refused by the pin"))
  for (k in fields) testthat::expect_identical(as.numeric(got[[k]]), cell(frozen[[k]]), label = paste(label, k))
}

test_that("opening import builds the pin's lot books and refuses what the pin refused", {
  frozen <- fixture_table("fold-carrier", "opening-import.csv",
                          na = c("refusal_class", "refusal_message"))
  for (i in seq_len(nrow(frozen))) {
    got <- tryCatch(do.call(ledgr:::ledgr_lot_book_from_opening, eval(str2lang(frozen$args[[i]]))), error = identity)
    expect_pinned(got, frozen[i, ], book_fields, frozen$case[[i]])
  }
})

test_that("a single fill gives the pin's book and applied row, leaves its input book unchanged and computes no cash", {
  frozen <- fixture_table("fold-carrier", "single-fill.csv",
                          na = c("refusal_class", "refusal_message"))
  # test-fold-accounting.R replays the pilot's five cases of this selection.
  frozen <- frozen[!frozen$case %in% c("close_exact_long", "close_exact_short", "close_through", "close_one_ulp_over",
                                       "two_live_lots"), ]
  expect_identical(nrow(frozen), 16L)
  for (i in seq_len(nrow(frozen))) {
    f <- frozen[i, ]
    book <- eval(str2lang(f$book))
    before <- unserialize(serialize(book, NULL))
    got <- tryCatch(ledgr:::ledgr_lot_fill(book, as.integer(cell(f$pos)), as.integer(cell(f$side)), cell(f$qty),
                                           cell(f$price), cell(f$fee)), error = identity)
    expect_identical(book, before, label = paste(f$case, "input book"))
    expect_pinned(if (inherits(got, "error")) got else got$book, f, book_fields, f$case)
    if (inherits(got, "error")) next
    expect_pinned(got$applied, f, applied_fields, f$case)
    # Exactly the book and the applied rows, with the contract's fields: no cash.
    expect_identical(list(names(got), names(got$book), names(got$applied)),
                     list(c("book", "applied"), book_fields, applied_fields), label = f$case)
  }
})

test_that("the lot kernel replays the pin's Kahan, disposition, earliest-row and through-lot streams step for step", {
  rows <- fixture_table("fold-carrier", "kernel-stream-rows.csv", integer = c("step", "row"),
                        na = c("operation", "pos", "side", "qty", "price", "fee", "realized_model_pnl", "new_run",
                               applied_fields))
  steps <- fixture_table("fold-carrier", "kernel-stream-steps.csv", integer = "step",
                         na = c("start", "refusal_class", "refusal_message"))
  # The other five streams of this selection are the pilot's.
  streams <- c("kahan_carried_compensation", "refuse_dispositions", "refuse_earliest_row", "refuse_nonfinite_rows",
               "refuse_through", "refuse_two_violations_one_row")
  steps <- steps[steps$stream %in% streams, ]
  expect_setequal(unique(steps$stream), streams)
  num <- function(x) as.numeric(x)
  for (stream in streams) {
    book <- NULL
    for (i in which(steps$stream == stream)) {
      s <- steps[i, ]
      if (!is.na(s$start)) book <- eval(str2lang(s$start))
      a <- rows[rows$stream == stream & rows$step == s$step, ]
      pos <- as.integer(a$pos)
      args <- switch(s$op,
        fill = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price), fee = num(a$fee)),
        opening = list(pos = pos, qty = num(a$qty), price = num(a$price)),
        disposition = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price),
                           realized_model_pnl = num(a$realized_model_pnl)))
      label <- paste(stream, "step", s$step)
      got <- tryCatch(do.call(get(paste0("ledgr_lot_", s$op), envir = asNamespace("ledgr")), c(list(book), args)),
                      error = identity)
      expect_pinned(if (inherits(got, "error")) got else got$book, s,
                    c("net_by_inst", "total_cost_basis", "realized_pnl", "realized_comp"), label)
      if (inherits(got, "error")) next
      book <- got$book
      for (k in applied_fields) expect_identical(got$applied[[k]], num(a[[k]]), label = paste(label, k))
    }
  }
})

test_that("a corrupt imported lot book refuses at fold entry, while imported positions are kept as given", {
  ids <- c("AAA", "BBB", "CCC")
  # AAA short 1 at 5 and CCC long 2 at 10, imported with 100 cash.
  opening <- ledgr:::ledgr_lot_book_from_opening(ids, c(CCC = 2, AAA = -1), c(CCC = 10, AAA = 5))
  import <- function(book, positions = NULL) {
    ledgr:::ledgr_carrier_import_state(list(cash = 100, positions = positions, lot_state = book), ids)
  }
  imported <- import(opening, c(CCC = 2, AAA = -1))
  # Openings are mapped onto the run axis as an unnamed double vector.
  expect_identical(list(imported$cash, imported$positions, imported$lot_state$net_by_inst),
                   list(100, c(-1, 0, 2), c(-1, 0, 2)))
  # The accepted validation limits: a book reached by a fill carries its own
  # rounding, and positions that differ from the lots in the last bits stay.
  filled <- ledgr:::ledgr_lot_fill(opening, 2L, 1L, 0.1 + 0.2, 1 / 3, 0)$book
  expect_identical(import(filled)$lot_state, filled)
  expect_identical(import(opening, c(AAA = -1 + 2^-52, CCC = 2))$positions, c(-1 + 2^-52, 0, 2))
  # Without a lot book the import holds an empty one.
  expect_identical(ledgr:::ledgr_carrier_import_state(list(cash = 1, positions = NULL), ids)$lot_state,
                   ledgr:::ledgr_lot_book(3L))
  # Each corrupt book refuses with the pin's recorded class chain and message.
  pin <- fixture_table("fold-carrier", "refusals.csv")
  expect_refusal <- function(expr, id) {
    refused <- tryCatch(expr, error = identity)
    expect_identical(c(paste(class(refused), collapse = "/"), conditionMessage(refused)),
                     unlist(pin[pin$id == id, c("class", "message")], use.names = FALSE), label = id)
  }
  # A live lot without a quantity; a cached net on the flat BBB; a lot bought
  # for a fourth instrument off the run axis.
  dead <- opening
  dead$lot_qty[[dead$offset[[1L]] + dead$head[[1L]]]] <- NA_real_
  expect_refusal(import(dead), "dead_live_slot")
  flat <- opening
  flat$net_by_inst[[2L]] <- 1e-300
  expect_refusal(import(flat), "flat_net_nonzero")
  off_axis <- ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book_extend(opening, 4L), 4L, 1L, 1, 1)$book
  expect_refusal(import(off_axis), "held_off_axis")
})

test_that("the code dictionaries hold the contract's tokens in order, and code 0 decodes to the empty string", {
  ns <- asNamespace("ledgr")
  expect_identical(ns$.ledgr_carrier_restriction_levels,
                   c("trading_halted", "quotation_only", "status_unknown", "status_unknown_or_conflicting",
                     "lifetime_inactive", "valuation_frozen"))
  expect_identical(ns$.ledgr_carrier_mark_source_levels,
                   c("missing", "expired_close", "current_close", "stale_close", "frozen_close"))
  reasons <- c("final_pulse_no_execution", "execution_bar_missing", "insufficient_cash",
               "membership_changed_before_execution", "trading_halted", "quotation_only", "status_unknown",
               "status_unknown_or_conflicting", "lifetime_inactive")
  expect_identical(ns$.ledgr_plan_reason_levels, reasons)
  expect_identical(ns$.ledgr_plan_kind_levels, c("FILL", "CASHFLOW", "DISPOSITION"))
  expect_identical(ns$ledgr_carrier_segment_text(0L, 0L, integer(), reasons)$reasons, "")
})

test_that("an empty lot operation keeps the book and returns typed empty applied rows", {
  # AAA long 2 at 100 and 1.5 at 102, BBB short 3 at 50, CCC empty.
  book <- ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book(3L), 1L, 1L, 2, 100, 0.5)$book
  book <- ledgr:::ledgr_lot_fill(book, 1L, 1L, 1.5, 102, 0)$book
  book <- ledgr:::ledgr_lot_fill(book, 2L, -1L, 3, 50, 0.25)$book
  empty <- list(opening = ledgr:::ledgr_lot_opening(book, integer(), numeric(), numeric()),
                fill = ledgr:::ledgr_lot_fill(book, integer(), integer(), numeric(), numeric()),
                disposition = ledgr:::ledgr_lot_disposition(book, integer(), integer(), numeric(), numeric()))
  for (op in names(empty)) {
    expect_identical(empty[[op]]$book, book, label = op)
    expect_identical(empty[[op]]$applied, stats::setNames(rep(list(numeric()), 8L), applied_fields), label = op)
  }
})

test_that("reason segments preserve first-emission order and remove repeated tokens within each row", {
  # The adapter's input is a provider view with repeated reasons on row one.
  provider <- list(execution_view = function(cutoff, ids) {
    list(member = stats::setNames(c(TRUE, TRUE), ids), restricted = stats::setNames(c(TRUE, TRUE), ids),
      reasons = stats::setNames(c("quotation_only|trading_halted|quotation_only", "lifetime_inactive|trading_halted"), ids))
  })
  view <- ledgr:::ledgr_carrier_execution_view(provider, 1704292200, c("AAA", "BBB"))
  expect_identical(view$reason_count, c(2L, 2L))
  expect_identical(view$reason_code, c(6L, 5L, 9L, 5L))
  text <- ledgr:::ledgr_carrier_segment_text(view$reason_offset, view$reason_count, view$reason_code,
    ledgr:::.ledgr_plan_reason_levels)
  expect_identical(text$reason, c("quotation_only", "lifetime_inactive"))
  expect_identical(text$reasons, c("quotation_only|trading_halted", "lifetime_inactive|trading_halted"))
})

test_that("stored replay applies one kernel operation per event and adds each cash effect once, in event order", {
  # Openings A 1.5 at 10.25, A 1.75 at 10.5, B 0.5 at 21 and C -2 at 30; sales
  # of A 2.5 at 11.37 (fee 0.4) and B 1.25 at 20.11 (fee 0.2); corporate cash
  # of 3.5 on A; buys of B 3 at 19.5 and C 0.75 at 33.3 (fee 0.1).
  na <- function(at, value, type = NA) replace(rep(type, 9L), at, value)
  cash <- c(0, 0, 0, 0, 2.5 * 11.37 - 0.4, 1.25 * 20.11 - 0.2, 3.5, -(3 * 19.5), -(0.75 * 33.3 + 0.1))
  events <- ledgr:::ledgr_accounting_rows(event_id = paste0("e", 1:9), run_id = "r",
    ts_utc = as.POSIXct("2020-01-02 21:00:00", tz = "UTC") + 86400 * c(0, 0, 0, 0, 1, 1, 1, 2, 2),
    event_type = c(rep("CASHFLOW", 4L), "FILL", "FILL", "CASHFLOW", "FILL", "FILL"),
    instrument_id = c("A", "A", "B", "C", "A", "B", "A", "B", "C"), side = c(NA, NA, NA, NA, "SELL", "SELL", NA, "BUY", "BUY"),
    qty = c(1.5, 1.75, 0.5, -2, 2.5, 1.25, NA, 3, 0.75), price = c(10.25, 10.5, 21, 30, 11.37, 20.11, NA, 19.5, 33.3),
    fee = c(0, 0, 0, 0, 0.4, 0.2, 0, 0, 0.1), cash_delta = cash,
    position_delta = c(1.5, 1.75, 0.5, -2, -2.5, -1.25, 0, 3, 0.75),
    source = na(c(1:4, 7L), c(rep("opening_position", 4L), "corporate_action_cash"), NA_character_),
    source_fact_id = na(7L, "cash-7", NA_character_), entitled_quantity = na(7L, 1, NA_real_),
    gross_cash_per_parent_unit = na(7L, 3.5, NA_real_), amount_policy_id = na(7L, "gross", NA_character_),
    posting_policy_id = na(7L, "effective_close", NA_character_), late_arrival = na(7L, FALSE),
    affected_marked_exposure = na(7L, 0, NA_real_), event_seq = 1:9)
  prepared <- ledgr:::ledgr_prepare_accounting_events(events, c("A", "B", "C"))
  replay <- ledgr:::ledgr_replay_accounting_events(prepared, initial_cash = 50)
  # The same events one kernel operation at a time.
  book <- ledgr:::ledgr_lot_book(3L)
  pos <- match(events$instrument_id, c("A", "B", "C"))
  for (i in c(1:6, 8:9)) {
    out <- if (i <= 4L) {
      ledgr:::ledgr_lot_opening(book, pos[[i]], events$qty[[i]], events$price[[i]])
    } else {
      ledgr:::ledgr_lot_fill(book, pos[[i]], if (events$side[[i]] == "BUY") 1L else -1L, events$qty[[i]],
                             events$price[[i]], events$fee[[i]])
    }
    book <- out$book
    for (k in c("event_realized", "event_cost_basis", "position_after", "close_qty", "open_qty")) {
      expect_identical(replay[[k]][[i]], out$applied[[k]], label = paste("event", i, k))
    }
  }
  expect_identical(replay$lot_state, book)
  expect_identical(unname(replay$positions), book$net_by_inst)
  # Cash adds each published effect once, one at a time in event order.
  expect_identical(replay$cash, Reduce(`+`, cash, 50))
})

test_that("a malformed plan hand-off refuses at its debug-only carrier check", {
  # Two instruments, one actionable fill: AAA bought 2 at 10 with no fee.
  plan <- ledgr:::ledgr_plan_pulse(context_pos = 1:2, target_qty = c(2, 0), position = c(0, 0), actionable_k = 1L,
    member = c(TRUE, TRUE), exec_ts = 1704292200, next_open = c(10, 20),
    execution_view = list(member = TRUE, restricted = FALSE, reason_offset = 0L, reason_count = 0L,
                          reason_code = integer()),
    epoch_valid = TRUE, cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero()), cash = 100,
    instrument_ids = c("AAA", "BBB"))
  check <- function(x) ledgr:::ledgr_carrier_plan(x, context_pos = 1:2, actionable_k = 1L, n_run = 2L)
  expect_identical(check(plan), plan)
  broken <- list(storage_type = within(plan, fill$pos <- as.numeric(fill$pos)),
                 short_column = within(plan, fill$price <- numeric()),
                 off_axis = within(plan, fill$pos <- 3L))
  for (name in names(broken)) {
    refused <- tryCatch(check(broken[[name]]), error = identity)
    expect_s3_class(refused, "ledgr_invalid_pulse_plan")
    expect_s3_class(refused, "ledgr_invalid_fold_execution")
  }
})

test_that("the held valuation adapter maps each holding to its context ordinal and run position, and its debug-only check refuses a malformed record", {
  # Run axis AAA, BBB, CCC holding 2, 0 and 5; the context is CCC, BBB, AAA.
  view <- list(axis = c("CCC", "BBB", "AAA"), held_k = c(1L, 3L),
    lifetime = c(CCC = "known_active", AAA = "known_inactive"), terminal_event = c(CCC = "", AAA = "bankruptcy"),
    lifetime_fact_id = c(CCC = "", AAA = "f1"))
  valuation <- list(mark = c(CCC = 10, AAA = NA), reference = c(CCC = 10, AAA = 9),
    source_ts = .POSIXct(c(CCC = 1704297600, AAA = 1704211200), tz = "UTC"), age = c(CCC = 0L, AAA = 7L),
    source = c(CCC = "current_close", AAA = "expired_close"), permissible = c(CCC = TRUE, AAA = FALSE),
    frozen = c(CCC = FALSE, AAA = FALSE), priced = c(CCC = TRUE, AAA = FALSE))
  position <- c(2, 0, 5)
  out <- ledgr:::ledgr_carrier_held_valuation(view, valuation, c("AAA", "BBB", "CCC"), position)
  expect_identical(out$context_pos, c(3L, 2L, 1L))
  record <- list(context_k = c(1L, 3L), pos = c(3L, 1L), lifetime = c(2L, 3L), terminal_event = c("", "bankruptcy"),
    lifetime_fact_id = c("", "f1"), mark = c(10, NA), reference = c(10, 9), source_ts = c(1704297600, 1704211200),
    mark_age = c(0L, 7L), mark_source = c(3L, 2L), priced = c(TRUE, FALSE), permissible = c(TRUE, FALSE),
    frozen = c(FALSE, FALSE))
  expect_identical(out$record, record)
  check <- function(x, held = position) {
    ledgr:::ledgr_carrier_new(x, "held_valuation", 3L, list(context_pos = out$context_pos, position = held))
  }
  expect_identical(check(record), record)
  # No holding: typed length-zero columns.
  empty <- lapply(record, `[`, 0L)
  expect_identical(check(empty, c(0, 0, 0)), empty)
  broken <- list(
    field_order = record[c(2L, 1L, 3:13)],
    storage_type = within(record, pos <- as.numeric(pos)),
    short_column = within(record, mark <- numeric()),
    missing_code = within(record, lifetime[[1L]] <- NA_integer_),
    missing_flag = within(record, frozen[[2L]] <- NA),
    permuted_mapping = within(record, pos <- rev(pos)),
    incomplete_coverage = lapply(record, `[`, 1L),
    priced_without_mark = within(record, priced[[2L]] <- TRUE),
    negative_age = within(record, mark_age[[1L]] <- -1L),
    code_outside_dictionary = within(record, mark_source[[1L]] <- 9L),
    infinite_mark = within(record, mark[[1L]] <- Inf))
  for (name in names(broken)) {
    expect_s3_class(tryCatch(check(broken[[name]]), error = identity), "ledgr_internal_error")
  }
  # An entry for an instrument that is not held.
  expect_s3_class(tryCatch(check(record, c(2, 0, 0)), error = identity), "ledgr_internal_error")
})

test_that("the scheduled-skip debug comparison refuses unequal views and refusals, and leaves the valuation's counters as the held view does", {
  # AAA held and known inactive, BBB a member that is not held.
  ids <- c("AAA", "BBB")
  pos <- c(2, 0)
  ts <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC")
  provider <- function(held_label = "bankruptcy", refuse = function(held_only) NULL) {
    list(decision_view = function(cutoff, positions, held_only = FALSE) {
      refusal <- refuse(held_only)
      if (!is.null(refusal)) stop(refusal)
      if (held_only) {
        return(list(axis = ids, held_k = which(positions != 0), lifetime = c(AAA = "known_inactive"),
                    terminal_event = c(AAA = held_label), lifetime_fact_id = c(AAA = "")))
      }
      named <- function(x) stats::setNames(x, ids)
      list(axis = ids, member = named(c(TRUE, TRUE)), held = named(pos != 0), target_restricted = named(c(TRUE, FALSE)),
           target_restriction_reasons = named(c("lifetime_inactive", "")), status = named(c("active", "active")),
           lifetime = named(c("known_inactive", "known_active")), terminal_event = named(c("bankruptcy", "")),
           lifetime_fact_id = named(c("", "")))
    })
  }
  state <- function() ledgr:::ledgr_availability_valuation_state(list(close = matrix(c(10, 20), 2)), ids, ts, 1L)
  compare <- function(p, vs = state()) {
    tryCatch(ledgr:::ledgr_marks_pulse_differential(p, vs, 1L, ts, pos, ids, character(), ledgr::ledgr_corporate_actions()),
             error = identity)
  }
  # Equal views: the held form comes back, and the state reports the lookups
  # of the held build alone.
  production <- state()
  compared <- state()
  held <- ledgr:::ledgr_marks_pulse(provider(), production, 1L, ts, pos, ids, held_only = TRUE)
  expect_identical(compare(provider(), compared), held)
  expect_identical(compared$stats(), production$stats())
  # A holding's fact that differs between the two views.
  expect_s3_class(compare(provider(held_label = "merger")), "ledgr_internal_error")
  # Refusals are outcomes. One builder refusing, or both refusing with the same
  # class and message but another payload, here or in a parent, is a difference.
  refusal <- function(affected, cause = NULL) {
    rlang::error_cnd("ledgr_probe_refusal", message = "same refusal", affected_ids = affected, parent = cause)
  }
  cause <- function(affected) rlang::error_cnd("ledgr_probe_cause", message = "same cause", affected_ids = affected)
  unequal <- list(
    one_builder = function(held_only) if (held_only) refusal("AAA"),
    payload = function(held_only) refusal(if (held_only) "AAA" else ids),
    parent_payload = function(held_only) refusal("AAA", cause(if (held_only) "AAA" else ids)))
  for (name in names(unequal)) {
    expect_s3_class(compare(provider(refuse = unequal[[name]])), "ledgr_internal_error")
  }
  # Equal refusals are signalled as the held build raised them.
  same <- compare(provider(refuse = function(held_only) refusal("AAA", cause("AAA"))))
  expect_s3_class(same, "ledgr_probe_refusal")
  expect_identical(same$affected_ids, "AAA")
})
