# Additional economic cases for the same installed base and the switch.
library(ledgr)
out <- commandArgs(TRUE)[1]
stopifnot(dir.create(out))
repo <- normalizePath(file.path(dirname(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))),"../../.."))
source(file.path(repo,"tests/testthat/helper-data.R"))
day <- as.POSIXct("2020-01-01 16:00:00",tz="UTC")+86400*0:8
probe <- function(case) {
  carry <- case=="carry"
  refuse <- case=="refuse"
  n <- if(carry)9 else 4
  entitlement <- if(carry)day[5] else day[3]
  x <- data.frame(fact_id=c("a","z"),subtype="ordinary_cash_dividend",parent_instrument_id=if(refuse)c("AAA","BBB")else "AAA",
    entitlement_time=entitlement,effective_time=entitlement,
    knowledge_time=if(carry)day[8] else day[1],complete=TRUE,provenance_tier="snapshot_bound",
    gross_cash_per_parent_unit=c(.01,.12),gross_cash_validated=TRUE,source="fixture")
  if(case=="zero") {
    x$gross_cash_per_parent_unit <- c(-1,1)/Inf
    stopifnot(identical(1/x$gross_cash_per_parent_unit,c(-Inf,Inf)))
  }
  if(case=="missing") {
    x$gross_cash_per_parent_unit[1] <- NA_real_
    x$gross_cash_validated[1] <- FALSE
  }
  if(case%in%c("tie1","tie2")) {
    x$fact_id <- NULL
    x$gross_cash_per_parent_unit <- .01
    x$provenance <- list(list(version=if(case=="tie1")1L else 2L),list(version=3L))
  }
  f <- ledgr_facts_equity_corporate_actions(x)
  s <- availability_snapshot(list(AAA=rep(10,n),BBB=rep(10,n)),list(f))
  on.exit(ledgr_snapshot_close(s))
  fun <- if(case=="threshold")function(ctx,params)if(ctx$cash>1.13)ctx$flat()else ctx$hold() else
    function(ctx,params)ctx$hold()
  e <- ledgr_experiment(s,fun,opening=ledgr_opening(1,positions=c(AAA=1,BBB=1),cost_basis=c(AAA=10,BBB=10)),
     corporate_action_policy=if(refuse)ledgr_corporate_actions(cash_amount="refuse")else ledgr_corporate_actions(),
     cost_model=ledgr_cost_zero())
  bt <- ledgr_run(e,seed=8L)
  on.exit(close(bt),add=TRUE,after=FALSE)
  ledger <- ledgr_results(bt,"ledger")
  eq <- ledgr_results(bt,"equity")
  credits <- ledger[ledger$source%in%"corporate_action_cash",]
  comp <- ledgr_run_completion(bt)
  if(refuse)stopifnot(identical(comp$affected_instrument_ids,c("BBB","AAA")),
    comp$stop_reason=="corporate_action_cash_refused",nrow(credits)==0)
  if(carry) {
    folds <- ledgr_folds_rolling("2020-01-01","2020-01-10",train_window="3 days",test_window="3 days")
    wf <- ledgr_walk_forward(e,data.frame(row.names=1),folds,ledgr_rule_argmax("annualized_return"),seed=8L)
    on.exit(lapply(wf$test_runs,close),add=TRUE,after=FALSE)
    b <- wf$test_runs[[2]]
    posted <- ledgr_results(b,"ledger")
    stopifnot(nrow(b$config$opening$carried$pending)==2L,
      identical(posted$cash_delta[posted$source%in%"corporate_action_cash"],c(.12,.01)),
      identical(ledgr_results(b,"equity")$cash,eq$cash[7:9]))
  }
  if(!refuse) {
    sw <- ledgr_sweep(e,data.frame(label=1L),seed=8L,retain=ledgr_sweep_retention("completed"),stop_on_error=TRUE)
    replay <- ledgr_state_reconstruct(bt$run_id,ledgr:::get_connection(s))$equity_curve
    stopifnot(identical(attr(sw,"sweep_returns")$equity,eq$equity),identical(eq$cash,replay$cash))
  }
  if(case=="zero")stopifnot(identical(1/credits$cash_delta,c(Inf,-Inf)))
  if(case=="threshold")stopifnot(identical(credits$cash_delta,c(.12,.01)),tail(eq$positions_value,1)==0)
  nums <- function(x)paste(sprintf("%a",x),collapse=";")
  data.frame(case,rows=nrow(credits),facts=paste(credits$source_fact_id,collapse=";"),
    deltas=nums(credits$cash_delta),cash=nums(tail(eq$cash,1)),positions=tail(eq$positions_value,1),
    affected=paste(comp$affected_instrument_ids,collapse=";"),reason=comp$stop_reason)
}
result <- do.call(rbind,lapply(c("threshold","carry","refuse","zero","missing","tie1","tie2"),probe))
write.csv(result,file.path(out,"ties.csv"),row.names=FALSE)
