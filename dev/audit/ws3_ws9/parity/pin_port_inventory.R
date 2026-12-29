# Read-only inventory of recorded outcome shapes; no package execution.
a <- commandArgs(TRUE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/pin-port-all", TMP = "E:/ledgr-tmp/pin-port-all", TEMP = "E:/ledgr-tmp/pin-port-all")
rows <- list()
for (f in list.files(file.path(a[[1L]], "gate"), pattern = "[.]rds$", full.names = TRUE)) {
  x <- readRDS(f)
  for (p in names(x)) for (t in names(x[[p]])) rows[[length(rows) + 1L]] <- data.frame(
    workload = sub("[.]rds$", "", basename(f)), path = p, table = t,
    rows = NROW(x[[p]][[t]]), stringsAsFactors = FALSE)
}
write.csv(do.call(rbind, rows), a[[2L]], row.names = FALSE)
