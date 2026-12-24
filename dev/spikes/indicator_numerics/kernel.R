# Dev fork. Only the finite segments and explicit parameters used here.
backend <- ledgr:::ledgr_ttr_raw_call

constant <- function(x, n) {
  i <- seq_along(x)
  i - cummax(i * c(TRUE, diff(x) != 0)) + 1L >= n
}

# One independent column per window. Bound temporary storage by batching.
local_mean <- function(x, n) {
  y <- rep(NA_real_, length(x))
  if (length(x) < n) return(y)
  size <- max(1L, floor(65536 / n))
  for (start in seq(n, length(x), by = size)) {
    ends <- start:min(length(x), start + size - 1L)
    idx <- outer(seq_len(n) - n, ends, "+")
    y[ends] <- colMeans(matrix(x[idx], nrow = n))
  }
  same <- constant(x, n)
  y[same] <- x[same]
  y
}

fork <- function(method) {
  force(method)
  function(bars, params, ttr_fn = NULL, x = NULL) {
    fn <- params$ttr_fn
    a <- params$args
    if (method == "current" || !fn %in% c("SMA", "runMean", "ATR", "MACD") ||
        (fn %in% c("ATR", "MACD") && !identical(a$maType, "SMA")) ||
        isTRUE(a$cumulative)) return(backend(bars, params, ttr_fn, x))
    if (is.null(x)) x <- ledgr:::ledgr_ttr_build_input(bars, params$input)
    if (method == "selective") {
      out <- backend(bars, params, ttr_fn, x)
      if (fn == "ATR") {
        out[c(FALSE, constant(x[, "Close"], a$n + 1)[-1]) &
              constant(x[, "High"] - x[, "Low"], a$n) & x[, "High"] == x[, "Low"], "atr"] <- 0
      } else if (fn == "MACD") {
        out[constant(x, max(a$nSlow, a$nFast) + a$nSig - 1), ] <- 0
      } else {
        same <- constant(x, a$n)
        out[same] <- x[same]
      }
      return(out)
    }
    if (fn == "ATR") {
      m <- TTR::TR(x)
      return(cbind(tr = m[, 1], atr = c(NA_real_, local_mean(m[-1, 1], a$n)), m[, 2:3]))
    }
    if (fn == "MACD") {
      fast <- local_mean(x, a$nFast)
      slow <- local_mean(x, a$nSlow)
      line <- if (identical(a$percent, FALSE)) fast - slow else 100 * (fast / slow - 1)
      skip <- max(a$nFast, a$nSlow) - 1L
      signal <- c(rep(NA_real_, skip), local_mean(line[seq_along(line) > skip], a$nSig))
      return(cbind(macd = line, signal = signal))
    }
    local_mean(x, a$n)
  }
}
