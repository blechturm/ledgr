# Cost of repeated strategy evaluation on the same live, warmed decision context.
# Diagnostic only. Only use this with the frozen, deterministic Schur rule.
library(ledgr)
w <- new.env()
sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R",w)
pin <- readLines(file.path(dirname(getNamespaceInfo("ledgr","path")),"timing_arm.txt"))[1]
stopifnot(pin %in% c("19c05266c99693b8524e58fd34af0d61e86d17bb","e4c46f115142052c7a0075b218213e6c25598474"),
          Sys.getenv("LEDGR_INTERNAL_DEBUG")=="0")
base <- startsWith(pin,"19c05266")
s <- ledgr_snapshot_from_df(w$cut45_book(4L,252L),snapshot_id="speed",price_basis="split_adjusted")
ex <- w$cut52_make(s,"schur",base)
params <- list(gamma=.25,lookback=10L)
run <- function(id) w$cut52_economics(ledgr_run(ex,params=params,seed=42L,run_id=id))
expected <- run("kind")
ref <- w$cut52_reference("schur")
stopifnot(identical(deparse(ref),deparse(ex$strategy)))
ns <- asNamespace("ledgr")
original <- get("ledgr_call_strategy_fn",ns)
n <- 0L
costs <- matrix(0,252L,4L)
batch <- function(f,x,p) {
  t <- as.numeric(Sys.time())
  for(i in 1:12) y <- f(x,p)
  as.numeric(Sys.time())-t
}
observe <- function(fn,ctx,params,signature) {
  n <<- n+1L
  result <- original(fn,ctx,params,signature)
  stopifnot(identical(result,ref(ctx,params)),identical(result,fn(ctx,params)))
  if(n>12L) {
    fs <- list(fn,ref,ref,fn)
    order <- if(n%%2L) 1:4 else c(2,1,4,3)
    for(j in order) costs[n,j] <<- batch(fs[[j]],ctx,params)
  }
  result
}
replace <- function(f) {
  unlockBinding("ledgr_call_strategy_fn",ns)
  assign("ledgr_call_strategy_fn",f,ns)
  lockBinding("ledgr_call_strategy_fn",ns)
}
replace(observe)
actual <- tryCatch(run("live"),finally=replace(original))
stopifnot(n==252L,identical(expected,actual),all(costs[13:252,]>0))
closeout <- costs[13:252,]*1e6/12
diffs <- rowMeans(closeout[,c(1,4)])-rowMeans(closeout[,2:3])
cat(substr(pin,1,8),w$cut52_hash(actual),"\n")
cat("median paired us",median(diffs),"trimmed",mean(diffs,trim=.1),
    "warm medians",median(rowMeans(closeout[,c(1,4)])),median(rowMeans(closeout[,2:3])),
    "positive",sum(diffs>0),"order",median(diffs[seq(1,240,2)]),median(diffs[seq(2,240,2)]),"\n")
ledgr_snapshot_close(s)
