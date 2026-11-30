# The typed fold carrier (contracts.md#contract-execution-fold-carrier) and
# the stages, stops and terminal transfer of the fold core
# (contracts.md#contract-execution-fold-core,
# contracts.md#contract-execution-event-staging): opening import, the one lot
# kernel, replay, affordability, the code dictionaries, P1 stops and capture,
# P5 commitment and the publication batches.
#
# Reference: the pin's recorded outcomes (fixtures/fold-carrier/, PROVENANCE.md
# there) compared exactly, as canonical text.
# Invariant: the shared checker on every run compared with the pin (LTB-0713
# on the cached tight-cash run, inline on the others) and the lookahead
# checker on each of them (LTB-0724).
# Negative: the contracted refusals (class and literal message, from
# contracts.md or the pin's recorded condition, fixtures/fold-carrier/refusals.csv),
# and ownership and order witnesses seen through the fold probe
# (helper-fold-probe.R).
#
# Not tested here: the carrier groups' debug-only validators (internal
# hand-offs, LR-13), the source-text censuses of the stage write sets and
# name-keyed lookups (tools/check-fold-phase-contract.R), and the planner's
# per-fill refusal order, for which no recorded condition exists.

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
  testthat::expect_identical(got, frozen)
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
  testthat::expect_identical(got, frozen)
})

testthat::test_that("the lot kernel replays the pin's opening, block, dust and refusal streams step for step", {
  ledgr_test_claim("LCL-0703", block = "LTB-0703", rule = "contract-execution-fold-carrier", kind = "reference",
                   faults = c("kahan_step_on_openings", "merged_repeated_openings", "last_row_refusal"))
  rows <- ledgr_test_frozen("fold-carrier", "kernel-stream-rows.csv")
  steps <- ledgr_test_frozen("fold-carrier", "kernel-stream-steps.csv")
  got <- carrier_replay_streams(rows, steps)
  testthat::expect_identical(got$steps, steps)
  testthat::expect_identical(got$rows, rows)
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
  testthat::expect_identical(got, frozen)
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
      bars = function() data.frame(ts_utc = pulses, instrument_id = "S", open = price, high = price, low = price,
                                   close = price, volume = 1000),
      facts = function() ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses),
        status = "open", session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400),
        venue_id = "XNYS")),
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
