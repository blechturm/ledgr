# Diagnostic wrapper around the existing native adapters; never a benchmark replacement.
file <- sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1L])
here <- dirname(normalizePath(file,winslash="/"))
source(file.path(here,"../dense/native.R"))
source(file.path(here,"records.R"))
root <- normalizePath(file.path(here,"../../../.."),winslash="/")
before <- dense_scope(root)
.libPaths(c(dense_arg("library"),.libPaths()))
engine <- dense_arg("engine")
out <- dense_arg("out")
verify <- dense_arg("verify")
if(is.null(verify)) dir.create(out,recursive=TRUE) else stopifnot(dir.exists(out))
bars <- read.csv(dense_arg("input"))
bars$ts_utc <- as.POSIXct(bars$ts_utc,format="%Y-%m-%dT%H:%M:%SZ",tz="UTC")
controls <- readRDS(file.path(here,"../records/20261029-cut3-clock-controls/headline_controls.rds"))
expected <- controls$control[match(paste("headline","500x1260",engine,"durable",sep=":"),controls$key)]
if(is.null(verify)) {
  package <- if(engine=="ledgr") "ledgr" else "PMwR"
  suppressPackageStartupMessages(library(package,character.only=TRUE))
  source(file.path(here,if(engine=="ledgr") "ledgr.R" else "r_peers/pmwr.R"))
  invisible(compiler::enableJIT(3L))
  prepared <- suite_prepare(bars,out)
  baseline <- if(engine=="ledgr") suite_run(prepared,run_id="diagnostic_warmup") else suite_run(prepared)
  for(name in c("equity","fills","holdings")) baseline[[name]]$ts_utc <- suite_stamp(baseline[[name]]$ts_utc)
  stopifnot(identical(suite_control(baseline,bars,engine),expected))
  probe <- suite_run
  expressions <- as.list(body(probe))[-1L]
  .speed_times <- numeric(length(expressions))
  instrumented <- lapply(seq_along(expressions),function(i) {
    expression <- expressions[[i]]
    if(i==length(expressions)) expression <- substitute(.speed_answer <- X,list(X=expression))
    substitute({.speed_start <- proc.time()[["elapsed"]]; X;
      .speed_times[I] <<- proc.time()[["elapsed"]]-.speed_start},list(X=expression,I=i))
  })
  body(probe) <- as.call(c(list(as.name("{")),instrumented,list(quote(.speed_answer))))
  probe <- compiler::cmpfun(probe)
  Rprof(file.path(out,"Rprof.out"),interval=0.02,memory.profiling=TRUE)
  started <- proc.time()[["elapsed"]]
  result <- if(engine=="ledgr") probe(prepared,run_id="diagnostic_fresh") else probe(prepared)
  elapsed <- proc.time()[["elapsed"]]-started
  Rprof(NULL)
  if(engine=="ledgr") {
    fresh <- function(a,b) stopifnot(a$identity$run_id!=b$identity$run_id,b$identity$state_rows==1260)
    fresh(baseline,result)
    reused <- suite_run(prepared,run_id="diagnostic_fresh")
    stopifnot(inherits(try(fresh(result,reused),silent=TRUE),"try-error"))
    write.csv(rbind(baseline$identity,result$identity,reused$identity),file.path(out,"run_identity.csv"),row.names=FALSE)
  }
  labels <- vapply(expressions,function(x) deparse(x,width.cutoff=100L)[1L],"")
  write.csv(data.frame(step=seq_along(labels),expression=labels,elapsed_sec=.speed_times),file.path(out,"phases.csv"),row.names=FALSE)
  profile <- summaryRprof(file.path(out,"Rprof.out"))
  write.csv(profile$by.self,file.path(out,"self.csv"))
  write.csv(profile$by.total,file.path(out,"inclusive.csv"))
  write.csv(data.frame(profiled_elapsed=elapsed,top_level_sum=sum(.speed_times)),file.path(out,"elapsed.csv"),row.names=FALSE)
  saveRDS(result,file.path(out,"cold_native.rds"),compress=FALSE)
  writeLines(capture.output(sessionInfo()),file.path(out,"environment.txt"))
}
result <- suite_read(if(is.null(verify)) out else verify,engine=engine)
actual <- suite_control(result,bars,engine)
bad <- result
bad$fills$qty[1L] <- bad$fills$qty[1L]+1
stopifnot(identical(actual,expected),identical(result$equity,bad$equity),suite_control(bad,bars,engine)!=expected)
write.csv(data.frame(engine=engine,control=actual,exact=TRUE,changed_fill_detected=TRUE),file.path(out,"financial.csv"),row.names=FALSE)
stopifnot(identical(before,dense_scope(root)))
cat(engine,"PASS: frozen native control and unchanged-equity fill corruption.\n")
