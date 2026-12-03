# Refusal cases of tests/testthat/test-fold-entry.R, recorded on the pin by
# capture.R. Each case builds its own snapshot under tempdir() with the
# pin's public API and makes the call the test makes.

# The 14-bar witness snapshot (A, B, C from 2021-01-04, the helper's wave
# rule), as `id`, at a fresh path.
witness_path <- function(id) {
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (0:13)
  px <- c(A = 30, B = 45, C = 12)
  bars <- do.call(rbind, lapply(names(px), function(i) {
    close <- px[[i]] * (1 + 0.05 * sin(1:14 + match(i, names(px))))
    open <- px[[i]] * (1 + 0.05 * cos(1:14 + match(i, names(px))))
    data.frame(instrument_id = i, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
  path <- tempfile(paste0(id, "-"), fileext = ".duckdb")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = id))
  path
}

hold_buy <- function(ctx, params) {
  target <- ctx$hold()
  target[["A"]] <- 2
  target
}

# Runs `f(snapshot, experiment)` on a fresh witness snapshot; a run or
# session the pin accepts is closed before the snapshot.
with_witness <- function(f, id = "lw_witness") {
  snapshot <- ledgr::ledgr_snapshot_open(witness_path(id), id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  out <- f(snapshot, ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                             cost_model = ledgr::ledgr_cost_zero()))
  if (inherits(out, "ledgr_backtest")) close(out)
  if (is.list(out) && is.list(out$test_runs)) lapply(out$test_runs, close)
  invisible(NULL)
}

cases <- list(
  unsupported_accounting_model = function() with_witness(function(snapshot, experiment) {
    ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))),
                       compiled_accounting_model = "futures_margin")
  }),
  run_id_empty = function() with_witness(function(snapshot, experiment) ledgr::ledgr_run(experiment, run_id = "")),
  params_not_list = function() with_witness(function(snapshot, experiment) {
    ledgr::ledgr_run(experiment, params = "bad", run_id = "bad-params")
  }),
  # One close raised by a raw UPDATE on a sealed snapshot before its first
  # open; the file sits at a fixed name under tempdir(), as in the test.
  snapshot_tampered = function() {
    built <- witness_path("lw_witness")
    path <- file.path(tempdir(), "fold-entry-tampered.duckdb")
    file.copy(built, path, overwrite = TRUE)
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
    DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE instrument_id = 'B' AND ts_utc = (SELECT MIN(ts_utc) FROM snapshot_bars)")
    DBI::dbDisconnect(con, shutdown = TRUE)
    snapshot <- ledgr::ledgr_snapshot_open(path, "lw_witness")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                          cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(experiment, run_id = "tampered"))
  }
)

# The retired run controls, each with a value and with NULL, at the
# experiment, run, sweep and walk-forward (argument and control) entries:
# retired_<key>_<entry>_<value|null>.
retired_values <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE, checkpoint_every = 10000L,
                       telemetry_stride = 1L)
retired_entries <- c("experiment", "run", "sweep", "walk_forward_argument", "walk_forward_control")
retired_case <- function(key, entry, form) {
  force(key); force(entry); force(form)
  function() with_witness(function(snapshot, base) {
    argument <- stats::setNames(list(if (form == "value") retired_values[[key]] else NULL), key)
    controlled <- base
    controlled$control <- argument
    grid <- ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L)))
    folds <- ledgr:::ledgr_fold_list(list(
      ledgr::ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z",
                        fold_seq = 1L)), constructor = list(type_id = "explicit"))
    walk <- function(experiment, ...) ledgr::ledgr_walk_forward(experiment, grid = grid, folds = folds,
      selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), ...)
    make <- function(...) ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                                  cost_model = ledgr::ledgr_cost_zero(), ...)
    switch(entry,
      experiment = do.call(make, argument),
      run = ledgr::ledgr_run(controlled, run_id = "retired"),
      sweep = ledgr::ledgr_sweep(controlled, grid),
      walk_forward_argument = do.call(walk, c(list(base), argument)),
      walk_forward_control = walk(controlled))
  })
}
for (key in names(retired_values)) for (entry in retired_entries) for (form in c("value", "null")) {
  cases[[sprintf("retired_%s_%s_%s", key, entry, form)]] <- retired_case(key, entry, form)
}
