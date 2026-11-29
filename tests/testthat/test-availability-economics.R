availability_economics_snapshot <- function(ids,
                                              days = 4L,
                                              bars = NULL,
                                              membership = NULL,
                                              status = NULL,
                                              lifetime = NULL,
                                              session_open = "09:30:00",
                                              session_close = "16:00:00") {
  dates <- as.Date("2020-01-01") + seq_len(days) - 1L
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = session_open,
      session_close = session_close,
      knowledge_time = as.POSIXct(dates, tz = "UTC") - 1
    ),
    venue_id = "XNYS"
  )
  if (is.null(bars)) {
    grid <- expand.grid(
      instrument_id = ids,
      day = seq_len(days),
      KEEP.OUT.ATTRS = FALSE,
      stringsAsFactors = FALSE
    )
    bars <- data.frame(
      ts_utc = as.POSIXct(paste(dates[grid$day], session_close), tz = "UTC"),
      instrument_id = grid$instrument_id,
      open = 100,
      high = 101,
      low = 99,
      close = 100,
      volume = 1000
    )
  }
  families <- list(sessions)
  if (!is.null(membership)) families <- c(families, list(membership))
  if (!is.null(status)) families <- c(families, list(status))
  if (!is.null(lifetime)) families <- c(families, list(lifetime))
  ledgr_snapshot_from_df(
    bars,
    instruments_df = data.frame(instrument_id = ids),
    facts = do.call(ledgr_facts, families), price_basis = "split_adjusted"
  )
}

availability_economics_tables <- function(bt) {
  opened <- ledgr_test_open_duckdb(bt$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  list(
    run = DBI::dbGetQuery(opened$con, "SELECT status FROM runs WHERE run_id = ?", params = list(bt$run_id)),
    completion = DBI::dbGetQuery(opened$con, "SELECT * FROM run_completion WHERE run_id = ?", params = list(bt$run_id)),
    diagnostics = as.data.frame(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)),
    events = DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(bt$run_id)),
    equity = DBI::dbGetQuery(opened$con, "SELECT * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc", params = list(bt$run_id))
  )
}

# ledgr-test-profile: heavy_protocol
testthat::test_that("execution facts resolve at the declared next opening", {
  opening <- as.POSIXct("2020-01-02 14:30:00", tz = "UTC")
  cases <- list(
    known_at_open = list(
      from = "2020-01-02 12:00:00",
      to = "2020-01-02 16:00:00",
      known = "2020-01-01 20:00:00",
      fills = 0L,
      reason = "trading_halted"
    ),
    later_effective = list(
      from = "2020-01-02 18:00:00",
      to = "2020-01-02 23:00:00",
      known = "2020-01-01 20:00:00",
      fills = 1L,
      reason = ""
    ),
    ended_before_open = list(
      from = "2020-01-02 12:00:00",
      to = "2020-01-02 14:29:00",
      known = "2020-01-01 20:00:00",
      fills = 1L,
      reason = ""
    ),
    later_known = list(
      from = "2020-01-02 12:00:00",
      to = "2020-01-02 23:00:00",
      known = "2020-01-02 15:00:00",
      fills = 1L,
      reason = ""
    )
  )

  for (name in names(cases)) {
    case <- cases[[name]]
    status <- ledgr_facts_trading_status(data.frame(
      instrument_id = c("AAA", "AAA"),
      effective_from = as.POSIXct(c("2020-01-01 00:00:00", case$from), tz = "UTC"),
      effective_to = as.POSIXct(c(NA_character_, case$to), tz = "UTC"),
      knowledge_time = as.POSIXct(c("2019-12-31 00:00:00", case$known), tz = "UTC"),
      status = c("active", "halted"),
      source = c("baseline", "exchange"),
      precedence = c(1L, 2L),
      stringsAsFactors = FALSE
    ))
    dates <- as.Date("2020-01-01") + 0:2
    bars <- data.frame(
      ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"),
      instrument_id = "AAA",
      open = c(100, 111, 120),
      high = c(101, 112, 121),
      low = c(99, 110, 119),
      close = c(100, 111, 120),
      volume = 1000,
      stringsAsFactors = FALSE
    )
    snapshot <- availability_economics_snapshot(
      "AAA",
      days = 3L,
      bars = bars,
      status = status,
      session_open = "14:30:00",
      session_close = "21:00:00"
    )
    strategy <- function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T21:00:00Z")) c(AAA = 1) else ctx$hold()
    }
    bt <- ledgr_run(
      ledgr_experiment(opening = ledgr_opening(cash = 100000),
        snapshot,
        strategy,
        valuation_policy = ledgr_valuation_stale(1),
        cost_model = ledgr_cost_zero()
      ),
      run_id = paste0("opening-cutoff-", name)
    )
    stored <- availability_economics_tables(bt)
    fill_rows <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
    execution <- stored$diagnostics[
      stored$diagnostics$stage == "execution" & stored$diagnostics$instrument_id == "AAA",
      ,
      drop = FALSE
    ][1L, ]

    testthat::expect_equal(nrow(fill_rows), case$fills, info = name)
    testthat::expect_identical(execution$reason_code[[1L]], case$reason, info = name)
    testthat::expect_equal(
      as.POSIXct(execution$execution_ts_utc[[1L]], tz = "UTC"),
      opening,
      info = name
    )
    if (case$fills == 1L) {
      testthat::expect_equal(fill_rows$price[[1L]], 111, info = name)
      testthat::expect_equal(
        as.POSIXct(fill_rows$ts_utc[[1L]], tz = "UTC"),
        opening,
        info = name
      )
    }
    close(bt)
    ledgr_snapshot_close(snapshot)
  }
})

# ledgr-test-profile: review
testthat::test_that("lifetime restrictions also resolve at the declared opening", {
  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = as.POSIXct("2020-01-02 12:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-01 20:00:00", tz = "UTC"),
    assertion = "known_inactive"
  ))
  snapshot <- availability_economics_snapshot(
    "AAA",
    days = 3L,
    lifetime = lifetime,
    session_open = "14:30:00",
    session_close = "21:00:00"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T21:00:00Z")) c(AAA = 1) else ctx$hold()
    },
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "opening-cutoff-lifetime")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  row <- stored$diagnostics[
    stored$diagnostics$stage == "execution" &
      stored$diagnostics$instrument_id == "AAA",
    ,
    drop = FALSE
  ][1L, ]

  testthat::expect_equal(nrow(stored$events[stored$events$event_type == "FILL", ]), 0L)
  testthat::expect_identical(row$reason_code[[1L]], "lifetime_inactive")
  testthat::expect_equal(
    as.POSIXct(row$execution_ts_utc[[1L]], tz = "UTC"),
    as.POSIXct("2020-01-02 14:30:00", tz = "UTC")
  )
})

# ledgr-test-profile: review
testthat::test_that("the terminal availability decision has no execution opportunity", {
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) c(AAA = 1) else ctx$flat()
    },
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "terminal-no-opening")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  final_row <- stored$diagnostics[
    stored$diagnostics$stage == "execution" &
      stored$diagnostics$reason_code == "final_pulse_no_execution",
    ,
    drop = FALSE
  ]

  testthat::expect_equal(nrow(stored$events[stored$events$event_type == "FILL", ]), 0L)
  testthat::expect_equal(nrow(final_row), 1L)
  testthat::expect_true(is.na(final_row$execution_ts_utc[[1L]]))
})

testthat::test_that("availability target rules and post-risk closure fail closed", {
  view <- list(
    member = c(MEMBER = TRUE, FORMER = FALSE, HALTED = TRUE),
    target_restricted = c(MEMBER = FALSE, FORMER = FALSE, HALTED = TRUE)
  )
  current <- c(MEMBER = 0, FORMER = 10, HALTED = 4)
  good <- c(MEMBER = 2, FORMER = 5, HALTED = 0)
  testthat::expect_invisible(
    ledgr:::ledgr_availability_validate_strategy_targets(good, current, view)
  )
  testthat::expect_error(
    ledgr:::ledgr_availability_validate_strategy_targets(
      c(MEMBER = 2, FORMER = 11, HALTED = 0), current, view
    ),
    class = "ledgr_nonmember_exposure_increase"
  )
  testthat::expect_error(
    ledgr:::ledgr_availability_validate_strategy_targets(
      c(MEMBER = 2, FORMER = 5, HALTED = 2), current, view
    ),
    class = "ledgr_restricted_target"
  )
  testthat::expect_invisible(
    ledgr:::ledgr_availability_validate_post_risk(c(A = 0, B = 3), c(A = -2, B = 5))
  )
  testthat::expect_error(
    ledgr:::ledgr_availability_validate_post_risk(c(A = 3), c(A = 2)),
    class = "ledgr_post_risk_inadmissible"
  )
  testthat::expect_invisible(
    ledgr:::ledgr_availability_validate_short_exposure(c(A = -2, B = 1), c(A = -2, B = 0))
  )
  testthat::expect_error(
    ledgr:::ledgr_availability_validate_short_exposure(c(A = -3), c(A = -2)),
    class = "ledgr_short_exposure_unsupported"
  )
  testthat::expect_error(
    ledgr:::ledgr_availability_validate_short_exposure(c(A = -1e-9), c(A = 0)),
    class = "ledgr_short_exposure_unsupported"
  )
})

testthat::test_that("active rebalance preserves held nonmembers and reserves exposure", {
  ctx <- list(
    universe = c("FORMER", "MEMBER"),
    members = "MEMBER",
    availability_active = TRUE,
    equity = 1000,
    position = c(FORMER = 3, MEMBER = 0),
    close = c(FORMER = NA, MEMBER = 50),
    holding_value = c(FORMER = 300, MEMBER = 0),
    buyable = c(FORMER = FALSE, MEMBER = TRUE),
    member = c(FORMER = FALSE, MEMBER = TRUE)
  )
  target <- ledgr_target_rebalance(
    ctx,
    weights = c(MEMBER = 1),
    keep = "FORMER",
    capital_base = "remaining_equity"
  )
  testthat::expect_identical(c(target), c(FORMER = 3, MEMBER = 14))

  # Cut 10: an unpriced, unheld member is skipped at zero instead of failing.
  ctx$close[["MEMBER"]] <- NA_real_
  skipped <- ledgr_target_rebalance(
    ctx,
    weights = c(MEMBER = 1),
    keep = "FORMER",
    capital_base = "remaining_equity"
  )
  testthat::expect_identical(c(skipped), c(FORMER = 3, MEMBER = 0))
  testthat::expect_identical(attr(skipped, "sizing_skipped"), "MEMBER")
})

# LDG-3166 (design note Section 5, category 4): the typed affordability scan
# through the availability planner, with the same inputs. Rows are given in
# decision order; the resolver keeps each given price and charges no fee, as
# the original entries did; `blocked` names candidates whose execution view
# restricts them for trading_halted.
availability_plan <- function(ids, current, target, price, cash, blocked = character()) {
  n <- length(ids)
  restricted <- ids %in% blocked
  view <- ledgr:::ledgr_carrier_segments(n, which(restricted), rep(5L, sum(restricted)))
  ledgr:::ledgr_plan_pulse(
    context_pos = seq_len(n), target_qty = target, position = current, actionable_k = seq_len(n),
    member = rep(TRUE, n),
    exec_ts = 1577923200, next_open = price,
    execution_view = list(member = rep(TRUE, n), restricted = restricted, reason_offset = view$offset,
      reason_count = view$count, reason_code = view$code),
    epoch_valid = TRUE,
    cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr_cost_zero(), price_round_digits = 16L),
    cash = cash,
    instrument_ids = ids
  )
}

testthat::test_that("affordability credits accepted reductions before purchases", {
  ids <- c("BUY_EXACT", "SELL", "BUY_EXTRA")
  out <- availability_plan(ids, c(0, 10, 0), c(10, 0, 1), c(10, 10, 10), cash = 0)
  # Accepted rows in decision order (M4 would publish them in scan order).
  testthat::expect_identical(ids[out$fill$pos], c("BUY_EXACT", "SELL"))
  testthat::expect_identical(ledgr:::.ledgr_plan_reason_levels[out$rejection$primary], "insufficient_cash")
  testthat::expect_equal(out$expected_final_cash, 0, tolerance = 1e-12)
  permuted <- availability_plan(rev(ids), c(0, 10, 0), c(1, 0, 10), c(10, 10, 10), cash = 0)
  testthat::expect_setequal(rev(ids)[permuted$fill$pos], c("BUY_EXACT", "SELL"))
  testthat::expect_equal(permuted$expected_final_cash, out$expected_final_cash, tolerance = 1e-12)
  boundary <- availability_plan("BUY_EXACT", 0, 1, 5e-9, cash = 0)
  testthat::expect_length(boundary$fill$k, 1L)
  testthat::expect_equal(boundary$expected_final_cash, -5e-9, tolerance = 1e-15)
  blocked <- availability_plan("BUY_EXACT", 0, 10, 10, cash = 0, blocked = "BUY_EXACT")
  testthat::expect_identical(
    ledgr:::ledgr_carrier_segment_text(blocked$rejection$reason_offset, blocked$rejection$reason_count,
      blocked$rejection$reason_code, ledgr:::.ledgr_plan_reason_levels)$reasons,
    "trading_halted|insufficient_cash"
  )
})

# ledgr-test-profile: review
testthat::test_that("availability short guard runs after explicit long-only risk", {
  snapshot <- availability_economics_snapshot(c("AAA", "BBB"), days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  short_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) c(AAA = -1, BBB = 5),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  testthat::expect_error(
    ledgr_run(short_exp, run_id = "active-short-rejected"),
    class = "ledgr_short_exposure_unsupported"
  )
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  failed_events <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM ledger_events WHERE run_id = 'active-short-rejected'"
  )
  ledgr_test_close_duckdb(opened$con, opened$drv)
  testthat::expect_equal(nrow(failed_events), 0L)
  long_only_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) stats::setNames(rep(-1, length(ctx$universe)), ctx$universe),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_chain(ledgr_risk_long_only())
  )
  bt <- ledgr_run(long_only_exp, run_id = "active-short-clipped")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(availability_economics_tables(bt)$run$status, "DONE")
})

testthat::test_that("existing short holdings may hold or consume cash to cover", {
  testthat::expect_invisible(
    ledgr:::ledgr_availability_validate_short_exposure(c(AAA = -2), c(AAA = -2))
  )
  # LDG-3166 (category 4): the typed affordability scan, same inputs.
  out <- availability_plan("AAA", -2, -1, 100, cash = 100)
  testthat::expect_length(out$fill$k, 1L)
  testthat::expect_equal(out$expected_final_cash, 0)
})

# ledgr-test-profile: review
testthat::test_that("new positive exposure without a risk mark stops before fills", {
  dates <- as.Date("2020-01-01") + 0:3
  bars <- data.frame(
    ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"),
    instrument_id = "CLOCK",
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(c("AAA", "CLOCK"), bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) c(AAA = 1, CLOCK = 0),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "risk-mark-unavailable")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "risk_mark_unavailable")
  testthat::expect_false(any(stored$events$event_type == "FILL"))
  testthat::expect_true(any(stored$diagnostics$reason_code == "risk_mark_unavailable"))
})

# ledgr-test-profile: review
testthat::test_that("stale valuation marks feed max-weight without pricing execution", {
  dates <- as.Date("2020-01-01") + 0:3
  bars <- data.frame(
    ts_utc = as.POSIXct(paste(c(dates[[1L]], dates), "16:00:00"), tz = "UTC"),
    instrument_id = c("AAA", rep("CLOCK", 4L)),
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(c("AAA", "CLOCK"), bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
        c(AAA = 10, CLOCK = 0)
      } else {
        ctx$hold()
      }
    },
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 100)),
    # AAA is priced only on the first of four sessions, so its mark ages by one
    # per session. The horizon must span all four for this test to stay about
    # stale marks feeding max-weight; at 2 the run would stop on horizon
    # exhaustion instead, which is covered separately below.
    valuation_policy = ledgr_valuation_stale(3),
    cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_chain(ledgr_risk_max_weight(0.2))
  )
  bt <- ledgr_run(exp, run_id = "stale-risk-mark")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "DONE")
  stale <- stored$diagnostics[
    stored$diagnostics$instrument_id == "AAA" &
      !is.na(stored$diagnostics$mark_age) & stored$diagnostics$mark_age > 0,
    ,
    drop = FALSE
  ]
  testthat::expect_true(nrow(stale) > 0L)
  testthat::expect_true(all(stale$mark_source == "stale_close"))
  testthat::expect_true(all(is.na(stale$price[stale$stage == "execution"])))
  testthat::expect_true(any(stale$reason_code == "stale_mark_reduction"))
  testthat::expect_identical(
    ledgr_run_info(snapshot, bt$run_id)$risk_chain_hash,
    exp$risk_chain_hash
  )
})

# ledgr-test-profile: review
testthat::test_that("venue sessions age marks across a whole-feed outage", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  bars <- data.frame(
    ts_utc = dates[c(1L, 4L)],
    instrument_id = "AAA",
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot("AAA", days = 4L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "whole-feed-outage")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_identical(
    as.POSIXct(stored$completion$achieved_end_utc, tz = "UTC"),
    dates[[2L]]
  )
})

# ledgr-test-profile: review
testthat::test_that("current-mark-only valuation stops on the first missing session", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  bars <- data.frame(
    ts_utc = dates[c(1L, 3L)],
    instrument_id = "AAA",
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot("AAA", days = 3L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "current-mark-only")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$mark_age, 1L)
})

# ledgr-test-profile: review
testthat::test_that("an unlabeled known-inactive holding stops before it can freeze", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = dates[[2L]],
    knowledge_time = dates[[2L]] - 1,
    assertion = "known_inactive"
  ))
  bars <- data.frame(
    ts_utc = dates[c(1L, 4L)],
    instrument_id = "AAA",
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(
    "AAA",
    days = 4L,
    bars = bars,
    lifetime = lifetime
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "inactive-mark-aging")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "terminal_settlement_unsupported")
  testthat::expect_identical(stop_row$mark_age, 1L)
  testthat::expect_false(any(stored$diagnostics$outcome == "frozen"))
  testthat::expect_identical(
    stop_row$reasons,
    "terminal_settlement_unsupported|terminal_label_missing"
  )
})

# ledgr-test-profile: review
testthat::test_that("valuation exhaustion commits an incomplete direct-run prefix", {
  dates <- as.Date("2020-01-01") + 0:4
  bars <- data.frame(
    ts_utc = as.POSIXct(paste(c(dates[1:2], dates), "16:00:00"), tz = "UTC"),
    instrument_id = c(rep("AAA", 2L), rep("CLOCK", 5L)),
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(c("AAA", "CLOCK"), days = 5L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(AAA = 2, CLOCK = 0) else ctx$hold()
    },
    opening = ledgr_opening(cash = 1000),
    valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "valuation-exhaustion")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_false(stored$completion$complete_performance)
  testthat::expect_equal(stored$completion$affected_exposure, 200)
  testthat::expect_identical(stored$completion$affected_exposure_basis, "last_accepted_close_gross")
  testthat::expect_equal(nrow(ledgr_results(bt, "equity")), 3L)
  testthat::expect_identical(
    as.POSIXct(stored$completion$last_fully_valued_ts_utc, tz = "UTC"),
    as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  )
  testthat::expect_identical(
    as.POSIXct(stored$completion$last_executed_ts_utc, tz = "UTC"),
    as.POSIXct("2020-01-02 09:30:00", tz = "UTC")
  )
  testthat::expect_true(any(stored$events$event_type == "FILL"))
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$reason_code, "valuation_horizon_exhausted")
  testthat::expect_equal(stop_row$quantity, 2)
  testthat::expect_equal(stop_row$price, 100)
})

# ledgr-test-profile: review
testthat::test_that("terminal assertions stop without fabricated settlement", {
  terminal <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-02 15:59:59", tz = "UTC"),
    assertion = "known_inactive",
    terminal_event = "delisted"
  ))
  snapshot <- availability_economics_snapshot("AAA", days = 3L, lifetime = terminal)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(2),
    corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "terminal-settlement")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "terminal_settlement_unsupported")
  testthat::expect_false(any(stored$events$ts_utc >= as.POSIXct("2020-01-02 16:00:00", tz = "UTC")))
})

testthat::test_that("affected exposure is gross and missing references fail closed", {
  valuation <- list(
    reference = c(LONG = 100, SHORT = 40, MISSING = NA_real_),
    source_ts = stats::setNames(as.POSIXct(rep("2020-01-01", 3L), tz = "UTC"), c("LONG", "SHORT", "MISSING")),
    age = c(LONG = 0L, SHORT = 2L, MISSING = NA_integer_),
    permissible = c(LONG = TRUE, SHORT = FALSE, MISSING = FALSE)
  )
  gross <- ledgr:::ledgr_availability_affected_exposure(
    c("LONG", "SHORT", "LONG"),
    c(LONG = 10, SHORT = -5),
    valuation
  )
  testthat::expect_equal(gross$value, 1200)
  testthat::expect_equal(length(gross$details), 2L)
  testthat::expect_false(gross$details[[2L]]$mark_permissible)
  testthat::expect_true(is.na(ledgr:::ledgr_availability_affected_exposure(
    c("LONG", "MISSING"),
    c(LONG = 10, MISSING = 1),
    valuation
  )$value))
  testthat::expect_equal(ledgr:::ledgr_availability_affected_exposure(
    character(), c(LONG = 10), valuation
  )$value, 0)
  testthat::expect_true(is.na(ledgr:::ledgr_availability_affected_exposure(
    NULL, c(LONG = 10), valuation
  )$value))
})

# ledgr-test-profile: review
testthat::test_that("a rejected sale never funds an unrelated purchase", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = c("SELL", "SELL", "BUY"),
    effective_from = c(openings[[1L]], openings[[2L]], openings[[1L]]),
    effective_to = c(openings[[2L]], as.POSIXct(NA, tz = "UTC"), as.POSIXct(NA, tz = "UTC")),
    knowledge_time = c(openings[[1L]] - 1, openings[[2L]] - 1, openings[[1L]] - 1),
    status = c("active", "halted", "active"),
    source = "exchange",
    precedence = 1L
  ))
  snapshot <- availability_economics_snapshot(c("SELL", "BUY"), days = 3L, status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(SELL = 0, BUY = 10) else ctx$hold()
  }
  exp <- ledgr_experiment(
    snapshot,
    strategy,
    opening = ledgr_opening(cash = 1, positions = c(SELL = 10), cost_basis = c(SELL = 100)),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "rejected-sale-no-funding")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  executed <- stored$events[stored$events$ts_utc >= dates[[2L]], , drop = FALSE]
  testthat::expect_equal(nrow(executed), 0L)
  execution <- stored$diagnostics[stored$diagnostics$stage == "execution", , drop = FALSE]
  testthat::expect_setequal(execution$reason_code, c("trading_halted", "insufficient_cash"))
})

# ledgr-test-profile: review
testthat::test_that("a blocked exit executes only after a new zero target", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = rep("AAA", 3L),
    effective_from = openings[1:3],
    effective_to = c(openings[[2L]], openings[[3L]], as.POSIXct(NA, tz = "UTC")),
    knowledge_time = openings[1:3] - 1,
    status = c("active", "halted", "active"),
    source = "exchange",
    precedence = 1L
  ))
  snapshot <- availability_economics_snapshot("AAA", days = 4L, status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$flat(),
    opening = ledgr_opening(cash = 1, positions = c(AAA = 2), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "blocked-exit-retry")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  execution <- stored$diagnostics[stored$diagnostics$stage == "execution", , drop = FALSE]
  testthat::expect_identical(execution$outcome, c("no_fill", "filled"))
  testthat::expect_identical(execution$reason_code, c("trading_halted", ""))
  fill <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
  testthat::expect_equal(nrow(fill), 1L)
  testthat::expect_equal(fill$qty, 2)
  testthat::expect_identical(fill$ts_utc, openings[[3L]])
})

# ledgr-test-profile: review
testthat::test_that("execution diagnostics retain ordered gate reasons", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = c("AAA", "AAA"),
    effective_from = openings[1:2],
    effective_to = c(openings[[2L]], as.POSIXct(NA, tz = "UTC")),
    knowledge_time = openings[1:2] - 1,
    status = c("active", "halted"),
    source = "exchange",
    precedence = 1L
  ))
  bars <- data.frame(
    ts_utc = dates[c(1L, 3L)],
    instrument_id = "AAA",
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot("AAA", days = 3L, bars = bars, status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(AAA = 1) else ctx$hold()
    },
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "ordered-execution-reasons")
  on.exit(close(bt), add = TRUE)
  diagnostics <- availability_economics_tables(bt)$diagnostics
  row <- diagnostics[
    diagnostics$stage == "execution" & diagnostics$instrument_id == "AAA",
    ,
    drop = FALSE
  ]
  testthat::expect_identical(row$reason_code[[1L]], "trading_halted")
  testthat::expect_identical(row$reasons[[1L]], "trading_halted|execution_bar_missing")
})

# ledgr-test-profile: review
testthat::test_that("execution-time membership changes are diagnostic only", {
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  membership <- ledgr_facts_membership_snapshots(
    data.frame(
      instrument_id = c("AAA", NA_character_),
      effective_from = c(dates[[1L]], openings[[2L]]),
      knowledge_time = c(dates[[1L]] - 1, openings[[2L]] - 1)
    ),
    universe_id = "changing",
    complete = TRUE
  )
  snapshot <- availability_economics_snapshot("AAA", days = 3L, membership = membership)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(AAA = 1) else ctx$hold()
    },
    universe = ledgr_universe_members("changing"),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "membership-change-diagnostic")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "DONE")
  filled <- stored$diagnostics[
    stored$diagnostics$stage == "execution" & stored$diagnostics$outcome == "filled",
    ,
    drop = FALSE
  ]
  testthat::expect_identical(filled$reason_code[[1L]], "membership_changed_before_execution")
  testthat::expect_true(any(stored$events$event_type == "FILL"))
})

# ledgr-test-profile: review
testthat::test_that("decision traces replace a failed attempt on fresh restart", {
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  prior_interrupt <- getOption("ledgr.test.availability.interrupt", FALSE)
  on.exit(options(ledgr.test.availability.interrupt = prior_interrupt), add = TRUE)
  strategy <- function(ctx, params) {
    if (isTRUE(getOption("ledgr.test.availability.interrupt", FALSE)) &&
        identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
      rlang::interrupt()
    }
    ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  options(ledgr.test.availability.interrupt = TRUE)
  got <- tryCatch(
    ledgr_run(exp, run_id = "availability-interrupted"),
    interrupt = function(e) "interrupted"
  )
  testthat::expect_identical(got, "interrupted")
  first_stored <- availability_economics_tables(list(
    db_path = snapshot$db_path,
    run_id = "availability-interrupted"
  ))
  first_diagnostics <- first_stored$diagnostics
  testthat::expect_identical(first_stored$run$status, "FAILED")
  testthat::expect_equal(nrow(first_stored$completion), 0L)
  testthat::expect_identical(nrow(first_diagnostics), 0L)
  testthat::expect_equal(nrow(first_stored$equity), 0L)
  options(ledgr.test.availability.interrupt = FALSE)
  restarted <- ledgr_run(exp, run_id = "availability-interrupted")
  on.exit(close(restarted), add = TRUE)
  restarted_stored <- availability_economics_tables(restarted)
  testthat::expect_identical(restarted_stored$run$status, "DONE")
  testthat::expect_equal(nrow(restarted_stored$completion), 1L)
  testthat::expect_equal(nrow(restarted_stored$equity), 3L)
  testthat::expect_identical(
    as.numeric(as.POSIXct(restarted_stored$equity$ts_utc, tz = "UTC")),
    as.numeric(as.POSIXct(
      paste(as.Date("2020-01-01") + 0:2, "16:00:00"),
      tz = "UTC"
    ))
  )
  testthat::expect_false(any(restarted_stored$diagnostics$reason_code == "fold_exception"))
  testthat::expect_identical(
    restarted_stored$diagnostics$diagnostic_seq,
    seq_len(nrow(restarted_stored$diagnostics))
  )
  reopened <- ledgr_run_open(snapshot, "availability-interrupted")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_equal(nrow(ledgr_compute_equity_curve(reopened)), 3L)
})

# ledgr-test-profile: review
testthat::test_that("unexpected fold errors roll back economics and retain error diagnostics", {
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) stop("injected fold failure")
      c(AAA = 1)
    },
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  testthat::expect_error(
    ledgr_run(exp, run_id = "unexpected-fold-error"),
    "injected fold failure"
  )
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  run <- DBI::dbGetQuery(
    opened$con,
    "SELECT status FROM runs WHERE run_id = 'unexpected-fold-error'"
  )
  events <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM ledger_events WHERE run_id = 'unexpected-fold-error'"
  )
  diagnostics <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_diagnostics WHERE run_id = 'unexpected-fold-error'"
  )
  completion <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_completion WHERE run_id = 'unexpected-fold-error'"
  )
  testthat::expect_identical(run$status, "FAILED")
  testthat::expect_equal(nrow(events), 0L)
  testthat::expect_equal(nrow(completion), 0L)
  testthat::expect_equal(nrow(diagnostics), 1L)
  testthat::expect_identical(diagnostics$stage, "strategy")
  testthat::expect_identical(diagnostics$outcome, "error")
  testthat::expect_identical(diagnostics$reason_code, "fold_exception")
})

# ledgr-test-profile: review
testthat::test_that("[LTB-0282] availability exception stages retain baseline labels", {
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  hold_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) ctx$hold(),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  # Seam seed v3 Section 7.2 R009: the fold's one context builder,
  # ledgr_pulse_context_build (S1), raises the test-only context fault on its
  # first call inside an active P2 window (S2 p2_decide). The fault comes
  # before live$cur_stage becomes "strategy", so the stored stage stays
  # "valuation". Builder calls outside the fold window are not counted.
  original_build <- ledgr:::ledgr_pulse_context_build
  in_p2 <- FALSE
  fold_builds <- 0L
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(
    enter = function(ev) in_p2 <<- TRUE,
    exit = function(ev, value) {
      in_p2 <<- FALSE
      value
    }
  )))
  testthat::expect_error(
    testthat::with_mocked_bindings(
      ledgr_run(hold_experiment, run_id = "p2-context-stage"),
      ledgr_pulse_context_build = function(...) {
        if (in_p2) {
          fold_builds <<- fold_builds + 1L
          rlang::abort("injected context failure", class = "ledgr_test_context_failure")
        }
        original_build(...)
      },
      .package = "ledgr"
    ),
    class = "ledgr_test_context_failure"
  )
  ledgr_test_probe_check(rec, fired = "p2_decide", counts = c(p2_decide = 1L))
  # Builder calls in the active fold through the fault equal the decided
  # pulses reached.
  testthat::expect_identical(fold_builds, length(ledgr_test_probe_events(rec, "p2_decide", "enter")))
  p2_errors <- ledgr_test_probe_events(rec, "p2_decide", "error")
  testthat::expect_length(p2_errors, 1L)
  testthat::expect_true("ledgr_test_context_failure" %in% p2_errors[[1L]]$error$class)

  state_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      list(
        targets = ctx$hold(), state_update = list(step = 1L)
      )
    },
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(step = 0L)
  )
  original_apply <- ledgr:::ledgr_strategy_state_apply_values
  testthat::expect_error(
    testthat::with_mocked_bindings(
      ledgr_run(state_experiment, run_id = "p5-state-stage"),
      ledgr_strategy_state_apply_values = function(previous, update, ...) {
        if (identical(update$step, 1L)) {
          rlang::abort("injected state failure", class = "ledgr_test_state_failure")
        }
        original_apply(previous, update, ...)
      },
      .package = "ledgr"
    ),
    class = "ledgr_test_state_failure"
  )

  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  stages <- DBI::dbGetQuery(
    opened$con,
    paste0(
      "SELECT run_id, stage FROM run_diagnostics ",
      "WHERE run_id IN ('p2-context-stage', 'p5-state-stage') ",
      "ORDER BY run_id"
    )
  )
  testthat::expect_identical(
    stages,
    data.frame(
      run_id = c("p2-context-stage", "p5-state-stage"),
      stage = c("valuation", "accounting"),
      stringsAsFactors = FALSE
    )
  )
})

# ledgr-test-profile: review
testthat::test_that("prepared valuation and linear event growth coexist in one eventful fold", {
  dates <- as.Date("2020-01-01") + 0:3
  closes <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  membership_input <- data.frame(
    effective_from = as.POSIXct(paste(dates[1:2], "00:00:00"), tz = "UTC"),
    knowledge_time = as.POSIXct(paste(dates[1:2] - 1, "23:00:00"), tz = "UTC"),
    source = "combined_case",
    stringsAsFactors = FALSE
  )
  membership_input$members <- list(c("AAA", "BBB"), "BBB")
  membership <- ledgr_facts_membership_snapshots(
    membership_input,
    "combined",
    complete = TRUE
  )
  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = "BBB",
    effective_from = closes[[4L]],
    knowledge_time = closes[[4L]] - 1,
    assertion = "known_inactive",
    terminal_event = "delisted",
    source = "combined_case"
  ))
  grid <- expand.grid(
    instrument_id = c("AAA", "BBB"),
    day = seq_along(dates),
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  grid <- grid[!(grid$instrument_id == "AAA" & grid$day == 3L), , drop = FALSE]
  bars <- data.frame(
    ts_utc = closes[grid$day],
    instrument_id = grid$instrument_id,
    open = 100 + grid$day,
    high = 101 + grid$day,
    low = 99 + grid$day,
    close = 100 + grid$day,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(
    c("AAA", "BBB"),
    days = 4L,
    bars = bars,
    membership = membership,
    lifetime = lifetime
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) {
      target[c("AAA", "BBB")] <- c(2, 1)
    } else if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
      target[["BBB"]] <- 0
    } else if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) {
      target[c("AAA", "BBB")] <- c(0, 1)
    }
    target
  }
  experiment <- ledgr_experiment(
    snapshot,
    strategy,
    universe = ledgr_universe_members("combined"),
    valuation_policy = ledgr_valuation_stale(1L),
    corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse"),
    cost_model = ledgr_cost_fixed_fee(0.5),
    opening = ledgr_opening(cash = 1000)
  )

  # Seam seed v3 Section 7.2 R010: the fold's run-long fill record starts at
  # capacity 2 (S2 envelope replace of fcap) and its growths are counted on
  # the grow closure (S2 wrap; calls whose record is the fill record).
  growths <- 0L
  rec <- ledgr_test_fold_probe(
    replace = list(list(id = "fcap", where = "<envelope>", old = quote(fcap <- 1024L), new = quote(fcap <- 2L))),
    wrap = list(grow = list(exit = function(ev, value) {
      if ("evseq" %in% names(value)) growths <<- growths + 1L
      value
    }))
  )

  bt <- ledgr_run(experiment, run_id = "combined-linear-corrections")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(
    stored$completion$stop_reason,
    "terminal_settlement_unsupported"
  )
  testthat::expect_gte(growths, 2L)
  ledgr_test_probe_check(rec, fired = c("fcap", "grow"), counts = c(fcap = 1L))
  fills <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
  testthat::expect_equal(nrow(fills), 5L)
  testthat::expect_true(all(fills$fee == 0.5))
  testthat::expect_true(any(
    stored$diagnostics$instrument_id == "AAA" &
      stored$diagnostics$mark_source == "stale_close" &
      stored$diagnostics$mark_age == 1L
  ))
  testthat::expect_true(any(
    stored$diagnostics$instrument_id == "AAA" &
      stored$diagnostics$stage == "decision" &
      stored$diagnostics$quantity != 0
  ))
  testthat::expect_true(any(
    stored$diagnostics$reason_code == "membership_changed_before_execution"
  ))
  testthat::expect_identical(
    stored$diagnostics$reason_code[stored$diagnostics$outcome == "stopped"],
    "terminal_settlement_unsupported"
  )
  reopened <- ledgr_run_open(snapshot, "combined-linear-corrections")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(
    as.data.frame(ledgr_results(reopened, "ledger")),
    as.data.frame(ledgr_results(bt, "ledger"))
  )
})
