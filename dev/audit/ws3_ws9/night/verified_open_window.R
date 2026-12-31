# Orchestrate the existing verified-open preflight and timing runner.
# Each authorized execution uses a fresh report directory.
args <- commandArgs(TRUE)
prefixes <- c("--protocol=", "--base=", "--candidate=", "--label=", "--out=")
stopifnot(length(args) == 6L, all(startsWith(args[1:5], prefixes)))
values <- substring(args[1:5], nchar(prefixes) + 1L)
protocol <- normalizePath(values[[1L]], winslash = "/", mustWork = TRUE)
out <- values[[5L]]
registry <- normalizePath(args[[6L]], winslash = "/", mustWork = TRUE)
attempt <- file.path(out, "attempt-1")
stopifnot(!file.exists(attempt))
rscript <- file.path(R.home("bin"), "Rscript.exe")
preflight <- processx::run(rscript, c("--vanilla",
  normalizePath("dev/audit/ws3_ws9/night/measure/verified-open-preflight.R", winslash = "/", mustWork = TRUE),
  paste0("--protocol=", protocol), args[4:5], registry), error_on_status = FALSE)
cat(preflight$stderr, file = stderr())
if (preflight$status != 0L) quit(save = "no", status = preflight$status)
receipt <- sub("[\r\n]+$", "", preflight$stdout)
stopifnot(length(receipt) == 1L, file_test("-f", receipt))
cat("Verified-open receipt: ", receipt, "\n", sep = "")
args[[1L]] <- paste0("--protocol=", protocol)
runner <- processx::run(rscript, c("dev/bench/timing/runner.R", args[1:5]),
  env = c("current", CUT33_INPUTS = registry, CUT33_RECEIPT = receipt),
  stdout = "", stderr = "", error_on_status = FALSE)
if (runner$status == 0L) stopifnot(file_test("-f", file.path(attempt, "session.csv")))
if (dir.exists(attempt)) stopifnot(file.copy(receipt, file.path(attempt, "preflight-receipt.rds")))
quit(save = "no", status = runner$status)
