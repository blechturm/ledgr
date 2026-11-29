# LDG-3292 O8 (Cut 28 amendment_ws49d (5)-(7)): the product faults that show
# the new O8 witnesses can fail, in o6_translate.R's sites format, written to
# evidence/ldg3292/o8/sites_o8.csv for o6_mutate.R (suite_fault_run.R, and
# oracle_candidate.R for the point (b) witness). Each is bound over the
# installed function in the test process only. The first anchor is a
# continuation line inside a call, so its marker sits inside the argument.
#   zv_valued_prefix_reported  the completion reports the first pulse as fully
#                              valued (LTB-0568 must fail; the product's
#                              terminal-evidence check refuses it first)
#   zv_metrics_not_withheld    ledgr_compute_metrics stops withholding the
#                              window-dependent metrics of a prefix-only run
#                              (LTB-0568's own assertions must fail)
#   leg_error_replaced         the run's failure path raises a generic error
#                              instead of the original condition (LTB-0569)
#   leg_rollback_skipped       the durable sink runs the fold's writes without
#                              its transaction, so a failure keeps them (LTB-0569)
#
#   Rscript o8_sites.R --repo=<worktree> --commit=<sha> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
repo <- arg("repo"); commit <- arg("commit")
mk <- "base::assign(\".o6_reached\", TRUE, envir = .GlobalEnv)"
s <- function(mutation, file, fn, at, lines, where, marker = TRUE) data.frame(mutation = mutation, expect = "test", edit = 1L, old_file = "", old_fn = "",
  file = file, fn = fn, where = where, at = at, lines = paste(c(if (marker) mk, lines), collapse = "\n"), status = "reanchored", note = "amendment_ws49d",
  error = "", tables = "", stringsAsFactors = FALSE)
out <- rbind(
  s("zv_valued_prefix_reported", "R/fold-loop.R", "loop_publish",
    "        last_fully_valued_ts_utc = .POSIXct(last_fully_valued, tz = \"UTC\"), last_executed_ts_utc = .POSIXct(last_executed, tz = \"UTC\"))",
    paste0("        last_fully_valued_ts_utc = {", mk, "; .POSIXct(ts_num[[1L]], tz = \"UTC\")}, ",
           "last_executed_ts_utc = .POSIXct(last_executed, tz = \"UTC\"))"), "replace", marker = FALSE),
  s("zv_metrics_not_withheld", "R/backtest-results.R", "ledgr_compute_metrics",
    "  if (ledgr_summary_prefix_only(ledgr_backtest_completion_info(bt))) {", "  if (FALSE) {", "replace"),
  s("leg_error_replaced", "R/backtest-runner.R", "ledgr_run_fold_impl", "      rlang::cnd_signal(e)",
    "      rlang::abort(\"run failed\")", "replace"),
  s("leg_rollback_skipped", "R/output-handler.R", "ledgr_output_sink_duckdb", "    result <- DBI::dbWithTransaction(",
    "    result <- (function(con, code) code)(", "replace"))
edit_env <- new.env()
sys.source(file.path(repo, "dev/lean_core/parity/loop_edits.R"), envir = edit_env)
for (k in seq_len(nrow(out))) {
  x <- system2("git", c("-C", repo, "show", paste0(commit, ":", out$file[[k]])), stdout = TRUE)
  r <- edit_env$lean_fn_range(x, out$fn[[k]])
  hits <- sum(x[r[[1L]]:r[[2L]]] == out$at[[k]])
  if (hits != 1L) { out$status[[k]] <- "anchor_missing"; out$note[[k]] <- sprintf("anchor matches %d times", hits) }
}
utils::write.csv(out, arg("out"), row.names = FALSE)
print(out[, c("mutation", "status", "note")])
