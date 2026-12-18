# Cut 44, LDG-3347: a store written by one build, opened by another.
#
#   Rscript store_refusal_probe.R <library> write <new store path>
#   Rscript store_refusal_probe.R <library> open <store path>
#
# `write` seals a small snapshot and commits one run. `open` opens the
# snapshot and the run and prints what happened: the values, or the class
# chain of the refusal.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, a[[2L]] %in% c("write", "open"))
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[1L]], winslash = "/"))))
cat("build identity rule", ledgr:::ledgr_identity_rule_version, "\n")
if (identical(a[[2L]], "write")) {
  stopifnot(!file.exists(a[[3L]]))
  dir.create(dirname(a[[3L]]), recursive = TRUE, showWarnings = FALSE)
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    open = 10:13, high = 10:13, low = 10:13, close = 10:13, volume = 1000)
  snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "probe", db_path = a[[3L]])
  exp <- ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1), opening = ledgr_opening(1000),
    cost_model = ledgr_cost_zero())
  close(ledgr_run(exp, run_id = "probe-run"))
  ledgr_snapshot_close(snapshot)
  cat("WROTE store with one sealed snapshot and one run\n")
} else {
  attempt <- function(label, code) {
    out <- tryCatch(code(), error = function(e) e)
    if (inherits(out, "error")) {
      cat(label, "REFUSED:", paste(class(out), collapse = "/"), "\n")
      NULL
    } else {
      cat(label, "OPENED\n")
      out
    }
  }
  snapshot <- attempt("snapshot", function() ledgr_snapshot_open(a[[3L]], "probe"))
  if (!is.null(snapshot)) {
    bt <- attempt("run", function() ledgr_run_open(snapshot, "probe-run"))
    if (!is.null(bt)) close(bt)
    ledgr_snapshot_close(snapshot)
  }
}
