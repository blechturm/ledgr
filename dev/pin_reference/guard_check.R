# Checks the output guard of the two retained tools, natively (Windows) and
# with Unix normalizePath semantics simulated (input returned unchanged when
# the path does not exist; relative paths stay relative). Run from the
# checkout root. Writes nothing.
root <- normalizePath(".", winslash = "/")
src <- readLines("dev/test_cut/pin_refusals/capture.R", warn = FALSE)
a <- grep("^canonical_path <- function", src); b <- grep("^path_is_under <- function", src)
e <- b; while (!identical(src[[e]], "}")) e <- e + 1L
code <- paste(src[a:e], collapse = "\n")

make_env <- function(unix) {
  env <- new.env()
  if (unix) {
    env$normalizePath <- function(path, winslash = "/", mustWork = FALSE) {
      if (file.exists(path)) base::normalizePath(path, winslash = "/", mustWork = FALSE) else path
    }
    env$.Platform <- list(OS.type = "unix")
  }
  eval(parse(text = code), envir = env)
  env
}
cases <- list(
  list("ws53-missing/../tests/ws53-output", "tests", TRUE),
  list("ws53-missing/../dev/test_cut/pin_refusals/ws53-output", "dev/test_cut/pin_refusals", TRUE),
  list("a/b/../../tests/x", "tests", TRUE),
  list("./tests/./x", "tests", TRUE),
  list("tests/../tests/x", "tests", TRUE),
  list(file.path("..", basename(root), "tests", "q"), "tests", TRUE),
  list("dev/../tests", "tests", TRUE),
  list("ws53-missing/../R/x", "tests", FALSE),
  list("tests-not/x", "tests", FALSE),
  list(file.path(tempdir(), "out"), "tests", FALSE),
  list(file.path(tempdir(), "missing", "..", "out"), "dev/test_cut/pin_refusals", FALSE)
)
ok <- TRUE
for (unix in c(FALSE, TRUE)) {
  env <- make_env(unix)
  for (cs in cases) {
    got <- env$path_is_under(cs[[1]], file.path(root, cs[[2]]))
    if (!identical(got, cs[[3]])) ok <- FALSE
    cat(sprintf("%-5s %-60s under %-28s %s %s\n", if (unix) "unix" else "win", cs[[1]], cs[[2]], got,
                if (identical(got, cs[[3]])) "ok" else "WRONG"))
  }
}
if (!ok) stop("guard check failed")
cat("guard check passed\n")
