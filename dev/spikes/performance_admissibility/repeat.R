# Change only a local copy of the input view for repeated admission.
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(A=rep(c(100,100,110,97,103,91,104),2),B=c(100,100,101,103,104,rep(NA_real_,9))),
 families=list(availability_terminal("B",6L,"delisted")))
strategy <- function(ctx,params) {
 if(ctx$ts_utc >= "2020-01-06") return(ctx$hold())
 if(params$b) c(A=0,B=1) else c(A=1,B=0)
}
prepare <- function(policy) ledgr_experiment(s,strategy,opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
 corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted=policy,default="last_permissible")))
ex <- prepare("refuse")
alt <- prepare("last_permissible")
sw <- ledgr_sweep(ex,data.frame(b=c(FALSE,TRUE)),seed=8L,retain=ledgr_sweep_retention("completed"))

invisible(ledgr_sweep_save(sw,s,"mixed"))
v <- ledgr_sweep_open(s,"mixed")
pick <- ledgr_candidate(v,1L)
first <- ledgr_promote(ex,pick,"winner")
q <- ledgr_promotion_context(first)
print(q$candidate_summary[[2]][c("status","sharpe_ratio","volatility")])
close(first)
copy <- v
copy$sharpe_ratio[2] <- copy$volatility[2] <- NA_real_
other <- ledgr_candidate(copy,1L)
print(c(equal_key=identical(ledgr_candidate_reproduction_key(pick),
                          ledgr_candidate_reproduction_key(other)),
        equal_panel=identical(ledgr_sweep_returns_panel(v)$panel_hash,
                              ledgr_sweep_returns_panel(copy)$panel_hash)))
print(tryCatch({
  bt <- ledgr_promote(ex,other,"winner")
  close(bt)
  "accepted"
},error=function(e) class(e)[1]))
again <- ledgr_promote(ex,pick,"winner")
print(identical(ledgr_promotion_context(again),q))
close(again)
# What happens if a caller removes only completion material?
for (k in list(c("candidate_id","params","execution_seed","provenance","status"),
               c("candidate_id","params","execution_seed","provenance","status",
                 "completion_evidence_available","completion_status","complete_performance"))) {
  thin <- as.data.frame(v)[k]
  print(ledgr_candidate(thin,1L)$status)
}
ledgr_snapshot_close(s)
