# In-memory hydrated bars for substrate fixtures: the instruments x axis
# planes the substrate constructor takes after the switch (lean preparation,
# B H7), filled from a long bar frame exactly as the pin's
# ledgr_history_substrate_bar_matrices() filled them. Rows off the universe
# or the axis are dropped; a repeated instrument/session cell sets
# `duplicate`, which the constructor refuses with ledgr_history_duplicate_bar.
# The class is the hydrated-bars class of the switched package (here the
# candidate's "lean_bars"; Cut 28 renames it with the name map).
ledgr_test_hydrated_bars <- function(bars, instrument_ids, axis) {
  instrument_ids <- as.character(instrument_ids)
  axis <- as.POSIXct(axis, tz = "UTC")
  n <- length(instrument_ids)
  t <- length(axis)
  planes <- list(open = matrix(NA_real_, n, t), high = matrix(NA_real_, n, t),
                 low = matrix(NA_real_, n, t), close = matrix(NA_real_, n, t),
                 volume = matrix(NA_real_, n, t), observed = matrix(FALSE, n, t))
  duplicate <- FALSE
  fetched <- if (is.data.frame(bars)) nrow(bars) else 0L
  if (is.data.frame(bars) && nrow(bars) > 0L && t > 0L) {
    row <- match(as.character(bars$instrument_id), instrument_ids)
    col <- match(as.numeric(as.POSIXct(bars$ts_utc, tz = "UTC")), as.numeric(axis))
    keep <- !is.na(row) & !is.na(col)
    lin <- row[keep] + (col[keep] - 1L) * n
    duplicate <- anyDuplicated(lin) > 0L
    for (f in c("open", "high", "low", "close", "volume")) {
      if (f %in% names(bars)) planes[[f]][lin] <- as.numeric(bars[[f]][keep])
    }
    planes$observed[lin] <- TRUE
  }
  structure(list(planes = planes, duplicate = duplicate, fetched = fetched), class = "lean_bars")
}
