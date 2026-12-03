# Fold accounting.
# contracts.md#contract-execution-accounting-events
# contracts.md#contract-execution-cost-model (arithmetic)
# contracts.md#contract-execution-fills-and-lots
# contracts.md#contract-execution-decision-and-fill-contexts (next-open fills)
# contracts.md#contract-execution-fold-carrier (opening book and stored P&L)
# contracts.md#contract-persistence-fold-evidence (a rerun of a failed attempt)
#
# Independent references: the pin's recorded outcomes in fixtures/fold-accounting/
# and fixtures/accounting/ (the old engine at 7f65733f; PROVENANCE.md there),
# and hand arithmetic written beside each assertion.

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
  expect_gt(nrow(pick(run$diagnostics, at)), 0L)
  expect_identical(pick(halved$diagnostics, at, c("price", "detail_json")),
                   pick(run$diagnostics, at, c("price", "detail_json")))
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

test_that("a notional fee is charged on the spread-adjusted price before the price is rounded", {
  # BUY 3 at 100.123456789 under 7 bps of spread (half on each side) and a
  # 10 bps notional fee, prices rounded to two digits.
  resolve <- ledgr:::ledgr_cost_resolver_from_model(
    ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(7), ledgr::ledgr_cost_notional_bps_fee(10)),
    price_round_digits = 2L)
  fill <- resolve(1L, 3, 100.123456789)
  adjusted <- 100.123456789 * (1 + 7 / 20000)
  expect_equal(fill$price, round(adjusted, 2), tolerance = 0)
  expect_equal(fill$fee, 3 * adjusted * 10 / 10000, tolerance = 0)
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
  # Half the spread is added to a buy's open, rounded to eight digits.
  price <- round(c(101, 52) * (1 + 7 / 20000), 8)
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
      if (identical(name, "ledger_events") && any(value$event_type == "FILL")) {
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
