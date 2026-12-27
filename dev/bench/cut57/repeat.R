# Compare native evidence retained locally across independent base processes.
args <- commandArgs(TRUE)
stopifnot(length(args)==4L)
for(n in c("inputs.rds","v1.rds")) stopifnot(identical(readRDS(file.path(args[1],n)),
    readRDS(file.path(args[2],n)),num.eq=FALSE))
project <- function(x) {
  s <- x$sweep
  for(n in c("t_engine","t_results","t_fills_extract")) {
    stopifnot(is.double(s[[n]]),all(is.finite(s[[n]])&s[[n]]>=0))
    s[[n]][] <- 0
  }
  for(n in c("sweep_returns","sweep_trades")) {
    rows <- attr(s,n)
    stopifnot(is.data.frame(rows),all(rows$sweep_id==attr(s,"sweep_id")),
      all(rows$candidate_id==s$candidate_id))
    if(n=="sweep_returns")stopifnot(identical(rows$equity,x$equity$equity))
    rows$sweep_id[] <- "checked"
    attr(s,n) <- rows
  }
  for(n in c("snapshot_id","sweep_id")) {
    id <- attr(s,n)
    stopifnot(is.character(id),length(id)==1L,startsWith(id,paste0(sub("_id$","",n),"_")))
    attr(s,n) <- "checked"
  }
  x$sweep <- s
  x
}
files <- function(i) list.files(args[i],pattern="[.]rds$")
stopifnot(length(files(3))==9L,identical(files(3),files(4)))
for(n in files(3)) stopifnot(identical(project(readRDS(file.path(args[3],n))),
    project(readRDS(file.path(args[4],n))),num.eq=FALSE))
message("Reproduced native controls including nine ordered ledgers and sweep curves")
