# Rscript --vanilla admission.R base|internal cold|warm|profile output.csv
# A separate component study. Do not mix with frozen clock records.
library(ledgr)
args <- commandArgs(TRUE)
arm <- match.arg(args[1],c("base","internal"))
mode <- match.arg(args[2],c("cold","warm","profile"))
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(folder,"../timing/protocols/cut52-helpers-1/workloads.R"))
inputs <- list(plain=cut52_plain, transition=cut52_reference("transition"),
               schur=cut52_reference("schur"), floor=r_floor_transition,
               formula=function(ctx, params) stats::lm(y ~ x, data=params),
               quotation=function(ctx, params) quote(unbound_name),
               fallback=function(ctx, params) { g <- function(min) min(2, 1); g(0) })
if (mode=="cold") inputs <- list(unknown=function(ctx, params) no_such_ledgr_provider())
entry <- if (arm=="base") "ledgr_strategy_preflight" else "ledgr_strategy_prepare_definition"
run <- get(entry, asNamespace("ledgr"))
report <- if (arm=="base") identity else function(x) x$preflight
parts <- if (arm=="base") c("ledgr_strategy_preflight_analysis","ledgr_strategy_tier1_package") else
  c("ledgr_strategy_scope","ledgr_strategy_resolve","ledgr_strategy_policy","ledgr_strategy_build")
measure <- function(name) {
  fn <- inputs[[name]]
  if (mode!="cold") invisible(run(fn))
  n <- switch(mode, cold=1L, warm=80L, profile=250L)
  profile <- tempfile()
  if (mode=="profile") Rprof(profile,interval=.01)
  before <- loadedNamespaces()
  t0 <- as.numeric(Sys.time())
  for (i in seq_len(n)) value <- run(fn)
  elapsed <- as.numeric(Sys.time())-t0
  if (mode=="profile") Rprof(NULL)
  added <- setdiff(loadedNamespaces(),before)
  a <- report(value)
  stopifnot(isTRUE(a$allowed)==(name!="unknown"))
  if (arm=="internal") stopifnot(!length(added))
  samples <- if (mode=="profile") readLines(profile) else character()
  hits <- function(key) sum(grepl(paste0('"',key,'"'),samples,fixed=TRUE))
  if (mode=="profile") {
    stacks <- strsplit(samples[startsWith(samples,'"')],'" "',fixed=TRUE)
    functions <- lapply(stacks,function(x) unique(sub('" *$',"",sub('^"',"",x))))
    tab <- as.data.frame(table(unlist(functions)),stringsAsFactors=FALSE)
    names(tab) <- c("fn","samples")
    write.csv(data.frame(name,tab),paste0(args[3],".",name,".samples"),row.names=FALSE)
  }
  data.frame(arm,mode,name,n,elapsed,us=elapsed*1e6/n,tier=a$tier,
             namespaces=paste(sort(added),collapse=" "),entry_samples=hits("run"),
             samples_per_sec=if (mode=="profile") length(stacks)/elapsed else NA_real_)
}
out <- do.call(rbind,lapply(names(inputs),measure))
out$calls <- NA_integer_
if (mode=="profile") {
  # Count entry on an independent untimed pass after Rprof stops.
  counts <- setNames(integer(length(parts)+1L),c(entry,parts))
  for (key in names(counts)) {
    tracer <- substitute(counts[K] <<- counts[K]+1L,list(K=key))
    trace(key,tracer=tracer,print=FALSE,where=asNamespace("ledgr"))
  }
  checked <- get(entry,asNamespace("ledgr"))
  for (i in seq_along(inputs)) {
    counts[] <- 0L
    for (j in 1:10) checked(inputs[[i]])
    out$calls[i] <- counts[entry]
    write.csv(data.frame(fn=names(counts),calls=unname(counts)),
              paste0(args[3],".",names(inputs)[i],".calls"),row.names=FALSE)
  }
  for (key in names(counts)) untrace(key,where=asNamespace("ledgr"))
  stopifnot(all(out$calls==10L))
}
write.csv(out,args[3],row.names=FALSE)
