# Run from any directory with the focused installation on R_LIBS.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../.."))
scope <- function() {
  s <- system2("git", c("-C", shQuote(root), "status", "--porcelain", "--untracked-files=all", "--",
                        "R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design"), stdout = TRUE)
  stopifnot(is.null(attr(s, "status")), !length(s))
}
run <- function(gut) {
  path <- tempfile()
  Sys.setenv(GUT_BARS = gut)
  result <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(file.path(here, "run.R")), shQuote(path)))
  stopifnot(result == 0L)
  read.csv(file.path(path, "cases.csv"), stringsAsFactors = FALSE)
}
scope()
expected <- read.csv(file.path(here, "evidence", "cases.csv"), stringsAsFactors = FALSE)
got <- run(0)
stopifnot(identical(got, expected), all(got$expected == got$actual),
          all(got$blocks_equal, na.rm = TRUE), all(got$changed[got$case == "two owners"] > 0),
          !identical(got$expected[got$case == "two owners"], got$expected[got$case == "changed evidence"]))
broken <- run(1)
changed <- which(got$actual != broken$actual)
print(got[changed, c("case", "mode", "expected")], row.names = FALSE)
stopifnot(setequal(got$case[changed], c("first infinity", "last NaN")),
          all(got$mode[changed] == "fused"), all(grepl("^[0-9a-f]{64}$", broken$actual[changed])))
scope()
cat("Reproduced cases, detected missing numeric check and verified package scope.\n")
