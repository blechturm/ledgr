# Rscript --vanilla dev/spikes/strategy_helpers/composition/check.R [--gut]
# The deliberate fault is injected only in the scratch author's generated function.
args <- commandArgs(TRUE)
stopifnot(!length(args) || identical(args, "--gut"))
root <- "dev/spikes/strategy_helpers/composition"
scope <- function() {
  paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(...) {
    x <- system2("git", c("-C", shQuote(getwd()), "-c", "core.safecrlf=false",
                         ..., "--", paths), stdout = TRUE)
    stopifnot(is.null(attr(x, "status")))
    x
  }
  files <- git("ls-files", "--others", "--exclude-standard")
  list(git("diff", "--no-ext-diff", "--binary", "HEAD"), git("diff", "--cached", "--binary"),
       files, lapply(files, function(f) readBin(f, "raw", file.size(f))))
}
check <- function() {
  before <- scope()
  on.exit(stopifnot(identical(before, scope())))
  actual <- tempfile("replay-")
  rc <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", file.path(root, "run.R"), shQuote(actual), args))
  stopifnot(rc == 0L)
  expected <- file.path(root, "evidence")
  files <- list.files(expected, pattern = "[.]csv$")
  stopifnot(length(files) > 0L, identical(files, list.files(actual)))
  changed <- character()
  for (f in files) {
    old <- readLines(file.path(expected, f))
    new <- readLines(file.path(actual, f))
    if (identical(old, new)) next
    changed <- c(changed, f)
    message(f, "\n- ", paste(setdiff(old, new), collapse = "\n- "),
            "\n+ ", paste(setdiff(new, old), collapse = "\n+ "))
  }
  if (length(changed)) stop("Evidence differs in ", paste(changed, collapse = ", "))
  if (length(args)) stop("The capture fault unexpectedly reproduced the record.")
  message("Reproduced the composition evidence.")
}
check()
