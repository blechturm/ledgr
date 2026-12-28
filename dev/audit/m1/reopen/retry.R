# Only disposable stores. Retry can replace a PARTIAL session's test evidence on d22beb29.
library(ledgr)
source("tests/testthat/helper-data.R")
case <- function(stop_on_test, inject=FALSE, alternate=FALSE) {
  path <- tempfile(fileext=".duckdb")
  bars <- constant_bars(list(A=rep(50.01,6), B=rep(150.01,6)))
  s <- ledgr_snapshot_from_df(bars,db_path=path,snapshot_id="studyA")
  on.exit(ledgr_snapshot_close(s))
  strategy <- if (stop_on_test) function(ctx,params) {
    if (ctx$ts_utc < "2020-01-04") ctx$hold() else c(A=0,B=1000000)
  } else function(ctx,params) ctx$hold()
  prepare <- function(x) ledgr_experiment(x,strategy,opening=ledgr_opening(cash=99999949.99,
    positions=c(A=1000001),cost_basis=c(A=50.01)),cost_model=ledgr_cost_zero())
  ex <- prepare(s)
  folds <- ledgr_folds_rolling("2020-01-01","2020-01-06T23:59:59Z",
    train_window="3 days",test_window="3 days")
  execute <- function() ledgr_walk_forward(ex,data.frame(row.names=1),folds,
    ledgr_rule_argmax("annualized_return"),seed=8L)
  first <- execute()
  id <- first$test_runs[[1]]$run_id
  close(first$test_runs[[1]])
  session <- function() {
    x <- ledgr_walk_forward_open(s,first$session_id)
    scores <- ledgr_walk_forward_scores(s,first$session_id)
    stopifnot(identical(x$scores,scores))
    cat(x$status,x$folds$status,"train",sum(scores$window == "train"),
        "test",sum(scores$window == "test"),"run",ledgr_run_info(s,id)$status,"\n")
    list(status=x$status,selection=x$folds$selected_candidate_key,run=x$folds$test_run_id,
         grid=ledgr_walk_forward_grid(s,first$session_id),scores=scores,
         completion=DBI::dbGetQuery(ledgr:::get_connection(s),"SELECT * FROM run_completion ORDER BY ALL"))
  }
  publication <- function() lapply(c("sessions","grid","folds","evaluations","scores"),
    function(tab) DBI::dbGetQuery(ledgr:::get_connection(s),
      paste0("SELECT * FROM walk_forward_",tab," ORDER BY ALL")))
  before <- session()
  stopifnot(length(before$selection)==1,identical(before$run,id))
  original <- publication()
  if (alternate) {
    ledgr_snapshot_close(s)
    other <- ledgr_snapshot_from_df(bars,db_path=path,snapshot_id="studyB")
    on.exit(ledgr_snapshot_close(other), add=TRUE)
    ex <- prepare(other)
    cat("equal bars, alternate snapshot id\n")
  }
  again <- tryCatch(if (inject) testthat::with_mocked_bindings(
    execute(), ledgr_run_open=function(...) stop("injected open refusal"),.package="ledgr"
  ) else execute(),error=identity)
  if (inherits(again,"error")) cat("retry",class(again)[1],conditionMessage(again),"\n")
  else close(again$test_runs[[1]])
  if (alternate) ledgr_snapshot_close(other)
  after <- session()
  same <- identical(before,after)
  protected <- identical(original,publication())
  cat("same research evidence",same,"unchanged publication",protected,"\n")
  full <- "--require-preservation" %in% commandArgs(TRUE)
  admission <- "--require-admission" %in% commandArgs(TRUE)
  if (alternate || inject || (admission && !full && stop_on_test && inherits(again,"error"))) {
    if (admission || full) {
      stopifnot(inherits(again,"error"),same,protected)
      if (alternate) stopifnot(inherits(again,"ledgr_run_not_found"))
      else if (inject) stopifnot(conditionMessage(again)=="injected open refusal")
      else stopifnot(inherits(again,"ledgr_run_terminal_evidence_invalid"))
    }
  } else if (!stop_on_test || full || admission)
    stopifnot(!inherits(again,"error"),same)
}
case(FALSE)
case(FALSE, alternate=TRUE)
case(TRUE, alternate=TRUE)
if ("--inject" %in% commandArgs(TRUE)) case(FALSE, TRUE)
case(TRUE)
