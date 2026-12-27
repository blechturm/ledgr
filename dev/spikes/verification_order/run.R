library(DBI)
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "fork.R"))
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 1:2)
out <- a[1]
dir.create(out, showWarnings = FALSE)
gut <- identical(a[2], "gut")
con <- ledgr_db_init(tempfile(fileext = ".duckdb"))
id <- ledgr_snapshot_create(con, "target")
other <- ledgr_snapshot_create(con, "sibling")
exec <- function(sql) invisible(dbExecute(con, sql))
exec("SET default_collation = 'NOCASE'")
exec("SET threads = 2")
exec("INSERT INTO snapshot_bars VALUES ('sibling','A',TIMESTAMP '2000-01-01',1,1,1,1,'NaN'::DOUBLE)")
one <- function(label, n = 50001L, batch = 30000L, layout = "permuted", change = character()) {
  dbBegin(con)
  on.exit(dbRollback(con))
  # Odd multipliers coprime to all case sizes. Include one long prefix,
  # case-distinct keys and a final group spanning physical ranges.
  ix <- if (layout == "ordered") "j" else sprintf("(j * 65537) %% %d", n)
  key <- if (layout == "single") "'A'" else
    "CASE WHEN i < 13001 THEN 'A' WHEN i < 27000 THEN 'a' ELSE 'z' END"
  exec(sprintf(paste("INSERT INTO snapshot_bars SELECT 'target', %s,",
    "TIMESTAMP '2000-01-01' + i * INTERVAL 1 SECOND, 1, 2, 1, 1,",
    "CASE WHEN i%%3=0 THEN '-0'::DOUBLE WHEN i%%3=1 THEN NULL ELSE i::DOUBLE END FROM",
    "(SELECT %s AS i FROM range(%d) q(j))"), key, ix, n))
  for (sql in change) exec(sql)
  compute <- function(fn) tryCatch(fn(con, id, batch_rows = batch),
    ledgr_invalid_state = function(e) paste(class(e)[1], conditionMessage(e)))
  target <- compute(ledgr:::ledgr_snapshot_hash)
  oracle <- variant("current", bytes = TRUE)
  stopifnot(identical(target, compute(oracle$ledgr_snapshot_hash)))
  valid <- !startsWith(target, "ledgr_")
  if (valid) stopifnot(length(oracle$blocks) == ceiling(n / batch))
  do.call(rbind, lapply(c("slice", "boundary"), function(mode) {
    v <- variant(mode, bytes = TRUE, gut = gut)
    got <- compute(v$ledgr_snapshot_hash)
    equality <- if (valid) identical(oracle$blocks, v$blocks) else NA
    if (valid) stopifnot(v$changed == ceiling(n / batch))
    data.frame(case = label, mode, installed = target, fork = got, bytes_and_blocks = equality,
               ranges = v$changed)
  }))
}
last <- function(what) paste0("UPDATE snapshot_bars SET ", what,
  " WHERE snapshot_id='target' AND ts_utc=TIMESTAMP '2000-01-01'+INTERVAL 50000 SECOND")
duplicate <- c("CREATE TABLE copy AS SELECT * FROM snapshot_bars", "DROP TABLE snapshot_bars",
  "ALTER TABLE copy RENAME TO snapshot_bars",
  "INSERT INTO snapshot_bars SELECT * FROM snapshot_bars WHERE snapshot_id='target' LIMIT 1")
results <- rbind(one("mixed prefixes"), one("physical order", layout = "ordered"),
  one("exact", n = 60000L), one("one prefix", layout = "single"),
  one("full range plus one", n = 400001L, batch = 400000L),
  one("last changed", change = last("volume=42")), one("last NaN", change = last("volume='NaN'::DOUBLE")),
  one("number and time", change = last("volume='Infinity'::DOUBLE, ts_utc=ts_utc+INTERVAL 1 MICROSECOND")),
  one("duplicate", change = duplicate))
dbDisconnect(con, shutdown = TRUE)
write.csv(results, file.path(out, "cases.csv"), row.names = FALSE)
print(results[, c("case", "mode", "bytes_and_blocks", "ranges")], row.names = FALSE)
if (!gut) stopifnot(all(results$installed == results$fork), all(results$bytes_and_blocks, na.rm = TRUE))
