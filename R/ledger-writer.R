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

# The fill input of a publication boundary: a typed fill group (its
# publication columns and computed effects) and distinct row indexes within
# it, published as one block.
ledgr_fill_input_check <- function(fill, i) {
  columns <- c("side", "qty", "price", "fee", "cash_delta", "position_delta", "exec_ts")
  n <- if (is.list(fill)) length(fill$qty) else NA_integer_
  ok <- is.list(fill) && !is.data.frame(fill) && all(columns %in% names(fill)) &&
    all(lengths(fill[columns]) == n) && is.integer(fill$side) &&
    all(vapply(fill[columns[-1L]], is.double, logical(1))) &&
    is.numeric(i) && length(i) >= 1L && !anyNA(i) && all(i >= 1 & i <= n & i %% 1 == 0) &&
    !anyDuplicated(i)
  if (!isTRUE(ok)) {
    rlang::abort("`fill` must be a typed fill group with row `i`.", class = "ledgr_invalid_fill_intent")
  }
  invisible(TRUE)
}
