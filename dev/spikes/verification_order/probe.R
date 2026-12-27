library(DBI)
library(ledgr)
con <- ledgr_db_init(tempfile(fileext = ".duckdb"))
id <- ledgr_snapshot_create(con, "probe")
invisible(dbExecute(con, paste("INSERT INTO snapshot_bars SELECT 'probe',",
  "CASE WHEN i < 13001 THEN 'a' ELSE 'A' END, TIMESTAMP '2020-01-01' + i * INTERVAL 1 SECOND,",
  "1, 1, 1, 1, NULL FROM (SELECT j * 101 % 30001 i FROM range(30001) t(j))")))
ns <- asNamespace("ledgr")
print(dbGetQuery(con, "SELECT version()"))
fields <- ns$ledgr_r5_layout$snapshot_bars
keys <- ns$ledgr_r5_keys$snapshot_bars
ord <- paste(ns$ledgr_r5_key_expr(keys, fields), "ASC NULLS LAST", collapse = ", ")
from <- paste("snapshot_bars WHERE", ns$ledgr_r5_snapshot_filter)
plan <- function(size) ns$ledgr_r5_batch_ranges(con, from, id, keys, fields, ord, 30001L, size)
p <- plan(10000L)
print(p)
stopifnot(identical(as.list(p[seq(1, nrow(p), 2), ]), as.list(plan(20000L))),
          identical(ns$ledgr_snapshot_hash(con, id, batch_rows = 20000L), ns$ledgr_snapshot_hash(con, id)))
row <- ns$ledgr_r5_row(fields, bars = TRUE)
sql <- paste0("SELECT ", ns$ledgr_r5_bytes(ord, row), " AS whole, ",
  "create_sort_key(list_slice(list(", row, " ORDER BY ", ord, "),1,10000),'ASC NULLS LAST') AS part ",
  "FROM (SELECT * FROM snapshot_bars ORDER BY ", ord, " LIMIT 10000)")
x <- dbGetQuery(con, sql)
stopifnot(identical(x$whole, x$part))
cat("Nested boundaries, equal roots and identical first-block bytes.\n")
dbDisconnect(con, shutdown = TRUE)
