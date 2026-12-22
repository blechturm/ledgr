# Isolate observed CPU differences from whole-experiment construction.
# Fresh installed processes, debug off. Same deparsed reference on both arms.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
s <- ledgr_snapshot_from_df(cut45_book(4L,70L),snapshot_id="fixture",price_basis="split_adjusted")
profile <- function(f, n) {
  path <- tempfile()
  f()
  Rprof(path, interval = .01)
  start <- proc.time()
  for (i in seq_len(n)) f()
  cpu <- sum((proc.time()-start)[1:2])*1e6/n
  Rprof(NULL)
  cat(round(cpu,2),"us/call\n")
  print(head(summaryRprof(path)$by.self,4))
}
ex <- cut52_make(s,"transition",TRUE)
p <- ledgr_pulse_snapshot(ex,ts_utc = "2020-02-04T16:00:00Z")
params <- list(goal=6)
fn <- ex$strategy
profile(function() fn(p,params), 400000L)
ex <- cut52_make(s,"schur",TRUE)
payload <- ledgr:::ledgr_sweep_exp_payload(ex)
cat("Schur fields and strategy enclosure\n")
print(sort(vapply(payload,function(x) length(serialize(x,NULL)),integer(1)),decreasing=TRUE)[1:4])
print(ls(environment(ex$strategy)))
profile(function() serialize(payload,NULL), 16000L)
if ("helpers" %in% names(formals(ledgr_experiment))) {
  h <- list(move_book=move_book, limit_step=limit_step)
  more <- c(h,setNames(rep(list(function(x) digest::digest(x)),6),paste0("unused_fn",1:6)))
  declarations <- ledgr:::ledgr_helper_declarations
  for (bundle in list(h,more)) profile(function() declarations(cut52_transition,bundle), 2000L)
}
ledgr_snapshot_close(s)
