# Rscript --vanilla dev/spikes/indicator_numerics/probe.R [output.csv]
library(ledgr)
stopifnot(requireNamespace("TTR", quietly = TRUE))
message(R.version.string, ", ledgr ", packageVersion("ledgr"), ", TTR ", packageVersion("TTR"))
# Use the adapter test fixture without evaluating its tests.
root <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
fixture <- parse(file.path(root, "../../../tests/testthat/test-context-ttr-adapter.R"))
eval(fixture[[which(vapply(fixture, function(x) is.call(x) &&
  identical(x[[1]], quote(`<-`)) && identical(x[[2]], quote(ttr_bars)), logical(1)))]])
prices <- function(x, flat = FALSE) {
  d <- ttr_bars(length(x))
  d$open <- d$close <- x
  d$high <- x + !flat
  d$low <- x - !flat
  d$volume <- 1000
  d
}
fmt <- function(x) sprintf("%.17g", x)
observe <- function(bars, tag, def, rule = "flat") {
  # Compare scalar, raw series and actual strategy input separately.
  w <- def$requires_bars
  window <- bars[(61L - w):60L, ]
  cell <- function(expr) tryCatch(fmt(expr), error = function(e) class(e)[1])
  scalar <- cell(if (length(formals(def$fn)) == 1L) def$fn(window) else def$fn(window, def$params))
  raw <- cell(def$series_fn(bars, def$params)[60])
  strategy <- function(ctx, params) {
    y <- ctx$flat()
    if (ctx$ts_utc == "2020-02-29T00:00:00Z") {
      z <- ctx[[params$id]][["AAA"]]
      signalCondition(structure(list(value = z), class = c("probe_value", "condition")))
      if (isTRUE(switch(params$rule, above = z > 50, below = z < 20, positive = z > 0,
                        low = z < 5, cross = ctx$close[[1]] > z, flat = FALSE))) y[] <- 1
    }
    y
  }
  s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, strategy, features = list(def), opening = ledgr_opening(10000),
                         cost_model = ledgr_cost_zero(), history_policy = ledgr_history_policy(output_carry = NULL))
  seen <- new.env()
  seen$value <- "unseen"
  bt <- withCallingHandlers(tryCatch(ledgr_run(ex, params = list(id = def$id, rule = rule),
                                               run_id = "probe"), error = identity),
                           probe_value = function(e) seen$value <- fmt(e$value))
  failed <- inherits(bt, "error")
  if (!failed) on.exit(close(bt), add = TRUE, after = FALSE)
  data.frame(case = tag, id = def$id, width = w, scalar, raw, pulse = seen$value, rule,
             fills = if (failed) NA_integer_ else nrow(ledgr_run_fills(bt)),
             status = if (failed) class(bt)[1] else "ran")
}
ttr <- function(fn, input = "close", ...) ledgr_ind_ttr(fn, input, ...)
if (sys.nframe() == 0L) {
rows <- list()
add <- function(...) rows[[length(rows) + 1L]] <<- observe(...)
a <- ttr_bars()
a[41:60, c("open", "high", "low", "close")] <- a$close[40]
a$volume[41:60] <- 0
b <- a
set.seed(1)
b$volume[1:39] <- round(runif(39, 900, 1040), 4)
stopifnot(identical(a[40:80, ], b[40:80, ]))
cmf <- ttr("CMF", input = "hlcv", n = 20)
add(a, "quiet_a", cmf, "positive")
add(b, "quiet_b", cmf, "positive")
zero <- ttr_bars()
zero$volume <- 0
add(zero, "no_volume", cmf)
for (d in list(ttr("RSI", n = 14), ttr("RSI", n = 14, maType = "SMA"),
               ttr("CCI", "hlc", n = 20), ttr("CCI", "hlc", n = 20, maType = "EMA"),
               ttr("BBands", output = "pctB", n = 20), ttr("BBands", output = "pctB", n = 20, maType = "EMA"))) {
  add(prices(rep(100, 80), TRUE), "constant", d)
  add(a, "after_move", d)
}
set.seed(1)
x <- c(round(runif(39, 90, 110), 2), rep(c(100, 100.10), length.out = 21), rep(100, 20))
for (v in c(100.01, 100.04)) {
  x[39] <- v
  add(prices(x), paste0("bar39_", v), ledgr_ind_rsi(14), "above")
}
x[40:60] <- 100
add(prices(x), "flat_ema", ledgr_ind_ema(10), "cross")
add(prices(x), "flat_native", ledgr_ind_rsi(14))
for (seed in c(15, 8)) {
  d <- ttr_bars()
  d$volume <- round(d$volume)
  d[46:60, c("open","high","low","close","volume")] <- list(100,101,99,100,1000)
  set.seed(seed)
  d$volume[1:45] <- round(runif(45, 900, 1100))
  add(d, paste0("mfi_", seed), ttr("MFI", "hlcv", n = 14), "below")
}
macd <- function(output, fast = 12, slow = 26)
  ttr("MACD", output = output, nFast = fast, nSlow = slow, nSig = 9, maType = "SMA")
for (offset in c(0, 10)) {
  d <- ttr_bars()
  d[40, 3:6] <- d[40, 3:6] + offset
  add(d, paste0("bar40_add_", offset), macd("signal", 26, 12), "low")
}
for (constant in c(FALSE, TRUE)) for (seed in if (constant) c(18, 1) else c(2, 1)) {
  set.seed(seed)
  start <- round(runif(26, 4.25, 5.75) * 20, 4)
  mid <- if (constant) rep(100, 34) else c(rep(c(99, 101), 16), 100, 100)
  d <- prices(c(start, mid, rep(100, 20)), TRUE)
  d$high[1:26] <- round(start * 1.01, 4)
  d$low[1:26] <- round(start * .99, 4)
  if (constant) {
    for (ind in list(ttr("ATR", "hlc", "atr", n = 20, maType = "SMA"),
                     macd("macd"), macd("signal"), macd("histogram")))
      add(d, paste0("flat_", seed), ind)
  } else {
    for (ind in list(ttr("SMA", n = 20), ttr("runMean", n = 20), ledgr_ind_sma(20)))
      add(d, paste0("tie_", seed), ind, "cross")
    add(d, paste0("tie_", seed), ledgr_ind_returns(1))
  }
}
# Test the isolated reference itself when a constant is not binary-exact.
for (d in list(ttr("SMA", n = 20), ttr("runMean", n = 20),
               ledgr_ind_sma(20), ledgr_ind_ema(10), macd("macd"),
               macd("signal"), macd("histogram")))
  add(prices(rep(100.1, 80), TRUE), "decimal", d,
      if (startsWith(d$id, "ttr_macd")) "positive" else "cross")
# Challenge bounded declarations away from flat windows and zero volume.
# The 40 bars ending at the decision are identical. No segment breaks.
ordinary <- ttr_bars()
shifted <- ordinary
shifted[1:20, 3:6] <- shifted[1:20, 3:6] + 10
stopifnot(identical(ordinary[21:80, ], shifted[21:80, ]))
for (ind in list(ttr("SMA", n = 20), ttr("runMean", n = 20),
                 ttr("ATR", "hlc", "atr", n = 20, maType = "SMA"),
                 macd("macd"), macd("signal"), macd("histogram"),
                 ttr("RSI", n = 14, maType = "SMA"), ttr("CCI", "hlc", n = 20),
                 ttr("BBands", output = "pctB", n = 20), cmf, ttr("MFI", "hlcv", n = 14),
                 ledgr_ind_rsi(14), ledgr_ind_ema(10), ledgr_ind_sma(20), ledgr_ind_returns(1))) {
  add(ordinary, "ordinary", ind)
  add(shifted, "shifted", ind)
}
path <- commandArgs(TRUE)
write.csv(do.call(rbind, rows), if (length(path)) path[1] else stdout(), row.names = FALSE)
}
