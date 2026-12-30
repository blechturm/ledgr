# Serial topic runner. The PowerShell launcher establishes R's temporary root.
a <- commandArgs(TRUE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/ws132/round1-temp",
           TMP = "E:/ledgr-tmp/ws132/round1-temp", TEMP = "E:/ledgr-tmp/ws132/round1-temp",
           LEDGR_INTERNAL_DEBUG = a[[1L]])
if (length(a) > 1L) .libPaths(c(a[[2L]], .libPaths()))
suppressMessages(pkgload::load_all(".", quiet = TRUE, compile = FALSE))
cat("DuckDB", as.character(packageVersion("duckdb")), "debug", a[[1L]], "\n")
result <- testthat::test_file("tests/testthat/test-persistence-fold-evidence.R",
                             reporter = "summary", stop_on_failure = FALSE)
counts <- as.data.frame(result)
counts <- counts[c("test", "nb", "failed", "error", "warning", "skipped", "passed")]
write.csv(counts, sprintf("dev/audit/ws132/topic_round1_%s_debug%s.csv",
                         packageVersion("duckdb"), a[[1L]]), row.names = FALSE)
print(colSums(counts[c("nb", "failed", "error", "warning", "skipped", "passed")]))
if (any(counts$failed > 0L | counts$error)) quit(status = 1L)
