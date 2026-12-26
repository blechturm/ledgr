# Read-only D7 reconnaissance. Supply a closed, trusted historical rule-5
# store as the only argument. Emit aggregates only. No product schema open.
library(ledgr)
library(DBI)
inspect <- function(path) {
  stopifnot(file.exists(path), !file.exists(paste0(path, ".wal")))
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE), path, read_only = TRUE)
  on.exit(dbDisconnect(con, shutdown = TRUE))
  q <- function(sql) dbGetQuery(con, sql)
  dbExecute(con, "SET threads=4")
  h <- q("SELECT snapshot_id, hash_rule_version, snapshot_hash FROM snapshots")
  stopifnot(nrow(h) == 1, h$hash_rule_version == 5)
  tables <- names(ledgr:::ledgr_r5_layout)
  for (t in tables) {
    cat(t, q(paste("select count(*) n from", t))$n, "\n")
    for (f in grep("_json$", dbListFields(con, t), value = TRUE)) {
      counts <- q(sprintf(paste("SELECT sum(n) AS present, count(*) AS variants,",
        "sum(n * octet_length(encode(v))) AS expanded, sum(octet_length(encode(v))) AS unique_bytes",
        "FROM (SELECT %1$s v, count(*) n FROM %2$s WHERE %1$s IS NOT NULL GROUP BY 1)"), f, t))
      cat(f, unlist(counts), "\n")
    }
  }
  cat("file bytes", file.size(path), "\n")
  print(q(paste("SELECT column_name, string_agg(distinct compression, ',') codecs,",
    "count(distinct block_id) filter (where block_id >= 0) blocks",
    "FROM pragma_storage_info('snapshot_membership') WHERE column_name LIKE '%json' GROUP BY 1")))
  for (i in 1:2) {
    clock <- system.time(hash <- ledgr:::ledgr_snapshot_hash(con, h$snapshot_id))
    stopifnot(identical(hash, h$snapshot_hash))
    cat("full rule 5, seconds", clock[["elapsed"]], "\n")
  }
  src <- ledgr:::ledgr_r5_store(con, NULL)
  counts <- ledgr:::ledgr_r5_counts(con, src, h$snapshot_id, ledgr:::ledgr_r5_catalogue(con, src))
  for (kind in c("bars", "facts", "facts", "bars")) {
    subset <- counts
    subset$n[(names(counts$n) == "snapshot_bars") != (kind == "bars")] <- 0
    elapsed <- system.time(sections <- ledgr:::ledgr_r5_sections(con, src, h$snapshot_id, subset, 400000L))
    keep <- names(sections)[subset$n[names(sections)] > 0]
    if (exists("previous", inherits = FALSE) && !is.null(previous[[kind]]))
      stopifnot(identical(previous[[kind]], sections[keep]))
    if (!exists("previous", inherits = FALSE)) previous <- list()
    previous[[kind]] <- sections[keep]
    cat(kind, "section seconds", elapsed[["elapsed"]], "\n")
  }
}
inspect(commandArgs(TRUE)[[1L]])
