# Usage: Rscript --vanilla pin_direct_4_workers.R <pin|integrated|prior> <library> <fresh-prep23/4-output> [comma-separated workloads]
# Review: use integrated and a fresh prep23/review-1/<name> with --traced or --plain as argument 4.
arg4 <- commandArgs(TRUE)
review4 <- length(arg4)==4L && arg4[4] %in% c("--traced","--plain")
observe4 <- !review4 || arg4[4]=="--traced"
arm4 <- arg4[1]; out4 <- arg4[3]
marker4 <- c(pin="7f65733f",integrated="5bec69a3e",prior="40343f75")[[arm4]]
all4 <- c("fe_bar_native","fe_declared","s5_workers_sizing","s5_workers_missing","witness_sweep_workers")
ids4 <- if(length(arg4)==4L && !review4) strsplit(arg4[4],",",fixed=TRUE)[[1]] else all4
if(review4) stopifnot(arm4=="integrated")
stopifnot(all(ids4 %in% all4),!dir.exists(out4),
  startsWith(out4,if(review4) "E:/ledgr-tmp/pin-port-all/prep23/review-1/" else "E:/ledgr-tmp/pin-port-all/prep23/4/"))
dir.create(out4,recursive=TRUE)
here4 <- normalizePath("dev/audit/ws3_ws9/parity",winslash="/")
paths4 <- function(w) if(startsWith(w,"fe_")) c("implicit_w2","reuse_w2") else "sweep"
lib4 <- normalizePath(arg4[2],winslash="/")
stopifnot(startsWith(readLines(file.path(lib4,if(arm4=="pin") "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1],marker4))
.libPaths(c(lib4,.libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(normalizePath(getNamespaceInfo("ledgr","path"),winslash="/")==paste0(lib4,"/ledgr"))
write4 <- function(d,file) {
  stopifnot(!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(d))))
  write.csv(d,file,row.names=FALSE,na="<missing>")
}
if (arm4=="pin") {
  # Only evidence retained by the original workers. Do not run substitutes.
  a0_run_keys <- list()
  for(e in parse(file.path(here4,"pin_capture_probe.R")))
    if(is.call(e) && identical(e[[1]],as.name("<-")) && is.symbol(e[[2]]) &&
       as.character(e[[2]]) %in% c("keys","table_digest")) eval(e)
  dg <- list()
  for(w in ids4) {
    recorded4 <- readRDS(file.path("../pin-outcomes-7f65733f/gate",paste0(w,".rds")))
    for(path4 in paths4(w)) {
      x <- recorded4[[path4]]
      for(tab in names(x)) dg[[length(dg)+1L]] <- data.frame(workload=w,path=path4,table=tab,
        rows=nrow(x[[tab]]),digest=table_digest(x[[tab]],tab))
      stopifnot(!any(vapply(x[startsWith(names(x),"memory_")],NROW,1L)>0L))
      folder <- file.path(out4,w,path4)
      dir.create(folder,recursive=TRUE)
      write4(x$sweep[c("candidate_id","candidate_row","diagnostics")],file.path(folder,"diagnostics.csv"))
      write4(x$sweep_trades,file.path(folder,"closed.csv"))
    }
  }
  write4(do.call(rbind,dg),file.path(out4,"recorded_digests.csv"))
  quit()
}
# Reuse the port through its setup only. Direct temporary stores into this run.
a <- c(lib4,".","../pin-outcomes-7f65733f",out4,paste(ids4,collapse=","))
src4 <- readLines(file.path(here4,"pin_port_all.R"))
src4 <- sub('tmpdir = "E:/ledgr-tmp/pin-port-all"','tmpdir = out4',src4,fixed=TRUE)
for(e4 in parse(text=src4)) {
  if(is.call(e4) && identical(e4[[1]],as.name("for")) && identical(e4[[2]],as.name("id"))) break
  if(is.call(e4) && identical(e4[[1]],as.name("<-")) && identical(e4[[2]],as.name("a"))) next
  eval(e4,globalenv())
}
# Select just the two recorded parallel routes from the four-route feature fixture.
b4 <- body(fe_public_routes)
b4[[length(b4)]] <- b4[[length(b4)]][c(1L,3L,5L)]
body(fe_public_routes) <- b4
start4 <- function() {
  if (state$attached) return(invisible(NULL))
  state$attached <- TRUE
  pending <- eval(substitute(mirai::everywhere({
    local({
      source(SCRIPT,local=TRUE)
      install_observer(DEST,MARKER)
    })
  },.min=2L),list(SCRIPT=file.path(here4,"pin_direct_4_observer.R"),DEST=state$dest,MARKER=marker4)))
  pids <- pending[]
  print(pids)
  stopifnot(length(pids)==2L,all(vapply(pids,is.numeric,TRUE)),!anyDuplicated(unlist(pids)))
  write4(data.frame(pid=unlist(pids),parent=Sys.getpid()),file.path(state$dest,"workers.csv"))
}
# Attach once when the first task reaches the public mirai submission boundary.
if(observe4) {
  trace("mirai",where=asNamespace("mirai"),print=FALSE,tracer=quote(getOption("ws.attach")()))
  options(ws.attach=start4)
}
sweep4 <- port_sweep
port_sweep <- function(experiment,grid,...) {
  stopifnot(identical(list(...)$workers,2L))
  state$path <- state$path+1L
  state$dest <- file.path(out4,w4,paths4(w4)[state$path])
  dir.create(state$dest,recursive=TRUE)
  state$attached <- FALSE
  ans <- sweep4(experiment,grid,...)
  stopifnot(identical(state$attached,observe4),all(ans$status %in% c("DONE","INCOMPLETE")),
    length(list.files(state$dest,pattern="rds$"))==(if(observe4) nrow(ans) else 0L))
  ans
}
for(w4 in ids4) {
  state$repair <- "none"; state$path <- 0L; state$issues <- list()
  if(!is.null(loop_entry_rng[[w4]])) loop_entry_rng[[w4]]()
  result4 <- recipes[[w4]]()
  stopifnot(identical(names(result4),paths4(w4)))
  for(path4 in names(result4)) {
    x4 <- result4[[path4]]
    dest4 <- file.path(out4,w4,path4)
    if(review4) for(tab4 in c("sweep","sweep_attrs","sweep_returns","sweep_trades")) {
      d4 <- x4[[tab4]]
      stopifnot(!any(unlist(d4)=="<missing>",na.rm=TRUE))
      write4(d4,file.path(dest4,paste0(tab4,".csv")))
      write4(data.frame(field=names(d4),type=attr(d4,"a0_types")),file.path(dest4,paste0(tab4,"-types.csv")))
    }
    write4(x4$sweep[c("candidate_id","candidate_row","diagnostics")],file.path(dest4,"diagnostics.csv"))
    write4(x4$sweep_trades,file.path(dest4,"closed.csv"))
    write4(data.frame(workload=w4,path=path4,repair=state$repair,status=x4$sweep$status,
      seed=x4$sweep$execution_seed),file.path(dest4,"status.csv"))
  }
  if(!is.null(loop_entry_rng[[w4]])) RNGkind("default","default","default")
}
setwd(entry_wd)
