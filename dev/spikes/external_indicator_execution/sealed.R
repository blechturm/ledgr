# Paired custom calls and actual ledgr decisions, including refusals.
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"probe.R"))
source(file.path(here,"core.R"))
indicator <- function(f,mode) {
  if(pkg=="TTR") {
    series <- switch(f,
      MFI=function(bars,params) as.numeric(TTR::MFI(as.matrix(bars[c("high","low","close")]),bars$volume,n=14)),
      CMF=function(bars,params) as.numeric(TTR::CMF(as.matrix(bars[c("high","low","close")]),bars$volume,n=20)),
      CCI=function(bars,params) as.numeric(TTR::CCI(as.matrix(bars[c("high","low","close")]),n=20)),
      BBands=function(bars,params) as.numeric(TTR::BBands(bars$close,n=20)[,"pctB"]))
  } else {
    series <- switch(f,
      MFI=function(bars,params) talib::MFI(bars[c("high","low","close","volume")],timePeriod=14L)[["MFI"]],
      CMF=function(bars,params) talib::CMF(bars[c("high","low","close","volume")],timePeriod=20L)[["CMF"]],
      CCI=function(bars,params) talib::CCI(bars[c("high","low","close")],timePeriod=20L)[["CCI"]])
  }
  # The scalar path selects the last observation of the same upstream call.
  scalar <- series
  body(scalar) <- substitute(tail(EXPR,1L),list(EXPR=body(series)))
  fields <- switch(f,BBands="close",CCI=c("high","low","close"),c("high","low","close","volume"))
  ledgr_indicator("external",scalar,width[[f]],required_fields=fields,
    history_class=if(mode=="segment") "history_dependent" else "bounded",
    input_carry="excluded",params=list(version=as.character(packageVersion(pkg))),
    series_fn=if(mode=="segment") series else NULL)
}
decision <- function(ctx,params) {
  y <- ctx$flat()
  z <- ctx$external[["AAA"]]
  signalCondition(structure(list(z=z,ts=ctx$ts_utc),class=c("external_cell","condition")))
  if(ctx$ts_utc==params$when && isTRUE(switch(params$family,
    MFI=z<20 || z>80, CCI=z>0, CMF=z>0, BBands=z>1))) y[] <- 1
  y
}
pair <- function(d,tag,f,at=60L) {
  bars <- bars_of(d$close)
  bars[names(d)] <- d
  s <- ledgr_snapshot_from_df(bars,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  y <- DBI::dbGetQuery(ledgr:::ledgr_snapshot_connection(s)$con,
                        "SELECT open, high, low, close, volume FROM snapshot_bars ORDER BY ts_utc")
  rownames(d) <- NULL
  stopifnot(identical(as.matrix(y),as.matrix(d)))
  when <- format(bars$ts_utc[at],"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
  start <- if (tag=="gap") 42L else 1L
  col <- if (f=="BBands") "pctB" else f
  do.call(rbind,lapply(c("segment","window"),function(mode) {
    expected <- execute(pkg,f,y[start:nrow(y),],mode)[,col]
    raw <- expected[at-start+1L]
    seen <- new.env()
    seen$n <- 0L
    ex <- experiment(s,indicator(f,mode),decision)
    bt <- withCallingHandlers(tryCatch(ledgr_run(ex,params=list(family=f,when=when),run_id=mode),
                                       error=identity),external_cell=function(e) {
      seen$n <- seen$n+1L
      seen[[e$ts]] <- as.numeric(e$z)
    })
    refused <- inherits(bt,"error")
    if(refused && !inherits(bt,"ledgr_invalid_feature_output")) stop(bt)
    if(!refused) on.exit(close(bt))
    value <- seen[[when]]
    cell <- if (length(value)) sprintf("%.17g",value) else "unseen"
    if(!refused) {
      stopifnot(identical(unname(value),unname(raw)))
      if(tag=="gap") {
        times <- format(bars$ts_utc[41:nrow(y)],"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
        path <- vapply(times,function(k) seen[[k]],0)
        stopifnot(identical(unname(path),c(NA_real_,unname(expected))))
      }
    }
    data.frame(pkg,tag,f,mode,at,raw=sprintf("%.17g",raw),pulse=cell,callbacks=seen$n,
      status=if(refused) class(bt)[1] else "ran",
      first_after_gap=if(tag=="gap" && !refused) which(is.finite(path[-1]))[1L] else NA_integer_,
      fills=if(refused) NA_integer_ else nrow(ledgr_run_fills(bt)))
  }))
}
d <- fixture(17L,10000L)
quiet <- d[1:80,]
quiet[41:60,1:4] <- quiet$close[40]
quiet$volume[41:60] <- 0
gap <- d[1:80,];gap$volume[41] <- NA_real_
rows <- list(pair(cash(d,15),"flow15","MFI"),pair(cash(d,8),"flow8","MFI"),
             pair(quiet,"quiet","CMF"),pair(quiet,"quiet","CCI"),
             pair(gap,"gap","MFI"))
if (pkg=="TTR") for (seed in c(1L,2L)) {
  set.seed(seed)
  x <- c(round(runif(26,4.25,5.75)*20,4),rep(c(99,101),16),100,100,rep(100,20))
  rows[[length(rows)+1L]] <- pair(data.frame(open=x,high=x,low=x,close=x,volume=1000),
                                 paste0("tie",seed),"BBands",80L)
}
write.csv(do.call(rbind,rows),file.path(out,paste0(pkg,"-sealed.csv")),row.names=FALSE)
