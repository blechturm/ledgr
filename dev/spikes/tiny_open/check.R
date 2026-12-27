# Rscript --vanilla check.R BASE_LIB INITIAL_LIB FIXED_LIB
# Rebuild only the two public fixtures. Rerun the worker in scratch with
# a hash counter, diff deterministic results and recompute retained timings.
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../.."))
scope <- function() {
  dirs <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(...) {
    out <- system2("git", c("-C", shQuote(root), ..., "--", dirs), stdout = TRUE, stderr = FALSE)
    stopifnot(is.null(attr(out, "status")))
    out
  }
  paths <- git("ls-files", "--others", "--exclude-standard")
  list(git("diff", "--no-ext-diff", "--binary", "HEAD"), git("diff", "--cached", "--binary"),
       paths, lapply(file.path(root, paths), function(p) readBin(p, "raw", n = file.size(p))))
}
start <- scope()
tmp <- tempfile()
stopifnot(dir.create(tmp))
run <- function(file, ...) {
  rc <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(c(file, ...))))
  stopifnot(rc == 0L)
}
record <- file.path(here, "evidence")
raw <- file.path(record, "opens.csv")
run(file.path(here, "analyse.R"), raw, tmp)
for (file in c("levels.csv", "changes.csv")) {
  stopifnot(identical(readLines(file.path(tmp, file)), readLines(file.path(record, file))))
}
x <- read.csv(raw)
for (i in 1:3) {
  arm <- c("base", "initial", "fixed")[i]
  folder <- file.path(tmp, if (i == 1) "old" else "new")
  if (i < 3) run(file.path(root, "dev/bench/cut57/build-public.R"), args[i], folder, "tiny")
  inputs <- file.path(folder, "inputs.csv")
  for (fixture in c("tiny_bars", "tiny_facts")) {
    file <- file.path(tmp, paste0(arm, fixture, ".csv"))
    run(file.path(here, "audit.R"), args[i], inputs, fixture, arm, "1", "1", file)
    fields <- c("fixture", "build", "call", "schema", "root")
    ref <- x[x$fixture == fixture & x$build == arm & x$block == 1L, fields]
    row.names(ref) <- NULL
    stopifnot(identical(ref, read.csv(file)[fields]))
  }
}
stopifnot(identical(start, scope()))
cat("Retained summaries, public replay, forced hashes and package scope match.\n")
