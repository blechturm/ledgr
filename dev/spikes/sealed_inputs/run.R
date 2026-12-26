# Current-product probes only. Run in a fresh process against installed ledgr.
library(ledgr)
library(DBI)
out <- commandArgs(TRUE)[1]
stopifnot(dir.exists(out),!ledgr:::.ledgr_debug)
days <- as.Date("2024-01-01")+0:6
sessions <- ledgr_facts_sessions(data.frame(session_date=days,
  status=ifelse(1:7<=5,"open","closed"),session_open=ifelse(1:7<=5,"09:30:00",NA),
  session_close=ifelse(1:7<=5,"16:00:00",NA),knowledge_time=as.POSIXct("2023-12-01",tz="UTC")),venue_id="XNYS")
bars <- data.frame(instrument_id="AAA",ts_utc=as.POSIXct("2024-01-01 16:00:00",tz="UTC")+86400*0:5,
  open=10,high=10,low=10,close=10,volume=100,vendor="first")
fixture <- function(meta='{"p":1}',evidence="a",extra="first",bad=9,basis="split_adjusted",
                    known="2023-12-01",id="S") {
  path <- tempfile(fileext=".duckdb")
  bars$high[2] <- bad
  bars$vendor[2] <- extra
  status <- ledgr_facts_trading_status(data.frame(instrument_id="AAA",status="active",source="X",
    fact_id=id,knowledge_time=as.POSIXct(known,tz="UTC"),effective_from=bars$ts_utc[1],
    provenance=I(list(list(version=evidence)))))
  s <- ledgr_snapshot_from_df(bars,data.frame(instrument_id="AAA",meta_json=meta),
    db_path=path,snapshot_id="same",facts=ledgr_facts(sessions,status),
    invalid_observations="quarantine",price_basis=basis)
  ledgr_snapshot_close(s)
  moved <- tempfile(fileext=".duckdb")
  stopifnot(file.rename(path,moved))
  o <- ledgr_snapshot_open(moved,verify=TRUE)
  on.exit(ledgr_snapshot_close(o))
  qi <- ledgr_snapshot_quarantine(o)
  info <- ledgr_snapshot_info(o)
  gate <- tryCatch({ledgr_experiment(o,strategy=function(ctx,params) ctx$flat(),
    opening=ledgr_opening(cash=10000),cost_model=ledgr_cost_zero());"ok"},error=function(e) class(e)[1])
  data.frame(root=info$snapshot_hash,id=status$rows$fact_id,gate,
    reasons=paste(sort(qi$reason),collapse="|"),
    extra=any(grepl(extra,qi$original_row_json[qi$reason=="ohlc_invalid"],fixed=TRUE)))
}
cases <- list(base=list(),instrument=list(meta='{"p":2}'),unparsed=list(meta="opaque"),
  provenance=list(evidence="b"),known=list(known="2023-12-02"),extra=list(extra="second"),
  ohlc=list(bad=8),basis=list(basis="distribution_adjusted"),generated=list(id=NA_character_),
  generated_b=list(id=NA_character_,evidence="b"))
x <- do.call(rbind,lapply(cases,function(z) do.call(fixture,z)))
reference <- ifelse(startsWith(names(cases),"generated"),9L,1L)
x <- data.frame(case=names(cases),root_changed=x$root!=x$root[reference],id_changed=x$id!=x$id[reference],
                x[c("gate","reasons","extra")])
print(x)
write.csv(x,file.path(out,"effects.csv"),row.names=FALSE)
