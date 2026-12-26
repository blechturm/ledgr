# Unchanged installed rule 5 only. All output goes to a new scratch directory.
library(ledgr)
library(DBI)
out <- commandArgs(TRUE)[1]
repo <- normalizePath(file.path(dirname(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))),"../../.."))
source(file.path(repo,"tests/testthat/helper-data.R"))
stopifnot(dir.create(out), !ledgr:::.ledgr_debug, ledgr:::ledgr_fact_schema_version==1L)
record <- function(x,n) write.csv(x,file.path(out,paste0(n,".csv")),row.names=FALSE)
status <- function(expr) tryCatch({force(expr);"ok"},error=function(e)class(e)[1])
con=ledgr_db_init(":memory:")
nest=function(n)Reduce(function(x,i) list(node=x), seq_len(n),init=1L)
cases=list(named=list(x=1L),date=list(x=as.Date("2024-01-02")),ordered=list(x=ordered("a")),empty=list(x=character()),missing=list(x=NA_character_),null=list(x=NULL),nested=list(x=list(1,"a")),matrix=list(x=matrix(1:4,2)),frame=list(x=data.frame(a=1:2)),depth16=nest(16),depth17=nest(17),depth18=nest(18),nodes65537=list(x=as.list(seq_len(65535))),dup=list(x=1,x=2),raw=list(x=as.raw(1:3)))
status=function(expr)tryCatch({force(expr);"ok"},error=function(e)class(e)[1])
bounds=do.call(rbind,lapply(names(cases),function(k) {
 x=cases[[k]]
 data.frame(shape=k,base=status(ledgr_snapshot_create(con,k,meta=x)),bounded=status(ledgr:::ledgr_parameter_value(x)))
}))
record(bounds,"bounds");dbDisconnect(con,shutdown=TRUE)
at <- as.POSIXct("2024-01-02 16:00:00",tz="UTC")
d <- data.frame(instrument_id=c("AAA","BBB"),effective_from=at,knowledge_time=at,source="data")
make <- function(d,full=TRUE) ledgr_facts_membership_snapshots(d,"u",complete=full)
getq <- function(x,id="CCC") ledgr_facts_resolve(x,"membership","u",at,instruments=id)
notes <- function(note,rev=FALSE,duplicate=FALSE) {
  d$provenance <- lapply(note,function(v)list(text=v))
  if(duplicate) d$instrument_id <- "AAA"
  make(if(rev)d[2:1,] else d)
}
L <- d[1,-1]; L$members <- list(d$instrument_id)
E <- L; E$members <- list(character())
cases <- list(rows=make(d),members=make(L),empty=make(E),partial=make(L,FALSE),
  mixed=notes(c("a","b")),reversed=notes(c("a","b"),TRUE),uniform=notes(c("a","a")),
  duplicate=notes(c("a","b"),duplicate=TRUE),dupReverse=notes(c("a","b"),TRUE,TRUE))
bars <- constant_bars(list(AAA=10:11,BBB=10:11,CCC=10:11),"2024-01-02")
bars$ts_utc <- bars$ts_utc+16*3600
seal <- function(x,path=tempfile(fileext=".duckdb")) {
  s <- ledgr_snapshot_from_df(bars,db_path=path,snapshot_id="base",facts=ledgr_facts(x))
  ledgr_snapshot_close(s)
}
record(do.call(rbind,lapply(names(cases),function(k){
  f <- cases[[k]]
  q <- getq(f)
  data.frame(case=k,hash=f$fact_hash,set=f$headers$set_id,header=f$headers$provenance_json,
    first=getq(f,"AAA")$rows$evidence_ids,omitted=q$rows$member,support=q$rows$evidence_ids,
    history=nrow(ledgr_facts_history(f,"membership","u")$evidence),seal=status(seal(f)))
})),"sets")
civil <- d; civil$effective_from <- civil$knowledge_time <- as.Date("2024-01-02")
unresolved <- make(civil)
venue <- availability_sessions(2,venue_id="XN|YS",knowledge_time=at-8*3600,start="2024-01-02")
resolved <- ledgr_facts(unresolved,venue)
session <- ledgr_facts_resolve(venue,"sessions","XN|YS",at)
stopifnot(is.na(ledgr:::ledgr_facts_resolution_knowledge_time(session)[1]),
  session$evidence$knowledge_time[1]==at-8*3600)
bundle <- ledgr_facts(cases$rows)
saveRDS(list(family=unresolved,bundle=bundle,resolved=resolved),file.path(out,"v1.rds"))
stopifnot(grepl("resolved_ts_utc",resolved$families[[1]]$headers$civil_time_json),
          !grepl("resolved_ts_utc",unresolved$headers$civil_time_json))
record(do.call(rbind,lapply(list(1L,NULL,0L,2L,1.9,"1"),function(v){
  f <- cases$rows; b <- child <- bundle
  f$schema_version <- b$schema_version <- child$families[[1]]$schema_version <- v
  hist <- function(x) ledgr_facts_history(x,"membership","u")
  data.frame(marker=paste(typeof(v),paste(v,collapse="")),family=status(hist(f)),child=status(hist(child)),bundle=status(hist(b)))
})),"versions")
cutoff <- function(second,full=TRUE,interval=FALSE) {
  x <- d; x$knowledge_time <- x$effective_from <- at+c(0,86400)
  x$set_id <- c("index|v1",second)
  if(interval) {
    x$fact_id <- x$set_id; x$set_id <- NULL; x$member <- TRUE
    f <- ledgr_facts_membership_intervals(x,"u")
  } else f <- make(x,full)
  b <- ledgr_facts(f)
  path <- tempfile(fileext=".duckdb")
  seal(f,path)
  old <- file.path(out,paste0(second,full,interval,".duckdb"))
  original <- ledgr_snapshot_open(path,verify=TRUE)
  initial <- lapply(c("AAA","CCC"),function(id)getq(original,id))
  ledgr_snapshot_close(original)
  stopifnot(file.rename(path,old))
  s <- ledgr_snapshot_open(old,verify=TRUE)
  on.exit(ledgr_snapshot_close(s))
  routes <- list(family=f,bundle=b,moved=s,sealed=initial)
  do.call(rbind,lapply(names(routes),function(n) do.call(rbind,lapply(c("AAA","CCC"),function(id) {
    q <- if(n=="sealed")initial[[match(id,c("AAA","CCC"))]] else getq(routes[[n]],id)
    expected <- c(if(!interval&&(id=="AAA"||full))"set:index|v1",
                  if(id=="AAA") paste0("fact:",f$rows$fact_id[f$rows$instrument_id==id]))
    data.frame(second,full,interval,route=n,id,member=q$rows$member,
      required=paste(expected,collapse=";"),actual=paste(q$evidence$evidence_id,collapse=";"),
      future=sum(q$evidence$knowledge_time>at))
  }))))
}
record(rbind(cutoff("index"),cutoff("other"),cutoff("index",FALSE),cutoff("index",TRUE,TRUE)),"cutoffs")

# Real public outputs including corrections, generated and supplied identifiers,
# quarantine, schedule settings and withheld civil markers. Keep raw fixtures off git.
cal <- ledgr_facts_sessions_qlcal(qlcal::getCalendar("UnitedStates/NYSE"),as.Date("2024-07-03"),
  as.Date("2024-07-05"),"NY","America/New_York","09:30:00","16:00:00",
  overrides=data.frame(session_date=as.Date("2024-07-03"),status="open",session_open="09:30:00",
    session_close="13:00:00"), provenance=list(source="test"))
correction <- ledgr_facts_trading_status(data.frame(instrument_id="AAA",effective_from=at,
  knowledge_time=at+c(0,86400),status=c("halted","active"),source="feed",fact_id=c("a","b"),
  revision_id=c("r1","r2"),supersedes_fact_id=c(NA,"a")))
bars$extra <- 1:6; bars$high[1] <- 9
bad <- ledgr_snapshot_from_df(bars,db_path=file.path(out,"bad.duckdb"),snapshot_id="bad",
  facts=ledgr_facts(availability_sessions(2,start="2024-01-02"),correction),invalid_observations="quarantine")
invalid <- ledgr_snapshot_quarantine(bad)
ledgr_snapshot_close(bad)
record(data.frame(calendar=cal$fact_hash,early=as.numeric(cal$rows$session_close[1]),
  correction=correction$fact_hash,ids=paste(correction$rows$fact_id,collapse=";"),
  linked=correction$rows$supersedes_fact_id[!is.na(correction$rows$supersedes_fact_id)],
  invalid=invalid$quarantine_id,reason=invalid$reason,clock=as.numeric(resolved$families[[1]]$headers$effective_from),
  family=unresolved$fact_hash,bundle=resolved$bundle_hash,venue=as.numeric(session$evidence$knowledge_time[1]),
  printed=is.na(ledgr:::ledgr_facts_resolution_knowledge_time(session)[1])),"records")
saveRDS(list(cal,correction,invalid,session,cases),file.path(out,"inputs.rds"))
# Observe settings at public seal and verified open and at a forced attached proof.
built <- direct_snapshot(instrument_rows("A"),constant_bars(list(A=1:3)),seal=FALSE)
observe <- function(con,split=FALSE) {
  dbExecute(con,"SET threads=2")
  sibling <- dbConnect(con@driver,dbdir=if(split)run_path else built$path)
  on.exit(dbDisconnect(sibling))
  setting <- function(db) dbGetQuery(db,"SELECT current_setting('threads') n")$n
  snap <- function(stage) data.frame(stage,caller=setting(con),sibling=setting(sibling))
  before <- snap(if(split)"split-before" else "seal-before")
  if(split) {
    bound <- ledgr:::ledgr_bind_source(con,list(kind="external",locator=built$path,id="direct",root=root))
    on.exit(bound$release(),add=TRUE,after=FALSE)
    stopifnot(identical(ledgr:::ledgr_prove_source(bound$con,force=TRUE),root))
    return(rbind(before,snap("split-proof")))
  }
  root <<- ledgr_snapshot_seal(con,"direct")
  after <- snap("seal-after")
  release <- ledgr:::ledgr_store_register(built$path,con)
  on.exit(release(),add=TRUE,after=FALSE)
  ledgr:::ledgr_snapshot_verified_reset()
  opened <- ledgr_snapshot_open(built$path,"direct",verify=TRUE)
  on.exit(ledgr_snapshot_close(opened),add=TRUE,after=FALSE)
  rbind(before,after,snap("verified"))
}
run_path <- tempfile(fileext=".duckdb")
record(rbind(with_store(built$path,observe),with_store(run_path,function(con)observe(con,TRUE))),"threads")
