# LDG-3292 item 6: the map of the registered faults routed to item 6
# (evidence/ldg3292/o6/faults.csv, route ITEM 6) to their rehosting, with the
# verdict per debug mode from registered_faults_d<0|1>.csv. Loads no ledgr.
#
#   Rscript i6_fault_map.R --evidence=<evidence/ldg3292/i6> --out=<csv>
#
# Every fault is rehosted on its own (i6_registered_faults.R) at its
# registered site; `same_as_control` names a controls_d*.csv control that
# runs exactly the same edit at the same site (only then), for reference.
local({
  argv <- commandArgs(TRUE)
  a <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("fm", list(ev = a("evidence"), out = a("out")), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
routed <- utils::read.csv(file.path(here, "evidence", "ldg3292", "o6", "faults.csv"), stringsAsFactors = FALSE)
routed <- routed[toupper(routed$verdict) == "ITEM 6", ]   # the column `verdict` carries the route marker
site <- c(write_in_loop = "p4_apply, after `last_executed <<- max(...)`: write_fill_events of the pulse's fills while pulses run",
  store_execute = "p4_apply (same anchor): DBI::dbExecute on a scratch store made in the envelope before the pulses",
  store_bind = "p4_apply (same anchor): DBI::dbBind of a statement prepared in the envelope before the pulses",
  store_query = "p4_apply (same anchor): DBI::dbGetQuery INSERT ... RETURNING on the scratch store",
  store_append = "p4_apply (same anchor): ledgr_store_append on the scratch store",
  hold_in_loop = "p5_commit, after `hd_has_recon[[i]] <<- TRUE`: loop_expand(1, 1, loop_layout(), state0$positions) on pulse 1",
  batch_fault = "loop_publish's tick: stop('lean witness: batch fault') once a ledger_events append completed",
  fault_before_append = "loop_publish's tick: stop('lean witness: early batch fault') at the first tick",
  expand_whole = "loop_publish: the range end `b <- max(a, findInterval(...))` replaced by `b <- lay$np`",
  expand_extra = "loop_publish, after `lay <- loop_layout()`: an extra whole-run loop_expand",
  nonfill_block_unsplit = "ledgr_facts_emit_ca: `e <- min(last, cur + bound - 1L)` replaced by `e <- last` (ledgr_test_mutate)",
  control_wrong_store_path = "p4_apply (same anchor): dbExecute with a dead dbBind; declares path rapi_bind (negative control)")
same <- c(expand_whole = "expand_whole", expand_extra = "expand_extra", nonfill_block_unsplit = "nonfill_block_unsplit")
r <- lapply(0:1, function(d) utils::read.csv(file.path(fm$ev, sprintf("registered_faults_d%d.csv", d)), stringsAsFactors = FALSE))
verdicts <- function(x, f) {
  y <- x[x$fault == f, ]
  paste(sprintf("%s b%d %s", y$workload, y$bound, y$verdict), collapse = "; ")
}
out <- do.call(rbind, lapply(routed$id, function(f) {
  y0 <- r[[1L]][r[[1L]]$fault == f, ]; y1 <- r[[2L]][r[[2L]]$fault == f, ]
  data.frame(fault = f, disposition = routed$disposition[routed$id == f], rehosting = "rehosted (i6_registered_faults.R)",
    registered_site = site[[f]], same_as_control = if (f %in% names(same)) same[[f]] else "",
    rows = nrow(y0), wanted = if (any(y0$wanted == "MISSED")) "MISSED (negative control)" else "CAUGHT",
    verdict_d0 = if (all(y0$ok)) "as wanted" else "NOT as wanted", verdict_d1 = if (all(y1$ok)) "as wanted" else "NOT as wanted",
    rows_d0 = verdicts(r[[1L]], f), rows_d1 = verdicts(r[[2L]], f),
    registration_d0 = paste(unique(y0$registration), collapse = " / "),
    outcome_d0 = paste(unique(sprintf("%s: runs %s, ledger rows kept %s, user condition %s \"%s\", first refused append %s",
      y0$workload, y0$runs_status, y0$ledger_rows_kept, y0$user_condition_class, substr(y0$user_condition_message, 1L, 80L),
      substr(y0$first_append_error, 1L, 110L))[y0$registration != "loop_parity.R / loop_variants.csv"]), collapse = "; "),
    stringsAsFactors = FALSE)
}))
utils::write.csv(out, fm$out, row.names = FALSE)
print(out[, c("fault", "rows", "wanted", "verdict_d0", "verdict_d1")], right = FALSE, row.names = FALSE)
