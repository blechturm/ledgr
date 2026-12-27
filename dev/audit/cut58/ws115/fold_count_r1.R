# F5 (WS115 close review): the session list's grouped fold count, before and
# after restricting it to the snapshot's sessions. Synthetic DuckDB tables in
# the reviewer's shape: 2 sessions on A, 1,998 on B, 10 folds each.
# Usage: Rscript fold_count_r1.R <output.txt>
out_file <- commandArgs(TRUE)[[1]]
unlink(out_file)
.libPaths(c("C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))
con <- DBI::dbConnect(duckdb::duckdb())
on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
DBI::dbExecute(con, "CREATE TABLE walk_forward_sessions AS
  SELECT lpad(CAST(i AS VARCHAR), 64, '0') AS session_id, IF(i IN (1, 2000), 'A', 'B') AS snapshot_hash,
    CURRENT_TIMESTAMP::TIMESTAMP AS created_at_utc FROM range(1, 2001) t(i)")
DBI::dbExecute(con, "CREATE TABLE walk_forward_folds AS
  SELECT s.session_id, f.fold_seq FROM walk_forward_sessions s CROSS JOIN range(10) f(fold_seq)
  WHERE s.session_id <> lpad('2000', 64, '0')")
queries <- list(
  round0 = paste(
    "SELECT s.*, COALESCE(f.n_folds, 0) AS n_folds FROM walk_forward_sessions s",
    "LEFT JOIN (SELECT session_id, COUNT(*) AS n_folds FROM walk_forward_folds",
    "GROUP BY session_id) f ON f.session_id = s.session_id",
    "WHERE s.snapshot_hash = ? ORDER BY s.created_at_utc DESC, s.session_id DESC"),
  round1 = paste(
    "SELECT s.*, COALESCE(f.n_folds, 0) AS n_folds FROM walk_forward_sessions s",
    "LEFT JOIN (SELECT session_id, COUNT(*) AS n_folds FROM walk_forward_folds",
    "WHERE session_id IN (SELECT session_id FROM walk_forward_sessions WHERE snapshot_hash = ?)",
    "GROUP BY session_id) f ON f.session_id = s.session_id",
    "WHERE s.snapshot_hash = ? ORDER BY s.created_at_utc DESC, s.session_id DESC"))
params <- list(round0 = list("A"), round1 = list("A", "A"))
for (k in names(queries)) {
  res <- DBI::dbGetQuery(con, queries[[k]], params = params[[k]])
  plan <- DBI::dbGetQuery(con, paste("EXPLAIN ANALYZE", queries[[k]]), params = params[[k]])$explain_value
  cat(sprintf("==== %s: n_folds for A = %s\n", k, paste(res$n_folds, collapse = ", ")), file = out_file, append = TRUE)
  cat(plan, "\n", sep = "", file = out_file, append = TRUE)
}
cat("written", out_file, "\n")
