# Additional controls for the historical witness. Small synthetic stores only.
library(ledgr)
source("tests/testthat/helper-data.R")
observe <- function(x) tryCatch(x,error=function(e) class(e)[1])
check <- function(complete=FALSE) {
  path <- tempfile(fileext=".duckdb")
  a <- c(100,100,110,97,103,91,104)
  b <- c(100,100,101,103,104,106,108)
  s <- availability_snapshot(list(A=rep(a,2), B=if(complete) rep(b,2) else c(b,rep(NA_real_,7))),
    families=if(complete) list() else list(availability_terminal("B",6L,"delisted")), db_path=path)
  ex <- ledgr_experiment(s,function(ctx,params)
    if(params$b) c(A=0,B=1) else c(A=1,B=0),
    opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
    corporate_action_policy=ledgr_corporate_actions(
      held_terminal_position=c(delisted="refuse",default="last_permissible")))
  g <- data.frame(b=c(FALSE,TRUE))
  f <- ledgr_folds_rolling("2020-01-01","2020-01-14T23:59:59Z","7 days","7 days")
  sweep <- function(k) ledgr_sweep(ex,g,retain=ledgr_sweep_retention("completed"),seed=8L,workers=k)
  sw <- sweep(1L)
  print(ledgr_sweep_review(sw,volatility)$top$candidate_row)
  print(ledgr_sweep_review(sw,desc(sharpe_ratio))$top$candidate_row)
  print(tibble::as_tibble(ledgr_sweep_filter(sw,ledgr_business_objective(
    ledgr_objective_max_drawdown(.1))))[,c("candidate_id","eligible")])
  walk <- function(rule,k=1L) {
    w <- ledgr_walk_forward(ex,g,f,rule,workers=k,seed=8L)
    print(ledgr_candidate(w,1L)$params)
    invisible(lapply(w$test_runs,close))
    w
  }
  w <- walk(ledgr_rule_argmax("sharpe_ratio"))
  invisible(walk(ledgr_rule_argmin("volatility")))
  if(complete) {
    bt <- ledgr_promote(ex,ledgr_candidate(sw,2L),"control")
    print(ledgr_run_info(s,"control")$status)
    close(bt)
    ledgr_snapshot_close(s)
    return(invisible(NULL))
  }
  for(fun in list(ledgr_dsr,ledgr_min_track_record,ledgr_pbo,ledgr_k_ratio,ledgr_effective_trials))
    print(observe(fun(sw,candidates=sw$candidate_id[2])))
  none <- ledgr_walk_forward(ex,g[2,,drop=FALSE],f,ledgr_rule_argmax("sharpe_ratio"))
  print(none$folds$selection_source)
  print(observe(ledgr_walk_forward(ex,g[2,,drop=FALSE],f,
    ledgr_rule_argmax("sharpe_ratio"),no_selection="fail")))
  cols <- c("candidate_id","candidate_row","status","completion_status","complete_performance",
    "achieved_end_utc","stop_reason","annualized_return","volatility","sharpe_ratio","execution_seed")
  same <- function(other) identical(lapply(sw[cols],identity),lapply(other[cols],identity))
  if ("--parallel" %in% commandArgs(TRUE)) {
    print(same(sweep(2L)))
    w2 <- walk(ledgr_rule_argmax("sharpe_ratio"),2L)
    print(c(identical(w2$selected,w$selected),identical(w2$scores,w$scores)))
  }
  invisible(ledgr_sweep_save(sw,s,"saved"))
  read_again <- function(x) {
    v <- ledgr_sweep_open(x,"saved")
    print(c(same(v), identical(w$scores,ledgr_walk_forward_scores(x,w$session_id)),
            identical(w$scores,ledgr_walk_forward_open(x,w$session_id)$scores)))
    v
  }
  saved <- read_again(s)
  d <- as.data.frame(saved)[c("candidate_id","params","execution_seed","provenance","sharpe_ratio")]
  p <- ledgr_promote(ex,ledgr_candidate(d,which.max(d$sharpe_ratio)),"saved_probe")
  close(p)
  print(ledgr_run_promotion_context(ex,"saved_probe")$selected_candidate[c("status","sharpe_ratio")])
  ledgr_snapshot_close(s)
  copy <- tempfile(fileext=".duckdb")
  stopifnot(file.copy(path,copy))
  sc <- ledgr_snapshot_open(copy,verify=TRUE)
  invisible(read_again(sc))
  bt <- ledgr_run_open(sc,"saved_probe")
  print(attr(ledgr_compute_metrics(bt),"withheld_reason"))
  close(bt)
  ledgr_snapshot_close(sc)
}
check()
check(TRUE)

# Previous selection with an attractive but ineligible current training score.
s=availability_snapshot(list(A=rep(100,28),B=c(rep(c(100,100,101,103,104,106,108),3),rep(NA_real_,7))),
 families=list(availability_terminal("B",20L,"delisted")))
ex=ledgr_experiment(s,function(ctx,params){
 if(ctx$ts_utc<"2020-01-20")c(A=0,B=1) else ctx$hold()
},opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
ff=ledgr_folds_rolling("2020-01-01","2020-01-28T23:59:59Z","7 days","7 days",step="14 days")
w=ledgr_walk_forward(ex,data.frame(b=TRUE),ff,ledgr_rule_argmax("sharpe_ratio"),opening_state_policy="flat_test_state")
print(w$selected[,c("fold_seq","sharpe_ratio","selection_source")])
print(as.data.frame(w$scores)[w$scores$metric_name=="sharpe_ratio",c("window","status","metric_value")])
print(ledgr_candidate(w,2L)$provenance$walk_forward)
print(identical(ledgr_walk_forward_open(s,w$session_id)$scores,w$scores))

invisible(lapply(w$test_runs,close))
ledgr_snapshot_close(s)
