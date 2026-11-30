# Refusals of test-fold-accounting-replay.R recorded from the pin
# (capture.R): one stored ledger row made malformed in one field refuses in
# the accounting preparer (ledgr_prepare_accounting_events, LTB-0722). The
# rows are an opening of 10 AAA and a sale of 15 at 120 with a fee of 5.
replay_rows <- function() {
  ledgr:::ledgr_accounting_rows(event_id = c("e1", "e2"), run_id = "r",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:1, event_type = c("CASHFLOW", "FILL"), instrument_id = "AAA",
    side = c(NA, "SELL"), qty = c(10, 15), price = c(100, 120), fee = c(0, 5), event_seq = 1:2,
    cash_delta = c(0, 1795), position_delta = c(10, -15), source = c("opening_position", NA))
}
replay_malformed <- function(i, column, value) {
  row <- replay_rows()[i, , drop = FALSE]
  row[[column]] <- value
  ledgr:::ledgr_prepare_accounting_events(row)
}

cases <- list(
  unknown_type = function() replay_malformed(2L, "event_type", "FEE"),
  unknown_side = function() replay_malformed(2L, "side", "SHORT"),
  zero_qty = function() replay_malformed(2L, "qty", 0),
  zero_price = function() replay_malformed(2L, "price", 0),
  negative_fee = function() replay_malformed(2L, "fee", -1),
  opening_moves_other_qty = function() replay_malformed(1L, "position_delta", 1)
)
