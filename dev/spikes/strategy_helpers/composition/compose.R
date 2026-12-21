# One seam for this explicit two-function graph. Embed expressions, never closures.
compose <- function(caller, pair, gut = FALSE) {
  literal <- function(f) call("function", formals(f), body(f))
  factory <- substitute(function() {
    limit_step <- LEAF
    ROOT
  }, list(LEAF = literal(pair$limit_step), ROOT = literal(pair$move_book)))
  bind <- call("<-", as.name("move_book"), as.call(list(factory)))
  # In scratch, remove only the lexical boundary around the shared call.
  if (gut) bind <- call("<-", as.name("move_book"), literal(pair$move_book))
  body(caller) <- as.call(append(as.list(body(caller)), list(bind), after = 1L))
  environment(caller) <- baseenv()
  caller
}
