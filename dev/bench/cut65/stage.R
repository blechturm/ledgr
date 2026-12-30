source("dev/audit/m1/common.R")
stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == 137L)
stage <- function(path) {
  stopifnot(!file.exists(path))
  b <- constant_bars(list(A=as.double(100 + (0:1023 * 7) %% 13)))
  s <- ledgr_snapshot_from_df(b, db_path=path, snapshot_id="read65")
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) {
    c(A=if (as.integer(substr(ctx$ts_utc,9,10)) %% 4L < 2L) params$quantity else 0)
  }, opening=ledgr_opening(10000000),cost_model=ledgr_cost_zero())
  cat("Preparing read65, 128 x 1024, serial\n")
  x <- ledgr_sweep(ex,data.frame(quantity=1:128),seed=8L,workers=1L,
    retain=ledgr_sweep_retention("completed","closed"),stop_on_error=TRUE)
  stopifnot(nrow(x)==128L,all(x$status=="DONE"),all(x$n_trades>0L))
  invisible(ledgr_sweep_save(x,s,"all"))
  y <- ledgr_sweep_open(s,"all")
  stopifnot(identical(x$candidate_id,y$candidate_id),
    nrow(ledgr_sweep_returns(y))==131072L,nrow(ledgr_sweep_trades(y))==sum(x$n_trades))
  print(c(owners=nrow(y),histories=nrow(ledgr_sweep_returns(y)),trades=sum(y$n_trades)))
  print(ledgr_snapshot_info(s)$snapshot_hash)
  print(ledgr_sweep_returns_panel(y)$panel_hash)
}
stage(commandArgs(TRUE)[1])
