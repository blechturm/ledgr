# Refusal cases of tests/testthat/test-fold-sweeps-and-walk-forward.R,
# recorded on the pin by capture.R: a sweep candidate promoted with an old or
# a missing seed-rule marker.

# Runs `f(experiment, candidate)` on a fresh 14-bar witness snapshot (A, B, C
# from 2021-01-04, the helper's wave rule) with candidate a of a two-candidate
# sweep (k = 1 and k = 2, master seed 17).
with_candidate <- function(f) {
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (0:13)
  px <- c(A = 30, B = 45, C = 12)
  bars <- do.call(rbind, lapply(names(px), function(i) {
    close <- px[[i]] * (1 + 0.05 * sin(1:14 + match(i, names(px))))
    open <- px[[i]] * (1 + 0.05 * cos(1:14 + match(i, names(px))))
    data.frame(instrument_id = i, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
  path <- tempfile("lw_witness-", fileext = ".duckdb")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "lw_witness"))
  snapshot <- ledgr::ledgr_snapshot_open(path, "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["A"]] <- params$k
    targets
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
                                        cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1)), b = list(strategy = list(k = 2))),
                              seed = 17L)
  out <- f(experiment, ledgr::ledgr_candidate(sweep, "a"))
  if (inherits(out, "ledgr_backtest")) close(out)
  invisible(NULL)
}

marker_case <- function(marker) {
  force(marker)
  function() with_candidate(function(experiment, candidate) {
    changed <- candidate
    changed$provenance["seed_contract"] <- list(if (marker == "old") "ledgr_seed_v1" else NULL)
    ledgr::ledgr_promote(experiment, changed, run_id = paste0("promoted-", marker))
  })
}

cases <- list(promote_marker_old = marker_case("old"), promote_marker_missing = marker_case("missing"))
