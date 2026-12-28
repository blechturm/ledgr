# Historical public witness. No external store arguments. Run from repository root.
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
  print(w$folds[, c("status", "selection_source")])
  if (test) {
    print(ledgr_results(w$test_runs[[1]], "equity"))
    return(invisible(NULL))
  }
  bt <- ledgr_run(ex,list(b=TRUE))
  v <- ledgr_results(bt,"equity")$equity
  r <- tail(v,-1)/head(v,-1)-1
  print(c(annual=(tail(v,1)/v[1])^(252/length(r))-1,
          volatility=sd(r)*sqrt(252), sharpe=mean(r)/sd(r)*sqrt(252)))
  print(ledgr_compute_metrics(bt))
  close(bt)
  sw <- ledgr_sweep(ex,g,retain=ledgr_sweep_retention("completed"),seed=8L)
  print(ledgr_sweep_review(sw,desc(sharpe_ratio))$top$candidate_row)
  d <- sw[c("candidate_id","params","execution_seed","provenance","sharpe_ratio")]
  i <- which.max(d$sharpe_ratio)
  print(tryCatch(ledgr_candidate(sw,i),error=function(e) class(e)[1]))
  print(as.data.frame(sw)[c("status","complete_performance","annualized_return","volatility","sharpe_ratio")])
  print(colSums(!is.na(ledgr_sweep_returns_wide(sw)[-1])))
  print(ledgr_sweep_returns_panel(sw)$candidate_ids)
  print(tryCatch(ledgr_sweep_returns_wide(sw,sw$candidate_id[i]),error=function(e) class(e)[1]))
  p <- ledgr_promote(ex,ledgr_candidate(d,i),"probe")
  print(ledgr_run_info(s,"probe")$status)
  print(ledgr_promotion_context(p)$selected_candidate[c("status","sharpe_ratio")])
  close(p)
}
demo()
demo(TRUE)
