# Run against each retained mixed fixture. Inspect existing checkpoint and
# the individual reader phases. No reopen gate or product modifications.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
id <- ledgr:::ledgr_experiment_store_schema_version
con <- dbConnect(duckdb::duckdb(shared_home = FALSE), args[1], read_only = TRUE)
tables <- grep("^snapshot_", dbListTables(con), value = TRUE)
counts <- do.call(rbind, lapply(tables, function(name) {
  blocks <- dbGetQuery(con, paste0("PRAGMA storage_info('", name, "')"))$block_id
  data.frame(schema = id, table = name, rows = dbGetQuery(con, paste("SELECT count(*) n FROM", name))$n,
             blocks = length(unique(blocks[!is.na(blocks) & blocks >= 0])))
}))
write.csv(counts[counts$rows > 0, ], paste0(args[2], "-storage.csv"), row.names = FALSE)
if (id == 135L) {
  source <- ledgr:::ledgr_r5_store(con, NULL)
  phases <- lapply(1:4, function(i) {
    t <- Sys.time()
    header <- ledgr_snapshot_info(con, "width")
    u <- Sys.time()
    x <- ledgr:::ledgr_observation_read(con, source, "width")
    v <- Sys.time()
    stopifnot(nrow(x$rows) == 8000, nrow(x$fields) == 64000)
    data.frame(i, info_ms = 1000 * as.numeric(u - t), evidence_ms = 1000 * as.numeric(v - u))
  })
  write.csv(do.call(rbind, phases), paste0(args[2], "-read.csv"), row.names = FALSE)
}
dbDisconnect(con, shutdown = TRUE)
