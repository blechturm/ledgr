# Usage: Rscript --vanilla pin_check_restart.R <current-lib> <checkout> <records> <fresh-out>
# Reuse the public port and the test helper's caller-scoped fault trigger.
task_args <- commandArgs(TRUE)
stopifnot(length(task_args) == 4L, !dir.exists(task_args[[4L]]),
  startsWith(task_args[[4L]], "E:/ledgr-tmp/pin-port-all/"))
task_entry <- getwd()
task_support <- file.path(task_args[[2L]], "dev/audit/ws3_ws9/parity")
for (expr in parse(file.path(task_support, "pin_port_all.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("for")) && identical(expr[[2L]], as.name("id"))) break
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("a"))) next
  a <- c(task_args, "s5_restart_opening,s5_restart_plain")
  eval(expr, globalenv())
}
# The full port and this targeted comparison use the same helper extraction.
strategy <- pin_restart_strategy()
rows <- statuses <- comparisons <- list()
for (id in c("s5_restart_opening", "s5_restart_plain")) {
  snapshot <- ledgr_snapshot_from_df(s4_bars(s4_closes()),
    instruments_df = data.frame(instrument_id = c("A", "B", "C")), price_basis = "split_adjusted",
    db_path = file.path(out_dir, paste0(id, ".duckdb")), snapshot_id = id)
  opening <- if (id == "s5_restart_opening") ledgr_opening(cash = 1e4,
    positions = c(A = 3, B = 1), cost_basis = c(A = 30, B = 44)) else ledgr_opening(cash = 1e4)
  experiment <- ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero())
  rid <- paste0("s5-", id)
  oracle <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  current <- list()
  for (path in c("attempt1", "run")) {
    state$issues <- list()
    call <- function() collect_open(snapshot, snapshot$db_path, rid, experiment, params = list(), seed = 21L)
    value <- if (path == "attempt1") withRestarts(call(), ledgr.s5_fail = identity) else call()
    current[[path]] <- value$run
    info <- ledgr_run_info(snapshot, rid)
    statuses[[length(statuses) + 1L]] <- data.frame(workload = id, path = path,
      recorded = oracle[[path]]$runs$status, current = info$status,
      equal = identical(as.character(oracle[[path]]$runs$status), as.character(info$status)),
      params_unchanged = identical(info$params, list()), seed = 21L, run_id = rid)
    for (tab in union(names(oracle[[path]]), names(value$run))) {
      comparisons[[length(comparisons) + 1L]] <- compare_table(paste(id, path, sep = "/"), tab,
        oracle[[path]][[tab]], value$run[[tab]])
    }
  }
  saveRDS(current, file.path(out_dir, paste0(id, "_current.rds")))
  ledgr_snapshot_close(snapshot)
}
cmp <- do.call(rbind, comparisons)
for (n in names(cmp)) if (is.character(cmp[[n]])) cmp[[n]] <- safe_text(cmp[[n]])
write.csv(cmp, file.path(out_dir, "restart_comparisons.csv"), row.names = FALSE)
write.csv(do.call(rbind, statuses), file.path(out_dir, "restart_status.csv"), row.names = FALSE)
print(do.call(rbind, statuses), row.names = FALSE)
print(as.data.frame(table(cmp$status)), row.names = FALSE)
setwd(task_entry)
on.exit_cleanup()
