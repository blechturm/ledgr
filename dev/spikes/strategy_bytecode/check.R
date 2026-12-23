# Run from any directory. --gut exercises only the deliberate fault in a new build.
path <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])
source(file.path(dirname(normalizePath(path)), "run.R"))
scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(...) {
    x <- system2("git", c("-C", shQuote(root), "-c", "core.safecrlf=false",
                         ..., "--", paths), stdout = TRUE)
    stopifnot(is.null(attr(x, "status")))
    x
  }
  files <- git("ls-files", "--others", "--exclude-standard")
  list(git("diff", "--no-ext-diff", "--binary", "HEAD"), git("diff", "--cached", "--binary"),
       files, lapply(file.path(root, files), function(f) readBin(f, "raw", file.size(f))))
}
check <- function(args) {
  stopifnot(!length(args) || identical(args, "--gut"))
  before <- scope()
  on.exit({
    stopifnot(identical(before, scope()))
    message("Package scope unchanged.")
  })
  frozen <- file.path(here,"evidence")
  actual <- tempfile()
  if (length(args)) {
    old <- read.csv(file.path(frozen,"cases.csv"))
    old <- old[old$arm == "fork" & old$id == "sender",]
    new <- run(actual, gut = TRUE)
    rownames(old) <- rownames(new) <- NULL
    print(data.frame(shape = old$shape, first_recorded = old$first, first_gutted = new$first,
                     same_work = old$work == new$work))
    stopifnot(identical(old$work, new$work), identical(old$identity,new$identity),
              identical(old$shape, new$shape), all(old$first),
              identical(new$first, old$shape == "signal"))
    message("GUT DETECTED in cases.csv. The ordinary path lost bytecode with unchanged work.")
    return(invisible(NULL))
  }
  run(actual)
  variable <- list(clocks.csv = c("elapsed_ms","cpu_ms"), direct.csv = c("us","control_us"),
    profiles.csv = c("ms","samples","admission","compile","helpers","prepare","signal","stage","dispatch","start"))
  files <- c("cases.csv","workers.csv","work.csv",names(variable))
  stopifnot(setequal(list.files(frozen), files), setequal(list.files(actual), files))
  for (f in files) {
    old <- read.csv(file.path(frozen,f),colClasses="character")
    new <- read.csv(file.path(actual,f),colClasses="character")
    vary <- variable[[f]]
    stopifnot(identical(names(old), names(new)), all(vary %in% names(new)))
    for (field in vary) {
      x <- as.numeric(new[[field]])
      stopifnot(all(is.finite(x)), all(x >= 0))
    }
    keep <- setdiff(names(old), vary)
    if (!identical(old[keep],new[keep])) {
      print(all.equal(old[keep],new[keep]))
      stop("Evidence differs in ", f)
    }
    message(f, " matches. Variable fields: ", paste(vary, collapse=", "))
    if (f == "direct.csv") {
      print(aggregate(cbind(as.numeric(us),as.numeric(control_us)) ~ pair + arm, new, median))
    }
    if (f == "clocks.csv")
      print(aggregate(as.numeric(elapsed_ms) ~ pair + arm + shape + op, new, median),row.names=FALSE)
  }
  message("Reproduced deterministic evidence. Timing disposition requires interpretation.")
}
check(commandArgs(TRUE))
