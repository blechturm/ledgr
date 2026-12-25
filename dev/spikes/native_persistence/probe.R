# Public package probe. The SQL inspection is read-only on a closed copy.
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
make_book <- function(path) {
  px <- c(10, 11, 12, 13, 14)
  days <- as.Date("2025-01-01") + 0:4
  bars <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(days, tz = "UTC") + 16 * 3600,
                     open = px, high = px, low = px, close = px, volume = 100)
  ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
    db_path = path, snapshot_id = "shape", price_basis = "split_adjusted")
}
experiment <- function(s) {
  ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    target[] <- if (is.list(params$weights)) 2 else params$weights[[1L]]
    target
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
}
sample_grid <- function() ledgr_grid_named(
  front = list(strategy = list(weights = c(front = 1, back = 2))),
  back = list(strategy = list(weights = c(back = 2, front = 1))),
  vector = list(strategy = list(weights = c(1, 2))),
  pair = list(strategy = list(weights = list(1, 2))),
  scalar = list(strategy = list(weights = 1L)))
promoted <- function(ex, pick, id) {
  bt <- ledgr_promote(ex, pick, run_id = id)
  on.exit(close(bt))
  list(fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
probe <- function() {
  path <- tempfile(fileext = ".duckdb")
  copy <- tempfile(fileext = ".duckdb")
  s <- make_book(path)
  ex <- experiment(s)
  sw <- ledgr_sweep(ex, sample_grid(), seed = 12L)
  id <- ledgr_sweep_save(sw, s, sweep_id = "weights")
  picks <- lapply(sw$candidate_id, function(k) ledgr_candidate(sw, which = k))
  before <- lapply(picks, function(p) promoted(ex, p, paste0("live-", p$candidate_id)))
  ledgr_snapshot_close(s)
  stopifnot(file.copy(path, copy))
  db <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy, read_only = TRUE)
  print(DBI::dbGetQuery(db, paste("SELECT candidate_id, candidate_row, params_json",
    "FROM sweep_candidates WHERE sweep_id = ? ORDER BY candidate_row"), params = list(id)))
  DBI::dbDisconnect(db, shutdown = TRUE)
  s <- ledgr_snapshot_open(copy, verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  ex <- experiment(s)
  saved <- ledgr_sweep_open(s, id)
  for (i in seq_along(picks)) {
    a <- picks[[i]]
    b <- ledgr_candidate(saved, which = a$candidate_id)
    z <- promoted(ex, b, paste0("saved-", b$candidate_id))
    cat(a$candidate_id, "same seed", identical(a$execution_seed, b$execution_seed),
        "same params", identical(a$params, b$params), "live", deparse(a$params$weights),
        "reopened", deparse(b$params$weights), "swept", sw$final_equity[i],
        "saved", saved$final_equity[match(a$candidate_id, saved$candidate_id)],
        "qty", before[[i]]$fills$qty, z$fills$qty, "final", tail(before[[i]]$equity$equity, 1),
        tail(z$equity$equity, 1), "\n")
  }
}
if (sys.nframe() == 0L) probe()
