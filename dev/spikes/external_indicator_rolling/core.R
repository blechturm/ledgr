# Disposable R process only. Keep the provider's ATR and MACD implementations.
source(file.path(here,"../indicator_numerics/kernel.R"))
columns <- function(x,n) {
  x <- as.numeric(x)
  start <- which(is.finite(x))[1]
  if(is.na(start)) return(rep(NA_real_,length(x)))
  c(rep(NA_real_,start-1L),local_mean(x[start:length(x)],n))
}
adapter <- function(reduce) {
  force(reduce)
  function(bars,params,ttr_fn=NULL,x=NULL) {
    if(is.null(x)) x <- ledgr:::ledgr_ttr_build_input(bars,params$input)
    f <- params$ttr_fn
    a <- params$args
    if(f %in% c("SMA","runMean") && !isTRUE(a$cumulative)) return(reduce(x,a$n))
    stopifnot(f %in% c("ATR","MACD"), identical(a$maType,"SMA"))
    a$maType <- reduce
    do.call(getExportedValue("TTR",f),c(list(x),a))
  }
}
