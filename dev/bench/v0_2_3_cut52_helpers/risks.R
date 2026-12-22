# R_LIBS=<19c05266> Rscript --vanilla risks.R. Historical failures only.
library(ledgr)
px <- as.numeric(10:18)
dates <- ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8
bars <- data.frame(instrument_id="AAA", ts_utc=dates, open=px, high=px, low=px, close=px, volume=10000)
s <- ledgr_snapshot_from_df(bars, price_basis="split_adjusted", snapshot_id="fixture", db_path=tempfile(fileext=".duckdb"))
plain <- function(ctx,params) c(AAA=params$goal)
long <- function(ctx) "LONG"
make <- function(fn) ledgr_experiment(s, fn, opening=ledgr_opening(1000), cost_model=ledgr_cost_zero())
ex <- make(plain)
grid <- data.frame(goal=1:2)
run <- function(id, exp=ex) ledgr_run(exp, params=list(goal=2L), seed=42, run_id=id)
stopifnot(ledgr:::ledgr_experiment_store_schema_version==130L)
fake <- plain
attr(fake,"ledgr_signal_strategy_wrapper") <- TRUE
stopifnot(ledgr_strategy_preflight(fake)$allowed)
one <- make(ledgr_signal_strategy(long))
two <- make(ledgr_signal_strategy(long,long_qty=2))
flat <- make(ledgr_signal_strategy(function(ctx) "FLAT"))
for (id in c("one","two","flat")) close(run(id,get(id)))
metadata <- lapply(c("one","two","flat"), function(id) ledgr_run_info(s,id))
stopifnot(length(unique(vapply(metadata,function(x) x$strategy_source_hash,"")))==1L,
          identical(metadata[[1]]$config_hash, metadata[[3]]$config_hash),
          !identical(metadata[[1]]$config_hash, metadata[[2]]$config_hash))
trusted <- ledgr_run_strategy(s,"one",trust=TRUE)
problem <- tryCatch(trusted$strategy_function(list(universe="AAA",position=c(AAA=0)),list()),error=conditionMessage)
stopifnot(grepl("ledgr_strategy_eligible",problem,fixed=TRUE))
sw <- ledgr_sweep(one,grid,seed=42,stop_on_error=TRUE)
chosen <- ledgr_candidate(sw,1L)
bt <- ledgr_promote(flat,chosen,run_id="wrong")
stopifnot(!length(ledgr_promotion_context(bt)$identity_check$mismatched),
          tail(ledgr_results(bt,"equity")$equity,1)==1000,chosen$row$final_equity==1007)
close(bt)
for (note in c("first","second")) {
  bt <- ledgr_promote(one,chosen,run_id="twice",note=note)
  stopifnot(ledgr_promotion_context(bt)$note==note)
  close(bt)
}
# Verified hash, wrong expression shape. A marker confined to tempdir proves evaluation.
file <- tempfile()
code <- sprintf("file.create(%s)",deparse(file))
con <- ledgr:::get_connection(s)
stopifnot(DBI::dbExecute(con,"UPDATE run_provenance SET strategy_source=?,strategy_source_hash=? WHERE run_id='plain'",
   params=list(code,digest::digest(code,algo="sha256")))==0L)
close(run("probe"))
stopifnot(DBI::dbExecute(con,"UPDATE run_provenance SET strategy_source=?,strategy_source_hash=? WHERE run_id='probe'",
   params=list(code,digest::digest(code,algo="sha256")))==1L)
stopifnot(ledgr_run_strategy(s,"probe")$hash_verified,!file.exists(file))
problem <- tryCatch(ledgr_run_strategy(s,"probe",trust=TRUE),error=identity)
stopifnot(inherits(problem,"ledgr_strategy_not_function"),file.exists(file))
ledgr_snapshot_close(s)
stopifnot(!identical(nnet::multinom,mgcv::multinom))
cat("REPRODUCED wrapper spoof, source and key collisions, missing binding, silent promotion,\n",
    "audit overwrite, wrong shape evaluated on trust and two different multinom exports\n")
