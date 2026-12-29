library(ledgr)
stopifnot(identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(.libPaths()[1L])),
          Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
cat("Installed ledgr", as.character(packageVersion("ledgr")), "| R", as.character(getRversion()),
    "| debug", Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")
result <- testthat::test_file("tests/testthat/test-promotion-commit-and-audit.R", reporter = "summary")
counts <- as.data.frame(result)[c("test", "failed", "skipped", "error", "warning", "passed")]
print(counts, row.names = FALSE, right = FALSE)
if (any(counts$failed != 0L | counts$error | counts$warning != 0L)) quit(status = 1L)
