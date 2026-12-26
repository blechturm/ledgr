# Isolate result assembly from the engine. Each case runs in a fresh process.
library(ledgr)
arg <- commandArgs(TRUE)
dir <- arg[1]
n <- as.integer(arg[2])
method <- arg[3]
kind <- arg[4]
stopifnot(ledgr:::ledgr_experiment_store_schema_version == 134L, !ledgr:::.ledgr_debug)
mem <- function() ps::ps_memory_info()[c("wset","pagefile","peak_wset","peak_pagefile")] / 1e6
inputs <- lapply(0:5, function(i) readRDS(file.path(dir, paste0(kind, "-", i, ".rds"))))
actual <- lapply(inputs, function(rec) do.call(ledgr:::ledgr_sweep_row, rec))
is_time <- vapply(actual[[1]], inherits, logical(1), "POSIXct")
stopifnot(sum(is_time) == 7L)
if (method == "numeric") {
  # Deliberately drop the classes *only* for the diagnostic, then restore for comparison.
  actual <- lapply(actual, function(x) {
    for (j in which(is_time)) x[[j]] <- as.numeric(x[[j]])
    x
  })
}
rows <- rep(actual, length.out = n)
invisible(loadNamespace("collapse"))
invisible(gc(reset = TRUE))
profile <- "allocations" %in% arg
if (profile) {
  path <- tempfile()
  Rprofmem(path, threshold = 1024)
}
start <- mem()
t0 <- proc.time()[3]
answer <- if (method == "bulk") tibble::as_tibble(collapse::rowbind(rows)) else tibble::as_tibble(do.call(rbind, rows))
dt <- proc.time()[3] - t0
end <- mem()
if (profile) {
  Rprofmem(NULL)
  log <- readLines(path)
  sizes <- suppressWarnings(as.numeric(sub(" .*", "", log)))
  select <- !is.na(sizes) & grepl("rbind", log)
  posix <- select & grepl("POSIXct", log)
  result <- data.frame(method, n, allocations = sum(select), with_POSIXct = sum(posix),
    MB = sum(sizes[select])/1e6, MB_POSIXct = sum(sizes[posix])/1e6,
    sizes_POSIXct = length(unique(sizes[posix])))
  print(result)
  write.csv(result, file.path(dir, paste0(kind, "-", n, "-", method, "-alloc.csv")), row.names = FALSE)
  quit(save = "no")
}
if (method == "numeric")
  for (j in which(is_time)) answer[[j]] <- .POSIXct(answer[[j]], tz = "UTC")
ref <- tibble::as_tibble(do.call(rbind, lapply(inputs, function(x) do.call(ledgr:::ledgr_sweep_row, x))))
stopifnot(identical(answer, ref[rep(1:6, length.out = n), ], num.eq = FALSE))
result <- data.frame(kind, method, n, columns = ncol(answer), elapsed = dt,
  start = start[1], end = end[1], peak = end[3], private_peak = end[4],
  delta = end[3] - start[3])
print(result)
write.csv(result, file.path(dir, paste0(kind, "-", n, "-", method, "-bind.csv")), row.names = FALSE)
