# One fresh process per installed version, shape, physical order and batch.
# Only synthetic rows. No file opens or proof clocks. SQL operator statistics
# come from DuckDB 2.0.1 EXPLAIN ANALYZE. No JSON enters a package API.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
shape <- args[1]
physical <- args[2]
batch <- as.integer(args[3])
n <- as.integer(args[4])
stopifnot(shape %in% c("sparse", "matched", "wide"), physical %in% c("key", "interleaved"),
          batch %in% c(100000L, 200000L, 400000L), n %in% c(10000L, 800000L))
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), config = list(threads = "1"))
table <- "snapshot_lifetime"
fields <- ledgr:::ledgr_r5_layout[[table]]
schema <- ledgr:::ledgr_experiment_store_schema_version
keys <- ledgr:::ledgr_r5_keys[[table]]
stopifnot(identical(keys, "fact_id"), schema == 135L || shape != "wide")
clocks <- c("effective_from", "effective_to", "knowledge_time")
# Same seven common values per row. Matched adds the three civil dates
# and source with knowledge. Wide also populates every remaining native
# field, including context the old lifetime constructor cannot express.
cols <- c(snapshot_id = "'test'", fact_id = "printf('L%07d', i)", instrument_id = "'A'",
          effective_from = "TIMESTAMP '2000-01-01'", effective_to = "TIMESTAMP '2000-01-02'",
          knowledge_time = "TIMESTAMP '2000-01-01'", assertion = "'known_active'",
          terminal_event = "NULL::VARCHAR")
if (schema == 134L) {
  civil <- provenance <- "{}"
  if (shape == "matched") {
    civil <- ledgr:::ledgr_fact_civil_encode(setNames(list("2000-01-01", "2000-01-02", "2000-01-01"), clocks))
    provenance <- ledgr:::ledgr_fact_provenance(data.frame(a = 1L), "feed", "evidenced")
  }
  cols <- c(cols, civil_time_json = as.character(dbQuoteString(con, civil)),
            provenance_json = as.character(dbQuoteString(con, provenance)))
} else {
  for (key in clocks) {
    cols[paste0(key, "_civil_date")] <- if (shape == "sparse") "NULL::DATE" else paste0(key, "::DATE")
    cols[paste0(key, c("_calendar_id", "_timezone", "_venue_id"))] <-
      if (shape == "wide") c("'calendar'", "'UTC'", "'market'") else "NULL::VARCHAR"
  }
  cols[c("source", "knowledge")] <- if (shape == "sparse") "NULL::VARCHAR" else c("'feed'", "'evidenced'")
  cols[c("knowledge_reason", "source_text", "source_metadata_id")] <-
    if (shape == "wide") c("'filing'", "'release'", "'reference'") else "NULL::VARCHAR"
}
stopifnot(identical(names(cols), c("snapshot_id", names(fields))))
index <- if (physical == "key") "j" else sprintf("(j * 65537) %% %d", n)
dbExecute(con, sprintf("CREATE TABLE fixture AS SELECT %s FROM (SELECT %s AS i FROM range(%d) x(j))",
  paste(cols, "AS", names(cols), collapse = ", "), index, n))
from <- paste("fixture WHERE", ledgr:::ledgr_r5_snapshot_filter)
peak <- function() unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20
before <- peak()
rows <- lapply(1:3, function(i) {
  t <- Sys.time()
  digest <- ledgr:::ledgr_r5_batched_section(con, table, from, "test", fields, keys, n, batch)
  elapsed <- as.numeric(difftime(Sys.time(), t, units = "secs"))
  data.frame(schema, shape, physical, n, batch, i, digest, elapsed, before, peak_MiB = peak())
})
# Same ordered encoder and first range as production. Keep only operator
# names, times and counters. No extra query included in the process peak.
order <- paste(ledgr:::ledgr_r5_key_expr(keys, fields), "ASC NULLS LAST")
range <- ledgr:::ledgr_r5_select_range(paste("SELECT * FROM", from), "test",
  ledgr:::ledgr_r5_key_expr(keys, fields), "system.main.encode(?::VARCHAR)", '"fact_id"',
  list("L0000000"), if (batch < n) list(sprintf("L%07d", batch)))
sql <- ledgr:::ledgr_r5_block_sql(table, ledgr:::ledgr_r5_row(fields), order, paste0("(", range$sql, ") AS batch"))
plan <- dbGetQuery(con, paste("EXPLAIN (ANALYZE, FORMAT JSON)", sql), params = unname(range$params))
z <- jsonlite::fromJSON(plan[[2]][1], simplifyVector = FALSE)
walk <- function(x) c(list(data.frame(schema, shape, physical, n, batch, operator = x$name,
  rows = x$intermediate_rows, size = x$intermediate_size_bytes, seconds = x$timing)),
  unlist(lapply(x$children, walk), recursive = FALSE))
ops <- do.call(rbind, walk(z$operator[[1L]]))
stopifnot(any(ops$operator == "WINDOW" & ops$rows == min(batch, n)))
dbDisconnect(con, shutdown = TRUE)
write.csv(do.call(rbind, rows), paste0(args[5], "-times.csv"), row.names = FALSE)
write.csv(ops, paste0(args[5], "-plan.csv"), row.names = FALSE)
