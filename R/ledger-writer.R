# The one computation of fill publication effects: cash and position deltas
# (fold-phase synthesis Section 11, R3; typed-fold-carrier synthesis 3.3;
# contract-execution-accounting-events). P3 calls it once per pulse on the
# batch of resolved fills (`side` +1 buy, -1 sell); the typed plan carries
# the results, and affordability, fold cash, the reconciliation sums and
# every publication sink reuse them. No sink recomputes them.
ledgr_fill_publication_deltas <- function(side, qty, fill_price, fee) {
  qty <- as.numeric(qty)
  price <- as.numeric(fill_price)
  fee <- as.numeric(fee)
  buy <- side > 0L
  cash_delta <- +(qty * price - fee)
  cash_delta[buy] <- -(qty[buy] * price[buy] + fee[buy])
  position_delta <- -qty
  position_delta[buy] <- qty[buy]
  list(cash_delta = cash_delta, position_delta = position_delta)
}

# The reader boundary validates published effects against the same formula
# without becoming another P3 computation site. This binding is refreshed
# from ledgr_fill_publication_deltas() whenever the namespace is loaded.
.ledgr_fill_publication_formula <- ledgr_fill_publication_deltas

# Write one already-validated publication row. The output handler constructs
# and validates the publication block once; db_live uses this boundary so it
# does not rebuild the same metadata and publication columns per fill.
ledgr_write_fill_publication_row <- function(con, publication, row, use_transaction = TRUE) {
  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  if (!is.logical(use_transaction) || length(use_transaction) != 1L || is.na(use_transaction)) {
    rlang::abort("`use_transaction` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }
  n <- length(publication$event_seq)
  if (!is.numeric(row) || length(row) != 1L || is.na(row) ||
      row < 1L || row > n || row %% 1 != 0) {
    rlang::abort("`row` must identify one publication row.", class = "ledgr_invalid_args")
  }
  row <- as.integer(row)
  run_id <- publication$run_id[[row]]
  run_exists <- DBI::dbGetQuery(
    con,
    "SELECT COUNT(*) AS n FROM runs WHERE run_id = ?",
    params = list(run_id)
  )$n[[1L]] > 0
  if (!isTRUE(run_exists)) {
    rlang::abort(sprintf("run_id not found in runs table: %s", run_id), class = "ledgr_invalid_args")
  }

  do_write <- function() {
    columns <- ledgr_accounting_event_columns()
    values <- lapply(columns, function(name) publication[[name]][[row]])
    names(values) <- columns
    values$ts_utc <- as.POSIXct(values$ts_utc, tz = "UTC")
    values$mark_source_ts_utc <- as.POSIXct(values$mark_source_ts_utc, tz = "UTC")
    DBI::dbExecute(
      con,
      sprintf(
        "INSERT INTO ledger_events (%s) VALUES (%s)",
        paste(columns, collapse = ", "),
        paste(rep("?", length(columns)), collapse = ", ")
      ),
      params = unname(values)
    )
    structure(
      list(
        status = "WROTE",
        event_id = publication$event_id[[row]],
        event_seq = publication$event_seq[[row]],
        next_event_seq = publication$event_seq[[row]] + 1L,
        cash_delta = publication$cash_delta[[row]],
        position_delta = publication$position_delta[[row]]
      ),
      class = "ledgr_ledger_write_result"
    )
  }
  if (isTRUE(use_transaction)) DBI::dbWithTransaction(con, do_write()) else do_write()
}


# The fill input of a publication boundary: a typed fill group (its
# publication columns and computed effects) and distinct row indexes within
# it: a block for the buffered and memory sinks, one row (`single`) for the
# db_live writer.
ledgr_fill_input_check <- function(fill, i, single = FALSE) {
  columns <- c("side", "qty", "price", "fee", "cash_delta", "position_delta", "exec_ts")
  n <- if (is.list(fill)) length(fill$qty) else NA_integer_
  ok <- is.list(fill) && !is.data.frame(fill) && all(columns %in% names(fill)) &&
    all(lengths(fill[columns]) == n) && is.integer(fill$side) &&
    all(vapply(fill[columns[-1L]], is.double, logical(1))) &&
    is.numeric(i) && length(i) >= 1L && !anyNA(i) && all(i >= 1 & i <= n & i %% 1 == 0) &&
    !anyDuplicated(i) && (!single || length(i) == 1L)
  if (!isTRUE(ok)) {
    rlang::abort("`fill` must be a typed fill group with row `i`.", class = "ledgr_invalid_fill_intent")
  }
  invisible(TRUE)
}
