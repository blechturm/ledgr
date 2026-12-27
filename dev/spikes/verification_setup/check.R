# Rerun public fixtures in scratch. No private inputs or timing runs.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../.."))
scope <- function() {
  dirs <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
  git <- function(...) {
    out <- system2("git", c("-C", shQuote(root), ..., "--", dirs), stdout = TRUE, stderr = FALSE)
    stopifnot(is.null(attr(out, "status")))
    out
  }
  # The accepted review and routing may already be pending in inst/design.
  # Compare content including untracked files, not just status letters.
  paths <- git("ls-files", "--others", "--exclude-standard")
  list(git("diff", "--no-ext-diff", "--binary", "HEAD"), git("diff", "--cached", "--binary"),
       paths, lapply(file.path(root, paths), function(p) readBin(p, "raw", n = file.size(p))))
}
cat("Installed ledgr", as.character(packageVersion("ledgr")), "and DuckDB",
    as.character(packageVersion("duckdb")), "on", R.version.string, "\n")
start <- scope()
dir <- tempfile()
stopifnot(dir.create(dir))
run <- function(script,...) {
  rc <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(file.path(here,paste0(script,".R"))), shQuote(dir), ...),
    stdout = FALSE)
  stopifnot(rc == 0L, identical(start, scope()))
}
compare <- function(name, filter = identity) {
  file <- paste0(name, ".csv")
  current <- read.csv(file.path(dir, file))
  expected <- filter(read.csv(file.path(here,"evidence",file)))
  if (!isTRUE(all.equal(current,expected,tolerance=1e-10))) stop(all.equal(current,expected))
  current
}
run("driver")
driver <- compare("driver_cases")
stopifnot(identical(driver$status, c("connected","refused_shared_home","refused_shared_home",
                                      "refused_read_only","refused_read_only","refused_read_only")))
run("noise")
cut57 <- function(x) {
  x <- x[!startsWith(x$label,"cut33_"),]
  rownames(x) <- NULL
  x
}
invisible(compare("pairs",cut57))
invisible(compare("noise",cut57))
run("run")
got <- compare("answers")
stopifnot(all(got$equal))
run("run","gut")
broken <- read.csv(file.path(dir, "answers.csv"))
changed <- which(got$value != broken$value)
print(got[changed,c("item","mode")],row.names=FALSE)
stopifnot(identical(changed,which(!broken$equal)),length(changed)==4L,
          all(broken$mode[changed]!="installed"),
          setequal(got$item[changed], c("status_mixed","status_reverse")))
cat("Public results and original Cut 57 pairs reproduced. Missing status grouping detected. Scope intact.\n")
