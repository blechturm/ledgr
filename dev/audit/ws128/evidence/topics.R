args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 1L, Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
.libPaths(c(args[[1L]], .libPaths()))
library(ledgr)
library(testthat)
stopifnot(identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(args[[1L]])))

fault <- Sys.getenv("LEDGR_WS128_FAULT")
if (nzchar(fault)) {
  source("dev/audit/ws128/evidence/plant-fault.R")
  plant_fault(fault, Sys.getenv("LEDGR_WS128_FAULT_DIR"))
}

test_dir <- "tests/testthat"
if (length(args) == 1L) {
  topics <- c("context-pulse-data", "candidate-evidence", "selection-status-and-eligibility")
} else {
  topics <- args[-1L]
}
env <- new.env()
invisible(testthat::source_test_helpers(test_dir, env = env))
options(testthat.summary.max_reports = Inf)
failed <- FALSE
for (topic in topics) {
  cat("\n", topic, "\n", sep = "")
  result <- testthat::test_file(file.path(test_dir, paste0("test-", topic, ".R")),
    reporter = "summary", env = env, stop_on_failure = FALSE, stop_on_warning = FALSE)
  detail <- as.data.frame(result)
  fields <- c("passed", "failed", "error", "skipped", "warning")
  write.table(detail[c(fields, "test")], row.names = FALSE, quote = FALSE, sep = "\t")
  failed <- failed || any(detail$failed > 0L | detail$error)
}
quit(status = as.integer(failed))
