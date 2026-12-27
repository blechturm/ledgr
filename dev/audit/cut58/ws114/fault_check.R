# Cut 58 WS114 review round 1: plants one fault per strengthened witness in a
# scratch copy of the tree and records whether its topic test turns red.
#
#   Rscript fault_check.R <tree> <scratch dir> <report.csv> [floor library]
#
# Each fault is one literal replacement in one R file of a fresh copy; the
# copy's topic file runs in its own process with debug on. The tree itself is
# never edited.
args <- commandArgs(TRUE)
tree <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
scratch <- args[[2]]
report <- args[[3]]
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
unlink(scratch, recursive = TRUE)
dir.create(scratch, recursive = TRUE)

faults <- list(
  list(id = "F1-warning-out-of-lead", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "    assumption_headline,\n", to = ""),
  list(id = "F1-withheld-unshortened", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "    if (nchar(line) > ledgr_summary_lead_width) line <- paste(\"Withheld:\", paste(x$withheld, collapse = \", \"))\n",
       to = ""),
  list(id = "F1-blank-inside-lead", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "    ledgr_summary_window_line(completion),\n", to = "    ledgr_summary_window_line(completion), \"\",\n"),
  list(id = "F2-print-headline-repeats-reason", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "ledgr_valuation_headline(valuation, stop_reason_shown = ledgr_summary_stop_reason(completion))",
       to = "ledgr_valuation_headline(valuation)"),
  list(id = "F2-summary-completion-repeats-reason", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "ledgr_print_completion_info(completion, trailing_blank = FALSE, stop_reason = FALSE)",
       to = "ledgr_print_completion_info(completion, trailing_blank = FALSE)"),
  list(id = "F3-named-selector-kept", witness = "test-result-reads-and-explanations.R",
       file = "R/backtest-results.R",
       from = "  as.vector(unclass(what), \"character\")\n", to = "  what\n"),
  list(id = "F8-long-run-id-unclipped", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/backtest-results.R",
       from = "long_run <- max(nchar(run_line), nchar(run_line, type = \"width\")) > ledgr_summary_lead_width",
       to = "long_run <- FALSE"),
  list(id = "F4-completion-status-unknown", witness = "test-completion-and-valuation-disclosure.R",
       file = "R/availability-results.R",
       from = "    if (length(run_status) == 1L && is.character(run_status)) info$completion_status <- run_status\n",
       to = "")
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
  text <- paste(readLines(target, warn = FALSE), collapse = "\n")
  text <- paste0(text, "\n")
  hits <- lengths(regmatches(text, gregexpr(f$from, text, fixed = TRUE)))
  stopifnot(hits == 1L)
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
  status <- system2(rs, shQuote(child, type = "cmd"), stdout = file.path(dest, "child.log"),
                    stderr = file.path(dest, "child.log"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = old)
  counts <- if (file.exists(out)) readRDS(out) else c(tests = NA, failed = NA, errors = NA)
  rows[[length(rows) + 1L]] <- data.frame(fault = f$id, witness = f$witness, file = f$file,
    tests = counts[["tests"]], failed = counts[["failed"]], errors = counts[["errors"]],
    red = isTRUE(counts[["failed"]] + counts[["errors"]] > 0), stringsAsFactors = FALSE)
  cat(f$id, ": failed", counts[["failed"]], "errors", counts[["errors"]], "\n")
}
write.csv(do.call(rbind, rows), report, row.names = FALSE)
