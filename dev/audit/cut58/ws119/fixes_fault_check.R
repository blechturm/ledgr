# Cut 58 WS119 maintainer fixes (2026-12-28): plants one fault per new
# witness in a scratch copy of the tree and records whether its topic test
# turns red. Same mechanism as dev/audit/cut58/ws117/fault_check.R.
#
#   Rscript fixes_fault_check.R <tree> <scratch dir> <report.csv> [floor library]
args <- commandArgs(TRUE)
tree <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
scratch <- args[[2]]
report <- args[[3]]
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
unlink(scratch, recursive = TRUE)
dir.create(scratch, recursive = TRUE)

fault <- function(id, witness, file, from, to) {
  list(id = id, witness = witness, file = file, from = from, to = to)
}
faults <- list(
  # print(bt) names summary(bt, what = "completion") for a run that is not DONE.
  fault("completion-route-missing", "test-completion-and-valuation-disclosure.R", "R/backtest-results.R",
        "  if (!identical(completion$completion_status, \"DONE\")) {\n", "  if (FALSE) {\n"),
  fault("completion-route-always", "test-completion-and-valuation-disclosure.R", "R/backtest-results.R",
        "  if (!identical(completion$completion_status, \"DONE\")) {\n", "  if (TRUE) {\n"),
  # The walk-forward print names x$candidate_comparison below the fold table.
  fault("comparison-route-missing", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "; every candidate per fold, including reused selections: x$candidate_comparison.", "."),
  # ledgr_run_fills() carries run_id first, as ledgr_results(bt, "fills").
  fault("run-fills-no-run-id", "test-fills-and-sweep-restoration.R", "R/backtest-fills.R",
        "  ledgr_result_with_run_id(ledgr_extract_fills_impl(bt), bt$run_id)\n",
        "  ledgr_extract_fills_impl(bt)\n")
)

copy_tree <- function(dest) {
  keep <- c("DESCRIPTION", "NAMESPACE", "R", "src", "inst", "tests", "data", "man")
  files <- list.files(file.path(tree, keep[dir.exists(file.path(tree, keep))]), recursive = TRUE,
                      full.names = TRUE, all.files = TRUE)
  files <- c(file.path(tree, c("DESCRIPTION", "NAMESPACE")), files)
  rel <- substring(files, nchar(tree) + 2L)
  for (d in unique(dirname(rel))) dir.create(file.path(dest, d), recursive = TRUE, showWarnings = FALSE)
  stopifnot(all(file.copy(files, file.path(dest, rel), overwrite = TRUE)))
}

rows <- list()
rs <- file.path(R.home("bin"), "Rscript.exe")
for (f in faults) {
  dest <- file.path(scratch, f$id)
  copy_tree(dest)
  target <- file.path(dest, f$file)
  text <- paste0(paste(readLines(target, warn = FALSE), collapse = "\n"), "\n")
  hits <- lengths(regmatches(text, gregexpr(f$from, text, fixed = TRUE)))
  if (hits != 1L) stop(sprintf("fault %s: %d matches", f$id, hits))
  writeLines(sub(f$from, f$to, text, fixed = TRUE), target, sep = "")
  out <- file.path(dest, "result.rds")
  tmp <- file.path(dest, "tmp")
  dir.create(tmp)
  child <- file.path(dest, "child.R")
  writeLines(c(
    sprintf(".libPaths(c(%s, .libPaths()))", deparse(floor_lib)),
    sprintf("Sys.setenv(TMPDIR = %s, TZ = 'UTC')", deparse(tmp)),
    sprintf("pkgload::load_all(%s, compile = FALSE, quiet = TRUE)", deparse(dest)),
    sprintf("res <- as.data.frame(testthat::test_file(%s, reporter = 'silent', load_package = 'none', stop_on_failure = FALSE))",
            deparse(file.path(dest, "tests", "testthat", f$witness))),
    sprintf("saveRDS(c(tests = sum(res$nb), failed = sum(res$failed), errors = sum(res$error)), %s)", deparse(out))
  ), child)
  old <- Sys.getenv("LEDGR_INTERNAL_DEBUG")
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
  system2(rs, shQuote(child, type = "cmd"), stdout = file.path(dest, "child.log"),
          stderr = file.path(dest, "child.log"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = old)
  counts <- if (file.exists(out)) readRDS(out) else c(tests = NA, failed = NA, errors = NA)
  rows[[length(rows) + 1L]] <- data.frame(fault = f$id, witness = f$witness, file = f$file,
    tests = counts[["tests"]], failed = counts[["failed"]], errors = counts[["errors"]],
    red = isTRUE(counts[["failed"]] + counts[["errors"]] > 0), stringsAsFactors = FALSE)
  cat(f$id, ": failed", counts[["failed"]], "errors", counts[["errors"]], "\n")
}
write.csv(do.call(rbind, rows), report, row.names = FALSE)
