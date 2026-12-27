# Cut 58 WS114 control fixtures. Sourced by controls.R after
# dev/audit/ws11a/round3/probes/common.R, which attaches ledgr and supplies
# bars_df(), above_trend() and the read counters. The dense, stopped and
# Quickstart runs repeat common.R's three_bar_runs(), incomplete_run() and
# quickstart_run() inputs, but keep each live handle so its values can be
# read before close. Every fixture uses the public API; nothing here
# computes an expected value.

# Daily constant bars and a declared daily calendar, as the suite's
# tests/testthat/helper-data.R builds them (copied, not sourced, so the runner
# works against an installed library without the test tree).
ws114_constant_bars <- function(prices, start = "2020-01-01") {
  ts <- as.POSIXct(start, tz = "UTC") + 86400 * (seq_along(prices[[1L]]) - 1L)
  do.call(rbind, lapply(names(prices), function(id) {
    data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]], high = prices[[id]],
               low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
}
ws114_sessions <- function(days, start = "2020-01-01", venue_id = "TEST") {
  rows <- data.frame(session_date = as.Date(start) + seq_len(days) - 1L, status = "open",
                     session_open = "09:30:00", session_close = "16:00:00",
                     knowledge_time = as.POSIXct("2019-12-01", tz = "UTC"))
  ledgr_facts_sessions(rows, venue_id)
}
ws114_snapshot <- function(prices, db_path, snapshot_id, families = list()) {
  bars <- ws114_constant_bars(prices)
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  bars <- bars[!is.na(bars$close), ]
  facts <- do.call(ledgr_facts, c(list(ws114_sessions(length(prices[[1L]]))), families))
  ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
                         facts = facts, price_basis = "split_adjusted", db_path = db_path,
                         snapshot_id = snapshot_id)
}

# Builds every fixture in `dir`. `live(name, bt)` is called with each run's
# live handle (the value ledgr_run() returned) before it is closed. Returns,
# per fixture, the store, snapshot ID and run ID; every handle is closed, so
# the stores can be copied and reopened.
ws114_build_fixtures <- function(dir, live = function(name, bt) invisible(NULL)) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  path <- function(name) file.path(dir, paste0(name, ".duckdb"))
  out <- list()
  run <- function(name, ex, run_id, db, snapshot_id, about, params = list()) {
    bt <- ledgr_run(ex, params = params, run_id = run_id)
    live(name, bt)
    close(bt)
    out[[name]] <<- list(name = name, db_path = db, snapshot_id = snapshot_id, run_id = run_id, about = about)
  }

  # Dense runs (bar-native, valuation not applicable), common.R's three-bar
  # fixture: target one share (fills at 60), or two (120 against 100 cash:
  # one primary insufficient_cash refusal).
  first <- as.Date("2025-01-06")
  s <- ledgr_snapshot_from_df(bars_df(first + 0:2, c(45, 60, 60)), db_path = path("three"),
                              snapshot_id = "three", price_basis = "split_adjusted")
  hold <- function(ctx, params) {
    if (ctx$ts_utc == ledgr_utc("2025-01-06 00:00:00")) {
      target <- ctx$flat()
      target[] <- params$qty
      return(target)
    }
    ctx$hold()
  }
  ex <- ledgr_experiment(s, hold, opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
  run("inapplicable", ex, "held", path("three"), "three", "bar-native run with one fill; valuation not applicable",
      params = list(qty = 1))
  run("refused_one", ex, "refused", path("three"), "three", "bar-native run with one primary insufficient_cash refusal",
      params = list(qty = 2))
  ledgr_snapshot_close(s)

  # Ordinary declared-session run: one share bought, every mark current.
  s <- ws114_snapshot(list(AAA = c(10, 11, 12, 13)), path("ordinary"), "ordinary")
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") target[["AAA"]] <- 1
    target
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  run("ordinary", ex, "ordinary", path("ordinary"), "ordinary", "declared-session run, one fill, current marks")
  ledgr_snapshot_close(s)

  # Several primary refusals: at six shares each neither AAA nor BBB fits
  # 50 cash, on two execution sessions (the suite's 'repeated' case).
  s <- ws114_snapshot(list(AAA = rep(10, 3), BBB = rep(10, 3)), path("several"), "several")
  ex <- ledgr_experiment(s, function(ctx, params) c(AAA = 6, BBB = 6), opening = ledgr_opening(50),
                         cost_model = ledgr_cost_zero(),
                         valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"))
  run("refused_several", ex, "several", path("several"), "several",
      "four primary insufficient_cash refusals on two decision times")
  ledgr_snapshot_close(s)

  # Secondary-only reason: AAA is halted when the purchase would execute,
  # so the refusal reads trading_halted|insufficient_cash (the suite's 'halt').
  day <- as.POSIXct("2020-01-01", tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(instrument_id = "AAA", source = "venue",
    status = c("active", "halted"), effective_from = day + c(0, 86400),
    effective_to = day + c(86400, NA_real_), knowledge_time = day + c(-86400, 86400)))
  s <- ws114_snapshot(list(AAA = c(10, 100)), path("halt"), "halt", families = list(status))
  ex <- ledgr_experiment(s, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(AAA = 4) else ctx$hold()
  }, opening = ledgr_opening(50), cost_model = ledgr_cost_zero(),
  valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"))
  run("secondary_only", ex, "halt", path("halt"), "halt", "one refusal with reasons trading_halted|insufficient_cash")
  ledgr_snapshot_close(s)

  # Stopped, common.R's incomplete_run(): a valuation stop leaves the run
  # INCOMPLETE.
  dates <- first + 0:9
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO",
    knowledge = "assume_effective")
  sparse <- bars_df(dates[-4], c(10, 12, 14, 20, 18, 16, 11, 9, 8))
  sparse$ts_utc <- sparse$ts_utc + 16 * 3600
  s <- ledgr_snapshot_from_df(sparse, facts = ledgr_facts(sessions), db_path = path("stopped"),
                              snapshot_id = "stopped", price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), universe = "AAA",
    opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
    cost_model = ledgr_cost_zero())
  run("stopped", ex, "interrupted", path("stopped"), "stopped", "INCOMPLETE after valuation_horizon_exhausted")
  ledgr_snapshot_close(s)

  # Quickstart, common.R's quickstart_run(): the README strategy on all of
  # ledgr_demo_bars.
  s <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = path("quick"), snapshot_id = "demo")
  ex <- ledgr_experiment(s, above_trend, features = list(ledgr_ind_sma(20)),
                         opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  run("quickstart", ex, "quickstart", path("quick"), "demo", "README Quickstart on ledgr_demo_bars",
      params = list(qty = 10, buffer = 0))
  ledgr_snapshot_close(s)

  # Evidence: every optional overview field present. A Monday-only schedule,
  # an SMA(10) that never warms on five sessions, a fractional AAA quantity
  # step, a supplied AAA dividend that posts and one sealed Saturday bar.
  dates <- as.Date("2024-01-01") + 0:6
  open <- as.POSIXlt(dates)$wday %in% 1:5
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "09:30:00", NA), session_close = ifelse(open, "16:00:00", NA),
    knowledge_time = as.POSIXct("2023-12-01", tz = "UTC")), venue_id = "XNYS")
  at <- as.POSIXct("2024-01-03 16:00:00", tz = "UTC")
  dividend <- ledgr_facts_equity_corporate_actions(data.frame(fact_id = "div-AAA",
    subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = at,
    effective_time = at, knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"), complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5,
    gross_cash_validated = TRUE, source = "ws114"))
  bars <- ws114_constant_bars(list(AAA = 10 + 0:4, BBB = 20 + 0:4), start = "2024-01-01 16:00:00")
  extra <- bars[bars$instrument_id == "AAA", ][1L, ]
  extra$ts_utc <- as.POSIXct("2024-01-06 16:00:00", tz = "UTC")
  extra[c("open", "high", "low", "close")] <- 999
  s <- ledgr_snapshot_from_df(rbind(bars, extra), instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions, dividend), price_basis = "split_adjusted", db_path = path("evidence"),
    snapshot_id = "evidence")
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$hold()
    target[["BBB"]] <- 1
    target
  }, features = list(ledgr_ind_sma(10)),
  opening = ledgr_opening(1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
  schedule = ledgr_schedule_weekday("monday"), quantity_step = c(AAA = 0.1),
  cost_model = ledgr_cost_zero())
  run("evidence", ex, "evidence", path("evidence"), "evidence",
      "declared sessions with schedule, unreachable warm-up, quantity step, dividend and off-session bar")
  ledgr_snapshot_close(s)
  out
}

# One damaged copy per producer boundary. Each names the fixture it copies
# and the single statement applied to the copy.
ws114_damage_cases <- list(
  completion = list(fixture = "refused_one", boundary = "completion diagnostics",
    sql = paste("UPDATE run_diagnostics SET ts_utc = ts_utc + INTERVAL 1 SECOND",
                "WHERE run_id = 'refused' AND stage = 'execution' AND outcome = 'no_fill'"),
    note = "the refusal row moves off its decision time; the decoder's trace validation refuses"),
  valuation = list(fixture = "ordinary", boundary = "valuation evidence",
    sql = paste("UPDATE run_diagnostics SET ts_utc = ts_utc + INTERVAL 1 SECOND WHERE run_id = 'ordinary'",
                "AND diagnostic_seq = (SELECT MAX(diagnostic_seq) FROM run_diagnostics WHERE run_id = 'ordinary')"),
    note = "valuation reads its marks through the decoder; a moved row fails its trace validation, which the completion read shares"),
  actions = list(fixture = "evidence", boundary = "corporate-action evidence",
    sql = "UPDATE ledger_events SET entitled_quantity = NULL WHERE run_id = 'evidence' AND source = 'corporate_action_cash'",
    note = "the dividend posting loses its entitled quantity; the accounting preparer refuses, which the metric fill read shares"),
  sizing = list(fixture = "inapplicable", boundary = "sizing evidence",
    sql = "UPDATE run_diagnostic_summary SET summary_hash = 'damaged' WHERE run_id = 'held'",
    note = "the stored sizing summary no longer matches its hash; the completion decode reads the same summary"),
  metrics = list(fixture = "inapplicable", boundary = "metric inputs",
    sql = "UPDATE ledger_events SET qty = -qty WHERE run_id = 'held' AND event_type = 'FILL'",
    note = "the fill quantity turns negative; the metric fill read refuses, and the decoder's fill association too")
)
