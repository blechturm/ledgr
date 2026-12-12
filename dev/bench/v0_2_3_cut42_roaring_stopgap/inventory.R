# Cut 42 (LDG-3338): compression inventory of one DuckDB store file.
# Opens the file read-only with plain DBI, in a fresh process, and prints the
# file size and, per table, how many segments use Roaring compression.
# Counts only; no row of any table is read or printed.
#   Rscript inventory.R <store file> <label> [out.csv]
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) %in% 2:3, file.exists(a[[1L]]))
path <- a[[1L]]; label <- a[[2L]]
drv <- duckdb::duckdb(dbdir = path, read_only = TRUE, shared_home = FALSE)
con <- DBI::dbConnect(drv)
tables <- DBI::dbGetQuery(con, paste(
  "SELECT table_name FROM information_schema.tables",
  "WHERE table_schema = 'main' AND table_type = 'BASE TABLE' ORDER BY table_name"))$table_name
count <- function(t) {
  DBI::dbGetQuery(con, sprintf(paste(
    "SELECT count(*) AS segments, count(*) FILTER (WHERE lower(compression) = 'roaring') AS roaring,",
    "count(DISTINCT block_id) FILTER (WHERE block_id >= 0) AS blocks FROM pragma_storage_info(%s)"),
    DBI::dbQuoteString(con, t)))
}
res <- do.call(rbind, lapply(tables, function(t) cbind(table = t, count(t))))
DBI::dbDisconnect(con); duckdb::duckdb_shutdown(drv)
res <- cbind(label = label, res, stringsAsFactors = FALSE)
cat(sprintf("INVENTORY %s: file %.1f MiB, %d tables, %d segments, %d Roaring\n", label,
  file.size(path) / 2^20, nrow(res), sum(res$segments), sum(res$roaring)))
hit <- res[res$roaring > 0, , drop = FALSE]
for (i in seq_len(nrow(hit))) cat(sprintf("INVENTORY %s:   %s %d Roaring\n", label, hit$table[[i]], hit$roaring[[i]]))
if (length(a) == 3L) utils::write.csv(res, a[[3L]], row.names = FALSE)
