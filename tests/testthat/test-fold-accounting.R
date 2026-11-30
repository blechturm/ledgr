# Fold accounting: cost resolution and accounting events
# (contracts.md#contract-execution-accounting-events) and fill and lot
# validity (contracts.md#contract-execution-fills-and-lots).
#
# Reference: the pin's recorded outcomes (fixtures/fold-accounting/,
# PROVENANCE.md there) compared exactly, as canonical text.
# Invariant: the shared checker (helper-shared-fixtures.R) on the reference run.
# Negative: the contracted refusal class and literal message.
#
# Not tested here: the compiled accounting selector (its own topic), and
# DISPOSITION and corporate-action postings (the terminal-outcome topic).

# Replays the recorded lot streams on the current kernel and returns the same
# tables, every output recomputed: per row the applied lot effects and leg
# fees, per step the book totals or the refusal.
replay_lot_streams <- function(rows, steps) {
  num <- function(x) as.numeric(x)
  text <- function(x) ifelse(is.na(x), NA_character_, sprintf("%.17g", x))
  applied <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
               "event_realized", "event_cost_basis")
  rows[c(applied, "leg_close_fee", "leg_open_fee")] <- NA_character_
  steps[c("total_cost_basis", "realized_pnl", "realized_comp", "refusal_class", "refusal_message")] <- NA_character_
  for (stream in unique(steps$stream)) {
    book <- ledgr_lot_book(as.integer(steps$instruments[steps$stream == stream][[1L]]))
    for (i in which(steps$stream == stream)) {
      r <- which(rows$stream == stream & rows$step == steps$step[[i]])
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
      out <- tryCatch(do.call(get(paste0("ledgr_lot_", steps$op[[i]])), c(list(book), args)), error = identity)
      if (inherits(out, "error")) {
        steps$refusal_class[[i]] <- class(out)[[1L]]
        steps$refusal_message[[i]] <- conditionMessage(out)
        next
      }
      book <- out$book
      steps[i, c("total_cost_basis", "realized_pnl", "realized_comp")] <-
        text(c(book$total_cost_basis, book$realized_pnl, book$realized_comp))
      for (k in applied) rows[[k]][r] <- text(out$applied[[k]])
      if (identical(steps$op[[i]], "fill")) {
        legs <- ledgr_fill_leg_fees(args$fee, out$applied$close_qty, out$applied$open_qty)
        rows$leg_close_fee[r] <- text(legs$close)
        rows$leg_open_fee[r] <- text(legs$open)
      }
    }
  }
  list(rows = rows, steps = steps)
}

# The pin's overflow workloads (dev/lean_core/parity/loop_workloads_overflow.R):
# two instruments at constant prices on four declared sessions, an opening of
# the given positions at cost basis 1, sold to zero on the first session.
overflow_run <- function(prices, positions) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  ids <- names(prices)
  bars <- do.call(rbind, lapply(ids, function(id) data.frame(ts_utc = pulses, instrument_id = id,
    open = prices[[id]], high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000)))
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
  db <- withr::local_tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids), facts = ledgr_facts(sessions),
    price_basis = "split_adjusted", db_path = db, snapshot_id = "overflow")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) targets[] <- 0
    targets
  }
  experiment <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, positions = positions, cost_basis = stats::setNames(rep(1, length(ids)), ids)))
  tryCatch(close(ledgr_run(experiment, run_id = "overflow", seed = 1L)), error = identity)
}

testthat::test_that("a cost chain resolves each fill's price and fee as the pin recorded them", {
  ledgr_test_claim("LCL-0553", block = "LTB-0571", rule = "contract-execution-accounting-events",
                   kind = "reference", faults = c("cost_fees_presummed", "cost_notional_reassociated"))
  frozen <- ledgr_test_frozen("fold-accounting", "cost-resolution.csv")
  got <- frozen
  for (case in unique(frozen$case)) {
    r <- which(frozen$case == case)
    resolve <- ledgr_cost_resolver_from_model(eval(str2lang(frozen$model[[r[[1L]]]])))
    out <- resolve(as.integer(frozen$side[r]), as.numeric(frozen$qty[r]), as.numeric(frozen$open[r]))
    got$price[r] <- sprintf("%.17g", out$price)
    got$fee[r] <- sprintf("%.17g", out$fee)
  }
  testthat::expect_identical(got, frozen)
})

testthat::test_that("a costed run publishes the fills, ledger and equity the pin recorded", {
  ledgr_test_claim("LCL-0554", block = "LTB-0572", rule = "contract-execution-accounting-events", kind = "reference")
  run <- ledgr_test_reference("costed_run")
  ordered <- list(
    fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
    ledger = run$ledger[order(run$ledger$event_seq), ],
    equity = run$equity[order(run$equity$ts_utc), ]
  )
  files <- c(fills = "costed-run-fills.csv", ledger = "costed-run-ledger-events.csv", equity = "costed-run-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-accounting", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(ordered[[table]], names(frozen)), frozen, label = table)
  }
})

testthat::test_that("a costed run conserves cash, reconciles its fees and keeps positions equal to their lots", {
  ledgr_test_claim("LCL-0555", block = "LTB-0573", rule = "contract-execution-accounting-events", kind = "invariant")
  run <- ledgr_test_reference("costed_run")
  testthat::expect_identical(ledgr_test_invariant_violations(run, ledgr_test_references$costed_run$opening_cash), character())
})

testthat::test_that("halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it", {
  ledgr_test_claim("LCL-0556", block = "LTB-0574", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("costed_run", as.POSIXct("2021-01-20", tz = "UTC")), character())
})

testthat::test_that("the lot kernel replays the pin's recorded streams row for row", {
  ledgr_test_claim("LCL-0557", block = "LTB-0575", rule = "contract-execution-fills-and-lots",
                   kind = "reference", faults = "ordered_total_by_sum")
  rows <- ledgr_test_frozen("fold-accounting", "lot-stream-rows.csv")
  steps <- ledgr_test_frozen("fold-accounting", "lot-stream-steps.csv")
  got <- replay_lot_streams(rows, steps)
  testthat::expect_identical(got$steps, steps)
  testthat::expect_identical(got$rows, rows)
})

testthat::test_that("an earlier fill's non-finite cash delta refuses before a later fill's lot overflow", {
  ledgr_test_claim("LCL-0558", block = "LTB-0576", rule = "contract-execution-accounting-events",
                   kind = "negative", faults = "ovf_earlier_rows_skipped")
  # A sells 1e308 units at 1.9 (infinite proceeds); B sells 2 units bought at 1 for 1e308 (infinite P&L).
  refused <- overflow_run(c(A = 1.9, B = 1e308), c(A = 1e308, B = 2))
  testthat::expect_s3_class(refused, "ledgr_invalid_accounting_event")
  testthat::expect_s3_class(refused, "ledgr_invalid_ledger_meta")
  testthat::expect_identical(conditionMessage(refused),
                             "Accounting event metadata must provide finite cash_delta and position_delta values.")
})

testthat::test_that("a fill whose lot accounting overflows refuses as invalid fill input before any later delta check", {
  ledgr_test_claim("LCL-0559", block = "LTB-0577", rule = "contract-execution-fills-and-lots", kind = "negative")
  # The reverse order: A's lot overflows first, B's proceeds would be infinite.
  refused <- overflow_run(c(A = 1e308, B = 1.9), c(A = 2, B = 1e308))
  testthat::expect_s3_class(refused, "ledgr_invalid_lot_fill")
  testthat::expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
})

testthat::test_that("invalid fill quantities, prices, sides and fees leave the input book unchanged", {
  ledgr_test_claim("LCL-0870", block = "LTB-0870", rule = "contract-execution-fills-and-lots", kind = "negative")
  book <- ledgr_lot_book(1L)
  # The immutable input is independently serialized before each refusal.
  before <- serialize(book, NULL)
  inputs <- list(c(NA_real_, 1, 100, 0), c(1, 0, 100, 0), c(1, 1, 0, 0), c(1, 1, 100, -0.01))
  for (x in inputs) {
    side <- if (is.na(x[[1L]])) ledgr_lot_side(NA_character_) else as.integer(x[[1L]])
    refused <- tryCatch(ledgr_lot_fill(book, 1L, side, x[[2L]], x[[3L]], x[[4L]]), error = identity)
    testthat::expect_s3_class(refused, "ledgr_invalid_lot_fill")
    testthat::expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
    testthat::expect_identical(serialize(book, NULL), before)
  }
})

testthat::test_that("exact closes, over-closes and multiple live lots match the pin's complete books", {
  ledgr_test_claim("LCL-0871", block = "LTB-0871", rule = "contract-execution-fills-and-lots", kind = "reference",
    faults = c("simple_admits_over", "simple_close_sign"))
  frozen <- ledgr_test_frozen("accounting", "simple-boundaries.csv")
  for (i in seq_len(nrow(frozen))) {
    args <- lapply(frozen[i, c("book", "pos", "side", "qty", "price", "fee")], function(x) eval(str2lang(x)))
    before <- serialize(args$book, NULL)
    got <- do.call(ledgr_lot_fill, args)
    testthat::expect_identical(got, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
    testthat::expect_identical(serialize(args$book, NULL), before)
  }
})
