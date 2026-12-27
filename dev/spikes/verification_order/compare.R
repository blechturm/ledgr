# Summarise all calls. No paths, provider data or private digests exported.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
read_all <- function(kind) {
  paths <- list.files(a[1], pattern = paste0("_", kind, "[.]csv$"), full.names = TRUE)
  do.call(rbind, lapply(paths, read.csv, colClasses = c(threads = "character")))
}
times <- read_all("times")
plans <- read_all("plan")
stopifnot(nrow(times) == 24L, setequal(times$threads, c("default", "1")),
          setequal(times$mode, c("current", "boundary", "slice")),
          all(table(times$threads, times$mode, times$round_id, times$i) == 1L),
          all(times$observed[times$threads == "1"] == 1L), all(times$seconds > 0),
          length(unique(times$observed[times$threads == "default"])) == 1L)
oracle <- readRDS(file.path(a[1], "default_current_1.rds"))
stopifnot(identical(as.numeric(oracle[[2]]$block_no), as.numeric(0:548)),
          identical(as.numeric(oracle[[2]]$n), c(rep(10000, 548), 1906)))
groups <- split(times, list(times$threads, times$mode), drop = TRUE)
summary <- do.call(rbind, lapply(groups, function(x) {
  t <- x$threads[1]
  mode <- x$mode[1]
  for (i in 1:2) {
    path <- file.path(a[1], paste0(t, "_", mode, "_", i, ".rds"))
    stopifnot(identical(readRDS(path), oracle))
  }
  p <- plans[plans$mode == mode & plans$threads == t, ]
  stopifnot(nrow(p) > 0L, any(p$operator == "WINDOW") == (mode == "current"),
            any(p$operator == "UNNEST") == (mode == "slice"))
  data.frame(threads = t, mode, blocks = nrow(oracle[[2]]),
    first = median(x$seconds[x$round_id == 1]), second = median(x$seconds[x$round_id == 2]),
    seconds = median(x$seconds), planning_ms = median(x$planning) * 1000, peak_MiB = max(x$peak_MiB))
}))
for (name in c("summary", "times", "plans")) {
  write.csv(get(name), file.path(a[2], paste0(name, ".csv")), row.names = FALSE)
}
print(summary, row.names = FALSE, digits = 5)
