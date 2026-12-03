# The typed fold carrier (contracts.md#contract-execution-fold-carrier) and
# the stages, stops and terminal transfer of the fold core
# (contracts.md#contract-execution-fold-core,
# contracts.md#contract-execution-event-staging): opening import, the one lot
# kernel, replay, affordability, the code dictionaries, P1 stops and capture,
# P5 commitment and the publication batches. Blocks after the second heading
# also declare contracts.md#contract-execution-fills-and-lots,
# contracts.md#contract-execution-accounting-events,
# contracts.md#contract-execution-decision-and-fill-contexts and
# contracts.md#contract-strategy-outputs.
#
# Reference: the pin's recorded outcomes (fixtures/fold-carrier/, PROVENANCE.md
# there) compared exactly, as canonical text; where the pin has no record,
# hand-stated values and an independent sequential replay.
# Invariant: the shared checker on every run compared with the pin (LTB-0713
# on the cached tight-cash run, inline on the others) and the lookahead
# checker on each of them (LTB-0724); each stop result applied once.
# Negative: the contracted refusals (class and literal message, from
# contracts.md or the pin's recorded condition, fixtures/fold-carrier/refusals.csv;
# literal classes and messages where the pin has none), ownership and order
# witnesses seen through the fold probe (helper-fold-probe.R) and the probe's
# own trust checks, the phase checker's mutation kinds
# (tools/check-fold-phase-contract.R), and injected controls of the book,
# plan, publication and leg groups.
#
# Not tested here: the carrier groups' other debug-only validators (internal
# hand-offs, LR-13), the lot kernel's recorded streams and invalid fills
# (test-fold-accounting.R), the stored fills reader and its preparer
# (test-fold-accounting-replay.R), the handlers' buffers and store appends
# (test-fold-publication.R), the compiled accounting selector
# (test-fold-entry.R), and the strategy target validator
# itself (test-fold-strategy-outputs.R).

carrier_book_fields <- c("offset", "capacity", "head", "tail", "lot_qty", "lot_price", "net_by_inst",
                         "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")
carrier_applied_fields <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close",
                            "realized_delta", "event_realized", "event_cost_basis")

# A value as the fixtures hold it: elements at 17 digits joined by ";", a
# missing cell as NA.
carrier_text <- function(x) {
  out <- if (length(x)) paste(if (is.double(x)) sprintf("%.17g", x) else as.character(x), collapse = ";") else ""
  if (identical(out, "NA")) NA_character_ else out
}
carrier_values <- function(s, as = as.numeric) if (is.na(s) || !nzchar(s)) as(character()) else as(strsplit(s, ";")[[1L]])
# Both sides of a comparison re-encoded at this platform's 17 digits. The C
# libraries disagree on the 17th digit of some doubles (2e-300 prints as
# 2.0000000000000001e-300 under glibc, as 2e-300 under Windows), so the
# recorded text is compared as the doubles it parses to.
carrier_numeric_fields <- c(carrier_book_fields, carrier_applied_fields, "final_cash")
carrier_native <- function(tab) {
  for (k in intersect(carrier_numeric_fields, names(tab))) {
    v <- tab[[k]]
    if (!is.character(v)) next
    i <- which(!is.na(v) & nzchar(v))
    tab[[k]][i] <- vapply(strsplit(v[i], ";", fixed = TRUE), function(t) {
      paste(sprintf("%.17g", as.numeric(replace(t, t == "NA", NA))), collapse = ";")
    }, "")
  }
  tab
}
# The refusal's first class and message, or the named fields of part(out).
carrier_outcome <- function(out, fields, part = identity) {
  if (inherits(out, "error")) return(c(class(out)[[1L]], conditionMessage(out), rep(NA_character_, length(fields))))
  p <- part(out)
  c(NA_character_, NA_character_, vapply(fields, function(k) carrier_text(p[[k]]), ""))
}
carrier_condition <- function(expr) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  if (is.null(e)) c("none", "") else c(class(e)[[1L]], conditionMessage(e))
}

# Replays the recorded kernel streams from their recorded starting books and
# returns the same tables, every output recomputed.
carrier_replay_streams <- function(rows, steps) {
  num <- function(x) as.numeric(x)
  rows[carrier_applied_fields] <- NA_character_
  steps[c("net_by_inst", "total_cost_basis", "realized_pnl", "realized_comp", "refusal_class", "refusal_message")] <-
    NA_character_
  book <- NULL
  for (i in seq_len(nrow(steps))) {
    if (!is.na(steps$start[[i]])) book <- eval(str2lang(steps$start[[i]]))
    r <- which(rows$stream == steps$stream[[i]] & rows$step == steps$step[[i]])
    a <- rows[r, ]
    pos <- as.integer(a$pos)
    args <- switch(steps$op[[i]],
      fill = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price), fee = num(a$fee)),
      opening = list(pos = pos, qty = num(a$qty), price = num(a$price)),
      disposition = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price),
                         realized_model_pnl = num(a$realized_model_pnl)),
      apply_blocks = list(operation = as.integer(a$operation), pos = pos, side = as.integer(a$side), qty = num(a$qty),
                          price = num(a$price), fee = num(a$fee), realized_model_pnl = num(a$realized_model_pnl),
                          new_run = as.logical(a$new_run)))
    out <- tryCatch(do.call(get(paste0("ledgr_lot_", steps$op[[i]]), asNamespace("ledgr")), c(list(book), args)),
                    error = identity)
    if (inherits(out, "error")) {
      steps[i, c("refusal_class", "refusal_message")] <- c(class(out)[[1L]], conditionMessage(out))
      next
    }
    book <- out$book
    steps[i, c("net_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")] <-
      vapply(list(book$net_by_inst, book$total_cost_basis, book$realized_pnl, book$realized_comp), carrier_text, "")
    for (k in carrier_applied_fields) rows[[k]][r] <- sprintf("%.17g", out$applied[[k]])
  }
  list(rows = rows, steps = steps)
}

testthat::test_that("opening import builds the pin's lot books and refuses what the pin refused", {
  ledgr_test_claim("LCL-0700", block = "LTB-0700", rule = "contract-execution-fold-carrier", kind = "reference")
  frozen <- ledgr_test_frozen("fold-carrier", "opening-import.csv")
  got <- frozen
  for (i in seq_len(nrow(frozen))) {
    out <- tryCatch(do.call(ledgr:::ledgr_lot_book_from_opening, eval(str2lang(frozen$args[[i]]))), error = identity)
    got[i, -(1:2)] <- as.list(carrier_outcome(out, carrier_book_fields))
  }
  testthat::expect_identical(carrier_native(got), carrier_native(frozen))
})

testthat::test_that("a corrupt imported lot book refuses at fold entry, while positions are kept as given", {
  ledgr_test_claim("LCL-0701", block = "LTB-0701", rule = "contract-execution-fold-carrier", kind = "negative")
  ids <- c("AAA", "BBB", "CCC")
  opening <- ledgr:::ledgr_lot_book_from_opening(ids, c(CCC = 2, AAA = -1), c(CCC = 10, AAA = 5))
  import <- function(book, positions = NULL) {
    ledgr:::ledgr_carrier_import_state(list(cash = 100, positions = positions, lot_state = book), ids)
  }
  # Accepted inputs: openings mapped onto the run axis; a book reached by a
  # fill, whose cached basis carries its own rounding; positions that differ
  # from the lots in the last bits (the contract's accepted validation limits).
  testthat::expect_identical(import(opening, c(CCC = 2, AAA = -1))$positions, c(-1, 0, 2))
  filled <- ledgr:::ledgr_lot_fill(opening, 2L, 1L, 0.1 + 0.2, 1 / 3, 0)$book
  testthat::expect_identical(import(filled)$lot_state, filled)
  testthat::expect_identical(import(opening, c(AAA = -1 + 2^-52, CCC = 2))$positions, c(-1 + 2^-52, 0, 2))
  # Each corrupt book refuses with the pin's recorded class chain and message
  # (dev/test_cut/pin_refusals/fold-carrier.R builds the same books).
  ledgr_test_expect_refusal("fold-carrier", "dead_live_slot",
                            import(within(opening, lot_qty[[offset[[1L]] + head[[1L]]]] <- NA_real_)))
  ledgr_test_expect_refusal("fold-carrier", "flat_net_nonzero", import(within(opening, net_by_inst[[2L]] <- 1e-300)))
  ledgr_test_expect_refusal("fold-carrier", "held_off_axis",
                            import(ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book_extend(opening, 4L), 4L, 1L, 1, 1)$book))
})

testthat::test_that("the single-fill kernel path gives the pin's books, applied rows and refusals", {
  ledgr_test_claim("LCL-0702", block = "LTB-0702", rule = "contract-execution-fold-carrier", kind = "reference",
                   faults = c("simple_admits_over", "simple_close_sign"))
  frozen <- ledgr_test_frozen("fold-carrier", "single-fill.csv")
  got <- frozen
  outcome <- c("refusal_class", "refusal_message", carrier_book_fields)
  for (i in seq_len(nrow(frozen))) {
    f <- frozen[i, ]
    book <- eval(str2lang(f$book))
    before <- unserialize(serialize(book, NULL))
    out <- tryCatch(ledgr:::ledgr_lot_fill(book, carrier_values(f$pos, as.integer),
      carrier_values(f$side, as.integer), carrier_values(f$qty), carrier_values(f$price), carrier_values(f$fee)),
      error = identity)
    # The kernel writes no book column by reference and computes no cash: the
    # caller's book is unchanged, and it returns exactly the book and the
    # applied rows with the contract's fields.
    testthat::expect_identical(book, before, info = f$case)
    if (!inherits(out, "error")) {
      testthat::expect_identical(list(names(out), names(out$book), names(out$applied)),
                                 list(c("book", "applied"), carrier_book_fields, carrier_applied_fields), info = f$case)
    }
    got[i, outcome] <- as.list(carrier_outcome(out, carrier_book_fields, function(o) o$book))
    got[i, carrier_applied_fields] <- as.list(carrier_outcome(out, carrier_applied_fields, function(o) o$applied)[-(1:2)])
  }
  testthat::expect_identical(carrier_native(got), carrier_native(frozen))
})

testthat::test_that("the lot kernel replays the pin's opening, block, dust and refusal streams step for step", {
  ledgr_test_claim("LCL-0703", block = "LTB-0703", rule = "contract-execution-fold-carrier", kind = "reference",
                   faults = c("kahan_step_on_openings", "merged_repeated_openings", "last_row_refusal"))
  rows <- ledgr_test_frozen("fold-carrier", "kernel-stream-rows.csv")
  steps <- ledgr_test_frozen("fold-carrier", "kernel-stream-steps.csv")
  got <- carrier_replay_streams(rows, steps)
  testthat::expect_identical(carrier_native(got$steps), carrier_native(steps))
  testthat::expect_identical(carrier_native(got$rows), carrier_native(rows))
})

testthat::test_that("stored replay refuses at the earliest failing event, and within an event exhaustion first", {
  ledgr_test_claim("LCL-0704", block = "LTB-0704", rule = "contract-execution-fold-carrier", kind = "negative")
  # The two conditions as the pin recorded them (kernel stream
  # refuse_dispositions, steps 5 and 3; fixtures/fold-carrier/kernel-stream-steps.csv).
  recorded <- ledgr_test_frozen("fold-carrier", "kernel-stream-steps.csv")
  recorded <- recorded[recorded$stream == "refuse_dispositions", ]
  witness <- unlist(recorded[recorded$step == 5L, c("refusal_class", "refusal_message")], use.names = FALSE)
  exhaust <- unlist(recorded[recorded$step == 3L, c("refusal_class", "refusal_message")], use.names = FALSE)
  d1 <- as.POSIXct("2020-01-02 21:00:00", tz = "UTC")
  disposition <- function(x, event_seq) {
    ledgr:::ledgr_accounting_rows(event_id = paste0("e", event_seq), run_id = "r", ts_utc = d1 + 86400 * x$day,
      event_type = "DISPOSITION", instrument_id = x$id, side = NA_character_, qty = x$quantity, price = x$mark, fee = 0,
      event_seq = event_seq, cash_delta = x$before * x$mark, position_delta = -x$before,
      source = "corporate_action_disposition", source_fact_id = paste0("f-", x$id), disposition_policy_id = "p",
      disposition_choice = "last_mark", disposition_basis = "evidence", mark_source = "current_close",
      mark_source_ts_utc = d1 + 86400, mark_age = 0L, affected_marked_exposure = abs(x$before * x$mark),
      position_before = x$before, realized_model_pnl = x$pnl)
  }
  # Buys AAA 2 at 10 and BBB 3 at 20, then the given dispositions.
  replay <- function(...) {
    fills <- ledgr_test_complete_fill_rows(data.frame(event_id = c("e1", "e2"), run_id = "r", ts_utc = d1,
      event_type = "FILL", instrument_id = c("AAA", "BBB"), side = "BUY", qty = c(2, 3), price = c(10, 20), fee = 0,
      event_seq = 1:2, stringsAsFactors = FALSE))
    events <- do.call(rbind, c(list(fills), Map(disposition, list(...), seq_along(list(...)) + 2L)))
    ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(events, c("AAA", "BBB")))
  }
  bad_witness <- list(id = "AAA", before = 2, quantity = 2, mark = 12, pnl = 999, day = 1)
  live_lot <- list(id = "BBB", before = 2, quantity = 2, mark = 25, pnl = 10, day = 1)
  later <- function(x) utils::modifyList(x, list(day = 2))
  # The witnessed realization replays as given when it matches.
  testthat::expect_identical(replay(utils::modifyList(bad_witness, list(pnl = 4)))$realized_delta[[3L]], 4)
  testthat::expect_identical(carrier_condition(replay(bad_witness, live_lot)), witness)
  testthat::expect_identical(carrier_condition(replay(bad_witness, later(live_lot))), witness)
  testthat::expect_identical(carrier_condition(replay(live_lot, bad_witness)), exhaust)
  testthat::expect_identical(carrier_condition(replay(utils::modifyList(live_lot, list(pnl = 999)))), exhaust)
})

testthat::test_that("the affordability scan accepts and rejects candidates as the pin recorded", {
  ledgr_test_claim("LCL-0705", block = "LTB-0705", rule = "contract-execution-fold-core", kind = "reference",
                   faults = "afford_generators_last")
  frozen <- ledgr_test_frozen("fold-carrier", "affordability.csv")
  got <- frozen
  for (i in seq_len(nrow(frozen))) {
    a <- eval(str2lang(frozen$args[[i]]))
    v <- ledgr:::ledgr_plan_affordability(a$cash_delta, a$blocked, a$generator, a$axis[a$cand_pos], a$cash,
                                          ledgr:::ledgr_plan_id_perm(a$axis), a$cand_pos)
    got[i, c("accepted", "insufficient", "final_cash")] <- list(carrier_text(v$accepted), carrier_text(v$insufficient),
                                                                carrier_text(v$final_cash))
  }
  testthat::expect_identical(carrier_native(got), carrier_native(frozen))
})

testthat::test_that("the carrier's code dictionaries hold the contract's tokens in order, and code 0 is empty", {
  ledgr_test_claim("LCL-0706", block = "LTB-0706", rule = "contract-execution-fold-carrier", kind = "invariant",
                   faults = "reason_levels_swapped")
  ns <- asNamespace("ledgr")
  # The token lists of contracts.md, Typed Fold Carrier.
  contract <- list(
    restriction = c("trading_halted", "quotation_only", "status_unknown", "status_unknown_or_conflicting",
                    "lifetime_inactive", "valuation_frozen"),
    mark_source = c("missing", "expired_close", "current_close", "stale_close", "frozen_close"),
    plan_reason = c("final_pulse_no_execution", "execution_bar_missing", "insufficient_cash",
                    "membership_changed_before_execution", "trading_halted", "quotation_only", "status_unknown",
                    "status_unknown_or_conflicting", "lifetime_inactive"),
    kind = c("FILL", "CASHFLOW", "DISPOSITION"))
  testthat::expect_identical(list(restriction = ns$.ledgr_carrier_restriction_levels,
    mark_source = ns$.ledgr_carrier_mark_source_levels, plan_reason = ns$.ledgr_plan_reason_levels,
    kind = ns$.ledgr_plan_kind_levels), contract)
  testthat::expect_identical(ns$ledgr_carrier_segment_text(0L, 0L, integer(), contract$plan_reason)$reasons, "")
})

testthat::test_that("the tight-cash run conserves cash, reconciles its fees and keeps positions equal to their lots", {
  ledgr_test_claim("LCL-0713", block = "LTB-0713", rule = "contract-execution-fold-carrier", kind = "invariant")
  run <- ledgr_test_reference("tight_cash_run")
  testthat::expect_identical(ledgr_test_invariant_violations(run, ledgr_test_references$tight_cash_run$opening_cash),
                             character())
})

# --- fold runs ---------------------------------------------------------------

# The pin's slice-3 and slice-4 inputs (dev/lean_core/parity/loop_workloads_slice3.R
# and _slice4.R): daily bars at 16:00 UTC from 2020-01-01, `closes` per
# instrument, NA for no bar; high and low one away.
carrier_at <- function(k) as.POSIXct(paste(as.Date("2020-01-01") + k - 1L, "16:00:00"), tz = "UTC")
carrier_daily_bars <- function(closes) {
  do.call(rbind, lapply(names(closes), function(i) {
    k <- which(!is.na(closes[[i]]))
    data.frame(ts_utc = carrier_at(k), instrument_id = i, open = closes[[i]][k], high = closes[[i]][k] + 1,
               low = closes[[i]][k] - 1, close = closes[[i]][k], volume = 1000, stringsAsFactors = FALSE)
  }))
}
carrier_daily_args <- function(closes) {
  list(instruments_df = data.frame(instrument_id = names(closes)), price_basis = "split_adjusted")
}
carrier_sessions <- function(n_days) {
  d <- as.Date("2020-01-01") + seq_len(n_days) - 1L
  ledgr::ledgr_facts_sessions(data.frame(session_date = d, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(d, tz = "UTC") - 1, stringsAsFactors = FALSE),
    venue_id = "XNYS")
}
# One ordinary cash dividend of `cash` per unit of `parent`, entitled and
# effective at 16:00 of the given days, known an hour before the first.
carrier_dividend <- function(id, parent, entitle, effective, cash) {
  data.frame(fact_id = id, subtype = "ordinary_cash_dividend", parent_instrument_id = parent,
    entitlement_time = carrier_at(entitle), effective_time = carrier_at(effective), knowledge_time = carrier_at(1L) - 3600,
    complete = TRUE, refusal_reason = NA_character_, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = cash,
    gross_cash_validated = TRUE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
    source = "s4", stringsAsFactors = FALSE)
}
# The runs this file compares with the pin, as scenarios of the shared
# helper's form (own bars, facts and snapshot arguments; experiment, run ID,
# seed, opening cash). They are built from this file's helpers, so they run
# uncached (ledgr_test_store_run(), ledgr_test_lookahead_violations(def = )).
#
# s4_dividend_mixed: eight holdings of 10 at basis 20 with a dividend each on
# day 3 (beside that pulse's fills), single dividends later, fills on days
# 2, 3 and 6.
carrier_dividend_mixed <- local({
  ids <- sprintf("M%d", 1:8)
  closes <- stats::setNames(lapply(1:8, function(k) 20 + k + seq_len(10L) / 5), ids)
  list(snapshot_id = "s4_dividend_mixed", bars = function() carrier_daily_bars(closes),
    facts = function() {
      acts <- rbind(do.call(rbind, lapply(1:8, function(k) carrier_dividend(paste0("d3-", k), ids[[k]], 3L, 5L, k / 10))),
        carrier_dividend("d4", "M1", 4L, 6L, 0.5), carrier_dividend("d5", "M2", 5L, 6L, 0.5),
        carrier_dividend("d7", "M3", 7L, 8L, 0.5), carrier_dividend("d8", "M4", 8L, 9L, 0.5),
        carrier_dividend("d9", "M5", 9L, 10L, 0.5))
      ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(acts))
    },
    snapshot_args = carrier_daily_args(closes), run_id = "s4-s4_dividend_mixed", seed = 21L, opening_cash = 1e5,
    experiment = function(snapshot) {
      strategy <- function(ctx, params) {
        targets <- ctx$hold()
        want <- switch(ctx$ts_utc, "2020-01-02T16:00:00Z" = c(M6 = 4), "2020-01-03T16:00:00Z" = c(M1 = 14, M7 = 2),
                       "2020-01-06T16:00:00Z" = c(M2 = 0, M8 = 15), NULL)
        if (!is.null(want)) targets[names(want)] <- want
        targets
      }
      ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
        opening = ledgr::ledgr_opening(cash = 1e5, positions = stats::setNames(rep(10, 8L), ids),
                                       cost_basis = stats::setNames(rep(20, 8L), ids)))
    })
})
# s3_stop_refuse: A and B bought on session 2; B has no bar from session 12,
# and its stale mark expires under a two-session refuse policy.
carrier_stop_refuse <- local({
  n <- 20L
  closes <- list(A = 30 * (1 + 0.02 * sin(seq_len(n))), B = 45 * (1 + 0.02 * sin(seq_len(n) + 1)),
                 C = 12 * (1 + 0.02 * sin(seq_len(n) + 2)))
  closes$B[12:20] <- NA
  list(snapshot_id = "s3_stop_refuse", bars = function() carrier_daily_bars(closes),
    facts = function() ledgr::ledgr_facts(carrier_sessions(n)), snapshot_args = carrier_daily_args(closes),
    run_id = "s3-s3_stop_refuse", seed = 11L, opening_cash = 1e4,
    experiment = function(snapshot) {
      buy_day2 <- function(ctx, params) {
        targets <- ctx$hold()
        if (identical(substr(ctx$ts_utc, 1L, 10L), "2020-01-02")) targets[c("A", "B")] <- 10
        targets
      }
      ledgr::ledgr_experiment(snapshot, buy_day2, features = list(), opening = ledgr::ledgr_opening(cash = 1e4, date = as.Date("2020-01-01")),
        cost_model = ledgr::ledgr_cost_zero(), risk_chain = ledgr::ledgr_risk_none(),
        valuation_policy = ledgr::ledgr_valuation_stale(max_sessions = 2L, exhausted = "refuse"))
    })
})
# s4_terminal_refuse: A's lifetime ends on day 4 and the policy refuses a held
# terminal position.
carrier_terminal_refuse <- local({
  k <- seq_len(10L)
  closes <- list(A = 10 + k / 10, B = 20 + k / 5, C = 30 - k / 10, D = 40 + k / 4, E = 50 - k / 5)
  ended <- as.POSIXct("2020-01-04", tz = "UTC")
  list(snapshot_id = "s4_terminal_refuse", bars = function() carrier_daily_bars(closes),
    facts = function() {
      ledgr::ledgr_facts(carrier_sessions(10L), ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "A",
        effective_from = ended, knowledge_time = ended - 7 * 3600, assertion = "known_inactive", terminal_event = "delisted",
        stringsAsFactors = FALSE)))
    },
    snapshot_args = carrier_daily_args(closes), run_id = "s4-s4_terminal_refuse", seed = 21L, opening_cash = 1e4,
    experiment = function(snapshot) {
      ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
        opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20)),
        cost_model = ledgr::ledgr_cost_zero(),
        corporate_action_policy = ledgr::ledgr_corporate_actions(held_terminal_position = "refuse"))
    })
})
# sell_buy_same_pulse (dev/lean_core/parity/loop_workloads.R): a sell and a
# buy on one pulse, then a partial reduction.
carrier_sell_buy <- list(snapshot_id = "lw_sell_buy", run_id = "lw-lw_sell_buy", seed = 11L, opening_cash = 1000,
  bars = function() ledgr_test_wave_bars(c(A = 40, B = 25), 8L, drift = 0.01),
  experiment = function(snapshot) {
    strategy <- function(ctx, params) {
      targets <- ctx$hold()
      want <- switch(substr(ctx$ts_utc, 1L, 10L), "2021-01-04" = c(A = 5), "2021-01-06" = c(A = 0, B = 3),
                     "2021-01-08" = c(A = 2, B = 1), NULL)
      if (!is.null(want)) targets[names(want)] <- want
      targets
    }
    ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                            cost_model = ledgr::ledgr_cost_zero())
  })

carrier_expect_frozen <- function(got, file, label = file) {
  frozen <- ledgr_test_frozen("fold-carrier", file)
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen, label = label)
}
# The same against a frozen table read from its owner topic.
carrier_expect_rows <- function(got, frozen, label) {
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen, label = label)
}
# The shared checker's rules on a run that completed.
carrier_expect_invariants <- function(run, def) {
  testthat::expect_null(run$condition)
  testthat::expect_identical(ledgr_test_invariant_violations(run$checked, def$opening_cash), character(), label = def$run_id)
}
# The fold probe at publication bound 1 (the installed body's bound, whatever
# it is, replaced), with the given wraps and marks.
carrier_bound_one_probe <- function(wrap = list(), mark = list(), .env = parent.frame()) {
  body_text <- deparse(body(get("ledgr_fold_envelope_plain", envir = asNamespace("ledgr"))))
  bound <- sub(".*bound <- ([0-9]+)L.*", "\\1", grep("bound <- [0-9]+L", body_text, value = TRUE))
  testthat::expect_length(bound, 1L)
  ledgr_test_fold_probe(wrap = wrap, mark = mark, .env = .env, replace = list(list(id = "bound", where = "loop_publish",
    old = str2lang(sprintf("bound <- %sL", bound)), new = quote(bound <- 1L))))
}

# One durable run under the fold probe (seat replaced); review, as every
# durable run of this file but the cached tight-cash reference above.
# ledgr-test-profile: review
testthat::test_that("at publication bound one a run publishes the pin's tables, expanding each pulse alone after the loop", {
  ledgr_test_claim("LCL-0707", block = "LTB-0707", rule = "contract-execution-fold-core", kind = "reference",
                   faults = c("expand_whole", "expand_extra", "hold_in_loop"))
  rec <- carrier_bound_one_probe(
    wrap = list(p5_commit = list(), loop_publish = list()),
    mark = list(list(id = "expand", where = "loop_expand", after = quote(p <- seq.int(a, b)), observe = c("a", "b"))))
  def <- ledgr_test_references$tight_cash_run
  run <- ledgr_test_store_run(def, c(ledger_events = "event_seq", equity_curve = "ts_utc", run_diagnostics = "diagnostic_seq",
                            run_diagnostic_implicit = "decision_seq"))
  carrier_expect_invariants(run, def)
  carrier_expect_frozen(run$ledger_events, "tight-cash-ledger-events.csv")
  carrier_expect_frozen(run$equity_curve, "tight-cash-equity-curve.csv")
  carrier_expect_frozen(run$run_diagnostics, "tight-cash-diagnostics.csv")
  carrier_expect_frozen(run$run_diagnostic_implicit, "tight-cash-implicit.csv")
  # Every pulse is wider than the bound, so each is expanded alone, once, in
  # pulse order; every expansion runs inside the terminal transfer, none in P5.
  ledgr_test_probe_check(rec, fired = c("bound", "expand", "p5_commit", "loop_publish"))
  events <- rec$events
  site <- vapply(events, function(ev) paste(ev$site, ev$phase), "")
  expand <- which(site == "expand mark")
  ranges <- do.call(rbind, lapply(events[expand], function(ev) data.frame(a = ev$observed$a, b = ev$observed$b)))
  testthat::expect_identical(ranges, data.frame(a = 1:10, b = 1:10))
  publish <- range(which(site %in% c("loop_publish enter", "loop_publish exit")))
  testthat::expect_true(all(expand > publish[[1L]] & expand < publish[[2L]]))
})

# One probed durable run on its own corporate-action snapshot (about 3 s): review.
# ledgr-test-profile: review
testthat::test_that("at publication bound one every corporate-action append holds at most one row", {
  ledgr_test_claim("LCL-0708", block = "LTB-0708", rule = "contract-execution-event-staging", kind = "negative",
                   faults = "nonfill_block_unsplit")
  # The ledger appends of the terminal transfer (the opening rows are
  # appended at fold entry, before it).
  seen <- new.env(parent = emptyenv())
  seen$publishing <- FALSE
  seen$appended <- list()
  carrier_bound_one_probe(wrap = list(loop_publish = list(enter = function(ev) seen$publishing <- TRUE,
    exit = function(ev, value) {
      seen$publishing <- FALSE
      value
    })))
  append <- ledgr:::ledgr_store_append
  testthat::local_mocked_bindings(ledgr_store_append = function(con, name, value) {
    if (seen$publishing && identical(name, "ledger_events")) seen$appended[[length(seen$appended) + 1L]] <- value$event_type
    append(con, name, value)
  }, .package = "ledgr")
  run <- ledgr_test_store_run(carrier_dividend_mixed, c(ledger_events = "event_seq"))
  carrier_expect_invariants(run, carrier_dividend_mixed)
  carrier_expect_rows(run$ledger_events, ledgr_test_frozen_rows("corporate-actions", "ledger.csv", "s4_dividend_mixed",
    c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta",
      "source", "source_fact_id", "entitled_quantity", "gross_cash_per_parent_unit")), "s4_dividend_mixed ledger")
  # The dividend rows reached the store, every append within the bound.
  testthat::expect_identical(sum(unlist(seen$appended) == "CASHFLOW"), 13L)
  testthat::expect_identical(max(lengths(seen$appended)), 1L)
})

# Two durable runs on their own snapshots (the valuation stop and the terminal stop): review.
# ledgr-test-profile: review
testthat::test_that("a P1 valuation stop and a terminal-settlement stop leave the pin's prefix, count and clocks", {
  ledgr_test_claim("LCL-0709", block = "LTB-0709", rule = "contract-execution-fold-core", kind = "reference",
                   faults = c("valuation_stop_counts_pulse", "terminal_stop_counts_pulse"))
  tables <- c(run_telemetry = "run_id", run_completion = "run_id", equity_curve = "ts_utc")
  for (case in list(list(def = carrier_stop_refuse, workload = "s3_stop_refuse"),
                    list(def = carrier_terminal_refuse, workload = "s4_terminal_refuse"))) {
    run <- ledgr_test_store_run(case$def, tables)
    carrier_expect_invariants(run, case$def)
    owner <- function(file, columns) ledgr_test_frozen_rows("finalisation", file, case$workload, columns)
    carrier_expect_rows(run$run_telemetry, owner("telemetry.csv", c("status", "pulse_count", "decision_pulse_count")), case$workload)
    carrier_expect_rows(run$run_completion, owner("completion.csv", c("achieved_start_utc", "achieved_end_utc", "stop_reason",
      "affected_exposure", "affected_exposure_ts_utc", "last_fully_valued_ts_utc", "last_executed_ts_utc")), case$workload)
    carrier_expect_rows(run$equity_curve, owner("equity.csv", c("ts_utc", "cash", "positions_value", "equity")), case$workload)
  }
})

# The pin's refused runs (fixtures/fold-carrier/refused-runs.csv): the
# condition's class vector and message, the run's status and the ledger
# rows the store kept. A refused run returns no backtest, and the store keeps
# only the rows compared here, so neither shared checker has a run to read.
carrier_expect_refused <- function(run, workload) {
  frozen <- ledgr_test_frozen("fold-carrier", "refused-runs.csv")
  frozen <- frozen[frozen$workload == workload, ]
  e <- run$condition
  got <- data.frame(workload = workload, status = run$runs$status, kind = "error",
    class = if (is.null(e)) "none" else paste(class(e), collapse = "/"), message = if (is.null(e)) "" else conditionMessage(e),
    kept_events = as.character(nrow(run$ledger_events)), stringsAsFactors = FALSE)
  rownames(frozen) <- NULL
  testthat::expect_identical(got, frozen, label = workload)
}

# A durable run on its own corporate-action snapshot, review with the other durable runs here (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("a dividend whose cash overflows refuses where P1 accepts it, with the pin's condition", {
  ledgr_test_claim("LCL-0710", block = "LTB-0710", rule = "contract-execution-accounting-events", kind = "negative",
                   faults = "capture_validation_deferred")
  k <- seq_len(10L)
  closes <- list(A = 30 + k / 4, B = 45 - k / 5, C = 12 + (k %% 3))
  def <- list(snapshot_id = "s4_cash_overflow", bars = function() carrier_daily_bars(closes),
    facts = function() ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(carrier_dividend("d1", "A", 3L, 6L, 1e308))),
    snapshot_args = carrier_daily_args(closes), run_id = "s4-s4_cash_overflow", seed = 21L,
    experiment = function(snapshot) {
      ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
        opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10), cost_basis = c(A = 28)))
    })
  carrier_expect_refused(ledgr_test_store_run(def, c(runs = "run_id", ledger_events = "event_seq")), "s4_cash_overflow")
})

# Three durable runs on their own snapshots: review.
# ledgr-test-profile: review
testthat::test_that("a non-finite valuation and an overflowing fill reach the pin's refusal points", {
  ledgr_test_claim("LCL-0711", block = "LTB-0711", rule = "contract-execution-fills-and-lots", kind = "negative",
                   faults = c("ovf_check_too_early", "ovf_delta_check_omitted"))
  # The pin's overflow workloads (dev/lean_core/parity/loop_workloads_overflow.R):
  # S at a constant price on four declared sessions, an opening of 1e308 at
  # basis 1, held or sold to zero on the first session.
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  overflow <- function(workload, price, sell) {
    def <- list(snapshot_id = workload, run_id = paste0("ovf-", workload), seed = 1L,
      bars = function() {
        data.frame(ts_utc = pulses, instrument_id = "S", open = price, high = price, low = price,
                                   close = price, volume = 1000)
      },
      facts = function() {
        ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses),
        status = "open", session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400),
        venue_id = "XNYS"))
      },
      snapshot_args = list(instruments_df = data.frame(instrument_id = "S"), price_basis = "split_adjusted"),
      experiment = function(snapshot) {
        strategy <- if (sell) {
          function(ctx, params) {
            targets <- ctx$hold()
            if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) targets[["S"]] <- 0
            targets
          }
        } else {
          function(ctx, params) ctx$hold()
        }
        ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
          opening = ledgr::ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = 1)))
      })
    carrier_expect_refused(ledgr_test_store_run(def, c(runs = "run_id", ledger_events = "event_seq")), workload)
  }
  overflow("ovf_hold_1.9", 1.9, FALSE)
  overflow("ovf_sell_1.9", 1.9, TRUE)
  overflow("ovf_sell_10", 10, TRUE)
})

# One probed durable run on its own snapshot, review with the other durable runs here (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("a pulse's fills are committed before its reconciliation, as the pin's prefix reads record", {
  ledgr_test_claim("LCL-0712", block = "LTB-0712", rule = "contract-execution-fold-core", kind = "reference",
                   faults = "commit_late")
  rec <- ledgr_test_fold_probe(
    wrap = list(p2_decide = list(observe = "n_committed")),
    mark = list(list(id = "reconciled", where = "p5_commit",
      after = quote(ledgr_fold_reconciliation_check(recon[[2L]], recon[[6L]], recon[[5L]], recon[[3L]], recon[[4L]], recon[[1L]])),
      callbacks = list(n = function(frame) get("n_committed", envir = frame)))))
  run <- ledgr_test_store_run(carrier_sell_buy, character())
  carrier_expect_invariants(run, carrier_sell_buy)
  ledgr_test_probe_check(rec, fired = c("p2_decide", "reconciled"))
  days <- format(as.POSIXct("2021-01-04", tz = "UTC") + 86400 * 0:7, "%Y-%m-%d")
  reads <- do.call(rbind, lapply(Filter(function(ev) ev$phase %in% c("enter", "mark"), rec$events), function(ev) {
    if (identical(ev$phase, "enter")) {
      data.frame(ts_utc = sprintf("%sT00:00:00Z", days[[ev$i]]), events = ev$observed$n_committed)
    } else {
      data.frame(ts_utc = "reconciliation", events = ev$callbacks$n)
    }
  }))
  frozen <- ledgr_test_frozen("fold-carrier", "prefix-reads.csv")
  testthat::expect_identical(ledgr_test_canonical(reads, names(frozen)), frozen)
})

# Every run this file compares with the pin and that returns a backtest, run
# again with every bar after a cutoff halved: a second run of the cached
# tight-cash reference and two fresh runs of each other scenario, so review.
# The refused runs (LTB-0710, LTB-0711) return no backtest and need none.
# ledgr-test-profile: review
testthat::test_that("halving later bars leaves the earlier decisions, fills, ledger and equity of every compared run unchanged", {
  ledgr_test_claim("LCL-0724", block = "LTB-0724", rule = "contract-execution-decision-and-fill-contexts",
                   kind = "invariant")
  at <- function(x) as.POSIXct(x, tz = "UTC")
  testthat::expect_identical(ledgr_test_lookahead_violations("tight_cash_run", at("2021-01-08")), character(),
                             label = "tight_cash_run")
  testthat::expect_identical(ledgr_test_lookahead_violations("sell_buy", at("2021-01-06"), def = carrier_sell_buy),
                             character(), label = "sell_buy")
  testthat::expect_identical(ledgr_test_lookahead_violations("stop_refuse", at("2020-01-06 16:00:00"), def = carrier_stop_refuse),
                             character(), label = "stop_refuse")
  testthat::expect_identical(ledgr_test_lookahead_violations("terminal_refuse", at("2020-01-02 16:00:00"),
                                                             def = carrier_terminal_refuse), character(), label = "terminal_refuse")
  # The two bound-one runs (LTB-0707, LTB-0708), at bound one.
  rec <- carrier_bound_one_probe()
  testthat::expect_identical(ledgr_test_lookahead_violations("tight_cash_run", at("2021-01-08"),
                                                             def = ledgr_test_references$tight_cash_run), character(),
                             label = "tight_cash_run at bound one")
  testthat::expect_identical(ledgr_test_lookahead_violations("dividend_mixed", at("2020-01-04 16:00:00"),
                                                             def = carrier_dividend_mixed), character(),
                             label = "dividend_mixed at bound one")
  ledgr_test_probe_check(rec, fired = "bound")
})

# --- independent oracles where the pin has no record ---------------------------
#
# The blocks below keep their own oracle: hand-stated values, literal
# refusal classes and messages, and injected controls on the product. The pin
# recorded no outcome for their inputs or rules.

carrier_ns <- asNamespace("ledgr")

# AAA holds two lots (2 at 100, 1.5 at 102), BBB is short 3 at 50, CCC is empty.
carrier_book3 <- function() {
  ns <- carrier_ns
  book <- ns$ledgr_lot_fill(ns$ledgr_lot_book(3L), 1L, 1L, 2, 100, 0.5)$book
  book <- ns$ledgr_lot_fill(book, 1L, 1L, 1.5, 102, 0)$book
  ns$ledgr_lot_fill(book, 2L, -1L, 3, 50, 0.25)$book
}
carrier_refused <- function(expr) {
  inherits(tryCatch({
  force(expr)
  NULL
}, error = identity), "error")
}
# The refusal's first class and message, or "none".
carrier_refusal <- function(expr) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  if (is.null(e)) "none" else c(class(e)[[1L]], conditionMessage(e))
}

# The package's function sources as the fold phase checker parses them, with
# each stage closure of the envelope also keyed "ledgr_fold_envelope_plain/<name>".
carrier_sources <- function() {
  root <- ledgr_test_source_root()
  checker <- new.env(parent = baseenv())
  sys.source(file.path(root, "tools", "check-fold-phase-contract.R"), envir = checker)
  out <- checker$ledgr_fold_phase_function_sources(list.files(file.path(root, "R"), "\\.R$", full.names = TRUE))
  for (s in as.list(out$ledgr_fold_envelope_plain[[3L]])[-1L]) {
    if (is.call(s) && identical(s[[1L]], as.name("<-")) && is.symbol(s[[2L]]) && is.call(s[[3L]]) &&
        identical(s[[3L]][[1L]], as.name("function"))) {
      out[[paste0("ledgr_fold_envelope_plain/", as.character(s[[2L]]))]] <- s[[3L]]
    }
  }
  out
}
carrier_calls <- function(e) if (is.call(e)) c(list(e), unlist(lapply(as.list(e), carrier_calls), recursive = FALSE))
carrier_head <- function(e) {
  h <- if (is.call(e[[1L]]) && as.character(e[[1L]][[1L]]) %in% c("::", ":::")) e[[1L]][[3L]] else e[[1L]]
  if (is.symbol(h)) as.character(h) else ""
}
carrier_heads <- function(e) vapply(carrier_calls(e), carrier_head, "")
carrier_txt <- function(e) paste(deparse(e, width.cutoff = 500L), collapse = " ")
carrier_assigns <- function(e) Filter(function(x) carrier_head(x) %in% c("<-", "<<-", "="), carrier_calls(e))
# A function definition with `stmt` added at the start of its body.
carrier_inject <- function(e, stmt) {
  e[[3L]] <- as.call(c(as.list(e[[3L]])[1L], list(str2lang(stmt)), as.list(e[[3L]])[-1L]))
  e
}

# The availability witness of helper-availability-frozen-witnesses.R: a
# changing universe with held nonmembers, halted instruments, a stale mark
# and an early stop. Returns the run's condition, or NULL.
carrier_witness_run <- function(run_id = "availability-witness", envir = parent.frame()) {
  f <- availability_frozen_fold_fixture()
  snap <- ledgr::ledgr_snapshot_from_df(f$bars, instruments_df = f$instruments, facts = f$facts,
    db_path = ledgr_test_fresh_path("availability-witness", envir = envir), snapshot_id = "witness", price_basis = "split_adjusted")
  withr::defer(ledgr::ledgr_snapshot_close(snap), envir = envir)
  withr::local_options(list(ledgr.witness.interrupt_at = "", ledgr.witness.fail_at = "", ledgr.witness.increase_nonmember_at = "",
                            ledgr.witness.exit_eee_from = ""))
  exp <- ledgr::ledgr_experiment(snap, availability_frozen_fold_strategy, universe = ledgr::ledgr_universe_members("U"),
    valuation_policy = ledgr::ledgr_valuation_stale(max_sessions = 2L, exhausted = "refuse"),
    corporate_action_policy = ledgr::ledgr_corporate_actions(held_terminal_position = "refuse"),
    cost_model = ledgr::ledgr_cost_zero(), opening = ledgr::ledgr_opening(cash = 1e6))
  out <- tryCatch(ledgr::ledgr_run(exp, run_id = run_id), error = identity)
  if (inherits(out, "error")) out else close(out)
}

# AAA and BBB on five daily bars from 2024-01-01 (a fixed basket, or declared
# sessions when `avail`), the cost chain 7 bps spread, fixed fee 1.25 and 3
# bps of notional, from 1e5 cash; the strategy buys and sells by plan, so
# plans hold both sides and fee splits.
carrier_plan_fixture <- function(avail, envir = parent.frame()) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
  open <- list(AAA = c(100, 101.37, 103.11, 99.73, 102.29), BBB = 50 + 0:4 / 3)
  bars <- do.call(rbind, lapply(names(open), function(id) {
    data.frame(ts_utc = pulses, instrument_id = id, open = open[[id]],
    high = open[[id]] + 1, low = open[[id]] - 1, close = open[[id]] + 0.5, volume = 1000, stringsAsFactors = FALSE)
  }))
  db <- ledgr_test_fresh_path(if (avail) "plan-avail" else "plan", envir = envir)
  snap <- if (avail) {
    sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
    ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(open)),
      facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted", db_path = db)
  } else {
    ledgr::ledgr_snapshot_from_df(bars, db_path = db)
  }
  withr::defer(ledgr::ledgr_snapshot_close(snap), envir = envir)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    set <- params$plan[[match(substr(ctx$ts_utc, 1L, 10L), params$days)]]
    target[names(set)] <- set
    target
  }
  list(exp = function() {
    ledgr::ledgr_experiment(snap, strategy, opening = ledgr::ledgr_opening(cash = 1e5),
         cost_model = ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(7), ledgr::ledgr_cost_fixed_fee(1.25),
                                              ledgr::ledgr_cost_notional_bps_fee(3)))
  },
       params = list(plan = list(c(AAA = 3, BBB = 2), c(AAA = 5), c(AAA = 1, BBB = 0), c(AAA = 0), c(AAA = 0)),
                     days = format(as.Date(pulses))))
}

# A plan of the planner on decision order D, A, C, B over the run axis A, B,
# C, D: D sells, A buys with a changed membership, C has no execution bar, B
# is restricted (trading_halted).
carrier_mixed_plan <- function(cash = 0) {
  ns <- carrier_ns
  view <- ns$ledgr_carrier_segments(4L, 4L, 5L)
  ns$ledgr_plan_pulse(context_pos = c(4L, 1L, 3L, 2L), target_qty = c(0, 2, 1, 1), position = c(5, 0, 0, 0),
    actionable_k = 1:4, member = rep(TRUE, 4L), exec_ts = 1704292200, next_open = c(10, 10, NA, 10),
    execution_view = list(member = c(TRUE, FALSE, TRUE, TRUE), restricted = c(FALSE, FALSE, FALSE, TRUE),
                          reason_offset = view$offset, reason_count = view$count, reason_code = view$code),
    epoch_valid = TRUE, cost_resolver = ns$ledgr_cost_resolver_from_model(ledgr::ledgr_cost_fixed_fee(0.5)),
    cash = cash, instrument_ids = c("A", "B", "C", "D"))
}

# The fold probe's own input: AAA (10 to 14) and BBB (20 to 24) on five daily
# bars from 2020-01-06; one AAA bought on the first pulse and two more on the
# third, from 1000 cash at zero cost.
carrier_probe_experiment <- function(strategy = NULL, envir = parent.frame()) {
  bars <- data.frame(instrument_id = rep(c("AAA", "BBB"), each = 5),
    ts_utc = rep(as.POSIXct("2020-01-06 21:00:00", tz = "UTC") + 86400 * 0:4, 2),
    open = c(10:14, 20:24), high = c(10:14, 20:24), low = c(10:14, 20:24), close = c(10:14, 20:24), volume = 100)
  if (is.null(strategy)) {
    strategy <- function(ctx, params) {
      target <- ctx$flat()
      target[["AAA"]] <- if (as.integer(substr(ctx$ts_utc, 9, 10)) < 8L) 1 else 3
      target
    }
  }
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("probe", envir = envir))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                          cost_model = ledgr::ledgr_cost_zero())
}
# The run's fills, equity and ledger, without the run-specific identifiers.
carrier_probe_run <- function(exp, run_id) {
  bt <- ledgr::ledgr_run(exp, run_id = run_id)
  on.exit(close(bt), add = TRUE)
  ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
  ledger$event_id <- NULL
  ledger$run_id <- NULL
  list(fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
       ledger = ledger)
}
# P3's next-bar column statement, an anchor of the probe's marks.
carrier_next_col <- quote(next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L)

testthat::test_that("a wrong fold probe specification refuses before any run, and a probe wrapper runs the original closure", {
  ledgr_test_claim("LCL-1000", block = "LTB-1000", rule = "contract-execution-fold-core", kind = "negative")
  err <- "ledgr_test_probe_error"
  # A renamed closure, an anchor that matches nothing or twice, an unknown scope or field.
  testthat::expect_error(ledgr_test_fold_probe(wrap = list(p4_applied = list())), "p4_applied", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "p3_plan", after = quote(next_col <- 0L)))),
                         "matches 0 time", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "loop_publish", after = quote(tick())))),
                         "matches 2 time", class = err)
  testthat::expect_error(ledgr_test_fold_probe(replace = list(list(where = "<nowhere>", old = quote(bound <- 65536L),
                                                                   new = quote(bound <- 1L)))), "<nowhere>", class = err)
  testthat::expect_error(ledgr_test_fold_probe(mark = list(list(where = "p3_plan", afterr = carrier_next_col))),
                         "unknown field", class = err)
  testthat::expect_error(ledgr_test_fn_probe("ledgr_lot_simplest"), "ledgr_lot_simplest", class = err)
  testthat::expect_error(ledgr_test_fn_probe(c("ledgr_lot_simple", "ledgr_lot_general"), mark = list(list(after = quote(comp <- 0)))),
                         "matches 0 time", class = err)
  # A declared multiplicity builds; the check refuses an unentered seat, an unlisted site and an unknown one.
  rec <- ledgr_test_fold_probe(mark = list(list(id = "tick", where = "loop_publish", after = quote(tick()), n = 2L)))
  testthat::expect_s3_class(rec, "ledgr_test_probe_record")
  testthat::expect_error(ledgr_test_probe_check(rec, fired = "tick"), "never entered", class = err)
  testthat::expect_error(ledgr_test_probe_check(rec), "neither", class = err)
  testthat::expect_error(ledgr_test_probe_check(rec, fired = c("tick", "tock")), "Unknown", class = err)
  # A wrapper forces and keeps the original closure: an unforced capture would recurse.
  wrapped <- ledgr_test_probe_record_new(ledgr_test_probe_spec(wrap = list(f = list())))
  hooks <- ledgr_test_probe_hooks(function() wrapped)
  frame <- new.env()
  evalq(f <- function(i) i * 2, frame)
  wrap <- as.call(list(as.name("<-"), as.name("f"), as.call(list(hooks$wrap, "f", as.name("f"), quote(environment())))))
  eval(wrap, frame)
  testthat::expect_identical(frame$f(3), 6)
  testthat::expect_identical(vapply(wrapped$events, function(ev) ev$phase, ""), c("enter", "exit"))
  testthat::expect_identical(wrapped$events[[1L]]$i, 3L)
  testthat::expect_error(eval(wrap, frame), "not the original closure", class = err)
  other <- new.env()
  evalq(g <- function(i) i, other)
  testthat::expect_error(hooks$wrap("f", other$g, frame), "environment", class = err)
  # The top-level-function probe records invocations, return kinds and marks,
  # refuses a second probe of a probed function, and applies a replace in one
  # function's scope (the opening guard removed changes the Kahan state).
  start <- carrier_ns$ledgr_lot_book(2L)
  start$realized_pnl <- 5
  start$realized_comp <- 1e-13
  step <- list(id = "step", after = quote(comp <- (t - realized) - y))
  kernels <- c("ledgr_lot_simple", "ledgr_lot_general")
  fill <- function() {
    rec <- ledgr_test_fn_probe(kernels, mark = list(step))
    carrier_ns$ledgr_lot_fill(start, 1L, 1L, 1, 10)
    testthat::expect_error(ledgr_test_fn_probe(kernels), "already probed", class = err)
    rec
  }
  inv <- ledgr_test_probe_invocations(rec <- fill())
  testthat::expect_identical(inv$scope, kernels)
  testthat::expect_identical(inv$kind, c("NULL", "result"))
  testthat::expect_identical(inv$marks, c(0L, 1L))
  ledgr_test_probe_check(rec, fired = "step", counts = c(step = 1L))
  guarded <- quote(if (consuming[[k]]) {
    y <- realized_delta[[k]] - comp
    t <- realized + y
    comp <- (t - realized) - y
    realized <- t
  })
  unguarded <- function() {
    rec <- ledgr_test_fn_probe(kernels, mark = list(step), replace = list(list(id = "m6", where = "ledgr_lot_general",
      old = guarded, new = as.list(guarded[[3L]])[-1L])))
    list(rec = rec, opened = carrier_ns$ledgr_lot_opening(start, c(1L, 2L), c(3, -1.5), c(10, -2)))
  }
  got <- unguarded()
  ledgr_test_probe_check(got$rec, fired = c("m6", "step"), counts = c(m6 = 2L, step = 2L))
  inv <- ledgr_test_probe_invocations(got$rec)
  testthat::expect_identical(inv$marks[inv$scope == "ledgr_lot_general"], 2L)
  testthat::expect_false(identical(got$opened$book$realized_comp, start$realized_comp))
  # An observed environment is captured as a frozen copy: later changes to it do not reach the snapshot.
  source <- new.env()
  source$inner <- new.env()
  source$inner$x <- c(a = 1)
  source$v <- list(1, 2)
  snap <- ledgr_test_probe_env_snapshot(source)
  source$inner$x[["a"]] <- 2
  source$v[[1L]] <- 9
  testthat::expect_identical(list(snap$inner$x, snap$v), list(c(a = 1), list(1, 2)))
  testthat::expect_error(ledgr_test_probe_env_snapshot(list(f = function() 1)), "not a frozen value", class = err)
  # The probe cache follows the source: a second identical probe is a cache hit.
  ledgr_test_probe_state$cache <- list()
  build <- function() ledgr_test_fold_probe(wrap = list(e_advance = list(observe = "processed")))$cache
  testthat::expect_identical(c(build(), build()), c("miss", "hit"))
})

# Thirteen durable runs of one small experiment under the probe: review.
# ledgr-test-profile: review
testthat::test_that("the fold probe observes the product's own runs: equal results, firing hooks, frozen values, unwinding and fresh caches", {
  ledgr_test_claim("LCL-1001", block = "LTB-1001", rule = "contract-execution-fold-core", kind = "negative")
  err <- "ledgr_test_probe_error"
  exp <- carrier_probe_experiment()
  reference <- carrier_probe_run(exp, "reference")
  # A no-action probe of every closure gives the unprobed results and condition.
  equivalent <- function() {
    failing <- carrier_probe_experiment(function(ctx, params) {
      if (as.integer(substr(ctx$ts_utc, 9, 10)) == 8L) stop("strategy exploded")
      ctx$flat()
    })
    refused <- tryCatch(ledgr::ledgr_run(failing, run_id = "refused"), error = identity)
    closures <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance", "grow", "run_loop",
                  "loop_expand", "loop_publish", "settle", "pulse_context")
    rec <- ledgr_test_fold_probe(wrap = stats::setNames(rep(list(list()), length(closures)), closures),
                                 result = c("next_event_seq", "equity_facts"))
    testthat::expect_identical(carrier_probe_run(exp, "probed"), reference)
    ledgr_test_probe_check(rec, fired = setdiff(closures, c("grow", "settle")), silent = c("grow", "settle"),
      counts = c(run_loop = 1L, p1_value = 5L, p2_decide = 5L, p3_plan = 5L, p4_apply = 5L, p5_commit = 5L,
                 e_advance = 5L, pulse_context = 5L, loop_publish = 1L))
    testthat::expect_true(all(ledgr_test_probe_invocations(rec)$outcome == "exit"))
    testthat::expect_identical(rec$results[[1L]]$next_event_seq, 3L)
    testthat::expect_identical(rec$results[[1L]]$equity_facts$cash, reference$equity$cash)
    got <- tryCatch(ledgr::ledgr_run(failing, run_id = "refused-probed"), error = identity)
    testthat::expect_identical(class(got), class(refused))
    testthat::expect_identical(gsub("refused-probed", "refused", conditionMessage(got), fixed = TRUE), conditionMessage(refused))
    testthat::expect_identical(rec$entries, 2L)
    testthat::expect_length(rec$slot$stack, 0L)
  }
  equivalent()
  # A wrap, a mark and a replace (fill capacity 1) each fire on the trading run.
  firing <- function() {
    rec <- ledgr_test_fold_probe(
      wrap = list(p4_apply = list(observe = c("cash", "nf"), callbacks = list(fcap = function(frame) frame$fcap))),
      replace = list(list(id = "fcap", where = "<envelope>", old = quote(fcap <- 1024L), new = quote(fcap <- 1L))),
      mark = list(list(id = "next_col", where = "p3_plan", after = carrier_next_col, observe = "next_col")))
    testthat::expect_identical(carrier_probe_run(exp, "fired"), reference)
    ledgr_test_probe_check(rec, fired = c("p4_apply", "fcap", "next_col"), counts = c(p4_apply = 5L, fcap = 1L, next_col = 2L))
    exits <- ledgr_test_probe_events(rec, "p4_apply", "exit")
    testthat::expect_identical(vapply(exits, function(ev) ev$observed$nf, 1L), c(1L, 1L, 2L, 2L, 2L))
    testthat::expect_identical(vapply(exits, function(ev) ev$observed$cash, 1), c(989, 989, 963, 963, 963))
    # The lowered fill capacity doubled at the second fill.
    testthat::expect_identical(vapply(exits, function(ev) ev$callbacks$fcap, 1L), c(1L, 1L, 2L, 2L, 2L))
    marks <- ledgr_test_probe_events(rec, "next_col", "mark")
    testthat::expect_identical(vapply(marks, function(ev) ev$i, 1L), c(1L, 3L))
    testthat::expect_identical(vapply(marks, function(ev) ev$invocation, 1L), c(1L, 3L))
    testthat::expect_identical(vapply(marks, function(ev) as.integer(ev$observed$next_col), 1L), c(2L, 4L))
  }
  firing()
  # Observations are frozen copies; a live environment refuses.
  live_observed <- function() {
    ledgr_test_fold_probe(wrap = list(p1_value = list(observe = "live")))
    ledgr::ledgr_run(exp, run_id = "live")
  }
  testthat::expect_error(live_observed(), "`live`.*not a frozen value", class = err)
  live_returned <- function() {
    ledgr_test_fold_probe(wrap = list(p1_value = list(callbacks = list(live = function(frame) frame$live))))
    ledgr::ledgr_run(exp, run_id = "live-callback")
  }
  testthat::expect_error(live_returned(), "callback `live`", class = err)
  frozen <- function() {
    rec <- ledgr_test_fold_probe(wrap = list(p1_value = list(observe = list(live = ledgr_test_probe_env_snapshot))))
    carrier_probe_run(exp, "snapshot")
    ledgr_test_probe_check(rec, fired = "p1_value", counts = c(p1_value = 5L))
    events <- ledgr_test_probe_events(rec, "p1_value")
    testthat::expect_s3_class(events[[1L]]$observed$live, "ledgr_test_env_snapshot")
    # The envelope's `live` changed after each capture; the earlier snapshots did not.
    testthat::expect_identical(vapply(events, function(ev) ev$observed$live$cur_stage, "")[1:2], c("fold", "valuation"))
    testthat::expect_true(is.na(events[[1L]]$observed$live$cur_ts))
  }
  frozen()
  # An error inside a probed run is recorded, propagates unchanged and the seat is restored.
  original <- get("ledgr_fold_envelope", envir = carrier_ns)
  actionable <- quote(actionable <- which(abs(tq - pos) > act_tol))
  faulted <- function() {
    rec <- ledgr_test_fold_probe(wrap = list(p3_plan = list(observe = "processed"), run_loop = list()),
      replace = list(list(id = "fault", where = "p3_plan", old = actionable,
        new = list(quote(if (i == 3L) rlang::abort("injected fault", class = "ledgr_test_probe_fault")), actionable))))
    testthat::expect_error(ledgr::ledgr_run(exp, run_id = "faulted"), "injected fault", class = "ledgr_test_probe_fault")
    rec
  }
  rec <- faulted()
  testthat::expect_identical(get("ledgr_fold_envelope", envir = carrier_ns), original)
  testthat::expect_length(rec$slot$stack, 0L)
  ledgr_test_probe_check(rec, fired = c("p3_plan", "run_loop", "fault"), counts = c(p3_plan = 3L, run_loop = 1L, fault = 3L))
  errors <- ledgr_test_probe_events(rec, phase = "error")
  testthat::expect_identical(vapply(errors, function(ev) ev$site, ""), c("p3_plan", "run_loop"))
  testthat::expect_true(all(vapply(errors, function(ev) "ledgr_test_probe_fault" %in% ev$error$class, NA)))
  testthat::expect_identical(c(errors[[1L]]$i, errors[[1L]]$observed$processed), c(3L, 2L))
  inv <- ledgr_test_probe_invocations(rec)
  testthat::expect_identical(inv$outcome[inv$scope == "p3_plan"], c("exit", "exit", "error"))
  testthat::expect_identical(carrier_probe_run(exp, "after"), reference)
  # The probe cache follows the source; a probe built before a mutation refuses.
  ledgr_test_probe_state$cache <- list()
  spec_wrap <- list(e_advance = list(observe = "processed"))
  build <- function() ledgr_test_fold_probe(wrap = spec_wrap)$cache
  testthat::expect_identical(c(build(), build()), c("miss", "hit"))
  capacity <- list(list(where = "<envelope>", old = quote(capacity <- as.integer(max_events)), new = quote(capacity <- 0L)))
  mutated <- function() {
    ledgr_test_mutate("ledgr_fold_envelope_plain", replace = capacity)
    testthat::expect_error(ledgr::ledgr_run(exp, run_id = "mutated-seat"), class = "ledgr_event_buffer_capacity_exceeded")
    rec <- ledgr_test_fold_probe(wrap = spec_wrap)
    testthat::expect_identical(rec$cache, "invalidated")
    testthat::expect_error(ledgr::ledgr_run(exp, run_id = "mutated"), class = "ledgr_event_buffer_capacity_exceeded")
    rec
  }
  ledgr_test_probe_check(mutated(), silent = "e_advance")
  stale <- function() {
    ledgr_test_fold_probe(wrap = spec_wrap)
    ledgr_test_mutate("ledgr_fold_envelope_plain", replace = capacity)
    ledgr::ledgr_run(exp, run_id = "stale")
  }
  testthat::expect_error(stale(), "Stale fold probe", class = err)
})

# Three durable runs: review.
# ledgr-test-profile: review
testthat::test_that("the fold checks the planned pulse's carrier only with debug on", {
  ledgr_test_claim("LCL-1002", block = "LTB-1002", rule = "contract-execution-fold-core", kind = "negative")
  debug <- get(".ledgr_debug", envir = carrier_ns)
  exp <- carrier_probe_experiment()
  reference <- carrier_probe_run(exp, "reference")
  # A stop in the guard's debug branch fails the run with debug on and changes nothing with debug off.
  control <- function() {
    ledgr_test_mutate("ledgr_plan_result", replace = list(list(
      old = quote(if (.ledgr_debug) ledgr_carrier_plan(x, context_pos, actionable_k, n_ids) else x),
      new = quote(if (.ledgr_debug) { # nolint: brace_linter. A mutation pattern: its layout is the fixture.
        stop("control: never reached with debug off")
        ledgr_carrier_plan(x, context_pos, actionable_k, n_ids)
      } else x))))
    if (debug) {
      testthat::expect_error(ledgr::ledgr_run(exp, run_id = "control"), "control: never reached with debug off", fixed = TRUE)
    } else {
      testthat::expect_identical(carrier_probe_run(exp, "control"), reference)
    }
  }
  control()
  # One carrier check per planned pulse with debug on, none with debug off.
  calls <- 0L
  carrier_plan <- get("ledgr_carrier_plan", envir = carrier_ns)
  testthat::local_mocked_bindings(ledgr_carrier_plan = function(...) {
    calls <<- calls + 1L
    carrier_plan(...)
  }, .package = "ledgr")
  rec <- ledgr_test_fold_probe(mark = list(list(id = "planned", where = "p3_plan", after = carrier_next_col)))
  testthat::expect_identical(carrier_probe_run(exp, "counted"), reference)
  ledgr_test_probe_check(rec, fired = "planned", counts = c(planned = 2L))
  testthat::expect_identical(calls, if (debug) 2L else 0L)
})

# Runs the phase checker on the package sources and its thirteen mutation fixtures (about 5 s): review.
# ledgr-test-profile: review
testthat::test_that("each fold stage writes only its allowed state, and the phase checker catches each mutation kind", {
  ledgr_test_claim("LCL-0277", block = "LTB-0279", rule = "contract-execution-fold-core", kind = "negative")
  root <- ledgr_test_source_root()
  checker <- new.env(parent = baseenv())
  sys.source(file.path(root, "tools", "check-fold-phase-contract.R"), envir = checker)
  testthat::expect_silent(checker$ledgr_fold_phase_check(root))
  paths <- list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE)
  envelope <- checker$ledgr_fold_phase_function_sources(paths)$ledgr_fold_envelope_plain
  testthat::expect_false(is.null(envelope))
  # Not vacuous: every stage has read and write sets, writes through helper closures attributed.
  sets <- checker$ledgr_fold_phase_stage_sets(paths)
  testthat::expect_identical(sets$stage, checker$ledgr_fold_phase_stages)
  writes <- stats::setNames(strsplit(sets$writes, " ", fixed = TRUE), sets$stage)
  wanted <- list(p1_value = c("cash", "pos", "book", "position_facts"), p2_decide = c("dr", "nd", "szr", "nsz"),
                 p3_plan = c("dr", "nd"), p4_apply = c("dr", "nd", "fl", "nf"))
  for (s in names(wanted)) testthat::expect_true(all(wanted[[s]] %in% writes[[s]]), info = s)
  testthat::expect_true(all(lengths(strsplit(sets$reads, " ", fixed = TRUE)) > 0L))
  findings <- function(fn) {
    path <- tempfile(fileext = ".R")
    on.exit(unlink(path), add = TRUE)
    writeLines(c("ledgr_fold_envelope_plain <-", deparse(fn, width.cutoff = 500L)), path)
    checker$ledgr_fold_phase_source_findings(path)
  }
  # The envelope with its closure `name` edited by f(), or with `stmt` prepended to that closure.
  in_closure <- function(name, f) {
    body <- envelope[[3L]]
    hit <- 0L
    for (k in seq_along(body)[-1L]) {
      s <- body[[k]]
      if (is.call(s) && identical(s[[1L]], as.name("<-")) && identical(s[[2L]], as.name(name))) {
        body[[k]][[3L]] <- f(s[[3L]])
        hit <- hit + 1L
      }
    }
    stopifnot(hit == 1L)
    out <- envelope
    out[[3L]] <- body
    out
  }
  prepend <- function(name, stmt) {
    in_closure(name, function(cl) {
    cl[[3L]] <- as.call(c(list(as.name("{")), list(stmt), as.list(cl[[3L]])[-1L]))
    cl
  })
  }
  loop_body <- ledgr_test_probe_strip(quote({
    v1 <- p1_value(i)
    if (v1$stop) break
    v2 <- p2_decide(i, v1)
    if (v2$stop) break
    v3 <- p3_plan(i, v1, v2)
    if (v3$stop) break
    n_fill <- p4_apply(i, v1, v2, v3$batch)
    p5_commit(i, v1, v2, v3$batch, n_fill)
    if (!e_advance()) break
  }))
  loop <- as.list(loop_body)[-1L]
  # The envelope with its one loop body replaced by `stmts`.
  edit_loop <- function(stmts) {
    hits <- 0L
    walk <- function(x) {
      if (identical(x, loop_body)) {
        hits <<- hits + 1L
        return(as.call(c(list(as.name("{")), stmts)))
      }
      if (is.call(x)) for (k in seq_along(x)) {
        v <- x[[k]]
        if (!missing(v) && !is.null(v)) x[[k]] <- walk(v)
      }
      x
    }
    out <- walk(envelope)
    stopifnot(hits == 1L)
    out
  }
  testthat::expect_identical(findings(envelope), character())
  testthat::expect_identical(loop[7:8], as.list(ledgr_test_probe_strip(quote({
    n_fill <- p4_apply(i, v1, v2, v3$batch)
    p5_commit(i, v1, v2, v3$batch, n_fill)
  })))[-1L])
  mutations <- list(
    data_frame_argument = in_closure("p2_decide", function(cl) {
      cl[[2L]] <- as.pairlist(alist(i = , v1 = , bars = ))
      cl
    }),
    data_frame_slot = prepend("p4_apply", quote(fl <<- data.frame(x = 1))),
    second_mutable_aggregate = prepend("p2_decide", quote(state_copy <- new.env())),
    ctx_references_carrier = prepend("p2_decide", quote(ctx$private <- live)),
    slot_owner = prepend("p2_decide", quote(cash <<- 1)),
    service_owner = prepend("p2_decide", quote(ledgr_marks_pulse(provider, marks_state$state, i, pulses_posix[[i]], pos, ids))),
    history_service_owner = prepend("p3_plan", quote(history_reader$view(i))),
    substrate_reference = prepend("p3_plan", quote(planes <- substrate$bars)),
    duplicated_inline_stage_body = edit_loop(c(loop[1:3],
      list(quote(ledgr_call_strategy_fn(strategy_fn, NULL, strategy_params, strategy_signature))), loop[-(1:3)])),
    environment_vector_write = prepend("p4_apply", quote(collapse::setv(pos, 1L, 1))),
    returned_data_frame = in_closure("p3_plan", function(cl) {
      b <- as.list(cl[[3L]])
      b[[length(b)]] <- quote(list(batch = data.frame(x = 1), stop = FALSE))
      cl[[3L]] <- as.call(b)
      cl
    }),
    stage_call_count = edit_loop(loop[-8L]),
    stage_call_order = edit_loop(c(loop[1:6], loop[[8L]], loop[[7L]], loop[-(1:8)])),
    envelope_slot_owner = prepend("run_loop", quote(cash <<- 1))
  )
  for (kind in names(mutations)) {
    expected <- if (identical(kind, "history_service_owner")) "service_owner" else kind
    testthat::expect_true(any(startsWith(findings(mutations[[kind]]), paste0(expected, ":"))), info = kind)
  }
  # The P4/P5 swap reaches the order rule only; a stage called twice reaches the count rule.
  testthat::expect_false(any(startsWith(findings(mutations$stage_call_order), "stage_call_count:")))
  testthat::expect_true(any(startsWith(findings(edit_loop(c(loop[1:3], loop[3L], loop[-(1:3)]))), "stage_call_count:")))
  # A write moved into a helper closure stays a P2 write; an alias is a second mutable aggregate.
  testthat::expect_true("slot_owner:ledgr_fold_envelope_plain/p2_decide:cash" %in%
                          findings(prepend("loop_add_sizing", quote(cash <<- 1))))
  testthat::expect_true(any(startsWith(findings(prepend("p2_decide", quote(state_copy <- live))), "second_mutable_aggregate:")))
  # No envelope is a finding, never a pass.
  empty <- tempfile(fileext = ".R")
  on.exit(unlink(empty), add = TRUE)
  writeLines("ledgr_other <- function() NULL", empty)
  testthat::expect_identical(checker$ledgr_fold_phase_source_findings(empty), "envelope_missing:ledgr_fold_envelope_plain")
})

# Reads the package's sources and design documents: review.
# ledgr-test-profile: review
testthat::test_that("typed accounting rows carry every field in literal columns and replay as grouped blocks across fetch boundaries", {
  ledgr_test_claim("LCL-0539", block = "LTB-0550", rule = "contract-execution-accounting-events", kind = "negative")
  ns <- carrier_ns
  row <- function(seq, type, qty = NA_real_, price = NA_real_, fee = 0, side = NA_character_, cash_delta, position_delta, ...) {
    ns$ledgr_accounting_rows(event_id = paste0("typed-", seq), run_id = "typed-accounting",
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + seq, event_type = type, instrument_id = "AAA", side = side, qty = qty,
      price = price, fee = fee, event_seq = as.integer(seq), cash_delta = cash_delta, position_delta = position_delta, ...)
  }
  opening <- function(seq = 1L) {
    row(seq, "CASHFLOW", qty = 10, price = 100, cash_delta = 0, position_delta = 10,
                                    source = "opening_position")
  }
  dispose <- function(seq = 2L, source = "corporate_action_disposition", before = 10, price = 110, realized = 100,
                      choice = "last_mark") {
    lifetime <- identical(source, "lifetime_terminal_disposition")
    row(seq, "DISPOSITION", qty = abs(before), price = price, cash_delta = before * price, position_delta = -before,
      source = source, source_fact_id = paste0("fact-", seq), disposition_policy_id = paste0("policy-", seq),
      disposition_choice = choice, disposition_basis = if (lifetime) "label" else "evidence",
      mark_source = if (identical(choice, "write_off")) "write_off" else "current_close",
      mark_source_ts_utc = as.POSIXct("2020-01-01", tz = "UTC"), mark_age = 0L, position_before = before,
      realized_model_pnl = realized, affected_marked_exposure = abs(before * price),
      terminal_event = if (lifetime) "delisting" else NA_character_, matched_label = if (lifetime) "delisting" else NA_character_)
  }
  # The store's literal wide ledger catalogue (schema 126).
  columns <- c("event_id", "run_id", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "event_seq",
    "cash_delta", "position_delta", "source", "source_fact_id", "entitled_quantity", "gross_cash_per_parent_unit",
    "amount_policy_id", "posting_policy_id", "late_arrival", "affected_marked_exposure", "terminal_event", "matched_label",
    "disposition_policy_id", "disposition_choice", "disposition_basis", "mark_source", "mark_source_ts_utc", "mark_age",
    "haircut_fraction", "position_before", "realized_model_pnl")
  testthat::expect_identical(ns$ledgr_experiment_store_schema_version, 126L)
  testthat::expect_identical(ns$ledgr_accounting_event_columns(), columns)
  testthat::expect_false("subtype" %in% ns$ledgr_accounting_event_columns())
  ddl <- unname(ns$ledgr_current_schema_definition()$tables[["ledger_events"]])
  testthat::expect_no_match(ddl, "meta_json", fixed = TRUE)
  for (column in columns) testthat::expect_match(ddl, column, fixed = TRUE, info = column)
  testthat::expect_match(ddl, "UNIQUE(run_id, event_seq)", fixed = TRUE)
  testthat::expect_match(ddl, paste("'opening_position', 'corporate_action_cash', 'corporate_action_disposition',",
                                    "'lifetime_terminal_disposition'"), fixed = TRUE)
  # Producers build typed rows directly; rows reach the store only through the handler and the sink's one append.
  body_text <- function(name) paste(deparse(body(get(name, envir = ns))), collapse = "\n")
  producers <- c(ledgr_fill_event_payload = "ledgr_accounting_empty_columns", ledgr_opening_position_event_rows = "ledgr_accounting_rows",
                 ledgr_corporate_action_plan = "ledgr_accounting_rows", ledgr_disposition_post = "ledgr_accounting_rows")
  for (name in names(producers)) {
    src <- body_text(name)
    testthat::expect_match(src, producers[[name]], fixed = TRUE, info = name)
    for (old in c("meta_json", "canonical_json", "ledgr_json_read_nested")) testthat::expect_no_match(src, old, fixed = TRUE, info = name)
  }
  boundary <- list(
    ledgr_write_opening_position_events = c("ledgr_opening_position_event_rows", "ledgr_validate_accounting_append", "ledgr_store_append"),
    ledgr_output_sink_duckdb = "ledgr_store_append(con, \"ledger_events\"",
    ledgr_output_handler = c("append_compiled_spot_batch", "ledgr_accounting_rows", "validate_append", "ledgr_fill_event_payload"),
    ledgr_run_restart_nonterminal = "ledgr_write_opening_position_events")
  for (name in names(boundary)) for (needle in boundary[[name]]) testthat::expect_match(body_text(name), needle, fixed = TRUE, info = name)
  for (removed in c("ledgr_write_fill_events", "ledgr_write_fill_publication_row", "ledgr_lot_parse_meta")) {
    testthat::expect_false(exists(removed, envir = ns, inherits = FALSE), info = removed)
  }
  root <- testthat::test_path("..", "..")
  sites <- do.call(rbind, lapply(sort(list.files(file.path(root, "R"), "[.]R$", full.names = TRUE)), function(path) {
    src <- paste(readLines(path, warn = FALSE), collapse = "\n")
    n <- vapply(c(append = "ledgr_store_append(con, \"ledger_events\"", insert = "INSERT INTO ledger_events"), function(p) {
      hits <- gregexpr(p, src, fixed = TRUE)[[1L]]
      if (identical(hits[[1L]], -1L)) 0L else length(hits)
    }, 1L)
    if (any(n > 0L)) data.frame(path = paste0("R/", basename(path)), pattern = names(n)[n > 0L], count = unname(n[n > 0L]))
  }))
  testthat::expect_identical(sites, data.frame(path = c("R/backtest-runner.R", "R/output-handler.R"), pattern = "append", count = 1L))
  # The contracts, the fold manual and the corporate-action reader teach no metadata list.
  contracts <- readLines(file.path(root, "inst", "design", "contracts.md"), warn = FALSE)
  publication <- contracts[grepl("^\\| publication \\|", contracts)]
  testthat::expect_length(publication, 1L)
  for (old in c("meta_json", "one metadata list")) testthat::expect_no_match(publication, old, fixed = TRUE)
  start <- grep("^### Event Staging And Parallel Sweeps$", contracts)
  end <- start + grep("^### ", contracts[(start + 1L):length(contracts)])[[1L]]
  staging <- paste(contracts[start:(end - 1L)], collapse = "\n")
  for (old in c("meta_json", "per-event `meta` list", "writes its event-order realized P&L")) {
    testthat::expect_no_match(staging, old, fixed = TRUE)
  }
  manual <- readLines(file.path(root, "inst", "design", "manual", "execution_fold_core.qmd"), warn = FALSE)
  emission <- manual[grep("^Event emission dispatch is handler-based\\.", manual):(grep("^### Availability Path$", manual) - 1L)]
  testthat::expect_no_match(paste(emission, collapse = "\n"), "meta_json", fixed = TRUE)
  testthat::expect_no_match(paste(readLines(file.path(root, "R", "corporate-action-results.R"), warn = FALSE), collapse = "\n"),
                            "parsed `meta`", fixed = TRUE)
  # An opening of 10 at 100, a sale of 15 at 120 (fee 5), corporate cash of
  # 50 and a lifetime write-off of the short 5 prepare to typed operations.
  fill <- row(2L, "FILL", side = "SELL", qty = 15, price = 120, fee = 5, cash_delta = 1795, position_delta = -15)
  cash <- row(3L, "CASHFLOW", cash_delta = 50, position_delta = 0, source = "corporate_action_cash", source_fact_id = "cash-fact",
    entitled_quantity = 5, gross_cash_per_parent_unit = 10, amount_policy_id = "amount-policy",
    posting_policy_id = "posting-policy", late_arrival = FALSE, affected_marked_exposure = 600)
  disposition <- dispose(4L, source = "lifetime_terminal_disposition", before = -5, price = 0, realized = 600, choice = "write_off")
  rows <- rbind(opening(), fill, cash, disposition)
  prepared <- ns$ledgr_prepare_accounting_events(rows, "AAA")
  testthat::expect_false("meta" %in% names(prepared))
  testthat::expect_identical(prepared$operation, c(3L, 1L, 2L, 4L))
  testthat::expect_identical(prepared$source, c("opening_position", NA, "corporate_action_cash", "lifetime_terminal_disposition"))
  testthat::expect_identical(prepared$source_fact_id, c(NA, NA, "cash-fact", "fact-4"))
  testthat::expect_equal(prepared$cash_delta, c(0, 1795, 50, 0))
  testthat::expect_equal(prepared$position_delta, c(10, -15, 0, 5))
  testthat::expect_identical(prepared$terminal_event, c(NA, NA, NA, "delisting"))
  testthat::expect_equal(prepared$affected_marked_exposure, c(NA, NA, 600, 0))
  # A disposition after 100 cash rows keeps every typed evidence field.
  early <- do.call(rbind, lapply(2:101, function(s) {
    row(s, "CASHFLOW", cash_delta = 0, position_delta = 0,
    source = "corporate_action_cash", source_fact_id = paste0("early-cash-", s), entitled_quantity = 0,
    gross_cash_per_parent_unit = 1, amount_policy_id = "amount-policy", posting_policy_id = "posting-policy",
    late_arrival = FALSE, affected_marked_exposure = 0)
  }))
  late <- ns$ledgr_prepare_accounting_events(rbind(opening(1L), early, dispose(102L)), "AAA")
  testthat::expect_identical(lapply(late[c("qty", "price", "position_before", "position_delta", "realized_model_pnl",
                                            "disposition_policy_id")], `[[`, 102L),
                             list(qty = 10, price = 110, position_before = 10, position_delta = -10, realized_model_pnl = 100,
                                  disposition_policy_id = "policy-102"))
  replay <- ns$ledgr_replay_accounting_events(prepared, initial_cash = 1000)
  testthat::expect_equal(replay$cash, 2845)
  testthat::expect_equal(unname(replay$positions[["AAA"]]), 0)
  testthat::expect_equal(replay$event_realized, c(0, 195, 195, 795))
  # Two fetched blocks replay as one, carrying cash, positions, lots and order state.
  first <- ns$ledgr_prepare_accounting_events(rows[1:2, ], "AAA")
  first_replay <- ns$ledgr_replay_accounting_events(first, initial_cash = 1000)
  second <- function(x) {
    ns$ledgr_prepare_accounting_events(x, first$instrument_ids, prior_event_seq = tail(first$event_seq, 1L),
                                                           prior_ts_utc = tail(first$ts_utc, 1L))
  }
  second_replay <- ns$ledgr_replay_accounting_events(second(rows[3:4, ]), initial_cash = first_replay$cash,
    initial_positions = first_replay$positions, lot_state = first_replay$lot_state)
  testthat::expect_equal(second_replay$cash, replay$cash)
  testthat::expect_equal(second_replay$positions, replay$positions)
  testthat::expect_equal(second_replay$lot_state$realized_pnl, replay$lot_state$realized_pnl)
  duplicate <- rows[3:4, ]
  duplicate$event_seq[[1L]] <- 2L
  testthat::expect_error(second(duplicate), class = "ledgr_invalid_accounting_event")
  decreasing <- rows[3:4, ]
  decreasing$ts_utc[[1L]] <- first$ts_utc[[1L]]
  testthat::expect_error(second(decreasing), class = "ledgr_invalid_accounting_event")
  # Malformed evidence refuses.
  set <- function(r, name, value) {
    r[[name]] <- value
    r
  }
  testthat::expect_error(ns$ledgr_prepare_accounting_events(dispose(price = 0, realized = -1000)), class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(ns$ledgr_prepare_accounting_events(set(cash, "cash_delta", 49)), class = "ledgr_invalid_ledger_meta")
  malformed <- list(required = set(disposition, "disposition_policy_id", NA_character_), required = set(disposition, "qty", NA_real_),
    required = set(disposition, "price", NA_real_), null = set(disposition, "entitled_quantity", 1),
    null = set(disposition, "amount_policy_id", "not-applicable"), null = set(disposition, "late_arrival", FALSE),
    integral = set(disposition, "mark_age", 1.5), non_negative = set(disposition, "mark_age", -1),
    integral = set(disposition, "event_seq", 4.5), vocabulary = set(disposition, "unexpected_key", "x"),
    formula = set(disposition, "cash_delta", 1099))
  for (k in seq_along(malformed)) {
    testthat::expect_error(ns$ledgr_prepare_accounting_events(malformed[[k]]), class = "ledgr_invalid_accounting_event",
                           info = names(malformed)[[k]])
  }
  # The handler's append validation of ledgr-owned rows runs in debug only.
  if (get(".ledgr_debug", envir = ns)) {
    memory <- function() ns$ledgr_output_handler(ns$ledgr_output_sink_memory("typed-accounting"))
    handler <- memory()
    handler$init_buffers(4L)
    handler$append_event_rows(opening(1L))
    testthat::expect_error(handler$append_event_rows(opening(1L)), class = "ledgr_invalid_accounting_event")
    testthat::expect_error(handler$append_event_rows(set(opening(2L), "ts_utc", as.POSIXct("2019-12-31", tz = "UTC"))),
                           class = "ledgr_invalid_accounting_event")
    resumed <- memory()
    resumed$seed_event_boundary(8L, as.POSIXct("2020-01-08", tz = "UTC"))
    resumed$init_buffers(2L)
    testthat::expect_error(resumed$append_event_rows(set(opening(8L), "ts_utc", as.POSIXct("2020-01-09", tz = "UTC"))),
                           class = "ledgr_invalid_accounting_event")
    testthat::expect_error(resumed$append_event_rows(set(opening(9L), "ts_utc", as.POSIXct("2020-01-07", tz = "UTC"))),
                           class = "ledgr_invalid_accounting_event")
    filled <- memory()
    filled$init_buffers(1L)
    wrong <- list(side = 1L, qty = 1, price = 100, fee = 0, cash_delta = -99, position_delta = 1,
                  exec_ts = as.numeric(as.POSIXct("2020-01-02", tz = "UTC")))
    testthat::expect_error(filled$write_fill_events(wrong, 1L, "AAA", 1L, use_transaction = FALSE, stage = TRUE),
                           class = "ledgr_invalid_accounting_event")
  }
})

testthat::test_that("an imported lot book keeps cash, maps openings onto the run axis and refuses malformed books", {
  ledgr_test_claim("LCL-1003", block = "LTB-1003", rule = "contract-execution-fold-carrier", kind = "negative")
  ns <- carrier_ns
  ids <- c("AAA", "BBB", "CCC")
  import <- function(book, cash = 1, positions = NULL) {
    ns$ledgr_carrier_import_state(list(cash = cash, positions = positions, lot_state = book), ids)
  }
  opening <- ns$ledgr_lot_book_from_opening(ids, c(CCC = 2, AAA = -1), c(CCC = 10, AAA = 5))
  imported <- import(opening, cash = 100, positions = c(CCC = 2, AAA = -1))
  testthat::expect_identical(list(imported$positions, imported$lot_state$net_by_inst, imported$cash), list(c(-1, 0, 2), c(-1, 0, 2), 100))
  # Without lot_state an empty book; a book extended by a flat entry is truncated to the axis.
  testthat::expect_identical(ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL), ids)$lot_state, ns$ledgr_lot_book(3L))
  extended <- ns$ledgr_lot_book_extend(opening, 4L)
  testthat::expect_identical(import(extended)$lot_state, opening)
  corrupt <- opening
  corrupt$lot_qty[[1L]] <- NA_real_
  testthat::expect_error(import(corrupt), class = "ledgr_lot_state_invariant")
  testthat::expect_error(import(ns$ledgr_lot_fill(extended, 4L, 1L, 1, 1)$book), class = "ledgr_lot_state_invariant")
  testthat::expect_error(ns$ledgr_lot_book_from_opening(ids, c(ZZZ = 1), c(ZZZ = 1)), class = "ledgr_lot_state_invariant")
  # The book group: a valid and an empty book pass; each malformed storage, length, bound or segment is a problem.
  book <- carrier_book3()
  testthat::expect_null(ns$ledgr_lot_book_problem(book, 3L))
  testthat::expect_null(ns$ledgr_lot_book_problem(ns$ledgr_lot_book(0L), 0L))
  testthat::expect_identical(ns$ledgr_lot_book_validate(book, 3L), book)
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(book, 2L)))
  set <- function(b, field, value, at = NULL) {
    if (is.null(at)) b[[field]] <- value else b[[field]][[at]] <- value
    b
  }
  bad <- list(storage_type = set(book, "offset", as.numeric(book$offset)), shortened_column = set(book, "net_by_inst", book$net_by_inst[-1L]),
    bound = set(book, "tail", book$capacity[[1L]] + 1L, 1L), untyped_empty = set(book, "lot_qty", list()),
    overlapping_segments = set(book, "offset", book$offset[[2L]] - 1L, 2L),
    live_slot_na = set(book, "lot_qty", NA_real_, book$offset[[1L]] + book$head[[1L]]),
    net_not_lot_derived = set(book, "net_by_inst", book$net_by_inst[[1L]] + 1, 1L), total_nan = set(book, "realized_comp", NaN),
    empty_head_tail = set(set(book, "head", 2L, 3L), "tail", 1L, 3L))
  for (name in names(bad)) testthat::expect_false(is.null(ns$ledgr_lot_book_problem(bad[[name]])), info = name)
  testthat::expect_error(ns$ledgr_lot_book_validate(bad$bound), class = "ledgr_lot_state_invariant")
  # Totals are typed scalars (a length-2 and a length-0 total that concatenate to three included).
  for (field in c("total_cost_basis", "realized_pnl", "realized_comp")) {
    for (value in list(0L, c(book[[field]], 1), numeric(), NA_real_)) {
      testthat::expect_false(is.null(ns$ledgr_lot_book_problem(set(book, field, value))), info = field)
    }
  }
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(set(set(book, "total_cost_basis", c(0, 1)), "realized_pnl", numeric()))))
  # Empty operations keep the book and return typed empty applied rows.
  applied_fields <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
                      "event_realized", "event_cost_basis")
  empty <- list(opening = ns$ledgr_lot_opening(book, integer(), numeric(), numeric()),
                fill = ns$ledgr_lot_fill(book, integer(), integer(), numeric(), numeric()),
                disposition = ns$ledgr_lot_disposition(book, integer(), integer(), numeric(), numeric()))
  for (name in names(empty)) {
    testthat::expect_identical(empty[[name]]$book, book, info = name)
    testthat::expect_identical(names(empty[[name]]$applied), applied_fields, info = name)
    testthat::expect_true(all(vapply(empty[[name]]$applied, function(v) is.double(v) && length(v) == 0L, NA)), info = name)
  }
  # Aggregates are exact reductions at construction: one lot of 1e9 with its net or basis corrupted.
  big <- ns$ledgr_lot_book_from_opening("AAA", c(AAA = 1e9), c(AAA = 3.25))
  testthat::expect_null(ns$ledgr_lot_book_problem(big))
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(set(big, "net_by_inst", 1e9 + 1, 1L))))
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(set(big, "cost_basis_by_inst", 42, 1L))))
  # A book reached by fills (buy 1e9, buy 0.1, sell 1e9) leaves a 0.1 lot under
  # a drifted cached net: accepted without the reduction check, at fold entry
  # and through the compiled unpack; refused with it.
  drift <- ns$ledgr_lot_fill(ns$ledgr_lot_book(1L), 1L, 1L, 1e9, 1)$book
  drift <- ns$ledgr_lot_fill(drift, 1L, 1L, 0.1, 1)$book
  drift <- ns$ledgr_lot_fill(drift, 1L, -1L, 1e9, 1)$book
  testthat::expect_identical(ns$ledgr_lot_book_live(drift)$qty, 0.1)
  testthat::expect_false(identical(drift$net_by_inst, 0.1))
  testthat::expect_null(ns$ledgr_lot_book_problem(drift, reduction = FALSE))
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(drift)))
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(set(book, "net_by_inst", 1e-300, 3L), reduction = FALSE)))
  testthat::expect_identical(ns$ledgr_carrier_import_state(list(cash = 1, positions = NULL, lot_state = drift), "AAA")$lot_state, drift)
  batch <- c(ns$ledgr_carrier_compiled_pack(drift),
             drift[c("net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")])
  testthat::expect_identical(ns$ledgr_carrier_compiled_unpack(batch, 1L)$net_by_inst, drift$net_by_inst)
  # An opening whose net or basis drifts by one part in 1e12 refuses at construction.
  open_lots <- ns$ledgr_lot_opening
  for (field in c("net_by_inst", "cost_basis_by_inst")) {
    testthat::local_mocked_bindings(ledgr_lot_opening = function(book, pos, qty, price) {
      out <- open_lots(book, pos, qty, price)
      out$book[[field]][pos] <- out$book[[field]][pos] * (1 + 1e-12)
      out
    }, .package = "ledgr")
    testthat::expect_error(ns$ledgr_lot_book_from_opening(c("AAA", "BBB"), c(AAA = 2, BBB = -1), c(AAA = 10, BBB = 5)),
                           class = "ledgr_lot_state_invariant", info = field)
  }
})

testthat::test_that("lot input refuses each operation's invalid rows and, with debug on, malformed shapes and duplicate instruments", {
  ledgr_test_claim("LCL-1004", block = "LTB-1004", rule = "contract-execution-fills-and-lots", kind = "negative")
  ns <- carrier_ns
  debug <- get(".ledgr_debug", envir = ns)
  input <- function(op, ...) ns$ledgr_lot_input(ns[[paste0(".ledgr_lot_", op)]], ...)
  testthat::expect_identical(input("fill", c(1L, 2L), c(1L, -1L), c(1, 2), c(10, 20), 0.5)$fee, c(0.5, 0.5))
  testthat::expect_length(input("fill", integer(), integer(), numeric(), numeric())$pos, 0L)
  # Economic rules refuse in production; shape, empty-column type and distinct positions in debug only.
  invalid <- list(storage_type = quote(input("fill", 1L, "BUY", 1, 10)), bound = quote(input("fill", 0L, 1L, 1, 10)),
    opening_zero = quote(input("opening", 1L, 0L, 0, 10)), opening_side = quote(input("opening", 1L, 1L, 2, 10)),
    disposition_fee = quote(input("disposition", 1L, -1L, 2, 10, 1)),
    disposition_negative_price = quote(input("disposition", 1L, -1L, 2, -1)))
  shape <- list(shortened_column = quote(input("fill", c(1L, 2L), c(1L, 1L), 1, c(10, 20))),
    untyped_empty = quote(input("fill", integer(), integer(), list(), numeric())),
    duplicate_instrument = quote(input("fill", c(1L, 1L), c(1L, 1L), c(1, 1), c(10, 10))))
  for (name in names(c(invalid, if (debug) shape))) {
    testthat::expect_error(eval(c(invalid, shape)[[name]]), class = "ledgr_invalid_lot_fill", info = name)
  }
  # Openings take a signed quantity and a basis of either sign; a disposition may close at zero price.
  testthat::expect_silent(input("opening", c(1L, 2L), c(0L, 0L), c(-2, 3), c(-4, 0)))
  testthat::expect_silent(input("disposition", 1L, -1L, 2, 0))
  if (debug) {
    # A kernel call refuses duplicate instruments; the bare dispatcher, which skips the input check, accepts them.
    testthat::expect_error(ns$ledgr_lot_fill(ns$ledgr_lot_book(2L), c(1L, 1L), c(1L, 1L), c(1, 2), c(10, 11)),
                           class = "ledgr_invalid_lot_fill")
    testthat::expect_false(carrier_refused(ns$ledgr_lot_apply(ns$ledgr_lot_book(2L), list(operation = rep(ns$.ledgr_lot_fill, 2L),
      pos = c(1L, 1L), side = c(1L, 1L), qty = c(1, 2), price = c(10, 11), fee = numeric(2L), position_before = rep(NA_real_, 2L),
      realized_model_pnl = rep(NA_real_, 2L)))))
  }
})

# Reads the package's sources: review.
# ledgr-test-profile: review
testthat::test_that("no lot kernel operation writes its input book by reference", {
  ledgr_test_claim("LCL-1005", block = "LTB-1005", rule = "contract-execution-fold-carrier", kind = "negative")
  fns <- carrier_sources()
  check <- function(e) intersect(carrier_heads(e), c("setv", "set", "setattr", ":=", "setDT"))
  hits <- function(fs) unlist(Map(function(nm, e) if (length(check(e))) nm, names(fs), fs))
  testthat::expect_length(hits(fns[grepl("^ledgr_lot_", names(fns))]), 0L)
  testthat::expect_gt(length(hits(list(kernel = carrier_inject(fns$ledgr_lot_apply, "collapse::setv(book$lot_qty, 1L, 0)")))), 0L)
  # At run time a batch of three fills leaves its input book untouched; a by-reference write is seen.
  ns <- carrier_ns
  book <- carrier_book3()
  before <- unserialize(serialize(book, NULL))
  ns$ledgr_lot_fill(book, c(1L, 2L, 3L), c(-1L, 1L, 1L), c(2.5, 4, 1), c(99, 49, 10), c(0, 0.1, 0))
  testthat::expect_identical(book, before)
  shared <- unserialize(serialize(book, NULL))
  out <- ns$ledgr_lot_fill(shared, 1L, 1L, 1, 101)
  collapse::setv(shared$lot_qty, seq_along(out$book$lot_qty), out$book$lot_qty, vind1 = TRUE)
  testthat::expect_false(identical(shared, before))
})

testthat::test_that("stored block replay equals one kernel operation per event and adds each cash effect once", {
  ledgr_test_claim("LCL-1006", block = "LTB-1006", rule = "contract-execution-fold-carrier", kind = "reference",
                   faults = c("merged_repeated_openings", "simple_admits_over"))
  ns <- carrier_ns
  # Openings A 1.5 at 10.25, A 1.75 at 10.5, B 0.5 at 21, C -2 at 30; then
  # sales of A and B, corporate cash 3.5 on A, buys of B and C.
  sell <- ledgr_test_fill_effects(c("SELL", "SELL"), c(2.5, 1.25), c(11.37, 20.11), c(0.4, 0.2))
  buy <- ledgr_test_fill_effects(c("BUY", "BUY"), c(3, 0.75), c(19.5, 33.3), c(0, 0.1))
  na <- function(at, value, type = NA) replace(rep(type, 9L), at, value)
  ev <- ns$ledgr_accounting_rows(event_id = paste0("e", 1:9), run_id = "r",
    ts_utc = as.POSIXct("2020-01-02 21:00:00", tz = "UTC") + 86400 * c(0, 0, 0, 0, 1, 1, 1, 2, 2),
    event_type = c(rep("CASHFLOW", 4L), "FILL", "FILL", "CASHFLOW", "FILL", "FILL"),
    instrument_id = c("A", "A", "B", "C", "A", "B", "A", "B", "C"), side = c(NA, NA, NA, NA, "SELL", "SELL", NA, "BUY", "BUY"),
    qty = c(1.5, 1.75, 0.5, -2, 2.5, 1.25, NA, 3, 0.75), price = c(10.25, 10.5, 21, 30, 11.37, 20.11, NA, 19.5, 33.3),
    fee = c(0, 0, 0, 0, 0.4, 0.2, 0, 0, 0.1), cash_delta = c(0, 0, 0, 0, sell$cash_delta, 3.5, buy$cash_delta),
    position_delta = c(1.5, 1.75, 0.5, -2, sell$position_delta, 0, buy$position_delta),
    source = na(c(1:4, 7L), c(rep("opening_position", 4L), "corporate_action_cash"), NA_character_),
    source_fact_id = na(7L, "cash-7", NA_character_), entitled_quantity = na(7L, 1, NA_real_),
    gross_cash_per_parent_unit = na(7L, 3.5, NA_real_), amount_policy_id = na(7L, "gross", NA_character_),
    posting_policy_id = na(7L, "effective_close", NA_character_), late_arrival = na(7L, FALSE),
    affected_marked_exposure = na(7L, 0, NA_real_), event_seq = 1:9)
  prepared <- ns$ledgr_prepare_accounting_events(ev, c("A", "B", "C"))
  replay <- ns$ledgr_replay_accounting_events(prepared, initial_cash = 50)
  book <- ns$ledgr_lot_book(3L)
  fields <- c("event_realized", "event_cost_basis", "position_after", "close_qty", "open_qty")
  for (i in which(prepared$operation != 2L)) {
    res <- if (prepared$operation[[i]] == 3L) {
      ns$ledgr_lot_opening(book, prepared$instrument_index[[i]], prepared$lot_qty[[i]], prepared$lot_price[[i]])
    } else {
      ns$ledgr_lot_fill(book, prepared$instrument_index[[i]], prepared$lot_side[[i]], prepared$lot_qty[[i]],
                        prepared$lot_price[[i]], prepared$fee[[i]])
    }
    book <- res$book
    testthat::expect_identical(lapply(replay[fields], `[[`, i), res$applied[fields], info = i)
  }
  testthat::expect_identical(replay$lot_state, book)
  testthat::expect_identical(replay$position_after[[7L]], book$net_by_inst[[1L]])
  testthat::expect_identical(unname(replay$positions), book$net_by_inst)
  # Cash adds each published effect once, in event order.
  effects <- c(0, 0, 0, 0, 2.5 * 11.37 - 0.4, 1.25 * 20.11 - 0.2, 3.5, -(3 * 19.5), -(0.75 * 33.3 + 0.1))
  testthat::expect_identical(replay$cash, Reduce(`+`, effects, 50))
})

testthat::test_that("stored replay refuses an earlier witness error before a later malformed disposition, in either order", {
  ledgr_test_claim("LCL-1007", block = "LTB-1007", rule = "contract-execution-fold-carrier", kind = "negative")
  ns <- carrier_ns
  d1 <- as.POSIXct("2020-01-02 21:00:00", tz = "UTC")
  disposition <- function(x, event_seq) {
    ns$ledgr_accounting_rows(event_id = paste0("e", event_seq), run_id = "r", ts_utc = d1 + 86400 * x$day,
      event_type = "DISPOSITION", instrument_id = x$id, side = NA_character_, qty = x$quantity, price = x$mark, fee = 0,
      event_seq = event_seq, cash_delta = x$before * x$mark, position_delta = -x$before, source = "corporate_action_disposition",
      source_fact_id = paste0("f-", x$id), disposition_policy_id = "p", disposition_choice = "last_mark",
      disposition_basis = "evidence", mark_source = "current_close", mark_source_ts_utc = as.POSIXct("2020-01-03 21:00:00", tz = "UTC"),
      mark_age = 0L, affected_marked_exposure = abs(x$before * x$mark), position_before = x$before, realized_model_pnl = x$pnl)
  }
  # Buys AAA 2 at 10 and BBB 3 at 20, then the given dispositions.
  replay <- function(...) {
    fills <- ledgr_test_complete_fill_rows(data.frame(event_id = c("e1", "e2"), run_id = "r", ts_utc = d1, event_type = "FILL",
      instrument_id = c("AAA", "BBB"), side = "BUY", qty = c(2, 3), price = c(10, 20), fee = 0, event_seq = 1:2,
      stringsAsFactors = FALSE))
    ev <- do.call(rbind, c(list(fills), Map(disposition, list(...), seq_along(list(...)) + 2L)))
    ns$ledgr_replay_accounting_events(ns$ledgr_prepare_accounting_events(ev, c("AAA", "BBB")))
  }
  # AAA's realization witness is wrong (999 for 4); BBB's quantity 2.5 is not its position 2.
  witness_a <- list(id = "AAA", before = 2, quantity = 2, mark = 12, pnl = 999, day = 1)
  malformed_b <- list(id = "BBB", before = 2, quantity = 2.5, mark = 25, pnl = 10, day = 1)
  witness <- "^DISPOSITION realized model PnL does not match canonical FIFO realization[.]$"
  malformed <- "^DISPOSITION lot metadata is malformed[.]$"
  testthat::expect_error(replay(witness_a, malformed_b), witness, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(witness_a, utils::modifyList(malformed_b, list(day = 2))), witness, class = "ledgr_invalid_ledger_meta")
  testthat::expect_error(replay(malformed_b, witness_a), malformed, class = "ledgr_invalid_ledger_meta")
})

# Three availability runs under the probe: review.
# ledgr-test-profile: review
testthat::test_that("the strategy context carries no next-bar value and the planner takes the next open without the context", {
  ledgr_test_claim("LCL-1008", block = "LTB-1008", rule = "contract-execution-decision-and-fill-contexts", kind = "negative",
                   faults = c("live_positions", "targets_wrong_refusal"))
  ns <- carrier_ns
  # The witness's next bar of each pulse, read from the fixture's own planes in run-axis order.
  f <- availability_frozen_fold_fixture()
  bar_ts <- sort(unique(f$bars$ts_utc))
  bar_ids <- sort(unique(f$bars$instrument_id))
  planes <- lapply(stats::setNames(nm = c("open", "high", "low", "close")), function(field) {
    m <- matrix(NA_real_, length(bar_ids), length(bar_ts), dimnames = list(bar_ids, NULL))
    m[cbind(match(f$bars$instrument_id, bar_ids), match(f$bars$ts_utc, bar_ts))] <- as.numeric(f$bars[[field]])
    m
  })
  next_col <- function(ts) match(as.numeric(as.POSIXct(ts, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")), as.numeric(bar_ts)) + 1L
  next_bar <- function(ts, universe) {
    j <- next_col(ts)
    if (is.na(j) || j > length(bar_ts)) return(list(has_next = FALSE))
    c(list(has_next = TRUE), lapply(planes, function(p) unname(p[universe, j])))
  }
  # A leak: an execution-only name, the next bar itself, or one of its price columns under any name.
  leaks <- function(x, execution, depth = 0L) {
    if (!is.list(x) || depth > 4L) return(character())
    carried <- if (is.null(execution)) list() else c(list(execution), if (isTRUE(execution$has_next)) execution[c("open", "high", "low", "close")])
    same <- vapply(x, function(v) any(vapply(carried, identical, NA, v)), NA)
    unname(c(intersect(names(x), c("execution", "exec_ts", "has_next", "next_bar", "next_bars")),
             if (any(same)) "execution packet value", unlist(lapply(x, leaks, execution = execution, depth = depth + 1L))))
  }
  # A delivered context's frozen fields and its pulse lookup's values.
  projection <- function(ctx) {
    frozen <- function(x) is.null(ledgr_test_probe_problem(x))
    lookup <- unclass(ctx)$.pulse_lookup
    c(Filter(frozen, unclass(ctx)), list(lookup = Filter(frozen, mget(ls(lookup, all.names = TRUE), envir = lookup))))
  }
  build <- ns$ledgr_pulse_context_build
  plan <- ns$ledgr_plan_pulse
  leak_run <- function(leak) {
    state <- new.env()
    state$inside <- FALSE
    state$hits <- character()
    state$builds <- integer()
    state$planned <- list()
    rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(enter = function(ev) {
      state$inside <- TRUE
      state$n <- 0L
    }, exit = function(ev, value) {
      state$inside <- FALSE
      if (!isTRUE(value$skip)) state$builds <- c(state$builds, state$n)
      value
    })))
    testthat::local_mocked_bindings(
      ledgr_pulse_context_build = function(...) {
        ctx <- build(...)
        if (!state$inside) return(ctx)
        state$n <- state$n + 1L
        state$ts <- ctx$ts_utc
        nb <- next_bar(ctx$ts_utc, ctx$universe)
        # Controls: the next bar put into the context as the packet or as one unlabelled price column.
        if (leak != "none" && isTRUE(nb$has_next)) {
          x <- unclass(ctx)
          if (leak == "packet") x$execution <- nb
          if (leak == "column") x$extra <- nb$open
          ctx <- structure(x, class = class(ctx))
        }
        state$hits <- c(state$hits, leaks(projection(ctx), nb))
        ctx
      },
      ledgr_plan_pulse = function(...) {
        args <- list(...)
        state$planned[[length(state$planned) + 1L]] <- list(next_open = unname(as.numeric(args$next_open)), exec_ts = args$exec_ts,
          ids = args$instrument_ids, col = next_col(state$ts),
          observation = intersect(names(args), c("observation", "ctx", "history", "data")),
          context = any(vapply(args, inherits, NA, "ledgr_pulse_context")))
        plan(...)
      }, .package = "ledgr")
    carrier_witness_run()
    ledgr_test_probe_check(rec, fired = "p2_decide")
    state
  }
  clean <- leak_run("none")
  # One context build per decided pulse, carrying no next-bar value.
  testthat::expect_gt(length(clean$builds), 0L)
  testthat::expect_true(all(clean$builds == 1L))
  testthat::expect_identical(clean$hits, character())
  # The planner gets no observation or context, and its next open is the planes' next bar.
  testthat::expect_gt(length(clean$planned), 0L)
  for (p in clean$planned) testthat::expect_identical(list(p$observation, p$context), list(character(), FALSE))
  with_next <- Filter(function(p) !is.na(p$exec_ts) && !all(is.na(p$next_open)), clean$planned)
  testthat::expect_gt(length(with_next), 0L)
  for (p in with_next) {
    testthat::expect_true(is.finite(p$exec_ts))
    testthat::expect_identical(unname(planes$open[p$ids, p$col]), p$next_open)
  }
  testthat::expect_true(all(c("execution", "execution packet value") %in% leak_run("packet")$hits))
  testthat::expect_identical(unique(leak_run("column")$hits), "execution packet value")
  testthat::expect_identical(leaks(list(history_bars = list(next_bar = 1)), NULL), "next_bar")
})

# Two durable runs with their own snapshots: review.
# ledgr-test-profile: review
testthat::test_that("a strategy return missing an instrument refuses on both producers instead of being zero-filled", {
  ledgr_test_claim("LCL-1009", block = "LTB-1009", rule = "contract-strategy-outputs", kind = "negative",
                   faults = "targets_wrong_refusal")
  drop_first <- function(ctx, params) ctx$hold()[-1L]
  snapshot <- ledgr::ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = ledgr_test_fresh_path("missing"))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
  basket <- ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot, drop_first, cost_model = ledgr::ledgr_cost_zero())
  testthat::expect_error(ledgr::ledgr_run(basket, run_id = "missing-basket"), "missing instruments", class = "ledgr_invalid_strategy_result")
  f <- availability_frozen_fold_fixture()
  snap <- ledgr::ledgr_snapshot_from_df(f$bars, instruments_df = f$instruments, db_path = ledgr_test_fresh_path("missing-avail"),
                                        snapshot_id = "witness", facts = f$facts, price_basis = "split_adjusted")
  withr::defer(ledgr::ledgr_snapshot_close(snap))
  avail <- ledgr::ledgr_experiment(snap, drop_first, universe = ledgr::ledgr_universe_members("U"),
    valuation_policy = ledgr::ledgr_valuation_stale(max_sessions = 2L, exhausted = "refuse"),
    cost_model = ledgr::ledgr_cost_zero(), opening = ledgr::ledgr_opening(cash = 1e6))
  testthat::expect_error(ledgr::ledgr_run(avail, run_id = "missing-avail"), "missing instruments", class = "ledgr_invalid_strategy_result")
  # A missing post-risk quantity is refused, not replaced by zero (the fold runs this check in debug only).
  testthat::expect_error(carrier_ns$ledgr_validate_post_risk_quantities(c(A = 1, B = NA), 2L), class = "ledgr_invalid_post_risk_targets")
})

testthat::test_that("the planner maps a shuffled decision axis to run positions, rejects missing bars early and keeps the execution view's reasons", {
  ledgr_test_claim("LCL-1010", block = "LTB-1010", rule = "contract-execution-fold-carrier", kind = "reference",
                   faults = c("afford_generators_last", "cost_columns_short", "reason_levels_swapped"))
  ns <- carrier_ns
  # Fills D then A in decision order; early rejection C, then the restricted B;
  # A carries membership_changed_before_execution (info code 4).
  p <- carrier_mixed_plan()
  testthat::expect_identical(list(p$fill$k, p$fill$pos, p$fill$info_code), list(1:2, c(4L, 1L), 4L))
  testthat::expect_identical(list(p$rejection$k, p$rejection$emit), list(3:4, 1:2))
  testthat::expect_identical(ns$.ledgr_plan_reason_levels[p$rejection$primary], c("execution_bar_missing", "trading_halted"))
  testthat::expect_identical(p$economic_event_kinds, 1L)
  # A final-pulse plan rejects every row without an opportunity.
  final <- ns$ledgr_plan_pulse(context_pos = c(4L, 1L, 3L, 2L), target_qty = c(0, 2, 1, 1), position = c(5, 0, 0, 0),
    actionable_k = 1:4, member = rep(TRUE, 4L), exec_ts = NA_real_, next_open = rep(NA_real_, 4L), execution_view = NULL,
    epoch_valid = TRUE, cost_resolver = ledgr_test_cost_resolver(), cash = 0, instrument_ids = c("A", "B", "C", "D"))
  testthat::expect_identical(final$rejection$primary, rep(1L, 4L))
  # The plan's expected final cash is finite, NA or +Inf; NaN and -Inf refuse.
  for (v in list(NA_real_, Inf, -1, 0, 1, NaN, -Inf)) {
    p$expected_final_cash <- v
    refused <- inherits(tryCatch(ns$ledgr_carrier_new(p, "plan", 4L, list(context_pos = c(4L, 1L, 3L, 2L), actionable_k = 1:4)),
                                 error = identity), "ledgr_invalid_pulse_plan")
    testthat::expect_identical(refused, is.nan(v) || identical(v, -Inf), info = format(v))
  }
  # The execution view adapter refuses a token outside the dictionary and keeps a repeated token's first occurrence.
  provider <- function(reasons) {
    list(execution_view = function(cutoff, ids) {
    list(member = stats::setNames(TRUE, ids), restricted = stats::setNames(TRUE, ids), reasons = stats::setNames(reasons, ids))
  })
  }
  testthat::expect_error(ns$ledgr_carrier_execution_view(provider("trading_halted|valuation_frozen"), 1704292200, "A"),
                         class = "ledgr_invalid_pulse_plan")
  testthat::expect_identical(ns$ledgr_carrier_execution_view(provider("lifetime_inactive|trading_halted|lifetime_inactive"),
                                                             1704292200, "A")$reason_code, c(9L, 5L))
})

testthat::test_that("the planner refuses invalid inputs with the canonical class and message, the earliest row first", {
  ledgr_test_claim("LCL-1011", block = "LTB-1011", rule = "contract-execution-fold-core", kind = "negative",
                   faults = c("cost_columns_short", "reason_levels_swapped", "risk_short_check_skipped"))
  ns <- carrier_ns
  t1 <- 1704292200
  big <- 1e308
  base <- list(
    delta = c("ledgr_invalid_fill_input", "`desired_qty_delta` must be a finite numeric scalar."),
    epoch = c("LEDGR_SUBSECOND_TIMESTAMP", "`next_bar$ts_utc` must use whole-second UTC timestamps; sub-second timestamps are out of scope."),
    short_a = c("ledgr_short_exposure_unsupported", "Availability-aware execution cannot open or enlarge short exposure: A."),
    short_b = c("ledgr_short_exposure_unsupported", "Availability-aware execution cannot open or enlarge short exposure: B."))
  plan <- function(position, target, open = c(10, 10), sub = FALSE, cost = ledgr_test_cost_resolver()) {
    ts <- t1 + if (sub) 0.25 else 0
    ns$ledgr_plan_pulse(1:2, target, position, 1:2, c(TRUE, TRUE), ts, open, list(member = c(TRUE, TRUE),
      restricted = c(FALSE, FALSE), reason_offset = c(0L, 0L), reason_count = c(0L, 0L), reason_code = integer()),
      ns$ledgr_plan_epoch_valid(ts), cost, 1000, c("A", "B"))
  }
  # The condition and the number of warnings raised on the way.
  refusal <- function(expr) {
    warnings <- 0L
    e <- withCallingHandlers(tryCatch({
      force(expr)
      NULL
    }, error = identity), warning = function(w) {
      warnings <<- warnings + 1L
      invokeRestart("muffleWarning")
    })
    if (is.null(e)) c("none", "", warnings) else c(class(e)[[1L]], conditionMessage(e), warnings)
  }
  cases <- list(
    short1_delta2 = list(function() plan(c(0, -big), c(-1, big)), base$short_a),
    delta1_short2 = list(function() plan(c(-big, 0), c(big, -1)), base$delta),
    nobar1_delta1_short2 = list(function() plan(c(-big, 0), c(big, -1), open = c(NA, 10)), base$short_b),
    nobar1_delta2_sub = list(function() plan(c(0, -big), c(1, big), open = c(NA, 10), sub = TRUE), base$delta),
    ok1_sub = list(function() plan(c(0, 0), c(1, 1), sub = TRUE), base$epoch),
    short1_sub = list(function() plan(c(0, 0), c(-1, 1), sub = TRUE), base$epoch))
  for (name in names(cases)) testthat::expect_identical(refusal(cases[[name]][[1L]]()), c(cases[[name]][[2L]], "0"), info = name)
  # Without an execution bar the epoch is never needed: two rejections.
  testthat::expect_length(plan(c(0, 0), c(1, 1), open = c(NA, NA), sub = TRUE)$rejection$k, 2L)
  # Fee overflow is an affordability rejection.
  overflow <- ns$ledgr_cost_resolver_from_model(ledgr::ledgr_cost_chain(ledgr::ledgr_cost_fixed_fee(1e308),
                                                                        ledgr::ledgr_cost_notional_bps_fee(1e308)))
  testthat::expect_identical(ns$.ledgr_plan_reason_levels[plan(c(0, 0), c(2, 1), cost = overflow)$rejection$primary],
                             rep("insufficient_cash", 2L))
  # The one-row next-open inputs: a non-finite quantity or open and a negative spread refuse at their boundary.
  bar <- list(instrument_id = "AAA", ts_utc = "2020-01-02T00:00:00Z", open = 100)
  testthat::expect_error(ledgr_test_next_open_fill(desired_qty_delta = Inf, next_bar = bar), "desired_qty_delta", fixed = TRUE)
  testthat::expect_error(ledgr_test_next_open_fill(desired_qty_delta = 1, next_bar = utils::modifyList(bar, list(open = NaN))),
                         "next_bar$open", fixed = TRUE)
  testthat::expect_error(ledgr_test_next_open_fill(desired_qty_delta = 1, next_bar = bar, spread_bps = -1), class = "ledgr_invalid_cost_model")
  # An absent prepared open is a typed execution_bar_missing rejection, never a non-finite fill.
  missing_open <- ns$ledgr_plan_pulse(context_pos = 1L, target_qty = 1, position = 0, actionable_k = 1L, member = TRUE,
    exec_ts = 1577923200, next_open = NaN, execution_view = list(member = TRUE, restricted = FALSE, reason_offset = 0L,
    reason_count = 0L, reason_code = integer()), epoch_valid = TRUE, cost_resolver = ledgr_test_cost_resolver(), cash = 1e300,
    instrument_ids = "I1")
  testthat::expect_identical(ns$.ledgr_plan_reason_levels[missing_open$rejection$primary], "execution_bar_missing")
})

# The fixture's durable run and memory sweep under a capture of every payload and leg: review.
# ledgr-test-profile: review
testthat::test_that("published fill blocks and legs are typed, hand each committed fill once in order and refuse malformed controls", {
  ledgr_test_claim("LCL-1012", block = "LTB-1012", rule = "contract-execution-fold-carrier", kind = "negative",
                   faults = c("batch_fault", "cost_columns_short", "fault_before_append", "simple_admits_over",
                              "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  ns <- carrier_ns
  seen <- new.env()
  seen$blocks <- list()
  seen$calls <- list()
  seen$legs <- list()
  payload <- ns$ledgr_fill_event_payload
  leg <- ns$ledgr_fill_leg_block
  capture <- function() {
    testthat::local_mocked_bindings(
      ledgr_fill_event_payload = function(run_id, fill, i, instrument_id, event_seq) {
        out <- payload(run_id, fill, i, instrument_id, event_seq)
        seen$blocks[[length(seen$blocks) + 1L]] <- out
        seen$calls[[length(seen$calls) + 1L]] <- list(run_id = run_id, fill = fill, i = i, instrument_id = instrument_id,
                                                      event_seq = event_seq, pulse = fill$pulse[i])
        out
      },
      ledgr_fill_leg_block = function(...) {
        out <- leg(...)
        seen$legs[[length(seen$legs) + 1L]] <- out
        out
      }, .package = "ledgr")
    fx <- carrier_plan_fixture(FALSE)
    suppressWarnings({
      close(ledgr::ledgr_run(fx$exp(), params = fx$params, run_id = "published-run", seed = 1L))
      ledgr::ledgr_sweep(fx$exp(), ledgr::ledgr_grid_named(c = list(strategy = fx$params)), seed = 1L)
    })
  }
  capture()
  ok <- function(x, group) is.null(ns$ledgr_carrier_problem(x, group, NA_integer_))
  refuses <- function(x, group) inherits(tryCatch(ns$ledgr_carrier_new(x, group, NA_integer_), error = identity), "ledgr_internal_error")
  wrote <- vapply(seen$blocks, function(b) identical(b$status, "WROTE"), NA)
  blocks <- seen$blocks[wrote]
  calls <- seen$calls[wrote]
  testthat::expect_gt(length(blocks), 0L)
  testthat::expect_true(all(vapply(blocks, ok, NA, group = "publication")))
  testthat::expect_true(all(vapply(seen$legs, ok, NA, group = "leg")))
  # Per fold (the run and the sweep candidate): each committed fill row once, in
  # order, with consecutive sequences; each pulse's fills one consecutive range.
  folds <- split(seq_along(calls), vapply(calls, `[[`, "", "run_id"))
  testthat::expect_length(folds, 2L)
  for (f in folds) {
    rows <- unlist(lapply(calls[f], `[[`, "i"))
    seqs <- unlist(lapply(blocks[f], `[[`, "event_seq"))
    pulses <- unlist(lapply(calls[f], `[[`, "pulse"))
    testthat::expect_identical(rows, seq_along(rows))
    testthat::expect_identical(seqs, seqs[[1L]] + seq_along(seqs) - 1L)
    testthat::expect_false(is.unsorted(pulses))
    for (p in unique(pulses)) testthat::expect_identical(diff(seqs[pulses == p]), rep(1L, sum(pulses == p) - 1L))
  }
  # Pulse one's two buys, gathered from the first fold's batches (any
  # publication bound), through the production payload builder.
  f1 <- Filter(function(cl) identical(cl$run_id, calls[[1L]]$run_id), calls)
  i <- unlist(lapply(f1, `[[`, "i"))
  pulse <- unlist(lapply(f1, `[[`, "pulse"))
  one <- pulse == pulse[[1L]]
  b <- ns$ledgr_fill_event_payload(f1[[1L]]$run_id, f1[[1L]]$fill, i[one], unlist(lapply(f1, `[[`, "instrument_id"))[one],
                                   f1[[1L]]$event_seq)
  testthat::expect_true(ok(b, "publication"))
  testthat::expect_identical(b$side, c("BUY", "BUY"))
  testthat::expect_false(anyNA(c(b$cash_delta, b$position_delta)))
  testthat::expect_true(all(is.na(b$source)))
  # A two-leg reversal from a direct typed lot operation: sell 2 against a long 1.
  b1 <- utils::modifyList(lapply(b, function(x) x[1L]), list(side = "SELL", qty = 2))
  long <- ns$ledgr_lot_fill(ns$ledgr_lot_book(1L), 1L, 1L, 1, b1$price, 0)$book
  l <- ns$ledgr_fill_leg_block(b1, ns$ledgr_lot_fill(long, 1L, -1L, 2, b1$price, b1$fee)$applied)
  testthat::expect_identical(l$action, c("CLOSE", "OPEN"))
  # Typed empty groups pass; storage type, a shortened column, a bound and an untyped empty column refuse.
  empty <- utils::modifyList(lapply(b, function(v) v[0L]), list(status = "NO_OP", next_event_seq = 4L))
  empty_leg <- lapply(l, function(v) v[0L])
  testthat::expect_true(ok(empty, "publication"))
  testthat::expect_true(ok(empty_leg, "leg"))
  set <- function(x, field, value) {
    x[[field]] <- value
    x
  }
  publication <- list(set(b, "event_seq", as.numeric(b$event_seq)), set(b, "qty", b$qty[-1L]), set(b, "fee", c(-1, b$fee[-1L])),
    set(empty, "event_id", list()),
    # An NA instrument on a FILL, a gap and a duplicate in the sequence, forbidden evidence, bad tokens.
    set(b, "instrument_id", c(NA, b$instrument_id[-1L])), set(b, "event_seq", b$event_seq + c(0L, 1L)),
    set(b, "event_seq", rep(b$event_seq[[1L]], 2L)), set(b, "source", c("unexpected", b$source[-1L])),
    set(b, "source", b$source[1L]), set(b, "side", c("HOLD", "BUY")), set(b, "status", "NO_OP"))
  legs <- list(set(l, "qty", as.integer(ceiling(l$qty))), set(l, "price", l$price[-1L]), set(l, "qty", c(0, l$qty[-1L])),
    set(empty_leg, "fee", list()),
    # OPEN before CLOSE, an OPEN leg with P&L, a bad action.
    lapply(l, rev), set(l, "realized_pnl", l$realized_pnl + c(0, 1)), set(l, "action", c("CLOSE", "HOLD")))
  for (k in seq_along(publication)) testthat::expect_true(refuses(publication[[k]], "publication"), info = k)
  for (k in seq_along(legs)) testthat::expect_true(refuses(legs[[k]], "leg"), info = k)
  # The empty publication block: a numeric sequence normalised; sequence 0 is a problem
  # (and, with debug on, the payload's argument refusal).
  e3 <- ns$ledgr_fill_event_payload("review", NULL, integer(), character(), 3)
  testthat::expect_identical(list(e3$status, e3$next_event_seq), list("NO_OP", 3L))
  testthat::expect_null(ns$ledgr_carrier_problem(e3, "publication", NA_integer_))
  testthat::expect_false(is.null(ns$ledgr_carrier_problem(utils::modifyList(e3, list(next_event_seq = 0L)), "publication", NA_integer_)))
  if (ns$.ledgr_debug) {
    testthat::expect_error(ns$ledgr_fill_event_payload("review", NULL, integer(), character(), 0L),
                           "`event_seq` must be an integer >= 1.", fixed = TRUE, class = "ledgr_invalid_args")
  }
})

# Public runs and sweeps of one instrument S on four daily pulses at zero
# cost (declared sessions when `avail`): "none" or the run's condition, and
# the sweep's status and final equity or its condition.
carrier_public_ovf <- function(avail, price, opening, targets, compiled = FALSE) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  bars <- data.frame(ts_utc = pulses, instrument_id = "S", open = price, high = price, low = price, close = price, volume = 1000)
  db <- ledgr_test_fresh_path("ovf")
  snap <- if (avail) {
    sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
    ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "S"), facts = ledgr::ledgr_facts(sessions),
                                  price_basis = "split_adjusted", db_path = db)
  } else {
    ledgr::ledgr_snapshot_from_df(bars, db_path = db)
  }
  on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE, after = FALSE)
  exp <- ledgr::ledgr_experiment(snap, function(ctx, params) {
    t <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) t[names(params$t)] <- unlist(params$t)
    t
  }, cost_model = ledgr::ledgr_cost_zero(), opening = opening)
  run <- if (!compiled) carrier_refusal(close(suppressWarnings(ledgr::ledgr_run(exp, params = list(t = targets), run_id = "ovf", seed = 1L))))
  s <- suppressWarnings(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(c = list(strategy = list(t = targets))), seed = 1L,
                                           compiled_accounting_model = if (compiled) "spot_fifo" else NULL))
  list(run = run, sweep = if (identical(s$status[[1L]], "DONE")) c("DONE", s$final_equity[[1L]]) else c(s$error_class[[1L]], s$error_msg[[1L]]))
}

# Two one-candidate sweeps for the compiled path: review.
# ledgr-test-profile: review
testthat::test_that("a fill whose lot accounting overflows refuses as invalid fill input, at the earliest failing row on every path", {
  ledgr_test_claim("LCL-1013", block = "LTB-1013", rule = "contract-execution-fills-and-lots", kind = "negative",
                   faults = c("control_simple_unrelated_error", "last_row_refusal", "simple_close_sign"))
  ns <- carrier_ns
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  applied <- c("ledgr_lot_state_invariant", "Invalid applied lot rows.")
  through <- c("ledgr_lot_state_invariant", "Lot accounting cannot open through an unconsumed opposing lot.")
  # A two-instrument book whose first instrument holds the given lots; its cached basis may differ from them.
  lots <- function(qty, price, basis = sum(qty * price), realized = 0) {
    n <- length(qty)
    utils::modifyList(ns$ledgr_lot_book(2L), list(capacity = c(n, 0L), offset = c(0L, n), tail = c(n, 0L), lot_qty = qty,
      lot_price = price, net_by_inst = c(sum(qty), 0), cost_basis_by_inst = c(basis, 0), total_cost_basis = basis,
      realized_pnl = realized))
  }
  # The kernel's rows and book with the refusal taken away: the book reported
  # corrupt, the non-finite applied-row refusal and the debug checks passed.
  unchecked <- function(b, ...) {
    testthat::with_mocked_bindings(ledgr_lot_book_problem = function(...) "reported corrupt",
    ledgr_state_invariant = function(message) invisible(NULL), ledgr_lot_applied = function(input, ...) list(...),
    ledgr_lot_book_validate = function(book, ...) invisible(book), ns$ledgr_lot_fill(b, ...), .package = "ledgr")
  }
  # One control per overflowing field: it refuses, and unchecked the field is non-finite from finite inputs.
  fields <- list(
    opened_basis = list(ns$ledgr_lot_book(2L), 1L, 1L, 1e308, 10, 0, function(o) o$book$cost_basis_by_inst[[1L]]),
    realized_close = list(lots(-1e308, 1), 1L, 1L, 1e308, 10, 0, function(o) o$applied$realized_close),
    closing_basis = list(lots(c(-1e300, -1e300), c(1e8, 1e8), basis = -1.7e308), 1L, 1L, 2e300, 1e8, 0,
                         function(o) o$book$cost_basis_by_inst[[1L]]),
    position = list(lots(1e308, 1e-10), 1L, 1L, 1e308, 1e-10, 0, function(o) o$applied$position_after),
    realized_after_fee = list(lots(-1e308, 1), 1L, 1L, 1e308, 2, 1e308, function(o) o$applied$realized_delta),
    realized_total = list(lots(-1, 1, realized = -1.7e308), 1L, 1L, 1, 5e307, 0, function(o) o$applied$event_realized),
    basis_total = list(ns$ledgr_lot_book(2L), 1:2, c(1L, 1L), c(1e307, 1e307), c(10, 10), 0,
                       function(o) o$applied$event_cost_basis[[2L]]))
  for (name in names(fields)) {
    a <- fields[[name]]
    testthat::expect_null(ns$ledgr_lot_book_problem(a[[1L]], reduction = FALSE), info = name)
    testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(a[[1L]], a[[2L]], a[[3L]], a[[4L]], a[[5L]], a[[6L]])), input, info = name)
    testthat::expect_false(is.finite(a[[7L]](unchecked(a[[1L]], a[[2L]], a[[3L]], a[[4L]], a[[5L]], a[[6L]]))), info = name)
  }
  # Only the named field fails in the row-level controls.
  testthat::expect_true(is.finite(unchecked(lots(-1e308, 1), 1L, 1L, 1e308, 2, 1e308)$applied$realized_close))
  testthat::expect_true(is.finite(unchecked(lots(-1, 1, realized = -1.7e308), 1L, 1L, 1, 5e307)$applied$realized_delta))
  testthat::expect_true(all(is.finite(unchecked(ns$ledgr_lot_book(2L), 1:2, c(1L, 1L), c(1e307, 1e307), c(10, 10))$book$cost_basis_by_inst)))
  # A corrupt book (a live lot without a price; an infinite total; a valid book reported corrupt) keeps the applied-row invariant.
  corrupt <- lots(-1, NA_real_, basis = -1)
  testthat::expect_false(is.null(ns$ledgr_lot_book_problem(corrupt, reduction = FALSE)))
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(corrupt, 1L, 1L, 1, 10)), applied)
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(utils::modifyList(ns$ledgr_lot_book(2L), list(total_cost_basis = Inf)),
                                                               1L, 1L, 1, 10)), applied)
  testthat::with_mocked_bindings(ledgr_lot_book_problem = function(...) "reported corrupt",
    testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(ns$ledgr_lot_book(2L), 1L, 1L, 1e308, 10)), applied), .package = "ledgr")
  # Precedence: a zero live lot refuses as an opening through an opposing lot;
  # within a row a closing overflow comes first, an opened-basis overflow
  # after it; across rows the earliest failing row refuses.
  zero <- lots(0, 1, basis = 0)
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(zero, 1L, 1L, 1e308, 10)), through)
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(lots(c(-1e308, 0), c(1, 1), basis = -1e308), 1L, 1L, 1.5e308, 10)), input)
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(zero, 1:2, c(1L, 1L), c(1, 1e308), c(10, 10))), through)
  testthat::expect_identical(carrier_refusal(ns$ledgr_lot_fill(zero, 2:1, c(1L, 1L), c(1e308, 1), c(10, 10))), input)
  # P4's candidate path: the batch through the kernel, then the bisection to its first failing row.
  first_failure <- function(book, f) {
    out <- tryCatch(ns$ledgr_lot_fill(book, f$pos, f$side, f$qty, f$price, f$fee), error = identity)
    if (!inherits(out, "error")) return("none")
    out <- ns$ledgr_lot_first_failure(book, f, out)
    c(out$row, carrier_refusal(stop(out$error)))
  }
  pair <- function(pos, qty, fee = c(0, 0)) list(k = 1:2, pos = pos, side = c(1L, 1L), qty = qty, price = c(10, 10), fee = fee)
  testthat::expect_identical(first_failure(zero, pair(1:2, c(1, 1e308))), c("1", through))
  testthat::expect_identical(first_failure(zero, pair(2:1, c(1e308, 1))), c("1", input))
  testthat::expect_identical(first_failure(zero, pair(c(2L, 1L), c(1, 1e308), c(NaN, 0))), c("1", input))
  testthat::expect_identical(first_failure(zero, pair(c(2L, 1L), c(1, 1), c(0, 0))), c("2", through))
  # Three rows: the batch's first failing row equals one fill operation per row.
  empty3 <- ns$ledgr_lot_book(3L)
  triple <- function(qty, fee) list(k = 1:3, pos = 1:3, side = rep(1L, 3L), qty = qty, price = rep(10, 3L), fee = fee)
  sequential <- function(f) {
    b <- empty3
    for (r in seq_along(f$pos)) {
      out <- tryCatch(ns$ledgr_lot_fill(b, f$pos[r], f$side[r], f$qty[r], f$price[r], f$fee[r]), error = identity)
      if (inherits(out, "error")) return(c(r, class(out)[[1L]], conditionMessage(out)))
      b <- out$book
    }
    "none"
  }
  cases <- list(applied1_input2 = list(triple(c(1e308, 1, 1), c(0, NaN, 0)), c(1, input)),
    input2_applied3 = list(triple(c(1, 1, 1e308), c(0, NaN, 0)), c(2, input)),
    applied2_input3 = list(triple(c(1, 1e308, 1), c(0, 0, Inf)), c(2, input)),
    input3 = list(triple(c(1, 1, 1), c(0, 0, NaN)), c(3, input)), none = list(triple(c(1, 2, 3), c(0, 0.5, 1)), "none"))
  for (name in names(cases)) {
    f <- cases[[name]][[1L]]
    testthat::expect_identical(first_failure(empty3, f), as.character(cases[[name]][[2L]]), info = name)
    testthat::expect_identical(first_failure(empty3, f), sequential(f), info = name)
  }
  # Control: the batch operation alone reports a later row's input refusal.
  testthat::expect_false(identical(carrier_refusal(ns$ledgr_lot_fill(empty3, 1:3, rep(1L, 3L), c(1e308, 1, 1), rep(10, 3L), c(0, NaN, 0))),
                                   applied))
  # The compiled spot_fifo path: a sweep completes; its R wrapper refuses an
  # overflowing row first, keeps a native refusal of an earlier row, and keeps
  # an earlier canonical transition refusal.
  testthat::expect_identical(carrier_public_ovf(FALSE, 10, ledgr::ledgr_opening(cash = 1000), list(S = 5), compiled = TRUE)$sweep,
                             c("DONE", "1000"))
  state <- list(cash = 1000, positions = c(0, 0), lot_state = ns$ledgr_lot_book(2L))
  fills <- function(qty, fee) {
    list(k = 1:2, pos = 1:2, side = c(1L, 1L), qty = qty, price = c(10, 10), fee = fee,
                                   exec_ts = c(86400, 86400), cash_delta = -(qty * 10 + fee), position_delta = qty)
  }
  wrapped <- function(f) {
    out <- carrier_refusal(ns$ledgr_run_compiled_spot_fifo_batch("w", f, state, c("A", "B"), 1L))
    out[[length(out)]]
  }
  testthat::expect_identical(wrapped(fills(c(1e308, 1), c(0, Inf))), input[[2L]])
  canonical <- fills(c(1e308, 1), c(0, Inf))
  refused <- tryCatch(ns$ledgr_lot_fill(state$lot_state, canonical$pos, canonical$side, canonical$qty, canonical$price, canonical$fee),
                      error = identity)
  testthat::expect_s3_class(refused, "error")
  testthat::expect_identical(ns$ledgr_lot_first_failure(state$lot_state, canonical, refused)$row, 1L)
  testthat::expect_identical(wrapped(fills(c(1, 1e308), c(Inf, 0))), "`fill_fee` must be finite >= 0.")
  testthat::expect_identical(wrapped(fills(c(1, 1e308), c(0, 0))), input[[2L]])
  testthat::expect_identical(wrapped(fills(c(1, 2), c(0, 0))), "none")
  state$lot_state <- utils::modifyList(ns$ledgr_lot_book(2L), list(capacity = c(1L, 0L), offset = c(0L, 1L), tail = c(1L, 0L),
                                                                    lot_qty = 0, lot_price = 1))
  testthat::expect_null(ns$ledgr_lot_book_problem(state$lot_state, reduction = FALSE))
  testthat::expect_error(ns$ledgr_run_compiled_spot_fifo_batch("w", fills(c(1, 1e308), c(0, 0)), state, c("A", "B"), 1L),
                         "Lot accounting cannot open through an unconsumed opposing lot.", fixed = TRUE, class = "ledgr_lot_state_invariant")
})

# Five small snapshots, each with a run and a sweep: review.
# ledgr-test-profile: review
testthat::test_that("a non-finite valuation of a finite holding refuses at the reconciliation, and an overflowing sale at the fill", {
  ledgr_test_claim("LCL-1014", block = "LTB-1014", rule = "contract-execution-accounting-events", kind = "negative",
                   faults = c("ovf_check_too_early", "ovf_delta_check_omitted"))
  non_finite <- c("ledgr_config_non_finite", "canonical_json() does not allow non-finite numeric values in config (Inf/-Inf/NaN).")
  invalid_effect <- c("ledgr_invalid_accounting_event",
                      "Accounting event metadata must provide finite cash_delta and position_delta values.")
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  long <- ledgr::ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = 1))
  # Holding 1e308 marked at 10 or 1.9 values to Inf: run and sweep refuse at P5's reconciliation detail.
  testthat::expect_identical(carrier_public_ovf(TRUE, 10, long, list()), list(run = non_finite, sweep = non_finite))
  testthat::expect_identical(carrier_public_ovf(TRUE, 1.9, long, list()), list(run = non_finite, sweep = non_finite))
  # Selling it at 1.9: infinite proceeds with finite lot accounting refuse at the fill's effect.
  testthat::expect_identical(carrier_public_ovf(TRUE, 1.9, long, list(S = 0)), list(run = invalid_effect, sweep = invalid_effect))
  # Selling it at 10: the realized P&L (10 - 1) * 1e308 overflows the fill.
  testthat::expect_identical(carrier_public_ovf(TRUE, 10, long, list(S = 0)), list(run = input, sweep = input))
  # A fixed basket follows the same valuation rule.
  testthat::expect_identical(carrier_public_ovf(FALSE, 1.9, long, list()), list(run = non_finite, sweep = non_finite))
})

# The plan fixture (availability or fixed basket; durable run and memory
# sweep) observed at the fold's boundaries: every stage's `processed` and
# `n_eq` at enter and exit and its stop flag, P1's equity record, the
# terminal transfer, and the diagnostic writer's explicit blocks (sequences
# and outcomes; with `dup_stopped` each stopped row counted twice), implicit
# blocks and logical coverage. `stop_at` raises the planner's expected cash
# at that pulse (a P3 affordability stop); `replace` are probe edits;
# `fixture` replaces the plan fixture by another run.
carrier_stages <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit")
carrier_stage_capture <- function(avail, paths = c("run", "sweep"), stop_at = NA_integer_, replace = list(), dup_stopped = FALSE,
                                  fixture = NULL) {
  ns <- carrier_ns
  seen <- new.env()
  seen$exits <- list()
  seen$handed <- list()
  seen$implicit <- list()
  seen$coverage <- list()
  seen$p3_i <- NA_integer_
  seen$reached <- 0L
  wrap <- lapply(stats::setNames(nm = carrier_stages), function(s) {
    list(observe = c("processed", "n_eq"), exit = function(ev, value) {
    seen$exits[[length(seen$exits) + 1L]] <- list(scope = ev$scope, entry = ev$entry, invocation = ev$invocation, i = ev$i,
                                                  stop = is.list(value) && isTRUE(value$stop))
    value
  })
  })
  wrap$p1_value$observe <- c("processed", "n_eq", "eq")
  wrap$p3_plan$enter <- function(ev) seen$p3_i <- ev$i
  wrap$loop_publish <- list()
  rec <- ledgr_test_fold_probe(wrap = wrap, replace = replace, result = "equity_facts")
  plan <- ns$ledgr_plan_pulse
  writer <- ns$ledgr_fold_diagnostic_writer
  testthat::local_mocked_bindings(
    ledgr_plan_pulse = function(...) {
      out <- plan(...)
      if (identical(seen$p3_i, stop_at)) {
        out$expected_final_cash <- out$expected_final_cash + 1
        seen$reached <- seen$reached + 1L
      }
      out
    },
    ledgr_fold_diagnostic_writer = function(...) {
      w <- writer(...)
      append_block <- w$append_block
      append_implicit <- w$append_implicit
      record_coverage <- w$record_coverage
      w$append_block <- function(block) {
        handed <- seq_along(block$diagnostic_seq)
        if (dup_stopped) handed <- c(handed, which(block$outcome %in% "stopped"))
        seen$handed[[length(seen$handed) + 1L]] <- list(entry = rec$entries, seq = block$diagnostic_seq[handed],
                                                        outcome = block$outcome[handed])
        append_block(block)
      }
      w$append_implicit <- function(block) {
        seen$implicit[[length(seen$implicit) + 1L]] <- list(entry = rec$entries, decision_seq = block$decision_seq,
                                                            execution_seq = block$execution_seq)
        append_implicit(block)
      }
      w$record_coverage <- function(n) {
        seen$coverage[[length(seen$coverage) + 1L]] <- list(entry = rec$entries, n = as.integer(n), codec = isTRUE(w$can_encode))
        record_coverage(n)
      }
      w
    }, .package = "ledgr")
  out <- list()
  if (is.null(fixture)) {
    fx <- carrier_plan_fixture(avail)
    if ("run" %in% paths) {
      out$run <- tryCatch({
        close(suppressWarnings(ledgr::ledgr_run(fx$exp(), params = fx$params, run_id = "stages-run", seed = 1L)))
        "returned"
      }, error = identity)
    }
    if ("sweep" %in% paths) {
      out$sweep <- tryCatch(suppressWarnings(ledgr::ledgr_sweep(fx$exp(), ledgr::ledgr_grid_named(c = list(strategy = fx$params)),
                                                                seed = 1L)), error = identity)
    }
  } else {
    out$run <- fixture()
  }
  if (!is.na(stop_at)) testthat::expect_gt(seen$reached, 0L)
  ledgr_test_probe_check(rec, fired = c(carrier_stages, "loop_publish", vapply(replace, function(r) r$id, "")))
  c(out, list(rec = rec), as.list(seen))
}
# Each stage invocation's change of processed and n_eq and its stop flag.
carrier_stage_steps <- function(got) {
  ev <- ledgr_test_probe_events(got$rec, carrier_stages, c("enter", "exit"))
  key <- function(e) paste(e$scope, e$entry, e$invocation)
  enters <- Filter(function(e) e$phase == "enter", ev)
  stop_key <- vapply(got$exits, function(x) paste(x$scope, x$entry, x$invocation), "")
  lapply(Filter(function(e) e$phase == "exit", ev), function(x) {
    b <- enters[[match(key(x), vapply(enters, key, ""))]]
    list(scope = x$scope, entry = x$entry, i = x$i, stop = isTRUE(got$exits[[match(key(x), stop_key)]]$stop),
         processed = x$observed$processed - b$observed$processed, n_eq = x$observed$n_eq - b$observed$n_eq)
  })
}

# The staging census: no list-segment staging in the fold, its marks and
# corporate-action records, the writer, the handler and the memory sink (no
# list append, no c(x, list(...)) growth, no staging slot reset to a list),
# beside the accepted growth of loop_expand's parts and ledgr_marks_frozen's groups.
carrier_staging_examined <- c("ledgr_availability_marked_gross", "ledgr_pulse_context_helpers", "ledgr_fold_envelope_plain",
  "ledgr_fold_envelope", paste0("ledgr_marks_", c("run_state", "add_rows", "stop", "needed", "state", "pulse", "group",
    "valuation_stop", "frozen", "decision_fields", "skip_rows", "clean", "part_counts", "part_seq", "risk_stop", "stale_rows")),
  paste0("ledgr_facts_", c("run_state", "accept", "capacity", "fills_accepted", "post", "debug_settled", "context", "rpos", "moved",
    "moves", "positions_at", "align", "dispose", "debug_posted", "rows", "emit", "emit_ca")),
  "ledgr_columnar_diagnostic_writer", "ledgr_output_handler", "ledgr_output_sink_memory")
carrier_staging_allowed <- c(
  "parts[[length(parts) + 1L]] <<- c(list(seq = seq, pulse = pulse), fields)",
  "groups[[length(groups) + 1L]] <- ledgr_marks_group(exited, \"valuation\", \"exited\", \"valuation_freeze_exited\", quantity = q, price = as.numeric(v$mark[exited]), mark_source = src, mark_age = as.integer(v$age[exited]), position_before = q, position_after = q)"
)
carrier_staging_hits <- function(fns) {
  unnamed_list <- function(e) {
    any(vapply(Filter(function(x) carrier_head(x) == "list", carrier_calls(e)), function(x) {
    length(x) > 1L && (is.null(names(x)) || any(!nzchar(names(x)[-1L])))
  }, NA))
  }
  unlist(lapply(names(fns), function(nm) {
    h <- vapply(Filter(function(a) {
      lhs <- a[[2L]]
      rhs <- a[[3L]]
      (is.call(lhs) && carrier_head(lhs) == "[[" && length(lhs) >= 3L && "length" %in% all.names(lhs[[3L]])) ||
        (is.call(rhs) && carrier_head(rhs) %in% c("c", "append") && unnamed_list(rhs)) ||
        (grepl("pending_segments", carrier_txt(lhs), fixed = TRUE) && is.call(rhs) && carrier_head(rhs) == "list")
    }, carrier_assigns(fns[[nm]])), carrier_txt, "")
    h <- setdiff(h, carrier_staging_allowed)
    if (length(h)) paste0(nm, ": ", substr(h, 1L, 80L))
  }))
}
# Per fold, each committed logical row is handed to the writer once: the
# explicit sequences and the implicit decision and execution sequences hold
# no duplicate and lie within the recorded coverage, and a codec sink covers
# every logical row.
carrier_staging_runtime <- function(got) {
  entries <- vapply(got$coverage, `[[`, 0L, "entry")
  unlist(lapply(seq_along(got$coverage), function(k) {
    e <- entries[[k]]
    n <- got$coverage[[k]]$n
    explicit <- unlist(lapply(Filter(function(h) h$entry == e, got$handed), `[[`, "seq"))
    implicit <- unlist(lapply(Filter(function(h) h$entry == e, got$implicit), function(h) {
      c(h$decision_seq, h$execution_seq[!is.na(h$execution_seq)])
    }))
    all <- c(explicit, implicit)
    c(if (anyDuplicated(all)) sprintf("fold %d hands a logical row twice", e),
      if (any(all < 1L | all > n)) sprintf("fold %d hands a row outside its %d logical rows", e, n),
      if (got$coverage[[k]]$codec && !identical(sort(all), seq_len(n))) sprintf("fold %d hands %d of its %d logical rows", e,
                                                                                 length(unique(all)), n))
  }))
}

# Reads the package's sources and runs eight probed runs and sweeps: review.
# ledgr-test-profile: review
testthat::test_that("the fold stages no list segments and hands each committed diagnostic row to the writer once", {
  ledgr_test_claim("LCL-1015", block = "LTB-1015", rule = "contract-execution-event-staging", kind = "negative",
                   faults = "write_in_loop")
  fns <- carrier_sources()
  testthat::expect_true(all(carrier_staging_examined %in% names(fns)))
  testthat::expect_length(carrier_staging_hits(fns[carrier_staging_examined]), 0L)
  testthat::expect_false("ledgr_availability_diagnostic_block" %in% names(fns))
  hit <- function(nm, stmt) length(carrier_staging_hits(stats::setNames(list(carrier_inject(fns[[nm]], stmt)), nm))) > 0L
  testthat::expect_true(hit("ledgr_fold_envelope_plain", "fold_state$pending_segments[[length(fold_state$pending_segments) + 1L]] <- segment"))
  testthat::expect_true(hit("ledgr_fold_envelope_plain", "segments[[length(segments) + 1L]] <<- segment"))
  testthat::expect_true(hit("ledgr_fold_envelope_plain", "fold_state$pending_segments <- list()"))
  testthat::expect_true(hit("ledgr_marks_add_rows", "pending <- c(pending, list(rows))"))
  testthat::expect_true(hit("ledgr_columnar_diagnostic_writer", "pending <- c(pending, list(rows))"))
  # Both producers, durable run and memory sweep.
  for (avail in c(TRUE, FALSE)) {
    got <- carrier_stage_capture(avail, stop_at = if (avail) 3L else NA_integer_)
    testthat::expect_length(got$coverage, 2L)
    testthat::expect_gt(length(got$handed), 0L)
    testthat::expect_length(carrier_staging_runtime(got), 0L)
  }
  # Controls: the terminal transfer handing an explicit piece twice, or
  # dropping the implicit blocks. Under a small publication bound the writer
  # flushes the duplicated rows before coverage is recorded and the store's
  # own uniqueness constraint refuses them (its engine's class), which
  # detects the first control as well.
  explicit <- quote(writer$append_block(lapply(ex$explicit, `[`, r)))
  implicit <- quote(writer$append_implicit(c(list(n = length(r)), lapply(imp[names(imp) != "n"], `[`, r))))
  controls <- list(list(id = "twice", where = "loop_publish", old = explicit, new = list(explicit, explicit)),
                   list(id = "dropped", where = "loop_publish", old = implicit, new = quote(NULL)))
  for (control in controls) {
    got <- carrier_stage_capture(TRUE, paths = "run", stop_at = 3L, replace = list(control))
    refused <- identical(control$id, "twice") && inherits(got$run, "duckdb_error")
    testthat::expect_true(length(carrier_staging_runtime(got)) > 0L || refused, info = control$id)
  }
})

# Six probed runs and sweeps: review.
# ledgr-test-profile: review
testthat::test_that("each stop result is applied once: its stopped rows and processed count are installed once", {
  ledgr_test_claim("LCL-1016", block = "LTB-1016", rule = "contract-execution-fold-core", kind = "invariant",
                   faults = c("terminal_stop_counts_pulse", "valuation_stop_counts_pulse"))
  # An application is a stage exit with a stop; counted is that exit's change
  # of `processed`; stopped rows are rows of outcome "stopped" handed to the writer.
  counter <- function(got) {
    stops <- Filter(function(s) s$stop, carrier_stage_steps(got))
    c(applications = length(stops), stopped_rows = sum(vapply(got$handed, function(h) sum(h$outcome %in% "stopped"), 0L)),
      counted = sum(vapply(stops, `[[`, 0L, "processed")))
  }
  got <- carrier_stage_capture(TRUE, stop_at = 3L)
  testthat::expect_identical(got$run, "returned")
  testthat::expect_identical(got$sweep$status[[1L]], "INCOMPLETE")
  testthat::expect_identical(counter(got), c(applications = 2L, stopped_rows = 2L, counted = 2L))
  # The P3 stops count their pulse; a P1 valuation stop does not.
  testthat::expect_true(all(vapply(Filter(function(s) s$stop, carrier_stage_steps(got)), `[[`, "", "scope") == "p3_plan"))
  stopped <- Filter(function(s) s$stop, carrier_stage_steps(carrier_stage_capture(TRUE, fixture = carrier_witness_run)))
  testthat::expect_identical(list(vapply(stopped, `[[`, "", "scope"), vapply(stopped, `[[`, 0L, "processed")), list("p1_value", 0L))
  # Controls: the P3 stop counted twice; the stopped rows handed twice.
  twice <- list(id = "twice", where = "p3_plan", old = quote(processed <<- processed + 1L), new = quote(processed <<- processed + 2L))
  testthat::expect_identical(counter(carrier_stage_capture(TRUE, stop_at = 3L, replace = list(twice))),
                             c(applications = 2L, stopped_rows = 2L, counted = 4L))
  testthat::expect_identical(counter(carrier_stage_capture(TRUE, stop_at = 3L, dup_stopped = TRUE)),
                             c(applications = 2L, stopped_rows = 4L, counted = 2L))
  # A full run applies none.
  testthat::expect_length(Filter(function(s) s$stop, carrier_stage_steps(carrier_stage_capture(FALSE, paths = "sweep"))), 0L)
})
