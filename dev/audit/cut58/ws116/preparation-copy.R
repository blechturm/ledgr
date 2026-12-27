.libPaths(c("C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))

# Run "make" with normal dependencies and "read" in a fresh process. For "read",
# supply a library containing ledgr's loading dependencies, with TTR absent.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(3L, 4L), args[[1L]] %in% c("make", "read"))
mode <- args[[1L]]
tree <- args[[2L]]
scratch <- args[[3L]]
if (identical(mode, "read")) {
  stopifnot(length(args) == 4L)
  .libPaths(c(args[[4L]], .Library), include.site = FALSE)
  stopifnot(!length(find.package("TTR", quiet = TRUE)))
}
pkgload::load_all(tree, export_all = TRUE, compile = FALSE)
source_path <- file.path(scratch, "preparation.duckdb")
copy_path <- file.path(scratch, "preparation-copy.duckdb")

if (identical(mode, "make")) {
  run <- function() {
    stopifnot(!file.exists(source_path), !file.exists(copy_path))
    ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11
    price <- as.numeric(10:21)
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = price,
      high = price + 1, low = price - 1, close = price, volume = 100)
    snapshot <- ledgr_snapshot_from_df(bars, db_path = source_path, snapshot_id = "copy-demo")
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    make_exp <- function(features) {
      ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = features,
        opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
    }
    close(ledgr_run(make_exp(list()), run_id = "empty"))
    feature <- ledgr_ind_ttr("BBands", input = "close", output = "up", n = 4L)
    close(ledgr_run(make_exp(list(feature)), run_id = "present"))
    bad <- ledgr_indicator("bad", fn = function(window) stop("probe preparation failure"),
      requires_bars = 1L)
    err <- tryCatch(ledgr_run(make_exp(list(bad)), run_id = "unavailable"), error = identity)
    stopifnot(inherits(err, "error"), grepl("probe preparation failure", conditionMessage(err), fixed = TRUE))
    saveRDS(as.character(utils::packageVersion("TTR")), file.path(scratch, "ttr-version.rds"))
  }
  run()
  stopifnot(file.copy(source_path, copy_path))
} else {
  stopifnot(!"TTR" %in% loadedNamespaces())
  before <- tools::md5sum(copy_path)
  snapshot <- ledgr_snapshot_open(copy_path, "copy-demo", verify = TRUE)
  empty <- ledgr_run_preparation(snapshot, "empty")
  unavailable <- tryCatch(ledgr_run_preparation(snapshot, "unavailable"), error = identity)
  present <- ledgr_run_preparation(snapshot, "present")
  stopifnot(
    nrow(empty) == 0L, identical(attr(empty, "status"), "DONE"),
    is.character(empty$provider_version),
    inherits(unavailable, "ledgr_run_preparation_unavailable"),
    identical(unavailable$status, "FAILED"),
    identical(attr(present, "status"), "DONE"),
    identical(present$feature_id, "ttr_bbands_4_up"),
    identical(present$kind, "verified_adapter"),
    identical(present$output, "up"),
    identical(present$params[[1L]]$args$n, 4L),
    identical(present$provider_version, readRDS(file.path(scratch, "ttr-version.rds"))),
    is.null(snapshot$.state$con),
    !"TTR" %in% loadedNamespaces(),
    identical(tools::md5sum(copy_path), before)
  )
  cat("Empty DONE set:", nrow(empty), "rows\n")
  cat("FAILED read:", class(unavailable)[[1L]], "\n")
  cat("Present DONE set:", present$feature_id, present$kind, present$output,
      present$provider_version, "\n")
  cat("TTR installed: FALSE\nTTR loaded: FALSE\n")
  cat("Snapshot connection released: TRUE\nCopy md5 unchanged: TRUE\n")
}
