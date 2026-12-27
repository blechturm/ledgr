# Read retained records only. One row per adjacent tiny pair.
a <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../.."))
records <- file.path(root, "dev/bench/timing/records/cut57-snapshot")
extract <- function(dir, label) {
  r <- read.csv(file.path(dir, "raw.csv"))
  h <- read.csv(file.path(dir, "host.csv"))
  h <- h[h$phase != "before", ]
  stopifnot(all(r$outcome == "ok"), nrow(h) == nrow(r)+1L, all(r$slot == h$slot[-nrow(h)]),
            all(h$at[-nrow(h)] <= r$launched), all(r$launched <= h$at[-1L]))
  same <- length(unique(r$ledgr_commit)) == 1L
  if (label != "installed") stopifnot(same)
  # Host samples are taken *before* each slot. The next interval includes the
  # slot, launch and monitoring, not just the timed call. No process names saved.
  before <- head(h$cpu_percent, -1)
  busy <- tail(h$cpu_max_ms, -1) / (1000 * diff(h$at))
  start <- which(startsWith(r$cell, "tiny_") & !duplicated(r[c("cell","pair")]))
  end <- start + 1L
  stopifnot(length(start) == 24L, all(r$pair[start] == r$pair[end]),
            all(r$cell[start] == r$cell[end]), all(r$arm[start] != r$arm[end]))
  first <- r$seconds[start] * 1000
  second <- r$seconds[end] * 1000
  data.frame(label, cell = r$cell[start], pair = r$pair[start], slot = start,
    preceding = c("start", head(r$cell,-1))[start], first_arm = r$arm[start],
    first, second, difference = first - second,
    candidate_minus_base = ifelse(r$arm[start] == "candidate", 1, -1) * (first - second),
    prior_cpu1 = before[start], prior_cpu2 = before[end], busy1 = busy[start], busy2 = busy[end])
}
pairs <- rbind(extract(file.path(records, "calibration/attempt-1"), "calibration"),
               extract(file.path(records, "installed/attempt-1"), "installed"))
if (length(a) > 1L) for (i in 1:2) {
  pairs <- rbind(pairs, extract(file.path(a[2], "aa", paste0("attempt-", i)), paste0("cut33_", i)))
}
stats <- do.call(rbind, lapply(split(pairs, list(pairs$cell, pairs$label)), function(d) {
  ms <- c(d$first, d$second)
  data.frame(label = d$label[1], cell = d$cell[1], n = nrow(d),
    median_first = median(d$first), median_second = median(d$second),
    first_slower = sum(d$difference > 0), signed_order = median(d$difference),
    abs_pair = median(abs(d$difference)), over5 = sum(abs(d$difference)>5),
    signed_arm = median(d$candidate_minus_base), slower_candidate = sum(d$candidate_minus_base > 0),
    first_is_base = median(d$candidate_minus_base[d$first_arm == "base"]),
    first_is_candidate = median(d$candidate_minus_base[d$first_arm == "candidate"]),
    prior_cpu_rho = cor(ms, c(d$prior_cpu1,d$prior_cpu2),method="spearman"),
    interval_rho = cor(ms, c(d$busy1,d$busy2), method="spearman"))
}))
write.csv(pairs, file.path(a[1],"pairs.csv"), row.names = FALSE)
write.csv(stats, file.path(a[1],"noise.csv"), row.names = FALSE)
print(stats, row.names = FALSE, digits = 4)
