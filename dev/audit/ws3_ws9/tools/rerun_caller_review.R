# Rerun the independent caller-connection review's probe, unchanged, on
# another installed build or DuckDB release, and diff its observations
# against the review's record.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/rerun_caller_review.R <ledgr library> <repository root> <out csv> [pinned DuckDB library]
#
# The review's own checker (caller_review/check.ps1) sets the environment in
# PowerShell; this does the same from R so the pinned DuckDB can be put first
# through R_LIBS. One child process, disposable stores, seconds. Exits 1 when
# the observations differ from the record.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 3L)
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/"); out <- a[[3L]]
review <- file.path(root, "dev/spikes/shared_settings/caller_review")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", LC_ALL = "C")
if (length(a) >= 4L) Sys.setenv(R_LIBS = normalizePath(a[[4L]], winslash = "/"))
status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(file.path(review, "probe.R")), shQuote(lib), shQuote(out)))
if (!identical(as.integer(status), 0L)) { cat("The review's probe failed to run, status", status, "\n"); quit(status = 2L, save = "no") }
read <- function(path) utils::read.csv(path, stringsAsFactors = FALSE, colClasses = "character")
recorded <- read(file.path(review, "observations.csv")); now <- read(out)
key <- function(x) paste(x$case, x$observation, sep = " | ")
stopifnot(!anyDuplicated(key(recorded)), !anyDuplicated(key(now)))
for (k in setdiff(key(recorded), key(now))) cat("only in the record:", k, "\n")
for (k in setdiff(key(now), key(recorded))) cat("only in this run:  ", k, "\n")
both <- intersect(key(recorded), key(now))
differ <- both[recorded$value[match(both, key(recorded))] != now$value[match(both, key(now))]]
for (k in differ) cat("differs:", k, "\n   record:  ", recorded$value[match(k, key(recorded))], "\n   this run:", now$value[match(k, key(now))], "\n")
n <- length(differ) + length(setdiff(key(recorded), key(now))) + length(setdiff(key(now), key(recorded)))
cat(sprintf("%d observations compared, %d differences\n", length(both), n))
if (n > 0L) quit(status = 1L, save = "no")
