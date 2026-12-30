# One-off: run one named case of this checkout's fold-evidence topic against
# the package code of a given checkout, and keep the result. Used to record
# the round 2 witness failing before its fix and passing after.
#
# Usage: Rscript dev/audit/ws132/witness_round2.R <checkout with the code> <label> [case name]
# Writes dev/audit/ws132/witness_round2_<label>.txt. Debug on.
a <- commandArgs(trailingOnly = TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
case <- if (length(a) >= 3L) a[[3L]] else "declared projection proves its published axis flags and held suffix"
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = "E:/ledgr-tmp/ws132", TMP = "E:/ledgr-tmp/ws132", TEMP = "E:/ledgr-tmp/ws132")
suppressMessages(pkgload::load_all(a[[1L]], quiet = TRUE))
commit <- system2("git", c("-C", shQuote(a[[1L]]), "rev-parse", "--short=8", "HEAD"), stdout = TRUE)
results <- as.data.frame(suppressMessages(testthat::test_file(
  file.path(root, "tests/testthat/test-persistence-fold-evidence.R"), desc = case,
  reporter = testthat::SilentReporter$new(), load_package = "none", stop_on_failure = FALSE)))
lines <- c(
  sprintf("code at %s; case: %s", commit, case),
  sprintf("expectations %d, passed %d, failed %d, errors %d", sum(results$nb), sum(results$passed),
          sum(results$failed), sum(results$error)))
writeLines(lines, file.path(here, sprintf("witness_round2_%s.txt", a[[2L]])))
cat(lines, sep = "\n")
