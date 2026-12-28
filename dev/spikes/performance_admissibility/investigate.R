# Diagnostic reruns, deliberately inconsistent inputs and error paths on synthetic stores.
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(A=rep(100,14),B=c(100,100,101,103,104,rep(NA_real_,9))),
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
replay <- function(x,view,i,id) ledgr_run(x,params=view$params[[i]],feature_params=view$feature_params[[i]],
 seed=if(is.na(view$execution_seed[i])) NULL else view$execution_seed[i],run_id=id)
for(pair in c("same","alternative")){
 bt <- replay(if(pair=="same") ex else alt,sw,2L,pair)
 print(ledgr_run_info(s,pair)[c("status","stop_reason")])
 print(ledgr_results(bt,"equity") |> tail(2))
 print(ledgr_run_completion(bt))
 print(ledgr_results(bt,"fills")[,1:7])
 print(ledgr_promotion_context(bt))
 close(bt)
}
observe <- function(expr) tryCatch(force(expr),error=function(e){cat(class(e)[1],conditionMessage(e),"\n");NULL})
# Control and projected evidence.
print(ledgr_candidate(as.data.frame(sw)[2:1,],2L)$status)
for (value in list(NA_character_, "", "unknown")) {
  v <- as.data.frame(sw)
  v$status[2] <- value
  print(observe(ledgr_candidate(v,2L))$status)
}
v <- as.data.frame(sw)
v$complete_performance[1] <- FALSE
print(observe(ledgr_candidate(v,1L))$status)
v$complete_performance <- NULL
print(observe(ledgr_candidate(v,1L))$status)
bad <- ledgr_candidate(sw,1L); bad$selection_view$status[1] <- "INCOMPLETE"
observe(ledgr_promote(ex,bad,"disagree"))
for (field in c("status","complete_performance","completion_status")){
 v <- as.data.frame(sw)
 v[[field]][2] <- switch(field,status="DONE",complete_performance=TRUE,completion_status="DONE")
 picked <- observe(ledgr_candidate(v,2))
 if(!is.null(picked)) print(picked$status)
}
narrow <- sw[c("candidate_id","params","execution_seed","provenance","sharpe_ratio")]
pick <- ledgr_candidate(narrow,2)
print(ledgr_candidate_reproduction_key(pick)$candidate$status)
for (i in 1:2){
 pp <- observe(ledgr_promote(alt,pick,"changed"))
 if(!is.null(pp)){
   q <- ledgr_promotion_context(pp)
   print(q$identity_check$mismatched);print(q$selected_candidate[c("status","sharpe_ratio")])
   print(ledgr_run_info(s,"changed")$status);close(pp)
 }
}
print(ledgr_run_list(s)$run_id)
fail <- ledgr_experiment(s,function(ctx,params){
 if(params$b && ctx$ts_utc >= "2020-01-03" && ctx$pulse_seed %% 2L == 0L)
    stop(paste0("failed at pulse seed ",ctx$pulse_seed))
 c(A=1,B=0)
}, opening=ledgr_opening(1000),cost_model=ledgr_cost_zero())
f <- ledgr_sweep(fail,data.frame(b=c(FALSE,TRUE)),seed=8L)
print(as.data.frame(f)[c("status","execution_seed","error_class","error_msg","completion_evidence_available")])
dd <- ledgr_candidate(f,2,allow_failed=TRUE)
observe(ledgr_promote(fail,dd,"forbidden"))
observe(replay(fail,f,2,"debugrun"))
print(ledgr_run_info(s,"debugrun")[c("status","error_msg","complete_performance","final_equity")])
print(ledgr_run_list(s)$run_id)
ledgr_snapshot_close(s)
