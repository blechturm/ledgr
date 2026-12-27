# Installed oracle versus each isolated fork on a disposable store.
con <- ledgr_db_init(tempfile(fileext = ".duckdb"))
id <- ledgr_snapshot_create(con, "target")
other <- ledgr_snapshot_create(con, "sibling")
dbExecute(con, "SET threads = 2")
dbExecute(con, "SET errors_as_json = true")
dbExecute(con, "SET default_collation = 'NOCASE'")
dbExecute(con, paste("INSERT INTO snapshot_bars SELECT 'target','A',",
  "TIMESTAMP '2020-01-01' + i * INTERVAL 1 SECOND, 1, 1, 1, 1,",
  "CASE WHEN i % 2 = 0 THEN NULL ELSE '-0'::DOUBLE END FROM range(20001) t(i)"))
dbExecute(con, paste("INSERT INTO snapshot_lifetime (snapshot_id, fact_id, instrument_id, effective_from,",
  "knowledge_time, assertion, source, knowledge, source_text) SELECT owner,",
  "CASE WHEN i%2=0 THEN 'F' ELSE 'f' END || printf('%06d',i//2),'A',",
  "TIMESTAMP '2020-01-01'+ i* INTERVAL 1 SECOND, TIMESTAMP '2020-01-01',",
  "'known_active','feed','evidenced',owner || i::VARCHAR FROM",
  "(SELECT j * 101 % 20001 AS i FROM range(20001) t(j)) a CROSS JOIN",
  "(VALUES ('target'),('sibling')) t(owner)"))
dbExecute(con, paste("INSERT INTO snapshot_bars SELECT 'sibling','A',TIMESTAMP '2020-01-01',",
  "1, 1, 1, 1, 'nan'::DOUBLE"))
compute <- function(mode, gut = FALSE) {
  v <- variant(mode, capture = TRUE, gut = gut)
  v$limit <- 10000L
  hash <- if (mode == "installed") ledgr:::ledgr_snapshot_hash else v$ledgr_snapshot_hash
  value <- tryCatch(hash(con, id, batch_rows = 10000L),
    ledgr_invalid_state = function(e) paste(class(e)[1], conditionMessage(e)))
  list(value = value, blocks = v$blocks, changed = v$changed)
}
one <- function(case, sql = character()) {
  dbBegin(con)
  on.exit(dbRollback(con))
  for (s in sql) dbExecute(con, s)
  installed <- compute("installed")
  current <- compute("current")
  stopifnot(identical(installed$value, current$value))
  do.call(rbind, lapply(c("fused", "late"), function(mode) {
    actual <- compute(mode, mode == "fused" && identical(Sys.getenv("GUT_BARS"), "1"))
    valid <- !startsWith(installed$value, "ledgr_")
    equal <- if (valid) identical(current$blocks, actual$blocks) else NA
    data.frame(case, mode, expected = installed$value, actual = actual$value,
               blocks_equal = equal, changed = actual$changed)
  }))
}
last <- " WHERE ts_utc = TIMESTAMP '2020-01-01' + INTERVAL 20000 SECOND AND snapshot_id='target'"
bars <- function(what) paste0("UPDATE snapshot_bars SET ", what, last)
duplicate <- c("CREATE TABLE copy AS SELECT * FROM snapshot_bars", "DROP TABLE snapshot_bars",
  "ALTER TABLE copy RENAME TO snapshot_bars",
  "INSERT INTO snapshot_bars SELECT * FROM snapshot_bars WHERE snapshot_id='target' LIMIT 1")
results <- rbind(one("two owners"), one("last NaN", bars("volume='NaN'::DOUBLE")),
  one("first infinity", "UPDATE snapshot_bars SET open='-infinity'::DOUBLE WHERE ts_utc=TIMESTAMP '2020-01-01'"),
  one("mixed faults", bars("high='Infinity'::DOUBLE, ts_utc=ts_utc+INTERVAL 1 MICROSECOND")),
  one("invalid endpoint", bars("ts_utc=TIMESTAMP 'infinity'")),
  one("duplicate", duplicate), one("duplicate and bad number", c(duplicate, bars("volume='NaN'::DOUBLE"))),
  one("small", "DELETE FROM snapshot_bars WHERE ts_utc > TIMESTAMP '2020-01-01'"),
  one("changed evidence", "UPDATE snapshot_lifetime SET source_text='other' WHERE fact_id='F000002' AND snapshot_id='target'"))
put(results, "cases")
dbDisconnect(con, shutdown = TRUE)
