# Probe for the diagnostic-records seed v2 (2026-12-13). Where in a durable
# run does the process's peak memory arise? One fresh-process run of the
# full-history Sharadar cell with a memory mark at the entry and exit of
# coarse internal steps and of every query on the diagnostic validation path.
# Aggregates only: step names, statement prefixes, seconds, MiB. Run from the
# repository root with an installed build; CUT36_INPUTS names the private
# input registry the timing harness uses. Not a timing record: each mark
# costs a few milliseconds.
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/run_marks.R <library> <work dir> <scheduled|unscheduled>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 3L)
lib <- a[[1L]]; work <- a[[2L]]; unscheduled <- identical(a[[3L]], "unscheduled")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
env <- new.env()
sys.source("dev/bench/timing/protocols/cut41-reading-removals-2/workloads.R", envir = env)
inputs <- utils::read.csv(Sys.getenv("CUT36_INPUTS"), stringsAsFactors = FALSE)
input <- inputs[inputs$schema == get("ledgr_experiment_store_schema_version", envir = ns) &
  inputs$fixture == "sharadar", , drop = FALSE]
stopifnot(nrow(input) == 1L)
unlink(work, recursive = TRUE); dir.create(work, recursive = TRUE)
path <- file.path(work, "working.duckdb")
stopifnot(file.copy(input$path, path))

handle <- ps::ps_handle()
cap <- 20000L
tag <- extra <- character(cap); at <- wset <- peak <- numeric(cap)
n <- 0L; origin <- as.numeric(Sys.time())
MARK <- function(what, more = "") {
  m <- ps::ps_memory_info(handle)
  n <<- n + 1L
  if (n > cap) return(invisible(NULL))
  tag[[n]] <<- what; extra[[n]] <<- as.character(more)[[1L]]
  at[[n]] <<- as.numeric(Sys.time()) - origin
  wset[[n]] <<- m[["wset"]] / 2^20; peak[[n]] <<- m[["peak_wset"]] / 2^20
  invisible(NULL)
}
assign("MARK", MARK, envir = globalenv())
steps <- c("ledgr_history_substrate_for_experiment", "ledgr_run_registration",
  "ledgr_run_snapshot_guard", "ledgr_run_restart_nonterminal",
  "ledgr_history_compute_feature_series", "ledgr_fold_envelope",
  "ledgr_diagnostic_summary_from_store", "ledgr_diagnostic_require_coverage", "ledgr_run_finalize")
for (f in steps) {
  suppressMessages(trace(f, tracer = bquote(.GlobalEnv$MARK(.(paste0(f, ":in")))),
    exit = bquote(.GlobalEnv$MARK(.(paste0(f, ":out")))), where = ns, print = FALSE))
}
suppressMessages(trace("ledgr_store_append",
  tracer = quote(.GlobalEnv$MARK("append", paste(name, NROW(value)))), where = ns, print = FALSE))
suppressMessages(trace("ledgr_diagnostic_db_get_query",
  tracer = quote(.GlobalEnv$MARK("query:in", substr(gsub("\\s+", " ", statement), 1L, 60L))),
  exit = quote(.GlobalEnv$MARK("query:out")), where = ns, print = FALSE))

MARK("snapshot open and verify:in")
snapshot <- ledgr_snapshot_open(path, input$id, verify = TRUE)
MARK("snapshot open and verify:out")
exp <- ledgr_experiment(snapshot, env$cut36_momentum, features = list(ledgr_ind_returns(252L)),
  opening = ledgr_opening(1e6),
  schedule = if (unscheduled) NULL else ledgr_schedule_month_start(),
  universe = ledgr_universe_members(input$universe),
  valuation_policy = ledgr_valuation_stale(5L), cost_model = ledgr_cost_zero())
invisible(gc(reset = TRUE))
MARK("ledgr_run:in")
t0 <- proc.time()[["elapsed"]]
invisible(ledgr_run(exp, params = list(n = 10L), seed = 420L))
secs <- proc.time()[["elapsed"]] - t0
MARK("ledgr_run:out")
g <- gc()
ledgr_snapshot_close(snapshot)

k <- seq_len(min(n, cap))
cat(sprintf("RUN_MARKS sharadar %s: run %.1f s with %d marks; peak working set %.0f MiB; R heap max used %.0f MiB\n",
  a[[3L]], secs, n, max(peak[k]), sum(g[, 6L])))
rise <- c(0, diff(peak[k]))
for (j in which(rise >= 20)) {
  cat(sprintf("RUN_MARKS   peak +%.0f MiB to %.0f MiB in %.2f s, between %s and %s %s\n",
    rise[[j]], peak[[j]], at[[j]] - at[[j - 1L]], tag[[j - 1L]], tag[[j]],
    if (identical(tag[[j]], "query:out")) paste0("[", extra[[j - 1L]], "]") else extra[[j]]))
}
v <- which(tag[k] == "ledgr_diagnostic_require_coverage:in")
w <- which(tag[k] == "ledgr_diagnostic_require_coverage:out")
if (length(v) == length(w)) {
  cat(sprintf("RUN_MARKS   validation calls %d, seconds each: %s; working set before the last call %.0f MiB\n",
    length(v), paste(sprintf("%.2f", at[w] - at[v]), collapse = ", "), wset[[v[[length(v)]]]]))
}
unlink(work, recursive = TRUE)
