# Exercise the saved stochastic route on the same calendar on both worker counts.
library(ledgr)
stopifnot(isTRUE(ledgr:::.ledgr_debug))
prices <- c(10:13, rep(14, 4), 15, 14.75, 16, 17)
bars <- data.frame(instrument_id = "A",
  ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (seq_along(prices) - 1),
  open = prices, high = prices, low = prices, close = prices, volume = 100)
make <- function(s) ledgr_experiment(s, function(ctx, params) {
  draw <- withr::with_seed(ctx$pulse_seed, sample.int(3L, 1L))
  c(A = if (isTRUE(ctx$average[["A"]] > 0)) draw + params$qty else 0)
}, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
g <- ledgr_grid_named(one = list(strategy = list(qty = 2L), feature = list(n = 2L)),
                      two = list(strategy = list(qty = 2L), feature = list(n = 3L)))
rows <- function(bt) {
  lapply(c("equity", "fills", "diagnostics"), function(table) {
    values <- as.data.frame(ledgr_results(bt, table))
    values[setdiff(names(values), c("run_id", "event_id"))]
  })
}
exercise <- function(workers) {
  db <- tempfile(fileext = ".duckdb")
  s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
    db_path = db, price_basis = "split_adjusted")
  sw <- ledgr_sweep(make(s), g, workers = workers, seed = 42L,
                    retain = ledgr_sweep_retention(returns = "completed"))
  stopifnot(all(sw$status == "DONE"))
  ledgr_sweep_save(sw, s, sweep_id = "draw")
  ledgr_snapshot_close(s)
  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(db, copy))
  h <- ledgr_snapshot_open(copy, verify = TRUE)
  on.exit(ledgr_snapshot_close(h))
  x <- ledgr_sweep_open(h, "draw")
  expected <- ledgr_sweep_returns(sw)
  expected$sweep_id <- "draw" # the explicit name supplied to save
  stopifnot(identical(ledgr_sweep_returns(x), expected, num.eq = FALSE))
  lapply(1:2, function(i) {
    pick <- ledgr_candidate(x, i)
    bt <- ledgr_promote(make(h), pick, paste0("full", i))
    on.exit(close(bt))
    direct <- ledgr_run(make(h), params = list(qty = 2L), feature_params = list(n = i + 1L),
                        seed = sw$execution_seed[i], run_id = paste0("direct", i))
    on.exit(close(direct), add = TRUE)
    z <- rows(bt)
    ret <- ledgr_sweep_returns(sw)
    stopifnot(identical(pick$execution_seed, sw$execution_seed[i]),
              identical(z, rows(direct), num.eq = FALSE), nrow(z[[2L]]) > 1L,
              identical(z[[1L]]$equity, ret$equity[ret$candidate_id == sw$candidate_id[i]]))
    cat(workers, i, pick$execution_seed, nrow(z[[2L]]), tail(z[[1L]]$equity, 1L), "\n")
    list(pick$execution_seed, z)
  })
}
stopifnot(identical(exercise(1L), exercise(2L), num.eq = FALSE))
