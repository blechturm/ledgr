# Same economic facts, change one provider note only. No replacement key algorithm.
library(ledgr)
out <- commandArgs(TRUE)[1]
days <- as.POSIXct("2020-01-01 16:00:00",tz="UTC")+86400*0:3
ids <- c("AAA","BBB")
bars <- data.frame(instrument_id=rep(ids,each=4),ts_utc=days,
  open=10,high=10,low=10,close=10,volume=100)
actions <- function(i) {
  input <- data.frame(subtype="ordinary_cash_dividend",parent_instrument_id=ids,
    entitlement_time=days[3],effective_time=days[3],knowledge_time=days[1],
    complete=TRUE,provenance_tier="snapshot_bound",gross_cash_per_parent_unit=c(.01,.12),
    gross_cash_validated=TRUE,source="fixture",provenance=I(list(list(version=i),list(version=1L))))
  ledgr_facts_equity_corporate_actions(input)
}
first <- function(f) f$rows$parent_instrument_id[order(f$rows$fact_id)][1]
a <- actions(1L)
for(i in 2:64) {
  b <- actions(i)
  if(first(a)!=first(b)) break
}
stopifnot(first(a)!=first(b))
run <- function(f,version,threshold=FALSE) {
  s <- ledgr_snapshot_from_df(bars,db_path=tempfile(fileext=".duckdb"),snapshot_id="same",
    facts=ledgr_facts(f),price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  strategy <- if(threshold) function(ctx,params) {
    if(ctx$cash > 1.13) ctx$flat() else ctx$hold()
  } else function(ctx,params) ctx$hold()
  exp <- ledgr_experiment(s,strategy,
    opening=ledgr_opening(1,positions=c(AAA=1,BBB=1),cost_basis=c(AAA=10,BBB=10)),
    cost_model=ledgr_cost_zero())
  bt <- ledgr_run(exp,seed=8L)
  on.exit(close(bt),add=TRUE,after=FALSE)
  ledger <- ledgr_results(bt,"ledger")
  credits <- ledger[ledger$source %in% "corporate_action_cash",]
  eq <- ledgr_results(bt,"equity")
  rebuilt <- ledgr_state_reconstruct(bt$run_id,ledgr:::get_connection(s))$equity_curve
  data.frame(version,threshold,first=first(f),posting=paste(credits$instrument_id,collapse="|"),
    cash_after_credits=sprintf("%.17g",eq$cash[3L]),final_positions=tail(eq$positions_value,1),
    final_cash=sprintf("%.17g",tail(eq$cash,1)),rebuild=identical(eq$cash,rebuilt$cash))
}
write.csv(rbind(run(a,1L),run(b,i),run(a,1L,TRUE),run(b,i,TRUE)),file.path(out,"order.csv"),row.names=FALSE)
