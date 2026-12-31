# Adapted from dev/bench/cut57/check-pairs.R; differences in night/codex_report_prep_1.md.
# Usage: Rscript <this script> <attempt> <full candidate commit> [<A/A attempt>]
status <- tryCatch(local({
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L), grepl("^[0-9a-f]{40}$", args[[2L]]))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "..", "..", "bench", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "ws9-verified-open-1")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))

checked <- function(dir, aa) {
  attempt <- basename(normalizePath(dir, winslash = "/", mustWork = TRUE))
  session <- timing_read_kv(file.path(dir, "session.csv"))
  stopifnot(identical(paste0("attempt-", session$attempt), attempt),
            identical(session$label, if (aa) "calibration" else "comparison"))
  res <- timing_check(protocol, dir, aa = aa,
                      repo = normalizePath(file.path(harness, "..", "..", "..")))
  if (!isTRUE(res$ok)) stop("Shared timing checker refused the record")
  read.csv(file.path(dir, "raw.csv"))
}
paired <- function(rows) {
  d <- reshape(rows[c("cell", "pair", "arm", "seconds")],
               idvar = c("cell", "pair"), timevar = "arm", direction = "wide")
  d$diff_ms <- 1000 * (d$seconds.candidate - d$seconds.base)
  d
}
aa <- length(args) == 2L
r <- checked(args[[1L]], aa = aa)
matrix <- read.csv(file.path(protocol, "matrix.csv"))
stopifnot(setequal(matrix$cell, unique(r$cell)), nrow(matrix) == 6L, all(matrix$pairs == 12L),
          nrow(r) == 2L * sum(matrix$pairs), setequal(matrix$cell,
            c("tiny_bars", "tiny_facts", "sharadar_default", "sharadar_one", "sharadar_four", "large_facts")),
          identical(unique(r$ledgr_commit[r$arm == "base"]), "be7c1d873846ff886f0a34719b5d038ce62e952c"),
          identical(unique(r$ledgr_commit[r$arm == "candidate"]),
                    if (aa) unique(r$ledgr_commit[r$arm == "base"]) else args[[2L]]))
d <- paired(r)
calibration <- if (aa) r else checked(args[[3L]], aa = TRUE)
if (!aa) {
  baseline <- unique(r$ledgr_commit[r$arm == "base"])
  stopifnot(identical(unique(calibration$ledgr_commit), baseline))
  same_work <- merge(unique(r[c("cell", "work")]), unique(calibration[c("cell", "work")]), by = "cell")
  stopifnot(nrow(same_work) == length(unique(r$cell)), identical(same_work$work.x, same_work$work.y))
}
noise <- paired(calibration)
noise <- tapply(abs(noise$diff_ms), noise$cell, median)
records <- lapply(file.path(args[[1L]], "observations", paste0(r$slot, ".csv")), read.csv)
obs <- do.call(rbind, records)
stopifnot(all(c("attempt", "label", "attempt_ordinal") %in% names(obs)))
stopifnot(identical(obs$slot, r$slot), identical(obs$cell, r$cell),
          all(obs$attempt == normalizePath(args[[1L]], winslash = "/")),
          all(obs$label == if (aa) "calibration" else "comparison"),
          all(obs$attempt_ordinal == sub("^attempt-", "", basename(args[[1L]]))),
          identical(obs$arm, r$arm), all(is.finite(obs$peak_bytes)), all(obs$peak_bytes > 0),
          all(obs$threads[r$cell == "sharadar_one"] == 1L),
          all(obs$threads[r$cell == "sharadar_four"] == 4L))
stopifnot(all(vapply(split(obs$threads, obs$cell), function(x) {
  all(is.finite(x) & x >= 1L) && length(unique(x)) == 1L
}, TRUE)))
peak <- with(obs, tapply(peak_bytes / 2^20, list(cell, arm), median))
cells <- unique(r$cell)
stopifnot(all(cells %in% names(noise)))
ans <- data.frame(cell = cells, noise_ms = unname(noise[cells]),
                  median_change_ms = unname(tapply(d$diff_ms, d$cell, median)[cells]),
                  base_peak_mib = peak[cells, "base"], candidate_peak_mib = peak[cells, "candidate"])
ans$result <- if (aa) "A/A" else "RECORD_ONLY"
tiny <- startsWith(ans$cell, "tiny_")
ans$result[tiny] <- ifelse(ans$noise_ms[tiny] <= 5 & (aa | ans$median_change_ms[tiny] <= 10),
                          if (aa) "A/A" else "PASS", "MISS")
if (!aa) {
  main <- ans$cell == "sharadar_default"
  ans$result[main] <- ifelse(-ans$median_change_ms[main] > ans$noise_ms[main] &
                              ans$candidate_peak_mib[main] <= ans$base_peak_mib[main], "PASS", "MISS")
  one <- ans$cell == "sharadar_one" & ans$median_change_ms > 0
  ans$result[one] <- "MAINTAINER"
}
cat("PAIR CHECK VALID\n")
print(ans, row.names = FALSE)
if (anyNA(ans$result)) stop("Missing pair result")
miss <- any(ans$result %in% c("MISS", "MAINTAINER"))
cat(if (miss) "PAIR CHECK MISS\n" else "PAIR CHECK PASS\n")
if (miss) 1L else 0L
}), error = function(e) { message("PAIR CHECK INVALID"); 2L })
quit(save = "no", status = status)
