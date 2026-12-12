# Probe for the diagnostic-records seed v2 (2026-12-12). What does a run
# store as its decision trace, and what do today's readers cost on it?
# Aggregates only: counts, seconds, bytes. Run from the repository root with
# an installed build; CUT36_INPUTS names the private input registry the
# timing harness uses. One measurement per line, not a timing record.
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/probe.R <library> <work dir> <sharadar|dense> <scheduled|unscheduled> <reads: yes|no>
a <- commandArgs(trailingOnly = TRUE)
lib <- a[[1L]]; work <- a[[2L]]; fixture <- a[[3L]]; unscheduled <- identical(a[[4L]], "unscheduled")
reads <- identical(a[[5L]], "yes")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
ns <- asNamespace("ledgr")
COUNT <- c(implicit = 0, fill = 0, zero_hold = 0, open_hold = 0, explicit = 0, explicit_decision = 0, recon = 0)
suppressMessages(trace("ledgr_store_append", where = ns, print = FALSE, tracer = quote({
  if (identical(name, "run_diagnostic_implicit")) {
    f <- !is.na(value$execution_seq); z <- !f & value$target == 0 & value$position_before == 0
    .GlobalEnv$COUNT[c("implicit", "fill", "zero_hold", "open_hold")] <- .GlobalEnv$COUNT[c("implicit", "fill", "zero_hold", "open_hold")] +
      c(nrow(value), sum(f), sum(z), sum(!f & !z))
  } else if (identical(name, "run_diagnostics")) {
    .GlobalEnv$COUNT[c("explicit", "explicit_decision", "recon")] <- .GlobalEnv$COUNT[c("explicit", "explicit_decision", "recon")] +
      c(nrow(value), sum(value$stage == "decision"), sum(value$stage == "reconciliation"))
  }
})))
env <- new.env()
sys.source("dev/bench/timing/protocols/cut41-reading-removals-1/workloads.R", envir = env)
inputs <- utils::read.csv(Sys.getenv("CUT36_INPUTS"), stringsAsFactors = FALSE)
input <- inputs[inputs$schema == get("ledgr_experiment_store_schema_version", envir = ns) &
  inputs$fixture == fixture, , drop = FALSE]
real <- identical(fixture, "sharadar")
unlink(work, recursive = TRUE); dir.create(work, recursive = TRUE)
path <- file.path(work, "working.duckdb")
stopifnot(file.copy(input$path, path))
before <- file.size(path)
snapshot <- ledgr_snapshot_open(path, input$id, verify = TRUE)
exp <- ledgr_experiment(snapshot, env$cut36_momentum, features = list(ledgr_ind_returns(252L)),
  opening = ledgr_opening(1e6),
  schedule = if (real && !unscheduled) ledgr_schedule_month_start() else NULL,
  universe = if (real) ledgr_universe_members(input$universe) else NULL,
  valuation_policy = if (real) ledgr_valuation_stale(5L) else NULL, cost_model = ledgr_cost_zero())
t0 <- Sys.time()
bt <- ledgr_run(exp, params = list(n = 10L), seed = 420L)
run_s <- as.numeric(Sys.time() - t0, units = "secs")
label <- paste(fixture, if (unscheduled || !real) "unscheduled" else "scheduled")
cat(sprintf("SEED_PROBE %s: run %.1f s; compact rows %d = fills %d + zero holds %d (%.1f%%) + open-position holds %d; full rows %d (decisions %d, reconciliation %d)\n",
  label, run_s, COUNT[["implicit"]], COUNT[["fill"]], COUNT[["zero_hold"]],
  100 * COUNT[["zero_hold"]] / max(1, COUNT[["implicit"]]), COUNT[["open_hold"]],
  COUNT[["explicit"]], COUNT[["explicit_decision"]], COUNT[["recon"]]))
if (reads) {
  timed <- function(expr) { t <- Sys.time(); v <- expr; list(s = as.numeric(Sys.time() - t, units = "secs"), v = v) }
  fills <- ledgr_results(bt, "fills")
  id <- names(sort(table(fills$instrument_id), decreasing = TRUE))[[1L]]
  hist <- timed(ledgr_run_explain(bt, id))
  tcol <- names(hist$v)[vapply(hist$v, inherits, NA, what = "POSIXct")][[1L]]
  when <- hist$v[[tcol]][[max(1L, NROW(hist$v) %/% 2L)]]
  one <- timed(ledgr_run_explain(bt, id, when))
  all <- timed(ledgr_results(bt, "diagnostics"))
  cat(sprintf("SEED_PROBE %s reads: explain one instrument at one time %.2f s (%d rows); explain one instrument, whole history %.2f s (%d rows); full diagnostics %.2f s (%d rows, %.0f MiB in R)\n",
    label, one$s, NROW(one$v), hist$s, NROW(hist$v), all$s, NROW(all$v), as.numeric(utils::object.size(all$v)) / 2^20))
  rm(all); invisible(gc())
}
ledgr_snapshot_close(snapshot)
cat(sprintf("SEED_PROBE %s: store %.1f MiB before, %.1f MiB after\n", label, before / 2^20, file.size(path) / 2^20))
unlink(work, recursive = TRUE)
