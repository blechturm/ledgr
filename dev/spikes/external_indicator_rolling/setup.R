source(file.path(here,"../indicator_numerics/probe.R"))
source(file.path(here,"core.R"))
stopifnot(packageVersion("ledgr")=="0.3.0",packageVersion("TTR")=="0.24.4",
          packageVersion("data.table")=="1.18.6.1")
data.table::setDTthreads(1L)
exact <- function(x,n) data.table::frollmean(as.numeric(x),n,algo="exact")
reducers <- list(columns=columns,external=exact)
defs <- list(sma=ttr("SMA",n=20),runMean=ttr("runMean",n=20),
             atr=ttr("ATR","hlc","atr",n=20,maType="SMA"))
for(key in c("macd","signal","histogram"))
  defs[[key]] <- ttr("MACD",output=key,nFast=12,nSlow=26,nSig=9,maType="SMA")
ticks <- function(seed,n=7200L) {
  set.seed(seed)
  (10000+cumsum(sample(-2:2,n,replace=TRUE)))/100
}
