# contracts.md#contract-result-return-panels
# Small literal return matrices and public retained sweep evidence.

test_that("wide and long panels normalize labels and preserve ordered candidate values", {
  returns <- cbind(b = c(0.1, -0.2, 0.3), a = c(0.2, 0, -0.1))
  panel <- ledgr::ledgr_return_panel(returns)
  expect_identical(panel$candidate_ids, c("b", "a"))
  expect_identical(panel$labels, c("period_000001", "period_000002", "period_000003"))
  expect_identical(unname(panel$matrix), unname(returns))
  expect_identical(panel$source, "user_return_panel")
  expect_identical(panel$sweep_id, NA_character_)
  expect_null(panel$input_identity)
  long <- data.frame(candidate_id = rep(c("b", "a"), each = 3),
    period_label = rep(c("p3", "p1", "p2"), 2), period_return = c(0.3, 0.1, -0.2, -0.1, 0.2, 0))
  sorted <- ledgr::ledgr_return_panel(long)
  expect_identical(sorted$labels, c("p1", "p2", "p3"))
  expect_identical(unname(sorted$matrix), unname(returns))
  equivalent <- ledgr::ledgr_return_panel(data.frame(candidate_id = rep(c("b", "a"), each = 3),
    period_label = rep(panel$labels, 2), period_return = c(0.1, -0.2, 0.3, 0.2, 0, -0.1)))
  expect_identical(equivalent$panel_hash, panel$panel_hash)
  expect_false(identical(ledgr::ledgr_return_panel(returns[, 2:1])$panel_hash, panel$panel_hash))
  changed <- returns
  changed[1, 1] <- 0.11
  expect_false(identical(ledgr::ledgr_return_panel(changed)$panel_hash, panel$panel_hash))
  dated <- ledgr::ledgr_return_panel(returns, ts = as.Date("2020-01-01") + 0:2)
  expect_identical(dated$labels, c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z"))
  expect_false(identical(dated$panel_hash, panel$panel_hash))
})

test_that("malformed or tampered panels cannot enter native diagnostics", {
  expect_error(ledgr::ledgr_return_panel(matrix(1:4, 2)), class = "ledgr_return_panel_missing_candidate_ids")
  expect_error(ledgr::ledgr_return_panel(cbind(a = c(0.1, NA_real_))), class = "ledgr_invalid_return_panel")
  expect_error(ledgr::ledgr_return_panel(cbind(a = 1:4, a = 4:1)), class = "ledgr_return_panel_missing_candidate_ids")
  expect_error(ledgr::ledgr_return_panel(data.frame(candidate_id = c("a", "a"),
    period_label = c("p1", "p1"), period_return = c(0.1, 0.2))), class = "ledgr_invalid_return_panel")
  panel <- ledgr::ledgr_return_panel(cbind(a = c(0.1, 0.2, -0.1, 0.3), b = c(0, -0.1, 0.2, 0.1)))
  # LDG-3440. Subsetting used to hide IDs that contradicted the matrix order.
  reversed <- ledgr::ledgr_min_track_record(panel, candidates = c("b", "a"))
  single <- ledgr::ledgr_min_track_record(panel, candidates = "b")
  expect_identical(reversed$summary$candidate_id, c("b", "a"))
  expect_identical(reversed$metadata$panel$panel_hash,
    ledgr::ledgr_return_panel(panel$matrix[, c("b", "a")])$panel_hash)
  expect_identical(single$summary$observed_sharpe, reversed$summary$observed_sharpe[1])
  swapped <- panel
  swapped$candidate_ids <- rev(panel$candidate_ids)
  expect_error(ledgr::ledgr_min_track_record(swapped, candidates = "b"),
    class = "ledgr_invalid_return_panel")
  panel$matrix[1, 1] <- 100
  expect_error(ledgr::ledgr_pbo(panel, S = 2L), class = "ledgr_invalid_return_panel")
})

test_that("retained series drop structural first NA and wide names escape only reserved candidate ids", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12, 10, 13))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = params$qty),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(ts_utc = list(strategy = list(qty = 1)),
    `..ledgr_candidate_x` = list(strategy = list(qty = 2)), plain = list(strategy = list(qty = 3)))
  sweep <- ledgr::ledgr_sweep(exp, grid, seed = 12L, retain = ledgr::ledgr_sweep_retention("completed"))
  long <- ledgr::ledgr_sweep_returns(sweep)
  expect_identical(unique(long$candidate_id), c("ts_utc", "..ledgr_candidate_x", "plain"))
  # Subtracting one after equity division loses precision near zero; 1e-12
  # relative tolerance accommodates that rounding of these rational returns.
  expect_equal(long$period_return[long$candidate_id == "ts_utc"], c(NA_real_, 0, 0.001, -2 / 1001, 3 / 999), tolerance = 1e-12)
  wide <- ledgr::ledgr_sweep_returns_wide(sweep)
  expect_identical(names(wide), c("ts_utc", "..ledgr_candidate_74735f757463",
    "..ledgr_candidate_2e2e6c656467725f63616e6469646174655f78", "plain"))
  expect_identical(nrow(wide), 5L)
  expect_equal(wide[[2L]], c(NA_real_, 0, 0.001, -2 / 1001, 3 / 999), tolerance = 1e-12)
  expect_identical(ledgr:::ledgr_sweep_wide_candidate_id("..ledgr_candidate_74735f757463"), "ts_utc")
  expect_identical(ledgr:::ledgr_sweep_wide_candidate_name(paste0("..ledgr_candidate_", intToUtf8(233))),
    "..ledgr_candidate_2e2e6c656467725f63616e6469646174655fc3a9")
  panel <- ledgr::ledgr_sweep_returns_panel(sweep)
  expect_identical(panel$candidate_ids, c("ts_utc", "..ledgr_candidate_x", "plain"))
  expect_identical(dim(panel$matrix), c(4L, 3L))
  expect_identical(panel$first_row_dropped, TRUE)
  expect_identical(panel$panel_hash, ledgr::ledgr_return_panel(panel$matrix, ts = panel$ts_utc)$panel_hash)
  expect_identical(ledgr::ledgr_candidate(sweep, "ts_utc")$candidate_id, "ts_utc")
  # LDG-3446: status must survive even on the structural first row.
  broken <- sweep
  attr(broken, "sweep_returns")$status[1] <- "INCOMPLETE"
  expect_error(ledgr::ledgr_sweep_returns_panel(broken), class = "ledgr_invalid_sweep_panel_input")
  attr(broken, "sweep_returns")$status <- NULL
  expect_error(ledgr::ledgr_sweep_returns_panel(broken), class = "ledgr_invalid_sweep_panel_input")
  ragged <- sweep
  attr(ragged, "sweep_returns") <- long[-5L, ]
  expect_error(ledgr::ledgr_sweep_returns_panel(ragged), class = "ledgr_sweep_returns_incomplete_panel")
  unretained <- ledgr::ledgr_sweep(exp, grid, seed = 12L)
  expect_error(ledgr::ledgr_sweep_returns(unretained), class = "ledgr_sweep_returns_unretained")
  without <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(unretained, "plain"))
  with <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(sweep, "plain"))
  # Each sweep invocation receives a new locator; reproduction content is
  # independent of whether the result rows were retained.
  without$source_sweep$sweep_id <- with$source_sweep$sweep_id <- NULL
  expect_identical(without, with)
})

test_that("closed trade retention is minimal opt-in evidence and reopens without reconstructing fills", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 10, 12, 12, 11))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc %in% c("2020-01-01T00:00:00Z", "2020-01-03T00:00:00Z")) c(A = 1) else c(A = 0)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(candidate = list(strategy = list()))
  none <- ledgr::ledgr_sweep(exp, grid)
  expect_error(ledgr::ledgr_sweep_trades(none), class = "ledgr_sweep_trades_unretained")
  kept <- ledgr::ledgr_sweep(exp, grid, retain = ledgr::ledgr_sweep_retention("completed", trades = "closed"))
  trades <- ledgr::ledgr_sweep_trades(kept)
  expect_identical(names(trades), c("sweep_id", "candidate_id", "candidate_row", "trade_seq",
    "close_ts_utc", "realized_pnl", "win_loss"))
  expect_identical(trades$trade_seq, 1:2)
  expect_identical(trades$realized_pnl, c(2, -1))
  expect_identical(trades$win_loss, c("WIN", "LOSS"))
  expect_identical(trades$close_ts_utc, as.POSIXct(c("2020-01-03", "2020-01-05"), tz = "UTC"))
  with <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(kept, 1L))
  without <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(none, 1L))
  with$source_sweep$sweep_id <- without$source_sweep$sweep_id <- NULL
  expect_identical(with, without)
  ledgr::ledgr_sweep_save(kept, snapshot, sweep_id = "retained")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "retained")
  expect_identical(ledgr::ledgr_sweep_trades(reopened)$realized_pnl, c(2, -1))
  bad <- reopened
  attr(bad, "sweep_trades") <- trades[FALSE, ]
  expect_error(ledgr::ledgr_sweep_trades(bad), class = "ledgr_sweep_trades_candidate_not_retained")
})

test_that("optional xts projection preserves candidate names as external evidence", {
  skip_if_not_installed("xts")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = 1),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list())),
    retain = ledgr::ledgr_sweep_retention("completed"))
  external <- ledgr::ledgr_sweep_returns_xts(sweep)
  expect_s3_class(external, "xts")
  expect_identical(colnames(external), "a")
  # Equity division then subtraction loses relative precision near zero.
  expect_equal(as.numeric(external), c(0, 0.001), tolerance = 1e-12)
  expect_identical(attr(external, "ledgr_external_evidence")$package, "xts")
})
