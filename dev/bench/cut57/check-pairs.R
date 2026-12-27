# Usage: Rscript --vanilla check-pairs.R <attempt> <observations> [<A/A attempt>]
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "cut57-snapshot")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))

pins <- c("attempt-1" = "e9b46a706d289c61f5067b06dd21232bb70d761f",
          "attempt-2" = "5359b7d3835464ae1ef80021042ea2cb7c10688e")
attempt <- basename(normalizePath(args[[1L]], winslash = "/"))
stopifnot(attempt %in% names(pins))
if (attempt == "attempt-1") {
  # Only the registration text changed. The shared checker verifies the
  # archived text against the harness commit and matches the live inputs.
  archived <- file.path(tempfile(), basename(protocol))
  stopifnot(dir.create(archived, recursive = TRUE),
            all(file.copy(file.path(protocol, setdiff(timing_protocol_files, "protocol.md")), archived)),
            file.copy(file.path(args[[1L]], "protocol", "protocol.md"), archived))
  protocol <- archived
}
checked <- function(dir, aa) {
  session <- timing_read_kv(file.path(dir, "session.csv"))
  stopifnot(identical(paste0("attempt-", session$attempt), attempt),
            identical(session$label, if (aa) "calibration" else "installed"))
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
stopifnot(setequal(matrix$cell, unique(r$cell)), nrow(r) == 264L,
          identical(unique(r$ledgr_commit[r$arm == "base"]), "be7c1d873846ff886f0a34719b5d038ce62e952c"),
          identical(unique(r$ledgr_commit[r$arm == "candidate"]),
                    if (aa) unique(r$ledgr_commit[r$arm == "base"]) else pins[[attempt]]))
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
}
print(ans, row.names = FALSE)
if (anyNA(ans$result) || any(ans$result %in% c("MISS", "MAINTAINER"))) quit(status = 1L)
