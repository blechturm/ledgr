# One-off: run the close review's witnesses of this checkout's fold-evidence
# topic against the package code of a given checkout, on a given DuckDB, and
# keep the result. Used to record the finding 3 witness failing without the
# correction and passing with it.
#
# Usage: Rscript dev/audit/ws132/witness_close_review.R <checkout with the code> <label> [duckdb library]
# Writes dev/audit/ws132/witness_close_review_<label>.txt. Debug on.
a <- commandArgs(trailingOnly = TRUE)
if (length(a) >= 3L) .libPaths(c(a[[3L]], .libPaths()))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
cases <- c(
  "a stored row before the proof row is refused under a reused validation proof",
  "a reused validation proof stands for no held-suffix count, missing header or bar-native header cells",
  "declared projection proves its published axis flags and held suffix")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp/ws132", TMP = "E:/ledgr-tmp/ws132", TEMP = "E:/ledgr-tmp/ws132")
suppressMessages(pkgload::load_all(a[[1L]], quiet = TRUE))
commit <- system2("git", c("-C", shQuote(a[[1L]]), "rev-parse", "--short=8", "HEAD"), stdout = TRUE)
# The loader regenerates R/cpp11.R; any other change under R/ is reported.
changed <- system2("git", c("-C", shQuote(a[[1L]]), "status", "--porcelain", "--", "R"), stdout = TRUE)
dirty <- length(changed[!grepl("R/cpp11.R", changed, fixed = TRUE)]) > 0L
lines <- sprintf("code at %s%s; duckdb %s", commit, if (dirty) " with uncommitted changes under R/" else "",
                 as.character(utils::packageVersion("duckdb")))
for (case in cases) {
  results <- as.data.frame(suppressMessages(testthat::test_file(
    file.path(root, "tests/testthat/test-persistence-fold-evidence.R"), desc = case,
    reporter = testthat::SilentReporter$new(), load_package = "none", stop_on_failure = FALSE)))
  lines <- c(lines, sprintf("%s: expectations %d, passed %d, failed %d, errors %d", case, sum(results$nb),
                            sum(results$passed), sum(results$failed), sum(results$error)))
}
writeLines(lines, file.path(here, sprintf("witness_close_review_%s.txt", a[[2L]])))
cat(lines, sep = "\n")
