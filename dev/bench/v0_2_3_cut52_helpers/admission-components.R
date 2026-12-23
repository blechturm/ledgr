# Cut 52 admission attribution only. Rscript --vanilla, fresh pinned library.
library(ledgr)
arm <- commandArgs(TRUE)[1]
lib <- dirname(getNamespaceInfo("ledgr","path"))
pin <- readLines(file.path(lib,"timing_arm.txt"))[1]
base <- arm == "base"
stopifnot(pin == if (base) "19c05266c99693b8524e58fd34af0d61e86d17bb" else "e4c46f115142052c7a0075b218213e6c25598474",
          Sys.getenv("LEDGR_INTERNAL_DEBUG") == "0")
w <- new.env()
sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R",w)
batch <- function(f,n) {
  t <- proc.time()
  for (j in seq_len(n)) f()
  sum((proc.time()-t)[1:2])*1e6/n
}
contrast <- function(fs,n) {
  v <- vapply(1:6,function(i){
    ord <- if(i%%2) names(fs) else rev(names(fs))
    vapply(fs[ord],batch,0,n=n)[names(fs)]
  },numeric(length(fs)))
  print(round(v,3))
  print(round(apply(v,1,median),3))
}
compiled <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f)));TRUE},error=function(e) FALSE)
}
s <- ledgr_snapshot_from_df(w$cut45_book(4L,252L),snapshot_id="speed",price_basis="split_adjusted")
ex <- w$cut52_make(s,"schur",base)
params <- list(gamma=.25,lookback=10L)
observe <- function(f) {
  calls <<- calls+1L
  if(calls %in% c(1L,25L,252L,253L,277L,504L)) cat(calls,compiled(f),environmentIsLocked(environment(f)),"\n")
  if(calls==504L) last <<- f
}
calls <- 0L
ns <- asNamespace("ledgr")
invisible(trace("ledgr_call_strategy_fn",where=ns,print=FALSE,tracer=quote(observe(fn))))
for(id in c("kind","second")) {
  result <- w$cut52_economics(ledgr_run(ex,params=params,seed=42L,run_id=id))
  cat(id,w$cut52_hash(result),"\n")
}
invisible(untrace("ledgr_call_strategy_fn",where=ns))
stopifnot(calls==504L, compiled(last))
p <- ledgr_pulse_snapshot(ex,ts_utc="2020-02-04T16:00:00Z")
ref <- w$cut52_reference("schur")
for(i in 1:25) stopifnot(identical(ref(p,params),last(p,params)))
stopifnot(compiled(ref),identical(deparse(ref),deparse(last)))
bc <- function(f) {
  invisible(capture.output(x <- compiler::disassemble(f)))
  # Callable instruction sequences, including locally defined closures.
  codes <- list()
  visit <- function(obj) {
    if(typeof(obj)=="bytecode") invisible(capture.output(obj <- compiler::disassemble(obj)))
    if(!is.list(obj) || is.call(obj) || is.pairlist(obj)) return()
    if(length(obj)>1L && identical(obj[[1]],as.name(".Code"))) codes[[length(codes)+1L]] <<- obj[[2]]
    for (v in obj) if (typeof(v)=="bytecode" || (is.list(v) && !is.pairlist(v))) visit(v)
  }
  visit(x)
  stopifnot(length(codes)>=4)
  codes
}
for(f in list(last,ref)) {
  ops <- bc(f)
  cat("codes",length(ops),paste(lengths(ops),collapse=","),w$cut52_hash(ops),"\n")
}
cat("same instructions",identical(bc(last),bc(ref)),"\n")
stopifnot(ledgr_passed_warmup(ledgr_history_matrix(p,feature="return_1",lookback=10L,min_instruments=4L)))
contrast(list(actual=function() last(p,params),nested=function() ref(p,params)),1000L)
close(p)
ledgr_snapshot_close(s)
s <- ledgr_snapshot_from_df(w$cut45_book(10L,252L),snapshot_id="speed",price_basis="split_adjusted")
ex <- w$cut52_make(s,"plain",base)
bt <- ledgr_run(ex,params=list(goal=1L),seed=42L,run_id="source")
close(bt)
con <- ledgr:::get_connection(s)
json <- ledgr:::ledgr_run_source_row(con,"source")$config_json[[1]]
old <- function() ledgr:::ledgr_json_read_config(json)
new <- function() ledgr:::ledgr_json_read_nested(json)
cat("config bytes",nchar(json,type="bytes"),"identical decoding on this input",identical(old(),new()),"\n")
contrast(list(config=old,nested=new),10000L)
ledgr_snapshot_close(s)
