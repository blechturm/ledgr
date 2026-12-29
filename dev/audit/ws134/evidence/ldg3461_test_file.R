# LDG-3461 witness: run tests/testthat/test-native-run-record.R against the
# installed ledgr with TTR visible ("with") or not visible ("without").
# Run through run_env.R so LEDGR_INTERNAL_DEBUG=1 is set before ledgr loads.
#
# Usage: Rscript ldg3461_test_file.R <with|without> <worktree>

args <- commandArgs(TRUE)
mode <- args[[1L]]
worktree <- args[[2L]]
stopifnot(mode %in% c("with", "without"))
lib <- "E:/ledgr-tmp/ws134/lib"
other <- if (mode == "with") Sys.getenv("R_LIBS_USER") else "E:/ledgr-tmp/ws134/lib-nottr"
.libPaths(c(lib, other))
cat("mode:", mode, "\n")
cat(".libPaths():", .libPaths(), sep = "\n  ")
cat("\nLEDGR_INTERNAL_DEBUG:", Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")
cat("requireNamespace(\"TTR\", quietly = TRUE):", requireNamespace("TTR", quietly = TRUE), "\n")
cat("ledgr package:", find.package("ledgr"), as.character(utils::packageVersion("ledgr")), "\n")
results <- testthat::test_file(file.path(worktree, "tests/testthat/test-native-run-record.R"),
                               reporter = "summary", load_package = "installed", package = "ledgr")
cat("ledgr namespace loaded from:", getNamespaceInfo("ledgr", "path"), "\n")
cat("debug option seen by ledgr namespace: LEDGR_INTERNAL_DEBUG =", Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")
df <- as.data.frame(results)
print(df[c("test", "nb", "failed", "skipped", "error", "warning", "passed")], right = FALSE)
copy <- df[df$test == "copied runs retain ordered input fields, values and independent bindings", ]
ok <- nrow(copy) == 1L && !copy$skipped && !copy$error && copy$failed == 0L && copy$passed > 0L &&
  all(df$failed == 0L) && !any(df$error)
cat(if (ok) "LDG3461_COPY_CASE_EXECUTED_AND_PASSED" else "LDG3461_WITNESS_FAIL", "mode =", mode, "\n")
quit(save = "no", status = if (ok) 0L else 1L)
