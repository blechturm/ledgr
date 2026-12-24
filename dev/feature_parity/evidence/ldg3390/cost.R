library(ledgr)
stopifnot(packageVersion("TTR")=="0.24.4", normalizePath(find.package("ledgr"))==normalizePath(file.path(Sys.getenv("R_LIBS"),"ledgr")), identical(ledgr:::.ledgr_debug,FALSE))
args <- commandArgs(TRUE)
clock <- args[1]; shape <- args[2]
exprs <- parse(file.path(Sys.getenv("ROOT"), "tests/testthat/test-context-ttr-adapter.R"))
eval(exprs[[which(vapply(exprs,function(x) is.call(x) && identical(x[[1]],quote(`<-`)) && identical(x[[2]],quote(ttr_bars)),logical(1)))]])
a <- ttr_bars(480L)
days <- as.Date(a$ts_utc,tz="UTC")
a$ts_utc <- as.POSIXct(paste(days,"21:00:00"),tz="UTC")
if(shape=="flat") a$high <- a$open <- a$low <- a$close <- rep(100.1,nrow(a))
b <- a
b$instrument_id <- "BBB"
if(shape=="gaps") b <- b[-c(81:84,161:164,241:244,321:324,401:404),]
facts <- NULL
if(clock=="sessions") {
  sessions <- data.frame(session_date=days,status="open",session_open="14:30:00",session_close="21:00:00")
  facts <- ledgr_facts(ledgr_facts_sessions(sessions,venue_id="V",knowledge="assume_effective"))
}
s <- ledgr_snapshot_from_df(rbind(a,b),facts=facts,price_basis="split_adjusted")
defs <- list(ledgr_ind_ema(20L),ledgr_ind_ttr_outputs("MACD","close",nFast=12L,nSlow=26L,nSig=9L,maType="SMA"),
             ledgr_ind_ttr_outputs("ATR","hlc",n=20L,maType="SMA"))
if(shape!="flat") defs <- c(defs,list(ledgr_ind_ttr_outputs("BBands","close",n=20L)))
ex <- ledgr_experiment(s,function(ctx,params) ctx$hold(),features=defs,
       opening=ledgr_opening(10000),cost_model=ledgr_cost_zero(),valuation_policy=if(clock=='sessions') ledgr_valuation_stale(5) else NULL,
       history_policy=ledgr_history_policy(price_carry=NULL,output_carry=NULL))
grid <- ledgr_grid_named(a=list(strategy=list(q=1)),b=list(strategy=list(q=2)))
for (phase in c("prepare","run")) for (i in 0:3) {
  invisible(gc(reset=TRUE))
  t <- proc.time()[["elapsed"]]
  z <- if(phase=="prepare") ledgr_precompute_features(ex,grid) else ledgr_run(ex,params=list(q=1),run_id=paste0("r",i))
  t <- proc.time()[["elapsed"]]-t
  mem <- sum(gc()[,"max used"]*c(56,8))
  if(phase=="run") {
    n <- nrow(ledgr_results(z,"equity"))
    stopifnot(n==480L)
    close(z)
  }
  cat(clock,shape,phase,i,t,format(mem,scientific=FALSE),"\n")
  rm(z)
}
ledgr_snapshot_close(s)
