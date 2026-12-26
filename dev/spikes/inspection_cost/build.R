here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "fixtures.R"))
args <- commandArgs(TRUE)
where <- args[1L]
kind <- args[2L]
db <- file.path(where, paste0(kind, ".duckdb"))
stopifnot(!file.exists(db))
start <- proc.time()[["elapsed"]]
cat("prepare\n")
print(system.time({
  s <- switch(kind, single = book(db, 1L, 10000L), trace = book(db, 200L, 1000L), large = book(db, 1000L, 1000L), book(db))
  ledgr_snapshot_close(s)
}))
cat("sealed", file.size(db), "\n")
s <- ledgr_snapshot_open(db, verify = TRUE)
cat("warm\n")
if (kind %in% c("trace", "large", "single")) {
  print(system.time({bt <- portfolio(s); close(bt)}))
} else {
  print(system.time(x <- trial(s, 1000L, if (kind == "one") 1L else 2L)))
  print(names(x$map))
  print(x$wf$folds$selection_source)
  print(table(x$wf$scores$window))
  saveRDS(x$map, file.path(where, paste0(kind, ".rds")))
}
ledgr_snapshot_close(s)
cat("saved", file.size(db), "cold_s", proc.time()[["elapsed"]] - start, "\n")
