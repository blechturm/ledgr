# Outside the gate. Rscript --vanilla plant.R
# Measure a real extra call on one path. Calculate its contribution at
# fixed matched cost, separately from the noisy two-process ratio.
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(folder,"exchange.R"))
limits <- read.csv(file.path(folder,"limits.csv"))
args <- commandArgs(TRUE)
if (length(args)) {
  library(ledgr)
  source(file.path(folder,"../timing/protocols/cut52-helpers-1/workloads.R"))
  add <- args[1]=="extra"
  extra <- function() sum(sqrt(seq_len(4000L)))
  task <- function(n) {
    cost <- 0
    for (i in seq_len(n)) {
      stopifnot(ledgr_strategy_preflight(cut52_plain)$allowed)
      if (add && i%%5L==0L) {
        start <- as.numeric(Sys.time())
        extra()
        cost <- cost + (as.numeric(Sys.time())-start)
      }
    }
    cost
  }
  stopifnot(ledgr_strategy_preflight(cut52_plain)$allowed)
  # Count entry independently, on a separate untimed pass. No hook in
  # either sampled arm. The planted function reports no counts itself.
  reads <- 0L
  trace("extra", tracer = quote(reads <<- reads + 1L), print = FALSE, where = globalenv())
  invisible(task(100L))
  untrace("extra", where = globalenv())
  stopifnot(reads == if (add) 20L else 0L)
  f <- tempfile()
  Rprof(f,interval=.01)
  start <- as.numeric(Sys.time())
  cost <- task(11400L)
  wall <- as.numeric(Sys.time())-start
  Rprof(NULL)
  samples <- readLines(f)
  write.csv(data.frame(arm=args[1],wall,cost,reads,
    samples=sum(grepl('"extra"',samples,fixed=TRUE)),
    preflight=sum(grepl('"ledgr_strategy_preflight"',samples,fixed=TRUE))),args[2],row.names=FALSE)
  quit(save="no")
}
out <- lapply(c("base","extra","base","extra"),function(arm) {
  path <- tempfile()
  rc <- system2(file.path(R.home("bin"),"Rscript"),
    c("--vanilla",shQuote(file.path(folder,"plant.R")),arm,shQuote(path)))
  stopifnot(rc==0L)
  read.csv(path)
})
report <- do.call(rbind,out)
print(report)
base <- subset(report,arm=="base")
added <- subset(report,arm=="extra")
raw <- median(added$wall)/median(base$wall)
ratio <- 1 + sum(added$cost)/sum(base$wall)
bound <- limits$bound[limits$window==90 & limits$cell=="preflight_plain"]
cat("Raw observation", raw,"isolated cost ratio",ratio,"bound",bound,"\n")
stopifnot(all(base$reads==0),all(added$reads==20),sum(base$samples)==0,
          sum(added$samples)>0,all(report$preflight>0),
          cut52_verdict(ratio,bound)=="INVESTIGATE")
cat("INVESTIGATE: submit both profiles and entry counts for independent slowdown_review\n")
