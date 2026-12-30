# Usage: Rscript --vanilla schur.R worker <library> <root> <observations> | parent <library> <root> <observations> | check <root> <observations> <base SHA> <candidate SHA> [rehearsal|raw.csv]
# Full-run subset only: the envelope-clock question is in the draft protocol.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 4L, a[1] %in% c("worker", "parent", "check"))
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
root <- normalizePath(a[if (a[1] == "check") 2L else 3L], winslash = "/", mustWork = TRUE)
source(file.path(root, "dev/bench/timing/protocol.R"))
draft <- file.path(root, "dev/audit/ws3_ws9/protocol_draft/ws9-schur-1")
spec <- timing_read_protocol(draft)
stopifnot(!length(spec$problems))
source(file.path(draft, "workloads.R"))
if (a[1] == "worker") {
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
  suppressPackageStartupMessages(library(ledgr, lib.loc = a[2]))
  Sys.setenv(WS9_SCHUR_OBSERVATIONS = normalizePath(a[4], winslash = "/", mustWork = TRUE))
  work <- tempfile("composed_", tmpdir = a[4]); dir.create(work)
  result <- tryCatch(schur_observe(work, composed = TRUE, stamp = "SOURCE_COMMIT.txt"),
    finally = unlink(work, recursive = TRUE))
  cat("COMPOSED_RUN", result$seconds[["run"]], result$work, "\n")
} else if (a[1] == "parent") {
  # Temporary serial dispatcher; no handwritten window is launched here.
  for (i in seq_len(5L)) {
    status <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(self), "worker", shQuote(a[2:4])), timeout = 120)
    if (status != 0L) stop("composed worker failed: ", status)
  }
} else {
  stopifnot(length(a) == 6L, grepl("^[0-9a-f]{40}$", a[4]), grepl("^[0-9a-f]{40}$", a[5]), a[4] != a[5])
  rehearsal <- identical(a[6], "rehearsal")
  files <- list.files(a[3], pattern = "^observation_.*[.]rds$", full.names = TRUE)
  rows <- lapply(files, readRDS)
  expected <- if (rehearsal) c(1L, 1L, 1L) else c(spec$pairs, spec$pairs, 5L)
  cases <- c(paste(a[4], "handwritten"), paste(a[5], "handwritten"), paste(a[5], "composed"))
  observed <- vapply(rows, function(x) paste(x$build, x$rule), "")
  if (length(rows) != sum(expected) || any(!observed %in% cases) ||
      !identical(as.integer(table(factor(observed, levels = cases))), expected)) stop("missing or unexpected observation")
  for (x in rows) {
    stopifnot(identical(x$cell, "run_schur"), identical(x$clock, "run"),
      length(x$seconds) == 1L, is.finite(x$seconds), x$seconds > 0,
      length(x$economics) == 4L, all(vapply(x$economics, function(y) length(y[[2]]) > 0L, TRUE)))
    if (!identical(x$work, paste("run", "schur", 4L, cut52_hash(x$economics), sep = "|"))) stop("economic projection hash differs")
    if (!identical(x$economics, rows[[1]]$economics)) stop("three-case economic projection differs")
  }
  if (!rehearsal) {
    raw <- read.csv(a[6], stringsAsFactors = FALSE)
    stopifnot(nrow(raw) == 2L * spec$pairs, all(raw$outcome == "ok"),
      all(raw$cell == "run_schur"), all(raw$clock == "run"),
      all(raw$work == rows[[1]]$work), all(is.finite(raw$seconds)), all(raw$seconds > 0),
      all(raw$ledgr_commit == ifelse(raw$arm == "base", a[4], a[5])))
    stopifnot(all(table(factor(raw$arm, levels = c("base", "candidate"))) == spec$pairs))
  }
  cat(if (rehearsal) "REHEARSAL_ECONOMICS_EQUAL" else "SCHUR_RUN_ECONOMICS_EQUAL", length(rows), "observations\n")
  # Descriptive ratios only; confirmation needs two valid complete records.
  if (!rehearsal) {
    med <- vapply(cases, function(k) median(vapply(rows[observed == k], function(x) x$seconds, 0)), 0)
    print(c(build = med[2]/med[1], helper = med[3]/med[2], original = med[3]/med[1]))
  }
}
