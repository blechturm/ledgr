# Shared test helper for the static remapped rows (LDG-3280 README F11,
# "The helpers after the switch"; LDG-3286 row R201).
#
# ledgr_test_candidate_source(name): the source of the one function named
# `name` in the package's R/ (through ledgr_test_source_root(), so it works
# under R CMD check), defined at top level or nested (the fold stages are
# closures inside the envelope), deparsed without comments as deparse() of
# the function would give it. A missing or doubly defined name is an error.
ledgr_test_candidate_source <- function(name, dir = file.path(ledgr_test_source_root(), "R")) {
  hits <- character()
  find <- function(e) {
    if (!is.call(e)) return(invisible(NULL))
    if (identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name(name)) &&
        is.call(e[[3L]]) && identical(e[[3L]][[1L]], as.name("function"))) {
      hits <<- c(hits, paste(deparse(e[[3L]], width.cutoff = 500L), collapse = "\n"))
    }
    args <- as.list(e)[-1L]
    for (k in seq_along(args)) if (!identical(args[[k]], quote(expr = ))) find(args[[k]])
    invisible(NULL)
  }
  for (f in list.files(dir, pattern = "[.]R$", full.names = TRUE)) {
    for (e in parse(f, keep.source = FALSE)) find(e)
  }
  if (length(hits) != 1L) {
    stop("ledgr_test_candidate_source: ", name, " is defined ", length(hits), " times", call. = FALSE)
  }
  hits
}
