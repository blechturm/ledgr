source("dev/spikes/terminal_publication/core.R")
# Move the complete terminal cluster. Explicit value arguments are forced
# once by list construction. No closure over the fold, no second loop.
publisher <- function(records, output_handler) NULL
extract <- lapply(names(as.list(view))[-1], function(k)
  substitute(KEY <- records[[NAME]], list(KEY = as.name(k), NAME = k)))
body(publisher) <- as.call(c(list(quote(`{`)), extract, original[terminal], list(quote(loop_publish()))))
environment(publisher) <- ns
publisher <- compiler::cmpfun(publisher)
arm <- function(fork, timed = FALSE, gut = FALSE) {
  expr <- if (fork) substitute(publish(V, output_handler), list(V = view)) else quote(loop_publish())
  if (timed) expr <- substitute({
    t0 <- as.numeric(Sys.time())
    CALL
    globalenv()$record_elapsed(as.numeric(Sys.time()) - t0)
  }, list(CALL = expr))
  f <- build(expr, fork)
  if (fork) environment(f)$publish <- if (gut) function(...) NULL else publisher
  f
}
