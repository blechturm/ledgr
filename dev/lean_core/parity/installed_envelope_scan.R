# The hashed-frame witness's static six-call scan (Cut 20 decision 5, close
# review rounds 1-4), shared by hashed_frame_witness.R and
# installed_envelope_probe.R. It flags every mention of the six names at a
# body's top level, called or not: a symbol (a string call head parses as
# one) or the name after any pkg:: or pkg:::, anywhere in the expression,
# call heads included. Only the formals and body of a function the body
# defines (a `function` or pkg::`function` call) are skipped. Lookups by
# string (do.call("sys.call"), get("sys.call")()) stay outside the static
# scan (decision 3's stated limit).
forbidden <- c("missing", "sys.call", "sys.function", "match.call", "nargs", "parent.frame")
is_namespaced <- function(x) is.call(x) && length(x) == 3L && is.symbol(x[[1L]]) && as.character(x[[1L]]) %in% c("::", ":::")
scan_body <- function(x) {
  if (is.symbol(x)) return(if (as.character(x) %in% forbidden) as.character(x) else character())
  if (!is.call(x)) return(character())
  if (is_namespaced(x)) return(if (as.character(x[[3L]]) %in% forbidden) as.character(x[[3L]]) else character())
  h <- x[[1L]]
  if (identical(h, as.name("function")) || (is_namespaced(h) && identical(as.character(h[[3L]]), "function")))
    return(character())
  unlist(lapply(as.list(x), scan_body), use.names = FALSE)
}
