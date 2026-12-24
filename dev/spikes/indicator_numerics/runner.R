# Rscript --vanilla runner.R <scratch directory> [gut]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"))
source(file.path(here, "kernel.R"))
args <- commandArgs(TRUE)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
if ("gut" %in% args) local_mean <- function(x, n) as.numeric(TTR::SMA(x, n))

fixture <- function(seed, flat) {
  set.seed(seed)
  start <- round(runif(26, 4.25, 5.75) * 20, 4)
  mid <- if (flat) rep(100, 34) else c(rep(c(99, 101), 16), 100, 100)
  d <- prices(c(start, mid, rep(100, 20)), TRUE)
  d$high[1:26] <- round(start * 1.01, 4)
  d$low[1:26] <- round(start * .99, 4)
  d
}
cases <- list(ordinary = ttr_bars(), tie = fixture(2, FALSE),
              flat = fixture(18, TRUE), decimal = prices(rep(100.1, 80), TRUE))
other <- cases
other$ordinary[1:20, 3:6] <- other$ordinary[1:20, 3:6] + 10
other$tie <- fixture(1, FALSE)
other$flat <- fixture(1, TRUE)
other$decimal[1:26, 3:6] <- other$decimal[1:26, 3:6] + 0.125

defs <- list(sma = ttr("SMA", n = 20), runMean = ttr("runMean", n = 20),
             atr = ttr("ATR", "hlc", "atr", n = 20, maType = "SMA"))
for (out in c("macd", "signal", "histogram"))
  defs[[out]] <- ttr("MACD", output = out, nFast = 12, nSlow = 26, nSig = 9, maType = "SMA")

# Independent scalar arithmetic on exactly the admitted observations.
reference <- function(d, component) {
  x <- d$close
  if (component %in% c("sma", "runMean")) return(mean(x))
  if (component == "atr") {
    prev <- head(x, -1)
    return(mean(pmax(d$high[-1], prev) - pmin(d$low[-1], prev)))
  }
  lines <- vapply(26:34, function(i)
    100 * (mean(x[(i - 11):i]) / mean(x[(i - 25):i]) - 1), numeric(1))
  switch(component, macd = lines[9], signal = mean(lines), histogram = lines[9] - mean(lines))
}
value <- function(f, d, def) {
  p <- def$params
  as.numeric(ledgr:::ledgr_ttr_select_output(f(d, p), p$output, p$ttr_fn))
}
rows <- runs <- list()
for (method in c("current", "selective", "local")) {
  fun <- fork(method)
  assignInNamespace("ledgr_ttr_raw_call", fun, ns = "ledgr")
  for (tag in names(cases)) for (component in names(defs)) {
    def <- defs[[component]]
    w <- def$requires_bars
    a <- cases[[tag]]
    b <- other[[tag]]
    original <- value(fun, a, def)
    changed <- value(fun, b, def)
    for (i in if (tag == "ordinary") 60:80 else 60L) {
      at <- (i - w + 1L):i
      d <- a[at, ]
      stopifnot(identical(d, b[at, ]))
      isolated <- value(fun, d, def)[w]
      before <- value(fun, a[seq_len(i), ], def)[i]
      scalar <- reference(d, component)
      rows[[length(rows) + 1L]] <- data.frame(
        method, tag, component, bar = i, series = fmt(original[i]), changed = fmt(changed[i]),
        isolated = fmt(isolated), ttr_window = fmt(value(backend, d, def)[w]), scalar = fmt(scalar),
        prefix_ok = identical(original[i], changed[i]), deletion_ok = identical(original[i], isolated),
        future_ok = identical(original[i], before), scalar_ok = identical(original[i], scalar))
    }
    # Exercise strict thresholds on the sealed histories, including both prefixes.
    if (tag == "ordinary" || (tag == "tie" && !component %in% c("sma", "runMean")) ||
        (tag == "flat" && component %in% c("sma", "runMean"))) next
    rule <- if (component %in% c("sma", "runMean")) "cross" else "positive"
    for (side in if (tag == "decimal") "a" else c("a", "b")) {
      obs <- observe(if (side == "a") a else b, tag, def, rule)
      runs[[length(runs) + 1L]] <- data.frame(method, side, obs)
    }
  }
}
write.csv(do.call(rbind, rows), file.path(args[1], "windows.csv"), row.names = FALSE)
write.csv(do.call(rbind, runs), file.path(args[1], "runs.csv"), row.names = FALSE)
