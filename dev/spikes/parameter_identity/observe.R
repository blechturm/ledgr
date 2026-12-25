# A fresh process instruments only the first strategy admission, in memory.
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
steps <- as.list(body(get("ledgr_run_experiment", ns)))
at <- which(vapply(steps, identical, logical(1), quote(params_info <- ledgr_strategy_params_info(params))))
stopifnot(length(at) == 1L)
seen <- new.env(parent = emptyenv())
suppressMessages(trace("ledgr_run_experiment", where = ns, at = at + 1L,
  tracer = quote(assign("input", params_info$value, envir = get("seen", .GlobalEnv))), print = FALSE))

snapshot <- function() {
  px <- c(10, 11, 12, 13, 14)
  days <- as.Date("2025-01-01") + 0:4
  bars <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(days, tz = "UTC") + 16 * 3600,
                     open = px, high = px, low = px, close = px, volume = 100)
  ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "shape", price_basis = "split_adjusted")
}
observe <- function(ex, id, params) {
  seen$input <- NULL
  bt <- ledgr_run(ex, params = params, run_id = id, seed = 12L)
  on.exit(close(bt))
  stopifnot(is.list(seen$input), identical(bt$run_id, id))
  list(value = seen$input, fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
