# Usage: Rscript schur.R worker <library> <root> <observations> <token> <run|fold> | parent <library> <root> <observations> [rehearsal] | check <root> <observations> <base SHA> <candidate SHA> <rehearsal|raw.csv>
a <- commandArgs(TRUE)
stopifnot(length(a) >= 4L, a[1] %in% c("worker", "parent", "check"))
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
root <- normalizePath(a[if (a[1] == "check") 2L else 3L], winslash = "/", mustWork = TRUE)
source(file.path(root, "dev/bench/timing/protocol.R"))
draft <- file.path(root, "dev/audit/ws3_ws9/protocol_draft/ws9-schur-1")
spec <- timing_read_protocol(draft)
stopifnot(!length(spec$problems))
source(file.path(draft, "workloads.R"))
scope_of <- function(dir) digest::digest(normalizePath(dir, winslash = "/"), serialize = FALSE)
if (a[1] == "worker") {
  stopifnot(length(a) == 6L, nzchar(a[5]), a[6] %in% c("run", "fold"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "0", WS9_SCHUR_TOKEN = a[5], WS9_SCHUR_OBSERVATIONS = a[4])
  suppressPackageStartupMessages(library(ledgr, lib.loc = a[2]))
  work <- tempfile("composed_", tmpdir = a[4]); dir.create(work)
  result <- tryCatch(schur_observe(work, TRUE, "SOURCE_COMMIT.txt", a[6]),
    finally = unlink(work, recursive = TRUE))
  cat("COMPOSED", a[6], result$seconds, result$work, "\n")
} else if (a[1] == "parent") {
  file <- file.path(a[4], "launches.csv")
  if (file.exists(file)) stop("launch file already exists")
  clocks <- rep(c("run", "fold"), each = if (length(a) == 5L && a[5] == "rehearsal") 1L else 5L)
  launches <- data.frame(seq = integer(), token = character(), start = double(), clock = character(), launch = character())
  for (i in seq_along(clocks)) {
    token <- paste(scope_of(a[4]), digest::digest(list(Sys.getpid(), Sys.time(), runif(1))), sep = ":")
    launches[i, ] <- list(i, token, as.numeric(Sys.time()), clocks[i], "")
    write.csv(launches, file, row.names = FALSE) # Record before launch and before accepting results.
    status <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(self), "worker", shQuote(a[2:4]), token, clocks[i]), timeout = 120)
    if (status != 0L) stop("composed worker failed: ", status)
    xs <- lapply(list.files(a[4], "^observation_.*rds$", full.names = TRUE), readRDS)
    hit <- Filter(function(x) identical(x$token, token) && identical(x$clock, clocks[i]), xs)
    if (length(hit) != 1L) stop("worker token missing or repeated")
    launches$launch[i] <- hit[[1]]$launch
    write.csv(launches, file, row.names = FALSE)
  }
} else {
  stopifnot(length(a) == 6L, grepl("^[0-9a-f]{40}$", a[4]), grepl("^[0-9a-f]{40}$", a[5]), a[4] != a[5])
  rehearsal <- identical(a[6], "rehearsal")
  rows <- lapply(list.files(a[3], "^observation_.*[.]rds$", full.names = TRUE), readRDS)
  expected <- if (rehearsal) c(1L, 1L, 1L) else c(spec$pairs, spec$pairs, 5L)
  cases <- c(paste(a[4], "handwritten"), paste(a[5], "handwritten"), paste(a[5], "composed"))
  observed <- vapply(rows, function(x) paste(x$build, x$rule), "")
  clock <- vapply(rows, function(x) x$clock, "")
  stopifnot(length(rows) == 2L * sum(expected), all(clock %in% c("run", "fold")))
  launch <- vapply(rows, function(x) if (is.null(x$launch)) "" else x$launch, "")
  if (anyNA(launch) || any(!grepl("^[1-9][0-9]*@[1-9][0-9]*$", launch)) ||
      anyDuplicated(launch)) stop("missing or repeated process identity")
  launches <- read.csv(file.path(a[3], "launches.csv"), stringsAsFactors = FALSE)
  comp <- which(observed == cases[3L]); tokens <- vapply(rows[comp], function(x) x$token, "")
  m <- match(tokens, launches$token)
  stopifnot(identical(launches$seq, seq_len(2L * expected[3L])), !anyDuplicated(launches$token),
    all(startsWith(launches$token, paste0(scope_of(a[3]), ":"))), all(is.finite(launches$start)),
    all(diff(launches$start) >= 0), !anyNA(m), !anyDuplicated(m), length(m) == nrow(launches),
    identical(launch[comp], launches$launch[m]), identical(clock[comp], launches$clock[m]))
  for (x in rows) {
    n <- if (x$clock == "run") 4L else 7L
    stopifnot(identical(x$cell, paste0(x$clock, "_schur")),
      length(x$seconds) == 1L, is.finite(x$seconds), x$seconds > 0, length(x$economics) == n)
    stopifnot(all(vapply(x$economics, function(y) length(y) == 9L && length(y[[2]]) > 0L &&
      is.numeric(y[[9]]) && length(y[[9]]) == length(y[[6]]) && all(is.finite(y[[9]])), TRUE)))
    if (!identical(x$work, paste(x$clock, "schur", n, cut52_hash(x$economics), sep = "|"))) stop("economic projection hash differs")
    if (!all(vapply(x$economics, identical, TRUE, rows[[1]]$economics[[1]]))) stop("three-case economic projection differs")
    if (x$clock == "fold") {
      if (!identical(x$retained, lapply(x$economics, `[`, 1:2))) stop("retained sweep equity differs")
      stopifnot(length(x$engines) == 7L, all(is.finite(x$engines)), all(x$engines > 0),
        identical(x$seconds, sum(x$engines)), length(x$sweep_ids) == 7L,
        is.character(x$sweep_ids), all(nzchar(x$sweep_ids)), !anyDuplicated(x$sweep_ids))
    }
  }
  if (!rehearsal) {
    raw_all <- read.csv(a[6], colClasses = "character", stringsAsFactors = FALSE)
    raw_all$seconds <- as.numeric(raw_all$seconds)
    stopifnot(nrow(raw_all) == 4L * spec$pairs, all(raw_all$clock %in% c("run", "fold")))
  }
  for (cl in c("run", "fold")) {
    ix <- which(clock == cl)
    if (any(!observed[ix] %in% cases) ||
        !identical(as.integer(table(factor(observed[ix], levels = cases))), expected)) stop("missing or unexpected observation")
    if (!rehearsal) {
      raw <- raw_all[raw_all$clock == cl, ]
      stopifnot(nrow(raw) == 2L * spec$pairs, all(raw$outcome == "ok"), all(raw$cell == paste0(cl, "_schur")),
        all(raw$work == rows[[ix[1]]]$work), all(is.finite(raw$seconds)), all(raw$seconds > 0),
        all(raw$ledgr_commit == ifelse(raw$arm == "base", a[4], a[5])))
      stopifnot(all(table(factor(raw$arm, levels = c("base", "candidate"))) == spec$pairs))
      # PID is exact; ps and the harness's integer creation time may differ by 1 ms.
      hand <- ix[observed[ix] != cases[3L]]
      matched <- vapply(strsplit(launch[hand], "@", fixed = TRUE), function(p) {
        hit <- which(raw$pid == p[1] & abs(as.numeric(raw$created) - as.numeric(p[2])) <= 1)
        if (length(hit) == 1L) hit else NA_integer_
      }, 1L)
      if (anyNA(matched) || anyDuplicated(matched) ||
          !identical(vapply(rows[hand], function(x) x$build, ""), raw$ledgr_commit[matched])) stop("handwritten process identities differ from paired record")
      if (!identical(vapply(rows[hand], function(x) x$seconds, 0), raw$seconds[matched])) stop("handwritten seconds differ from paired record")
      med <- c(median(raw$seconds[raw$arm == "base"]), median(raw$seconds[raw$arm == "candidate"]),
        median(vapply(rows[ix[observed[ix] == cases[3L]]], function(x) x$seconds, 0)))
      print(c(build = med[2]/med[1], helper = med[3]/med[2], original = med[3]/med[1]))
    }
  }
  cat(if (rehearsal) "REHEARSAL_ECONOMICS_EQUAL" else "SCHUR_ECONOMICS_EQUAL", length(rows), "observations\n")
}
