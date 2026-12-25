# Current-package observations only. Run in a fresh Rscript process.
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
cat(R.version.string, "\n")
for (pkg in c("ledgr", "duckdb", "yyjsonr")) cat(pkg, as.character(packageVersion(pkg)), "\n")

observe <- function(ex, s, id, weights) {
  bt <- ledgr_run(ex, params = list(weights = weights), run_id = id)
  on.exit(close(bt))
  info <- ledgr_run_info(s, id)
  fills <- ledgr_results(bt, "fills")
  equity <- ledgr_results(bt, "equity")
  list(params = info$strategy_params_json, param_hash = info$strategy_params_hash,
       config_hash = info$config_hash, qty = fills$qty, final = tail(equity$equity, 1L))
}

probe <- function() {
  px <- c(10, 11, 12, 13, 14)
  days <- as.Date("2025-01-01") + 0:4
  bars <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(days, tz = "UTC") + 16 * 3600,
                     open = px, high = px, low = px, close = px, volume = 100)
  s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "shape", price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  check_pair <- function(label, rule, a, b) {
    cat("\n", label, "\n", sep = "")
    ex <- ledgr_experiment(s, rule, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
    id <- paste0(label, "-a")
    first <- observe(ex, s, id, a)
    other <- observe(ex, s, paste0(label, "-b"), b)
    cat("Recorded A", first$params, "B", other$params, "\n")
    cat("Same parameter hash", identical(first$param_hash, other$param_hash),
        "same config hash", identical(first$config_hash, other$config_hash), "\n")
    show <- function(tag, result) cat(tag, "qty", result$qty, "equity", result$final, "\n")
    show("Fresh A", first)
    show("Fresh B", other)
    show("A under A", observe(ex, s, id, a))
    repeated <- tryCatch(observe(ex, s, id, b), error = identity)
    if (inherits(repeated, "error")) cat("B under A refused", class(repeated)[1L], "\n")
    else show("B under A", repeated)
  }
  check_pair("order", function(ctx, params) {
    target <- ctx$flat()
    target[] <- params$weights[[1L]]
    target
  }, c(front = 1, back = 2), c(back = 2, front = 1))
  check_pair("type", function(ctx, params) {
    target <- ctx$flat()
    target[] <- if (is.list(params$weights)) 2 else 1
    target
  }, c(1, 2), list(1, 2))
}
probe()
