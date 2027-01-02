Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
args <- commandArgs(TRUE)
.libPaths(c(args, .libPaths()))
topics <- c("result-reads-and-explanations", "snapshot-identity-and-verification",
            "snapshot-point-in-time-facts", "context-inspection")
result <- testthat::test_dir("tests/testthat", package = "ledgr",
  load_package = "installed", filter = paste0("^(", paste(topics, collapse = "|"), ")$"),
  reporter = "summary", stop_on_failure = FALSE, stop_on_warning = FALSE)
rows <- as.data.frame(result)
stopifnot(setequal(rows$file, paste0("test-", topics, ".R")))
rows$skipped <- as.integer(rows$skipped)
rows$error <- as.integer(rows$error)
counts <- aggregate(cbind(passed, failed, skipped, warning, error) ~ file, rows, sum)
print(counts, row.names = FALSE)
print(colSums(counts[-1L]))
quit(status = as.integer(any(rows$failed > 0L | rows$error > 0L)))
