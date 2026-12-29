setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))), "..", "..", ".."))
source("dev/audit/ws133/runtime.R")
topic <- if (length(args) >= 3L) args[[3L]] else "persistence-connections"
out <- testthat::test_dir(file.path(target, "tests/testthat"), filter = paste0("^", topic, "$"),
                         load_package = "none", reporter = "summary", stop_on_failure = FALSE)
df <- as.data.frame(out)
cat("RESULT tests", nrow(df), "failed", sum(df$failed), "errors", sum(df$error), "skipped", sum(df$skipped), "\n")
stopifnot(sum(df$failed) == 0L, !any(df$error))
