# Rscript --vanilla probe.R TTR|talib output_directory
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here, "../external_indicator_execution/probe.R"))
stopifnot(file.exists(arm), packageVersion("data.table") == "1.18.6.1")
data.table::setDTthreads(1L)
ticks <- function(n,seed=87L) {
  set.seed(seed)
  (10000+cumsum(sample(-2:2,n,replace=TRUE)))/100
}
exact <- function(x,n) data.table::frollmean(as.numeric(x),n,algo="exact")
fmt <- function(x) sprintf("%.17g",x)

# Both fn and series_fn, in contrast to Spike 2's two declarations.
dual <- function(method) {
  def <- make_sma(pkg,"segment")
  if(method=="provider") {
    fn <- def$fn
    series <- def$series_fn
  } else {
    fn <- function(bars,params) mean(bars$close)
    series <- function(bars,params) data.table::frollmean(bars$close,20L,algo="exact")
  }
  ledgr_indicator("external_sma",fn,20L,params=list(method=method),
                  series_fn=series,history_class="bounded",required_fields="close",tolerance=0)
}
paired <- function(x,at,tag) {
  bars <- bars_of(x)
  snap <- ledgr_snapshot_from_df(bars,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(snap))
  actual <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(snap)$con,
                            "SELECT close FROM snapshot_bars ORDER BY ts_utc")$close
  stopifnot(identical(actual,x))
  when <- format(bars$ts_utc[at],"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
  run <- function(method) {
    def <- dual(method)
    seen <- new.env()
    seen$v <- NA_real_
    bt <- withCallingHandlers(tryCatch(ledgr_run(experiment(snap,def),run_id=method,
      params=list(when=when)), error=identity),decision_cell=function(e) seen$v <- e$v)
    failed <- inherits(bt,"error")
    if(failed) message(conditionMessage(bt)) else on.exit(close(bt))
    data.frame(pkg,tag,method,at,close=fmt(x[at]),
      scalar=fmt(def$fn(bars[(at-19L):at,],def$params)),
      series=fmt(def$series_fn(bars,def$params)[at]),pulse=fmt(seen$v),
      status=if(failed) class(bt)[1] else "ran",
      fills=if(failed) NA_integer_ else nrow(ledgr_run_fills(bt)))
  }
  rbind(run("provider"),run("exact"))
}
if(sys.nframe()==0L) {
  rows <- rbind(paired(ticks(380L),377L,"ticks"),paired(rep(100.1,80),60L,"constant"))
  print(rows)
  write.csv(rows,file.path(out,paste0(pkg,"-probe.csv")),row.names=FALSE)
  if(pkg=="TTR") {
    x <- ticks(380L)
    a <- TTR::ATR(cbind(x+.01,x-.01,x),n=20,maType=exact)
    b <- TTR::MACD(x,12,26,9,maType=exact)
    print(c(atr=which(is.finite(a[,"atr"]))[1],macd=which(is.finite(b[,"macd"]))[1],
            signal=which(is.finite(b[,"signal"]))[1]))
    print(lapply(c("SMA","runMean","MFI","ATR","MACD"),function(f) names(formals(getExportedValue("TTR",f)))))
  }
}
