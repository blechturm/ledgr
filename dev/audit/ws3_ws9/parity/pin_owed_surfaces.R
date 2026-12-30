# Usage: Rscript --vanilla pin_owed_surfaces.R <current-lib> <fresh-out>
# Or: Rscript --vanilla pin_owed_surfaces.R --unions <current-lib> <union-inputs.json> <fresh-out>
# Inspect exported surface definitions on the compared installed build. This
# records the unavailable full worker trace, not another candidate execution.
a <- commandArgs(TRUE)
if (length(a) == 4L && a[[1L]] == "--unions") {
  stopifnot(!dir.exists(a[[4L]]), startsWith(a[[4L]], "E:/ledgr-tmp/pin-port-all/"))
  .libPaths(c(normalizePath(a[[2L]], winslash = "/"), .libPaths()))
  stopifnot(startsWith(readLines(file.path(a[[2L]], "SOURCE_COMMIT.txt"))[[1L]], "40343f75"))
  input <- jsonlite::fromJSON(a[[3L]], simplifyVector = FALSE)
  # R/record-identity.R and R/precompute-features.R: the owned record rule,
  # applied to the original-grid preimages, never a reused port hash.
  result <- lapply(input, function(x) {
    if (!"fingerprints" %in% names(x) || is.null(x$fingerprints) ||
        any(vapply(x$fingerprints, function(f) !is.character(f) || length(f) != 1L || is.na(f), logical(1))))
      stop(structure(list(message = "Missing or invalid fingerprint input", call = NULL),
        class = c("pin_audit_fingerprint_input", "error", "condition")))
    fp <- as.character(unlist(x$fingerprints, use.names = FALSE))
    normalized <- sort(unique(unname(enc2utf8(fp))), method = "radix")
    h <- digest::digest(list("ledgr.feature_set", 1L, normalized), algo = "sha256",
      serialize = TRUE, serializeVersion = 2L, skip = "auto", raw = TRUE)
    regenerated <- paste(as.character(h), collapse = "")
    data.frame(workload = x$workload, path = x$path,
      fingerprints = jsonlite::toJSON(fp, auto_unbox = FALSE), regenerated = regenerated,
      expected = x$expected, equal = identical(regenerated, x$expected))
  })
  stopifnot(length(result) == 6L)
  dir.create(a[[4L]], recursive = TRUE)
  write.csv(do.call(rbind, result), file.path(a[[4L]], "union_checks.csv"), row.names = FALSE)
  stopifnot(all(vapply(result, function(x) x$equal, TRUE)))
  quit()
}
stopifnot(length(a) == 2L, !dir.exists(a[[2L]]), startsWith(a[[2L]], "E:/ledgr-tmp/pin-port-all/"))
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
dir.create(a[[2L]], recursive = TRUE)
exports <- getNamespaceExports("ledgr")
reader_names <- sort(exports[grepl("sweep|candidate|results|fills|trades|ledger|diagnostic|run_open", exports)])
signatures <- lapply(reader_names, function(name) {
  fn <- getExportedValue("ledgr", name)
  data.frame(export = name, formals = if (is.function(fn)) paste(names(formals(fn)), collapse = ",") else "<value>")
})
write.csv(do.call(rbind, signatures), file.path(a[[2L]], "reader_signatures.csv"), row.names = FALSE)
writeLines(capture.output(print(formals(ledgr_sweep_retention))), file.path(a[[2L]], "retention_formals.txt"))
writeLines(capture.output(print(ledgr_sweep_retention("completed", trades = "closed"))),
  file.path(a[[2L]], "retention_value.txt"))
# Exported reader bodies identify their public input/result routes. No
# unexported function is retrieved or called by this inspection.
for (name in intersect(c("ledgr_sweep_returns", "ledgr_sweep_trades", "ledgr_results", "ledgr_candidate", "ledgr_run_open"), exports))
  writeLines(deparse(getExportedValue("ledgr", name), width.cutoff = 100L), file.path(a[[2L]], paste0(name, ".txt")))
scope <- data.frame(workload = c("fe_bar_native", "fe_declared", "s5_workers_sizing", "s5_workers_missing", "witness_sweep_workers"),
  compared_full_worker_trace = FALSE,
  readable = "Candidate summaries; selected diagnostics; retained net equity/period returns; retained closed trades",
  unavailable = "Full two-worker candidate ledger/events, all fills and open FIFO lots, cash/position equity decomposition, and all-pulse decision/risk/sizing/valuation diagnostics including marks and holdings",
  pin_capture_scope = "Separate committed candidate witnesses, gated by recorded retained equity/closed trades; not actual worker observations",
  reason = "Sweeps do not commit candidate runs; retention has only returns and trades controls; run readers require a committed run")
write.csv(scope, file.path(a[[2L]], "worker_trace_scope.csv"), row.names = FALSE)
