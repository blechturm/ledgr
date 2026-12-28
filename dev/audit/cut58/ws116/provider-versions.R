.libPaths(c("C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))

# Run each mode in a fresh process. For read, pass a duplicate of the
# runtime library with TTR absent, as in preparation-copy.R.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(3L, 4L), args[[1L]] %in% c("make", "read", "strategy"))
mode <- args[[1L]]
tree <- args[[2L]]
scratch <- args[[3L]]
if (identical(mode, "read")) {
  stopifnot(length(args) == 4L)
  .libPaths(c(args[[4L]], .Library), include.site = FALSE)
}
pkgload::load_all(tree, export_all = TRUE, compile = FALSE)
stopifnot(!"TTR" %in% loadedNamespaces())
copy_path <- file.path(scratch, "provider-versions-copy.duckdb")

if (identical(mode, "read")) {
  stopifnot(!length(find.package("TTR", quiet = TRUE)))
  before <- tools::md5sum(copy_path)
  snapshot <- ledgr_snapshot_open(copy_path, "provider-versions", verify = TRUE)
  elapsed <- system.time({
    versions <- ledgr_run_info(snapshot, "adapter")$dependency_versions
    extracted <- ledgr_run_strategy(snapshot, "adapter")
    prepared <- ledgr_run_preparation(snapshot, "adapter")
  })
  stopifnot(identical(versions, extracted$dependency_versions),
    identical(versions$providers$TTR$definition_ids, "ttr_sma_2"),
    identical(prepared$provider_attested, TRUE),
    identical(prepared$provider_version, versions$providers$TTR$version),
    !"TTR" %in% loadedNamespaces(), identical(tools::md5sum(copy_path), before))
  ledgr_snapshot_close(snapshot)
  cat("Copied store: version groups and preparation read, TTR absent, md5 unchanged\n")
  cat("Three readers elapsed seconds:", elapsed[["elapsed"]], "\n")
} else {
  stopifnot(length(find.package("TTR", quiet = TRUE)) == 1L)
  dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(scratch, paste0(mode, "-provider-versions.duckdb"))
  stopifnot(!file.exists(path))
  price <- 10 + seq_len(10L)
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:9,
    instrument_id = "AAA", open = price, high = price + 1, low = price - 1,
    close = price, volume = 100)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "provider-versions")
  experiment <- function(strategy, features = list()) {
    ledgr_experiment(snapshot, strategy, features = features,
      opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
  }
  if (identical(mode, "strategy")) {
    needs_ttr <- function(ctx, params) {
      ctx$flat() + 0 * TTR::SMA(1:2, n = 2L)[[2L]]
    }
    close(ledgr_run(experiment(needs_ttr), run_id = "strategy"))
    extracted <- ledgr_run_strategy(snapshot, "strategy")
    stopifnot("TTR" %in% loadedNamespaces(),
      identical(extracted$strategy_record$requirements$TTR, as.character(getNamespaceVersion("TTR"))),
      identical(extracted$dependency_versions$providers, list()))
    cat("Strategy-only TTR requirement: loaded and recorded under strategy requirements\n")
  } else {
    flat <- function(ctx, params) ctx$flat()
    plain <- experiment(flat)
    close(ledgr_run(plain, run_id = "plain"))
    extracted <- ledgr_run_strategy(snapshot, "plain")
    stopifnot(!"TTR" %in% loadedNamespaces(),
      !length(extracted$strategy_record$requirements),
      identical(extracted$dependency_versions$providers, list()))
    cat("No provider feature or strategy requirement: TTR installed, never loaded, providers empty\n")

    adapter <- ledgr_ind_ttr("SMA", "close", n = 2L)
    exp <- experiment(flat, list(adapter))
    elapsed <- system.time(close(ledgr_run(exp, run_id = "adapter")))
    cat("Attested run elapsed seconds:", elapsed[["elapsed"]], "\n")

    installed <- utils::packageVersion
    failed <- testthat::with_mocked_bindings(
      tryCatch(ledgr_run(exp, run_id = "retry"), error = identity),
      packageVersion = function(pkg, ...) {
        if (identical(pkg, "TTR")) return(package_version("999.0.0"))
        installed(pkg, ...)
      }, .package = "utils")
    prior <- ledgr_run_info(snapshot, "retry")
    missing <- tryCatch(ledgr_run_preparation(snapshot, "retry"), error = identity)
    stopifnot(inherits(failed, "ledgr_indicator_provider_version_mismatch"),
      identical(prior$status, "FAILED"),
      identical(prior$dependency_versions$providers$TTR$version, "999.0.0"),
      inherits(missing, "ledgr_run_preparation_unavailable"))

    close(ledgr_run(exp, run_id = "retry"))
    prepared <- ledgr_run_preparation(snapshot, "retry")
    stopifnot(identical(ledgr_run_info(snapshot, "retry")$dependency_versions,
      prior$dependency_versions), identical(prepared$provider_attested, TRUE),
      identical(prepared$provider_version, as.character(installed("TTR"))))
    cat("Retry: registration kept simulated TTR 999.0.0, preparation records installed TTR",
      prepared$provider_version, "\n")
  }
  ledgr_snapshot_close(snapshot)
  if (identical(mode, "make")) stopifnot(file.copy(path, copy_path))
}
