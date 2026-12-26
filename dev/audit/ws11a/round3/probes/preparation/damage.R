# Integrity witness on a WRITABLE COPY: remove/insert run_features rows and
# show what status + config + rows can and cannot tell apart.
# Usage: Rscript --vanilla damage.R <db_path>
suppressPackageStartupMessages({ library(ledgr); library(DBI) })
Sys.setenv(TZ = "UTC")
db <- commandArgs(TRUE)[1]
copy <- sub("\\.duckdb$", paste0("_damaged_", format(Sys.time(), "%H%M%S"), ".duckdb"), db)
stopifnot(file.copy(db, copy))
con <- dbConnect(duckdb::duckdb(dbdir = copy))
dbExecute(con, "DELETE FROM run_features WHERE run_id IN ('b_done_feat', 'd_failed_fold_feat', 'e_incomplete_feat')")
dbExecute(con, "INSERT INTO run_features VALUES ('a_done_nofeat', 'ghost', 'native', 'bounded', ['close'], 'eligible')")
dbDisconnect(con, shutdown = TRUE)
for (sid in c("main", "sess")) {
  s <- ledgr_snapshot_open(copy, sid)
  for (id in intersect(as.data.frame(ledgr_run_list(s))$run_id,
                       c("a_done_nofeat", "b_done_feat", "d_failed_fold_feat", "f1_failed_prep_ind", "e_incomplete_feat"))) {
    for (fn in c("ledgr_run_info", "ledgr_run_open")) {
      r <- tryCatch({ x <- get(fn)(s, id); if (inherits(x, "ledgr_backtest")) close(x); "ok" },
                    error = function(e) paste0("ERROR [", paste(head(class(e), 2), collapse = "/"), "] ", conditionMessage(e)))
      cat(sprintf("%-20s %-15s %s\n", id, fn, substr(r, 1, 150)))
    }
  }
  ledgr_snapshot_close(s)
}
con <- dbConnect(duckdb::duckdb(dbdir = copy, read_only = TRUE))
cat("\nAfter damage, the two FAILED runs side by side (status, error_msg, rows, telemetry):\n")
print(dbGetQuery(con, "SELECT r.run_id, r.status, substr(r.error_msg, 1, 40) AS error_msg,
  (SELECT count(*) FROM run_features f WHERE f.run_id = r.run_id) AS n_rf, t.status AS telemetry
  FROM runs r LEFT JOIN run_telemetry t USING (run_id)
  WHERE r.run_id IN ('d_failed_fold_feat', 'f1_failed_prep_ind', 'f2_failed_sched_feat')"))
dbDisconnect(con, shutdown = TRUE)
