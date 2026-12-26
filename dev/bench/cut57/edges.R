# Unchanged admission and return shape, separate from the proposed contract.
library(ledgr)
library(DBI)
out <- commandArgs(TRUE)[1]
stopifnot(dir.create(out))
repo <- normalizePath(file.path(dirname(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))),"../../.."))
source(file.path(repo,"tests/testthat/helper-data.R"))
con <- ledgr_db_init(":memory:")
observe <- function(x) paste(capture.output(dput(x)),collapse=" ")
e <- intToUtf8(233)
latin <- iconv(e,from="UTF-8",to="latin1"); Encoding(latin) <- "latin1"
values <- list(nested=list(tags=c("a","b"),v=1L),date=as.Date("2024-01-02"),
  ordered=ordered("a"),factor=factor("a",levels=c("a","b")),matrix=matrix(1:4,2),
  empty=character(),missing=NA_character_,null=NULL,raw=as.raw(1:3),
  utc=as.POSIXct("2024-01-02",tz="UTC"),local=as.POSIXct("2024-01-02",tz="Europe/Vienna"),
  latin=latin,nan=NaN,infinite=Inf,integer64=bit64::as.integer64(123),elapsed=as.difftime(2,units="mins"),
  hms=hms::as_hms(30),list=I(list("x")))
result <- function(expr) tryCatch(force(expr),error=function(e)
  paste(class(e)[1],conditionMessage(e),sep=" | "))
md <- do.call(rbind,lapply(names(values),function(n) {
  x <- list(v=values[[n]])
  old <- result({
    ledgr_snapshot_create(con,n,x)
    info <- ledgr_snapshot_info(con,n)
    observe(ledgr:::ledgr_json_read_nested(info$meta_json[[1]]))
  })
  bounded <- result(observe(ledgr:::ledgr_parameter_value(x)))
  data.frame(n,old,bounded)
}))
id <- ledgr_snapshot_create(con,"reserved",list(n_bars=999L))
dbAppendTable(con,"snapshot_instruments",cbind(snapshot_id=id,instrument_rows("A")))
dbAppendTable(con,"snapshot_bars",cbind(snapshot_id=id,constant_bars(list(A=1:3))))
invisible(ledgr_snapshot_seal(con,id))
info <- ledgr_snapshot_info(con,id)
stopifnot(info$bar_count==3,ledgr:::ledgr_json_read_nested(info$meta_json[[1]])$n_bars==999)
dbDisconnect(con,shutdown=TRUE)
write.csv(md,file.path(out,"envelope.csv"),row.names=FALSE,fileEncoding="UTF-8")
one <- function(x,mode) {
  d <- constant_bars(list(AAA=10:11)); d$ts_utc <- d$ts_utc+16*3600
  d$extra <- rep_len(x,nrow(d))
  stopifnot(length(d$extra)==nrow(d))
  if(mode=="off")d$ts_utc[2] <- d$ts_utc[2]+60
  if(mode=="invalid")d$high[2] <- 9
  s <- ledgr_snapshot_from_df(d,db_path=tempfile(fileext=".duckdb"),snapshot_id="extras",
    facts=ledgr_facts(availability_sessions(2)),invalid_observations=if(mode=="invalid")"quarantine" else "error")
  on.exit(ledgr_snapshot_close(s))
  if(mode=="ordinary")return("ok")
  q <- ledgr_snapshot_quarantine(s)
  observe(ledgr:::ledgr_json_read_nested(q$original_row_json[[1]])$extra)
}
extra <- do.call(rbind,lapply(c("integer64","elapsed","hms","list","ordered","factor","raw","utc","nan"),function(n)
  data.frame(n,ordinary=result(one(values[[n]],"ordinary")),off=result(one(values[[n]],"off")),
    invalid=result(one(values[[n]],"invalid")))))
write.csv(extra,file.path(out,"extras.csv"),row.names=FALSE)
