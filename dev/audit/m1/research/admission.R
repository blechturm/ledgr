# Disposable public comparisons. Run "baseline" or "candidate" with a private RDS path.
source("dev/audit/m1/common.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, args[1] %in% c("baseline","candidate"))
check <- function() {
  bars <- constant_bars(list(A=rep(c(100,100,110,97,103,91,104),2),
    B=c(100,100,101,103,104,rep(NA_real_,9))),"2020-01-01")
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  s <- ledgr_snapshot_from_df(bars[!is.na(bars$close),],data.frame(instrument_id=c("A","B")),
    db_path=tempfile(fileext=".duckdb"),snapshot_id="admission",
    facts=ledgr_facts(availability_sessions(14L),availability_terminal("B",6L,"delisted")),
    price_basis="split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx,params) {
    if(ctx$ts_utc >= "2020-01-06") return(ctx$hold())
    if(params$b) c(A=0,B=1) else c(A=1,B=0)
  }, opening=ledgr_opening(1000), cost_model=ledgr_cost_zero(),
  corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
  sw <- ledgr_sweep(ex,data.frame(b=c(FALSE,TRUE)),seed=8L,retain=ledgr_sweep_retention("completed"))
  stopifnot(identical(sw$status,c("DONE","INCOMPLETE")))
  ledgr_sweep_save(sw,s,"mixed")
  v <- ledgr_sweep_open(s,"mixed")
  rule <- ledgr_business_objective(ledgr_objective_max_drawdown(.1))
  good <- ledgr_candidate(v,1L)
  result <- list(key=ledgr_candidate_reproduction_key(good), panel=ledgr_sweep_returns_panel(v)$panel_hash,
    ids=v$candidate_id, seeds=v$execution_seed, scores=v$sharpe_ratio,
    ranked=ledgr_sweep_review(v,desc(sharpe_ratio))$ranked$candidate_id,
    eligible=ledgr_sweep_filter(v,rule)$tear_down$eligible, objective=rule$business_objective_hash)
  stopifnot(!any(vapply(result,is.null,logical(1))))
  if (args[1]=="baseline") saveRDS(result,args[2]) else stopifnot(identical(result,readRDS(args[2])))
  thin <- as.data.frame(v)[c("candidate_id","params","execution_seed","provenance","sharpe_ratio")]
  bad <- good
  bad$selection_view$complete_performance <- NULL
  bad$row$complete_performance <- NULL
  wrong <- v
  wrong$status[2] <- "DONE"
  outcome <- function(expr) tryCatch({force(expr); "accepted"},error=function(e) class(e)[1])
  checks <- c(thin=outcome(close(ledgr_promote(ex,ledgr_candidate(thin,2L),"thin"))),
    direct=outcome(close(ledgr_promote(ex,bad,"direct"))),
    review=outcome(ledgr_sweep_review(wrong,desc(sharpe_ratio))),
    filter=outcome(ledgr_sweep_filter(wrong,rule)),
    panel=outcome(ledgr_sweep_returns_panel(wrong,candidates=wrong$candidate_id[2])))
  print(checks)
  if (args[1]=="candidate") stopifnot(!any(checks=="accepted"), !nrow(ledgr_run_list(s)))
}
check()
