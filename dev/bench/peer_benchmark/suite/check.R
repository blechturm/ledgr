# Rerun native engines into scratch; compare actual economic/decision evidence.
file <- sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1L])
here <- dirname(normalizePath(file,winslash="/"))
source(file.path(here,"../dense/native.R"))
source(file.path(here,"records.R"))
record <- readRDS(file.path(dense_arg("records"),"suite.rds"))
suite_validate(record,record$id)
scratch <- dense_arg("scratch")
if(!is.null(scratch)) {
  powershell <- "C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
  code <- system2(powershell,c("-NoProfile","-File",shQuote(file.path(here,"run_suite.ps1")),
    "-Mode qualify","-Out",shQuote(scratch),"-Inputs",shQuote(dense_arg("inputs"))))
  stopifnot(code==0L)
  fields <- c("fills","equity","holdings","scores","intent","state")
  diffs <- lapply(names(record$native),function(engine) {
    actual <- suite_read(file.path(scratch,paste0("12x90_",engine,"_01")),engine=engine)
    selected <- intersect(fields,names(record$native[[engine]]))
    dense_diff(record$native[[engine]][selected],actual[selected],engine)
  })
  diff <- do.call(rbind,diffs)
  write.csv(diff,file.path(scratch,"diff.csv"),row.names=FALSE)
  stopifnot(nrow(diff)==0L)
  cat("PASS: exact native scratch diff, all selected peers.\n")
}
if(identical(dense_arg("gut"),"true")) {
  fails <- function(code) inherits(try(force(code),silent=TRUE),"try-error")
  bad <- record$native$ledgr
  bad$fills$qty[1L] <- bad$fills$qty[1L]+1
  stopifnot(nrow(dense_diff(record$native$ledgr,bad))>0L,
    identical(record$native$ledgr$equity,bad$equity))
  bad <- record
  bad$timings <- data.frame(clock_sec=0)
  stopifnot(fails(suite_validate(bad,bad$id)))
  bad <- record
  i <- which(bad$comparisons$engine=="pmwr")
  bad$comparisons$ratio_eligible[i] <- TRUE
  bad$comparisons$agreement[i] <- "same trades and balances"
  stopifnot(fails(suite_validate(bad,bad$id)),fails(suite_validate(record,"wrong-record")))
  bad <- record
  bad$coverage <- bad$coverage[bad$coverage$engine!="pmwr",]
  stopifnot(fails(suite_validate(bad,bad$id)))
  reuse <- dense_arg("reuse")
  stopifnot(!is.null(reuse),fails(stopifnot(identical(suite_read(reuse)$equity,suite_read(reuse,"warm")$equity))))
  cat("PASS: changed fill with unchanged equity; false equivalence; wrong record; omitted peer; actual warm-book cash reuse detected.\n")
}
