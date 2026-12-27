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
run <- function(gut = FALSE) {
  path <- tempfile()
  rc <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(file.path(here, "run.R")), shQuote(path), if (gut) "gut"))
  stopifnot(rc == 0L, identical(start, scope()))
  read.csv(file.path(path, "cases.csv"))
}
expected <- read.csv(file.path(here, "evidence", "cases.csv"))
got <- run()
if (!identical(got, expected)) stop(all.equal(got, expected))
stopifnot(all(got$installed == got$fork), all(got$bytes_and_blocks, na.rm = TRUE),
          all(got$ranges[!is.na(got$bytes_and_blocks)] > 0))
at <- function(label) got$installed[got$case == label]
stopifnot(identical(at("mixed prefixes"), at("physical order")),
          !identical(at("mixed prefixes"), at("last changed")))
broken <- run(TRUE)
changed <- which(got$fork != broken$fork)
print(got[changed, c("case", "mode")], row.names = FALSE)
stopifnot(identical(broken$installed, got$installed),
          identical(changed, which(broken$bytes_and_blocks == FALSE)),
          all(c("boundary", "slice") %in% got$mode[changed]),
          all(got$case[changed] != "one prefix"))
cat("Reproduced CSV, detected reversed first key and verified scope.\n")
