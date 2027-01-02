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
  # LDG-3450: a public long projection cannot establish original row ownership.
  ragged <- sweep
  attr(ragged, "sweep_returns") <- long[-5L, ]
  expect_error(ledgr::ledgr_sweep_returns_panel(ragged), class = "ledgr_invalid_sweep_panel_input")
  attr(ragged, "sweep_returns") <- attr(sweep, "sweep_returns")[-3L, ]
  ragged_wide <- ledgr::ledgr_sweep_returns_wide(ragged)
  expect_identical(ragged_wide$ts_utc, wide$ts_utc[c(1, 2, 4, 5, 3)])
  expect_identical(ragged_wide[[2L]][5], NA_real_)
  expect_error(ledgr::ledgr_sweep_returns_wide(sweep, c("plain", "plain")), class = "ledgr_invalid_args")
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

# LDG-3448. A varying prefix reported annualized volatility and Sharpe in a sweep.
test_that("a stopped sweep retains its valued prefix and closed trades while withholding rates", {
  s <- availability_snapshot(list(A = c(100, 100, 102, 100, 99, 98), B = c(100, 100, 102, 100, 99, NA)),
    families = list(availability_terminal("B", 6L, "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") return(ctx$flat())
    if (params$b) c(A = 0, B = 1) else c(A = 1, B = 0)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  x <- ledgr::ledgr_sweep(exp, data.frame(b = c(FALSE, TRUE)), seed = 8L,
    retain = ledgr::ledgr_sweep_retention("completed", trades = "closed"))
  ledgr::ledgr_sweep_save(x, s, "prefix")
  reopened <- ledgr::ledgr_sweep_open(s, "prefix")
  # Buy at 100, sell at 102, then rebuy at 100. Only A sees the sixth close.
  for (sweep in list(x, reopened)) {
    history <- ledgr::ledgr_sweep_returns(sweep)
    expect_identical(history$equity[history$status == "INCOMPLETE"], c(1000, 1000, 1002, 1002, 1001))
    # LDG-3451: default pooling included the stopped owner even though naming it refused.
    warning <- expect_warning(pool <- ledgr::ledgr_sweep_trades(sweep), class = "ledgr_sweep_trades_excluded")
    expect_identical(warning$excluded_candidate_ids, x$candidate_id[2])
    expect_match(conditionMessage(warning), x$candidate_id[2], fixed = TRUE)
    expect_identical(pool$candidate_id, x$candidate_id[1])
    expect_identical(pool$realized_pnl, 2)
    both <- ledgr::ledgr_sweep_trades(sweep, rev(x$candidate_id))
    expect_identical(both$realized_pnl, c(2, 2))
    expect_identical(both$candidate_id, rev(x$candidate_id))
    expect_identical(both$status, c("INCOMPLETE", "DONE"))
    expect_identical(sweep$final_equity, c(1000, 1001))
    expect_identical(sweep$total_return, c(0, 1001 / 1000 - 1))
    expect_identical(sweep$max_drawdown[2], 1001 / 1002 - 1)
    expect_identical(sweep$time_in_market, c(4 / 6, 3 / 5))
    expect_identical(sweep$n_trades, c(1L, 1L))
    expect_identical(sweep$win_rate, c(1, 1))
    expect_identical(sweep$avg_trade, c(2, 2))
    expect_identical(sweep$annualized_return, c(0, NA_real_))
    for (field in c("volatility", "sharpe_ratio")) {
      expect_true(is.finite(sweep[[field]][1]))
      expect_identical(sweep[[field]][2], NA_real_, label = field)
    }
    expect_identical(ledgr::ledgr_sweep_returns_panel(sweep)$candidate_ids, x$candidate_id[1])
  }
  expect_identical(ledgr::ledgr_sweep_returns_panel(reopened)$panel_hash,
    ledgr::ledgr_sweep_returns_panel(x)$panel_hash)
})

# LDG-3450: wide defaults silently pooled a short prefix with a completed path.
test_that("wide populations are explicit and long histories keep their achieved bounds", {
  s <- availability_snapshot(list(A = rep(10, 4), B = c(10, 10, NA, NA)))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 0, B = params$q),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero(),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  x <- ledgr::ledgr_sweep(exp, data.frame(q = c(0, 1)), retain = ledgr::ledgr_sweep_retention("completed"))
  expect_identical(x$status, c("DONE", "INCOMPLETE"))
  ids <- x$candidate_id
  for (value in c("returns", "equity")) {
    err <- expect_error(ledgr::ledgr_sweep_returns_wide(x, value = value),
      class = "ledgr_sweep_returns_candidate_not_completed")
    expect_identical(err$excluded_candidate_ids, ids[2])
    expect_identical(nrow(ledgr::ledgr_sweep_returns_wide(x, ids[1], value)), 4L)
  }
  expect_error(ledgr::ledgr_sweep_returns_wide(x[0, ]), class = "ledgr_sweep_returns_candidate_not_completed")
  bad <- x
  attr(bad, "sweep_returns")$status <- NULL
  expect_error(ledgr::ledgr_sweep_returns(bad), class = "ledgr_invalid_args")

  err <- expect_error(ledgr::ledgr_sweep_returns_wide(bad), class = "ledgr_invalid_args")
  expect_identical(err$reason, "corrupt_evidence")
  attr(bad, "sweep_returns") <- NULL
  err <- expect_error(ledgr::ledgr_sweep_returns_wide(bad), class = "ledgr_sweep_returns_candidate_not_completed")
  expect_identical(err$excluded_candidate_ids, ids[2])

  # Reject stale rates before reporting a second fault in the child records.
  ledgr::ledgr_sweep_save(x, s, "mixed")
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE sweep_candidates SET sharpe_ratio = 1 WHERE candidate_row = 2")
  DBI::dbExecute(con, "UPDATE sweep_returns SET pulse_index = 9 WHERE candidate_row = 2 AND pulse_index = 1")
  expect_error(ledgr::ledgr_sweep_open(s, "mixed"), class = "ledgr_sweep_invalid_completion")
})

# LDG-3450: ID-only subsetting and inner joins could silently discard a damaged owner.
test_that("a subset can drop proved observations only and stored histories cannot lose an endpoint", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = 10:13)))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = params$q),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  x <- ledgr::ledgr_sweep(exp, data.frame(q = 1:2), retain = ledgr::ledgr_sweep_retention("completed"))
  for (key in c("candidate_id", "candidate_row", "sweep_id")) {
    bad <- x
    attr(bad, "sweep_returns")[[key]][5] <- if (key == "candidate_row") 1L else "unknown"
    expect_error(bad[1, ], class = "ledgr_invalid_args")
    expect_error(ledgr::ledgr_sweep_returns(bad, x$candidate_id[1]), class = "ledgr_invalid_args")
    expect_error(ledgr::ledgr_sweep_save(bad, s, "bad"), class = "ledgr_invalid_args")
  }
  expect_false("bad" %in% ledgr::ledgr_sweep_list(s)$sweep_id)
  short <- x
  attr(short, "sweep_returns") <- attr(x, "sweep_returns")[-4, ]
  err <- expect_error(ledgr::ledgr_sweep_returns(short), class = "ledgr_sweep_returns_candidate_not_completed")
  expect_identical(err$reason, "missing_promised_evidence")
  expect_match(conditionMessage(err), "achieved end")
  attr(short, "sweep_returns") <- attr(x, "sweep_returns")[-1, ]
  err <- expect_error(ledgr::ledgr_sweep_returns(short), class = "ledgr_sweep_returns_candidate_not_completed")
  expect_match(conditionMessage(err), "achieved start")
  con <- ledgr:::get_connection(s)
  ledgr::ledgr_sweep_save(x[1, ], s, "part")
  DBI::dbExecute(con, "UPDATE sweep_returns SET candidate_row = 2 WHERE sweep_id = 'part' AND pulse_index = 4")
  expect_error(ledgr::ledgr_sweep_open(s, "part"), class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweep_returns SET candidate_row = 1, pulse_index = 5 WHERE sweep_id = 'part' AND candidate_row = 2")
  expect_error(ledgr::ledgr_sweep_open(s, "part"), class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "DELETE FROM sweep_returns WHERE sweep_id = 'part' AND pulse_index = 5")
  err <- expect_error(ledgr::ledgr_sweep_open(s, "part"), class = "ledgr_sweep_schema_incompatible")
  expect_identical(err$reason, "missing_promised_evidence")
})

test_that("a stop with zero or one valuation preserves exactly its recorded prefix", {
  for (n in 0:1) local({
    bars <- list(AAA = c(if (n) 10 else NA_real_, NA, 10, 10), CLOCK = rep(1, 4))
    s <- availability_snapshot(bars, venue_id = "V", knowledge_time = NULL)
    on.exit(ledgr::ledgr_snapshot_close(s))
    exp <- ledgr::ledgr_experiment(s, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
      cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
    x <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1), retain = ledgr::ledgr_sweep_retention("completed"))
    ledgr::ledgr_sweep_save(x, s, "early")
    for (v in list(x, ledgr::ledgr_sweep_open(s, "early"))) {
      expect_identical(v$status, "INCOMPLETE")
      prefix <- ledgr::ledgr_sweep_returns(v, v$candidate_id)
      expect_identical(prefix$status, rep("INCOMPLETE", n))
      expect_identical(prefix$equity, rep(120, n))
      expect_identical(prefix$period_return, rep(NA_real_, n))
      expect_error(ledgr::ledgr_sweep_returns_wide(v), class = "ledgr_sweep_returns_candidate_not_completed")
    }
  })
})

# LDG-3450: a filtered view kept the parent's children when saved under another name.
test_that("inherited histories require proved omissions and save only selected owners", {
  skip_if_not_installed("dplyr")
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = 10:13)))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = params$q),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  x <- ledgr::ledgr_sweep(exp, data.frame(q = 1:3), retain = ledgr::ledgr_sweep_retention("completed"))
  v <- dplyr::arrange(dplyr::filter(x, candidate_row != 2L), dplyr::desc(candidate_row))
  views <- list(filtered = v, sliced = dplyr::slice(x, 3, 1), again = v[1:2, ])
  for (id in names(views)) {
    expect_identical(ledgr::ledgr_sweep_returns(views[[id]])$candidate_id, rep(x$candidate_id[c(3, 1)], each = 4))
    ledgr::ledgr_sweep_save(views[[id]], s, id)
    rows <- DBI::dbGetQuery(ledgr:::get_connection(s),
      "SELECT candidate_row FROM sweep_returns WHERE sweep_id = ? ORDER BY candidate_row", params = list(id))
    expect_identical(rows$candidate_row, rep(c(1L, 3L), each = 4))
    saved <- ledgr::ledgr_sweep_open(s, id)
    expect_identical(saved$candidate_row, c(1L, 3L))
    expect_identical(attr(saved, "candidate_features")$candidate_label, x$candidate_id)
  }
  bad <- attr(x, "sweep_returns")
  bad$candidate_id[5] <- "other"
  attr(v, "sweep_returns") <- bad
  expect_error(ledgr::ledgr_sweep_returns(v), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_sweep_save(v, s, "bad"), class = "ledgr_invalid_args")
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
    "close_ts_utc", "realized_pnl", "win_loss", "status"))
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

# LDG-3451: inherited attributes and an inner join hid an omitted candidate's only win.
test_that("trade pools disclose exclusions and a saved subset cannot carry another owner's win", {
  s <- availability_snapshot(list(A = rep(100, 8), B = c(100, 100, 101, 103, 104, rep(NA_real_, 3))),
    families = list(availability_terminal("B", 6L, "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (params$i == 3L) stop("bad inputs")
    if (params$i == 1L || ctx$ts_utc >= "2020-01-06") return(ctx$hold())
    if (ctx$ts_utc >= "2020-01-02" && ctx$ts_utc < "2020-01-03") c(A = 0, B = 0) else c(A = 0, B = 1)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  x <- ledgr::ledgr_sweep(exp, data.frame(i = 1:3), retain = ledgr::ledgr_sweep_retention("completed", "closed"))
  ids <- x$candidate_id
  expect_identical(x$status, c("DONE", "INCOMPLETE", "FAILED"))
  warning <- expect_warning(pool <- ledgr::ledgr_sweep_trades(x[3:1, ]), class = "ledgr_sweep_trades_excluded")
  expect_identical(warning$excluded_candidate_ids, ids[3:2])
  expect_identical(pool$realized_pnl, numeric())
  expect_identical(ledgr::ledgr_sweep_trades(x[0, ]), pool)
  expect_error(ledgr::ledgr_sweep_trades(x, ids), class = "ledgr_sweep_trades_candidate_not_completed")
  warning <- expect_warning(none <- ledgr::ledgr_sweep_trades(x[2, ]), class = "ledgr_sweep_trades_excluded")
  expect_identical(warning$excluded_candidate_ids, ids[2])
  expect_identical(none, pool)
  bad <- x
  attr(bad, "sweep_trades")$trade_seq <- 0L
  err <- expect_error(ledgr::ledgr_sweep_trades(bad, ids[3]), class = "ledgr_invalid_args")
  expect_identical(err$reason, "corrupt_evidence")
  attr(bad, "sweep_trades") <- NULL
  expect_error(ledgr::ledgr_sweep_trades(bad, ids[3]), class = "ledgr_sweep_trades_candidate_not_completed")
  err <- expect_error(ledgr::ledgr_sweep_trades(bad, ids[1]), class = "ledgr_sweep_trades_candidate_not_retained")
  expect_match(conditionMessage(err), "collection")
  win <- ledgr::ledgr_sweep_trades(x, ids[2])
  expect_identical(win$realized_pnl, 1)
  expect_identical(win$status, "INCOMPLETE")
  v <- x[1, ]
  attr(v, "sweep_trades") <- attr(x, "sweep_trades")
  ledgr::ledgr_sweep_save(v, s, "flat")
  con <- ledgr:::get_connection(s)
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM sweep_trades")$n, 0)
  expect_identical(ledgr::ledgr_sweep_trades(ledgr::ledgr_sweep_open(s, "flat")), pool)
  attr(v, "sweep_trades")$candidate_row <- 1L
  expect_error(v[1, ], class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_sweep_save(v, s, "bad"), class = "ledgr_invalid_args")
  ledgr::ledgr_sweep_save(x, s, "all")
  DBI::dbExecute(con, "UPDATE sweep_trades SET candidate_row = 99 WHERE sweep_id = 'all'")
  expect_error(ledgr::ledgr_sweep_open(s, "all"), class = "ledgr_sweep_schema_incompatible")
})

test_that("closed trade counts require exactly one of each sequence number", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 10, 12, 12, 11))))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (ctx$ts_utc %in% c("2020-01-01T00:00:00Z", "2020-01-03T00:00:00Z")) c(A = 1) else c(A = 0)
  }, opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  x <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1), retain = ledgr::ledgr_sweep_retention(trades = "closed"))
  trades <- attr(x, "sweep_trades")
  expect_identical(trades$trade_seq, 1:2)
  for (seq in list(c(1L, 1L), c(0L, 1L), c(1L, 3L), 1:3)) {
    bad <- x
    attr(bad, "sweep_trades") <- trades[rep(1L, length(seq)), ]
    attr(bad, "sweep_trades")$trade_seq <- seq
    expect_error(ledgr::ledgr_sweep_trades(bad), class = "ledgr_invalid_args")
  }
  missing <- x
  attr(missing, "sweep_trades") <- trades[1, ]
  err <- expect_error(ledgr::ledgr_sweep_trades(missing), class = "ledgr_sweep_trades_candidate_not_retained")
  expect_identical(err$reason, "missing_promised_evidence")
  expect_match(conditionMessage(err), "trade sequence 2")
  attr(missing, "sweep_trades") <- trades[2, ]
  err <- expect_error(ledgr::ledgr_sweep_trades(missing), class = "ledgr_sweep_trades_candidate_not_retained")
  expect_identical(err$reason, "missing_promised_evidence")
  expect_match(conditionMessage(err), "trade sequence 1")
  ledgr::ledgr_sweep_save(x, s, "trades")
  con <- ledgr:::get_connection(s)
  ledgr::ledgr_sweep_save(x, s, "head")
  DBI::dbExecute(con, "DELETE FROM sweep_trades WHERE sweep_id = 'head' AND trade_seq = 1")
  err <- expect_error(ledgr::ledgr_sweep_open(s, "head"), class = "ledgr_sweep_schema_incompatible")
  expect_identical(err$reason, "missing_promised_evidence")
  DBI::dbExecute(con, "UPDATE sweep_trades SET trade_seq = 3 WHERE sweep_id = 'trades' AND trade_seq = 2")
  expect_error(ledgr::ledgr_sweep_open(s, "trades"), class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "DELETE FROM sweep_trades WHERE trade_seq = 3")
  err <- expect_error(ledgr::ledgr_sweep_open(s, "trades"), class = "ledgr_sweep_schema_incompatible")
  expect_identical(err$reason, "missing_promised_evidence")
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

# LDG-3450: a saved pulse gap hid a provably missing first observation.
test_that("a missing achieved start identifies the saved owner while index damage remains corruption", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = 10:13)))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = params$q),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  x <- ledgr::ledgr_sweep(exp, data.frame(q = 1:2), retain = ledgr::ledgr_sweep_retention("completed"))
  ledgr::ledgr_sweep_save(x, s, "gap")
  con <- ledgr:::get_connection(s)
  DBI::dbExecute(con, "UPDATE sweep_returns SET pulse_index = pulse_index + 4 WHERE candidate_row = 2")
  err <- expect_error(ledgr::ledgr_sweep_open(s, "gap"), class = "ledgr_sweep_schema_incompatible")
  expect_identical(err$reason, "corrupt_evidence")
  DBI::dbExecute(con, "UPDATE sweep_returns SET pulse_index = pulse_index - 4 WHERE candidate_row = 2")
  DBI::dbExecute(con, "DELETE FROM sweep_returns WHERE candidate_row = 2 AND pulse_index = 1")
  err <- expect_error(ledgr::ledgr_sweep_open(s, "gap"), class = "ledgr_sweep_schema_incompatible")
  expect_s3_class(err, "ledgr_invalid_store")
  expect_identical(err$reason, "missing_promised_evidence")
  expect_identical(err$candidate_ids, x$candidate_id[2])
  expect_match(conditionMessage(err), "achieved start")
})
