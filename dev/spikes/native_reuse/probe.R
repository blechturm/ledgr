# Public seam and current admission limits, without replacing the package.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
probe_seam <- function() {
  s <- make_book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- experiment(s)
  sw <- ledgr_sweep(ex, sample_grid(), seed = 12L, stop_on_error = TRUE)
  for (k in c("front", "back", "vector", "pair")) {
    p <- ledgr_candidate(sw, which = k)
    bt <- ledgr_run(ex, params = p$params, feature_params = p$feature_params,
                    seed = p$execution_seed, run_id = paste0("direct-", k))
    direct <- list(fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
    close(bt)
    z <- promoted(ex, p, paste0("live-", k))
    cat(k, deparse(p$params), p$execution_seed, tail(z$equity$equity, 1),
        "direct equal", identical(direct, z, num.eq = FALSE), "\n")
  }
  for (val in list(NA_real_, NA_integer_, character(), NULL, list(), as.Date("2024-01-01"))) {
    cat(deparse(val), tryCatch({
      bt <- ledgr_run(ex, params = list(weights = 1, extra = val), run_id = tempfile(pattern = "extra-") |> basename())
      close(bt)
      "accepted"
    }, error = function(e) class(e)[1]), "\n")
  }
}
probe_seam()
