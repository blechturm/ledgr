# Runs one R or Rscript child in the WS134 environment: debug checks on
# before ledgr loads, temporary files on E:. The child's output goes to the
# log and is echoed. Exit status is the child's.
#
# Usage: Rscript run_env.R <log file> <R|Rscript> [child arguments...]

args <- commandArgs(TRUE)
stopifnot(length(args) >= 2L, args[[2L]] %in% c("R", "Rscript"))
tmp <- "E:/ledgr-tmp/ws134/tmp"
dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TMPDIR = tmp, TEMP = tmp, TMP = tmp)
log <- args[[1L]]
status <- system2(file.path(R.home("bin"), args[[2L]]), shQuote(args[-(1:2)]), stdout = log, stderr = log)
cat(readLines(log, warn = FALSE), sep = "\n")
cat("-- child exit status:", status, "\n")
quit(save = "no", status = status)
