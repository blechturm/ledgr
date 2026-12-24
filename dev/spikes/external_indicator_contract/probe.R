# Rscript --vanilla probe.R <scratch>. Stage 4, read existing rules and fixtures.
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
source(file.path(here,"../indicator_compatibility/probe.R"))
library(ledgr)
out <- commandArgs(TRUE)[1]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
stopifnot(packageVersion("ledgr")=="0.3.0",packageVersion("TTR")=="0.24.4",
          startsWith(readLines(file.path(dirname(find.package("ledgr")),"ledgr_arm_commit.txt"),n=1),"24299fa7"))
# Use the shipped case descriptions without evaluating any tests.
src <- parse(file.path(here,"../../../tests/testthat/test-context-ttr-adapter.R"))
eval(src[[which(vapply(src,function(expr) is.call(expr) &&
  identical(expr[[1]],quote(`<-`)) && identical(expr[[2]],quote(ttr_cases)),logical(1)))]])
bars <- function(seed) {
  d <- fixture(seed,900L)
  data.frame(ts_utc=as.POSIXct("2020-01-01",tz="UTC")+86400*(0:899),instrument_id="AAA",d)
}
# Vary the prefix, keep the same complete suffix, then try omitting that prefix.
screen <- function(case) {
  def <- do.call(ledgr_ind_ttr,c(list(ttr_fn=case$fn,input=case$input,output=case$output),case$args))
  if(def$history_class!="bounded") return(NULL)
  d <- bars(17)
  other <- d
  other[1:41,3:7] <- bars(234)[1:41,3:7]
  ix <- (41+def$requires_bars):nrow(d)
  calc <- function(x) as.numeric(def$series_fn(x,def$params))
  a <- calc(d)[ix]
  b <- calc(other)[ix]
  c0 <- calc(d[-(1:41),])[ix-41L]
  stopifnot(identical(d[-(1:41),],other[-(1:41),]),all(is.finite(c(a,b,c0))))
  k <- which(a!=b | a!=c0)[1]
  data.frame(id=def$id,source=def$history_source,width=def$requires_bars,compared=length(ix),
             changed=sum(a!=b),deleted=sum(a!=c0),first=ix[k],original=sprintf("%.17g",a[k]),
             altered=sprintf("%.17g",b[k]),shorter=sprintf("%.17g",c0[k]))
}
# Observe what actually reaches a strategy. Do not trade on a suspect signal.
inspect <- function(ctx,params) {
  value <- ctx[[params$id]][["AAA"]]
  signalCondition(structure(list(value=value),class=c("feature_seen","condition")))
  ctx$flat()
}
sealed <- function(d) {
  snap <- ledgr_snapshot_from_df(d,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(snap))
  one <- function(fn,explicit) {
    seen <- new.env()
    seen$n <- 0L
    seen$values <- rep(NA_real_,nrow(d))
    stage <- "constructor"
    result <- tryCatch({
      opts <- if(explicit) switch(fn,DPO=list(n=10),WMA=list(n=10),SAR=list(accel=c(.02,.2)),
                                  ZigZag=list(change=10)) else list()
      close_input <- fn %in% c("DPO","WMA")
      def <- do.call(ledgr_ind_ttr,c(list(ttr_fn=fn,input=if(close_input) "close" else "hl",
                       id="example",requires_bars=if(close_input) 10L else 1L),opts))
      stage <- "experiment"
      ex <- ledgr_experiment(snap,inspect,features=list(def),opening=ledgr_opening(10000),
             cost_model=ledgr_cost_zero(),history_policy=ledgr_history_policy(price_carry=NULL,output_carry=NULL))
      stage <- "run"
      bt <- withCallingHandlers(ledgr_run(ex,params=list(id=def$id),run_id=paste0(fn,explicit)),
        feature_seen=function(e) {
          seen$n <- seen$n+1L
          seen$values[seen$n] <- e$value
        })
      on.exit(close(bt))
      "ran"
    },error=function(e) {message(fn," ",conditionMessage(e));class(e)[1]})
    list(fn=fn,explicit=explicit,stage=stage,status=result,calls=seen$n,values=seen$values)
  }
  Map(one,c(rep(c("DPO","SAR","ZigZag"),2),"WMA"),c(rep(c(FALSE,TRUE),each=3),TRUE))
}
# F7. Reuse the already exercised Spike 3 substitution in this process only.
identity_probe <- function() {
  source(file.path(here,"../external_indicator_rolling/core.R"))
  on.exit(assignInNamespace("ledgr_ttr_raw_call",backend,ns="ledgr"))
  d <- bars(17)[1:80,]
  d[,3:6] <- 100.1
  snap <- ledgr_snapshot_from_df(d,price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(snap),add=TRUE)
  strategy <- function(ctx,params) {
    ans <- ctx$flat()
    if(ctx$ts_utc=="2020-02-29T00:00:00Z") {
      v <- ctx$ttr_sma_20[["AAA"]]
      signalCondition(structure(list(value=v),class=c("feature_seen","condition")))
      if(isTRUE(ctx$close[["AAA"]]>v)) ans[] <- 1
    }
    ans
  }
  one <- function(id) {
    def <- ledgr_ind_ttr("SMA","close",n=20)
    ex <- ledgr_experiment(snap,strategy,features=list(def),opening=ledgr_opening(10000),
             cost_model=ledgr_cost_zero(),history_policy=ledgr_history_policy(price_carry=NULL,output_carry=NULL))
    seen <- new.env()
    seen$value <- NA_real_
    bt <- withCallingHandlers(ledgr_run(ex,run_id=id),feature_seen=function(e) seen$value <- e$value)
    on.exit(close(bt))
    rec <- DBI::dbGetQuery(ledgr:::get_connection(snap),
      "SELECT config_hash, engine_version FROM runs WHERE run_id = ?",params=list(id))
    list(config=rec$config_hash,version=rec$engine_version,engine=ledgr:::ledgr_feature_engine_version(),
         fingerprint=ledgr:::ledgr_indicator_fingerprint(def),value=seen$value,fills=nrow(ledgr_run_fills(bt)))
  }
  a <- one("original")
  assignInNamespace("ledgr_ttr_raw_call",adapter(columns),ns="ledgr")
  b <- one("original")
  c0 <- one("fresh")
  do.call(rbind,Map(function(z,call) data.frame(call,engine_same=identical(a$engine,z$engine),
    version_same=identical(a$version,z$version),fingerprint_same=identical(a$fingerprint,z$fingerprint),
    config_same=identical(a$config,z$config),pulse=sprintf("%.17g",z$value),fills=z$fills),
    list(a,b,c0),c("original","same_id","fresh_id")))
}
if(sys.nframe()==0L) {
  rows <- do.call(rbind,lapply(ttr_cases(),screen))
  print(rows[,1:7])
  write.csv(rows,file.path(out,"bounded.csv"),row.names=FALSE)
  d <- bars(17)
  a <- sealed(d[1:313,])
  b <- sealed(d)
  compare <- function(x,y) {
    u <- x$values
    v <- y$values[seq_along(u)]
    idx <- if(x$status=="ran" && y$status=="ran")
      which(is.na(u)!=is.na(v) | (!is.na(u)&!is.na(v)&u!=v)) else NA_integer_
    i <- idx[1]
    data.frame(fn=x$fn,explicit=x$explicit,short_stage=x$stage,short_status=x$status,short_calls=x$calls,
      long_stage=y$stage,long_status=y$status,long_calls=y$calls,
      pulse_changes=if(anyNA(idx)) NA_integer_ else length(idx),first=i,
      short_value=sprintf("%.17g",u[i]),long_value=sprintf("%.17g",v[i]))
  }
  pairs <- do.call(rbind,Map(compare,a,b))
  print(pairs)
  write.csv(pairs,file.path(out,"sealed.csv"),row.names=FALSE)
  ids <- identity_probe()
  print(ids)
  write.csv(ids,file.path(out,"identity.csv"),row.names=FALSE)
}
