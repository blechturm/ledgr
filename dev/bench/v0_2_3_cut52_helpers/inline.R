# WS90 attribution only. From the package root in an installed session.
# Use one fresh process per shape and arm. No gate clocks or retries.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
shape <- match.arg(commandArgs(TRUE)[1], c("transition", "schur"))
base <- !"helpers" %in% names(formals(ledgr_experiment))
s <- ledgr_snapshot_from_df(cut45_book(4L, 70L), snapshot_id = "fixture",
                             price_basis = "split_adjusted")
params <- if (shape == "transition") list(goal = 6L) else list(gamma = .25, lookback = 10L)
# Inline only these two fixed pure kernels, with no free locals or dispatch changes.
flat <- if (shape == "transition") function(ctx, params) {
  q <- ctx$hold()
  q[1] <- q[1] + min(2, max(-2, params$goal - q[1]))
  q
} else function(ctx, params) {
  x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
  if (!ledgr_passed_warmup(x)) return(ctx$hold())
  s <- stats::cov(x)
  s <- s + diag(mean(diag(s)) / 10, 4)
  cross <- s[1:2, 3:4]
  left <- s[1:2, 1:2] - params$gamma * cross %*% solve(s[3:4, 3:4], t(cross))
  cross <- s[3:4, 1:2]
  right <- s[3:4, 3:4] - params$gamma * cross %*% solve(s[1:2, 1:2], t(cross))
  score <- 1 / c(diag(left), diag(right))
  w <- ledgr_align_weights(score / sum(score), x)
  ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
}
time <- function(label, expr) {
  t <- proc.time()
  value <- force(expr)
  cat(label, "ms", (proc.time() - t)[["elapsed"]] * 1000, "\n")
  value
}
ex <- time("first construction", cut52_make(s, shape, base))
inline <- ledgr_experiment(s, flat, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero(),
  features = if (shape == "schur") list(ledgr_ind_returns(1L)) else list())
run <- function(e, id) cut52_economics(ledgr_run(e, params, seed = 42L, run_id = id))
a <- run(ex, "isolated")
b <- run(inline, "flat")
stopifnot(identical(a, b), length(a[[3L]]) > 0L)
cat(shape, cut52_hash(a), "\n")
sizes <- function(e) {
  bytes <- function(x) length(serialize(x, NULL, version = 3L))
  c(fn = bytes(e$strategy), transfer = bytes(ledgr:::ledgr_sweep_exp_payload(e)),
    source_and_identity = if (base) NA_integer_ else
      nchar(e$strategy_admission$json, "bytes") + nchar(e$strategy_admission$source, "bytes"))
}
print(cbind(flat = sizes(inline), isolated = sizes(ex)))
p <- ledgr_pulse_snapshot(ex, ts_utc = "2020-02-04T16:00:00Z")
stopifnot(identical(ex$strategy(p, params), inline$strategy(p, params)))
cost <- function(f) {
  n <- if (shape == "transition") 80000L else 1200L
  t <- proc.time()
  for (i in seq_len(n)) f(p, params)
  sum((proc.time() - t)[1:2]) * 1e6 / n
}
f <- list(flat = inline$strategy, isolated = ex$strategy)
times <- vapply(1:5, function(i) {
  order <- if (i %% 2L) names(f) else rev(names(f))
  vapply(f[order], cost, 0)[names(f)]
}, numeric(2))
cat("CPU us per call, flat and isolated", apply(times, 1L, median), "\n")
close(p)
ledgr_snapshot_close(s)
