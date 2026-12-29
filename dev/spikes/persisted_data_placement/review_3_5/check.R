args <- commandArgs(TRUE)
stopifnot(length(args) == 2L)
lib <- normalizePath(args[1], mustWork = TRUE)
tmp <- normalizePath(args[2], mustWork = TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../../.."))
scope <- function() {
  dirs <- file.path(root, c("R", "src", "tests", "man", "inst/design"))
  paths <- c(file.path(root, c("DESCRIPTION", "NAMESPACE")),
             list.files(dirs, recursive = TRUE, full.names = TRUE, all.files = TRUE))
  file.info(paths, extra_cols = FALSE)[c("size", "mtime")]
}
before <- scope()
compare <- function(gut) {
  scratch <- tempfile(tmpdir = tmp)
  stopifnot(dir.create(scratch))
  on.exit(unlink(scratch, recursive = TRUE))
  Sys.setenv(TMPDIR = tmp)
  status <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(file.path(here, "probe.R")), shQuote(lib), shQuote(tmp),
      shQuote(scratch), if (gut) "gut"))
  stopifnot(status == 0L)
  files <- list.files(here, "[.]csv$")
  stopifnot(length(files) > 0L, identical(files, list.files(scratch)))
  for (f in files) {
    old <- readLines(file.path(here, f))
    new <- readLines(file.path(scratch, f))
    if (gut && f == "transaction.csv") {
      hit <- grep("interleaved", old, fixed = TRUE)
      stopifnot(length(hit) == 1L, identical(which(old != new), hit),
                endsWith(old[hit], ",9,TRUE"), endsWith(new[hit], ",18,FALSE"))
      cat("Gut diff, removed byte equality\n-", old[hit], "\n+", new[hit], "\n")
    } else stopifnot(identical(old, new))
  }
}
compare(FALSE)
compare(TRUE)
stopifnot(identical(before, scope()))
cat("Reproduced recorded observations and gut. Scope unchanged.\n")
