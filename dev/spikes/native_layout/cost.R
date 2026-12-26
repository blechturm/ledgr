# Unchanged product. Descriptive clocks for an ordinary small scalar grid.
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
measure <- function() {
  path <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    t[] <- params$n %% 3
    t
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_strategy_grid(n = seq_len(1000L))
  print(system.time(sw <- ledgr_sweep(ex, g, seed = 12L)))
  stopifnot(all(sw$status == "DONE"), nrow(sw) == 1000L)
  ledgr_snapshot_close(s)
  before <- file.size(path)
  s <- ledgr_snapshot_open(path, verify = TRUE)
  print(system.time(key <- ledgr_sweep_save(sw, s, sweep_id = "scalar")))
  ledgr_snapshot_close(s)
  cat("original, saved", before, file.size(path), "\n")
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  print(system.time(h <- ledgr_snapshot_open(copy, verify = TRUE)))
  on.exit(ledgr_snapshot_close(h))
  print(system.time(saved <- ledgr_sweep_open(h, key)))
  stopifnot(identical(saved$candidate_row, sw$candidate_row),
            identical(saved$execution_seed, sw$execution_seed),
            identical(saved$final_equity, sw$final_equity))
  cat("R bytes", as.numeric(object.size(saved)), "equal records",
      sum(mapply(identical, sw$params, saved$params)), "\n")
}
measure()
