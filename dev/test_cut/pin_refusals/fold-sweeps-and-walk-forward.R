# Refusal cases of tests/testthat/test-fold-sweeps-and-walk-forward.R,
# recorded on the pin by capture.R: candidate a of the tested surface sweep
# (LTB-0622) promoted with an old or a missing seed-rule marker.

# The 14-bar witness snapshot (A, B, C from 2021-01-04, the helper's wave rule)
# as lw_witness at a fresh path under tempdir().
witness_path <- function() {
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
  path
}

# The surface witness's experiment (the pin's lw_surface_exp(), as
# ledgr_test_references$surface_seeded in helper-shared-fixtures.R): two SMA
# features, 5,000 cash, zero cost, a declared portfolio state.
surface_experiment <- function(snapshot) {
  kept <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    lw_digest <- function(...) {
      parts <- vapply(list(...), function(x) {
        if (inherits(x, "POSIXct")) x <- as.numeric(x)
        v <- if (is.double(x)) sprintf("%.17g", x) else as.character(x)
        paste(names(x), v, sep = "=", collapse = ",")
      }, character(1L))
      paste(parts, collapse = ";")
    }
    i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2021-01-04")) + 1L
    if (i == 1L) kept$first <- ctx
    reads <- lw_digest(
      ctx$open, ctx$high, ctx$low, ctx$close, ctx$volume, ctx$position, ctx$held, ctx$member, ctx$buyable,
      ctx$holding_value, ctx$entry_price, ctx$entry_at, ctx$exit_at, ctx$bars_since_entry, ctx$bars_since_exit,
      ctx$fast, ctx[["sma_5"]], ctx$cash, ctx$equity, ctx$flat(), ctx$flat(2), ctx$state$n, ctx$state$tag,
      draw = stats::runif(1L), seed = if (is.null(ctx$pulse_seed)) NA_real_ else ctx$pulse_seed)
    reads <- paste(reads, paste(names(ctx), collapse = ","), paste(ctx$universe, collapse = ","),
                   paste(utils::capture.output(str(ctx)), collapse = "|"), sep = "#")
    if (i >= 6L) reads <- paste(reads, lw_digest(kept$first$close, kept$first$slow, kept$first$entry_at), sep = "#")
    targets <- ctx$hold()
    targets[["A"]] <- (i %% 3L) + (params$k %||% 1)
    targets[["B"]] <- if (i %% 4L == 0L) 0 else 2
    targets[["C"]] <- floor(10 * stats::runif(1L))
    tag <- if (i %% 5L == 0L) NA_character_ else paste0("t", i)
    switch(as.character(i %% 6L),
      "0" = targets,
      "1" = ledgr::ledgr_target(targets),
      "2" = list(targets = targets, state_update = list(n = i, tag = tag), intent_reason = reads),
      "3" = ledgr::ledgr_strategy_result(targets, n = i, tag = tag, intent_reason = reads),
      "4" = ledgr::ledgr_strategy_result(targets, n = i, intent_reason = "patch n only"),
      "5" = if (i == 11L) ledgr::ledgr_strategy_result(targets, reset_state = TRUE) else
        ledgr::ledgr_strategy_result(targets, n = i, tag = NA_character_))
  }
  ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(
      fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_3", n = 3L),
      slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "sma_5", n = 5L)),
    opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero(),
    portfolio_state = list(n = 0L, tag = "start"))
}

# Runs `f(experiment, candidate)` with candidate a of the surface sweep as
# the test makes it: the caller seeds 8 under the default kinds, then a sweep
# over k = 1 and k = 2 with master seed 17, completed returns and closed
# trades retained.
with_candidate <- function(f) {
  snapshot <- ledgr::ledgr_snapshot_open(witness_path(), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- surface_experiment(snapshot)
  set.seed(8L, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  sweep <- ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1)), b = list(strategy = list(k = 2))),
    seed = 17L, retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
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
