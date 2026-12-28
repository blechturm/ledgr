# Rerun on a new temporary store only. No user-supplied path.
library(ledgr)
source("tests/testthat/helper-data.R")
study <- function() {
  s <- availability_snapshot(list(AAA=as.numeric(10:18)), venue_id="V",
    knowledge_time=as.POSIXct("2019-12-31",tz="UTC"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s,function(ctx,params) c(AAA=1),
    opening=ledgr_opening(1000),cost_model=ledgr_cost_zero())
  folds <- ledgr_folds_rolling("2020-01-01","2020-01-10",train_window="3 days",test_window="3 days")
  execute <- function() ledgr_walk_forward(ex,data.frame(row.names=1),folds,
    ledgr_rule_argmax("annualized_return"),seed=8L)
  con <- ledgr:::get_connection(s)
  read <- function() {
    id <- DBI::dbGetQuery(con, "SELECT session_id FROM walk_forward_sessions")$session_id
    stopifnot(length(id) == 1L)
    walk_publication_rows(con, id)
  }
  interrupted <- withr::with_options(list(ledgr.walk_forward_interrupt_after_completed_folds=1L),
    tryCatch(execute(),interrupt=identity))
  part <- read()
  stopifnot(inherits(interrupted,"interrupt"),part$walk_forward_sessions$status=="PARTIAL",
            nrow(part$walk_forward_scores)==18)
  done <- execute()
  for (bt in done$test_runs) close(bt)
  before <- read()
  grid <- ledgr_walk_forward_grid(s, done$session_id)
  session <- ledgr_walk_forward_open(s, done$session_id)
  tables <- names(before)
  print(part$walk_forward_folds[c("fold_seq","test_run_id","status")])
  print(before$walk_forward_folds[c("fold_seq","test_run_id","status")])
  stopifnot(done$status=="DONE",nrow(before$walk_forward_scores)==36,
    identical(part$walk_forward_folds$test_run_id,before$walk_forward_folds$test_run_id[before$walk_forward_folds$fold_seq==1]))
  cat("restart",done$status,"scores",nrow(before$walk_forward_scores),"\n")

  append <- ledgr:::ledgr_store_append
  fault <- testthat::with_mocked_bindings(tryCatch(execute(),error=identity),
    ledgr_store_append=function(con,name,...) {
      if (name=="walk_forward_scores") stop("last append refused")
      append(con,name,...)
    },.package="ledgr")
  stopifnot(inherits(fault,"error"),conditionMessage(fault)=="last append refused",
            identical(read(),before), identical(ledgr_walk_forward_open(s, done$session_id),session),
            identical(ledgr_walk_forward_grid(s, done$session_id),grid))
  cat("last append rollback preserved all five tables, native grid, linked runs and completion\n")

  original <- ledgr_run_open
  second <- done$test_runs[[2]]$run_id
  error <- testthat::with_mocked_bindings(tryCatch(execute(),error=identity),
    ledgr_run_open=function(snapshot,run_id,...) {
      if (identical(run_id,second)) stop("second admission refused")
      original(snapshot,run_id,...)
    },.package="ledgr")
  stopifnot(inherits(error,"error"),conditionMessage(error)=="second admission refused")
  after <- read()
  view <- ledgr_walk_forward_open(s,done$session_id)
  same <- vapply(tables,function(tab) identical(before[[tab]],after[[tab]]),logical(1))
  cat("later refusal",view$status,"test scores",sum(view$scores$window=="test"),"\n")
  print(same)
  if ("--require-preservation" %in% commandArgs(TRUE))
    stopifnot(all(same),view$status=="DONE",sum(view$scores$window=="test")==18,
              identical(view,session),identical(ledgr_walk_forward_grid(s,done$session_id),grid))
}
study()
