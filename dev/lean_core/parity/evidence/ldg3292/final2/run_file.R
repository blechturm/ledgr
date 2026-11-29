# Runs test files on an installed build, as R CMD check does (helpers and
# tests evaluated with the ledgr namespace as parent):
#   Rscript run_file.R <lib> <out csv> <test file or "ALL">
a <- commandArgs(TRUE)
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(testthat))
tdir <- "C:/Users/maxth/ledgr-wt/cut28-switch/tests/testthat"
res <- if (identical(a[[3L]], "ALL")) {
  testthat::test_dir(tdir, package = "ledgr", load_package = "installed", reporter = "silent", stop_on_failure = FALSE)
} else {
  testthat::test_file(a[[3L]], package = "ledgr", load_package = "installed", reporter = "silent", stop_on_failure = FALSE)
}
res <- as.data.frame(res)
res$ok <- res$failed == 0 & !res$error
utils::write.csv(res[, c("file", "test", "nb", "failed", "skipped", "error", "ok", "real")], a[[2L]], row.names = FALSE)
cat(sprintf("mode %s: %d files, %d blocks, %d failing, %d skipped, %.0f s\n", Sys.getenv("LEDGR_INTERNAL_DEBUG"),
  length(unique(res$file)), nrow(res), sum(!res$ok & !res$skipped), sum(res$skipped), sum(res$real)))
bad <- res[!res$ok & !res$skipped, c("file", "test")]
if (nrow(bad)) cat(paste0("  FAIL ", bad$file, ": ", bad$test), sep = "\n")
