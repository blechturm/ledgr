# Controls for the worker observation (oracle_workers.R; interface Section
# 19.14 switch obligation 1; LDG-3292 O1 and its fifth acceptance item, CW-6):
# each scenario runs oracle_candidate.R in a child process on
# witness_sweep_workers (a two-worker sweep) and requires its exit status and
# the check's reason. Missing, wrong-build and wrong-debug observations must
# fail closed.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript oracle_workers_controls.R --lib=<library>
#     --scratch=<empty dir> --out=<csv> [--commit=<sha> --repo=<worktree>]
#
# Scenarios: positive (exit 0, OK, the origins are the parent's library and
# every task entered the fold); origin_value (a recorded origin replaced);
# debug_value (a recorded debug mode flipped); other_lib (workers start with
# another installed ledgr, C:/Users/maxth/ledgr-wt/cut28-lib-o1, first on
# their library path); record_dropped and record_duplicated (one worker
# record lost or given twice, the registered faults worker_record_dropped and
# worker_record_duplicated); fold_unobserved (a task's fold-entry count
# missing, worker_lean_not_installed); worker_terminal_write (the registered
# fault, re-sited: the worker's terminal transfer also writes a DuckDB store;
# caught by the no-persistent-write detector); debug_assertion (the fault
# cost_columns_short in the workers: with debug on the retained debug-only
# shape check of ledgr_cost_model_resolve fires in the worker and its
# message reaches the sweep row; with debug off it does not fire). The two
# fault scenarios need --commit and --repo (o6_mutate.R).
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("wc", list(here = here, lib = arg("lib"), scratch = arg("scratch"), out = arg("out"), commit = arg("commit", ""),
                    repo = arg("repo", normalizePath(file.path(here, "..", "..", ".."), winslash = "/"))), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
debug <- Sys.getenv("LEDGR_INTERNAL_DEBUG", "0")
dir.create(wc$scratch, recursive = TRUE, showWarnings = FALSE)
results <- list()
launch <- function(tag, extra) {
  out <- file.path(wc$scratch, tag)
  log <- suppressWarnings(system2(rscript, c(file.path(wc$here, "oracle_candidate.R"), paste0("--lib=", wc$lib),
    paste0("--out=", out), "--workloads=witness_sweep_workers", extra), stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status"); if (is.null(status)) status <- 0L
  f <- file.path(out, sprintf("workers_debug%s.csv", debug))
  list(status = status, w = if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE) else NULL,
       log = if (file.exists(file.path(out, sprintf("candidate_debug%s.csv", debug)))) utils::read.csv(file.path(out, sprintf("candidate_debug%s.csv", debug))) else NULL,
       tables = function() readRDS(file.path(out, "gate", "witness_sweep_workers_lean.rds")))
}
record <- function(tag, ok, detail) {
  results[[length(results) + 1L]] <<- data.frame(scenario = tag, debug = debug, verdict = if (isTRUE(ok)) "OK" else "CONTROL FAILED",
    detail = detail, stringsAsFactors = FALSE)
  cat(sprintf("%-22s %s  %s\n", tag, if (isTRUE(ok)) "OK" else "CONTROL FAILED", detail))
}
scenario <- function(tag, control, expect_status, expect, extra = character()) {
  r <- launch(tag, c(if (nzchar(control)) paste0("--workers-control=", control), extra))
  w <- r$w
  ok <- identical(as.integer(r$status), as.integer(expect_status)) && !is.null(w) && nrow(w) == 1L &&
    (if (is.null(expect)) w$verdict == "OK" && w$worker_fold_entries >= w$valued && w$tasks_without_fold == 0L &&
       grepl(normalizePath(file.path(wc$lib, "ledgr"), winslash = "/"), w$origins, fixed = TRUE)
     else w$verdict == "FAIL" && grepl(expect, w$problems, fixed = TRUE))
  record(tag, ok, if (is.null(w)) "no worker record" else paste0("entries ", w$worker_fold_entries, " | ", w$origins, " | ", w$problems))
}
scenario("positive", "", 0L, NULL)
scenario("origin_value", "origin_value", 1L, "a worker's ledgr origin is C:/elsewhere/ledgr")
scenario("debug_value", "debug_value", 1L, "a worker's debug mode is not the parent's")
scenario("other_lib", "other_lib", 1L, "a worker's ledgr origin is C:/Users/maxth/ledgr-wt/cut28-lib-o1/ledgr")
scenario("record_dropped", "record_dropped", 1L, "valued tasks and worker origins differ in number")
scenario("record_duplicated", "record_duplicated", 1L, "valued tasks and worker origins differ in number")
scenario("fold_unobserved", "fold_unobserved", 1L, "a worker task reported no fold-entry count")
if (nzchar(wc$commit)) {
  mut <- function(m) c(paste0("--mutation=", m), paste0("--commit=", wc$commit), paste0("--repo=", wc$repo))
  r <- launch("worker_terminal_write", mut("worker_terminal_write"))
  ok <- !is.null(r$w) && r$w$verdict == "FAIL" && grepl("a worker made store calls while its task ran", r$w$problems, fixed = TRUE) &&
    isTRUE(r$log$workers_reached[[1L]]) && r$status == 1L
  record("worker_terminal_write", ok, if (is.null(r$w)) "no worker record" else paste0("reached in a worker ", r$log$workers_reached[[1L]], " | ", r$w$problems))
  r <- launch("debug_assertion", mut("cost_columns_short"))
  rows <- r$tables()$sweep$sweep
  fired <- any(grepl("The cost resolver must return one price and one fee per fill", rows$error_msg, fixed = TRUE))
  reached <- isTRUE(r$log$workers_reached[[1L]])
  ok <- reached && identical(fired, debug == "1") && !is.null(r$w) && r$w$verdict == "OK"
  record("debug_assertion", ok, sprintf("fault reached in a worker %s; the debug-only shape check fired in the worker %s (expected %s)",
                                        reached, fired, debug == "1"))
}
res <- do.call(rbind, results)
utils::write.csv(res, wc$out, row.names = FALSE)
cat(if (all(res$verdict == "OK")) "WORKER CONTROLS PASS\n" else "WORKER CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
