# Use fresh, disposable format-137 stores on both pins. Run at each source
# root with its installed library first, LEDGR_INTERNAL_DEBUG=0, arguments
# "record <new-rds>" on the predecessor or "compare <same-rds>" on WS127.
# Requires optional dplyr for the subset controls. The archived and current
# libraries should each be checked with verify() from the corresponding root
# before this comparison. All writes are to synthetic disposable stores.
source("dev/audit/m1/common.R")
args <- commandArgs(TRUE)
candidate <- args[1] == "compare"
stopifnot(length(args)==2L, args[1] %in% c("record", "compare"),
          file.exists(args[2]) == candidate, !ledgr:::.ledgr_debug,
          ledgr:::ledgr_experiment_store_schema_version == 137L)
probe <- function(workers) {
  path <- tempfile(fileext = ".duckdb")
  bars <- constant_bars(list(A = c(100,100,102,100,103,101,104,97,102),
                             B = c(100,100,101,103,104,rep(NA_real_,4))))
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  s <- ledgr_snapshot_from_df(bars[!is.na(bars$close), ], data.frame(instrument_id=c("A","B")),
    db_path=path, snapshot_id="exports", price_basis="split_adjusted",
    facts=ledgr_facts(availability_sessions(9L), availability_terminal("B",6L,"delisted")))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) {
    if (params$i == 4L) stop("candidate failed")
    if (params$i == 3L) {
      if (ctx$ts_utc >= "2020-01-06") return(ctx$hold())
      if (ctx$ts_utc >= "2020-01-02" && ctx$ts_utc < "2020-01-03") return(ctx$flat())
      return(c(A=0,B=1))
    }
    c(A=if (ctx$ts_utc < if(params$i==1L) "2020-01-07" else "2020-01-05") params$i else 0,B=0)
  }, opening=ledgr_opening(1000), cost_model=ledgr_cost_zero(),
  corporate_action_policy=ledgr_corporate_actions(held_terminal_position=c(delisted="refuse",default="last_permissible")))
  sw <- ledgr_sweep(ex,data.frame(i=1:4),workers=workers,seed=8L,retain=ledgr_sweep_retention("completed","closed"))
  stopifnot(identical(sw$status,c("DONE","DONE","INCOMPLETE","FAILED")))
  ids <- sw$candidate_id
  invisible(ledgr_sweep_save(sw,s,"all"))
  saved <- ledgr_sweep_open(s,"all")
  if (candidate && workers == 1L) {
    # A supported narrow view can carry observations for the two omitted
    # candidates. Verify what is physically saved before projecting again.
    con <- ledgr:::get_connection(s)
    base <- sw[2:1, ]
    filtered <- dplyr::arrange(dplyr::filter(sw, status == "DONE"), dplyr::desc(candidate_row))
    sliced <- dplyr::slice(sw, 2L, 1L)
    views <- list(base=base, filtered=filtered, sliced=sliced, chained=filtered[1:2, ])
    for (name in names(views)) {
      v <- views[[name]]
      stopifnot(identical(ledgr_sweep_returns(v),ledgr_sweep_returns(base)),
                identical(ledgr_sweep_trades(v),ledgr_sweep_trades(base)))
      invisible(ledgr_sweep_save(v,s,name))
      for (tab in c("sweep_returns","sweep_trades")) {
        rows <- DBI::dbGetQuery(con,paste("SELECT candidate_row FROM",tab,
          "WHERE sweep_id=? ORDER BY candidate_row"),params=list(name))
        stopifnot(identical(rows$candidate_row,rep(1:2,each=if(tab=="sweep_trades") 1L else 9L)))
      }
      sub <- ledgr_sweep_open(s,name)
      stopifnot(identical(sub$candidate_id,ids[1:2]),nrow(attr(sub,"candidate_features"))==4L)
    }
    for (tab in c("sweep_returns","sweep_trades")) {
      n <- DBI::dbExecute(con,paste("UPDATE",tab,"SET candidate_row=3 WHERE sweep_id='base' AND candidate_row=1"))
      stopifnot(n>0, inherits(tryCatch(ledgr_sweep_open(s,"base"),error=identity),
                              "ledgr_sweep_schema_incompatible"))
      DBI::dbExecute(con,paste("UPDATE",tab,"SET candidate_row=1 WHERE sweep_id='base' AND candidate_row=3"))
    }
  }
  review <- ledgr_sweep_review(saved, rank_by=total_return, n=1L)
  pick <- ledgr_candidate(review,2L)
  bt <- ledgr_promote(ex,pick,"audit")
  audit <- ledgr_promotion_context(bt)
  close(bt)
  again <- ledgr_promote(ex,ledgr_candidate(review$ranked,2L),"audit")
  stopifnot(identical(audit,ledgr_promotion_context(again)), identical(audit,ledgr_run_promotion_context(ex,"audit")))
  close(again)
  ledgr_snapshot_close(s)
  copy <- tempfile(fileext=".duckdb")
  stopifnot(file.copy(path,copy))
  s <- ledgr_snapshot_open(copy,"exports",verify=TRUE)
  opened <- ledgr_sweep_open(s,"all")
  stopifnot(identical(saved,opened))
  for(v in list(sw,saved,opened)) {
    if(candidate) {
      err <- tryCatch(ledgr_sweep_returns_wide(v),error=identity)
      stopifnot(inherits(err,"ledgr_sweep_returns_candidate_not_completed"),
                identical(err$excluded_candidate_ids,ids[3:4]))
      warnings <- 0L
      pool <- withCallingHandlers(ledgr_sweep_trades(v),ledgr_sweep_trades_excluded=function(w){
        warnings <<- warnings + 1L
        stopifnot(identical(w$excluded_candidate_ids,ids[3:4]))
        invokeRestart("muffleWarning")
      })
      named <- ledgr_sweep_trades(v,ids[3])
      mix <- ledgr_sweep_trades(v,ids[3:1])
      stopifnot(warnings==1L,identical(mix$candidate_id,ids[3:1]),
                identical(mix$status,v$status[3:1]),identical(named$status,"INCOMPLETE"),identical(named$realized_pnl,1),
                identical(pool,ledgr_sweep_trades(v,ids[1:2])))
    } else {
      stopifnot(ncol(ledgr_sweep_returns_wide(v))==4L,ids[3] %in% ledgr_sweep_trades(v)$candidate_id)
    }
  }
  trades <- ledgr_sweep_trades(saved,ids[1:2])
  if(candidate) {
    stopifnot(all(trades$status=="DONE"))
    trades$status <- NULL
  }
  audit$promoted_at_utc <- NULL
  attr(saved,"saved_sweep")$created_at_utc <- NULL
  panel <- ledgr_sweep_returns_panel(saved)
  stopifnot(identical(panel$candidate_ids,ids[1:2]))
  list(saved=saved,panel=panel$panel_hash,history=ledgr_sweep_returns(saved),trades=trades,
       wide=ledgr_sweep_returns_wide(saved,rev(ids[1:2])),
       key=ledgr_candidate_reproduction_key(pick),audit=audit,
       objective=ledgr_sweep_filter(saved,ledgr_business_objective(ledgr_objective_even_profit()))$tear_down,
       dsr=ledgr_dsr(saved,effective_trials=2)$summary, mintrl=ledgr_min_track_record(saved)$summary,
       pbo=ledgr_pbo(saved,S=4L)$summary)
}
serial <- probe(1L)
stopifnot(nrow(serial$saved)==4L, nrow(serial$history)==23L, nrow(serial$trades)==2L,
          nrow(serial$objective)==2L, nrow(serial$dsr)==2L, nrow(serial$mintrl)==2L,
          nrow(serial$pbo)==1L, length(serial$audit)>0L, length(serial$key)>0L)
parallel <- probe(2L)
print(all.equal(serial,parallel))
stopifnot(identical(serial,parallel))
if (candidate) {
  before <- readRDS(args[2])
  print(all.equal(before,serial))
  stopifnot(identical(before,serial))
} else saveRDS(serial,args[2])
