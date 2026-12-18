# Stage 1 input only. Run against an installed ledgr, not pkgload.
# Rscript --vanilla probe.R <installed-library>
main <- function() {
  a <- commandArgs(TRUE)
  stopifnot(length(a) == 1L)
  suppressPackageStartupMessages(library(ledgr, lib.loc = a[[1L]]))
  days <- as.Date("2024-01-05") + 0:3
  ts <- as.POSIXct(paste(days, "23:59:59"), tz = "UTC")
  sessions <- ledgr_facts_sessions(data.frame(
    session_date = days, status = "open",
    session_open = "00:00:00", session_close = "23:59:59"
  ), venue_id = "DEMO_UTC", knowledge = "assume_effective", timezone = "UTC")
  make <- function(id, price, path) {
    ledgr_snapshot_from_df(data.frame(
      instrument_id = id, ts_utc = ts,
      open = price, high = price, low = price, close = price
    ), db_path = path, snapshot_id = "precision", facts = ledgr_facts(sessions),
    instruments_df = data.frame(instrument_id = id, tick_size = 0.01),
    price_basis = "split_adjusted")
  }
  captures_error <- function(e) paste(class(e)[1L], conditionMessage(e), sep = ": ")
  tiny <- tryCatch(make("MICRO", 4e-9, tempfile(fileext = ".duckdb")), error = captures_error)
  if (inherits(tiny, "ledgr_snapshot")) {
    on.exit(ledgr_snapshot_close(tiny), add = TRUE)
    price <- tryCatch({
      ctx <- ledgr_pulse_snapshot(tiny, universe = "MICRO", ts_utc = ts[[1L]])
      format(unname(ctx$close[[1L]]), digits = 17)
    }, error = captures_error)
  } else price <- tiny
  path <- tempfile(fileext = ".duckdb")
  snap <- make("EXPENSIVE", 64000.003, path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  weighted <- function(ctx, params) {
    list(targets = ledgr_target_rebalance(ctx, weights = params$weights))
  }
  raw <- function(ctx, params) list(targets = params$targets)
  setup <- function(fn) ledgr_experiment(
    snap, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
    metric_context = ledgr_metric_crypto()
  )
  w <- ledgr_run(setup(weighted), params = list(weights = c(EXPENSIVE = 1)), run_id = "weighted")
  on.exit(close(w), add = TRUE, after = FALSE)
  r <- ledgr_run(setup(raw), params = list(targets = c(EXPENSIVE = 0.01)), run_id = "raw")
  on.exit(close(r), add = TRUE, after = FALSE)
  f <- ledgr_results(r, "fills")
  reopened <- ledgr_run_open(snap, "raw")
  on.exit(close(reopened), add = TRUE, after = FALSE)
  cat("R", as.character(getRversion()), "DuckDB", as.character(packageVersion("duckdb")), "\n")
  cat("tiny_import_close:", price, "\n")
  cat("weighted_fills:", nrow(ledgr_results(w, "fills")), "\n")
  cat("raw_fills:", nrow(f), "\n")
  cat("raw_fill_quantity:", f$qty, "\n")
  cat("raw_fill_price:", format(f$price, digits = 17), "\n")
  cat("reopen_fills_identical:", identical(ledgr_results(reopened, "fills"), f), "\n")
}
main()
