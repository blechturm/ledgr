Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
input <- commandArgs(TRUE)
stopifnot(length(input) == 4L)

# Both original scripts take the installed library and destination as args.
# Keep the committed case inventory and the close review's EOF convention.
commandArgs <- function(trailingOnly = FALSE) {
  if (trailingOnly) input[1:2] else base::commandArgs()
}
writeLines <- function(text, con = stdout(), sep = "\n", useBytes = FALSE) {
  if (is.character(con) && identical(dirname(con), input[[2L]])) {
    text <- head(text, -1L)
  }
  base::writeLines(text, con, sep, useBytes)
}
capture_source <- function(path) {
  for (expr in parse(path, encoding = "UTF-8")) {
    eval(expr, .GlobalEnv)
    if (is.call(expr) && identical(expr[[1L]], quote(`<-`)) &&
        identical(expr[[2L]], quote(capture_prints))) {
      capture_prints <<- local({
        original <- capture_prints
        function(group, cases) {
          original(group, cases[names(cases) != "History with an over-width combination shared by both rows"])
        }
      })
    }
  }
}
capture_source(input[[3L]])
capture_source(input[[4L]])
