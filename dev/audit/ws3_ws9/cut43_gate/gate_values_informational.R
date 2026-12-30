# Informational only: the frozen gate arithmetic of gates.R applied to a
# record WITHOUT the shared checker. It gives no verdict and changes nothing.
# Usage: gate_values_informational.R <gates.R> <attempt> <observations> <aa attempt> <aa observations> <out dir>
a <- commandArgs(TRUE)
stopifnot(length(a) == 6L)
exprs <- parse(a[[1L]])
env <- new.env()
assign("args", "--none", envir = env)
for (e in exprs) {
  # Definitions only: stop at the probe block.
  if (is.call(e) && identical(e[[1L]], as.name("if"))) break
  eval(e, env)
}
mib <- 2^20
read_window <- function(attempt, sides) {
  rows <- read.csv(file.path(attempt, "raw.csv"), colClasses = c(foreign_r = "character"), stringsAsFactors = FALSE)
  host <- read.csv(file.path(attempt, "host.csv"), colClasses = c(foreign_r = "character"), stringsAsFactors = FALSE)
  stopifnot(nrow(rows) == 160L, all(rows$outcome == "ok"))
  long <- do.call(rbind, lapply(rows$slot, function(s) {
    read.csv(file.path(sides, paste0(s, ".csv")), colClasses = "character", stringsAsFactors = FALSE)
  }))
  for (m in unique(long$measure)) {
    v <- long$value[long$measure == m][match(rows$slot, long$slot[long$measure == m])]
    rows[[m]] <- if (m %in% c("requests_md5", "rows")) v else suppressWarnings(as.numeric(v))
  }
  rows$peak_mib <- rows$peak_bytes / mib
  rows$validation_peak_in_mib <- rows$validation_peak_in_bytes / mib
  rows$validation_peak_out_mib <- rows$validation_peak_out_bytes / mib
  env$cut43_valid_measures(rows)
  env$cut43_same_work(rows)
  list(rows = rows, host = env$cut43_host(rows, host))
}
record <- read_window(a[[2L]], a[[3L]])
calibration <- read_window(a[[4L]], a[[5L]])
asked <- function(x) sort(unique(paste(x$rows$cell, x$rows$requests_md5, x$rows$rows, sep = "|")[x$rows$cell %in% env$read_cells]))
cat("requests and rows equal to the A/A record:", identical(asked(record), asked(calibration)), "\n")
cat("work labels by cell and arm:\n")
print(unique(record$rows[c("cell", "arm", "work")]), row.names = FALSE)
report <- env$cut43_report(record$rows, calibration$rows, FALSE)
options(width = 250)
cat("\nGate arithmetic (no standing: the shared checker refused this record):\n")
print(report, row.names = FALSE)
cat("\nRecorded, not gated:\n")
recorded <- env$cut43_records(record$rows, calibration$rows)
print(recorded, row.names = FALSE)
cat(sprintf("host: this window %s, A/A window %s\n", record$host, calibration$host))
parts <- c("first", "snapshot_open_s", "run_open_s", "first_read_s", "validation_calls", "validation_s",
  "validation_total_s", "later_s", "later_max_s", "later_calls", "other_s", "peak_mib")
r <- record$rows[record$rows$cell %in% env$read_cells, ]
split_rows <- do.call(rbind, lapply(env$read_cells, function(cell) do.call(rbind, lapply(intersect(parts, names(r)), function(m) {
  b <- r[[m]][r$cell == cell & r$arm == "base"]
  k <- r[[m]][r$cell == cell & r$arm == "candidate"]
  data.frame(cell, measure = m, base = stats::median(b), candidate = stats::median(k),
    change = stats::median(k) - stats::median(b), ratio = stats::median(k) / stats::median(b),
    base_min = min(b), base_max = max(b), candidate_min = min(k), candidate_max = max(k))
}))))
cat("\nRead cells by part (medians of eight):\n")
print(split_rows, row.names = FALSE, digits = 5)
dir.create(a[[6L]], showWarnings = FALSE, recursive = TRUE)
write.csv(report, file.path(a[[6L]], "gate_arithmetic_informational.csv"), row.names = FALSE)
write.csv(recorded, file.path(a[[6L]], "recorded_cells_informational.csv"), row.names = FALSE)
write.csv(split_rows, file.path(a[[6L]], "read_cells_by_part.csv"), row.names = FALSE)
keep <- c("slot", "pair", "cell", "arm", "clock", "seconds", "outcome", "work", "ledgr_commit", "foreign_r",
  setdiff(names(record$rows), names(read.csv(file.path(a[[2L]], "raw.csv"), nrows = 1L))))
write.csv(record$rows[intersect(keep, names(record$rows))], file.path(a[[6L]], "slots_with_observations.csv"), row.names = FALSE)
