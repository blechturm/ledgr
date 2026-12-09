# Cut 36 paired statistics (LDG-3332). The formulas are frozen here before
# the first slot; protocol.md states them in words.
# Usage: Rscript --vanilla check-pairs.R <attempt> <observations> [<A/A attempt>]
# With two arguments the attempt is the same-build A/A record itself.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "cut36-feature-inputs-1")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))

checked <- function(dir, aa) {
  res <- timing_check(protocol, dir, aa = aa,
                      repo = normalizePath(file.path(harness, "..", "..", "..")))
  if (!isTRUE(res$ok)) stop("Shared timing checker refused the record")
  read.csv(file.path(dir, "raw.csv"))
}
paired <- function(rows) {
  d <- reshape(rows[c("cell", "pair", "arm", "seconds")],
               idvar = c("cell", "pair"), timevar = "arm", direction = "wide")
  d$diff_ms <- 1000 * (d$seconds.candidate - d$seconds.base)
  d$saving_pct <- 100 * (1 - d$seconds.candidate / d$seconds.base)
  d
}
aa <- length(args) == 2L
r <- checked(args[[1L]], aa = aa)
d <- paired(r)
calibration <- if (aa) r else checked(args[[3L]], aa = TRUE)
if (!aa) {
  # The comparative record and its noise record share the baseline and work.
  baseline <- unique(r$ledgr_commit[r$arm == "base"])
  stopifnot(length(baseline) == 1L, identical(unique(calibration$ledgr_commit), baseline))
  same_work <- merge(unique(r[c("cell", "work")]), unique(calibration[c("cell", "work")]), by = "cell")
  stopifnot(nrow(same_work) == length(unique(r$cell)), identical(same_work$work.x, same_work$work.y))
}
noise <- paired(calibration)
noise <- tapply(abs(noise$diff_ms), noise$cell, median)
obs <- do.call(rbind, lapply(file.path(args[[2L]], paste0(r$slot, ".csv")), read.csv))
stopifnot(identical(obs$slot, r$slot), identical(obs$cell, r$cell), identical(obs$arm, r$arm),
          all(is.finite(obs$peak_bytes)), all(obs$peak_bytes > 0))
peak <- with(obs, tapply(peak_bytes / 2^20, list(cell, arm), median))
cells <- unique(r$cell)
main <- "run_sharadar_short"
stopifnot(all(cells %in% names(noise)), aa || main %in% cells)
ans <- data.frame(cell = cells, base_median_s = unname(tapply(d$seconds.base, d$cell, median)[cells]),
                  noise_ms = unname(noise[cells]),
                  median_change_ms = unname(tapply(d$diff_ms, d$cell, median)[cells]),
                  median_saving_pct = unname(tapply(d$saving_pct, d$cell, median)[cells]),
                  pairs_faster = unname(tapply(d$diff_ms < 0, d$cell, sum)[cells]),
                  base_peak_mib = peak[cells, "base"], candidate_peak_mib = peak[cells, "candidate"])
if (aa) {
  ans$result <- "A/A"
} else {
  is_main <- ans$cell == main
  ans$result <- ifelse(ans$median_change_ms > ans$noise_ms, "MISS", "PASS")
  ans$result[is_main] <- if (ans$median_saving_pct[is_main] >= 5 &&
                             -ans$median_change_ms[is_main] > ans$noise_ms[is_main]) "PASS" else "MISS"
}
print(ans, row.names = FALSE)
if (anyNA(ans$result) || any(ans$result == "MISS")) quit(status = 1L)
cat(if (aa) "CUT36_AA_RECORDED\n" else "CUT36_KEEP_RULE_PASS\n")
