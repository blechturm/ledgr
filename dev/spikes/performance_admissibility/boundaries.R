# Empty, short, flat and variable prefixes. Independent controls for completed-only research.
library(ledgr)
source("tests/testthat/helper-data.R")
for (q in list(c(NA,NA,10,10), c(10,NA,10,10), c(10,11,NA,10), c(10,10,10,NA))) {
  s <- availability_snapshot(list(AAA=q,CLOCK=rep(1,4)),venue_id="V",knowledge_time=NULL)
  ex <- ledgr_experiment(s,function(ctx,params) ctx$hold(),
    opening=ledgr_opening(100,positions=c(AAA=2),cost_basis=c(AAA=8)),
    cost_model=ledgr_cost_zero(),valuation_policy=ledgr_valuation_stale(0,exhausted="refuse"))
  bt <- ledgr_run(ex)
  print(nrow(ledgr_results(bt,"equity")))
  print(attr(ledgr_compute_metrics(bt),"withheld"))
  sw <- ledgr_sweep(ex,data.frame(row.names=1))
  print(as.data.frame(sw)[c("status","final_equity","total_return","volatility","sharpe_ratio")])
  close(bt)
  ledgr_snapshot_close(s)
}
s <- availability_snapshot(list(A=c(rep(c(100,100,110,97,103,91,104),2),101,108,100),
  B=c(100,100,101,103,104,106,108,rep(NA_real_,10))),
  families=list(availability_terminal("B",6L,"delisted")))
ex <- ledgr_experiment(s,function(ctx,params)
  if(params$b==4) c(A=0,B=1) else c(A=params$b,B=0),
  opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
  corporate_action_policy=ledgr_corporate_actions(
    held_terminal_position=c(delisted="refuse",default="last_permissible")))
sw <- ledgr_sweep(ex,data.frame(b=1:4),retain=ledgr_sweep_retention("completed"),seed=8L)
done <- sw[1:3,]
print(sw$status)
for (key in c("sharpe_ratio","volatility")) {
  objective <- ledgr_business_objective(ledgr_objective_stable_region(min_neighbors=1L,
    metric=key,direction=if(key=="volatility") "minimize" else "maximize"))
  a <- ledgr_sweep_filter(sw,objective)
  print(a$metadata$excluded_candidate_ids)
  print(identical(a$tear_down$eligible,ledgr_sweep_filter(done,objective)$tear_down$eligible))
}
for (fun in list(function(x) ledgr_dsr(x,effective_trials=3),ledgr_min_track_record))
  print(identical(fun(sw)$summary,fun(done)$summary))
print(all.equal(ledgr_pbo(sw),ledgr_pbo(done)))
ledgr_snapshot_close(s)
