# Fold accounting.
# contracts.md#contract-execution-accounting-events
# contracts.md#contract-execution-cost-model (arithmetic)
# contracts.md#contract-execution-fills-and-lots
# contracts.md#contract-execution-decision-and-fill-contexts (next-open fills)
# contracts.md#contract-execution-fold-carrier (opening book and stored P&L)
# contracts.md#contract-persistence-fold-evidence (a rerun of a failed attempt)
# contracts.md#contract-context-pulse-data (non-fill position history)
#
# Independent references: the pin's recorded outcomes in fixtures/fold-accounting/,
# fixtures/accounting/, fixtures/fold-entry/ (the opening-book run) and
# fixtures/fold-carrier/ (the refused runs) (the old engine at 7f65733f;
# PROVENANCE.md there), and hand arithmetic written beside each assertion.

test_that("non-fill position history retains earlier changes when its typed buffers grow", {
  # The history is keyed by the position-affecting ledger events a settlement
  # posted (Cut 43): each settlement here posts one such event per changed
  # position, numbered in order.
  history <- new.env(parent = emptyenv())
  history$ids <- c("A", "B")
  history$nmv <- history$nbm <- history$nb <- 0L
  history$blocks <- list()
  history$mv <- list(pulse = integer(2), pos = integer(2), net = numeric(2), evseq = integer(2))
  posted <- 0L
  settle <- function(i, before, after) {
    k <- which(before != after)
    history$nb <- history$nb + 1L
    history$blocks[[history$nb]] <- data.frame(instrument_id = history$ids[k], event_type = "DISPOSITION",
      position_delta = after[k] - before[k], event_seq = posted + seq_along(k))
    posted <<- posted + length(k)
    ledgr:::ledgr_facts_moved(history, i, before, after)
  }
  settle(1L, c(2, 3), c(0, 3))
  settle(2L, c(0, 3), c(4, 0))
  expect_identical(history$nmv, 3L)
  expect_identical(history$mv$pulse[1:3], c(1L, 2L, 2L))
  expect_identical(history$mv$pos[1:3], c(1L, 1L, 2L))
  expect_identical(history$mv$net[1:3], c(0, 4, 0))
  settle(3L, c(4, 0), c(0, 5))
  settle(4L, c(0, 5), c(6, 0))
  expect_identical(history$nmv, 7L)
  expect_identical(history$mv$pulse[1:7], c(1L, 2L, 2L, 3L, 3L, 4L, 4L))
  expect_identical(history$mv$pos[1:7], c(1L, 1L, 2L, 1L, 2L, 1L, 2L))
  expect_identical(history$mv$net[1:7], c(0, 4, 0, 0, 5, 6, 0))
  expect_identical(history$mv$evseq[1:7], 1:7)
  # A changed position with no posted event is refused.
  expect_error(ledgr:::ledgr_facts_moved(history, 5L, c(6, 0), c(6, 1)), class = "ledgr_internal_error")
})

# LTB-0663/0669/0670: non-fill history growth and mixed acquisition/fill
# publication, reduced to integer prices so every economic oracle is by hand.
test_that("growing non-fill histories and mixed fills conserve the book and preserve earlier output", {
  for (growth in c(FALSE, TRUE)) {
    execute <- function(halve_later = FALSE) {
      ids <- if (growth) paste0("M", 1:8) else "A"
      days <- if (growth) c(3, 3, 4, 5, 6, 7, 7, 8) else 5
      axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:9
      prices <- stats::setNames(rep(list(rep(10, 10)), length(ids)), ids)
      prices$B <- rep(20, 10)
      if (halve_later) prices <- lapply(prices, function(x) {
        x[7:10] <- x[7:10] / 2
        x
      })
      actions <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = paste0("acq-", ids),
        subtype = "cash_acquisition", parent_instrument_id = ids, entitlement_time = axis[days],
        effective_time = axis[days], knowledge_time = axis[[1L]] - 3600, complete = TRUE,
        provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 30, gross_cash_validated = TRUE))
      snapshot <- availability_snapshot(prices, families = list(actions))
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      strategy <- function(ctx, params) {
        target <- ctx$hold()
        if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[[params$id]] <- params$quantity
        if (ctx$ts_utc == params$buy_at) target[["B"]] <- params$b_quantity
        if (params$growth && ctx$ts_utc == "2020-01-06T16:00:00Z") target[["B"]] <- 0
        target
      }
      params <- list(id = if (growth) "M8" else "A", quantity = if (growth) 12 else 14,
        buy_at = if (growth) "2020-01-03T16:00:00Z" else "2020-01-06T16:00:00Z",
        b_quantity = if (growth) 1 else 5, growth = growth)
      exp <- ledgr::ledgr_experiment(snapshot, strategy,
        opening = ledgr::ledgr_opening(cash = 1000, positions = stats::setNames(rep(10, length(ids)), ids),
          cost_basis = stats::setNames(rep(8, length(ids)), ids)), cost_model = ledgr::ledgr_cost_zero())
      bt <- ledgr::ledgr_run(exp, run_id = "nonfill-history", params = params)
      on.exit(close(bt), add = TRUE)
      c(run_tables(bt), list(book = DBI::dbGetQuery(ledgr:::get_connection(snapshot),
        "SELECT realized_pnl, unrealized_pnl FROM equity_curve WHERE run_id = 'nonfill-history' ORDER BY ts_utc")))
    }
    run <- execute()
    ledger <- run$ledger
    expect_equal(ledger$event_seq, seq_len(if (growth) 19 else 4), tolerance = 0)
    expect_identical(ledger$event_type, if (growth) c(rep("CASHFLOW", 8), "FILL", rep("DISPOSITION", 2),
      "FILL", rep("DISPOSITION", 3), "FILL", rep("DISPOSITION", 3)) else c("CASHFLOW", "FILL", "DISPOSITION", "FILL"))
    expect_identical(ledger$instrument_id, if (growth) c(paste0("M", 1:8), "M8", "M1", "M2", "B",
      "M3", "M4", "M5", "B", "M6", "M7", "M8") else c("A", "A", "A", "B"))
    disposed <- ledger[ledger$event_type == "DISPOSITION", ]
    expect_identical(disposed$qty, if (growth) c(rep(10, 7), 12) else 14)
    expect_identical(disposed$position_delta, -disposed$qty)
    expect_identical(disposed$cash_delta, if (growth) c(rep(100, 7), 120) else 140)
    expect_identical(run$fills$qty, if (growth) c(2, 1, 1) else c(4, 5))
    expect_identical(run$fills$fee, rep(0, if (growth) 3 else 2))
    expect_identical(run$equity$cash, if (growth) c(1000, 1000, 1180, 1260, 1360, 1460, 1680, 1800, 1800, 1800) else
      c(1000, 1000, 960, 960, 1100, 1100, 1000, 1000, 1000, 1000))
    # 80 opening shares at 10 (growth), or 10 at 10 (mixed), plus 1000 cash.
    expect_identical(run$equity$equity, rep(if (growth) 1800 else 1100, 10))
    expect_identical(tail(run$equity$positions_value, 1), if (growth) 0 else 100)
    expect_identical(tail(run$book$realized_pnl, 1), if (growth) 160 else 20)
    expect_identical(tail(run$book$unrealized_pnl, 1), 0)
    expect_identical(sum(ledger$cash_delta), if (growth) 800 else 0)
    expect_identical(sum(ledger$fee), 0)
    # The final basis equals the remaining five B at 20, or an empty book.
    expect_identical(sum(ledger$position_delta[ledger$instrument_id == "B"]), if (growth) 0 else 5)
    changed <- execute(halve_later = TRUE)
    cutoff <- as.POSIXct("2020-01-06 16:00:00", tz = "UTC")
    for (table in c("ledger", "fills", "equity", "diagnostics", "reconciliation")) {
      before <- function(x) {
        # A decision row also describes its later fill. Compare decisions
        # strictly before the cutoff; all economics through it remain equal.
        rows <- if (table %in% c("diagnostics", "reconciliation")) x$ts_utc < cutoff else x$ts_utc <= cutoff
        x <- x[rows, , drop = FALSE]
        rownames(x) <- NULL
        x
      }
      expect_identical(before(changed[[table]]), before(run[[table]]), info = table)
    }
  }
})

# Compares a result table with a frozen one, column by column: numbers and
# instants exactly as numbers, everything else as text.
expect_frozen <- function(got, frozen, label) {
  testthat::expect_identical(nrow(got), nrow(frozen), label = paste(label, "rows"))
  for (k in names(frozen)) {
    want <- frozen[[k]]
    have <- got[[k]]
    if (inherits(want, "POSIXct")) {
      have <- as.numeric(have)
      want <- as.numeric(want)
    } else if (is.numeric(want)) {
      have <- as.numeric(have)
    } else {
      have <- as.character(have)
    }
    testthat::expect_identical(have, want, label = paste(label, k))
  }
}

test_that("a costed run publishes the fills, ledger and equity the pin recorded", {
  run <- costed_run()
  fills <- run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ]
  ledger <- run$ledger[order(run$ledger$event_seq), ]
  equity <- run$equity[order(run$equity$ts_utc), ]
  expect_frozen(fills, fixture_table("fold-accounting", "costed-run-fills.csv",
    numeric = c("event_seq", "qty", "price", "fee", "realized_pnl"), time = "ts_utc"), "fills")
  expect_frozen(ledger, fixture_table("fold-accounting", "costed-run-ledger-events.csv",
    numeric = c("event_seq", "qty", "price", "fee", "cash_delta", "position_delta"), time = "ts_utc"), "ledger")
  expect_frozen(equity, fixture_table("fold-accounting", "costed-run-equity-curve.csv",
    numeric = c("cash", "positions_value", "equity"), time = "ts_utc"), "equity")

  # Accounting identities on the same run: each equity row's cash is the
  # opening cash plus the cash deltas booked up to its instant; equity is cash
  # plus positions; the fills and the ledger carry the same fees.
  booked <- vapply(equity$ts_utc, function(t) sum(ledger$cash_delta[ledger$ts_utc <= t]), numeric(1))
  # sum() here adds the deltas in another order than the fold's running cash,
  # so the last bits can differ (9e-13 measured on cash near 5000).
  expect_equal(equity$cash, 5000 + booked, tolerance = 1e-9)
  expect_equal(equity$equity, equity$cash + equity$positions_value, tolerance = 0)
  expect_equal(sum(fills$fee), sum(ledger$fee), tolerance = 0)
  # A buy pays its notional and its fee; a sell receives its notional less the fee.
  sign <- ifelse(ledger$side == "BUY", -1, 1)
  expect_equal(ledger$cash_delta, sign * ledger$qty * ledger$price - ledger$fee, tolerance = 0)
})

test_that("a decision on the final pulse is recorded and executes nothing", {
  run <- costed_run()
  last <- max(run$equity$ts_utc)
  final <- run$diagnostics[run$diagnostics$decision_ts_utc == last & run$diagnostics$stage == "execution", ]
  # Pulse 30 is a rebalance pulse (30 %% 3 == 0): A, B and C are decided.
  expect_identical(final$instrument_id, c("A", "B", "C"))
  expect_identical(unique(final$reason_code), "final_pulse_no_execution")
  expect_identical(unique(final$outcome), "no_fill")
  expect_true(all(is.na(final$event_seq)))
  expect_true(all(is.na(final$execution_ts_utc)))
  expect_true(all(is.na(final$price)))
})

test_that("halving every price after a cutoff changes nothing up to it", {
  cutoff <- as.POSIXct("2021-01-20", tz = "UTC")
  run <- costed_run()
  halved <- costed_run(scale_after = cutoff)
  upto <- function(x, col) {
    x <- x[x[[col]] <= cutoff, , drop = FALSE]
    rownames(x) <- NULL
    x
  }
  expect_identical(upto(halved$fills, "ts_utc"), upto(run$fills, "ts_utc"))
  expect_identical(upto(halved$ledger, "ts_utc"), upto(run$ledger, "ts_utc"))
  expect_identical(upto(halved$equity, "ts_utc"), upto(run$equity, "ts_utc"))
  # Decisions before the cutoff are identical in full. The decision at the
  # cutoff is identical too, apart from what describes its later execution:
  # its fill price (the next, halved open) and the detail that carries it.
  pick <- function(x, keep, drop = character()) {
    x <- x[keep(x$decision_ts_utc), setdiff(names(x), drop), drop = FALSE]
    rownames(x) <- NULL
    x
  }
  before <- function(t) t < cutoff
  at <- function(t) t == cutoff
  expect_identical(pick(halved$diagnostics, before), pick(run$diagnostics, before))
  prior <- function(x) x[x$ts_utc < cutoff, , drop = FALSE]
  expect_identical(prior(halved$reconciliation), prior(run$reconciliation))
  expect_gt(nrow(pick(run$diagnostics, at)), 0L)
  expect_identical(pick(halved$diagnostics, at, "price"),
                   pick(run$diagnostics, at, "price"))
  # Control: the halving reaches the run after the cutoff.
  expect_false(identical(halved$equity$equity, run$equity$equity))
})

test_that("a cost chain resolves each fill's price and fee as the pin recorded them", {
  frozen <- fixture_table("fold-accounting", "cost-resolution.csv",
                          numeric = c("qty", "open", "price", "fee"), integer = c("row", "side"))
  for (case in unique(frozen$case)) {
    r <- frozen$case == case
    resolve <- ledgr:::ledgr_cost_resolver_from_model(eval(str2lang(frozen$model[r][[1L]])))
    out <- resolve(frozen$side[r], frozen$qty[r], frozen$open[r])
    expect_identical(out$price, frozen$price[r], label = paste(case, "price"))
    expect_identical(out$fee, frozen$fee[r], label = paste(case, "fee"))
  }
})

test_that("a notional fee is charged on the spread-adjusted price, and that price is booked as it is", {
  # BUY 3 at 100.123456789 under 7 bps of spread (half on each side) and a
  # 10 bps notional fee.
  resolve <- ledgr:::ledgr_cost_resolver_from_model(
    ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(7), ledgr::ledgr_cost_notional_bps_fee(10)))
  fill <- resolve(1L, 3, 100.123456789)
  adjusted <- 100.123456789 * (1 + 7 / 20000)
  expect_equal(fill$price, adjusted, tolerance = 0)
  expect_equal(fill$fee, 3 * adjusted * 10 / 10000, tolerance = 0)
  # The booked price keeps its decimals past the eighth.
  expect_false(identical(fill$price, round(adjusted, 8)))
  # A sell takes the half spread off, and its fee follows that lower price.
  sold <- resolve(-1L, 3, 100.123456789)
  lowered <- 100.123456789 * (1 - 7 / 20000)
  expect_equal(sold$price, lowered, tolerance = 0)
  expect_equal(sold$fee, 3 * lowered * 10 / 10000, tolerance = 0)
  # Without a price step the open itself is booked, however small.
  zero <- ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero())
  expect_identical(zero(c(1L, -1L), c(5, 5), c(4e-9, 1.4e-8))$price, c(4e-9, 1.4e-8))
})

test_that("a next-open fill takes its own instrument's next open and resolves its cost there", {
  # Distinct opens per instrument and day, so a crossed instrument or a wrong
  # bar shows. Buy 10 AAA and 4 BBB on day 1; they fill at day 2's opens.
  bars <- rbind(
    data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
               open = c(100, 101, 102), high = 110, low = 90, close = c(100.5, 101.5, 102.5), volume = 1000),
    data.frame(instrument_id = "BBB", ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
               open = c(50, 52, 54), high = 60, low = 40, close = c(50.5, 52.5, 54.5), volume = 1000))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (substr(ctx$ts_utc, 1L, 10L) == "2024-01-01") targets[c("AAA", "BBB")] <- c(10, 4)
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                 cost_model = ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(7),
                                                                      ledgr::ledgr_cost_fixed_fee(1.25)))
  bt <- ledgr::ledgr_run(exp, run_id = "next-open")
  on.exit(close(bt), add = TRUE)
  ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
  ledger <- ledger[order(ledger$instrument_id), ]
  expect_identical(ledger$instrument_id, c("AAA", "BBB"))
  expect_identical(format(ledger$ts_utc, "%Y-%m-%d", tz = "UTC"), c("2024-01-02", "2024-01-02"))
  expect_equal(ledger$qty, c(10, 4), tolerance = 0)
  # Half the spread is added to a buy's open; the product is booked as it is.
  price <- c(101, 52) * (1 + 7 / 20000)
  expect_equal(ledger$price, price, tolerance = 0)
  expect_equal(ledger$fee, c(1.25, 1.25), tolerance = 0)
  expect_equal(ledger$cash_delta, -(c(10, 4) * price + 1.25), tolerance = 0)
})

# Replays the pin's recorded lot streams on the lot kernel, calling each
# recorded operation with its recorded arguments, and collects the same
# columns the pin recorded: per row the applied lot effects and leg fees, per
# step the book totals or the refusal.
replay_lot_streams <- function(rows, steps) {
  applied <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
               "event_realized", "event_cost_basis")
  rows[c(applied, "leg_close_fee", "leg_open_fee")] <- NA_real_
  steps[c("total_cost_basis", "realized_pnl", "realized_comp")] <- NA_real_
  steps[c("refusal_class", "refusal_message")] <- NA_character_
  for (stream in unique(steps$stream)) {
    book <- ledgr:::ledgr_lot_book(steps$instruments[steps$stream == stream][[1L]])
    for (i in which(steps$stream == stream)) {
      r <- which(rows$stream == stream & rows$step == steps$step[[i]])
      a <- rows[r, ]
      args <- switch(steps$op[[i]],
        fill = list(pos = a$pos, side = a$side, qty = a$qty, price = a$price, fee = a$fee),
        opening = list(pos = a$pos, qty = a$qty, price = a$price),
        disposition = list(pos = a$pos, side = a$side, qty = a$qty, price = a$price,
                           realized_model_pnl = a$realized_model_pnl),
        apply_blocks = list(operation = a$operation, pos = a$pos, side = a$side, qty = a$qty, price = a$price,
                            fee = a$fee, realized_model_pnl = a$realized_model_pnl, new_run = a$new_run))
      fn <- get(paste0("ledgr_lot_", steps$op[[i]]), envir = asNamespace("ledgr"))
      out <- tryCatch(do.call(fn, c(list(book), args)), error = identity)
      if (inherits(out, "error")) {
        steps$refusal_class[[i]] <- class(out)[[1L]]
        steps$refusal_message[[i]] <- conditionMessage(out)
        next
      }
      book <- out$book
      steps$total_cost_basis[[i]] <- book$total_cost_basis
      steps$realized_pnl[[i]] <- book$realized_pnl
      steps$realized_comp[[i]] <- book$realized_comp
      for (k in applied) rows[[k]][r] <- out$applied[[k]]
      if (identical(steps$op[[i]], "fill")) {
        legs <- ledgr:::ledgr_fill_leg_fees(args$fee, out$applied$close_qty, out$applied$open_qty)
        rows$leg_close_fee[r] <- legs$close
        rows$leg_open_fee[r] <- legs$open
      }
    }
  }
  list(rows = rows, steps = steps)
}

test_that("the lot kernel replays the pin's recorded streams row for row", {
  # Streams: a random conflict-free sequence (fills, blocks, an opening and a
  # refused disposition), a reversal whose fee splits over its legs, opening
  # bases of both signs, repeated instruments, fractional dust and overflow.
  rows <- fixture_table("fold-accounting", "lot-stream-rows.csv",
    numeric = c("qty", "price", "fee", "realized_model_pnl", "position_before", "position_after", "close_qty",
                "open_qty", "realized_close", "realized_delta", "event_realized", "event_cost_basis",
                "leg_close_fee", "leg_open_fee"),
    integer = c("step", "row", "operation", "pos", "side"), na = c("new_run", "operation", "realized_model_pnl",
      "position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
      "event_realized", "event_cost_basis", "leg_close_fee", "leg_open_fee", "fee", "side", "qty", "price"))
  rows$new_run <- as.logical(rows$new_run)
  steps <- fixture_table("fold-accounting", "lot-stream-steps.csv",
    numeric = c("total_cost_basis", "realized_pnl", "realized_comp"), integer = c("instruments", "step"),
    na = c("total_cost_basis", "realized_pnl", "realized_comp", "refusal_class", "refusal_message"))
  got <- replay_lot_streams(rows, steps)
  expect_identical(got$steps, steps)
  expect_identical(got$rows, rows)
})

# LDG-3353 (Cut 44): a fractional history left the cached net a few ulps
# from its lots, so closing the whole position left a dust lot or a dust
# net. Found by the private crypto replay; this sequence by a random search.
# A whole close is a quantity equal to the position; every other close keeps
# its exact remainder (workstream 74's close review, round 3).
test_that("a whole close leaves the instrument flat and any other close keeps its exact remainder", {
  fills <- data.frame(side = c(1L, 1L, 1L, 1L, -1L, -1L, -1L),
    qty = c(35.119999999999997, 27.499637, 9.0399999999999991, 11.292, 63.829999999999998, 16.638030000000001,
            1.85812),
    price = c(166.773, 48.159500000000001, 170.78290000000001, 132.5488, 30.274699999999999, 2.5777000000000001,
              57.331699999999998))
  book <- ledgr:::ledgr_lot_book(1L)
  for (i in seq_len(nrow(fills))) {
    book <- ledgr:::ledgr_lot_fill(book, 1L, fills$side[[i]], fills$qty[[i]], fills$price[[i]])$book
  }
  # The position is the one remaining lot: 35.12 + 27.499637 + 9.04 + 11.292
  # - 63.83 - 16.63803 - 1.85812 = 0.625487 up to rounding.
  live <- book$lot_qty[book$offset[[1L]] + book$head[[1L]]:book$tail[[1L]]]
  expect_identical(book$net_by_inst[[1L]], sum(live))
  expect_equal(book$net_by_inst[[1L]], 0.625487, tolerance = 1e-12)
  flat <- function(b) b$net_by_inst[[1L]] == 0 && b$tail[[1L]] < b$head[[1L]]
  # A terminal disposition of the whole position, and a sale of all of it.
  disposed <- ledgr:::ledgr_lot_disposition(book, 1L, -1L, book$net_by_inst[[1L]], 0)
  expect_true(flat(disposed$book))
  sold <- ledgr:::ledgr_lot_fill(book, 1L, -1L, book$net_by_inst[[1L]], 1)
  expect_true(flat(sold$book))
  expect_identical(sold$applied$open_qty, 0)
  # A partial or oversized disposition still refuses.
  expect_error(ledgr:::ledgr_lot_disposition(book, 1L, -1L, 0.5, 0), class = "ledgr_lot_state_invariant")
  expect_error(ledgr:::ledgr_lot_disposition(book, 1L, -1L, 0.7, 0), class = "ledgr_lot_state_invariant")

  # Exact remainders, however small against the quantity, are kept: 2^51 + 1
  # units less 2^51 is one unit, 1 less 1 - 3 * 2^-53 is 3 * 2^-53; and a
  # disposition one unit short or one unit over refuses.
  one_lot <- function(qty) ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book(1L), 1L, 1L, qty, 1)$book
  big <- one_lot(2^51 + 1)
  kept <- ledgr:::ledgr_lot_fill(big, 1L, -1L, 2^51, 1)$book
  expect_identical(kept$net_by_inst[[1L]], 1)
  expect_identical(kept$lot_qty[kept$offset[[1L]] + kept$head[[1L]]], 1)
  expect_error(ledgr:::ledgr_lot_disposition(big, 1L, -1L, 2^51, 0), class = "ledgr_lot_state_invariant")
  expect_error(ledgr:::ledgr_lot_disposition(one_lot(2^51), 1L, -1L, 2^51 + 1, 0),
               class = "ledgr_lot_state_invariant")
  small <- ledgr:::ledgr_lot_fill(one_lot(1), 1L, -1L, 1 - 3 * 2^-53, 1)$book
  expect_identical(small$net_by_inst[[1L]], 3 * 2^-53)
  expect_error(ledgr:::ledgr_lot_disposition(one_lot(1), 1L, -1L, 1 - 3 * 2^-53, 0),
               class = "ledgr_lot_state_invariant")

  # A lot below the position's last bit: 1 + 2^-53 is 1, and a whole close
  # of 1 consumes both lots, by a sale and by a disposition.
  tiny <- ledgr:::ledgr_lot_fill(one_lot(1), 1L, 1L, 2^-53, 1)$book
  expect_identical(tiny$net_by_inst[[1L]], 1)
  expect_true(flat(ledgr:::ledgr_lot_fill(tiny, 1L, -1L, 1, 1)$book))
  expect_true(flat(ledgr:::ledgr_lot_disposition(tiny, 1L, -1L, 1, 0)$book))

  # Through a run: holding 2^51 + 1 whole units at price 1 and targeting one
  # sells 2^51 and keeps one, so equity stays 2^51 + 1.
  snapshot <- availability_snapshot(list(A = rep(1, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(A = 1) else ctx$hold()
  }, universe = "A", opening = ledgr::ledgr_opening(cash = 0, positions = c(A = 2^51 + 1), cost_basis = c(A = 1)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 2^51)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(2^51 + 1, 3))
})

test_that("exact closes, over-closes and several live lots give the pin's complete books", {
  # Each row holds a complete input book, the fill's arguments and the
  # complete result, as typed R text.
  frozen <- utils::read.csv(testthat::test_path("fixtures", "accounting", "simple-boundaries.csv"),
                            colClasses = "character", fileEncoding = "UTF-8")
  for (i in seq_len(nrow(frozen))) {
    args <- lapply(frozen[i, c("book", "pos", "side", "qty", "price", "fee")], function(x) eval(str2lang(x)))
    before <- unserialize(serialize(args$book, NULL))
    got <- do.call(ledgr:::ledgr_lot_fill, args)
    expect_identical(got, eval(str2lang(frozen$value[[i]])), label = frozen$case[[i]])
    expect_identical(args$book, before, label = paste(frozen$case[[i]], "input book"))
  }
})

test_that("invalid fill quantities, prices, sides and fees refuse and leave the book unchanged", {
  book <- ledgr:::ledgr_lot_book(1L)
  before <- unserialize(serialize(book, NULL))
  # side, quantity, price, fee: a missing side, a zero quantity, a zero price, a negative fee.
  bad <- list(list(NA_integer_, 1, 100, 0), list(1L, 0, 100, 0), list(1L, 1, 0, 0), list(1L, 1, 100, -0.01))
  for (x in bad) {
    refused <- tryCatch(ledgr:::ledgr_lot_fill(book, 1L, x[[1L]], x[[2L]], x[[3L]], x[[4L]]), error = identity)
    expect_s3_class(refused, "ledgr_invalid_lot_fill")
    expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
    expect_identical(book, before)
  }
})

test_that("fractional long and short lots closed to zero leave no live lot and no basis", {
  # 0.1 + 0.2 opened, 0.3 closed: the residue is popped, for both signs.
  for (side in c(1L, -1L)) {
    book <- ledgr:::ledgr_lot_book(1L)
    book <- ledgr:::ledgr_lot_fill(book, 1L, side, 0.1, 10, 0)$book
    book <- ledgr:::ledgr_lot_fill(book, 1L, side, 0.2, 10, 0)$book
    book <- ledgr:::ledgr_lot_fill(book, 1L, -side, 0.3, 10, 0)$book
    expect_identical(ledgr:::ledgr_lot_book_live_count(book, 1L), 0L, label = paste("side", side))
    expect_identical(book$total_cost_basis, 0, label = paste("side", side))
  }
})

test_that("an earlier fill's non-finite cash delta refuses before a later fill's lot overflow", {
  # A sells 1e308 units at 1.9 (its proceeds overflow); B sells 2 units bought
  # at 1 for 1e308 (its P&L would overflow).
  refused <- overflow_run(c(A = 1.9, B = 1e308), c(A = 1e308, B = 2))
  pin <- fixture_table("fold-accounting", "refusals.csv")
  pin <- pin[pin$id == "earlier_cash_overflow", ]
  expect_identical(paste(class(refused), collapse = "/"), pin$class)
  expect_identical(conditionMessage(refused), pin$message)
})

test_that("a fill whose lot accounting overflows refuses as invalid fill input before any later delta check", {
  # The reverse order: A's lot P&L overflows first, B's proceeds would.
  refused <- overflow_run(c(A = 1e308, B = 1.9), c(A = 2, B = 1e308))
  expect_s3_class(refused, "ledgr_invalid_lot_fill")
  expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
  # A valid opening leaves A lots of both signs; a buy consumes the first short
  # lot, and the sum of the surviving lots, A's position, overflows. B's sale
  # comes first and is valid: the batch refuses at A's row.
  book <- ledgr:::ledgr_lot_book_from_opening(c("A", "B"), lots = list(instrument_id = c(rep("A", 4), "B"),
    qty = c(-5e307, 1e308, 1e308, -1.5e308, 1), price = c(rep(0, 4), 10)))
  expect_null(ledgr:::ledgr_lot_book_problem(book))
  fills <- list(k = 1:2, pos = 2:1, side = c(-1L, 1L), qty = c(1, 5e307), price = c(10, 1e-308), fee = c(0, 0))
  refused <- tryCatch(ledgr:::ledgr_lot_fill(book, fills$pos, fills$side, fills$qty, fills$price, fills$fee),
                      error = identity)
  expect_s3_class(refused, "ledgr_invalid_lot_fill")
  expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
  expect_identical(ledgr:::ledgr_lot_first_failure(book, fills, refused)$row, 2L)
  # The net overflows when the buy's remainder is appended, though the sum of
  # the surviving lots is finite: A's row still refuses, ahead of B's later
  # sale whose appended short basis overflows (close review, round 5).
  u <- 2^970
  book <- ledgr:::ledgr_lot_book_from_opening(c("A", "B"), lots = list(instrument_id = c(rep("A", 3), "B"),
    qty = c(-(2^1022 - 6 * u), 2^1022 + 8 * u, 2^1023 - 7 * u, 1), price = c(rep(0, 3), 10)))
  expect_null(ledgr:::ledgr_lot_book_problem(book))
  fills <- list(k = 1:2, pos = 1:2, side = c(1L, -1L), qty = c(2^1023 - 8 * u, 3), price = c(1e-308, 1e308),
                fee = c(0, 0))
  refused <- tryCatch(ledgr:::ledgr_lot_fill(book, fills$pos, fills$side, fills$qty, fills$price, fills$fee),
                      error = identity)
  expect_s3_class(refused, "ledgr_invalid_lot_fill")
  expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
  expect_identical(ledgr:::ledgr_lot_first_failure(book, fills, refused)$row, 1L)
})

# Reads from a run's store with its own connection, closed on every exit.
query_store <- function(db_path, sql) {
  con <- DBI::dbConnect(duckdb::duckdb(), db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbGetQuery(con, sql)
}

test_that("an opening liquidation's fill keeps its gross P&L while the stored book realizes it net of the fee", {
  # An opening of AAA 100 at cost basis 50, sold at 60 under a fixed fee of 5.
  db_path <- tempfile(fileext = ".duckdb")
  run <- opening_run(function(ctx, params) ctx$flat(), ledgr::ledgr_cost_fixed_fee(5), run_id = "opening-fee",
                     db_path = db_path)
  fills <- run$fills
  expect_equal(fills$qty, 100, tolerance = 0)
  expect_equal(fills$fee, 5, tolerance = 0)
  expect_equal(fills$realized_pnl, 100 * (60 - 50), tolerance = 0)
  # Cash after the sale: 10000 + 100 * 60 - 5; nothing is held.
  equity <- run$equity
  expect_equal(equity$cash[[nrow(equity)]], 10000 + 6000 - 5, tolerance = 0)
  expect_equal(equity$equity[[nrow(equity)]], 15995, tolerance = 0)
  # The stored book: realized P&L net of the fee, nothing unrealized.
  book <- query_store(db_path, "SELECT realized_pnl, unrealized_pnl FROM equity_curve
                                WHERE run_id = 'opening-fee' ORDER BY ts_utc")
  expect_equal(book$realized_pnl[[nrow(book)]], 1000 - 5, tolerance = 0)
  expect_equal(book$unrealized_pnl[[nrow(book)]], 0, tolerance = 0)
})

test_that("a target through zero from an opening long refuses as short exposure", {
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- -150
    targets
  }
  refused <- opening_run(strategy, ledgr::ledgr_cost_zero(), run_id = "opening-flip")
  expect_s3_class(refused, "ledgr_short_exposure_unsupported")
})

test_that("a rerun after a failed attempt starts at pulse one and realizes the opening basis once", {
  # Sell 40 on day 1 and the remaining 60 on day 2, both at 60 against a
  # basis of 50. The first attempt fails when the store refuses the first
  # ledger write that carries a fill (a disk-full error at the database
  # boundary), after the opening has been posted.
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(60, 4))), db_path = db_path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    day <- substr(ctx$ts_utc, 1L, 10L)
    targets <- ctx$hold()
    if (day == "2020-01-01") targets[["AAA"]] <- 60
    if (day == "2020-01-02") targets[["AAA"]] <- 0
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 10000, positions = c(AAA = 100), cost_basis = c(AAA = 50)))
  seen <- new.env()
  seen$fill_write <- FALSE
  local({
    append <- DBI::dbAppendTable
    testthat::local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
      if (inherits(name, "Id") && identical(name@name[["table"]], "ledger_events") && any(value$event_type == "FILL")) {
        seen$fill_write <- TRUE
        stop("disk full")
      }
      append(conn, name, value, ...)
    }, .package = "DBI")
    expect_error(ledgr::ledgr_run(exp, run_id = "restart"), "disk full")
  })
  expect_true(seen$fill_write)
  failed <- query_store(db_path, "SELECT status FROM runs WHERE run_id = 'restart'")
  expect_identical(failed$status, "FAILED")
  # The failed attempt kept its opening posting, which the rerun must replace.
  kept <- query_store(db_path, "SELECT COUNT(*) AS n FROM ledger_events
                                WHERE run_id = 'restart' AND source = 'opening_position'")
  expect_equal(kept$n, 1)

  run <- local({
    bt <- ledgr::ledgr_run(exp, run_id = "restart")
    on.exit(close(bt), add = TRUE)
    run_tables(bt)
  })
  fills <- run$fills
  expect_equal(fills$qty, c(40, 60), tolerance = 0)
  expect_equal(fills$realized_pnl, c(40 * 10, 60 * 10), tolerance = 0)
  expect_identical(sum(run$ledger$source %in% "opening_position"), 1L)
  # Cash after both sales: 10000 + 100 x 60; nothing is held.
  last <- nrow(run$equity)
  expect_equal(run$equity$cash[[last]], 16000, tolerance = 0)
  expect_equal(run$equity$positions_value[[last]], 0, tolerance = 0)
  # The stored book realizes the opening basis once: 100 x (60 - 50).
  book <- query_store(db_path, "SELECT realized_pnl, unrealized_pnl FROM equity_curve
                                WHERE run_id = 'restart' ORDER BY ts_utc")
  expect_equal(book$realized_pnl[[nrow(book)]], 1000, tolerance = 0)
  expect_equal(book$unrealized_pnl[[nrow(book)]], 0, tolerance = 0)
  # Reconstruction rebuilds the derived state, so it needs a writable connection.
  rebuilt <- local({
    con <- DBI::dbConnect(duckdb::duckdb(), db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    ledgr::ledgr_state_reconstruct("restart", con)
  })
  expect_equal(rebuilt$positions$qty[rebuilt$positions$instrument_id == "AAA"], 0, tolerance = 0)
  expect_equal(rebuilt$equity_curve$realized_pnl[[nrow(rebuilt$equity_curve)]], 1000, tolerance = 0)
  expect_equal(rebuilt$equity_curve$unrealized_pnl[[nrow(rebuilt$equity_curve)]], 0, tolerance = 0)
})

test_that("an opening book enters as opening rows and its lots are closed first, as the pin recorded", {
  run <- opening_book_run()
  ledger <- run$ledger[order(run$ledger$event_seq), ]
  expect_frozen(run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
    fixture_table("fold-entry", "opening-fills.csv", numeric = c("event_seq", "qty", "price", "fee", "realized_pnl"),
                  time = "ts_utc"), "fills")
  expect_frozen(ledger, fixture_table("fold-entry", "opening-ledger-events.csv",
    numeric = c("event_seq", "qty", "price", "fee", "cash_delta", "position_delta"), time = "ts_utc",
    na = c("event_seq", "qty", "price", "fee", "cash_delta", "position_delta", "ts_utc", "side", "source")), "ledger")
  expect_frozen(run$equity[order(run$equity$ts_utc), ],
    fixture_table("fold-entry", "opening-equity-curve.csv", numeric = c("cash", "positions_value", "equity"),
                  time = "ts_utc"), "equity")
  # By hand: the openings move positions and no cash; A's sale of 14 at 32.25
  # closes the opening lot of 10 at 28 before the 4 bought at 31.
  openings <- ledger[ledger$source %in% "opening_position", ]
  expect_identical(list(openings$event_type, openings$cash_delta), list(c("CASHFLOW", "CASHFLOW"), c(0, 0)))
  sale <- run$fills[run$fills$instrument_id == "A" & run$fills$side == "SELL", ]
  expect_equal(sale$realized_pnl, 10 * (32.25 - 28) + 4 * (32.25 - 31), tolerance = 0)
})

test_that("a lifetime terminal posts one disposition before the decision, at its mark, with no fee and no fill", {
  # AAA's lifetime ends on day 4 (no bar from day 4); the opening holds 5 AAA
  # at 8. Its last permissible mark is day 3's close of 12. The cost model
  # would charge 2 a fill.
  days <- as.Date("2020-01-01") + 0:4
  k <- seq_along(days)
  bars <- rbind(data.frame(ts_utc = as.POSIXct(paste(days, "16:00:00"), tz = "UTC"), instrument_id = "AAA",
                           open = 9 + k, high = 10 + k, low = 8 + k, close = 9 + k, volume = 1000)[1:3, ],
                data.frame(ts_utc = as.POSIXct(paste(days, "16:00:00"), tz = "UTC"), instrument_id = "BBB",
                           open = 20, high = 21, low = 19, close = 20, volume = 1000))
  ended <- as.POSIXct("2020-01-04", tz = "UTC")
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = ended,
    knowledge_time = ended - 7 * 3600, assertion = "known_inactive", terminal_event = "delisted"))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr::ledgr_facts(session_facts(days), lifetime), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  seen$aaa <- numeric()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = ctx$position[["AAA"]]),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, cost_model = ledgr::ledgr_cost_fixed_fee(2),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 8)))
    bt <- ledgr::ledgr_run(exp, run_id = "terminal")
    on.exit(close(bt), add = TRUE)
    run <- run_tables(bt)
    disposition <- run$ledger[run$ledger$event_type == "DISPOSITION", ]
    expect_identical(nrow(disposition), 1L)
    expect_identical(format(disposition$ts_utc, "%Y-%m-%d %H:%M", tz = "UTC"), "2020-01-04 16:00")
    expect_identical(list(disposition$instrument_id, disposition$source, disposition$terminal_event),
                     list("AAA", "lifetime_terminal_disposition", "delisted"))
    expect_false(is.na(disposition$source_fact_id))
    expect_identical(c(disposition$qty, disposition$price, disposition$fee), c(5, 12, 0))
    expect_identical(c(disposition$cash_delta, disposition$position_delta), c(5 * 12, -5))
    expect_identical(c(disposition$position_before, disposition$realized_model_pnl), c(5, 5 * (12 - 8)))
    # Posted before the day-4 decision, which already sees no AAA; not a fill.
    expect_identical(seen$aaa, c(5, 5, 5, 0, 0))
    expect_identical(nrow(run$fills), 0L)
    expect_identical(run$equity$cash[[4L]], 1000 + 60)
  }, decision_observed = function(event) {
    seen$aaa <- c(seen$aaa, event$value) })
})

test_that("a fill's fee is split over its close and open legs in proportion to their quantities, close leg first", {
  fee <- c(1, 0.3, 5, 0.7)
  close <- c(2, 0, 3, 0)
  open <- c(3, 4, 0, 0)
  legs <- ledgr:::ledgr_fill_leg_fees(fee, close, open)
  # A pure open or close takes the whole fee; a row with no quantity splits nothing.
  expect_identical(legs$close, c(1 * 2 / 5, 0, 5, 0))
  expect_identical(legs$open, c(1 - 1 * 2 / 5, 0.3, 0, 0))
  # A reversal: long 1 AAA at 10, sold 3 at 12 with a fee of 0.3, closes 1
  # and opens 2 short.
  long <- ledgr:::ledgr_lot_fill(ledgr:::ledgr_lot_book(1L), 1L, 1L, 1, 10, 0)$book
  applied <- ledgr:::ledgr_lot_fill(long, 1L, -1L, 3, 12, 0.3)$applied
  block <- list(event_seq = 7L, instrument_id = "AAA", side = "SELL", price = 12, fee = 0.3,
                ts_utc = as.numeric(as.POSIXct("2020-01-02", tz = "UTC")))
  leg <- ledgr:::ledgr_fill_leg_block(block, applied)
  expect_identical(leg$action, c("CLOSE", "OPEN"))
  expect_identical(leg$qty, c(1, 2))
  expect_identical(leg$fee, c(0.3 * 1 / 3, 0.3 - 0.3 * 1 / 3))
  expect_identical(leg$realized_pnl, c(1 * (12 - 10), 0))
  expect_identical(leg$event_seq, c(7L, 7L))
})

test_that("accounting rows are as.data.frame() of their ordered columns for every kind of column", {
  # The typed columns in event order with `supplied` set, and what
  # as.data.frame() makes of them: a frame, or a refusal's class and message.
  outcome <- function(expr) tryCatch(expr, error = function(e) list(class = class(e), message = conditionMessage(e)))
  canonical <- function(supplied, n) {
    cols <- ledgr:::ledgr_accounting_empty_columns(n)
    cols[names(supplied)] <- supplied
    outcome(as.data.frame(cols[ledgr:::ledgr_accounting_event_columns()], stringsAsFactors = FALSE))
  }
  rows <- function(supplied, n) outcome(do.call(ledgr:::ledgr_accounting_rows, c(supplied, list(.n = n))))
  same <- function(supplied, n) {
    expected <- canonical(supplied, n)
    expect_identical(rows(supplied, n), expected)
    expected
  }
  at <- as.POSIXct("2020-01-01", tz = "UTC") + 0:1
  # Plain full-length columns of every stored type, with double-stored,
  # integer-stored and zone-less plain times.
  plain <- list(event_id = c("e1", "e2"), ts_utc = at, event_type = c("CASHFLOW", "CASHFLOW"), event_seq = 1:2,
                cash_delta = c(1.5, -2), late_arrival = c(TRUE, NA), mark_age = c(0L, NA),
                mark_source_ts_utc = .POSIXct(1:2, tz = "UTC"))
  frame <- same(plain, 2L)
  expect_s3_class(frame, "data.frame")
  expect_identical(names(frame), ledgr:::ledgr_accounting_event_columns())
  expect_identical(frame$ts_utc, at)
  expect_identical(do.call(ledgr:::ledgr_accounting_rows, plain), frame)
  same(list(event_id = "e1", ts_utc = .POSIXct(1)), 1L)
  # A named column gives the frame its row names and loses its own.
  named <- same(list(event_id = c(a = "e1", b = "e2")), 2L)
  expect_identical(rownames(named), c("a", "b"))
  expect_null(names(named$event_id))
  # A subclass of POSIXct keeps its own conversion.
  registerS3method("as.data.frame", "ledgr_accounting_test_time",
                   function(x, ...) data.frame(x = as.numeric(x) + 99), envir = baseenv())
  shifted <- same(list(ts_utc = structure(c(1, 2), class = c("ledgr_accounting_test_time", "POSIXct", "POSIXt"),
                                          tzone = "UTC")), 2L)
  expect_identical(shifted[[3L]], c(100, 101))
  # List and matrix columns are expanded, not stored.
  expect_gt(ncol(same(list(matched_label = list("a", "b")), 2L)), 31L)
  expect_null(dim(same(list(qty = matrix(c(1, 2), ncol = 1L)), 2L)$qty))
  # Factor, AsIs and attributed columns go through their own methods.
  expect_s3_class(same(list(side = factor(c("BUY", "SELL"))), 2L)$side, "factor")
  same(list(source = I(c("s1", "s2"))), 2L)
  same(list(ts_utc = structure(at, label = "close")), 2L)
  # A short column recycles to a larger `.n` or refuses; no row is a frame too.
  expect_identical(same(list(event_id = "e1"), 3L)$event_id, rep("e1", 3L))
  expect_identical(same(list(event_id = c("e1", "e2")), 3L)$class[[1L]], "simpleError")
  expect_identical(nrow(same(list(), 0L)), 0L)
})

test_that("stored ledger rows are validated before replay: malformed rows refuse", {
  # An opening of 10 at 100 and a sale of 15 at 120 with a fee of 5.
  rows <- ledgr:::ledgr_accounting_rows(event_id = c("e1", "e2"), run_id = "r",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:1, event_type = c("CASHFLOW", "FILL"), instrument_id = "AAA",
    side = c(NA, "SELL"), qty = c(10, 15), price = c(100, 120), fee = c(0, 5), event_seq = 1:2,
    cash_delta = c(0, 15 * 120 - 5), position_delta = c(10, -15), source = c("opening_position", NA))
  replay <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(rows, "AAA"),
                                                   initial_cash = 1000)
  expect_identical(replay$cash, 1000 + 1795)
  malformed <- function(i, column, value) {
    rows[[column]][[i]] <- value
    tryCatch(ledgr:::ledgr_prepare_accounting_events(rows, "AAA"), error = identity)
  }
  for (bad in list(list(2L, "event_type", "FEE"), list(2L, "side", "SHORT"), list(2L, "qty", 0), list(2L, "price", 0),
                   list(2L, "fee", -1))) {
    refused <- do.call(malformed, bad)
    expect_s3_class(refused, "ledgr_invalid_accounting_event")
    expect_s3_class(refused, "ledgr_invalid_ledger_event")
  }
  # An opening whose position moves by another quantity than its own.
  refused <- malformed(1L, "position_delta", 1)
  expect_s3_class(refused, "ledgr_invalid_accounting_event")
  expect_s3_class(refused, "ledgr_invalid_ledger_meta")
})

test_that("stored dispositions replay only with their FIFO realization and quantity, the earliest bad event refusing first", {
  # Stored buys of AAA 2 at 10 and BBB 3 at 20, then the given dispositions,
  # each closing `before` units at `mark` with a recorded realization witness.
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
  replay <- function(...) {
    buys <- ledgr:::ledgr_accounting_rows(event_id = c("e1", "e2"), run_id = "r", ts_utc = d1, event_type = "FILL",
      instrument_id = c("AAA", "BBB"), side = "BUY", qty = c(2, 3), price = c(10, 20), fee = 0, event_seq = 1:2,
      cash_delta = -c(2 * 10, 3 * 20), position_delta = c(2, 3))
    events <- do.call(rbind, c(list(buys), Map(disposition, list(...), seq_along(list(...)) + 2L)))
    tryCatch(ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(events, c("AAA", "BBB"))),
             error = identity)
  }
  # AAA's 2 at 10 disposed at 12 realize 2 x (12 - 10) = 4.
  witnessed <- list(id = "AAA", before = 2, quantity = 2, mark = 12, pnl = 4, day = 1)
  expect_identical(replay(witnessed)$realized_delta[[3L]], 4)
  wrong_witness <- utils::modifyList(witnessed, list(pnl = 999))
  # BBB's disposition states a quantity of 2.5 for a position of 2.
  wrong_quantity <- list(id = "BBB", before = 2, quantity = 2.5, mark = 25, pnl = 10, day = 1)
  witness_message <- "DISPOSITION realized model PnL does not match canonical FIFO realization."
  quantity_message <- "DISPOSITION lot metadata is malformed."
  expect_refusal <- function(refused, message) {
    expect_s3_class(refused, "ledgr_invalid_ledger_meta")
    expect_identical(if (inherits(refused, "error")) conditionMessage(refused) else "<replayed>", message)
  }
  expect_refusal(replay(wrong_witness), witness_message)
  expect_refusal(replay(wrong_quantity), quantity_message)
  # The earlier event refuses first, in either order and across days.
  expect_refusal(replay(wrong_witness, wrong_quantity), witness_message)
  expect_refusal(replay(wrong_witness, utils::modifyList(wrong_quantity, list(day = 2))), witness_message)
  expect_refusal(replay(wrong_quantity, wrong_witness), quantity_message)
})

test_that("an overflowing dividend, sale or valuation refuses where the pin refused it, keeping only the opening row", {
  # s4_cash_overflow: the dividend's cash is not finite when P1 accepts it.
  # ovf_sell_1.9: 1e308 sold at 1.9 has infinite proceeds at P4.
  # ovf_sell_10: 1e308 sold at 10 realizes 9 x 1e308 in the lot accounting.
  # ovf_hold_1.9: 1e308 held at 1.9 values to Inf; P5's reconciliation refuses.
  pin <- fixture_table("fold-carrier", "refused-runs.csv", numeric = "kept_events")
  for (i in seq_len(nrow(pin))) {
    got <- refused_run(pin$workload[[i]])
    expect_identical(c(paste(class(got$condition), collapse = "/"), conditionMessage(got$condition)),
                     c(pin$class[[i]], pin$message[[i]]), label = pin$workload[[i]])
    expect_identical(got$status, pin$status[[i]], label = pin$workload[[i]])
    expect_equal(got$kept_events, pin$kept_events[[i]], tolerance = 0, label = pin$workload[[i]])
  }
})

test_that("a sweep candidate refuses the same overflows as the run, also under spot_fifo", {
  pin <- fixture_table("fold-carrier", "refused-runs.csv")
  for (workload in c("s4_cash_overflow", "ovf_hold_1.9", "ovf_sell_1.9", "ovf_sell_10")) {
    want <- pin[pin$workload == workload, ]
    got <- refused_run(workload, sweep = TRUE)
    expect_identical(c(got$status, got$class, got$message),
                     c("FAILED", sub("/.*", "", want$class), want$message), label = workload)
  }
  # spot_fifo sweeps take fixed baskets only: 1e308 S at basis 1 sold at 10
  # on a fixed basket, on both accounting paths.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(S = rep(10, 4))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = 1)))
  for (model in list(NULL, "spot_fifo")) {
    row <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())), seed = 1L,
                              compiled_accounting_model = model)
    expect_identical(c(row$status, row$error_class, row$error_msg),
                     c("FAILED", "ledgr_invalid_lot_fill", "Invalid fill input for lot accounting."))
  }
})

test_that("stored accounting refuses non-increasing sequences and backwards time across fetched blocks", {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC")
  rows <- ledgr:::ledgr_accounting_rows(event_id = c("buy", "sell"), run_id = "ordered",
    ts_utc = at + c(0, 86400), event_type = "FILL", instrument_id = "AAA", side = c("BUY", "SELL"),
    qty = 1, price = c(10, 12), fee = 0, cash_delta = c(-10, 12), position_delta = c(1, -1), event_seq = 1:2)
  for (seq in list(c(1L, 1L), c(2L, 1L))) {
    corrupt <- rows
    corrupt$event_seq <- seq
    expect_error(ledgr:::ledgr_prepare_accounting_events(corrupt, "AAA"), class = "ledgr_invalid_accounting_event")
  }
  corrupt <- rows
  corrupt$ts_utc <- rev(rows$ts_utc)
  expect_error(ledgr:::ledgr_prepare_accounting_events(corrupt, "AAA"), class = "ledgr_invalid_accounting_event")
  first <- ledgr:::ledgr_prepare_accounting_events(rows[1L, ], "AAA")
  opening <- ledgr:::ledgr_replay_accounting_events(first, initial_cash = 100)
  next_block <- function(x) ledgr:::ledgr_prepare_accounting_events(x, "AAA", prior_event_seq = 1L, prior_ts_utc = at)
  replay <- ledgr:::ledgr_replay_accounting_events(next_block(rows[2L, ]), initial_cash = opening$cash,
    initial_positions = opening$positions, lot_state = opening$lot_state)
  expect_identical(replay$cash, 102)
  expect_identical(unname(replay$positions), 0)
  corrupt <- rows[2L, ]
  corrupt$event_seq <- 1L
  expect_error(next_block(corrupt), class = "ledgr_invalid_accounting_event")
  corrupt <- rows[2L, ]
  corrupt$ts_utc <- at - 1
  expect_error(next_block(corrupt), class = "ledgr_invalid_accounting_event")
  # Equal timestamps are legal for successive events on the same pulse.
  corrupt$ts_utc <- at
  expect_no_error(next_block(corrupt))
})

test_that("a batch refuses at its earliest failing fill, a corrupt book refuses its applied rows, and nothing opens through a lot", {
  input <- c("ledgr_invalid_lot_fill", "Invalid fill input for lot accounting.")
  applied <- c("ledgr_lot_state_invariant", "Invalid applied lot rows.")
  through <- c("ledgr_lot_state_invariant", "Lot accounting cannot open through an unconsumed opposing lot.")
  refusal <- function(expr) {
    e <- tryCatch(expr, error = identity)
    if (inherits(e, "error")) c(class(e)[[1L]], conditionMessage(e)) else "none"
  }
  # Three buys at 10 on an empty book: the batch's refusal is that of the
  # first row that fails when the rows are applied one at a time.
  empty3 <- ledgr:::ledgr_lot_book(3L)
  first_failure <- function(qty, fee) {
    fills <- list(k = 1:3, pos = 1:3, side = rep(1L, 3L), qty = qty, price = rep(10, 3L), fee = fee)
    out <- tryCatch(ledgr:::ledgr_lot_fill(empty3, fills$pos, fills$side, fills$qty, fills$price, fills$fee),
                    error = identity)
    if (!inherits(out, "error")) return("none")
    found <- ledgr:::ledgr_lot_first_failure(empty3, fills, out)
    c(found$row, refusal(stop(found$error)))
  }
  # Row 1's basis overflows (1e308 x 10) before row 2's NaN fee.
  expect_identical(first_failure(c(1e308, 1, 1), c(0, NaN, 0)), c("1", input))
  # Row 2's NaN fee before row 3's overflow.
  expect_identical(first_failure(c(1, 1, 1e308), c(0, NaN, 0)), c("2", input))
  expect_identical(first_failure(c(1, 2, 3), c(0, 0.5, 1)), "none")
  # A live lot without a price, or an infinite total: the book is corrupt.
  corrupt <- utils::modifyList(ledgr:::ledgr_lot_book(2L), list(capacity = c(1L, 0L), offset = c(0L, 1L),
    tail = c(1L, 0L), lot_qty = -1, lot_price = NA_real_, net_by_inst = c(-1, 0), cost_basis_by_inst = c(-1, 0),
    total_cost_basis = -1))
  expect_identical(refusal(ledgr:::ledgr_lot_fill(corrupt, 1L, 1L, 1, 10)), applied)
  infinite <- utils::modifyList(ledgr:::ledgr_lot_book(2L), list(total_cost_basis = Inf))
  expect_identical(refusal(ledgr:::ledgr_lot_fill(infinite, 1L, 1L, 1, 10)), applied)
  # A live lot of zero on the other side cannot be opened through.
  zero <- utils::modifyList(ledgr:::ledgr_lot_book(2L), list(capacity = c(1L, 0L), offset = c(0L, 1L),
    tail = c(1L, 0L), lot_qty = 0, lot_price = 1))
  expect_identical(refusal(ledgr:::ledgr_lot_fill(zero, 1L, 1L, 1e308, 10)), through)
})

test_that("a terminal disposition may close lots at a price of zero, never at a negative price", {
  book <- ledgr:::ledgr_lot_opening(ledgr:::ledgr_lot_book(1L), 1L, 4, 25)$book
  written_off <- ledgr:::ledgr_lot_disposition(book, 1L, -1L, 4, 0)
  expect_identical(written_off$book$net_by_inst, 0)
  expect_identical(written_off$applied$realized_close, 4 * (0 - 25))
  refused <- tryCatch(ledgr:::ledgr_lot_disposition(book, 1L, -1L, 4, -1), error = identity)
  expect_s3_class(refused, "ledgr_invalid_lot_fill")
  expect_identical(book$net_by_inst, 4)
})

test_that("a declared-session fill at the next session's opening is recorded at that session's close and first valued there", {
  # AAA on three sessions (open 10 + k, close 10.5 + k); one bought at the
  # first close fills at the second session's 09:30 opening of 12.
  days <- as.Date("2024-01-02") + 0:2
  k <- seq_along(days)
  bars <- data.frame(ts_utc = as.POSIXct(paste(days, "16:00:00"), tz = "UTC"), instrument_id = "AAA", open = 10 + k,
                     high = 11 + k, low = 9 + k, close = 10.5 + k, volume = 1000)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"),
    facts = ledgr::ledgr_facts(session_facts(days)), price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (substr(ctx$ts_utc, 1L, 10L) == "2024-01-02") targets[["AAA"]] <- 1
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "session-fill")
  on.exit(close(bt), add = TRUE)
  run <- run_tables(bt)
  expect_identical(format(run$fills$ts_utc, "%Y-%m-%d %H:%M", tz = "UTC"), "2024-01-03 09:30")
  expect_identical(format(run$fills$recording_pulse_ts_utc, "%Y-%m-%d %H:%M", tz = "UTC"), "2024-01-03 16:00")
  expect_identical(run$fills$price, 12)
  # The deciding pulse holds nothing; the next pulse's row holds the fill.
  expect_identical(run$equity$cash, c(1000, 1000 - 12, 1000 - 12))
  expect_identical(run$equity$positions_value, c(0, 12.5, 13.5))
})
