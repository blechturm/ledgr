# Two fresh R processes, one installed library per process. See README.
library(ledgr)
args <- commandArgs(TRUE)
file <- args[[2L]]
if (args[[1L]] == "save") {
  stopifnot(startsWith(ledgr:::ledgr_feature_engine_version(), "e8677360"))
  a <- ledgr_ind_ttr("SMA", "close", n = 3)
  stale <- a
  stale$params$ttr_version <- "0.0.0"
  defs <- list(sma = a, stale = stale,
               macd = ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9),
               explicit = ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9,
                                        maType = "SMA", requires_bars = 34, history_class = "bounded"),
               excluded = ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9,
                                        maType = "SMA", requires_bars = 34, input_carry = "excluded"),
               custom = ledgr_ind_ttr("MACD", "close", "signal", nFast = 26, nSlow = 12, nSig = 9,
                                      maType = "SMA", requires_bars = 36),
               control = ledgr_ind_ttr("WMA", "close", n = 2),
               dpo = ledgr_ind_ttr("DPO", "close", n = 10, requires_bars = 10),
               sar = ledgr_ind_ttr("SAR", "hl", id = "sar", accel = c(.02, .2), requires_bars = 1),
               zig = ledgr_ind_ttr("ZigZag", "hl", change = 10, requires_bars = 1))
  saveRDS(defs, file)
} else {
  defs <- readRDS(file)
  refusal <- function(expr, expected) {
    e <- tryCatch(force(expr), error = identity)
    stopifnot(inherits(e, expected))
    message(class(e)[1L], " ", conditionMessage(e))
  }
  certify <- ledgr:::ledgr_feature_certify
  if (args[[1L]] == "absent") {
    stopifnot(!"TTR" %in% loadedNamespaces())
    .libPaths(.Library, include.site = FALSE)
    stopifnot(!requireNamespace("TTR", quietly = TRUE))
    missing <- "ledgr_missing_optional_dependency"
    refusal(certify(defs$sma), missing)
    refusal(ledgr_ind_ttr("SMA", "close", n = 3), missing)
    refusal(ledgr_ind_ttr_outputs("BBands", "close", n = 3), missing)
  } else {
    stopifnot(args[[1L]] == "read")
    stopifnot(identical(certify(defs$control)$certification, "catalogue"))
    stopifnot(identical(certify(defs$custom)$certification, "custom"))
    for (x in defs[c("sma", "macd", "explicit", "excluded")]) {
      old <- ledgr:::ledgr_precompute_feature_def_from_indicator(x)
      refusal(certify(old), "ledgr_indicator_history_contradiction")
      old$fingerprint <- ledgr:::ledgr_active_feature_fingerprint(old)
      refusal(certify(old), "ledgr_indicator_history_contradiction")
    }
    refusal(certify(defs$stale), "ledgr_indicator_provider_version_mismatch")
    for (x in defs[c("dpo", "sar", "zig")]) refusal(certify(x), "ledgr_invalid_args")
    # Sealed two-prefix witnesses are retained in the original probe.
    snap <- ledgr_snapshot_from_df(data.frame(
      instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:29,
      open = 101:130, high = 102:131, low = 100:129, close = 101:130, volume = 1000
    ), db_path = tempfile(fileext = ".duckdb"))
    tryCatch({
      for (x in defs[c("dpo", "sar", "zig")]) {
        exp <- ledgr_experiment(snap, function(ctx, params) stop("strategy entered"), features = list(x),
                                opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
        refusal(ledgr_run(exp, run_id = x$id), "ledgr_invalid_args")
      }
      stopifnot(identical(ledgr_run_list(snap)$status, rep("FAILED", 3L)))
    }, finally = ledgr_snapshot_close(snap))
  }
}
message(args[[1L]], " PASS")
