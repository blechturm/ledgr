# Input prices and cash amounts are independent of any event or root.
library(ledgr)
out <- commandArgs(TRUE)[1]
repo <- normalizePath(file.path(dirname(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))),"../../.."))
source(file.path(repo,"tests/testthat/helper-data.R"))
stopifnot(dir.create(out), !ledgr:::.ledgr_debug)
day <- as.POSIXct("2020-01-01 16:00:00",tz="UTC")+86400*0:3
probe <- function(case,session) {
  disposition <- case=="dispositions"
  same <- case=="same"
  late <- case=="late"
  parent <- if(same) c("AAA","AAA") else c("AAA","BBB")
  x <- data.frame(subtype=if(disposition)"cash_acquisition" else "ordinary_cash_dividend",
    parent_instrument_id=parent,entitlement_time=day[3],effective_time=day[3],
    knowledge_time=if(late)day[4] else day[1],complete=TRUE,provenance_tier="snapshot_bound",
    gross_cash_per_parent_unit=c(.01,.12),gross_cash_validated=TRUE,source="fixture",
    provenance=I(list(list(version=if(case=="reverse")2L else 1L),list(version=1L))))
  if(same||late||disposition)x$fact_id <- c("z","a")
  if(disposition) {
    x$gross_cash_per_parent_unit <- NA_real_
    x$gross_cash_validated <- FALSE
    x$recipient_identity_validated <- x$recipient_quantity_validated <- FALSE
  }
  f <- ledgr_facts_equity_corporate_actions(x)
  ids <- c("AAA","BBB")
  prices <- list(AAA=rep(10,4),BBB=rep(10,4))
  families <- list(f)
  if(disposition) {
    families <- list(availability_terminal(ids,3L),f)
    prices <- list(AAA=c(10,10,NA,NA),BBB=c(10,10,NA,NA),CLOCK=rep(1,4))
  }
  s <- availability_snapshot(prices,families,sessions=if(session)availability_sessions() else NULL)
  on.exit(ledgr_snapshot_close(s))
  fun <- if(same||late||disposition) function(ctx,params) ctx$hold() else
    function(ctx,params) if(ctx$cash>1.13) ctx$flat() else ctx$hold()
  e <- ledgr_experiment(s,fun,opening=ledgr_opening(1,positions=c(AAA=1,BBB=1),cost_basis=c(AAA=10,BBB=10)),
     corporate_action_policy=ledgr_corporate_actions(held_terminal_position="write_off"),cost_model=ledgr_cost_zero())
  bt <- ledgr_run(e,seed=8L)
  on.exit(close(bt),add=TRUE,after=FALSE)
  ledger <- ledgr_results(bt,"ledger")
  credits <- ledger[ledger$source %in% c("corporate_action_cash","corporate_action_disposition"),]
  eq <- ledgr_results(bt,"equity")
  replay <- ledgr_state_reconstruct(bt$run_id,ledgr:::get_connection(s))$equity_curve
  sw <- ledgr_sweep(e,data.frame(label=1L),seed=8L,retain=ledgr_sweep_retention("completed","closed"),stop_on_error=TRUE)
  stopifnot(nrow(credits)==2L,identical(eq$cash,replay$cash),identical(eq$equity,replay$equity),
    identical(tail(eq$equity,1),sw$final_equity))
  saveRDS(list(inputs=x,rows=f$rows,ledger=ledger,equity=eq,replay=replay,
    diagnostics=ledgr_results(bt,"diagnostics"),sweep=as.data.frame(sw)),
    file.path(out,paste0(case,session,".rds")))
  data.frame(case,session,first=credits$instrument_id[1],second=credits$instrument_id[2],
    fact1=credits$source_fact_id[1],fact2=credits$source_fact_id[2],
    posting=as.numeric(credits$ts_utc[1]),delta1=credits$cash_delta[1],delta2=credits$cash_delta[2],
    cash=sprintf("%.17g",eq$cash[if(late)4 else 3]),positions=tail(eq$positions_value,1),
    final=sprintf("%.17g",tail(eq$cash,1)),sweep=sprintf("%.17g",sw$final_equity))
}
x <- do.call(rbind,lapply(c("forward","reverse","same","late","dispositions"),function(k)
  do.call(rbind,lapply(if(k=="dispositions")TRUE else c(FALSE,TRUE),function(v) probe(k,v)))))
write.csv(x,file.path(out,"postings.csv"),row.names=FALSE)
