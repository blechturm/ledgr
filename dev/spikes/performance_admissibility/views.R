# Evidence loss through ordinary R and a separate contradiction control.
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

report <- function(x) tryCatch(force(x),error=function(e) class(e)[1])
labels <- data.frame(candidate_id=sw$candidate_id,status=c("tracked","flagged"))
joined <- merge(as.data.frame(sw),labels,by="candidate_id",sort=FALSE)
print(grep("status",names(joined),value=TRUE))
print(report(ledgr_candidate(joined,which.max(joined$sharpe_ratio))$status))
print(report(ledgr_sweep_review(joined,desc(sharpe_ratio))$ranked$status))
print(report(ledgr_sweep(ex,data.frame(b=c(TRUE,TRUE)))$status))
print(ledgr_run_list(s)$run_id)
# Artificial contradiction, no forged seed, parameter or identity inputs.
wrong <- sw
wrong$status[2] <- "DONE"
print(report(ledgr_sweep_review(wrong,desc(sharpe_ratio))$ranked$candidate_row))
print(report(ledgr_sweep_returns_panel(wrong,candidates=wrong$candidate_id[2])$candidate_ids))
print(report(tibble::as_tibble(ledgr_sweep_filter(wrong,
  ledgr_business_objective(ledgr_objective_max_drawdown(.1))))$candidate_id))
print(report(ledgr_sweep_save(wrong,s,"wrong")))
print(report(ledgr_candidate(wrong,2L)$status))
ledgr_snapshot_close(s)
