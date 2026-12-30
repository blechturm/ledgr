# Read-only inventory of recorded outcome shapes; no package execution.
# Usage: Rscript --vanilla pin_port_inventory.R <records> <fresh-output.csv>
# Or: Rscript --vanilla pin_port_inventory.R --quantities <records> <fresh-output.csv>
# Or: Rscript --vanilla pin_port_inventory.R --deltas <records> <fresh-output.csv>
a <- commandArgs(TRUE)
if (length(a) == 3L && a[[1L]] == "--deltas") {
  stopifnot(!file.exists(a[[3L]]), startsWith(a[[3L]], "E:/ledgr-tmp/pin-port-all/"))
  rows <- list()
  for (f in list.files(file.path(a[[2L]], "gate"), pattern = "[.]rds$", full.names = TRUE)) {
    x <- readRDS(f)
    for (p in names(x)) for (t in intersect(c("ledger_events", "memory_events"), names(x[[p]]))) {
      d <- x[[p]][[t]]
      if (is.data.frame(d)) rows[[length(rows) + 1L]] <- data.frame(
        workload = sub("[.]rds$", "", basename(f)), path = p, table = t,
        rows = nrow(d), both_missing = sum(is.na(d$position_delta)))
    }
  }
  write.csv(do.call(rbind, rows), a[[3L]], row.names = FALSE)
  quit()
}
if (length(a) == 3L && a[[1L]] == "--quantities") {
  stopifnot(!file.exists(a[[3L]]), startsWith(a[[3L]], "E:/ledgr-tmp/pin-port-all/"))
  rows <- list()
  for (f in list.files(file.path(a[[2L]], "gate"), pattern = "[.]rds$", full.names = TRUE)) {
    w <- sub("[.]rds$", "", basename(f)); x <- readRDS(f)
    for (p in names(x)) for (t in intersect(c("ledger_events", "fills", "memory_events", "memory_fills"), names(x[[p]]))) {
      d <- x[[p]][[t]]
      if (!is.data.frame(d)) next
      for (kind in if (t %in% c("ledger_events", "memory_events")) c("ledger_fill_quantity", "opening_quantity") else "fill_quantity") {
        count <- if (kind == "ledger_fill_quantity") sum(d$event_type == "FILL", na.rm = TRUE) else
          if (kind == "opening_quantity") sum(d$source == "opening_position", na.rm = TRUE) else nrow(d)
        rows[[length(rows) + 1L]] <- data.frame(workload=w,path=p,table=t,kind=kind,rows=count,table_rows=nrow(d))
      }
    }
  }
  write.csv(do.call(rbind, rows), a[[3L]], row.names = FALSE)
  quit()
}
Sys.setenv(TMPDIR = "E:/ledgr-tmp/pin-port-all", TMP = "E:/ledgr-tmp/pin-port-all", TEMP = "E:/ledgr-tmp/pin-port-all")
rows <- list()
for (f in list.files(file.path(a[[1L]], "gate"), pattern = "[.]rds$", full.names = TRUE)) {
  x <- readRDS(f)
  for (p in names(x)) for (t in names(x[[p]])) rows[[length(rows) + 1L]] <- data.frame(
    workload = sub("[.]rds$", "", basename(f)), path = p, table = t,
    rows = NROW(x[[p]][[t]]), stringsAsFactors = FALSE)
}
write.csv(do.call(rbind, rows), a[[2L]], row.names = FALSE)
