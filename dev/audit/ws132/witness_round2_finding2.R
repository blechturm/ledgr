# One-off: run the finding 2 witnesses of this checkout's fold-evidence topic
# against the package code of a given checkout, on a given DuckDB, and keep
# the result. Used to record them failing before the read transaction and
# passing after, on both supported DuckDB versions.
#
# Usage: Rscript dev/audit/ws132/witness_round2_finding2.R <checkout with the code> <label> [duckdb library]
# Writes dev/audit/ws132/witness_round2_f2_<label>.txt. Debug on.
a <- commandArgs(trailingOnly = TRUE)
if (length(a) >= 3L) .libPaths(c(a[[3L]], .libPaths()))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
cases <- c(
  "a view read publishes one committed state when a close is deleted during it",
  "a view read publishes the state it started on and the next read refuses a changed header or membership",
  "a view read ends its own read transaction on every exit and leaves a caller's transaction as found",
  "a commit around the start of a view read is validated cold and stores no proof",
  "a held nonmember needs a sealed close only when its decision must be generated")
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
writeLines(lines, file.path(here, sprintf("witness_round2_f2_%s.txt", a[[2L]])))
cat(lines, sep = "\n")
