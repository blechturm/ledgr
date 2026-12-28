# An early round trip followed by a purchase held at delisting.
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(A=rep(100,8),B=c(100,100,101,103,104,rep(NA_real_,3))),
  families=list(availability_terminal("B",6L,"delisted")))
ex <- ledgr_experiment(s,function(ctx,params){
  if(!params$b || ctx$ts_utc >= "2020-01-06") return(ctx$hold())
  if(ctx$ts_utc >= "2020-01-02" && ctx$ts_utc < "2020-01-03") c(A=0,B=0) else c(A=0,B=1)
},opening=ledgr_opening(1000),cost_model=ledgr_cost_zero(),
corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
sw <- ledgr_sweep(ex,data.frame(b=c(FALSE,TRUE)),retain=ledgr_sweep_retention("completed","closed"))
invisible(ledgr_sweep_save(sw,s,"trades"))
for (v in list(sw,ledgr_sweep_open(s,"trades"))) {
  print(as.data.frame(v)[c("candidate_id","status","win_rate","n_trades","avg_trade")])
  print(ledgr_sweep_trades(v))
  print(tryCatch(ledgr_sweep_trades(v,v$candidate_id[2]),error=function(e) class(e)[1]))
}
ledgr_snapshot_close(s)
