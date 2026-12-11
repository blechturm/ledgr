# Scratch measurement for the reading pass of the fold core, not a record:
# one Rprof'd ledgr_run() or ledgr_sweep() on the private Sharadar input.
# Function names and aggregate times only.
#   Rscript profile_read.R <library> <out stem> <interval s> <run|sweep> <long|short> <scheduled|unscheduled> [reps]
a <- commandArgs(trailingOnly = TRUE)
lib <- a[[1L]]; stem <- a[[2L]]; interval <- as.numeric(a[[3L]])
cycle <- a[[4L]]; what <- a[[5L]]; sched <- a[[6L]]
reps <- if (length(a) >= 7L) as.integer(a[[7L]]) else 1L
stopifnot(cycle %in% c("run", "sweep"), what %in% c("long", "short"), sched %in% c("scheduled", "unscheduled"))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
ns <- asNamespace("ledgr")
root <- "C:/Users/maxth/Documents/GitHub/ledgr"
work <- paste0(stem, "-work")
unlink(work, recursive = TRUE); dir.create(work, recursive = TRUE)
env <- new.env()
sys.source(file.path(root, "dev/bench/timing/protocols/cut40-removals-1/workloads.R"), envir = env)
inputs <- utils::read.csv("E:/ledgr-data/sharadar/experiments/WS14-cut33-0683e0cd/private-inputs.csv", stringsAsFactors = FALSE)
input <- inputs[inputs$schema == get("ledgr_experiment_store_schema_version", envir = ns) & inputs$fixture == "sharadar", , drop = FALSE]
stopifnot(nrow(input) == 1L)
path <- file.path(work, "working.duckdb"); stopifnot(file.copy(input$path, path))
options(ledgr.debug = FALSE)
snapshot <- ledgr_snapshot_open(path, input$id, verify = TRUE)
exp <- ledgr_experiment(snapshot, env$cut36_momentum, features = list(ledgr_ind_returns(252L)),
  opening = ledgr_opening(1e6, date = if (identical(what, "short")) as.Date("2024-01-02") else NULL),
  schedule = if (identical(sched, "scheduled")) ledgr_schedule_month_start() else NULL,
  universe = ledgr_universe_members(input$universe),
  valuation_policy = ledgr_valuation_stale(5L), cost_model = ledgr_cost_zero())
run <- function(k) {
  if (identical(cycle, "run")) {
    ledgr_run(exp, params = list(n = 10L), seed = 420L, run_id = paste0("read-", k))
  } else {
    ledgr_sweep(exp, data.frame(n = c(8L, 10L, 12L)), workers = 1L, stop_on_error = TRUE, seed = 420L)
  }
}
pulses <- if (identical(what, "short")) 672L else 7213L
prof <- paste0(stem, ".rprof")
t0 <- as.numeric(Sys.time())
Rprof(prof, interval = interval)
for (k in seq_len(reps)) {
  t1 <- as.numeric(Sys.time())
  out <- run(k)
  cat(sprintf("rep %d %.2f s\n", k, as.numeric(Sys.time()) - t1))
  if (identical(cycle, "run") && k < reps) close(out)
}
Rprof(NULL)
wall <- (as.numeric(Sys.time()) - t0) / reps
fills <- if (identical(cycle, "run")) nrow(ledgr_results(out, "fills")) else NA_integer_
if (identical(cycle, "run")) close(out)
n <- length(readLines(prof)) - 1L
writeLines(sprintf("%s,%s,%.4f,%d,%s,%d,%d", paste(cycle, sched, sep = "-"), what, wall, pulses,
                   if (is.na(fills)) "0" else as.character(fills), n, reps), paste0(stem, ".csv"))
cat(sprintf("READ_PROFILE %s %s %s wall %.2f s pulses %d fills %s samples %d\n", cycle, what, sched, wall, pulses,
            format(fills), n))
ledgr_snapshot_close(snapshot)
unlink(work, recursive = TRUE)
