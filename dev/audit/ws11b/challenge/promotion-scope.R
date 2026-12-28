# Run after the original probe against its disposable store. The scoped
# reader below is a local control. The unmodified export removes its gate.
.libPaths(c('E:/ledgr-tmp/ws11b/lib', .libPaths()))
library(ledgr)
args <- commandArgs(TRUE)
stopifnot(file.copy(args[[1L]], args[[2L]], overwrite = FALSE))
s <- ledgr_snapshot_open(args[[2L]], 'one', verify = TRUE)
s2 <- ledgr_snapshot_open(args[[2L]], 'two', verify = TRUE)
experiment <- function(s) ledgr_experiment(s, function(ctx, params) c(AAA = 1),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
ex <- experiment(s)
ex2 <- experiment(s2)
scoped_read <- function(exp, id) {
  opened <- ledgr:::ledgr_run_store_open(exp$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened))
  run <- ledgr:::ledgr_run_store_fetch(opened$con, include_archived = TRUE,
    run_id = enc2utf8(id), snapshot_id = exp$snapshot$snapshot_id)
  if (nrow(run) != 1L) rlang::abort('Run not found', class = 'ledgr_run_not_found')
  ledgr:::ledgr_fetch_promotion_context(opened$con, id)
}
attempt <- function(x) tryCatch(x, error = identity)
result <- function(x) if (is.null(x)) 'NULL' else class(x)[[1L]]
row <- function(label, exp, id) {
  data.frame(case = label, unscoped_control = result(attempt(ledgr_run_promotion_context(exp, id))),
             scoped_model = result(attempt(scoped_read(exp, id))),
             info = result(attempt(ledgr_run_info(exp$snapshot, id)$promotion_context)))
}
cases <- rbind(row('direct', ex, 'direct'), row('promoted', ex, 'promoted'),
               row('audit insert failed', ex, 'audit-failed'), row('unknown', ex, 'no-such-run'),
               row('foreign snapshot', ex, 'other-snapshot'), row('original snapshot', ex2, 'other-snapshot'),
               row('orphan', ex2, 'ghost'))
stopifnot(identical(cases$scoped_model, cases$info),
          identical(cases$unscoped_control[4:5], c('NULL', 'ledgr_promotion_context')),
          all(cases$scoped_model[4:5] == 'ledgr_run_not_found'))
bt <- ledgr_run_open(s, 'promoted')
stopifnot(identical(scoped_read(ex, 'promoted'), ledgr_promotion_context(bt)),
          identical(scoped_read(ex, 'promoted'), ledgr_run_info(s, 'promoted')$promotion_context))
close(bt)

con <- ledgr:::get_connection(s)
audit <- DBI::dbGetQuery(con, "SELECT * FROM run_promotion_context WHERE run_id = 'promoted'")
invisible(DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = 'broken' WHERE run_id = 'promoted'"))
cases <- rbind(cases, row('incompatible audit version', ex, 'promoted'))
invisible(DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = ?, source_binding = 'invalid' WHERE run_id = 'promoted'",
                          params = list(audit$promotion_context_version)))
cases <- rbind(cases, row('malformed current-version audit binding', ex, 'promoted'))
invisible(DBI::dbExecute(con, "UPDATE run_promotion_context SET source_binding = ? WHERE run_id = 'promoted'", params = list(audit$source_binding)))
invisible(DBI::dbExecute(con, "UPDATE runs SET feature_set_hash = 'invalid' WHERE run_id = 'promoted'"))
cases <- rbind(cases, row('intact audit; unrelated run-info integrity refusal', ex, 'promoted'))
stopifnot(cases$scoped_model[8L] == 'ledgr_invalid_store',
          cases$scoped_model[9L] == 'ledgr_parameter_evidence_invalid',
          cases$scoped_model[10L] == 'ledgr_promotion_context', cases$info[10L] == 'ledgr_invalid_run')
ledgr_snapshot_close(s2)
ledgr_snapshot_close(s)
write.csv(cases, args[[3L]], row.names = FALSE)
