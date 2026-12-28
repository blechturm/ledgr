# Existing scoring-fault technique from test-walk-forward-fold-lifecycle.R:335-351.
library(ledgr)
source("tests/testthat/helper-data.R")
fault <- function(incomplete) {
 a <- c(100,100,110,97,103,91,104)
 b <- c(100,100,101,103,104,106,108)
 s <- availability_snapshot(list(A=rep(a,2),B=rep(b,2)),families=list(availability_terminal("B",13L,"delisted")))
 on.exit(ledgr_snapshot_close(s))
 ex <- ledgr_experiment(s,function(ctx,params) if (params$b) c(A=0,B=1) else c(A=1,B=0),
   opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
   corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
 f <- ledgr_folds_rolling("2020-01-01","2020-01-14T23:59:59Z","7 days","7 days")
 testthat::local_mocked_bindings(ledgr_compute_metrics=function(...) rlang::abort("metrics unavailable",class="metric_fault"),.package="ledgr")
 tryCatch({
  w <- ledgr_walk_forward(ex,data.frame(b=incomplete),f,ledgr_rule_argmax("sharpe_ratio"))
  print(w$status)
  invisible(lapply(w$test_runs,close))
 },error=function(e)cat(class(e)[1],conditionMessage(e),"\n"))
 con <- ledgr:::get_connection(s)
 id <- DBI::dbGetQuery(con,"SELECT session_id FROM walk_forward_sessions")$session_id
 if(length(id)){
   scores <- ledgr_walk_forward_scores(s,id)
   print(as.data.frame(scores)[scores$window=="test" & scores$metric_name=="sharpe_ratio",
    c("status","completion_status","complete_performance","metric_value","error_class")])
 }
}
fault(TRUE)
fault(FALSE)
