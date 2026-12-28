Sys.setenv(TMPDIR = "C:/Users/maxth/ledgr-wt/ws3-ws9-env/tmp")
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../../.."))
scope <- function() {
  dirs <- file.path(root, c("R", "src", "tests", "man", "inst/design"))
  paths <- c(file.path(root, c("DESCRIPTION", "NAMESPACE")),
             list.files(dirs, recursive = TRUE, full.names = TRUE, all.files = TRUE))
  file.info(paths, extra_cols = FALSE)[c("size", "mtime")]
}
before <- scope()
compare <- function(build, gut = FALSE) {
  scratch <- tempfile(tmpdir = Sys.getenv("TMPDIR"))
  stopifnot(dir.create(scratch))
  on.exit(unlink(scratch, recursive = TRUE))
  status <- system2("C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe",
                    c("--vanilla", shQuote(file.path(here, "probe.R")), build,
                      shQuote(scratch), if (gut) "gut"))
  stopifnot(status == 0L)
  files <- list.files(here, paste0("-", build, "[.]csv$"))
  stopifnot(length(files) > 0L, identical(files, list.files(scratch)))
  for (f in files) {
    old <- readLines(file.path(here, f))
    new <- readLines(file.path(scratch, f))
    if (gut && startsWith(f, "settings-")) {
      hit <- grep("default_order='DESC'", old, fixed = TRUE)
      stopifnot(length(hit) == 1L, identical(which(old != new), hit),
                endsWith(old[hit], ",TRUE"), endsWith(new[hit], ",FALSE"))
      cat("Gut diff, removed ASC\n-", old[hit], "\n+", new[hit], "\n")
    } else stopifnot(identical(old, new))
  }
}
compare("v0.2.2")
compare("4bbd890d")
compare("4bbd890d", gut = TRUE)
stopifnot(identical(before, scope()))
cat("Recorded observations reproduced, including the defects. Scope unchanged.\n")
