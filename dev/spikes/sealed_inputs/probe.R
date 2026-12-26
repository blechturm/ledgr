# Installed rule 5, read-only. Only aggregate counts, field names and clocks.
library(ledgr)
library(DBI)
probe <- function(path,out) {
  stopifnot(file.exists(path), !file.exists(paste0(path,".wal")), !ledgr:::.ledgr_debug)
  con <- dbConnect(duckdb::duckdb(shared_home = FALSE),path,read_only = TRUE)
  on.exit(dbDisconnect(con,shutdown = TRUE))
  q <- function(sql) dbGetQuery(con,sql)
  dbExecute(con,"SET threads=4")
  h <- q("SELECT snapshot_id,hash_rule_version,snapshot_hash,status FROM snapshots")
  stopifnot(nrow(h) == 1L, h$status == "SEALED", h$hash_rule_version == 5L)
  cat("File bytes",file.size(path),"DuckDB",as.character(packageVersion("duckdb")),"\n")
  fields <- q("SELECT table_name,column_name FROM information_schema.columns
               WHERE table_schema='main' AND ends_with(column_name,'_json') ORDER BY 1,2")
  counts <- lapply(seq_len(nrow(fields)),function(i) {
    t <- fields$table_name[i]
    f <- fields$column_name[i]
    n <- q(paste("SELECT count(*) n FROM",t))$n
    x <- q(sprintf("SELECT coalesce(sum(n),0) AS present,count(*) AS variants,
      coalesce(sum(n*octet_length(encode(v))),0) AS expanded,
      coalesce(sum(octet_length(encode(v))),0) AS distinct_bytes
      FROM (SELECT %1$s v,count(*) n FROM %2$s WHERE %1$s IS NOT NULL GROUP BY 1)",f,t))
    storage <- q(sprintf("SELECT string_agg(DISTINCT compression, '+' ORDER BY compression) codec,
      count(DISTINCT block_id) FILTER (WHERE block_id>=0) blocks
      FROM pragma_storage_info('%s') WHERE column_name='%s'",t,f))
    keys <- q(sprintf("SELECT DISTINCT %s AS v FROM %s WHERE %s IS NOT NULL LIMIT 1",f,t,f))
    if(nrow(keys)) cat(t,f,paste(names(ledgr:::ledgr_json_read_nested(keys$v)),collapse=","),"\n")
    data.frame(fields[i,],rows=n,x,storage)
  })
  write.csv(do.call(rbind,counts),file.path(out,"inventory.csv"),row.names=FALSE)
  ties <- q("WITH groups AS (
      SELECT entitlement_time, effective_time, knowledge_time, count(*) n,
             count(DISTINCT parent_instrument_id) parents
      FROM snapshot_equity_corporate_actions
      WHERE complete AND gross_cash_validated AND gross_cash_per_parent_unit IS NOT NULL
        AND entitlement_time IS NOT NULL AND effective_time IS NOT NULL AND knowledge_time IS NOT NULL
      GROUP BY 1,2,3)
    SELECT sum(n) eligible_rows,count(*) clock_groups,
           count(*) FILTER(WHERE parents>1) multi_parent_groups,
           sum(n) FILTER(WHERE parents>1) multi_parent_rows,max(n) max_rows FROM groups")
  write.csv(ties,file.path(out,"ties.csv"),row.names=FALSE)
  for(i in 1:2) {
    elapsed <- system.time(value <- ledgr:::ledgr_snapshot_hash(con,h$snapshot_id))
    stopifnot(identical(value,h$snapshot_hash))
    cat("full",i,elapsed[["elapsed"]],"\n")
  }
  src <- ledgr:::ledgr_r5_store(con,NULL)
  cnt <- ledgr:::ledgr_r5_counts(con,src,h$snapshot_id,ledgr:::ledgr_r5_catalogue(con,src))
  seen <- list()
  for (kind in c("bars","facts","facts","bars")) {
    part <- cnt
    part$n[(names(cnt$n) == "snapshot_bars") != (kind == "bars")] <- 0
    elapsed <- system.time(sec <- ledgr:::ledgr_r5_sections(con,src,h$snapshot_id,part,400000L))
    kept <- sec[part$n[names(sec)]>0]
    if(!is.null(seen[[kind]])) stopifnot(identical(seen[[kind]],kept))
    seen[[kind]] <- kept
    cat(kind,sum(part$n[names(sec)]),elapsed[["elapsed"]],"\n")
  }
}
args <- commandArgs(TRUE)
probe(args[1],args[2])
