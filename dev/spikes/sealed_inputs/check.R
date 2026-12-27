# Rscript --vanilla check.R [gut] [companion-packages-directory] [sealed-W1-path]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
repo <- normalizePath(file.path(here, "../../.."))
scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(args) {
    ans <- system2("git", c("-C", shQuote(repo), "-c", "core.safecrlf=false", args, "--", paths),
                   stdout = TRUE)
    stopifnot(is.null(attr(ans, "status")))
    ans
  }
  files <- git(c("ls-files", "--others", "--exclude-standard"))
  list(git(c("diff", "--no-ext-diff", "--binary", "HEAD")),
       git(c("diff", "--cached", "--no-ext-diff", "--binary")),
       setNames(lapply(files, function(p) {
         path <- file.path(repo, p)
         readBin(path, "raw", file.size(path))
       }), files))
}
check <- function() {
  before <- scope()
  on.exit({
    if (!identical(scope(), before)) stop("Package scope changed")
    message("Package scope unchanged")
  })
  out <- tempfile("sealed-replay-")
  stopifnot(dir.create(out))
  gut <- "gut" %in% commandArgs(TRUE)
  args <- setdiff(commandArgs(TRUE),"gut")
  run <- function(script,...) {
    rc <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla",shQuote(file.path(here,paste0(script,".R"))),shQuote(c(...))))
    if (rc != 0L) stop(script," failed before comparison")
  }
  if(!gut) {
    run("run",out)
    run("scale",out)
    run("owners",out)
    run("order",out)
    if(length(args)) run("adapters",args[1],out)
    if(length(args)>1L) run("probe",args[2],out)
  }
  run("projection",out,if(gut) "--gut")
  recorded <- file.path(here,"evidence")
  files <- sort(c("projection.csv",if(!gut) c("effects.csv","scale.csv","owners.csv","order.csv",
    if(length(args)) "adapters.csv",if(length(args)>1L) c("inventory.csv","ties.csv"))))
  stopifnot(identical(files,sort(list.files(out,pattern="[.]csv$"))))
  changed <- character()
  for (file in files) {
    a <- readLines(file.path(recorded, file))
    b <- readLines(file.path(out, file))
    if (identical(a, b)) next
    i <- seq_len(max(length(a), length(b)))
    for (j in i[is.na(a[i]) | is.na(b[i]) | a[i] != b[i]]) {
      message(file, " at line ", j, "\nrecorded ", a[j], "\nobserved ", b[j])
    }
    changed <- c(changed, file)
  }
  if (length(changed)) stop("Evidence differs in ", paste(changed, collapse = ", "))
  if (gut) stop("Misassigned shared evidence went undetected")
  message("Reproduced ", paste(files, collapse = ", "))
}
check()
