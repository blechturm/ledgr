# Cut 39 paired statistics (LDG-3335), frozen before the first slot. Cut 38's
# script with this cut's protocol and keep rule: the full-history Sharadar run
# must save at least 5% and more than its A/A noise; no other cell may slow
# down beyond its A/A noise. Exit 1 is a timing miss, exit 3 a peak working
# set rise beyond the cell's A/A peak noise, which returns to the maintainer.
# Usage: check-pairs.R <attempt> <observations> [<A/A attempt> <A/A observations>]
args <- commandArgs(TRUE)
stopifnot(length(args) %in% c(2L, 4L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "cut39-quiet-pulses-1")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))
aa <- length(args) == 2L
read_pairs <- function(brief, sides, same) {
  result <- timing_check(protocol, brief, aa = same,
                         repo = normalizePath(file.path(harness, "..", "..", "..")))
  if (!isTRUE(result$ok)) stop("Shared timing checker refused the record")
  rows <- read.csv(file.path(brief, "raw.csv"))
  observed <- do.call(rbind, lapply(file.path(sides, paste0(rows$slot, ".csv")), read.csv))
  stopifnot(identical(observed$slot, rows$slot), identical(observed$cell, rows$cell),
            identical(observed$arm, rows$arm), all(is.finite(observed$peak_bytes)),
            all(observed$peak_bytes > 0),
            all(table(rows$cell, rows$arm) == 12L),
            setequal(unique(rows$cell), timing_read_protocol(protocol)$cells$cell))
  rows$peak_mib <- observed$peak_bytes / 2^20
  list(rows = rows, pairs = reshape(rows[c("cell", "pair", "arm", "seconds", "peak_mib")],
    idvar = c("cell", "pair"), timevar = "arm", direction = "wide"))
}
record <- read_pairs(args[[1L]], args[[2L]], aa)
calibration <- if (aa) record else read_pairs(args[[3L]], args[[4L]], TRUE)
stopifnot(identical(unique(record$rows$ledgr_commit[record$rows$arm == "base"]),
                    unique(calibration$rows$ledgr_commit)))
work <- function(x) sort(unique(paste(x$rows$cell, x$rows$work, sep = "|")))
stopifnot(identical(work(record), work(calibration)))
report <- do.call(rbind, lapply(split(record$pairs, record$pairs$cell), function(p) {
  cell <- p$cell[[1L]]
  a <- calibration$pairs[calibration$pairs$cell == cell, ]
  noise_ms <- 1000 * median(abs(a$seconds.candidate - a$seconds.base))
  noise_mib <- median(abs(a$peak_mib.candidate - a$peak_mib.base))
  changes <- 1000 * (p$seconds.candidate - p$seconds.base)
  z <- p$peak_mib.candidate - p$peak_mib.base
  change_ms <- median(changes)
  saving_pct <- 100 * median(1 - p$seconds.candidate / p$seconds.base)
  pass <- if (cell == "run_sharadar_long") saving_pct >= 5 && -change_ms > noise_ms else change_ms <= noise_ms
  data.frame(cell, base_s = median(p$seconds.base), candidate_s = median(p$seconds.candidate),
    ratio = median(p$seconds.candidate / p$seconds.base), noise_ms, change_ms, saving_pct,
    faster_pairs = sum(changes < 0), base_peak_mib = median(p$peak_mib.base),
    candidate_peak_mib = median(p$peak_mib.candidate), median_peak_change_mib = median(z),
    min_peak_change_mib = min(z), max_peak_change_mib = max(z), noise_mib,
    timing = if (aa) "A/A" else if (pass) "PASS" else "MISS",
    memory = if (aa) "A/A" else if (median(z) > noise_mib) "RETURN" else "RECORDED")
}))
print(report, row.names = FALSE)
if (any(report$timing == "MISS")) quit(status = 1L)
if (any(report$memory == "RETURN")) quit(status = 3L)
cat(if (aa) "CUT39_AA_RECORDED\n" else "CUT39_KEEP_RULE_PASS\n")
