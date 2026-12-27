# On-demand adaptation of dev/lean_core/parity/stage_state.R. No test gate.
source("dev/audit/m1/common.R")
expr <- as.list(body(ledgr:::ledgr_fold_envelope_plain))[-1L]
lhs <- function(x) if (is.call(x) && identical(x[[1]], quote(`<-`))) if (is.symbol(x[[2]])) as.character(x[[2]]) else "" else ""
names(expr) <- vapply(expr, lhs, "")
fn <- Filter(function(x) is.call(x) && identical(x[[1]], quote(`<-`)) &&
               is.call(x[[3]]) && identical(x[[3]][[1]], quote(`function`)), expr)
vars <- c("execution","output_handler", setdiff(grep("^[[:alpha:]_][[:alnum:]_]*$", names(expr), value = TRUE), names(fn)))
globals <- lapply(fn, function(x) codetools::findGlobals(eval(x[[3]])))
root <- function(x) if (is.symbol(x)) as.character(x) else root(x[[2]])
writes <- function(x) {
  if (!is.call(x)) return(NULL)
  head <- if (identical(x[[1]], quote(`<<-`))) root(x[[2]])
  c(head, unlist(lapply(as.list(x)[-1], writes)))
}
walk <- function(n) {
  todo <- n
  while (length(next_names <- setdiff(intersect(unlist(globals[todo]), names(fn)), todo)))
    todo <- c(todo, next_names)
  todo
}
for (n in c("p1_value","p2_decide","p3_plan","p4_apply","p5_commit","e_advance","loop_publish")) {
  deps <- walk(n)
  # codetools treats local replacement bases as assigned locals.
  cat(n, "via", deps[-1], "\n  referenced", intersect(unlist(globals[deps]), vars),
      "\n  superassigned", unique(unlist(lapply(fn[deps], writes))), "\n")
}
