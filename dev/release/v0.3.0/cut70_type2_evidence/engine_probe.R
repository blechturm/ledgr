# Cut 70 Type 2: engine-level probes (DuckDB only, no ledgr calls).
# Usage: Rscript engine_probe.R <scratch-dir>
# Writes engine_probe.out next to this script's output redirect (stdout).
args <- commandArgs(trailingOnly = TRUE)
scratch <- if (length(args)) args[[1L]] else stop("scratch dir required")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = scratch)
.libPaths(c("E:/ledgr-tmp/q1/libC", .libPaths()))
suppressPackageStartupMessages({ library(DBI); library(duckdb) })
cat("duckdb", as.character(packageVersion("duckdb")), "\n")

path <- file.path(scratch, sprintf("engine_%d.duckdb", Sys.getpid()))
drv <- duckdb::duckdb(dbdir = path)
a <- dbConnect(drv)   # stands in for a ledgr-owned connection
b <- dbConnect(drv)   # the peer
show <- function(con, label) {
  r <- dbGetQuery(con, paste(
    "SELECT current_setting('default_order') o, current_setting('default_null_order') n,",
    "current_setting('default_collation') c"))
  cat(sprintf("%-46s order=%s null=%s coll='%s'\n", label, r$o, r$n, r$c))
}

cat("\n## P1 scope of SET SESSION / RESET\n")
show(a, "fresh a")
for (s in c("SET SESSION default_order = 'ASC'", "SET SESSION default_null_order = 'NULLS_LAST'",
            "SET SESSION default_collation = ''")) dbExecute(a, s)
dbExecute(b, "SET GLOBAL default_order = 'DESC'")
dbExecute(b, "SET default_collation = 'nocase'")
show(a, "a pinned, peer GLOBAL DESC + plain nocase")
show(b, "peer b")
dbExecute(a, "RESET default_order")
show(a, "a after plain RESET default_order")
show(b, "peer b after a's plain RESET default_order")
dbExecute(b, "SET GLOBAL default_order = 'DESC'")
dbExecute(a, "SET SESSION default_order = 'ASC'")
dbExecute(a, "RESET SESSION default_order")
show(a, "a after RESET SESSION default_order")
show(b, "peer b after a's RESET SESSION default_order")
dbExecute(b, "RESET GLOBAL default_order"); dbExecute(b, "RESET default_collation")
dbExecute(a, "RESET SESSION default_collation"); dbExecute(a, "RESET SESSION default_null_order")
show(a, "a after cleanup"); show(b, "b after cleanup")

cat("\n## P2 readback forms\n")
c2 <- dbConnect(drv)
for (s in c("SET SESSION default_order = 'asc'", "SET SESSION default_order = 'ascending'",
            "SET SESSION default_null_order = 'nulls_last'",
            "SET SESSION default_null_order = 'NULLS_LAST_ON_ASC_FIRST_ON_DESC'",
            "SET SESSION default_collation = 'binary'", "SET SESSION default_collation = 'BINARY'",
            "SET SESSION default_collation = 'nfc'")) {
  ok <- tryCatch({ dbExecute(c2, s); TRUE }, error = function(e) conditionMessage(e))
  show(c2, substr(s, 13, 80))
  if (!isTRUE(ok)) cat("   error:", ok, "\n")
}
dbExecute(c2, "CREATE TEMP TABLE nv(k VARCHAR, v INTEGER)")
dbExecute(c2, "INSERT INTO nv VALUES ('a', 1), ('b', NULL), ('c', 2)")
dbExecute(c2, "SET SESSION default_order = 'ASC'")
dbExecute(c2, "SET SESSION default_null_order = 'NULLS_LAST_ON_ASC_FIRST_ON_DESC'")
cat("NULLS_LAST_ON_ASC_FIRST_ON_DESC: ORDER BY v ->",
    paste(dbGetQuery(c2, "SELECT k FROM nv ORDER BY v")$k, collapse = ","),
    "| ORDER BY v DESC ->", paste(dbGetQuery(c2, "SELECT k FROM nv ORDER BY v DESC")$k, collapse = ","), "\n")
dbExecute(c2, "SET SESSION default_null_order = 'NULLS_LAST'")
cat("NULLS_LAST:                      ORDER BY v ->",
    paste(dbGetQuery(c2, "SELECT k FROM nv ORDER BY v")$k, collapse = ","),
    "| ORDER BY v DESC ->", paste(dbGetQuery(c2, "SELECT k FROM nv ORDER BY v DESC")$k, collapse = ","), "\n")
dbDisconnect(c2)

cat("\n## P3 TimeZone and timestamp binding\n")
dbExecute(a, "CREATE TABLE tz(ts TIMESTAMP)")
x <- as.POSIXct("2020-01-01 10:00:00", tz = "UTC")
tz_case <- function(label) {
  dbExecute(a, "DELETE FROM tz")
  typ <- dbGetQuery(a, "SELECT typeof(?) t", params = list(x))$t
  dbExecute(a, "INSERT INTO tz VALUES (?)", params = list(x))
  dbAppendTable(a, "tz", data.frame(ts = x))
  dbExecute(a, "INSERT INTO tz VALUES (CAST(? AS TIMESTAMP))", params = list("2020-01-01T10:00:00Z"))
  got <- dbGetQuery(a, "SELECT epoch(ts) e FROM tz")$e
  cmp <- dbGetQuery(a, "SELECT count(*) n FROM tz WHERE ts <= ?", params = list(x))$n
  cat(sprintf("%-28s param type=%s stored epochs=%s  count(ts <= x)=%d\n", label, typ,
              paste(got, collapse = ","), cmp))
}
tz_case("TimeZone default")
dbExecute(b, "SET GLOBAL TimeZone = 'America/New_York'")
tz_case("peer TimeZone New_York")
dbExecute(b, "RESET GLOBAL TimeZone")

cat("\n## P4 preserve_insertion_order: small vs large table\n")
ord_case <- function(n) {
  dbExecute(a, "DROP TABLE IF EXISTS po")
  dbExecute(a, sprintf("CREATE TABLE po AS SELECT range AS id, 'S' AS k, random() AS v FROM range(%d)", n))
  q <- "SELECT id FROM po WHERE k = 'S' AND v >= 0"
  base <- dbGetQuery(a, q)$id
  dbExecute(b, "SET GLOBAL preserve_insertion_order = false")
  dbExecute(b, "SET GLOBAL threads = 4")
  got <- dbGetQuery(a, q)$id
  dbExecute(b, "RESET GLOBAL preserve_insertion_order")
  dbExecute(b, "RESET GLOBAL threads")
  cat(sprintf("rows=%-8d baseline in insertion order=%s  under peer false/threads=4 same order=%s\n",
              n, identical(base, as.numeric(seq_len(n) - 1L)), identical(got, base)))
}
ord_case(1000L)
ord_case(2000000L)

cat("\n## P5 key constraints and ON CONFLICT under nocase\n")
dbExecute(a, "CREATE TABLE rk(run_id VARCHAR PRIMARY KEY, v INTEGER)")
dbExecute(a, "INSERT INTO rk VALUES ('Alpha', 1)")
dbExecute(b, "SET GLOBAL default_collation = 'nocase'")
dbExecute(a, "RESET SESSION default_collation")
r1 <- tryCatch({ dbExecute(a, "INSERT INTO rk VALUES ('alpha', 2)"); "inserted" }, error = function(e) "refused")
r2 <- tryCatch({ dbExecute(a, "INSERT INTO rk VALUES ('ALPHA', 3) ON CONFLICT (run_id) DO UPDATE SET v = 30"); "ok" },
               error = function(e) conditionMessage(e))
rows <- dbGetQuery(a, "SELECT run_id, v FROM rk ORDER BY encode(run_id)")
cat("plain insert of 'alpha':", r1, "| upsert 'ALPHA':", r2, "| rows:",
    paste(rows$run_id, rows$v, sep = "=", collapse = ","), "\n")
cat("WHERE run_id = 'alpha' under nocase ->", paste(dbGetQuery(a, "SELECT run_id FROM rk WHERE run_id = 'alpha'")$run_id, collapse = ","), "\n")
dbExecute(b, "RESET GLOBAL default_collation")

dbDisconnect(a); dbDisconnect(b); duckdb::duckdb_shutdown(drv)
cat("\ndone\n")
