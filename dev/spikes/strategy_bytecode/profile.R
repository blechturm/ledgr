source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])), "common.R"))
# Separate processes for attribution only. Samples overlap, including nested frames.
author()
s <- snapshot(file.path(folder,"profile.duckdb"))
rows <- list()
profile <- function(shape, op, n, fn) {
  force(fn)
  p <- tempfile()
  Rprof(p, interval = .01)
  t <- proc.time()[[3L]]
  for (i in seq_len(n)) value <- fn()
  ms <- (proc.time()[[3L]] - t)*1000/n
  Rprof(NULL)
  samples <- readLines(p)[-1L]
  count <- function(pattern) sum(grepl(pattern, samples, fixed = TRUE))
  rows[[length(rows)+1L]] <<- data.frame(shape, op, n, ms, samples = length(samples),
    admission = count("ledgr_strategy_admit"), compile = count("cmpfun"),
    helpers = count("ledgr_helper"), prepare = count("ledgr_strategy_prepare"),
    signal = count("ledgr_signal"), stage = count("ledgr_parallel_mirai_stage_history"),
    dispatch = count("ledgr_sweep_eval_candidate_tasks_parallel"),
    start = count("mirai::daemons"))
  value
}
for (shape in shapes) {
  input <- setup(s, shape)
  pf <- input[intersect(c("strategy","helpers"), names(input))]
  check <- profile(shape, "preflight", 120L, function() do.call(ledgr_strategy_preflight,pf))
  stopifnot(check$allowed)
  ex <- profile(shape, "construct", 16L, function() do.call(ledgr_experiment,input))
  if (shape == "script") {
    sweep <- function() {
      x <- ledgr_sweep(ex, data.frame(goal=1:4),workers=2L,seed=42L,stop_on_error=TRUE)
      sweep_work(x)
    }
    reference <- sweep()
    profile(shape, "sweep2", 4L, function() stopifnot(identical(sweep(), reference)))
  }
}
write.csv(do.call(rbind,rows),file.path(folder,"profiles.csv"),row.names=FALSE)
ledgr_snapshot_close(s)
