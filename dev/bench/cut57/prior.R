# Reverify an earlier day's sealed rule 5 W1 directly, ignoring schema-134 admission.
# Aggregate output only. Use with the archived Cut 52 candidate W1, never as an opener.
library(ledgr)
library(DBI)
p <- commandArgs(TRUE)[1]
stopifnot(file.exists(p),!file.exists(paste0(p,".wal")))
con <- dbConnect(duckdb::duckdb(shared_home=FALSE),p,read_only=TRUE)
h <- dbGetQuery(con,paste("SELECT snapshot_id, snapshot_hash, hash_rule_version,",
  "CAST(created_at_utc AS DATE) < current_date AS prior_day FROM snapshots"))
stopifnot(nrow(h)==1L,h$prior_day,h$hash_rule_version==5L,
  h$snapshot_hash=="b66c3a9be3e3e97e43a8794df18161ce8fd676f3abf1591b03a6353f394c1596")
dbExecute(con,"SET threads=4")
stopifnot(identical(ledgr:::ledgr_snapshot_hash(con,h$snapshot_id),h$snapshot_hash))
dbDisconnect(con,shutdown=TRUE)
message("Earlier W1, same rule 5 root")
