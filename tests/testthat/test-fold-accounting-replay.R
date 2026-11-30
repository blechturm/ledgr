# Accounting replay of stored ledger events: the one preparer and typed
# replay behind the stored fills reader, and the reader's leg projection
# (contracts.md#contract-result-fills-and-sweep-restoration,
# contracts.md#contract-execution-accounting-events).
#
# Reference: the pin's recorded lot effects and leg fees (fixtures/fold-accounting-replay/,
# PROVENANCE.md there), read back through a stored ledger, exactly.
# Invariant: none beyond the shared checker, which runs on the reference runs
# of the fold files (fee reconciliation between ledger and fills legs).
# Negative: malformed stored rows refuse with the pin's recorded class chain
# and message (fixtures/fold-accounting-replay/refusals.csv).
#
# Not tested here: the lot kernel itself (test-fold-accounting.R,
# test-fold-carrier.R), the chunked reader's 50,002-row fetch boundary (a
# heavy protocol), and result printing.

# Stored ledger rows for the recorded streams: one run per stream, instrument
# I<pos>, one event per recorded row in step order; openings as opening
# CASHFLOW rows at their basis.
replay_ledger <- function(streams) {
  out <- list()
  for (s in unique(streams$stream)) {
    x <- streams[streams$stream == s, ]
    n <- nrow(x)
    fill <- x$op == "fill"
    qty <- as.numeric(x$qty)
    side <- ifelse(fill, ifelse(x$side == "1", "BUY", "SELL"), NA_character_)
    effects <- ledgr_test_fill_effects(side, qty, as.numeric(x$price), as.numeric(x$fee))
    out[[s]] <- ledgr:::ledgr_accounting_rows(event_id = sprintf("%s_%04d", s, seq_len(n)), run_id = s,
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + seq_len(n), event_type = ifelse(fill, "FILL", "CASHFLOW"),
      instrument_id = paste0("I", x$pos), side = side, qty = qty, price = as.numeric(x$price), fee = as.numeric(x$fee),
      event_seq = seq_len(n), cash_delta = ifelse(fill, effects$cash_delta, 0),
      position_delta = ifelse(fill, effects$position_delta, qty),
      source = ifelse(fill, NA_character_, "opening_position"))
  }
  out
}

testthat::test_that("the stored fills reader projects the pin's recorded closes, opens, realized P&L and leg fees", {
  ledgr_test_claim("LCL-0721", block = "LTB-0721", rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
                   faults = c("swapped_fee_split", "simple_admits_over", "simple_close_sign"))
  streams <- ledgr_test_frozen("fold-accounting-replay", "reader-streams.csv")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  for (rows in replay_ledger(streams)) DBI::dbAppendTable(test_con$con, "ledger_events", rows)
  for (s in unique(streams$stream)) {
    x <- streams[streams$stream == s & streams$op == "fill", ]
    seq <- which(streams$op[streams$stream == s] == "fill")
    # Per recorded fill: a CLOSE leg for its closed quantity (its close fee,
    # its realized close), then an OPEN leg for its opened quantity (its open
    # fee, nothing realized).
    leg <- function(action, qty, fee, pnl) {
      keep <- as.numeric(qty) > 0
      data.frame(event_seq = as.character(seq[keep]), instrument_id = paste0("I", x$pos[keep]),
                 side = ifelse(x$side[keep] == "1", "BUY", "SELL"), action = action, qty = qty[keep], price = x$price[keep],
                 fee = fee[keep], realized_pnl = pnl[keep], stringsAsFactors = FALSE)
    }
    expected <- rbind(leg("CLOSE", x$close_qty, x$leg_close_fee, x$realized_close),
                      leg("OPEN", x$open_qty, x$leg_open_fee, rep("0", nrow(x))))
    expected <- expected[order(as.integer(expected$event_seq), expected$action, method = "radix"), ]
    rownames(expected) <- NULL
    bt <- ledgr:::new_ledgr_backtest(run_id = s, db_path = test_con$db_path, config = list(data = list(snapshot_id = s)))
    got <- as.data.frame(ledgr::ledgr_run_fills(bt))
    close(bt)
    # The reader's own order: events in sequence, a reversal's CLOSE leg
    # before its OPEN leg.
    testthat::expect_identical(ledgr_test_canonical(got, names(expected)), expected, label = s)
  }
})

testthat::test_that("the one preparer gives memory and table rows one block and refuses malformed stored rows", {
  ledgr_test_claim("LCL-0722", block = "LTB-0722", rule = "contract-execution-accounting-events", kind = "negative")
  rows <- ledgr:::ledgr_accounting_rows(event_id = paste0("e", 1:4), run_id = "r",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:3, event_type = c("CASHFLOW", "FILL", "FILL", "CASHFLOW"),
    instrument_id = "AAA", side = c(NA, "SELL", "BUY", NA), qty = c(10, 15, 5, NA), price = c(100, 120, 110, NA),
    fee = c(0, 5, 1, 0), event_seq = 1:4, cash_delta = c(0, 1795, -551, 500), position_delta = c(10, -15, 5, 0),
    source = c("opening_position", NA, NA, "corporate_action_cash"), source_fact_id = c(NA, NA, NA, "fact-cash-1"),
    entitled_quantity = c(NA, NA, NA, 10), gross_cash_per_parent_unit = c(NA, NA, NA, 50),
    amount_policy_id = c(NA, NA, NA, "cash_amount.v002"), posting_policy_id = c(NA, NA, NA, "cash_posting.v002"),
    late_arrival = c(NA, NA, NA, FALSE), affected_marked_exposure = c(NA, NA, NA, 0))
  prepare <- ledgr:::ledgr_prepare_accounting_events
  testthat::expect_identical(prepare(tibble::as_tibble(rows), "AAA"), prepare(rows, "AAA"))
  # Openings of any basis sign are openings (operation 3).
  for (basis in c(0, -5)) {
    testthat::expect_identical(prepare(within(rows[1L, ], {
      qty <- 1
      price <- basis
      position_delta <- 1
    }))$operation, 3L)
  }
  # One row of an opening of 10 and a sale of 15 at 120 (fee 5), made
  # malformed in one field, refuses with the pin's recorded class chain and
  # message (dev/test_cut/pin_refusals/fold-accounting-replay.R builds the same rows).
  malformed <- function(i, column, value) {
    row <- ledgr:::ledgr_accounting_rows(event_id = c("e1", "e2"), run_id = "r",
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:1, event_type = c("CASHFLOW", "FILL"), instrument_id = "AAA",
      side = c(NA, "SELL"), qty = c(10, 15), price = c(100, 120), fee = c(0, 5), event_seq = 1:2,
      cash_delta = c(0, 1795), position_delta = c(10, -15), source = c("opening_position", NA))[i, , drop = FALSE]
    row[[column]] <- value
    prepare(row)
  }
  ledgr_test_expect_refusal("fold-accounting-replay", "unknown_type", malformed(2L, "event_type", "FEE"))
  ledgr_test_expect_refusal("fold-accounting-replay", "unknown_side", malformed(2L, "side", "SHORT"))
  ledgr_test_expect_refusal("fold-accounting-replay", "zero_qty", malformed(2L, "qty", 0))
  ledgr_test_expect_refusal("fold-accounting-replay", "zero_price", malformed(2L, "price", 0))
  ledgr_test_expect_refusal("fold-accounting-replay", "negative_fee", malformed(2L, "fee", -1))
  ledgr_test_expect_refusal("fold-accounting-replay", "opening_moves_other_qty", malformed(1L, "position_delta", 1))
  # Replay projects positions forward across pulses: an alternating ladder
  # holds one unit after every buy and none after every sell.
  ladder <- ledgr_test_complete_fill_rows(data.frame(event_id = paste0("l", 1:200), run_id = "ladder",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1:200, event_type = "FILL", instrument_id = "AAA",
    side = rep(c("BUY", "SELL"), 100), qty = 1, price = 10, fee = 0, event_seq = 1:200, stringsAsFactors = FALSE))
  replay <- ledgr:::ledgr_replay_accounting_events(prepare(ladder, "AAA"), initial_cash = 1000)
  projected <- ledgr:::ledgr_accounting_positions_at_pulses(replay, as.POSIXct("2020-01-01", tz = "UTC") + 1:200, "AAA")
  testthat::expect_identical(as.numeric(projected), rep(c(1, 0), 100))
})

testthat::test_that("the stored fills reader returns the full fills schema eagerly for an empty run", {
  ledgr_test_claim("LCL-0723", block = "LTB-0723", rule = "contract-result-fills-and-sweep-restoration", kind = "negative")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  read <- function(run_id) {
    bt <- ledgr:::new_ledgr_backtest(run_id = run_id, db_path = test_con$db_path, config = list(data = list(snapshot_id = run_id)))
    on.exit(close(bt), add = TRUE)
    ledgr::ledgr_run_fills(bt)
  }
  DBI::dbAppendTable(test_con$con, "ledger_events", ledgr_test_complete_fill_rows(data.frame(event_id = "f1",
    run_id = "one", ts_utc = as.POSIXct("2020-01-01", tz = "UTC"), event_type = "FILL", instrument_id = "AAA", side = "BUY",
    qty = 1, price = 100, fee = 0, event_seq = 1L, stringsAsFactors = FALSE)))
  one <- read("one")
  empty <- read("none")
  testthat::expect_s3_class(empty, "tbl_df")
  testthat::expect_identical(nrow(empty), 0L)
  testthat::expect_identical(lapply(empty, class), lapply(one, class))
  testthat::expect_identical(formals(ledgr::ledgr_run_fills), as.pairlist(alist(bt = )))
})
