# Rscript --vanilla probe.R TTR|talib output_directory
args <- commandArgs(TRUE)
pkg <- args[1]
out <- args[2]
dir.create(out,showWarnings=FALSE,recursive=TRUE)
library(ledgr)
stopifnot(pkg %in% c("TTR","talib"), packageVersion(pkg)==
  package_version(if(pkg=="TTR") "0.24.4" else "0.9-6"), packageVersion("ledgr")=="0.3.0")
arm <- file.path(dirname(find.package("ledgr")),"ledgr_arm_commit.txt")
if(file.exists(arm)) stopifnot(startsWith(readLines(arm,n=1L),"24299fa7"))
# Try the public SMA batch shape, then verify each independent vector.
m <- cbind(close=as.double(1:20),second=as.double(201:220))
sma <- if(pkg=="TTR") function(x) TTR::SMA(x,n=20L) else
  function(x) talib::SMA(x,timePeriod=20L)
attempt <- function(x) tryCatch(paste(as.numeric(as.matrix(tail(sma(x),1))),collapse="/"),
                                 error=conditionMessage)
# Exercise the shipped indicator API with an external calculator in both arms.
make_sma <- function(pkg,mode) {
  scalar <- if(pkg=="TTR") function(bars,params) tail(TTR::SMA(bars$close,n=20L),1) else
    function(bars,params) tail(talib::SMA(bars$close,timePeriod=20L),1)
  series <- if(pkg=="TTR") function(bars,params) as.numeric(TTR::SMA(bars$close,n=20L)) else
    function(bars,params) as.numeric(talib::SMA(bars$close,timePeriod=20L))
  ledgr_indicator("external_sma",scalar,20L,params=list(version=as.character(packageVersion(pkg))),
    series_fn=if(mode=="segment") series else NULL,required_fields="close",
    history_class=if(mode=="segment") "history_dependent" else "bounded")
}
trade <- function(ctx,params) {
  y <- ctx$flat()
  if(ctx$ts_utc==params$when){
    v <- ctx$external_sma[["AAA"]]
    signalCondition(structure(list(v=v),class=c("decision_cell","condition")))
    if(isTRUE(ctx$close[["AAA"]]>v)) y[] <- 1
  }
  y
}
bars_of <- function(x) data.frame(ts_utc=as.POSIXct("2020-01-01",tz="UTC")+86400*(seq_along(x)-1),
  instrument_id="AAA",open=x,high=x,low=x,close=x,volume=1000)
experiment <- function(s,feature,strategy=trade) ledgr_experiment(s,strategy,features=list(feature),
  opening=ledgr_opening(10000),cost_model=ledgr_cost_zero(),
  history_policy=ledgr_history_policy(price_carry=NULL,output_carry=NULL))
observe <- function(tag,x,at=60L) {
  s <- ledgr_snapshot_from_df(bars_of(x),price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  y <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(s)$con,
                        "SELECT close FROM snapshot_bars ORDER BY ts_utc")$close
  stopifnot(identical(x,y))
  do.call(rbind,lapply(c("segment","window"),function(mode){
    seen <- new.env()
    when <- format(bars_of(y)$ts_utc[at],"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
    bt <- withCallingHandlers(ledgr_run(experiment(s,make_sma(pkg,mode)),run_id=mode,params=list(when=when)),
                              decision_cell=function(e) seen$v <- e$v)
    on.exit(close(bt))
    stopifnot(is.numeric(seen$v),length(seen$v)==1L)
    fmt <- function(v) sprintf("%.17g",v)
    recent <- y[(at-19L):at]
    data.frame(pkg,tag,mode,at,close=fmt(y[at]),scalar=fmt(mean(recent)),
      segment=fmt(sma(y)[at]),isolated=fmt(sma(recent)[20]),pulse=fmt(seen$v),
      fills=nrow(ledgr_run_fills(bt)))
  }))
}
if(sys.nframe()==0L) {
  batch <- data.frame(pkg,matrix=attempt(m),first=attempt(m[,1]),second=attempt(m[,2]))
  write.csv(batch,file.path(out,paste0(pkg,"-batch.csv")),row.names=FALSE)
  set.seed(2)
  tie <- c(round(runif(26,4.25,5.75)*20,4),rep(c(99,101),16),100,100,rep(100,20))
  # Follow up the window strategy's first false buy on the long tick path.
  set.seed(87)
  x <- (10000+cumsum(sample(-2:2,7200L,replace=TRUE)))/100
  rows <- rbind(observe("tie",tie),observe("decimal",rep(100.1,80)),
                observe("ticks",x[1:380],377L))
  write.csv(rows,file.path(out,paste0(pkg,"-probe.csv")),row.names=FALSE)
}
