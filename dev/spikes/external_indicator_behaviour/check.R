# Rscript --vanilla check.R [gut]  (gut must fail the evidence comparison)
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
repo <- normalizePath(file.path(here,"../../.."))
scope <- function() {
  paths <- c("R","src","tests","NAMESPACE","DESCRIPTION","man","inst/design")
  git <- function(args) {
    ans <- system2("git",c("-C",shQuote(repo),args,"--",paths),stdout=TRUE)
    stopifnot(is.null(attr(ans,"status")))
    ans
  }
  files <- git(c("ls-files","--others","--exclude-standard"))
  list(git(c("diff","--no-ext-diff","--binary","HEAD")),
       git(c("diff","--cached","--no-ext-diff","--binary")),
       setNames(lapply(files,function(p) {
         path <- file.path(repo,p)
         readBin(path,"raw",file.size(path))
       }),files))
}
check <- function() {
  before <- scope()
  on.exit(if (!identical(scope(),before)) stop("Package scope changed"))
  dir <- tempfile("upstream-")
  dir.create(dir)
  gut <- "gut" %in% commandArgs(TRUE)
  Sys.setenv(LEDGR_INTERNAL_DEBUG="1")
  run <- function(script,pkg,out,extra=character()) {
    rc <- system2(file.path(R.home("bin"),"Rscript"),
                  c("--vanilla",shQuote(file.path(here,script)),pkg,shQuote(out),extra))
    if (rc!=0L) stop(pkg," ",script," failed")
  }
  files <- character()
  for (pkg in c("TTR","talib")) {
    run("runner.R",pkg,dir,if(gut) "gut")
    run("probe.R",pkg,file.path(dir,paste0(pkg,"-probe.csv")))
    files <- c(files,paste0(pkg,"-",c("history","future","windows","stress","gaps","probe","flow"),".csv"))
  }
  diffs <- 0L
  for (file in files) {
    a <- readLines(file.path(here,"evidence",file))
    b <- readLines(file.path(dir,file))
    if (identical(a,b)) next
    i <- seq_len(min(length(a),length(b)))
    j <- c(which(a[i]!=b[i]),length(i)+1L)[1]
    message(file," at line ",j,"\nrecorded ",a[j],"\nobserved ",b[j])
    diffs <- diffs+1L
  }
  if (diffs) stop(diffs," evidence file(s) differ")
  if (gut) stop("Lost prefix comparisons went undetected")
}
check()
message("Reproduced both providers and sealed probes. Package scope unchanged.")
