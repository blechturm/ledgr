# Run with Rscript --vanilla against an installed ledgr build.
# Only synthetic data and a new temporary DuckDB file are used.
library(ledgr)

probe <- function() {
  path <- tempfile(fileext = ".duckdb")
  strategy <- function(ctx, params) c(AAA = params$shares)
  inputs <- list(original = c(10, 11, 12), corrected = c(10, 13, 12),
                 extended = c(10, 13, 12, 14))
  run_case <- function(id, create = TRUE) {
    px <- inputs[[id]]
    bars <- data.frame(
      instrument_id = "AAA",
      ts_utc = as.POSIXct("2025-01-06 16:00:00", tz = "UTC") +
        (seq_along(px) - 1) * 86400,
      open = px, high = px, low = px, close = px, volume = 1000
    )
    if (create) {
      built <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = id)
      ledgr_snapshot_close(built)
    }
    s <- ledgr_snapshot_open(path, id, verify = TRUE)
    on.exit(ledgr_snapshot_close(s))
    exp <- ledgr_experiment(s, strategy, opening = ledgr_opening(1000),
                            cost_model = ledgr_cost_zero())
    run <- function(key) ledgr_run(exp, params = list(shares = 1), seed = 7L, run_id = key)
    if (id == "corrected") {
      conflict <- tryCatch(run("run_original"), error = identity)
      if (!inherits(conflict, "error")) close(conflict)
      stopifnot(inherits(conflict, "ledgr_run_hash_mismatch"))
      cat("Original run ID on corrected data:", class(conflict)[1], "\n")
    }
    key <- paste0("run_", id)
    bt <- run(key)
    on.exit(close(bt), add = TRUE, after = FALSE)
    equity <- ledgr_results(bt, "equity")$equity
    fills <- ledgr_results(bt, "fills")
    info <- ledgr_run_info(s, key)
    cat(id, "fill", fills$price, "equity", equity, "\n")
    list(snapshot = info$snapshot_hash, config = info$config_hash,
         source = info$strategy_source_hash, equity = equity)
  }
  runs <- lapply(names(inputs), run_case)
  again <- run_case("original", create = FALSE)
  stopifnot(identical(again, runs[[1]]))
  cat("Original preserved:", identical(again, runs[[1]]), "\n")
  for (field in c("snapshot", "config", "source")) {
    cat("Distinct", field, "hashes:", length(unique(vapply(runs, "[[", "", field))), "\n")
  }
}
probe()
