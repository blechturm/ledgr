# Run from the proposal tree with LEDGR_INTERNAL_DEBUG=0 before load.
# Historical witness first, then a second disposable store for ownership checks.
source("dev/audit/m1/common.R")
verify()
source("dev/spikes/performance_admissibility/trades.R")
check <- function() {
  s <- availability_snapshot(list(A=rep(100,8), B=c(100,100,101,103,104,rep(NA_real_,3))),
    families=list(availability_terminal("B",6L,"delisted")))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params){
    if (!params$b || ctx$ts_utc >= "2020-01-06") return(ctx$hold())
    if (ctx$ts_utc >= "2020-01-02" && ctx$ts_utc < "2020-01-03") c(A=0,B=0) else c(A=0,B=1)
  }, opening=ledgr_opening(1000), cost_model=ledgr_cost_zero(),
  corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
  sw <- ledgr_sweep(ex, data.frame(b=c(FALSE,TRUE)), seed=8L,
    retain=ledgr_sweep_retention("completed","closed"))
  invisible(ledgr_sweep_save(sw,s,"mixed"))
  result <- function(x) tryCatch(force(x),error=function(e) class(e)[1])
  for (v in list(sw,ledgr_sweep_open(s,"mixed"))) {
    ids <- v$candidate_id
    stopifnot(identical(v$status,c("DONE","INCOMPLETE")))
    print(list(returns=colSums(!is.na(ledgr_sweep_returns_wide(v)[-1])),
      equity=colSums(!is.na(ledgr_sweep_returns_wide(v,value="equity")[-1])),
      explicit=result(ledgr_sweep_returns_wide(v,ids[2])),
      panel=ledgr_sweep_returns_panel(v)$candidate_ids,
      closed=nrow(ledgr_sweep_trades(v,ids[1]))))
    bad <- v
    attr(bad,"sweep_returns")$status <- NULL
    print(table(ledgr_sweep_returns(bad)$status))
    bad <- v
    attr(bad,"sweep_trades")$trade_seq <- 2L
    print(result(ledgr_sweep_trades(bad)$trade_seq))
  }
  con <- ledgr:::get_connection(s)
  if (requireNamespace("dplyr", quietly=TRUE)) {
    views <- list(base=sw[1L,], filtered=dplyr::filter(sw,status=="DONE"),
                  sliced=dplyr::slice(sw,1L))
    for (id in names(views)) {
      v <- views[[id]]
      print(list(id=id, attached=c(nrow(attr(v,"sweep_returns")),nrow(attr(v,"sweep_trades"))),
        public=c(nrow(ledgr_sweep_returns(v)),nrow(ledgr_sweep_trades(v))),
        saved=result({
          invisible(ledgr_sweep_save(v,s,id))
          read <- ledgr_sweep_open(s,id)
          DBI::dbGetQuery(con,paste("SELECT (SELECT count(*) FROM sweep_returns WHERE sweep_id=?) AS histories,",
            "(SELECT count(*) FROM sweep_trades WHERE sweep_id=?) AS trades"),params=list(id,id))
        })))
    }
  }
  for (tab in c("sweep_returns","sweep_trades")) {
    n <- DBI::dbExecute(con,paste("UPDATE",tab,"SET candidate_row=77 WHERE sweep_id='mixed' AND candidate_row=2"))
    print(list(table=tab, changed=n, reopened=result({
      x <- ledgr_sweep_open(s,"mixed")
      c(returns=nrow(ledgr_sweep_returns(x)),trades=nrow(ledgr_sweep_trades(x)))
    })))
    DBI::dbExecute(con,paste("UPDATE",tab,"SET candidate_row=2 WHERE sweep_id='mixed' AND candidate_row=77"))
  }
}
check()
