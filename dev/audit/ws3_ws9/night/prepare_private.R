# Operator stand-in preparation, never sourced by a measurement driver.
# Rscript --vanilla prepare_private.R LIB DEPS COMMIT OUT
source("dev/audit/ws3_ws9/night/measure_private/common.R")
a <- commandArgs(TRUE); stopifnot(length(a) == 4L)
.libPaths(c(a[2], .libPaths())); measure_build(a[1], a[3], "2.0.0")
out <- measure_scratch(a[4]); path <- file.path(out, "public.duckdb")
if (file.exists(path)) stop("Fresh preparation directory required")
d <- expand.grid(day = 0:23, instrument_id = c("PUB_A", "PUB_B", "PUB_C"), stringsAsFactors = FALSE)
p <- 20 + d$day / 10 + match(d$instrument_id, unique(d$instrument_id)) + sin(d$day)
bars <- data.frame(instrument_id = d$instrument_id,
  ts_utc = as.POSIXct("2021-03-01 16:00:00", tz = "UTC") + d$day * 86400,
  open = p, high = p, low = p, close = p, volume = 10000)
s <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "public33", price_basis = "split_adjusted")
root <- ledgr::ledgr_snapshot_info(s)$snapshot_hash[[1L]]; ledgr::ledgr_snapshot_close(s)
factory <- function(snapshot, universe) ledgr::ledgr_experiment(snapshot, function(ctx, params) {
  t <- ctx$flat(); t[] <- if ((as.double(ledgr::ledgr_utc(ctx$ts_utc)) / 86400) %% 4 < 2) params$n else 0; t
}, universe = universe, features = list(ledgr::ledgr_ind_returns(2L)),
  opening = ledgr::ledgr_opening(1e5), cost_model = ledgr::ledgr_cost_fixed_fee(1))
experiment <- file.path(out, "experiment.rds"); saveRDS(factory, experiment)
grid <- file.path(out, "grid.csv")
write.csv(data.frame(n = rep(1:3, length.out = 10L), candidate = 1:10), grid, row.names = FALSE)
folds <- file.path(out, "folds.rds"); gap_folds <- file.path(out, "gap-folds.rds")
saveRDS(ledgr::ledgr_folds_rolling("2021-03-01", "2021-03-24T23:59:59Z", train_window = "6 days", test_window = "6 days"), folds)
saveRDS(ledgr::ledgr_folds_rolling("2021-03-01", "2021-03-24T23:59:59Z", train_window = "6 days", test_window = "4 days", step = "5 days"), gap_folds)
input <- file.path(out, "input.rds")
saveRDS(list(db_path = path, snapshot_id = "public33", root = root,
  universe = sort(unique(bars$instrument_id)), axis = sort(unique(as.double(bars$ts_utc))),
  input_digest = digest::digest(bars, algo = "sha256"), experiment = experiment, grid = grid,
  outside = TRUE, folds = folds, gap_folds = gap_folds), input)
write.csv(data.frame(cell = "public", repetition = 1L, file = "n10_w1_r1.rds", input = input,
  grid = grid, workers = 1L, n = 10L, minutes = 1, gib = 2), file.path(out, "expected.csv"), row.names = FALSE)
cat("PREPARED\n")
