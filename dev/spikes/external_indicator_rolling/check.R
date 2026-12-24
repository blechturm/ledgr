# Rscript --vanilla check.R [gut]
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
  on.exit(if(!identical(before,scope())) stop("Package scope changed"))
  dir <- tempfile("rolling-")
  dir.create(dir)
  gut <- "gut" %in% commandArgs(TRUE)
  Sys.setenv(LEDGR_INTERNAL_DEBUG="1")
  run <- function(script,args) {
    rc <- system2(file.path(R.home("bin"),"Rscript"),
                  c("--vanilla",shQuote(file.path(here,script)),args))
    if(rc!=0L) stop(script," failed before diff")
  }
  files <- c("windows.csv","grids.csv","runs.csv")
  run("runner.R",c(shQuote(dir),if(gut) "gut"))
  if(!gut) for(pkg in c("TTR","talib")) {
    run("probe.R",c(pkg,shQuote(dir)))
    files <- c(files,paste0(pkg,"-probe.csv"))
  }
  diffs <- character()
  for(file in files) {
    a <- readLines(file.path(here,"evidence",file))
    b <- readLines(file.path(dir,file))
    if(identical(a,b)) next
    i <- seq_len(min(length(a),length(b)))
    idx <- c(which(a[i]!=b[i]),if(length(a)!=length(b)) length(i)+1L)
    j <- idx[1]
    message(file," changed lines ",length(idx),", first at ",j,
            "\nrecorded ",a[j],"\nobserved ",b[j])
    diffs <- c(diffs,file)
  }
  if(length(diffs)) stop("evidence differs in ",paste(diffs,collapse=", "))
  if(gut) stop("Lost independent mean went undetected")
}
check()
message("Reproduced both reducers and probes. Package scope unchanged.")
