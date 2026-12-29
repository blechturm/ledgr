# Run topic test files of a ledgr checkout against an installed build, with
# the internal debug checks on. For cases that need an installed package,
# such as a test that starts a fresh R process.
#
# Usage: Rscript dev/audit/ws3_ws9/tools/installed_topics.R <ledgr library> <checkout> <file filter regex>
#
# Prints counts and one line per failing expectation; exits 1 if any fail.
# Temporary files go to E:/ledgr-tmp, as the suite wrapper does.

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp", TMP = "E:/ledgr-tmp", TEMP = "E:/ledgr-tmp")
.libPaths(c(args[[1L]], .libPaths()))
suppressMessages(library(ledgr, lib.loc = args[[1L]]))
commit <- file.path(args[[1L]], "SOURCE_COMMIT.txt")
cat("ledgr", as.character(utils::packageVersion("ledgr")), "build",
    if (file.exists(commit)) substr(readLines(commit, warn = FALSE)[[1L]], 1L, 8L) else "unknown",
    "duckdb", as.character(utils::packageVersion("duckdb")), "\n")
testthat::set_max_fails(Inf)
results <- suppressMessages(testthat::test_dir(
  file.path(args[[2L]], "tests", "testthat"), filter = args[[3L]],
  reporter = testthat::SilentReporter$new(), stop_on_failure = FALSE,
  load_package = "none"
))
df <- as.data.frame(results)
cat("files", length(unique(df$file)), "tests", nrow(df), "expectations", sum(df$nb),
    "passed", sum(df$passed), "failed", sum(df$failed), "errors", sum(df$error),
    "skipped", sum(df$skipped), "warnings", sum(df$warning), "\n")
for (name in unique(df$file)) {
  of <- df$file == name
  cat(sprintf("  %s: %d expectations, %d failed, %d errors\n", name, sum(df$nb[of]), sum(df$failed[of]), sum(df$error[of])))
}
for (r in results) for (e in r$results) {
  if (inherits(e, "expectation_success")) next
  msg <- strsplit(conditionMessage(e), "\n", fixed = TRUE)[[1L]]
  cat(sprintf("[%s] %s:%s %s\n    %s\n", class(e)[[1L]], r$file,
              if (!is.null(e$srcref)) e$srcref[[1L]] else NA, r$test,
              substr(paste(utils::head(msg, 6L), collapse = " | "), 1L, 400L)))
}
quit(status = if (sum(df$failed) + sum(df$error) > 0L) 1L else 0L)
