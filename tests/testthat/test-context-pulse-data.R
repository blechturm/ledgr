# Pulse data and axis-aligned accessors: the flat context's columns and
# refusals, its ownership, holding values and bar columns, entry and exit
# facts, and the causal history reads (frames, matrices, their metadata,
# requirements and weight alignment).
# contracts.md#contract-context-pulse-data
#
# Independent references: hand arithmetic on literal bars written beside each
# expectation, and the pin's recorded context-field refusals
# (fixtures/context/refusals.csv; PROVENANCE.md there).

# Eight venue sessions (Monday 2021-01-04 to Friday, then Tuesday to
# Thursday; closes at 21:00 UTC). AAA closes at 10 + k on session k; BBB at
# 20 + k with no print on sessions 3 and 4; CCC at 30 + k through session 5,
# then known inactive from session 6's open, a fact known only at session
# 7's open. One SMA(2) feature `fast`; the default history policy carries
# prices for up to five sessions.
history_days <- as.Date("2021-01-04") + c(0:4, 7:9)
history_axis <- as.POSIXct(paste(history_days, "21:00:00"), tz = "UTC")
history_iso <- format(history_axis, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

history_experiment <- function(policy = ledgr::ledgr_history_policy(),
                               features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2)),
                               strategy = function(ctx, params) ctx$hold()) {
  k <- 1:8
  snapshot <- session_snapshot(list(AAA = 10 + k, BBB = ifelse(k %in% 3:4, NA, 20 + k), CCC = ifelse(k <= 5, 30 + k, NA)),
    days = history_days,
    lifetime = data.frame(instrument_id = "CCC", effective_from = history_axis[[6L]] - 6.5 * 3600,
                          knowledge_time = history_axis[[7L]] - 6.5 * 3600, assertion = "known_inactive",
                          terminal_event = NA_character_))
  ledgr::ledgr_experiment(snapshot, strategy, universe = ledgr::ledgr_universe_members("u"), features = features,
    valuation_policy = ledgr::ledgr_valuation_stale(3), history_policy = policy,
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
}

# AAA and BBB on five daily bars (closes 10 + k and 20 + k), an SMA(2) alias.
flat_experiment <- function(strategy = function(ctx, params) ctx$hold(), opening = ledgr::ledgr_opening(cash = 1000)) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 1:5, BBB = 20 + 1:5)),
                                            db_path = tempfile(fileext = ".duckdb"))
  ledgr::ledgr_experiment(snapshot, strategy, features = ledgr::ledgr_feature_map(trend = ledgr::ledgr_ind_sma(2)),
                          opening = opening, cost_model = ledgr::ledgr_cost_zero())
}

test_that("a run's context is a flat view of asset columns, aliases and engine IDs on its universe, and a saved view keeps its pulse", {
  saved <- new.env()
  withCallingHandlers({
    exp <- flat_experiment(function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = ctx),
        class = c("decision_observed", "condition")))
      targets <- ctx$hold()
      targets[["AAA"]] <- 2
      targets
    })
    on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
    close(ledgr::ledgr_run(exp, run_id = "flat"))
    day3 <- saved[["2020-01-03T00:00:00Z"]]
    expect_true(all(c("open", "high", "low", "close", "volume", "position", "held", "member", "buyable", "holding_value",
                      "entry_price", "entry_at", "exit_at", "bars_since_entry", "bars_since_exit", "trend") %in% names(day3)))
    expect_identical(day3$universe, c("AAA", "BBB"))
    expect_identical(day3$close, c(AAA = 13, BBB = 23))
    expect_identical(day3$volume, c(AAA = 1000, BBB = 1000))
    # Day 1's target of 2 filled at day 2's open of 12.
    expect_identical(day3$position, c(AAA = 2, BBB = 0))
    expect_identical(day3$held, c(AAA = TRUE, BBB = FALSE))
    expect_identical(day3$holding_value, c(AAA = 26, BBB = 0))
    expect_identical(day3$cash, 1000 - 24)
    expect_identical(day3$trend, c(AAA = 12.5, BBB = 22.5))
    expect_identical(day3[["sma_2"]], day3$trend)
    # Day 1's view, read now, still shows day 1, also for columns it never read.
    day1 <- saved[["2020-01-01T00:00:00Z"]]
    expect_identical(day1$close, c(AAA = 11, BBB = 21))
    expect_identical(day1$position, c(AAA = 0, BBB = 0))
    expect_identical(day1$trend, c(AAA = NA_real_, BBB = NA_real_))
  }, decision_observed = function(event) {
    saved[[event$key]] <- event$value })
})

test_that("unknown, retired and private context names refuse with the recorded class and message", {
  exp <- flat_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-03T00:00:00Z")
  reads <- c(unknown_field = "returns_20", retired_feature = "feature", retired_features = "features",
             field__feature_ids = ".feature_ids", field__feature_projection = ".feature_projection",
             field__feature_pulse_idx = ".feature_pulse_idx", field__feature_table_current = ".feature_table_current",
             field_bar = "bar", field_bars = "bars", field_current_targets = "current_targets",
             field_feature_table = "feature_table", field_features = "features", field_features_wide = "features_wide",
             field_idx = "idx", field_missing_column = "missing_column", field_positions = "positions",
             field_safety_state = "safety_state", field_targets = "targets", field_tradable = "tradable", field_vec = "vec")
  for (id in names(reads)) {
    expect_identical(refusal_of(ctx[[reads[[id]]]]), refusal_record("context", id), label = id)
  }
  expect_error(ctx$returns_20, class = "ledgr_unknown_context_field")
})

test_that("editing a returned column or a hold target never changes the view", {
  exp <- flat_experiment(opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 3), cost_basis = c(AAA = 10)))
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T00:00:00Z")
  close <- ctx$close
  close[["AAA"]] <- 999
  targets <- ctx$hold()
  targets[["AAA"]] <- 0
  expect_identical(ctx$close, c(AAA = 12, BBB = 22))
  expect_identical(ctx$hold(), c(AAA = 3, BBB = 0))
  expect_identical(ctx$position, c(AAA = 3, BBB = 0))
  expect_identical(ctx$flat(), c(AAA = 0, BBB = 0))
  expect_identical(ctx$flat(2), c(AAA = 2, BBB = 2))
  expect_error(ctx$flat(default = NA_real_), "`default` must be a finite numeric scalar", fixed = TRUE)
})

test_that("holding_value is zero unheld, quantity times a permissible mark when held, and NA without one; bar columns are NA without a bar", {
  # BBB is held 2 from the opening; it prints 30 on session 1 and nothing on
  # sessions 2 and 3.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(30, NA, NA, 33)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(BBB = 2), cost_basis = c(BBB = 25)),
    cost_model = ledgr::ledgr_cost_zero())
  first <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-04T21:00:00Z")
  expect_identical(first$holding_value, c(AAA = 0, BBB = 60))
  # Session 3: BBB's session-1 close is a permissible stale mark for the
  # holding, but the flat bar columns stay empty without a bar.
  third <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-06T21:00:00Z")
  expect_identical(third$holding_value, c(AAA = 0, BBB = 60))
  expect_identical(third$close, c(AAA = 12, BBB = NA_real_))
  expect_identical(third$open, c(AAA = 12, BBB = NA_real_))
  expect_identical(third$volume, c(AAA = 100, BBB = NA_real_))

  # A held instrument with no mark at all (a hand-built context; a run stops
  # before it reaches such a pulse) has no holding value.
  ts <- "2020-01-02T00:00:00Z"
  unpriced <- ledgr:::ledgr_pulse_context(run_id = "unpriced", ts_utc = ts, universe = "AAA",
    bars = data.frame(instrument_id = "AAA", ts_utc = ts, open = NA_real_, high = NA_real_, low = NA_real_,
                      close = NA_real_, volume = NA_real_),
    positions = c(AAA = 2), cash = 100, equity = 100)
  expect_identical(unpriced$holding_value, c(AAA = NA_real_))
  expect_identical(unpriced$position, c(AAA = 2))
})

test_that("a shrinking decision axis leaks no names from an earlier context", {
  # AAA and BBB are members until session 3, AAA alone afterwards.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, 23)),
                               membership = list("1" = c("AAA", "BBB"), "3" = "AAA"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  saved <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = ctx),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, universe = ledgr::ledgr_universe_members("u"), features = ledgr::ledgr_feature_map(signal = ledgr::ledgr_ind_sma(2)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = "shrink"))
    early <- saved[["2021-01-05T21:00:00Z"]]
    later <- saved[["2021-01-06T21:00:00Z"]]
    expect_identical(early$universe, c("AAA", "BBB"))
    expect_identical(later$universe, "AAA")
    expect_identical(later$close, c(AAA = 12))
    expect_identical(later$signal, c(AAA = 11.5))
    expect_identical(later$member, c(AAA = TRUE))
    expect_error(later$signal[["BBB"]], "subscript out of bounds", fixed = TRUE)
    expect_identical(early$member, c(AAA = TRUE, BBB = TRUE))
  }, decision_observed = function(event) {
    saved[[event$key]] <- event$value })
})

test_that("entry and exit facts and bar ages follow the fills; additions and partial exits keep the entry anchor", {
  # AAA opens at 10 + k on day k. Targets 2, 3, 1, 0, 1 on days 1 to 5 fill
  # at the next opens: buy 2 at 12, buy 1 at 13, sell 2 at 14 (FIFO, the
  # lot of 12), sell 1 at 15, buy 1 at 16.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 1:6)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = list(position = ctx$position[["AAA"]], entry_price = ctx$entry_price[["AAA"]],
        entry_at = ctx$entry_at[["AAA"]], exit_at = ctx$exit_at[["AAA"]],
        since_entry = ctx$bars_since_entry[["AAA"]], since_exit = ctx$bars_since_exit[["AAA"]])),
        class = c("decision_observed", "condition")))
      day <- as.integer(substr(ctx$ts_utc, 9L, 10L))
      c(AAA = c(2, 3, 1, 0, 1, 1)[[day]])
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                   cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = "facts"))
    facts <- mget(sprintf("2020-01-%02dT00:00:00Z", 1:6), envir = seen)
    field <- function(name) unname(vapply(facts, function(x) as.numeric(x[[name]]), numeric(1)))
    at <- function(day) as.numeric(as.POSIXct(sprintf("2020-01-%02d", day), tz = "UTC"))
    expect_identical(field("position"), c(0, 2, 3, 1, 0, 1))
    # Remaining FIFO basis over held quantity: 24 / 2, 37 / 3, 13 / 1.
    expect_identical(field("entry_price")[2:4], c(12, 37 / 3, 13))
    expect_identical(field("entry_at"), c(NA, at(2), at(2), at(2), NA, at(6)))
    expect_identical(field("exit_at"), c(NA, NA, NA, NA, at(5), at(5)))
    expect_identical(field("since_entry")[c(2, 3, 4, 6)], c(0, 1, 2, 0))
    expect_identical(field("since_exit")[5:6], c(0, 1))
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("a supplied opening and a non-fill close carry no invented entry or exit", {
  # A is bought on day 1 (fill at day 2's open) and acquired for cash on day 4.
  pulses <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:5
  bars <- data.frame(ts_utc = pulses, instrument_id = "A", open = 10 + 0:5, high = 11 + 0:5, low = 9 + 0:5,
                     close = 10 + 0:5, volume = 1000)
  acquisition <- data.frame(fact_id = "a1", subtype = "cash_acquisition", parent_instrument_id = "A",
    entitlement_time = pulses[[4L]], effective_time = pulses[[4L]], knowledge_time = pulses[[1L]] - 3600, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 20, gross_cash_validated = TRUE,
    recipient_instrument_id = NA_character_, recipient_quantity_per_parent_unit = NA_real_,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "t")
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(as.Date(pulses), tz = "UTC") - 1), venue_id = "XNYS")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "A"),
    facts = ledgr::ledgr_facts(sessions, ledgr::ledgr_facts_equity_corporate_actions(acquisition)),
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = c(position = ctx$position[["A"]], entry_at = ctx$entry_at[["A"]], exit_at = ctx$exit_at[["A"]])),
        class = c("decision_observed", "condition")))
      targets <- ctx$hold()
      if (ctx$ts_utc == "2020-01-01T16:00:00Z") targets[["A"]] <- 4
      targets
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = "acquired"))
    bought <- seen[["2020-01-03T16:00:00Z"]]
    expect_identical(unname(bought), c(4, as.numeric(pulses[[2L]]), NA))
    after <- seen[["2020-01-05T16:00:00Z"]]
    expect_identical(unname(after), c(0, NA, NA))

    # An opening holding is a non-fill opening: its entry is unknown.
    opened <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 1000, positions = c(A = 2), cost_basis = c(A = 9)), cost_model = ledgr::ledgr_cost_zero())
    ctx <- ledgr::ledgr_pulse_snapshot(opened, ts_utc = "2020-01-02T16:00:00Z")
    expect_identical(names(ctx$entry_at), "A")
    expect_identical(as.numeric(ctx$entry_at), NA_real_)
    expect_identical(as.numeric(ctx$exit_at), NA_real_)
    expect_identical(ctx$entry_price, c(A = 9))
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("history frames and matrices return the hand values, their carry evidence and selection, and refuse malformed requests", {
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  wide <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf)
  expect_s3_class(wide, "ledgr_history")
  expect_identical(names(wide), c("ts_utc", "AAA", "BBB", "CCC"))
  expect_identical(as.numeric(wide$ts_utc), as.numeric(history_axis[1:5]))
  expect_identical(wide$AAA, c(11, 12, 13, 14, 15))
  # BBB's session-2 close of 22 is carried over its two missing prints.
  expect_identical(wide$BBB, c(21, 22, 22, 22, 25))
  expect_identical(wide$CCC, c(31, 32, 33, 34, 35))
  info <- ledgr::ledgr_history_info(wide)
  expect_s3_class(info, "ledgr_history_info")
  expect_identical(info$source, "bar:close")
  expect_identical(as.numeric(info$cutoff_utc), as.numeric(history_axis[[5L]]))
  expect_identical(as.numeric(info$data_start_utc), as.numeric(history_axis[[1L]]))
  expect_identical(as.numeric(info$window_start_utc), as.numeric(history_axis[[1L]]))
  expect_identical(info$requested_lookback, Inf)
  expect_identical(info$available_lookback, 5L)
  expect_identical(info$policy_identity$price_carry, 5L)
  selection <- as.data.frame(info$selection)
  expect_identical(selection$carried_input_count, c(0L, 2L, 0L))
  expect_identical(selection$carried_input_share, c(0, 0.4, 0))

  long <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long")
  expect_identical(names(long)[1:4], c("ts_utc", "instrument_id", "source", "value"))
  expect_identical(unique(long$source), "bar:close")
  bbb <- long[long$instrument_id == "BBB", ]
  expect_identical(bbb$input_carried, c(FALSE, FALSE, TRUE, TRUE, FALSE))
  expect_identical(bbb$is_missing, c(FALSE, FALSE, TRUE, TRUE, FALSE))
  expect_identical(as.numeric(bbb$carry_age_sessions), c(0, 0, 1, 2, 0))
  expect_identical(as.numeric(bbb$source_ts_utc[3:4]), as.numeric(history_axis[c(2L, 2L)]))

  matrix <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = Inf)
  expect_s3_class(matrix, "ledgr_history_matrix")
  expect_true(is.double(matrix))
  expect_identical(dimnames(matrix), list(history_iso[1:5], c("AAA", "BBB", "CCC")))
  expect_identical(unclass(matrix)[, "BBB"], c(21, 22, 22, 22, 25), ignore_attr = TRUE)
  expect_identical(ledgr::ledgr_history_matrix(wide), matrix)
  expect_identical(ledgr::ledgr_history_matrix(long), matrix)
  expect_identical(ctx$close[["AAA"]], 15)

  fast <- ledgr::ledgr_history_frame(ctx, feature = "fast", lookback = 2)
  expect_identical(fast$AAA, c(13.5, 14.5))
  # BBB at session 4 averages two carried 22s; at session 5, (22 + 25) / 2.
  expect_identical(fast$BBB, c(22, 23.5))
  expect_identical(fast$CCC, c(33.5, 34.5))
  expect_identical(ledgr::ledgr_history_info(fast)$source, "feature:sma_2")
  expect_identical(ledgr::ledgr_history_frame(ctx, feature = "sma_2", lookback = 2)$AAA, fast$AAA)

  expect_error(ledgr::ledgr_history_frame(ctx, feature = "slow", lookback = 2), class = "ledgr_unknown_feature_id")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "close", feature = "fast", lookback = 2),
               class = "ledgr_invalid_history_request")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "vwap", lookback = 2), class = "ledgr_invalid_history_field")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "close"), class = "ledgr_invalid_history_request")
  expect_error(ledgr::ledgr_history_matrix(ctx, bar = "close"), class = "ledgr_invalid_history_request")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = c("AAA", "ZZZ")),
               class = "ledgr_history_unknown_instrument")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = c("AAA", "AAA")),
               class = "ledgr_invalid_history_request")
  expect_error(ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, min_observations = 3),
               class = "ledgr_invalid_history_request")
  expect_error(ledgr::ledgr_history_matrix(data.frame(x = 1)), class = "ledgr_invalid_history_result")

  # The snapshot-and-universe pulse has no experiment and so no history.
  bare <- ledgr::ledgr_pulse_snapshot(exp$snapshot, universe = c("AAA", "BBB"), ts_utc = history_axis[[5L]])
  expect_error(ledgr::ledgr_history_frame(bare, bar = "close", lookback = 2), class = "ledgr_history_unavailable")
})

test_that("a finite lookback is the exact suffix of the whole history, and empty results keep typed shapes", {
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  all <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = Inf)
  tail3 <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 3)
  expect_identical(unclass(tail3), unclass(all)[3:5, ], ignore_attr = TRUE)
  expect_identical(rownames(tail3), history_iso[3:5])
  long_all <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long")
  long3 <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 3, layout = "long")
  # The cells, without the read's own provenance attribute.
  cells <- function(x) {
    attr(x, "ledgr_history") <- NULL
    x <- as.data.frame(x)
    rownames(x) <- NULL
    x
  }
  expect_identical(cells(long3), cells(long_all[as.numeric(long_all$ts_utc) %in% as.numeric(history_axis[3:5]), ]))
  # BBB's carried values in the three-session window come from session 2.
  expect_false(ledgr::ledgr_history_info(all)$used_before_window)
  expect_true(ledgr::ledgr_history_info(tail3)$used_before_window)
  expect_false(ledgr::ledgr_history_info(ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 1))$used_before_window)

  none <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 0)
  expect_identical(nrow(none), 0L)
  expect_identical(names(none), c("ts_utc", "AAA", "BBB", "CCC"))
  expect_s3_class(none$ts_utc, "POSIXct")
  expect_true(is.double(none$AAA))
  expect_identical(dim(ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 0)), c(0L, 3L))
  no_instruments <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = character())
  expect_identical(names(no_instruments), "ts_utc")
  expect_identical(as.numeric(no_instruments$ts_utc), as.numeric(history_axis[4:5]))
  expect_identical(dim(ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 2, instruments = character())), c(2L, 0L))
  empty_long <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 0, layout = "long")
  expect_identical(nrow(empty_long), 0L)
  expect_identical(names(empty_long), names(long3))
})

test_that("bar history is restated at the cutoff and an earlier returned frame never changes", {
  frames <- new.env()
  withCallingHandlers({
    exp <- history_experiment(strategy = function(ctx, params) {
      read <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", layout = "long",
                                         min_observations = 0)
      signalCondition(structure(list(key = ctx$ts_utc, value = read),
        class = c("decision_observed", "condition")))
      ctx$hold()
    })
    on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
    close(ledgr::ledgr_run(exp, run_id = "restated"))
    at6 <- frames[[history_iso[[6L]]]]
    at7 <- frames[[history_iso[[7L]]]]
    ccc6 <- at6[at6$instrument_id == "CCC", ]
    ccc7 <- at7[at7$instrument_id == "CCC", ]
    # At session 6 CCC's inactivity is not yet known: its close is carried.
    expect_identical(ccc6$value[[6L]], 35)
    expect_true(ccc6$input_carried[[6L]])
    # At session 7 it is known from session 6 on, so both are not expected.
    expect_identical(nrow(ccc7), 7L)
    expect_identical(ccc7$value[6:7], c(NA_real_, NA_real_))
    expect_identical(ccc7$barrier_reason[6:7], c("lifetime_inactive", "lifetime_inactive"))
    expect_identical(ccc7$missing_reason[6:7], c("not_expected", "not_expected"))
    # The frame the strategy kept from session 6 equals a fresh read there.
    ctx6 <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[6L]])
    expect_identical(at6, ledgr::ledgr_history_frame(ctx6, bar = "close", lookback = Inf, instruments = "decision_axis",
                                                     layout = "long", min_observations = 0))
  }, decision_observed = function(event) {
    frames[[event$key]] <- event$value })
})

test_that("feature history is a vintage view: a late-known inactive interval changes only later cells", {
  # DDD closes 41, 43, -, 50, 55, 61, 68, 76; it is inactive at sessions 5
  # and 6, which becomes known at session 7's open. AAA closes 10 + k.
  k <- 1:8
  snapshot <- session_snapshot(list(AAA = 10 + k, DDD = c(41, 43, NA, 50, 55, 61, 68, 76)), days = history_days,
    lifetime = data.frame(instrument_id = "DDD", effective_from = history_axis[[5L]] - 6.5 * 3600,
                          effective_to = history_axis[[7L]] - 6.5 * 3600, knowledge_time = history_axis[[7L]] - 6.5 * 3600,
                          assertion = "known_inactive", terminal_event = NA_character_))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(sma = ledgr::ledgr_ind_sma(2)), valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  read <- function(session, ...) {
    ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[session]])
    out <- ledgr::ledgr_history_frame(ctx, lookback = Inf, instruments = "decision_axis", layout = "long",
                                      min_observations = 0, ...)
    out[out$instrument_id == "DDD", ]
  }
  close6 <- read(6L, bar = "close")
  expect_identical(close6$value, c(41, 43, 43, 50, 55, 61))
  sma6 <- read(6L, feature = "sma")
  # SMA(2) with session 3's close carried from 43.
  expect_identical(sma6$value, c(NA, 42, 43, 46.5, 52.5, 58))
  expect_identical(sma6$missing_reason[[1L]], "not_ready")

  close7 <- read(7L, bar = "close")
  expect_identical(close7$expected, c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, TRUE))
  expect_identical(close7$value[5:6], c(55, 61))
  expect_identical(close7$missing_reason[5:6], c("inactive_interval_print", "inactive_interval_print"))
  expect_identical(close7$barrier_reason[5:6], c("lifetime_inactive", "lifetime_inactive"))
  sma7 <- read(7L, feature = "sma")
  # Cells 1 to 6 keep the values they were computed with; session 7's window
  # skips the inactive sessions: (50 + 68) / 2.
  expect_identical(sma7$value, c(NA, 42, 43, 46.5, 52.5, 58, 59))
  expect_identical(sma7$calculation_valid[5:7], c(TRUE, TRUE, TRUE))
})

test_that("volume gaps stay missing and feature history reports dependencies before its returned window", {
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  volume <- ledgr::ledgr_history_frame(ctx, bar = "volume", lookback = Inf, instruments = "BBB",
    min_observations = 0, layout = "long")
  expect_identical(volume$value, c(100, 100, NA, NA, 100))
  expect_identical(volume$input_carried, rep(FALSE, 5L))
  feature <- ledgr::ledgr_history_frame(ctx, feature = "fast", lookback = 1)
  expect_identical(feature$AAA, 14.5)
  expect_true(ledgr::ledgr_history_info(feature)$used_before_window)
})

test_that("history metadata lists only requested exclusions and malformed estimator outputs refuse before alignment", {
  exp <- history_experiment(features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_returns(1)))
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  history <- ledgr::ledgr_history_matrix(ctx, feature = "fast", lookback = 2, instruments = c("BBB", "AAA"))
  info <- ledgr::ledgr_history_info(history)
  expect_identical(info$included_ids, "AAA")
  expect_identical(info$excluded_ids, "BBB")
  expect_identical(info$snapshot_hash, ledgr::ledgr_snapshot_info(exp$snapshot)$snapshot_hash[[1L]])
  # print() of a ledgr_history (wide or long frame) names ledgr_history_info()
  # in its footer and returns the result; the surrounding prose is not pinned.
  for (result in list(ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2),
                      ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, layout = "long"))) {
    expect_s3_class(result, "ledgr_history")
    printed <- utils::capture.output(returned <- print(result))
    expect_match(printed[[length(printed)]], "ledgr_history_info(", fixed = TRUE)
    expect_identical(returned, result)
  }
  m <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 2)
  for (bad in list(c(AAA = 0.2, AAA = 0.3, CCC = 0.5), stats::setNames(c(0.2, 0.3, 0.5), c("AAA", "", "CCC")),
                   stats::setNames(c(0.2, 0.3, 0.5), c("AAA", NA, "CCC")), array(1 / 3, c(3, 1, 1)))) {
    error <- tryCatch(ledgr::ledgr_align_weights(bad, m), error = identity)
    expect_s3_class(error, "ledgr_weight_alignment_mismatch")
    expect_s3_class(error, "ledgr_invalid_args")
  }
  expect_error(ledgr::ledgr_align_weights("invalid solution", m + 0), class = "ledgr_invalid_history_result")
})

# LDG-3452: ordinary transforms could break printing or display stale metadata.
test_that("history frames fall back to a bounded table when transformed structure is invalid", {
  skip_if_not_installed("dplyr")
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  for (layout in c("wide", "long")) {
    frame <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = layout)
    selected <- dplyr::select(frame, -ts_utc)
    mutated <- dplyr::mutate(frame, ts_utc = as.numeric(ts_utc))
    stale <- frame[rep(seq_len(nrow(frame)), 3L), ]
    for (x in list(selected, mutated, stale)) {
      expected <- capture.output(print(utils::head(as.data.frame(x), 10L)))
      # Use the same width for the ordinary preview and the history print.
      shown <- tryCatch(capture.output(returned <- print(x)), error = identity)
      expect_true(is.character(shown), info = layout)
      if (is.character(shown)) {
        expect_identical(head(shown, -1L), expected, info = layout)
        expect_match(tail(shown, 1L), "originating read")
        expect_identical(returned, x)
      }
      expect_error(ledgr::ledgr_history_info(x), class = "ledgr_invalid_history_result")
      expect_error(ledgr::ledgr_history_matrix(x), class = "ledgr_invalid_history_result")
    }
  }
})

test_that("intact and structurally valid transformed history frames retain their read metadata", {
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  wide <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf)
  long <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long")
  appended <- long
  appended$tag <- "checked"
  matrix <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = Inf)
  for (x in list(wide, long, long[rev(seq_len(nrow(long))), ], appended)) {
    shown <- capture.output(returned <- print(x))
    expect_match(shown[[1L]], "^ledgr_history.*originating read")
    expect_identical(returned, x)
    expect_identical(ledgr::ledgr_history_info(x), ledgr::ledgr_history_info(
      if (identical(x, wide)) wide else long))
    expect_identical(ledgr::ledgr_history_matrix(x), matrix)
  }
})

# LDG-3452: a long frame could reach adapters with missing or malformed columns.
test_that("history adapters require exact names, column types and agreeing long source", {
  skip_if_not_installed("dplyr")
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  long <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long")
  partial <- dplyr::rename(long, ts_utc_renamed = ts_utc)
  renamed <- dplyr::rename(long, close = value)
  text <- other <- typed <- long
  text$value <- rep("bad", nrow(long))
  other$source[1L] <- "bar:open"
  typed$source <- factor(typed$source)
  wide <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = Inf)
  wide_text <- wide_time <- wide
  wide_text$AAA <- as.character(wide_text$AAA)
  wide_time$ts_utc <- as.numeric(wide_time$ts_utc)
  for (x in list(partial, renamed, text, other, typed, wide_text, wide_time)) {
    expect_s3_class(tryCatch(ledgr::ledgr_history_info(x), error = identity), "ledgr_invalid_history_result")
    expect_s3_class(tryCatch(suppressWarnings(ledgr::ledgr_history_matrix(x)), error = identity),
      "ledgr_invalid_history_result")
  }
})

test_that("a Tier 1 history estimator aligns its solution into full execution targets in run and sweep", {
  strategy <- function(ctx, params) {
    m <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 2)
    if (!ledgr::ledgr_passed_warmup(m)) return(ctx$hold())
    w <- rep(1 / ncol(m), ncol(m)) |> ledgr::ledgr_align_weights(history = m)
    ledgr::ledgr_target_rebalance(ctx, weights = w, capital_base = "total_equity")
  }
  expect_identical(ledgr::ledgr_strategy_preflight(strategy)$tier, "tier_1")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 4), BBB = rep(20, 4))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, c("AAA", "BBB"))
  expect_identical(fills$qty, c(5, 2))
  expect_identical(fills$ts_utc, rep(as.POSIXct("2020-01-03", tz = "UTC"), 2))
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  expect_identical(sweep$status, "DONE")
  expect_identical(sweep$final_equity, 100)
})

test_that("sweep and walk-forward strategy history reads retain the run's hand values at the same cutoff", {
  seen <- new.env()
  withCallingHandlers({
    exp <- history_experiment(strategy = function(ctx, params) {
      if (ctx$ts_utc == "2021-01-08T21:00:00Z") {
        signalCondition(structure(list(key = params$tag, value = ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 3, instruments = "BBB")$BBB),
          class = c("decision_observed", "condition")))
      }
      ctx$hold()
    })
    on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
    close(ledgr::ledgr_run(exp, params = list(tag = "run")))
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(tag = "sweep"))))
    folds <- ledgr::ledgr_folds_rolling(start = history_days[[1L]], end = history_days[[8L]],
      train_window = "3 days", test_window = "3 days")
    wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_grid_named(one = list(strategy = list(tag = "wf"))),
      folds, ledgr::ledgr_rule_argmax("annualized_return"))
    on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
    expect_identical(seen$run, c(22, 22, 25))
    expect_identical(seen$sweep, c(22, 22, 25))
    expect_identical(seen$wf, c(22, 22, 25))
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("min_observations defaults to the lookback and counts treated finite values; passed_warmup records min_instruments", {
  exp <- history_experiment(features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_returns(1)))
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  # Returns never use a carried price: BBB's returns at sessions 3 to 5 are
  # missing, so a two-session window has no finite BBB value.
  fast <- ledgr::ledgr_history_frame(ctx, feature = "fast", lookback = 2, instruments = "decision_axis")
  expect_identical(names(fast), c("ts_utc", "AAA", "CCC"))
  selection <- as.data.frame(ledgr::ledgr_history_info(fast)$selection)
  expect_identical(selection$exclusion_reason[selection$instrument_id == "BBB"], "insufficient_observations")
  expect_true(ledgr::ledgr_history_info(fast)$passed_warmup)
  expect_true(ledgr::ledgr_passed_warmup(fast))
  strict <- ledgr::ledgr_history_frame(ctx, feature = "fast", lookback = 2, instruments = "decision_axis", min_instruments = 3)
  expect_false(ledgr::ledgr_passed_warmup(strict))
  expect_identical(names(strict), c("ts_utc", "AAA", "CCC"))
  # An explicit smaller requirement admits BBB with no finite value at all.
  loose <- ledgr::ledgr_history_frame(ctx, feature = "fast", lookback = 2, instruments = "decision_axis",
                                      min_observations = 0, min_instruments = 3)
  expect_identical(names(loose), c("ts_utc", "AAA", "BBB", "CCC"))
  expect_true(ledgr::ledgr_passed_warmup(loose))
  # Carried closes count: BBB's close window of three has three treated values.
  close3 <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 3)
  expect_identical(names(close3), c("ts_utc", "AAA", "BBB", "CCC"))
  expect_false(ledgr::ledgr_passed_warmup(ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 3, min_instruments = 4)))
  # Before lookback sessions exist, the default admits no instrument.
  first <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[1L]])
  expect_identical(names(ledgr::ledgr_history_frame(first, bar = "close", lookback = 2)), "ts_utc")
})

test_that("weights align to an intact matrix's instruments, and arithmetic or subsetting removes its provenance", {
  exp <- history_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = history_iso[[5L]])
  m <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = Inf)
  expect_identical(ledgr::ledgr_align_weights(rep(1 / 3, 3), m),
                   ledgr::ledgr_weights(c(AAA = 1 / 3, BBB = 1 / 3, CCC = 1 / 3), origin = "ledgr_align_weights"))
  expect_identical(ledgr::ledgr_align_weights(c(CCC = 0.5, AAA = 0.2, BBB = 0.3), m),
                   ledgr::ledgr_weights(c(AAA = 0.2, BBB = 0.3, CCC = 0.5), origin = "ledgr_align_weights"))
  expect_identical(ledgr::ledgr_align_weights(matrix(c(0.2, 0.3, 0.5), ncol = 1), m),
                   ledgr::ledgr_weights(c(AAA = 0.2, BBB = 0.3, CCC = 0.5), origin = "ledgr_align_weights"))
  for (bad in list(c(0.5, 0.5), c(AAA = 0.2, BBB = 0.3, ZZZ = 0.5), c("a", "b", "c"), matrix(0.1, 3, 2))) {
    expect_error(ledgr::ledgr_align_weights(bad, m), class = "ledgr_weight_alignment_mismatch")
  }
  expect_error(ledgr::ledgr_align_weights(c(0.2, NA, 0.5), m), class = "ledgr_invalid_strategy_type")
  expect_identical(ledgr::ledgr_history_info(pmax(m, 0))$included_ids, c("AAA", "BBB", "CCC"))
  expect_error(ledgr::ledgr_history_info(m + 0), class = "ledgr_invalid_history_result")
  expect_error(ledgr::ledgr_history_info(m[, 1:2]), class = "ledgr_invalid_history_result")
  # A returned matrix is the caller's: changing it changes no later read.
  m[1, 1] <- -1
  expect_identical(unclass(ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = Inf))[1, 1], 11)
})
