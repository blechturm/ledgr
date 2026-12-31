# Check each manifest once before the night launches any consumer.
source("dev/audit/ws3_ws9/night/measure/common.R")
paths <- commandArgs(TRUE)
stopifnot(length(paths) > 0L, !anyDuplicated(paths))
for (path in paths) invisible(measure_read_rds(path, verify_digest = TRUE))
cat("Reads manifest inventory passed for", length(paths), "manifests\n")
