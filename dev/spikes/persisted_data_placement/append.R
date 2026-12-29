# C3 probe, part 3: what a small write and a small read cost at the DuckDB
# boundary, by mechanism. No ledgr code runs here.
#
# probe.R found one committed 12 x 90 run making 18 dbAppendTable() calls of
# 1 to 149 rows. This asks whether their cost belongs to the boundary itself
# or to the route taken across it.
#
# Usage: Rscript dev/spikes/persisted_data_placement/append.R <out dir>
# Writes append.csv. A file-backed store in tempdir(), one transaction per
# repetition, 60 repetitions per cell, median reported. A few seconds.

out_dir <- commandArgs(trailingOnly = TRUE)[1L]
stopifnot(!is.na(out_dir), dir.exists(out_dir))
path <- file.path(tempdir(), sprintf("append_%d.duckdb", Sys.getpid()))
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
DBI::dbExecute(con, "CREATE TABLE t (run_id VARCHAR, seq INTEGER, ts TIMESTAMP, instrument_id VARCHAR, qty DOUBLE, price DOUBLE, fee DOUBLE, note VARCHAR)")
frame <- function(n) data.frame(run_id = "r", seq = seq_len(n), ts = as.POSIXct("2024-01-02", tz = "UTC") + seq_len(n),
  instrument_id = sprintf("I%04d", seq_len(n) %% 500L), qty = 1, price = 100 + seq_len(n) / 7, fee = 0, note = NA_character_,
  stringsAsFactors = FALSE)

routes <- list(
  "DBI::dbAppendTable" = function(x) DBI::dbAppendTable(con, "t", x),
  "register the frame, INSERT ... SELECT" = function(x) {
    duckdb::duckdb_register(con, "incoming", x)
    DBI::dbExecute(con, "INSERT INTO t SELECT * FROM incoming")
    duckdb::duckdb_unregister(con, "incoming")
  },
  "prepared INSERT with bound columns" = function(x) {
    DBI::dbExecute(con, "INSERT INTO t VALUES (?, ?, ?, ?, ?, ?, ?, ?)", params = unname(as.list(x)))
  }
)
time <- function(f, reps = 60L) {
  seconds <- numeric(reps)
  for (i in seq_len(reps)) {
    DBI::dbBegin(con)
    started <- as.double(Sys.time())
    f()
    seconds[[i]] <- as.double(Sys.time()) - started
    DBI::dbCommit(con)
  }
  c(median_ms = 1000 * stats::median(seconds), min_ms = 1000 * min(seconds))
}
rows <- list()
for (n in c(1L, 100L, 10000L)) {
  x <- frame(n)
  for (route in names(routes)) {
    DBI::dbExecute(con, "DELETE FROM t")
    result <- time(function() routes[[route]](x))
    rows[[length(rows) + 1L]] <- data.frame(operation = "append", route = route, rows = n, t(result))
  }
}

# Small reads, for scale: the same eight columns back, ordered, and one
# metadata-sized query.
DBI::dbExecute(con, "DELETE FROM t")
DBI::dbAppendTable(con, "t", frame(10000L))
read <- function(sql) function() DBI::dbGetQuery(con, sql)
for (n in c(1L, 100L, 10000L)) {
  result <- time(read(sprintf("SELECT * FROM t WHERE seq <= %d ORDER BY seq", n)))
  rows[[length(rows) + 1L]] <- data.frame(operation = "read", route = "dbGetQuery, ordered", rows = n, t(result))
}
result <- time(read("SELECT 1 AS one"))
rows[[length(rows) + 1L]] <- data.frame(operation = "read", route = "dbGetQuery, SELECT 1", rows = 1L, t(result))

# The fixed cost of a connection: open, one trivial query, close.
seconds <- numeric(15L)
DBI::dbDisconnect(con, shutdown = TRUE)
for (i in seq_along(seconds)) {
  started <- as.double(Sys.time())
  again <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbGetQuery(again, "SELECT 1 AS one")
  DBI::dbDisconnect(again, shutdown = TRUE)
  seconds[[i]] <- as.double(Sys.time()) - started
}
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
rows[[length(rows) + 1L]] <- data.frame(operation = "connect", route = "open, SELECT 1, close with shutdown", rows = NA,
  median_ms = 1000 * stats::median(seconds), min_ms = 1000 * min(seconds))

out <- do.call(rbind, rows)
out[c("median_ms", "min_ms")] <- round(out[c("median_ms", "min_ms")], 3)
out$duckdb <- as.character(utils::packageVersion("duckdb")); out$DBI <- as.character(utils::packageVersion("DBI"))
utils::write.csv(out, file.path(out_dir, "append.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(out, row.names = FALSE)
