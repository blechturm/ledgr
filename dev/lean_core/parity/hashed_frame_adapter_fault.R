# The adapter's deliberate fault (Cut 20, cut review R1; rehosted on the
# installed package at the switch by LDG-3292), sourced by
# hashed_frame_adapter.R for its fault modes. It compiles a copy of the
# installed plain body, in the package's compile form, with one change in the
# compiled code only: the fold's equity record claims one row more than it
# holds (n = n_eq + 1L). With debug on, the retained equity-carrier assertion
# (ledgr_carrier_new, LR-17) refuses it; with debug off it does not run.
# (The pre-switch fault, `.safety_state` "RED" in the lean context, was
# caught by the lean-versus-pin context comparison, which the switch
# deleted.)
adapter_fault_signal <- "Invalid internal equity: `n` is not a used-row count within the capacity."
adapter_faulty_code <- function(ns) {
  old <- str2lang(paste("equity <- list(ts = eq$ts[seq_len(n_eq)], cash = eq$cash[seq_len(n_eq)],",
    "positions_value = eq$positions_value[seq_len(n_eq)], realized_pnl = eq$realized_pnl[seq_len(n_eq)],",
    "cost_basis = eq$cost_basis[seq_len(n_eq)], n = n_eq)"))
  new <- old
  new[[3L]]$n <- quote(n_eq + 1L)
  hits <- 0L
  edit <- function(x) {
    if (identical(x, old)) { hits <<- hits + 1L; return(new) }
    if (is.call(x)) for (k in seq_along(x)) {
      if (is.null(x[[k]]) || (is.symbol(x[[k]]) && !nzchar(as.character(x[[k]])))) next
      x[[k]] <- edit(x[[k]])
    }
    x
  }
  b <- edit(body(ns$ledgr_fold_envelope_plain))
  if (hits != 1L) stop("adapter fault: the equity record was found ", hits, " times", call. = FALSE)
  if (exists("ledgr_fold_envelope_compile", envir = ns, inherits = FALSE)) ns$ledgr_fold_envelope_compile(b)
  else compiler::compile(b, env = environment(ns$ledgr_fold_envelope_plain))
}
