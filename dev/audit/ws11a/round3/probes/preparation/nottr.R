# Copy test with a library that lacks TTR.
# Usage: R_LIBS=<lib-nottr> R_LIBS_USER=<lib-nottr> Rscript --vanilla nottr.R <db_path>
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
db <- commandArgs(TRUE)[1]
cat("TTR installed:", length(find.package("TTR", quiet = TRUE)) > 0, "\n")
copy <- sub("\\.duckdb$", paste0("_nottr_", format(Sys.time(), "%H%M%S"), ".duckdb"), db)
stopifnot(file.copy(db, copy))
m0 <- unname(tools::md5sum(copy))
for (sid in c("main", "sess")) {
  s <- ledgr_snapshot_open(copy, sid, verify = TRUE)
  ids <- intersect(as.data.frame(ledgr_run_list(s))$run_id,
                   c("c_done_ttr", "b2_done_sessions_feat", "b_done_feat", "f1_failed_prep_ind"))
  for (id in ids) {
    info <- tryCatch(ledgr_run_info(s, id), error = function(e) e)
    if (inherits(info, "error")) { cat(id, "run_info ERROR", class(info)[1], conditionMessage(info), "\n"); next }
    d <- info$config$features$defs
    cat(sprintf("%s [%s] run_info ok; defs: %s; TTR version in provenance: %s; ttr_version in def params: %s\n",
                id, info$status, paste(vapply(d, `[[`, "", "id"), collapse = ","),
                info$dependency_versions$TTR %||% "<none>",
                paste(vapply(d, function(x) x$params$ttr_version %||% "-", ""), collapse = ",")))
    if (info$status %in% c("DONE", "INCOMPLETE")) {
      bt <- tryCatch(ledgr_run_open(s, id), error = function(e) e)
      if (inherits(bt, "error")) cat("   run_open ERROR", class(bt)[1], conditionMessage(bt), "\n") else {
        cat("   run_open ok; bt$config defs:", length(bt$config$features$defs),
            "; equity rows:", nrow(ledgr_results(bt, "equity")), "\n")
        close(bt)
      }
    }
  }
  ledgr_snapshot_close(s)
}
cat("TTR loaded:", "TTR" %in% loadedNamespaces(), "\n")
cat("md5 unchanged after verify/info/open:", identical(m0, unname(tools::md5sum(copy))), "\n")
