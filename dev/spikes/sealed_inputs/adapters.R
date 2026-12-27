# Optional companion source checkout. Synthetic fixtures, no provider services.
library(ledgr)
library(ledgr.sharadar)
library(testthat)
args <- commandArgs(TRUE)
pkg <- args[1]
st <- file.path(pkg,"ledgr.sharadar/tests/testthat")
e <- new.env(parent=asNamespace("ledgr.sharadar"))
for(file in list.files(st,"^helper.*[.]R$",full.names=TRUE)) sys.source(file,e)
life <- parse(file.path(st,"test-lifetime-facts-v002.R"))[[1]]
stopifnot(identical(life[[2]],quote(local_terminal_only_translation)))
eval(life,e)
fmp <- new.env()
for(file in list.files(file.path(pkg,"ledgr.fmp/R"),"[.]R$",full.names=TRUE)) sys.source(file,fmp)
exercise <- function() {
  fixture <- e$local_post_exit_export_fixture()
  br <- sharadar_ledgr_membership_facts(fixture$lake_con,fixture$build_id,
    as.Date("2020-06-01"),as.Date("2020-06-02"),"post_exit_fixture")
  ld <- e$local_ledgr_adapter_fixture(with_terminal=TRUE)
  sn <- e$local_ledgr_adapter_snapshot(ld)
  on.exit(ledgr_snapshot_close(sn),add=TRUE)
  div <- e$local_dividend_adapter_fixture()
  pp <- e$local_dividend_projection(div)
  lt <- e$local_terminal_only_translation()
  fields <- function(path,values) {
    decoded <- lapply(values,ledgr:::ledgr_json_read_nested)
    names_in <- function(x) paste(sort(unique(unlist(lapply(x,names)))),collapse="|")
    data.frame(path,rows=length(values),variants=length(unique(values)),fields=names_in(decoded),
      payload=names_in(lapply(decoded,function(z) z$payload)))
  }
  con <- ledgr:::ledgr_snapshot_connection(sn)$con
  stored <- function(t) fields(t,DBI::dbGetQuery(con,
    paste("SELECT provenance_json FROM snapshot_",t,sep=""))$provenance_json)
  result <- do.call(rbind,lapply(c("membership_sets","membership","lifetime","sessions"),stored))
  result <- rbind(result,fields("reference_sets",br$family$headers$provenance_json),
    fields("life_translation",lt$translated$family$rows$provenance_json),
    fields("actions",pp$dividends$family$rows$provenance_json))
  clock <- vapply(br$source_snapshots$provenance,function(x) x$boundary_utc,"")
  stopifnot(identical(unname(clock),format(br$source_snapshots$effective_from,"%Y-%m-%dT%H:%M:%SZ",tz="UTC")))
  core <- fmp$fmp_build_smoke_instruments()
  ins <- fmp$fmp_ledgr_instruments(core[1L,,drop=FALSE])
  parsed <- ledgr:::ledgr_json_read_nested(ins$meta_json[1])
  stopifnot(identical(parsed$source_priority,core$source_priority[1]))
  bars <- data.frame(instrument_id=ins$instrument_id,ts_utc=as.POSIXct("2024-01-01",tz="UTC")+86400*0:2,
    open=10,high=10,low=10,close=10,volume=100)
  sm <- fmp$fmp_run_snapshot_ready_flat_smoke(bars,ins,tempfile(fileext=".duckdb"),
    "fixture","flat",10000,1L,fmp$fmp_ledgr_smoke_metadata())
  on.exit(ledgr_snapshot_close(sm$snapshot),add=TRUE)
  stopifnot(all(sm$equity$equity==10000),nrow(sm$equity)>0)
  result <- rbind(result,fields("fmp_instrument",ins$meta_json))
  print(result)
  write.csv(result,file.path(args[2],"adapters.csv"),row.names=FALSE)
}
exercise()
