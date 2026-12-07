# Usage: Rscript --vanilla check-pairs.R <attempt> <observations> [<A/A attempt>]
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "cut33-snapshot-1")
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
  d
}
aa <- length(args) == 2L
r <- checked(args[[1L]], aa = aa)
d <- paired(r)
calibration <- if (aa) r else checked(args[[3L]], aa = TRUE)
if (!aa) {
  baseline <- unique(r$ledgr_commit[r$arm == "base"])
  stopifnot(identical(unique(calibration$ledgr_commit), baseline))
  same_work <- merge(unique(r[c("cell", "work")]), unique(calibration[c("cell", "work")]), by = "cell")
  stopifnot(nrow(same_work) == length(unique(r$cell)), identical(same_work$work.x, same_work$work.y))
  cold_rule <- any(!startsWith(r$cell, "warm_"))
  if (cold_rule) stopifnot(identical(baseline, "71d2684cbd264980f70cdce7224cf72653ce3255"))
}
noise <- paired(calibration)
noise <- tapply(abs(noise$diff_ms), noise$cell, median)
records <- lapply(file.path(args[[2L]], paste0(r$slot, ".csv")), read.csv)
obs <- do.call(rbind, records)
stopifnot(identical(obs$slot, r$slot), identical(obs$cell, r$cell),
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
  warm <- startsWith(d$cell, "warm_")
  if (any(warm)) {
    stopifnot(sum(startsWith(ans$cell, "warm_")) == 4L)
    saving_pct <- tapply(100 * (1 - d$seconds.candidate[warm] / d$seconds.base[warm]), d$cell[warm], median)
    wins <- ans$cell %in% names(saving_pct)[saving_pct >= 5] & -ans$median_change_ms > ans$noise_ms
    family <- sub("^warm_(dense|sharadar)_.*", "\\1", ans$cell)
    opposite <- startsWith(ans$cell, "warm_") & !family %in% family[wins]
    accepted <- any(wins) && !any(ans$median_change_ms[opposite] > ans$noise_ms[opposite])
    ans$result[startsWith(ans$cell, "warm_")] <- if (accepted) "PASS" else "MAINTAINER"
  }
}
print(ans, row.names = FALSE)
if (anyNA(ans$result) || any(ans$result %in% c("MISS", "MAINTAINER"))) quit(status = 1L)
