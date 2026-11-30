# Pin reference values for test-fold-accounting-replay.R
# (fixtures/fold-accounting-replay/), sourced by tools/extract-pin-reference.R,
# which provides the verified readers, fmt() and write().

# The fill and opening streams of dev/lean_core/parity/fifo_streams.R that
# start from an empty book (reversal_fee_split, dust_snaps,
# long_opening_negative_basis), as the pin's capture recorded them: each
# row's resolved arguments, its applied close and open quantities, realized
# close and position after, and its leg fees.
fifo <- pin_fifo()
out <- list()
for (s in c("reversal_fee_split", "dust_snaps", "long_opening_negative_basis")) {
  for (i in seq_along(fifo$streams[[s]]$steps)) {
    st <- fifo$streams[[s]]$steps[[i]]
    n <- length(st$args$pos)
    fill <- identical(st$op, "fill")
    legs <- if (fill) st$legs else list(close = rep(0, n), open = rep(0, n))
    a <- st$outcome$applied
    out[[length(out) + 1L]] <- data.frame(stream = s, step = i, row = seq_len(n), op = st$op,
      pos = as.character(st$args$pos), side = if (fill) as.character(rep_len(st$args$side, n)) else NA_character_,
      qty = fmt(rep_len(st$args$qty, n)), price = fmt(rep_len(st$args$price, n)),
      fee = if (fill) fmt(rep_len(st$args$fee, n)) else "0",
      position_after = fmt(a$position_after), close_qty = fmt(a$close_qty), open_qty = fmt(a$open_qty),
      realized_close = fmt(a$realized_close), leg_close_fee = fmt(legs$close), leg_open_fee = fmt(legs$open),
      stringsAsFactors = FALSE)
  }
}
write(do.call(rbind, out), "reader-streams.csv")
# The pin's recorded refusals (dev/test_cut/pin_refusals/fold-accounting-replay.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("fold-accounting-replay"), "refusals.csv")
