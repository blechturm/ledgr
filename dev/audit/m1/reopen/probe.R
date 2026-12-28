# All database mutations are confined to disposable copies of fresh fixtures.
library(ledgr)
source("tests/testthat/helper-data.R")
evidence <- function(b) {
  list(completion=ledgr_run_completion(b), equity=as.data.frame(ledgr_results(b,"equity")),
       ledger=as.data.frame(ledgr_results(b,"ledger")),
       diagnostics=as.data.frame(ledgr_results(b,"diagnostics")))
}
copied <- function(path, live, change=NULL, explore=FALSE) {
  copy <- tempfile(fileext=".duckdb")
  stopifnot(file.copy(path,copy))
  s <- ledgr_snapshot_open(copy,verify=TRUE)
  on.exit(ledgr_snapshot_close(s))
  con <- ledgr:::get_connection(s)
  for (sql in change) DBI::dbExecute(con,sql)
  rows <- function() lapply(c("runs","run_completion","ledger_events","equity_curve","run_diagnostics"),
    function(tab) DBI::dbGetQuery(con,paste("SELECT * FROM",tab,"ORDER BY ALL")))
  before <- rows()
  b <- tryCatch(ledgr_run_open(s,"div"),error=identity)
  if (!inherits(b,"error")) {
    on.exit(close(b),add=TRUE,after=FALSE)
    if (!explore) stopifnot(identical(evidence(b),live))
  }
  stopifnot(identical(rows(),before))
  if (!is.null(change) && !explore) stopifnot(inherits(b,"ledgr_run_terminal_evidence_invalid") ||
                                   inherits(b,"ledgr_diagnostic_corrupt"))
  class(b)[1]
}
dividend <- function(declared,day) {
  # Based on test-activation-and-session-calendar.R:121, same holdings on both clocks.
  at <- as.POSIXct("2020-01-01 16:00:00",tz="UTC")+86400*(day-1L)
  div <- ledgr_facts_equity_corporate_actions(data.frame(fact_id="dividend",
    subtype="ordinary_cash_dividend",parent_instrument_id="AAA",entitlement_time=at,
    effective_time=at,complete=TRUE,provenance_tier="snapshot_bound",
    gross_cash_per_parent_unit=1.25,gross_cash_validated=TRUE,
    recipient_identity_validated=FALSE,recipient_quantity_validated=FALSE,source="test"))
  s <- availability_snapshot(families=list(div),sessions=if (declared) availability_sessions() else NULL)
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) ctx$hold(),
    opening=ledgr_opening(cash=100,positions=c(AAA=2),cost_basis=c(AAA=10)),
    corporate_action_policy=ledgr_corporate_actions(cash_posting="refuse"),cost_model=ledgr_cost_zero())
  execute <- function() ledgr_run(ex,run_id="div")
  b <- execute()
  live <- evidence(b)
  close(b)
  stopifnot(live$completion$completion_status == "INCOMPLETE",
            !live$completion$complete_performance,nrow(live$equity)==day-1,
            all(live$equity$equity==120), all(live$equity$cash==100))
  ledgr_snapshot_close(s)
  again <- execute()
  stopifnot(identical(live,evidence(again)))
  close(again)
  ledgr_snapshot_close(s)
  result <- copied(s$db_path,live)
  cat(if (declared) "sessions" else "bars",day,live$completion$stop_reason,
      nrow(live$equity),"valuations, copied open",result,"\n")
  if (declared && day == 1) {
    # Two distinct injected corruptions on isolated copies, outside the proposed repair.
    cat("execution after stop", copied(s$db_path,live,
      "UPDATE run_completion SET last_executed_ts_utc=intended_end_utc", explore=TRUE),"\n")
    cat("unknown matching reason", copied(s$db_path,live,c(
      "UPDATE run_completion SET stop_reason='not_a_stop'",
      "UPDATE run_diagnostics SET reason_code='not_a_stop', reasons='not_a_stop' WHERE outcome='stopped'"),
      explore=TRUE),"\n")
  }
  if (day == 3) {
    for (sql in c("DELETE FROM equity_curve WHERE ts_utc = (SELECT min(ts_utc) FROM equity_curve)",
        "UPDATE run_completion SET achieved_end_utc = intended_end_utc",
        "UPDATE run_completion SET intended_terminal_status = 'DONE'",
        "DELETE FROM run_diagnostics WHERE outcome = 'stopped'")) {
      cat(sql,copied(s$db_path,live,sql),"\n")
    }
  }
  # Separate writable reconstruction and finalization-only recovery checks.
  con <- ledgr:::get_connection(s)
  rebuilt <- ledgr_state_reconstruct("div",con)
  stopifnot(identical(rebuilt$equity_curve$equity,live$equity$equity))
  cat("reconstructed",nrow(rebuilt$equity_curve),"rows\n")
  DBI::dbExecute(con,"UPDATE runs SET status='RUNNING' WHERE run_id='div'")
  DBI::dbExecute(con,"DELETE FROM equity_curve WHERE run_id='div'")
  ledgr_snapshot_close(s)
  testthat::with_mocked_bindings({
    recovered <- execute()
    stopifnot(identical(live,evidence(recovered)))
    close(recovered)
  },ledgr_fold_envelope=function(...) stop("unexpected fold replay"),.package="ledgr")
  cat("recovered same evidence without replay\n")
  result
}
out <- unlist(lapply(c(FALSE,TRUE),function(d) vapply(c(1,3),function(day) dividend(d,day),"")))
if ("--require-reopen" %in% commandArgs(TRUE)) stopifnot(all(out=="ledgr_backtest"))
