# Rscript --vanilla faults.R <A/A attempt>. Only changes disposable copies.
args <- commandArgs(TRUE)
home <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE)[1])))
repo <- normalizePath(file.path(home,"../../.."),winslash="/")
h <- file.path(repo,"dev/bench/timing")
for (f in c("host.R","protocol.R","check.R")) source(file.path(h,f))
source(file.path(home,"exchange.R"))
p <- timing_read_protocol(file.path(h,"protocols/cut52-helpers-1"))
original <- args[[1L]]
valid <- cut52_inputs(home,original,repo,p,"aa",p$cells$cell,NULL)
limits <- timing_read_csv(file.path(home,"limits.csv"))
stopifnot(nrow(limits)==75L,all(limits$aa_hash==valid$hash))
bound <- as.numeric(limits$bound)
stopifnot(all(cut52_verdict(bound,bound)!="FAIL"),
          all(cut52_verdict(bound+.Machine$double.eps,bound)=="FAIL"))
scratch <- tempfile()
stopifnot(dir.create(scratch),all(file.copy(list.files(original,full.names=TRUE),scratch,recursive=TRUE)))
corrupt <- function(x,reason=NULL) {
  write.csv(x,file.path(scratch,"raw.csv"),row.names=FALSE)
  test <- timing_check(p$dir,scratch,TRUE,repo)
  if (is.null(reason)) {
    stopifnot(test$ok)
    problem <- tryCatch(cut52_inputs(home,scratch,repo,p,"aa",p$cells$cell,NULL),error=conditionMessage)
    stopifnot(identical(problem,"Wrong baseline work"))
    return()
  }
  stopifnot(!test$ok, reason %in% test$failures$reason)
}
raw <- valid$raw
x <- raw
x$work[1] <- "fault"
corrupt(x,"work differs")
x$work[x$cell == x$cell[1L]] <- "same fault on both arms"
corrupt(x)
x <- raw
x$work[1] <- NA_character_
corrupt(x,"work missing")
x <- raw
x$ledgr_path[1:2] <- rev(x$ledgr_path[1:2])
corrupt(x,"arm identity")
cat("FAULTS PASS including",length(bound),"upper bounds\n")
