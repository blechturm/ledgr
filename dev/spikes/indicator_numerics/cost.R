# One method and shape per fresh R process. Stdout is CSV.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"))
source(file.path(here, "kernel.R"))
args <- commandArgs(TRUE)
method <- args[1]
shape <- args[2]
stopifnot(method %in% c("current", "selective", "local"), shape %in% c("ordinary", "constant"))
assignInNamespace("ledgr_ttr_raw_call", fork(method), ns = "ledgr")
bars <- if (shape == "ordinary") ttr_bars(5000L) else prices(rep(100.1, 5000L), TRUE)
s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted")
defs <- list(ttr("SMA", n = 20), ttr("runMean", n = 20), ttr("ATR", "hlc", "atr", n = 20, maType = "SMA"))
for (out in c("macd", "signal", "histogram"))
  defs <- c(defs, list(ttr("MACD", output = out, nFast = 12, nSlow = 26, nSig = 9, maType = "SMA")))
ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), features = defs,
                       opening = ledgr_opening(10000), cost_model = ledgr_cost_zero(),
                       history_policy = ledgr_history_policy(output_carry = NULL))
grid <- ledgr_grid_named(a = list(strategy = list(q = 1)), b = list(strategy = list(q = 2)))
measure <- function(i) {
  invisible(gc(reset = TRUE))
  start <- proc.time()
  obj <- ledgr_precompute_features(ex, grid)
  elapsed <- (proc.time() - start)[["elapsed"]]
  peak <- sum(gc()[, "max used"] * c(56, 8))
  data.frame(method, shape, trial = i, elapsed, heap_bytes = peak, object_bytes = as.numeric(object.size(obj)))
}
invisible(measure(0))
write.csv(do.call(rbind, lapply(1:3, measure)), row.names = FALSE)
ledgr_snapshot_close(s)
