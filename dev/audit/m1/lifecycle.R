source("dev/audit/m1/common.R")
s <- ledgr_snapshot_from_df(constant_bars(list(A = c(10,10,12,11))))
ex <- experiment(s, function(ctx, params) c(A = 2))
ns <- asNamespace("ledgr")
hits <- list()
hit <- function(name, calls) {
  path <- vapply(calls, function(x) as.character(x[[1]])[1], "")
  path <- grep("^ledgr_", path, value = TRUE)
  hits[[length(hits)+1L]] <<- c(name, paste(tail(path, 3), collapse = "/"))
}
keys <- c("database","snapshot_hash","store_assert_current","schema_validation_signature","schema_normalized_catalogue",
          "run_registration","run_config_read","run_completion_read","run_restart_nonterminal",
          "run_clear_attempt","diagnostic_initialize_run","diagnostic_summary_write",
          "snapshot_ensure_verified","prove_source","validate_execution_spec","fold_envelope",
          "recover_run","run_finalize","run_database","store_open","diagnostic_summary_collector")
for (k in keys) {
  nm <- paste0("ledgr_",k)
  suppressMessages(trace(nm, where = ns, print = FALSE,
    tracer = bquote(globalenv()$hit(.(k), sys.calls()))))
}
observe <- function(label, expr) {
  hits <<- list()
  out <- force(expr)
  m <- do.call(rbind, hits)
  cat(label, "\n")
  print(table(m[m[,1] %in% c("store_assert_current","snapshot_ensure_verified","database"),2]))
  if (inherits(out,"ledgr_backtest")) close(out)
  as.integer(table(factor(m[,1], levels = keys)))
}
run <- function(id) ledgr_run(ex, run_id = id)
inject <- function(id, before) {
  msg <- tryCatch({
    if (before) testthat::with_mocked_bindings(run(id),
      ledgr_fold_envelope = function(...) stop("pre-fold"), .package = "ledgr")
    else testthat::with_mocked_bindings(run(id),
      ledgr_run_finalize = function(...) stop("post-fold"), .package = "ledgr")
    NA_character_
  }, error = conditionMessage)
  stopifnot(msg == if (before) "pre-fold" else "post-fold", ledgr_run_info(s,id)$status == "FAILED")
}
fresh <- observe("fresh", run("one"))
done <- observe("terminal", run("one"))
inject("two", TRUE)
restart <- observe("restart", run("two"))
inject("three", FALSE)
recovery <- observe("recover", run("three"))
for (id in c("one","two","three")) {
  b <- ledgr_run_open(s,id)
  stopifnot(identical(ledgr_results(b,"equity")$equity, c(1000,1000,1004,1002)))
  close(b)
}
sweep <- observe("sweep", ledgr_sweep(ex, ledgr_grid_named(only = list(strategy = list()))))
print(data.frame(fresh, done, restart, recovery, sweep, row.names = keys))
ledgr_snapshot_close(s)
