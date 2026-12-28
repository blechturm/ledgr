source("dev/spikes/terminal_publication/core.R")
inspect_view <- function(x, owner) {
  force(x)
  stopifnot(!any(vapply(x, is.environment, TRUE)))
  for (k in c("fl","dr","szr","rj","hd_recon","hd_nfill")) {
    same <- identical(tracemem(x[[k]]), tracemem(owner[[k]]))
    untracemem(x[[k]])
    cat(k, same, length(x[[k]]), "\n")
    stopifnot(same)
  }
  cat("n_done", x$n_done, "fills", x$nf, "view", length(x),
      "frame names", length(ls(owner, all.names = TRUE)), "\n")
}
observed <- build(substitute({
  globalenv()$inspect_view(V, environment(loop_publish))
  loop_publish()
}, list(V = view)))
s <- ledgr_snapshot_from_df(constant_bars(list(A = rep(10, 90))))
ex <- experiment(s, function(ctx, params) c(A = as.numeric(as.integer(substr(ctx$ts_utc,9,10)) %% 2)))
testthat::with_mocked_bindings({
  bt <- ledgr_run(ex)
  print(nrow(ledgr_results(bt,"fills")))
  close(bt)
  print(ledgr_sweep(ex, ledgr_grid_named(only = list(strategy = list())))$status)
}, ledgr_fold_envelope = observed, .package = "ledgr")
ledgr_snapshot_close(s)
