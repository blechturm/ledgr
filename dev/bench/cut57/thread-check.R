# Same control as base.R. Only the active installed schema changes.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
source(file.path(args[1], "tests/testthat/helper-data.R"))
record <- function(x, n) {
  print(x)
  ref <- read.csv(file.path(args[1], "dev/bench/cut57/evidence/threads.csv"),
                  colClasses = c("character", "numeric", "numeric"))
  stopifnot(identical(x, ref))
}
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
