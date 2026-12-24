# Phase clock then a separate sealed SMA workflow. One process per provider.
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"probe.R"))
source(file.path(here,"core.R"))
stopifnot(requireNamespace("microbenchmark",quietly=TRUE))
clock <- function() microbenchmark::get_nanotime()/1e6
n <- 252L
ticks <- function() {
  set.seed(87)
  x <- (10000+cumsum(sample(-2:2,n,replace=TRUE)))/100
  data.frame(open=x,high=x+.01,low=x-.01,close=x,volume=1000)
}
d <- ticks()
arms <- c("segment","window")
measure <- function(f,mode,i) {
  invisible(gc(reset=TRUE))
  t <- clock()
  a <- execute(pkg,f,d,mode)
  ms <- clock()-t
  peak <- sum(gc()[,"max used"]*c(56,8))
  data.frame(pkg,f,mode,i,ms,heap_bytes=peak,rows=nrow(a),cols=ncol(a))
}
phase <- runs <- list()
for(f in c("SMA","MFI","CMF","BBands","CCI")) {
  for(i in 0:4) for(mode in if (i%%2L) arms else rev(arms)) {
    a <- measure(f,mode,i)
    if(i>0) phase[[length(phase)+1L]] <- a
  }
  message(pkg," ",f," measured")
}
write.csv(do.call(rbind,phase),file.path(out,paste0(pkg,"-phase.csv")),row.names=FALSE)
# Read every SMA, target flat to equalize execution, materialize fills.
one <- function(s,mode,id) {
  ex <- experiment(s,make_sma(pkg,mode),function(ctx,params){
    z <- ctx$external_sma[["AAA"]]
    if(!is.na(z) && (!is.finite(z) || z<=0)) stop("unexpected value")
    ctx$flat()
  })
  bt <- ledgr_run(ex,run_id=id)
  on.exit(close(bt))
  nf <- nrow(ledgr_run_fills(bt))
  stopifnot(nf==0L)
  nf
}
cold <- function(mode,i) {
  invisible(gc(reset=TRUE))
  t <- clock()
  s <- ledgr_snapshot_from_df(bars_of(ticks()$close),price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  nf <- one(s,mode,paste0("cold",i))
  ms <- clock()-t
  data.frame(pkg,mode,kind="cold",i,ms,heap_bytes=sum(gc()[,"max used"]*c(56,8)),fills=nf)
}
warm <- function(s,mode,i) {
  invisible(gc(reset=TRUE))
  t <- clock()
  nf <- one(s,mode,paste0(mode,i))
  ms <- clock()-t
  data.frame(pkg,mode,kind="warm",i,ms,heap_bytes=sum(gc()[,"max used"]*c(56,8)),fills=nf)
}
workflow <- function() {
  s <- ledgr_snapshot_from_df(bars_of(d$close),price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  seen <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(s)$con,
                           "SELECT close FROM snapshot_bars ORDER BY ts_utc")$close
  stopifnot(identical(seen,ticks()$close))
  for(i in 0:4) for(mode in if(i%%2L) arms else rev(arms)) {
    a <- cold(mode,i)
    b <- warm(s,mode,i)
    if(i>0) runs[[length(runs)+1L]] <- rbind(a,b)
  }
  write.csv(do.call(rbind,runs),file.path(out,paste0(pkg,"-workflow.csv")),row.names=FALSE)
}
workflow()
