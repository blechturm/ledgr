# Rscript --vanilla dev/spikes/strategy_helpers/probe.R <new-evidence-directory>
# An installed ledgr and mirai must be visible to child processes via R_LIBS.
run_probe <- function(out, scripts = "dev/spikes/strategy_helpers") {
  stopifnot(!file.exists(out))
  dir.create(out, recursive = TRUE)
  out <- normalizePath(out, winslash = "/")
  work <- tempfile("helper-study-")
  dir.create(work)
  work <- normalizePath(work, winslash = "/")
  root <- file.path(work, "booktoolsprobe")
  dir.create(file.path(root, "R"), recursive = TRUE)
  writeLines(c("export(move_book)", "export(fit_blocks)"), file.path(root, "NAMESPACE"))
  source_file <- file.path(work, "research.R")
  stopifnot(file.copy(file.path(scripts, "research.R"), source_file))
  install <- function(version, code) {
    lib <- file.path(work, version)
    dir.create(lib)
    writeLines(c("Package: booktoolsprobe", "Title: Synthetic Research Functions",
                 paste("Version:", version), "Author: Probe", "Maintainer: Probe <probe@example.org>",
                 "Description: Synthetic functions for a local reproducibility exercise.",
                 "License: MIT", "Imports: stats"), file.path(root, "DESCRIPTION"))
    writeLines(code, file.path(root, "R", "research.R"))
    status <- system2(file.path(R.home("bin"), "R"),
                      c("CMD", "INSTALL", "--no-multiarch", "--no-docs", "--no-html",
                        "-l", shQuote(lib), shQuote(root)))
    stopifnot(status == 0L)
    lib
  }
  code <- readLines(source_file)
  old <- install("0.1.0", code)
  new <- install("0.1.1", sub("min(2,", "min(1,", code, fixed = TRUE))
  task <- function(stage, lib = NULL) {
    original <- Sys.getenv("R_LIBS")
    on.exit(Sys.setenv(R_LIBS = original))
    if (!is.null(lib)) Sys.setenv(R_LIBS = paste(lib, original, sep = .Platform$path.sep))
    status <- system2(file.path(R.home("bin"), "Rscript"),
                      c("--vanilla", shQuote(file.path(scripts, "session.R")),
                        stage, shQuote(work), shQuote(out)))
    stopifnot(status == 0L)
  }
  task("author", old)
  # No helper script in any recipient session. Each receives only the closed file.
  stopifnot(file.rename(source_file, file.path(work, "retired.txt")))
  task("absent")
  task("retry", new)
  task("same", old)
  task("changed", new)
  invisible(out)
}
if (sys.nframe() == 0L) {
  args <- commandArgs(TRUE)
  stopifnot(length(args) == 1L)
  run_probe(args[1])
}
