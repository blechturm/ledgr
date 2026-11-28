# LDG-3286 round 2 probe for LTB-0015 (test-execution-spec.R:936). The block
# captures ledgr_execution_spec and ledgr_execute_fold and mocks both; it
# passes only if run and sweep each enter both exactly once. Two halves:
# 1. On the installed pin, the block's own mocks fire 2 and 2 (the oracle
#    is live today), and a mock of a function the path does not call fires 0
#    (the count can fail).
# 2. Statically, on the LDG-3285 reachability baseline, both mocked functions
#    stay reached in production after the switch, and their production callers
#    (ledgr_run_fold_impl, ledgr_sweep_candidate_execution) are kept, not
#    deleted or replaced. So the mocks stay on the run and sweep path.
# Exits non-zero on any failed assertion.
#   Rscript ltb0015_probe.R <repo>
args <- commandArgs(TRUE)
repo <- if (length(args)) args[[1L]] else "C:/Users/maxth/Documents/GitHub/ledgr"
.libPaths(c("C:/Users/maxth/ledgr-wt/pin-lib-7f65733f", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
fail <- character()
check <- function(ok, what) {
  cat(sprintf("%-4s %s\n", if (isTRUE(ok)) "ok" else "FAIL", what))
  if (!isTRUE(ok)) fail <<- c(fail, what)
}
bars <- data.frame(
  instrument_id = "AAA",
  ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
  open = 100:102, high = 101:103, low = 99:101, close = 100:102, volume = 1000,
  stringsAsFactors = FALSE
)
count_run <- function(mock_names) {
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) ctx$flat(), cost_model = ledgr_cost_zero())
  ns <- asNamespace("ledgr")
  counts <- stats::setNames(integer(length(mock_names)), mock_names)
  originals <- lapply(stats::setNames(mock_names, mock_names), get, envir = ns)
  for (nm in mock_names) local({
    n <- nm
    f <- function(...) { counts[[n]] <<- counts[[n]] + 1L; originals[[n]](...) }
    unlockBinding(n, ns); assign(n, f, envir = ns); lockBinding(n, ns)
  })
  on.exit(for (nm in mock_names) { unlockBinding(nm, ns); assign(nm, originals[[nm]], envir = ns); lockBinding(nm, ns) }, add = TRUE)
  run <- ledgr_run(experiment, run_id = "ltb0015-probe")
  close(run)
  sweep <- ledgr_sweep(experiment, ledgr_grid_named(single = list(strategy = list())), seed = 1L)
  counts
}
got <- count_run(c("ledgr_execution_spec", "ledgr_execute_fold", "ledgr_walk_forward_base_config"))
print(got)
check(identical(unname(got[["ledgr_execution_spec"]]), 2L), "pin: ledgr_execution_spec entered twice (run + sweep)")
check(identical(unname(got[["ledgr_execute_fold"]]), 2L), "pin: ledgr_execute_fold entered twice (run + sweep)")
check(identical(unname(got[["ledgr_walk_forward_base_config"]]), 0L),
  "pin control: a function off the run and sweep path (walk-forward base config) counts 0, so the counting can fail")
ev <- file.path(repo, "dev", "lean_core", "parity", "evidence", "ldg3285")
reach <- utils::read.csv(file.path(ev, "reach", "reachability_v2.csv"), stringsAsFactors = FALSE)
plan <- utils::read.csv(file.path(ev, "list", "switch_list.csv"), stringsAsFactors = FALSE)
for (fn in c("ledgr_execution_spec", "ledgr_execute_fold", "ledgr_run_fold_impl", "ledgr_sweep_candidate_execution")) {
  r <- reach[reach$fn == fn, ]
  check(nrow(r) == 1L && isTRUE(r$reach_after_production), paste("baseline:", fn, "reached in production after the switch"))
  p <- plan$plan[plan$fn == fn]
  check(length(p) == 1L && p %in% c("unchanged", "change"), paste("plan:", fn, "is", paste(p, collapse = ","), "(kept body, not deleted or replaced)"))
}
src <- function(f) paste(readLines(file.path(repo, "R", f), warn = FALSE), collapse = "\n")
check(grepl("ledgr_execute_fold <- function(execution, output_handler) {", src("fold-engine.R"), fixed = TRUE),
  "source: ledgr_execute_fold is the 3-line wrapper (unchanged plan) the lean envelope replaces underneath")
if (length(fail)) {
  cat("FAILED:", length(fail), "\n"); quit(status = 1L)
}
cat("all assertions hold\n")
