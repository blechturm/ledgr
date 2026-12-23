source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])), "common.R"))
author()
s <- snapshot(file.path(folder,"cost.duckdb"))
rows <- list()
clock <- function(op, n, fn) {
  force(fn)
  t <- proc.time()
  for (i in seq_len(n)) value <- fn(i)
  dt <- proc.time() - t
  rows[[length(rows)+1L]] <<- data.frame(shape, op, n,
    elapsed_ms = unname(dt["elapsed"])*1000/n, cpu_ms = sum(dt[1:2])*1000/n)
  value
}
observed <- character()
for (shape in shapes) {
  args <- setup(s, shape)
  pf <- args[intersect(c("strategy","helpers"), names(args))]
  params <- parameters(shape)
  make <- function(i) do.call(ledgr_experiment, args)
  trade <- function(ex, id) ledgr_run(ex, params, seed = 42L, run_id = paste0(shape,id))
  # First use includes run and reads. Warm repeats pay for constructing the experiment again.
  first <- clock("construct_first",1L,make)
  ref <- clock("first_run_reads",1L,function(i) w$cut52_economics(trade(first, "one")))
  stopifnot(length(ref[[3L]])>0L)
  observed[shape] <- w$cut52_hash(ref)
  warm <- function(i) w$cut52_economics(trade(make(i),paste0("warm", i)))
  result <- clock("warm_first", 1L, warm)
  stopifnot(identical(result,ref))
  result <- clock("warm_repeat", 3L, function(i) warm(i+1L))
  stopifnot(identical(result,ref))
  ok <- clock("preflight", 80L, function(i) do.call(ledgr_strategy_preflight, pf))
  stopifnot(ok$allowed)
  built <- clock("construct", 15L, make)
  # Base may not offer equivalent recovery for all kinds. Do not treat
  # an unsupported path as a measured substitute.
  if (arm != "base" || shape != "signal") {
    recovered <- clock("trust", 12L, function(i) ledgr_run_strategy(s, paste0(shape,"one"), trust=TRUE))
    stopifnot(is.function(recovered$strategy_function))
  }
  if (shape == "script") {
    sw <- clock("sweep2", 1L, function(i) ledgr_sweep(first, data.frame(goal=1:4), workers=2L,
      seed=42L, stop_on_error=TRUE))
    observed["workers"] <- w$cut52_hash(sweep_work(sw))
  }
}
# Capture an actual live input after the untraced clocks. No trace in the timed batches.
shape <- "script"
ex <- do.call(ledgr_experiment, setup(s,shape))
capture_live <- function(f, context) {
  if (identical(context$ts_utc, "2020-02-04T16:00:00Z")) {
    actual <<- context
    invoked <<- f
  }
}
invisible(trace("ledgr_call_strategy_fn", where=ns, print=FALSE,
                tracer=quote(capture_live(fn,ctx))))
params <- parameters(shape)
seen <- w$cut52_economics(ledgr_run(ex,params,seed=42L,run_id="capture"))
untrace("ledgr_call_strategy_fn",where=ns)
stopifnot(identical(w$cut52_hash(seen), observed[[shape]]))
# Same invocation twice per block, reversing order. Observe any drift within a state.
state <- bytecode(invoked)
for (i in 1:100) stopifnot(identical(invoked(actual,params),ex$strategy(actual,params)))
direct <- function() {
  t <- proc.time()
  for (i in seq_len(60000L)) invoked(actual,params)
  sum((proc.time()-t)[1:2])*1e6/60000L
}
batches <- vapply(1:3,function(i) {
  a <- direct()
  b <- direct()
  if (i %% 2L) c(a,b) else c(b,a)
},numeric(2))
stopifnot(identical(bytecode(invoked),state))
print(observed)
write.csv(data.frame(shape=names(observed),work=unname(observed)),file.path(folder,"work.csv"),row.names=FALSE)
write.csv(do.call(rbind,rows),file.path(folder,"clocks.csv"),row.names=FALSE)
write.csv(data.frame(block=1:3,compiled=state,us=batches[1,],control_us=batches[2,]),
          file.path(folder,"direct.csv"),row.names=FALSE)
ledgr_snapshot_close(s)
