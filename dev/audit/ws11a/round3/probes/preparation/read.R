# Read preparation evidence from COPIES of a probe store.
# Usage: Rscript --vanilla read.R <db_path> <snapshot_ids comma-separated>
# DBI read-only on copy A; public API on copy B; md5 of both checked.
suppressPackageStartupMessages({ library(ledgr); library(DBI) })
Sys.setenv(TZ = "UTC")
options(width = 200)
args <- commandArgs(TRUE)
db <- args[1]; snaps <- strsplit(args[2], ",")[[1]]
stamp <- format(Sys.time(), "%H%M%S")
copy_a <- sub("\\.duckdb$", paste0("_copyA_", stamp, ".duckdb"), db)
copy_b <- sub("\\.duckdb$", paste0("_copyB_", stamp, ".duckdb"), db)
stopifnot(file.copy(db, copy_a), file.copy(db, copy_b))
md5 <- function(p) unname(tools::md5sum(p))
m_a <- md5(copy_a); m_b <- md5(copy_b)
cat("TTR loaded at start:", "TTR" %in% loadedNamespaces(), "\n")

con <- dbConnect(duckdb::duckdb(dbdir = copy_a, read_only = TRUE))
cat("\n== runs ==\n")
print(dbGetQuery(con, "SELECT run_id, status, substr(error_msg,1,70) AS error_msg, feature_set_hash IS NOT NULL AS has_fsh FROM runs ORDER BY created_at_utc"))
cat("\n== run_features ==\n")
rf <- dbGetQuery(con, "SELECT * FROM run_features ORDER BY run_id, feature_id")
rf$required_fields <- vapply(rf$required_fields, paste, "", collapse = "|")
print(rf)
cat("\n== per-run evidence counts ==\n")
print(dbGetQuery(con, "
  SELECT r.run_id, r.status,
    (SELECT count(*) FROM run_features f WHERE f.run_id = r.run_id) AS n_rf,
    (SELECT count(*) FROM run_completion c WHERE c.run_id = r.run_id) AS n_completion,
    (SELECT count(*) FROM ledger_events e WHERE e.run_id = r.run_id) AS n_events,
    (SELECT count(*) FROM equity_curve q WHERE q.run_id = r.run_id) AS n_equity,
    (SELECT count(*) FROM run_diagnostic_coverage d WHERE d.run_id = r.run_id) AS n_diag_cov,
    t.status AS telemetry_status, t.pulse_count AS tel_pulses
  FROM runs r LEFT JOIN run_telemetry t ON t.run_id = r.run_id ORDER BY r.created_at_utc"))
cat("\n== runs columns ==\n"); print(dbListFields(con, "runs"))
cat("\n== run_provenance ==\n")
print(dbGetQuery(con, "SELECT run_id, ledgr_version, R_version FROM run_provenance ORDER BY run_id"))
cat("\n== parameter owners for run records ==\n")
print(dbGetQuery(con, "SELECT parent_id, role, node_count FROM parameter_owners WHERE owner_kind = 'run_record' ORDER BY parent_id, role"))
dbDisconnect(con, shutdown = TRUE)

cat("\n== public API on copy B ==\n")
for (sid in snaps) {
  s <- ledgr_snapshot_open(copy_b, sid)
  ids <- as.data.frame(ledgr_run_list(s))$run_id
  for (id in ids) {
    info <- tryCatch(ledgr_run_info(s, id), error = function(e) e)
    if (inherits(info, "error")) { cat(id, "run_info ERROR", class(info)[1], conditionMessage(info), "\n"); next }
    defs <- info$config$features$defs
    cat(sprintf("\n-- %s [%s] declared defs: %d (enabled=%s)\n", id, info$status, length(defs),
                format(info$config$features$enabled)))
    for (d in defs) {
      cat("   id=", d$id, " fields=", paste(names(d), collapse = ","), "\n", sep = "")
      cat("     requires_bars=", d$requires_bars, " stable_after=", d$stable_after,
          " required_fields=", paste(d$required_fields, collapse = "|"),
          " history_class=", d$history_class %||% "<absent>",
          " input_carry=", d$input_carry %||% "<absent>", "\n", sep = "")
      cat("     params: ", paste(deparse(d$params, width.cutoff = 150L), collapse = " "), "\n", sep = "")
    }
    v <- info$dependency_versions
    cat("   dependency_versions names:", paste(names(v), collapse = ","), "\n")
    cat("   dependency_versions:", paste(deparse(v, width.cutoff = 200L), collapse = " "), "\n")
    cat("   info fields with 'feature':", paste(grep("feature", names(info), value = TRUE), collapse = ","), "\n")
    if (info$status %in% c("DONE", "INCOMPLETE")) {
      bt <- tryCatch(ledgr_run_open(s, id), error = function(e) e)
      if (inherits(bt, "error")) cat("   run_open ERROR", class(bt)[1], conditionMessage(bt), "\n") else {
        cat("   bt$config defs identical to info$config defs:",
            identical(unname(lapply(bt$config$features$defs, `[`, c("id", "params"))),
                      unname(lapply(defs, `[`, c("id", "params")))), "\n")
        close(bt)
      }
    }
  }
  ledgr_snapshot_close(s)
}
cat("\nTTR loaded at end:", "TTR" %in% loadedNamespaces(), "\n")
cat("md5 copy A unchanged:", identical(m_a, md5(copy_a)), "\n")
cat("md5 copy B unchanged:", identical(m_b, md5(copy_b)), "\n")
`%||%` <- function(a, b) if (is.null(a)) b else a
