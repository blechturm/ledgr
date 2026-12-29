# Usage: Rscript --vanilla pin_identity_replay_restart.R <current-lib> <recipes> <records> <fresh-out>
# Admission/refusal experiments only. No replacement ambient switch or namespace hook.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L, !dir.exists(a[[4L]]), startsWith(a[[4L]], "E:/ledgr-tmp/pin-port-all/"))
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"),
  paste0(normalizePath(a[[1L]], winslash = "/"), "/ledgr")))
dir.create(a[[4L]], recursive = TRUE)
ns <- as.environment("package:ledgr")
defs <- c("s3_dates", "s4_at", "s4_iso", "s4_bars", "s4_closes", "s5_strategy")
for (file in c("loop_workloads_slice3.R", "loop_workloads_slice4.R", "loop_workloads_slice5.R"))
  for (expr in parse(file.path(a[[2L]], "dev/lean_core/parity", file), keep.source = FALSE))
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && is.symbol(expr[[2L]]) && as.character(expr[[2L]]) %in% defs) eval(expr)
rows <- list()
recorded_rows <- list()
record <- function(id, arm, step, expr) {
  e <- tryCatch({ force(expr); NULL }, error = identity)
  rows[[length(rows) + 1L]] <<- data.frame(workload = id, arm = arm, step = step,
    class = if (is.null(e)) "none" else class(e)[[1L]], message = if (is.null(e)) "completed" else conditionMessage(e))
  e
}
replace_options <- function(x) {
  if (!is.call(x)) return(x)
  if (identical(x[[1L]], as.name("getOption"))) return(if (x[[2L]] == "ledgr.s5_fail") quote(params$fail) else quote(params$replay))
  for (j in seq_along(x)) if (!identical(x[[j]], quote(expr = ))) x[j] <- list(replace_options(x[[j]]))
  x
}
for (id in c("s5_restart_opening", "s5_restart_plain")) {
  recorded <- readRDS(file.path(a[[3L]], "gate", paste0(id, ".rds")))
  for (path in names(recorded)) {
    t <- recorded[[path]]
    recorded_rows[[length(recorded_rows) + 1L]] <- list(workload = id, path = path,
      status = t$runs$status, conditions = t$run_conditions,
      ledger_rows = NROW(t$ledger_events), fills_rows = NROW(t$fills), equity_rows = NROW(t$equity_curve))
  }
  s <- ledgr_snapshot_from_df(s4_bars(s4_closes()), instruments_df = data.frame(instrument_id = c("A", "B", "C")),
    price_basis = "split_adjusted", db_path = file.path(a[[4L]], paste0(id, ".duckdb")), snapshot_id = id)
  opening <- if (id == "s5_restart_opening") ledgr_opening(cash = 1e4, positions = c(A = 3, B = 1), cost_basis = c(A = 30, B = 44)) else ledgr_opening(cash = 1e4)
  f <- s5_strategy()
  record(id, "literal", "admission", ledgr_experiment(s, f, opening = opening, cost_model = ledgr_cost_zero()))
  # The existing port moves both option reads to params. Show that keeping
  # the flag constant repeats the failure, while changing it conflicts.
  body(f) <- replace_options(body(f))
  e <- ledgr_experiment(s, f, opening = opening, cost_model = ledgr_cost_zero())
  rid <- paste0("s5-", id)
  for (step in c("first", "same_params")) record(id, "parameter_port", step,
    close(ledgr_run(e, params = list(fail = TRUE, replay = NULL), run_id = rid, seed = 21L)))
  record(id, "parameter_port", "changed_params",
    close(ledgr_run(e, params = list(fail = NULL, replay = NULL), run_id = rid, seed = 21L)))
  info <- ledgr_run_info(s, rid)
  stopifnot(identical(info$status, "FAILED"), identical(info$params, list(fail = TRUE, replay = NULL)))
  ledgr_snapshot_close(s)
}
write.csv(do.call(rbind, rows), file.path(a[[4L]], "restart_checks.csv"), row.names = FALSE)
jsonlite::write_json(recorded_rows, file.path(a[[4L]], "recorded_restart.json"),
  dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
print(do.call(rbind, rows)[c("workload", "arm", "step", "class")], row.names = FALSE)
