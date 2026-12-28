# contracts.md#contract-availability-activation-and-calendar
# References: literal venue opens/closes and constructor defaults.

test_that("fact-free experiments keep their bar-native clock and facts default valuation to five-session freeze", {
  bare <- availability_snapshot(sessions = NULL)
  on.exit(ledgr::ledgr_snapshot_close(bare), add = TRUE)
  active <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(active), add = TRUE)
  hold <- function(ctx, params) ctx$hold()
  plain <- ledgr::ledgr_experiment(bare, hold, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  expect_null(plain$availability)
  expect_null(plain$valuation_policy)
  expect_output(print(ledgr::ledgr_experiment_plan(plain)), "Execution clock: bar_native", fixed = TRUE)
  implicit <- ledgr::ledgr_experiment(active, hold, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  explicit <- ledgr::ledgr_experiment(active, hold, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(5, exhausted = "freeze"))
  expect_identical(implicit$valuation_policy$max_sessions, 5L)
  expect_identical(implicit$valuation_policy$exhausted, "freeze")
  # Plan family states (disclosure rule group): a fact-free plan is disabled, evidenced sessions are declared.
  expect_identical(ledgr::ledgr_experiment_plan(plain)$checks$status, rep("disabled", 4L))
  expect_identical(ledgr::ledgr_experiment_plan(implicit)$checks$status, c("omitted", "declared", "omitted", "omitted"))
  a <- ledgr::ledgr_run(implicit, run_id = "implicit")
  on.exit(close(a), add = TRUE)
  b <- ledgr::ledgr_run(explicit, run_id = "explicit")
  on.exit(close(b), add = TRUE)
  expect_identical(ledgr:::config_hash(a$config), ledgr:::config_hash(b$config))
  expect_identical(summary(a, what = "valuation")$max_sessions_default, TRUE)
  expect_error(ledgr::ledgr_valuation_stale(-1), class = "ledgr_invalid_valuation_policy")
})

test_that("availability requires declared sessions and membership rules must name a declared universe", {
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", status = "active", source = "venue",
    effective_from = as.POSIXct("2020-01-01", tz = "UTC"), knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")))
  # Each runtime family alone, and a declared valuation policy on a fact-free snapshot, activates the clock.
  for (families in list(list(status), list(availability_membership(list("AAA"))), list(availability_terminal(day = 3)), list())) {
    local({
      no_clock <- availability_snapshot(sessions = NULL, families = families)
      on.exit(ledgr::ledgr_snapshot_close(no_clock), add = TRUE)
      expect_error(ledgr::ledgr_experiment(no_clock, function(ctx, params) ctx$hold(), universe = "AAA",
        opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
        valuation_policy = if (length(families) == 0L) ledgr::ledgr_valuation_stale(1)),
        class = "ledgr_availability_sessions_required")
    })
  }
  clock <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(clock), add = TRUE)
  expect_error(ledgr::ledgr_experiment(clock, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("missing"), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero()), class = "ledgr_membership_universe_not_found")
})

# Regression: ISO parsing once truncated the end to midnight (archived
# LTB-1916; claims.yml names no ticket for it, its source is this contract group).
test_that("ISO window bounds preserve time of day and include the final session close", {
  calendar <- ledgr:::ledgr_availability_calendar(list(sessions = availability_sessions()$rows),
    "2020-01-01T16:00:00Z", "2020-01-04T16:00:00Z")
  expect_identical(calendar$pulses, as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:3)
  expect_identical(calendar$execution_opportunities_posix,
    as.POSIXct("2020-01-02 09:30:00", tz = "UTC") + 86400 * 0:2)
  trimmed <- ledgr:::ledgr_availability_calendar(list(sessions = availability_sessions()$rows),
    "2020-01-01T17:00:00Z", "2020-01-04T16:00:00Z")
  expect_identical(trimmed$pulses, as.POSIXct("2020-01-02 16:00:00", tz = "UTC") + 86400 * 0:2)
})

test_that("Date starts and ends resolve to venue session instants while POSIXct stays exact", {
  sessions <- availability_sessions(timezone = "America/New_York")
  bars <- constant_bars(list(AAA = rep(10, 4)))
  bars$ts_utc <- as.Date(bars$ts_utc)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(sessions),
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(date = as.Date("2020-01-01"), cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  window <- ledgr:::ledgr_experiment_window(exp, as.Date("2020-01-02"), as.Date("2020-01-04"))
  expect_identical(window$scoring_start_utc, as.POSIXct("2020-01-02 14:30:00", tz = "UTC"))
  expect_identical(window$scoring_end_utc, as.POSIXct("2020-01-04 21:00:00", tz = "UTC"))
  bt <- ledgr:::ledgr_run_window(exp, window = window)
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "equity")$ts_utc,
    as.POSIXct("2020-01-02 21:00:00", tz = "UTC") + 86400 * 0:2)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_equal(nrow(ledger), 0L)
  # A Date with no declared open session refuses rather than falling back to UTC midnight.
  e <- expect_error(ledgr:::ledgr_experiment_window(exp, as.Date("2020-01-02"), as.Date("2020-01-05")),
    class = "ledgr_session_boundary_unresolved")
  expect_identical(e$match_count, 0L)
})

test_that("a declared calendar cannot silently drop a sealed endpoint", {
  # Bars close 2020-01-01 to 2020-01-04. One calendar ends a day early, the
  # other starts a day late; each refuses at every execution entry point.
  at <- function(day) as.POSIXct(paste0("2020-01-0", day, " 16:00:00"), tz = "UTC")
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold(at(1), at(2), at(3), at(4), fold_seq = 1L)),
    constructor = list(type_id = "explicit"))
  calendars <- list(early_end = availability_sessions(3), late_start = availability_sessions(4, start = "2020-01-02"))
  for (case in names(calendars)) {
    snapshot <- availability_snapshot(sessions = calendars[[case]])
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    expect_error(ledgr::ledgr_run(exp), class = "ledgr_sessions_incomplete", label = case)
    expect_error(ledgr::ledgr_sweep(exp, data.frame(qty = 1)), class = "ledgr_sessions_incomplete", label = case)
    expect_error(ledgr:::ledgr_run_window(exp, window = ledgr:::ledgr_experiment_window(exp, at(1), at(4))),
      class = "ledgr_sessions_incomplete", label = case)
    expect_error(ledgr::ledgr_walk_forward(exp, ledgr::ledgr_grid_named(one = list(strategy = list())), folds,
      selection_rule = ledgr::ledgr_rule_argmax("annualized_return"), seed = 1L),
      class = "ledgr_sessions_incomplete", label = case)
    expect_identical(store_rows(snapshot$db_path, "SELECT COUNT(*) AS n FROM runs")$n, 0, label = case)
    expect_identical(store_rows(snapshot$db_path, "SELECT COUNT(*) AS n FROM walk_forward_sessions")$n, 0,
      label = case)
  }
  # The check reads the requested range: a late-start window on the covered sessions runs.
  inside <- ledgr:::ledgr_run_window(exp, window = ledgr:::ledgr_experiment_window(exp, at(2), at(4)), run_id = "inside")
  on.exit(close(inside), add = TRUE)
  expect_identical(ledgr::ledgr_results(inside, "equity")$ts_utc, at(2:4))
})

test_that("corporate-action facts alone keep a bar-native clock and split-adjusted holdings receive per-unit cash", {
  at <- as.POSIXct("2020-01-02 16:00:00", tz = "UTC")
  dividend <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "dividend", subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1.25, gross_cash_validated = TRUE,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "test"))
  snapshot <- availability_snapshot(families = list(dividend), sessions = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  expect_null(exp$availability)
  expect_output(print(ledgr::ledgr_experiment_plan(exp)), "bar_native", fixed = TRUE)
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  expect_null(bt$config$availability)
  expect_equal(tail(ledgr::ledgr_results(bt, "equity")$cash, 1), 102.5, tolerance = 0)
  expect_equal(tail(ledgr::ledgr_results(bt, "equity")$positions_value, 1), 20, tolerance = 0)
  # Refusing that same action at the first in-window pulse leaves the
  # opening position and no valuation. The source has no session table.
  refuse <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    corporate_action_policy = ledgr::ledgr_corporate_actions(cash_posting = "refuse"),
    cost_model = ledgr::ledgr_cost_zero())
  window <- ledgr:::ledgr_experiment_window(refuse, at, at + 86400)
  stopped <- ledgr:::ledgr_run_window(refuse, window = window)
  on.exit(close(stopped), add = TRUE)
  opened <- ledgr::ledgr_run_open(snapshot, stopped$run_id)
  on.exit(close(opened), add = TRUE)
  expect_identical(summary(opened, what = "completion")$stop_reason, "corporate_action_cash_refused")
  expect_identical(nrow(ledgr::ledgr_results(opened, "equity")), 0L)
  expect_identical(ledgr::ledgr_results(opened, "diagnostics"), ledgr::ledgr_results(stopped, "diagnostics"))
  active <- availability_snapshot(families = list(dividend))
  on.exit(ledgr::ledgr_snapshot_close(active), add = TRUE)
  declared <- ledgr::ledgr_run(ledgr::ledgr_experiment(active, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero()))
  on.exit(close(declared), add = TRUE)
  v <- summary(declared, what = "valuation")
  expect_identical(v$assumption_backed_families, "equity_corporate_actions")
  expect_match(paste(v$assumption_reasons, collapse = " "), "knowledge_assume_effective", fixed = TRUE)
})
