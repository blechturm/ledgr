# Rscript --vanilla check.R [gut]. Only observed deterministic evidence is diffed.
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
  dir <- tempfile("execution-")
  dir.create(dir)
  gut <- "gut" %in% commandArgs(TRUE)
  Sys.setenv(LEDGR_INTERNAL_DEBUG="1")
  run <- function(script,pkg,extra=character()) {
    rc <- system2(file.path(R.home("bin"),"Rscript"),
                  c("--vanilla",shQuote(file.path(here,script)),pkg,shQuote(dir),extra))
    if (rc!=0L) stop(pkg," ",script," failed")
  }
  diffs <- character()
  for (pkg in c("TTR","talib")) {
    run("runner.R",pkg,if(gut) "gut")
    if (!gut) {
      run("probe.R",pkg)
      run("sealed.R",pkg)
    }
    tables <- c("history","endpoints","ticks",if(!gut) c("probe","batch","sealed"))
    for (name in tables) {
      file <- paste0(pkg,"-",name,".csv")
      a <- readLines(file.path(here,"evidence",file))
      b <- readLines(file.path(dir,file))
      if (identical(a,b)) next
      i <- seq_len(min(length(a),length(b)))
      j <- c(which(a[i]!=b[i]),length(i)+1L)[1]
      message(file," at line ",j,"\nrecorded ",a[j],"\nobserved ",b[j])
      diffs <- c(diffs,file)
    }
  }
  if (length(diffs)) stop("evidence differs in ",paste(diffs,collapse=", "))
  if (gut) stop("Lost bounded isolation went undetected")
}
check()
message("Reproduced both providers and sealed runs. Package scope unchanged.")
