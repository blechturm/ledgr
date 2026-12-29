# Isolated binding witness. Only the missing name uses a short-capable volume.
library(ledgr)
source("tests/testthat/helper-data.R")
stopifnot(.Platform$OS.type == "windows", length(commandArgs(TRUE)) == 1L)
parent <- normalizePath(commandArgs(TRUE)[1], winslash = "/", mustWork = TRUE)
short <- utils::shortPathName(parent)
stopifnot(dir.exists(parent), !identical(parent, chartr("\\", "/", short)))
missing <- file.path(parent, basename(tempfile(fileext = ".duckdb")))
alias <- file.path(short, basename(missing))
stopifnot(!file.exists(missing), !file.exists(alias))
s <- ledgr_snapshot_from_df(constant_bars(list(A = 10:12)))
ex <- ledgr_experiment(s, function(ctx,params) c(A=1),
  opening=ledgr_opening(100), cost_model=ledgr_cost_zero())
bt <- ledgr_run(ex, run_id="prep")
cfg <- bt$config
close(bt)
substrate <- ledgr:::ledgr_history_substrate_for_experiment(ex)
ledgr_snapshot_close(s)
cfg$db_path <- tempfile(fileext = ".duckdb")
invoke <- function(path, declared = path) {
  cfg$data$snapshot_db_path <- declared
  ledgr:::ledgr_run_config(cfg,run_id="split",snapshot_source=path,history_substrate=substrate)
}
invisible(invoke(s$db_path))
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = cfg$db_path)
# E: can lack short aliases. Plant only the locator on this private copy
# of the binding, using an absent leaf under an existing aliased parent.
# Nothing is created under that parent.
DBI::dbExecute(con, "UPDATE runs SET snapshot_locator = ?", params = list(missing))
DBI::dbDisconnect(con,shutdown=TRUE)
before <- store_rows(cfg$db_path,"SELECT * FROM runs")
observe <- function(path, declared=path) {
  result <- tryCatch({invoke(path,declared); "accepted"},error=function(e) class(e)[1])
  stopifnot(identical(store_rows(cfg$db_path,"SELECT * FROM runs"),before), !file.exists(missing))
  result
}
out <- c(long=observe(missing),short=observe(alias),mixed=observe(alias,missing),
  reverse=observe(missing,alias), other=observe(paste0(alias,"a")),
  wrong=observe(alias,paste0(missing,"a")))
print(out)
stopifnot(identical(unname(out),c(rep("ledgr_snapshot_source_unavailable",4),
  "ledgr_run_hash_mismatch","ledgr_invalid_config")))
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = cfg$db_path)
DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING', error_msg = 'lost'")
DBI::dbDisconnect(con,shutdown=TRUE)
evidence <- function() lapply(c("runs", "ledger_events","run_completion","equity_curve","run_diagnostics"),
  function(table) store_rows(cfg$db_path,paste("SELECT * FROM",table,"ORDER BY ALL")))
prior <- evidence()
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = cfg$db_path)
refusal <- tryCatch(ledgr_state_reconstruct("split", con), error = identity)
DBI::dbDisconnect(con, shutdown = TRUE)
stopifnot(inherits(refusal,"ledgr_snapshot_source_unavailable"),
          identical(evidence(),prior))
err <- tryCatch(invoke(paste0(alias,"a")),error = identity)
stopifnot(inherits(err,"ledgr_run_hash_mismatch"), identical(evidence(),prior))
err <- tryCatch(invoke(alias),error = identity)
after <- store_rows(cfg$db_path,"SELECT * FROM runs")
stopifnot(inherits(err,"ledgr_snapshot_source_unavailable"),after$status=="FAILED",
          grepl("missing",after$error_msg), !file.exists(missing))
before$status <- "FAILED"
before$error_msg <- after$error_msg
prior[[1]] <- before
stopifnot(identical(before,after),identical(evidence(),prior))
cat("read-only reconstruction and conflict unchanged, matching attempt FAILED\n")
