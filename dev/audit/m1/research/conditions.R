library(ledgr)
x <- c(0, .02, -.01, .04, -.01, .03, -.01, .03)
p <- ledgr_return_panel(cbind(long=x, opposite=-x))
bad <- p
bad$candidate_ids <- rev(p$candidate_ids)
stopifnot(identical(p$panel_hash,bad$panel_hash))
funs <- list(ledgr_dsr, ledgr_min_track_record, ledgr_effective_trials,
  function(p) ledgr_k_ratio(p,252),function(p) ledgr_pbo(p,S=4))
for (f in funs) {
  good <- f(p)
  result <- tryCatch(f(bad),error=identity)
  stopifnot(inherits(result,"ledgr_invalid_return_panel"),inherits(result,"ledgr_invalid_args"))
}
for (d in list(ledgr_dsr(p),ledgr_min_track_record(p))) {
  for (v in list(NULL, rep(" ",2),c(NA_character_,NA_character_),matrix(rep(p$panel_hash,2)),
                 as.list(rep(p$panel_hash,2)), c(1,1),c(p$panel_hash,"other"))) {
    z <- d
    z$summary$panel_hash <- v
    result <- tryCatch(ledgr_objective_diagnostic_threshold(z,"status",d$summary$status[1]),error=identity)
    stopifnot(inherits(result,"ledgr_invalid_diagnostic_threshold"),inherits(result,"ledgr_invalid_args"))
  }
}
cat("both condition classes on 5 diagnostics and 14 malformed inputs\n")
