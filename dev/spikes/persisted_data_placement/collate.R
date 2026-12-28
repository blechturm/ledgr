# C3 probe: collate the observations probe.R wrote into the three small
# tables probe_findings.md cites. Reads only; writes summary_*.csv beside
# the observations.
#
# Usage: Rscript dev/spikes/persisted_data_placement/collate.R <observations dir>
#
# Step classes: "first" is book 1, "warm" is the median over books 2 to 5.
# Database time is split without overlap: every recorded call contributes its
# own time minus its children's, and takes the category of its nearest
# enclosing append, checkpoint, connect or disconnect when it has one.

dir <- commandArgs(trailingOnly = TRUE)[[1L]]
read <- function(pattern) {
  files <- list.files(dir, pattern = pattern, full.names = TRUE)
  do.call(rbind, lapply(files, function(file) {
    part <- strsplit(sub("_(steps|calls|internals)\\.csv$", "", basename(file)), "_", fixed = TRUE)[[1L]]
    cbind(mode = part[[1L]], build = part[[2L]], shape = part[[3L]], utils::read.csv(file, stringsAsFactors = FALSE))
  }))
}
classify <- function(step) {
  book <- suppressWarnings(as.integer(sub("^book ([0-9]+) .*", "\\1", step)))
  phase <- ifelse(is.na(book), "", ifelse(book == 1L, "first ", "warm "))
  paste0(phase, sub("^book [0-9]+ ", "", step))
}

steps <- read("^(plain|ledger)_.*_steps\\.csv$")
steps$class <- classify(steps$step)
wall <- stats::aggregate(cbind(wall_seconds, db_calls, db_seconds, rows_to_r, rows_to_db) ~ mode + build + shape + class,
  steps, stats::median)
order_of <- unique(steps$class)
wall <- wall[order(wall$shape, match(wall$class, order_of), wall$mode, wall$build), ]
wall[c("wall_seconds", "db_seconds")] <- round(wall[c("wall_seconds", "db_seconds")], 4)
utils::write.csv(wall, file.path(dir, "summary_steps.csv"), row.names = FALSE, fileEncoding = "UTF-8")

calls <- read("^ledger_.*_calls\\.csv$")
calls$class <- classify(calls$step)
split_key <- paste(calls$build, calls$shape, calls$step)
parts <- lapply(split(calls, factor(split_key, unique(split_key))), function(x) {
  n <- nrow(x)
  parent <- integer(n)
  open <- integer(0)                      # completed calls still waiting for their parent
  self <- x$seconds
  for (i in seq_len(n)) {
    mine <- open[x$depth[open] == x$depth[[i]] + 1L]
    parent[mine] <- i
    self[[i]] <- x$seconds[[i]] - sum(x$seconds[mine])
    open <- c(setdiff(open, mine), i)
  }
  own <- ifelse(x$fn == "dbAppendTable", "append rows",
    ifelse(grepl("^CHECKPOINT", x$statement), "checkpoint",
    ifelse(x$fn %in% c("dbConnect", "dbDisconnect"), "connect and disconnect", "")))
  category <- own
  for (i in rev(seq_len(n))) if (!nzchar(category[[i]]) && parent[[i]] > 0L) category[[i]] <- own[[parent[[i]]]]
  for (i in rev(seq_len(n))) if (!nzchar(category[[i]]) && parent[[i]] > 0L && nzchar(category[[parent[[i]]]])) {
    category[[i]] <- category[[parent[[i]]]]
  }
  rest <- !nzchar(category)
  category[rest] <- ifelse(x$caller[rest] == "ledgr_store_assert_current", "store marker check",
    ifelse(grepl("^ledgr_diagnostic", x$caller[rest]), "diagnostic records and validation",
    ifelse(x$fn[rest] == "dbWithTransaction", "R work inside dbWithTransaction (not a database call)",
    ifelse(x$fn[rest] %in% c("dbBegin", "dbCommit", "dbRollback"), "begin, commit, rollback",
    ifelse(x$fn[rest] %in% c("dbGetQuery", "dbSendQuery", "dbFetch", "dbClearResult", "dbBind"), "other reads", "other writes")))))
  x$self_seconds <- self
  x$category <- category
  x$counted <- (own != "" | rest) & !(x$fn %in% c("dbFetch", "dbClearResult", "dbBind", "dbSendQuery", "dbSendStatement") & x$depth > 0L & own == "")
  x
})
calls <- do.call(rbind, parts)
per_step <- stats::aggregate(cbind(self_seconds, counted) ~ build + shape + class + step + category, calls, sum)
split_time <- stats::aggregate(cbind(self_seconds, counted) ~ build + shape + class + category, per_step, stats::median)
names(split_time)[5:6] <- c("db_seconds", "operations")
split_time$db_seconds <- round(split_time$db_seconds, 4)
split_time <- split_time[order(split_time$shape, match(split_time$class, order_of), split_time$build, -split_time$db_seconds), ]
utils::write.csv(split_time, file.path(dir, "summary_database_time.csv"), row.names = FALSE, fileEncoding = "UTF-8")

appends <- calls[calls$fn == "dbAppendTable", ]
appends$table <- sub("^.*\\.", "", sub("_[0-9a-f]{8,}$", "", appends$statement))
by_table <- stats::aggregate(cbind(seconds, rows_in) ~ build + shape + class + table, appends, stats::median)
by_table$calls_per_step <- stats::aggregate(seconds ~ build + shape + class + table, appends, length)$seconds /
  ifelse(grepl("^warm ", by_table$class), 4, 1)
by_table$seconds <- round(by_table$seconds, 4)
utils::write.csv(by_table[order(by_table$shape, by_table$class, by_table$build, by_table$table), ],
  file.path(dir, "summary_appends.csv"), row.names = FALSE, fileEncoding = "UTF-8")

show <- function(class, columns) {
  x <- wall[wall$class == class & wall$mode == "plain", c("shape", "build", columns)]
  cat("\n", class, "(plain)\n"); print(x, row.names = FALSE)
}
for (class in c("first run", "warm run", "warm read fills", "warm read equity", "warm summary", "warm close",
  "sweep, 10 candidates", "snapshot open, verified", "snapshot create and seal")) show(class, "wall_seconds")
cat("\nwarm run, database time by category (ledger)\n")
print(split_time[split_time$class == "warm run", c("shape", "build", "category", "db_seconds", "operations")], row.names = FALSE)
cat("\nwarm read fills, database time by category (ledger)\n")
print(split_time[split_time$class == "warm read fills", c("shape", "build", "category", "db_seconds", "operations")], row.names = FALSE)
