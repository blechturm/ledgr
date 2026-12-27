# Run after all component processes. Reject mismatches before summarising.
args <- commandArgs(TRUE)
out <- args[1]
dest <- args[2]
read_all <- function(suffix) {
  paths <- list.files(out, pattern = paste0("_", suffix, "[.]csv$"), full.names = TRUE)
  do.call(rbind, lapply(paths, read.csv, colClasses = c(threads = "character")))
}
times <- read_all("times")
plans <- read_all("operators")
stopifnot(nrow(times) == 112L, length(unique(times$fixture)) == 8L)
width <- read.csv(file.path(args[3], "dev/bench/cut57/evidence/focus-width.csv"))
groups <- split(times, list(times$fixture, times$threads), drop = TRUE)
stopifnot(length(groups) == 10L)
summary <- do.call(rbind, lapply(groups, function(x) {
  f <- x$fixture[1]
  t <- x$threads[1]
  alternative <- if (f == "sharadar") "fused" else "late"
  stopifnot(all(table(x$mode, x$round_id) == if (f == "sharadar") 2L else 3L),
            setequal(x$mode, c("current", alternative)), setequal(x$round_id, 1:2))
  stem <- unique(paste(f, t, x$mode, x$round_id, sep = "_"))
  v <- lapply(file.path(out, paste0(stem, ".rds")), readRDS)
  stopifnot(length(v) == 4L, all(vapply(v, identical, logical(1), v[[1L]])))
  if (f %in% c("sharadar", "large_facts") && t == "1") {
    default <- readRDS(file.path(out, paste0(f, "_default_current_1.rds")))
    stopifnot(identical(v[[1]], default))
  }
  if (grepl("-", f, fixed = TRUE)) {
    expected <- unique(width$digest[width$schema == 135L & width$n == 800000L &
      width$shape == sub("-.*", "", f)])
    stopifnot(identical(v[[1]][[1]], expected))
  }
  do.call(rbind, lapply(c("current", alternative), function(m) {
    y <- x[x$mode == m, ]
    p <- plans[plans$fixture == f & plans$threads == t & plans$mode == m, ]
    stopifnot(sum(p$operator == "WINDOW") == 1L, any(p$operator == "HASH_JOIN") == (m == "late"))
    data.frame(fixture = f, threads = t, mode = m, blocks = nrow(v[[1]][[2]]),
      round1 = median(y$total[y$round_id == 1]), round2 = median(y$total[y$round_id == 2]),
      seconds = median(y$total), count_ms = if (f == "sharadar") 1000 * median(y$counts) else NA,
      peak_MiB = max(y$peak), window_MiB = p$bytes[p$operator == "WINDOW"] / 2^20)
  }))
}))
for (name in c("times", "plans", "summary")) {
  write.csv(get(name), file.path(dest, paste0(name, ".csv")), row.names = FALSE)
}
print(summary, row.names = FALSE, digits = 4)
