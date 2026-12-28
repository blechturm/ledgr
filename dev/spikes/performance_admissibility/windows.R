library(ledgr)
source("tests/testthat/helper-data.R")
demo <- function(test = FALSE) {
  n <- as.integer(test)
  a <- c(100,100,110,97,103,91,104)
  b <- c(100,100,101,103,104,106,108)
  start <- if (test) "2019-12-25" else "2020-01-01"
  s <- availability_snapshot(list(A=rep(a,2+n), B=c(rep(b,1+n),rep(NA_real_,7))),
    families=list(availability_terminal("B",6L,"delisted")), start=start)
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx,params)
    if (params$b) c(A=0,B=1) else c(A=1,B=0),
    opening=ledgr_opening(1000), cost_model=ledgr_cost_zero(),
    corporate_action_policy=ledgr_corporate_actions(
      held_terminal_position=c(delisted="refuse",default="last_permissible")))
  g <- data.frame(b=c(FALSE,TRUE))
  f <- ledgr_folds_rolling(start,"2020-01-14T23:59:59Z","7 days","7 days")
  w <- ledgr_walk_forward(ex,g,f,ledgr_rule_argmax("sharpe_ratio"))
  on.exit(invisible(lapply(w$test_runs,close)),add=TRUE,after=FALSE)
  print(subset(as.data.frame(w$scores),status=="INCOMPLETE",
    c(window,metric_name,metric_value)))
  scores <- ledgr_walk_forward_scores(s,w$session_id)
  grid <- ledgr_walk_forward_grid(s,w$session_id)
  score <- scores[scores$status=="INCOMPLETE" & scores$metric_name=="sharpe_ratio",]
  print(score[,c("window","execution_seed","requested_start_utc","requested_end_utc")])
  if(test) {
    id <- w$folds$test_run_id[1]
    bt <- ledgr_run_open(s,id)
    print(ledgr_run_info(s,id)$status)
    print(ledgr_results(bt,"equity")$equity)
    close(bt)
    print(tryCatch(ledgr_candidate(w,1L),error=function(e) class(e)[1]))
  } else {
    row <- merge(as.data.frame(score),as.data.frame(grid),
      by=c("session_id","params_hash","feature_params_hash"))
    stopifnot(nrow(row)==1L)
    print(row$params[[1]])
    bt <- ledgr_run(ex,row$params[[1]],row$feature_params[[1]],run_id="diagnose",
      seed=if(is.na(row$execution_seed)) NULL else row$execution_seed)
    print(ledgr_results(bt,"equity")$equity)
    print(ledgr_run_info(s,"diagnose")$requested_end_utc)
    print(ledgr_promotion_context(bt))
    close(bt)
  }
}
demo()
demo(TRUE)
