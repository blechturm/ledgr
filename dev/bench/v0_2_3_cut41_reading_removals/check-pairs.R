# Cut 41 paired statistics (LDG-3337), frozen before the first slot.
# Keep rule (cut decision 6): with d_i = 1000 * (candidate - base) seconds per
# pair and N = median(abs(d_i)) of the same cell's baseline A/A record, keep
# only if median(d_i) <= N in every cell and, for
# run_sharadar_long_unscheduled, -median(d_i) > N and sum(d_i < 0) >= 7.
# Peak working set (decision 7): a median paired rise above the cell's A/A
# peak noise returns to the maintainer. Host (decision 8): any foreign R
# process annotated in raw.csv or host.csv of either window returns the
# window. Exit 1 is a timing miss, 3 a peak return, 4 a host return; a
# refused record stops with an error. KEEP is printed only when none applies.
# Usage: check-pairs.R <attempt> <observations> [<A/A attempt> <A/A observations>]
#        check-pairs.R --probe     (the decision logic on synthetic records)
args <- commandArgs(TRUE)
main_cell <- "run_sharadar_long_unscheduled"
cells <- c("run_sharadar_long", "run_sharadar_short", "run_dense", "sweep_sharadar_short", "sweep_dense", main_cell)

# One row per cell from the comparative pairs `p` and the A/A pairs `a`
# (columns cell, pair, seconds.base, seconds.candidate, peak_mib.base,
# peak_mib.candidate).
cut41_report <- function(p, a, aa) {
  stopifnot(setequal(unique(p$cell), cells), setequal(unique(a$cell), cells),
            all(table(p$cell) == 12L), all(table(a$cell) == 12L))
  do.call(rbind, lapply(cells, function(cell) {
    x <- p[p$cell == cell, ]
    y <- a[a$cell == cell, ]
    noise_ms <- median(abs(1000 * (y$seconds.candidate - y$seconds.base)))
    noise_mib <- median(abs(y$peak_mib.candidate - y$peak_mib.base))
    d <- 1000 * (x$seconds.candidate - x$seconds.base)
    z <- x$peak_mib.candidate - x$peak_mib.base
    pass <- median(d) <= noise_ms && (cell != main_cell || (-median(d) > noise_ms && sum(d < 0) >= 7L))
    data.frame(cell, base_s = median(x$seconds.base), candidate_s = median(x$seconds.candidate),
      noise_ms, change_ms = median(d), saving_pct = 100 * median(1 - x$seconds.candidate / x$seconds.base),
      faster_pairs = sum(d < 0), base_peak_mib = median(x$peak_mib.base),
      candidate_peak_mib = median(x$peak_mib.candidate), median_peak_change_mib = median(z),
      min_peak_change_mib = min(z), max_peak_change_mib = max(z), noise_mib,
      timing = if (aa) "A/A" else if (pass) "PASS" else "MISS",
      memory = if (aa) "A/A" else if (median(z) > noise_mib) "RETURN" else "RECORDED")
  }))
}

# The foreign-R rule on one window's raw rows and host snapshots: every slot
# has its own snapshot, and no row of either file names another R process.
cut41_host <- function(raw, host) {
  if (sum(host$phase == "before") != 1L || sum(host$phase == "after") != 1L ||
      !setequal(as.character(host$slot[host$phase == "during"]), as.character(raw$slot)) ||
      anyDuplicated(host$slot[host$phase == "during"])) stop("Required host evidence is missing")
  seen <- function(x) !is.na(x) & nzchar(trimws(x))
  if (any(seen(raw$foreign_r)) || any(seen(host$foreign_r))) "RETURN" else "CLEAR"
}

# The outcome of one comparison: the exit status and the line printed.
cut41_outcome <- function(report, host, aa) {
  if (any(host == "RETURN")) return(list(status = 4L, line = "CUT41_HOST_RETURN"))
  if (any(report$timing == "MISS")) return(list(status = 1L, line = "CUT41_TIMING_MISS"))
  if (any(report$memory == "RETURN")) return(list(status = 3L, line = "CUT41_MEMORY_RETURN"))
  list(status = 0L, line = if (aa) "CUT41_AA_RECORDED" else "CUT41_KEEP")
}

if (identical(args, "--probe")) {
  # Checker probes: synthetic records, A/A noise 1 ms and 1 MiB in every cell.
  pairs <- function(ms = 0, mib = 0, cell = cells) do.call(rbind, lapply(cell, function(k) data.frame(cell = k, pair = 1:12,
    seconds.base = 10, seconds.candidate = 10 + rep_len(ms, 12L) / 1000, peak_mib.base = 100,
    peak_mib.candidate = 100 + rep_len(mib, 12L))))
  set <- function(p, cell, ms = NULL, mib = NULL) {
    if (!is.null(ms)) p$seconds.candidate[p$cell == cell] <- 10 + rep_len(ms, 12L) / 1000
    if (!is.null(mib)) p$peak_mib.candidate[p$cell == cell] <- 100 + rep_len(mib, 12L)
    p
  }
  a <- pairs(ms = rep(c(1, -1), 6L), mib = rep(c(1, -1), 6L))
  good <- set(pairs(), main_cell, ms = -2)
  raw <- data.frame(slot = as.character(1:144), foreign_r = "")
  host <- data.frame(phase = c("before", rep("during", 144L), "after"), slot = c(NA, 1:144, NA), foreign_r = "")
  hit <- function(x, col) { x[[col]][[7L]] <- "Rscript.exe:1@1"; x }
  cases <- list(
    "control: saving 2 ms, nothing else" = list(good, raw, host, "CUT41_KEEP"),
    "regression cell 2 ms slower" = list(set(good, "run_dense", ms = 2), raw, host, "CUT41_TIMING_MISS"),
    "regression cell exactly at its noise" = list(set(good, "run_dense", ms = 1), raw, host, "CUT41_KEEP"),
    "main saving equal to noise" = list(set(good, main_cell, ms = -1), raw, host, "CUT41_TIMING_MISS"),
    "main cell unchanged" = list(set(good, main_cell, ms = 0), raw, host, "CUT41_TIMING_MISS"),
    "six pairs faster, six slower" = list(set(good, main_cell, ms = rep(c(-10, 2), 6L)), raw, host, "CUT41_TIMING_MISS"),
    "peak rise 2 MiB" = list(set(good, "sweep_dense", mib = 2), raw, host, "CUT41_MEMORY_RETURN"),
    "foreign R in one raw row" = list(good, hit(raw, "foreign_r"), host, "CUT41_HOST_RETURN"),
    "foreign R in one host snapshot" = list(good, raw, hit(host, "foreign_r"), "CUT41_HOST_RETURN"))
  ok <- TRUE
  for (name in names(cases)) {
    k <- cases[[name]]
    got <- cut41_outcome(cut41_report(k[[1L]], a, FALSE), c(cut41_host(k[[2L]], k[[3L]]), "CLEAR"), FALSE)$line
    cat(sprintf("%-40s %-20s %s\n", name, got, if (identical(got, k[[4L]])) "as required" else "WRONG"))
    ok <- ok && identical(got, k[[4L]])
  }
  refused <- inherits(try(cut41_host(raw, host[-5L, ]), silent = TRUE), "try-error")
  cat(sprintf("%-40s %-20s %s\n", "one slot's host snapshot missing", if (refused) "refused" else "accepted",
              if (refused) "as required" else "WRONG"))
  if (!ok || !refused) quit(status = 1L)
  cat("CUT41_PROBES_PASS\n")
  quit(status = 0L)
}

stopifnot(length(args) %in% c(2L, 4L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "timing"), winslash = "/")
# Cut 42 decision (9): this checker locates the successor protocol. Records
# of protocol 1 are checked with this file as it was at 5841f5b7, run in that
# tree. Nothing else changed here.
protocol <- file.path(harness, "protocols", "cut41-reading-removals-2")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))
aa <- length(args) == 2L
read_pairs <- function(brief, sides, same) {
  result <- timing_check(protocol, brief, aa = same,
                         repo = normalizePath(file.path(harness, "..", "..", "..")))
  if (!isTRUE(result$ok)) stop("Shared timing checker refused the record")
  rows <- read.csv(file.path(brief, "raw.csv"), colClasses = c(foreign_r = "character"))
  host <- read.csv(file.path(brief, "host.csv"), colClasses = c(foreign_r = "character"))
  observed <- do.call(rbind, lapply(file.path(sides, paste0(rows$slot, ".csv")), read.csv))
  stopifnot(identical(observed$slot, rows$slot), identical(observed$cell, rows$cell),
            identical(observed$arm, rows$arm), all(is.finite(observed$peak_bytes)),
            all(observed$peak_bytes > 0), nrow(rows) == 144L, all(rows$outcome == "ok"),
            all(table(rows$cell, rows$arm) == 12L),
            setequal(unique(rows$cell), timing_read_protocol(protocol)$cells$cell),
            setequal(unique(rows$cell), cells))
  rows$peak_mib <- observed$peak_bytes / 2^20
  list(rows = rows, host = cut41_host(rows, host),
    pairs = reshape(rows[c("cell", "pair", "arm", "seconds", "peak_mib")],
      idvar = c("cell", "pair"), timevar = "arm", direction = "wide"))
}
record <- read_pairs(args[[1L]], args[[2L]], aa)
calibration <- if (aa) record else read_pairs(args[[3L]], args[[4L]], TRUE)
stopifnot(identical(unique(record$rows$ledgr_commit[record$rows$arm == "base"]),
                    unique(calibration$rows$ledgr_commit)))
work <- function(x) sort(unique(paste(x$rows$cell, x$rows$work, sep = "|")))
stopifnot(identical(work(record), work(calibration)), length(work(record)) == 6L)
report <- cut41_report(record$pairs, calibration$pairs, aa)
print(report, row.names = FALSE)
cat(sprintf("host: this window %s, A/A window %s\n", record$host, calibration$host))
outcome <- cut41_outcome(report, c(record$host, calibration$host), aa)
cat(outcome$line, "\n", sep = "")
quit(status = outcome$status)
