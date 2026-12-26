# Installed end-to-end status corrections, invalid observations and relocated read.
library(ledgr)
out <- commandArgs(TRUE)[1]
scale_case <- function(vary,n=1000L) {
  ids <- sprintf("S%04d",seq_len(n))
  dates <- as.POSIXct("2024-01-01 16:00:00",tz="UTC")+86400*0:5
  sessions <- ledgr_facts_sessions(data.frame(session_date=as.Date(dates),status="open",
    session_open="09:30:00",session_close="16:00:00",knowledge_time=dates[1]-86400),venue_id="XNYS")
  input <- data.frame(instrument_id=rep(ids,each=2),effective_from=dates[1],
    knowledge_time=dates[1:2],status=c("halted","active"),source="fixture",
    fact_id=paste0(rep(ids,each=2),c("a","b")),revision_id=c("1","2"),
    supersedes_fact_id=as.vector(rbind(NA_character_,paste0(ids,"a"))))
  input$provenance <- lapply(if(vary) input$fact_id else rep("common",2*n),function(x) list(record=x))
  build <- system.time(facts <- ledgr_facts_trading_status(input))[["elapsed"]]
  bars <- data.frame(instrument_id=rep(ids,each=6),ts_utc=dates,open=10,
    high=c(10,10,9,10,10,10),low=10,close=10,volume=100,extra=rep(ids,each=6))
  path <- tempfile(fileext=".duckdb")
  seal <- system.time(s <- ledgr_snapshot_from_df(bars,db_path=path,snapshot_id="scale",
    facts=ledgr_facts(facts,sessions),invalid_observations="quarantine"))[["elapsed"]]
  ledgr_snapshot_close(s)
  moved <- tempfile(fileext=".duckdb")
  stopifnot(!file.exists(paste0(path,".wal")),file.rename(path,moved))
  open <- system.time(o <- ledgr_snapshot_open(moved,verify=TRUE))[["elapsed"]]
  on.exit(ledgr_snapshot_close(o))
  read <- system.time(q <- ledgr_snapshot_quarantine(o))[["elapsed"]]
  info <- ledgr_snapshot_info(o)
  cat("vary",vary,"bytes",file.size(moved),"build",build,"create+seal",seal,
      "verify open",open,"read",read,"\n")
  data.frame(vary,status=nrow(facts$rows),links=sum(!is.na(facts$rows$supersedes_fact_id)),
    distinct=length(unique(facts$rows$provenance_json)),invalid=nrow(q),excluded=all(q$disposition=="excluded"),
    bars=info$bar_count,root=info$snapshot_hash)
}
result <- rbind(scale_case(FALSE),scale_case(TRUE))
result$changed <- result$root[1]!=result$root[2]
result$root <- NULL
write.csv(result,file.path(out,"scale.csv"),row.names=FALSE)
