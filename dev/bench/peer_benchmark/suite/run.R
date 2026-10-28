entered <- as.numeric(Sys.time())
entered_elapsed <- proc.time()[["elapsed"]]
file <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value=TRUE)[1L])
here <- dirname(normalizePath(file,winslash="/"))
source(file.path(here,"../dense/native.R"))
out <- dense_arg("out")
if(dir.exists(out)) stop("worker output must be new")
dir.create(out,recursive=TRUE)
phase <- function(name) writeLines(name,file.path(out,"phase.txt"))
phase("import")
.libPaths(c(dense_arg("library"),.libPaths()))
engine <- dense_arg("engine")
package <- switch(engine,ledgr="ledgr",pmwr="PMwR",quantstrat="quantstrat")
suppressPackageStartupMessages(library(package,character.only=TRUE))
source(file.path(here,if(engine=="ledgr") "ledgr.R" else paste0("r_peers/",engine,".R")))
invisible(compiler::enableJIT(3L))
imported <- proc.time()[["elapsed"]]
phase("input")
bars <- read.csv(dense_arg("input"))
bars$ts_utc <- as.POSIXct(bars$ts_utc,format="%Y-%m-%dT%H:%M:%SZ",tz="UTC")
input_end <- proc.time()[["elapsed"]]
phase("preparation")
prepared <- suite_prepare(bars,out)
prep_end <- proc.time()[["elapsed"]]
timing <- list()
for (arm in c("cold","warm")) {
  if(arm=="warm") {
    invisible(gc())
    phase("retained")
    Sys.sleep(0.6)
  }
  phase(arm)
  start <- proc.time()[["elapsed"]]
  reused <- engine=="ledgr" && arm=="warm" && identical(dense_arg("gut"),"reuse")
  result <- if(reused) suite_run(prepared,trace=FALSE,opening_cash=prior_cash) else
    suite_run(prepared,trace=identical(dense_arg("trace"),"true"))
  finish <- proc.time()[["elapsed"]]
  timing[[arm]] <- list(arm=arm,
    clock_sec=if(arm=="cold") entered-as.numeric(dense_arg("launch"))+finish-entered_elapsed else finish-start,
    startup_sec=if(arm=="cold") entered-as.numeric(dense_arg("launch")) else NULL,
    import_sec=if(arm=="cold") imported-entered_elapsed else NULL,
    input_sec=if(arm=="cold") input_end-imported else NULL,
    preparation_sec=if(arm=="cold") prep_end-input_end else NULL,
    iteration_sec=finish-start,pid=Sys.getpid(),outputs="fills;equity;cash;asset_holdings")
  for(name in names(result)) if(!is.null(result[[name]])) {
    x <- result[[name]]
    if("ts_utc" %in% names(x) && inherits(x$ts_utc,"POSIXt")) {
      x$ts_utc <- format(x$ts_utc,"%Y-%m-%dT%H:%M:%SZ",tz="UTC")
    }
    for(n in names(x)) if(is.numeric(x[[n]])) x[[n]] <- sprintf("%.17g",x[[n]])
    write.table(x,file.path(out,paste0(arm,"_",name,".csv")),sep=",",
      row.names=FALSE,quote=TRUE,qmethod="double",na="NA")
  }
  prior_cash <- tail(result$equity$cash,1L)
  rm(result)
}
phase("complete")
jsonlite::write_json(unname(timing),file.path(out,"timing.json"),
  auto_unbox=TRUE,digits=NA,pretty=TRUE)
writeLines(c(paste("JIT:",compiler::enableJIT(3L)),capture.output(sessionInfo())),
  file.path(out,"environment.txt"))
