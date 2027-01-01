args <- commandArgs(TRUE)
if (!length(args) || !identical(args[[1L]], "--release")) {
  stop("Release-only cases require the explicit --release flag.")
}
script <- dirname(normalizePath(sub("^--file=", "", grep(
  "^--file=", commandArgs(FALSE), value = TRUE
)[[1L]]), winslash = "/"))
if (length(args) >= 2L && identical(args[[2L]], "terminal")) {
  # Single-arm terminal-outcome fixture (LDG-2961).
  if (!(length(args) == 4L ||
        (length(args) == 5L && args[[5L]] %in% c("--accept", "--review-pending")))) {
    stop("Usage: run_release.R --release terminal <repo> <out> [--accept | --review-pending]")
  }
  source(file.path(script, "terminal_build.R"), local = TRUE)
  repo <- terminal_path(args[[3L]])
  terminal_build(repo, script, args[[4L]])
  status <- system2(file.path(R.home("bin"), "Rscript"), c(
    "--vanilla", shQuote(file.path(script, "terminal_release.R")), "--release",
    shQuote(args[-(1:2)])
  ))
  quit(status = status)
}
suite <- file.path(script, "run_suite.R")
status <- system2(file.path(R.home("bin"), "Rscript"), c(
  shQuote(suite), shQuote(args[-1L]), "release", "--release"
))
quit(status = status)
