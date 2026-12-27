source("dev/audit/m1/common.R")
stopifnot(!ledgr:::.ledgr_debug)
ns <- asNamespace("ledgr")
original <- as.list(body(ledgr:::ledgr_fold_envelope_plain))
index <- function(name) which(vapply(original, function(x)
  is.call(x) && identical(x[[1]], quote(`<-`)) && identical(x[[2]], as.name(name)), TRUE))
terminal <- index("loop_publish"):(index("loop_start") - 1L)
# Only record columns used by publication, no live environments.
fields <- strsplit(paste("bound fl full_run ids last_executed last_fully_valued n_pulse",
  "pulses_posix run_id status stop_reason can_encode dr hd_all_explicit hd_fill_start",
  "hd_has_recon hd_intent hd_nfill hd_recon hd_sizing hd_stop_detail keep_fn n",
  "pulse_cols rj szr ts_num hd_nrej hd_pre n_done nd nf nrj nsz"), " ")[[1]]
view <- as.call(c(list(quote(list)), setNames(lapply(fields, as.name), fields),
  list(bars = quote(list(close = bars$close)),
       facts_state = quote(list(nb = facts_state$nb, blocks = facts_state$blocks,
         cx = facts_state$cx, cxi = facts_state$cxi, mv = facts_state$mv, nmv = facts_state$nmv)),
       marks_state = quote(list(state = if (!is.null(marks_state$state)) TRUE,
         affected = marks_state$affected, xr = marks_state$xr, nx = marks_state$nx)))))
# Preserve the package compiler, hashed wrapper and lexical parent. Only the
# last call in run_loop changes. Supply helpers from outside the pulse frame.
build <- function(expr, remove = FALSE) {
  parts <- original
  i <- index("run_loop")
  loop <- parts[[i]][[3]][[3]]
  stopifnot(identical(loop[[length(loop)-1L]], quote(loop_publish())))
  loop[[length(loop)-1L]] <- expr
  parts[[i]][[3]][[3]] <- loop
  if (remove) parts <- parts[-terminal]
  code <- ledgr:::ledgr_fold_envelope_compile(as.call(parts))
  f <- function(execution, output_handler)
    eval(code, new.env(hash = TRUE, parent = environment()))
  environment(f) <- list2env(list(code = code), parent = ns)
  compiler::cmpfun(f)
}
