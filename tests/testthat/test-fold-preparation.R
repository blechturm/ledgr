# contracts.md#contract-context-inspection
# contracts.md#contract-context-pulse-data
# Fold preparation: feature resolution and explicit maps
# (contracts.md#contract-context-feature-resolution), with indicator
# declarations (contracts.md#contract-context-indicator-computation).
# Reference and invariant: surface_seeded belongs to test-fold-pulse-seeds.R;
# its exact intent comparison already includes the feature-value projection.
# Negative: resolver ownership and the pin's recorded map/declaration refusals.
# Not tested here: configuration identity (test-current-records.R),
# accounting (test-fold-accounting.R) or feature adapters (test-feature-adapters.R).

testthat::test_that("binding a second context's aliases cannot change an earlier resolver", {
  ledgr_test_claim("LCL-0653", block = "LTB-0653", rule = "contract-context-feature-resolution", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  features <- data.frame(ts_utc = rep(ts, 2L), instrument_id = "AAA",
    feature_name = c("sma_2", "return_2"), feature_value = c(10.25, 0.05))
  ctx <- ledgr:::ledgr_pulse_context("alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  first <- ledgr_test_context_build(ctx, features = features, active_alias_map = c(trend = "sma_2"))
  other <- ledgr:::ledgr_pulse_context("other-alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  second <- ledgr_test_context_build(other, features = features, active_alias_map = c(trend = "return_2"))
  edited <- second$trend
  edited[] <- 99
  testthat::expect_identical(second$trend, c(AAA = 0.05))
  testthat::expect_identical(first$trend, c(AAA = 10.25))
  testthat::expect_identical(first$return_2, c(AAA = 0.05))
})

testthat::test_that("feature maps refuse reserved names and aliases that name another feature", {
  ledgr_test_claim("LCL-0654", block = "LTB-0654", rule = "contract-context-feature-resolution", kind = "negative")
  ledgr_test_expect_refusal("preparation", "reserved_alias",
    ledgr::ledgr_feature_map(close = ledgr::ledgr_ind_sma(2)))
  ledgr_test_expect_refusal("preparation", "alias_collision", ledgr::ledgr_feature_map(
    sma_10 = ledgr::ledgr_ind_sma(5), sma_5 = ledgr::ledgr_ind_sma(10)))
})

testthat::test_that("invalid and contradictory indicator declarations retain the pin's refusal classes and messages", {
  ledgr_test_claim("LCL-0655", block = "LTB-0655", rule = "contract-context-indicator-computation", kind = "negative")
  ledgr_test_expect_refusal("preparation", "history_contradiction",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
      gap_contract = "strict_window", history_class = "history_dependent"))
  ledgr_test_expect_refusal("preparation", "invalid_history",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, history_class = "recursive"))
  ledgr_test_expect_refusal("preparation", "invalid_fields",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, required_fields = "adj_close"))
  ledgr_test_expect_refusal("preparation", "invalid_tolerance",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, tolerance = -1))
  ledgr_test_expect_refusal("preparation", "tolerance_without_series",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, history_class = "bounded", tolerance = 1e-8))
})

# Independent oracles for inputs without a pin record.
# contracts.md#contract-context-feature-resolution
# contracts.md#contract-context-indicator-computation
# contracts.md#contract-context-inspection
# contracts.md#contract-context-pulse-data
# Reference: literal values, hand arithmetic and canonical resolver comparisons.
# Invariant: alignment, admission and representation over the stated input.
# Negative: ownership, entrance refusal and persistent-table atomicity.
# Not tested here: accounting (test-fold-accounting.R), execution timing
# (test-fold-execution-timing.R) and publication (test-fold-publication.R).

ws42_continuity_fixture <- function() {
    ws42_history_fixture(strategy = ws42_continuity_strategy, opening = ledgr_opening(cash = 1000, positions = c(AAA = 2,
        BBB = 1), cost_basis = c(AAA = 10, BBB = 21)), dividend = c(5L, 5L), bbb_gaps = c(4L, 5L, 6L), valuation_policy = ledgr_valuation_stale(1,
        exhausted = "freeze"), corporate_action_policy = ledgr_corporate_actions(cash_posting = "next_open"))
}

ws42_continuity_folds <- function(days) {
    ledgr:::ledgr_fold_list(list(ledgr_fold(days[[1L]], days[[2L]], days[[3L]], days[[5L]], fold_seq = 1L), ledgr_fold(days[[1L]],
        days[[5L]], days[[6L]], days[[8L]], fold_seq = 2L)), constructor = list(type_id = "explicit"))
}

ws42_frame <- function(x, drop = character()) {
    x <- as.data.frame(x)
    x[, setdiff(names(x), drop), drop = FALSE]
}

ws42_rows <- function(runs, what, drop) {
    out <- do.call(rbind, lapply(runs, function(bt) ws42_frame(ledgr_results(bt, what), drop)))
    rownames(out) <- NULL
    out
}

ws42_economic_diagnostics <- function(runs) {
    out <- ws42_rows(runs, "diagnostics", c("run_id", "diagnostic_seq"))
    out <- out[out$reason_code != "sizing_intent_unavailable", , drop = FALSE]
    rownames(out) <- NULL
    out
}

ws42_late_action_fixture <- function(subtype, policy, effective = 4L, known = 7L, buy_bbb = 0) {
    days <- as.Date("2021-01-04") + c(0:4, 7:9)
    utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
    k <- seq_along(days)
    bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k), data.frame(instrument_id = "BBB",
        ts_utc = utc(days), close = 20 + k))
    bars$open <- bars$high <- bars$low <- bars$close
    bars$volume <- 100
    calendar <- seq(min(days), max(days), by = "day")
    open <- calendar %in% days
    sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
        "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
    membership <- data.frame(effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t")
    membership$members <- I(list(c("AAA", "BBB")))
    action <- data.frame(fact_id = "ca-1", subtype = subtype, parent_instrument_id = "BBB", entitlement_time = utc(days[[effective]]),
        effective_time = utc(days[[effective]]), knowledge_time = utc(days[[known]]) - 6.5 * 3600, complete = TRUE,
        provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = if (identical(subtype, "ordinary_cash_dividend"))
            0.5
        else NA_real_, gross_cash_validated = identical(subtype, "ordinary_cash_dividend"), recipient_identity_validated = FALSE,
        recipient_quantity_validated = FALSE, source = "ws42", stringsAsFactors = FALSE)
    facts <- ledgr_facts(ledgr_facts_equity_corporate_actions(action), ledgr_facts_sessions(sessions, venue_id = "V",
        knowledge = "assume_effective"), ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE,
        knowledge = "assume_effective"))
    snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "BBB")), db_path = tempfile(fileext = ".duckdb"),
        facts = facts, price_basis = "split_adjusted")
    strategy <- function(ctx, params) {
        target <- ctx$hold()
        if (identical(substr(ctx$ts_utc, 1L, 10L), "2021-01-08")) {
            target[["BBB"]] <- target[["BBB"]] + params$bbb
        }
        target
    }
    exp <- ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(3),
        cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10,
            BBB = 21)), corporate_action_policy = policy)
    list(snapshot = snapshot, exp = exp, days = days, params = list(bbb = buy_bbb))
}

ws42_chain_record <- function(runs) {
    events <- ws42_rows(runs, "ledger", c("event_id", "run_id", "event_seq"))
    events <- events[events$source != "opening_position" | is.na(events$source), ]
    rownames(events) <- NULL
    list(events = events, equity = ws42_rows(runs, "equity", character())[, c("ts_utc", "cash", "positions_value",
        "equity")], diagnostics = ws42_economic_diagnostics(runs))
}

history_foundation_sessions <- function(timezone = "America/New_York", venue_id = "XNYS") {
    dates <- as.Date("2020-01-02") + 0:5
    ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
        knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), stringsAsFactors = FALSE), venue_id = venue_id,
        timezone = timezone)
}

history_foundation_snapshot <- function(history_policy = ledgr_history_policy()) {
    sessions <- history_foundation_sessions()
    membership <- ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.POSIXct("2020-01-02 14:30:00",
        tz = "UTC"), knowledge_time = as.POSIXct("2020-01-02 14:30:00", tz = "UTC"), member = TRUE, source = "fixture",
        stringsAsFactors = FALSE), universe_id = "research")
    facts <- ledgr_facts(sessions, membership)
    pulses <- sessions$rows$session_close
    bars <- data.frame(instrument_id = "AAA", ts_utc = pulses, open = 100 + seq_along(pulses), high = 101 + seq_along(pulses),
        low = 99 + seq_along(pulses), close = 100 + seq_along(pulses), volume = 1000, stringsAsFactors = FALSE)
    snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"), facts = facts,
        price_basis = "split_adjusted")
    strategy <- function(ctx, params) ctx$hold()
    experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, universe = ledgr_universe_members("research"),
        cost_model = ledgr_cost_zero(), history_policy = history_policy)
    list(snapshot = snapshot, experiment = experiment, sessions = sessions)
}

ws42_hostile_substrate <- function(policy = ledgr_history_policy(price_carry = 2L)) {
    axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + 0:9 * 86400
    lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "AAA", "AAA", "BBB", "BBB", "CCC", "CCC",
        "CCC", "CCC", "CCC"), effective_from = axis[c(1L, 4L, 8L, 1L, 6L, 1L, 3L, 5L, 6L, 8L)] - 3600, effective_to = as.POSIXct(c(axis[[4L]],
        axis[[8L]], NA, axis[[6L]], NA, axis[[3L]], axis[[5L]], axis[[6L]], axis[[8L]], NA) - 3600, origin = "1970-01-01",
        tz = "UTC"), knowledge_time = axis[c(1L, 6L, 9L, 1L, 6L, 1L, 4L, 5L, 6L, 9L)] - 3600, assertion = c("known_active",
        "known_inactive", "known_active", "known_active", "known_inactive", "known_active", "known_inactive", "known_active",
        "known_inactive", "known_active"), terminal_event = c(NA, NA, NA, NA, "delisting", NA, NA, NA, "delisting",
        NA), source = "test", stringsAsFactors = FALSE))
    bars <- expand.grid(instrument_id = c("AAA", "BBB", "CCC"), ts_utc = axis, KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
    bars$close <- 100 + seq_len(nrow(bars))
    bars$open <- bars$close - 0.5
    bars$high <- bars$close + 1
    bars$low <- bars$close - 1
    bars$volume <- 1000 + seq_len(nrow(bars))
    drop <- (bars$instrument_id == "AAA" & bars$ts_utc %in% axis[c(2L, 3L, 6L, 9L)]) | (bars$instrument_id == "BBB" &
        bars$ts_utc %in% axis[c(4L, 5L)]) | (bars$instrument_id == "CCC" & bars$ts_utc %in% axis[c(2L, 7L)])
    bars <- bars[!drop, , drop = FALSE]
    bars$volume[bars$instrument_id == "AAA" & bars$ts_utc == axis[[5L]]] <- NA_real_
    data <- list(families = data.frame(family = c("lifetime", "sessions"), stringsAsFactors = FALSE), lifetime = lifetime$rows,
        sessions = data.frame(venue_id = "V", session_date = as.Date(axis), status = "open", session_open = axis -
            6 * 3600, session_close = axis, knowledge_time = axis - 6 * 3600, stringsAsFactors = FALSE))
    config <- list(universe = list(instrument_ids = c("AAA", "BBB", "CCC")), availability = list(valuation_policy = unclass(ledgr_valuation_stale())),
        history_policy = policy)
    list(axis = axis, substrate = ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(bars, c("AAA",
        "BBB", "CCC"), axis), instrument_ids = c("AAA", "BBB", "CCC"), axis = axis, availability_data = data, availability_config = config,
        snapshot_hash = "ws42"))
}

ws42_read <- function(service, cutoff_col, field, lookback = Inf, ids = c("AAA", "BBB", "CCC"), layout = "wide",
    min_observations = 0L) {
    plan <- ledgr:::ledgr_history_read_plan(view = ledgr:::ledgr_history_view(service, cutoff_col), kind = "bar",
        name = field, lookback = lookback, instruments = ids, min_observations = min_observations, min_instruments = 1L,
        decision_ids = ids, decision_planes = list(member = rep(TRUE, length(ids)), admissible = rep(TRUE, length(ids)),
            target_restriction_reason = rep("", length(ids))), diagnostic = identical(layout, "long"), manifestation = if (identical(layout,
            "long"))
            "long"
        else "wide")
    ledgr:::ledgr_history_plan_frame(plan, layout)
}

ws44_late_fixture <- function(strategy = function(ctx, params) ctx$hold(), policy = ledgr_history_policy()) {
    days <- as.Date("2021-01-04") + c(0:4, 7:9)
    utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
    session_open <- function(d) as.POSIXct(paste(d, "14:30:00"), tz = "UTC")
    ddd <- c(41, 43, NA, 50, 55, 61, 68, 76)
    k <- seq_along(days)
    bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k), data.frame(instrument_id = "DDD",
        ts_utc = utc(days[!is.na(ddd)]), close = ddd[!is.na(ddd)]))
    bars$open <- bars$high <- bars$low <- bars$close
    bars$volume <- 100
    calendar <- seq(min(days), max(days), by = "day")
    open <- calendar %in% days
    sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
        "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
    membership <- data.frame(effective_from = utc(days[[1L]] - 1), knowledge_time = utc(days[[1L]] - 1), source = "ws44")
    membership$members <- I(list(c("AAA", "DDD")))
    facts <- ledgr_facts(ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"), ledgr_facts_membership_snapshots(membership,
        universe_id = "u", complete = TRUE, knowledge = "assume_effective"), ledgr_facts_lifetime(data.frame(instrument_id = "DDD",
        effective_from = session_open(days[[5L]]), effective_to = session_open(days[[7L]]), knowledge_time = session_open(days[[7L]]),
        assertion = "known_inactive", terminal_event = NA_character_)))
    snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "DDD")), db_path = tempfile(fileext = ".duckdb"),
        facts = facts, price_basis = "split_adjusted")
    exp <- ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("u"), features = ledgr_feature_map(sma = ledgr_ind_sma(2)),
        valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
        history_policy = policy)
    list(snapshot = snapshot, exp = exp, days = days, axis = utc(days))
}

ws44_iso <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

ws44_cells <- function(result, id) {
    out <- result[result$instrument_id == id, c("value", ledgr:::ledgr_history_cell_fields()), drop = FALSE]
    out$source_ts_utc <- as.numeric(out$source_ts_utc)
    out
}

ws44_lifetime_fixture <- function(days, ddd, lifetime, strategy, policy = ledgr_history_policy()) {
    utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
    k <- seq_along(days)
    bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k), data.frame(instrument_id = "DDD",
        ts_utc = utc(days[!is.na(ddd)]), close = ddd[!is.na(ddd)]))
    bars$open <- bars$high <- bars$low <- bars$close
    bars$volume <- 100
    calendar <- seq(min(days), max(days), by = "day")
    open <- calendar %in% days
    sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
        "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
    membership <- data.frame(effective_from = utc(days[[1L]] - 1), knowledge_time = utc(days[[1L]] - 1), source = "ws44")
    membership$members <- I(list(c("AAA", "DDD")))
    facts <- ledgr_facts(ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"), ledgr_facts_membership_snapshots(membership,
        universe_id = "u", complete = TRUE, knowledge = "assume_effective"), ledgr_facts_lifetime(lifetime))
    snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "DDD")), db_path = tempfile(fileext = ".duckdb"),
        facts = facts, price_basis = "split_adjusted")
    exp <- ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("u"), features = ledgr_feature_map(sma = ledgr_ind_sma(2)),
        valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
        history_policy = policy)
    list(snapshot = snapshot, exp = exp, axis = utc(days))
}

ws42_integration_reader <- function(ctx) {
    list(close = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L),
        close_long = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L,
            layout = "long"), fast = ledgr_history_frame(ctx, feature = "fast", lookback = 2L), fast_matrix = ledgr_history_matrix(ctx,
            feature = "fast", lookback = 2L), bbb_fast = ledgr_history_frame(ctx, feature = "fast", lookback = 2L,
            instruments = "BBB"), planes = list(id = ctx$universe, member = unname(ctx$member), admissible = unname(ctx$buyable),
            close = unname(ctx$close), position = unname(ctx$position)), cash = ctx$cash, equity = ctx$equity)
}

ws42_sweep_core <- function(x) {
    frame <- as.data.frame(x)
    frame[, c("candidate_id", "status", "stop_reason", "final_equity", "total_return", "n_trades")]
}

ws41_history_fixture <- function(segment_limit = NULL) {
    axis <- as.POSIXct("2020-01-01 21:00:00", tz = "UTC") + 0:6 * 86400
    membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = axis[c(1L, 4L)], knowledge_time = axis[c(3L,
        6L)], set_id = c("members-1", "members-2"), members = I(list("AAA", "BBB")), source = "test", stringsAsFactors = FALSE),
        universe_id = "U", complete = TRUE)
    lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "AAA", "AAA", "BBB"), effective_from = axis[c(1L,
        4L, 7L, 1L)], effective_to = as.POSIXct(c(axis[[4L]], axis[[7L]], NA, NA), origin = "1970-01-01", tz = "UTC"),
        knowledge_time = axis[c(1L, 5L, 7L, 1L)], assertion = c("known_active", "known_inactive", "known_active",
            "known_active"), terminal_event = c(NA, "delisting", NA, NA), source = "test", stringsAsFactors = FALSE))
    status <- ledgr_facts_trading_status(data.frame(instrument_id = c("AAA", "AAA", "BBB"), effective_from = axis[c(1L,
        3L, 1L)], effective_to = as.POSIXct(c(axis[[3L]], NA, NA), origin = "1970-01-01", tz = "UTC"), knowledge_time = axis[c(1L,
        4L, 1L)], status = c("active", "halted", "active"), source = "test", stringsAsFactors = FALSE))
    bars <- expand.grid(instrument_id = c("AAA", "BBB"), ts_utc = axis, KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
    bars <- bars[order(bars$instrument_id, bars$ts_utc), , drop = FALSE]
    value <- seq_len(nrow(bars))
    bars$open <- bars$high <- bars$low <- bars$close <- as.numeric(100 + value)
    bars$volume <- as.numeric(1000 + value)
    bars <- bars[!(bars$instrument_id == "AAA" & bars$ts_utc %in% axis[c(2L, 3L, 7L)]), ]
    data <- list(families = data.frame(family = c("membership", "trading_status", "lifetime", "sessions"), stringsAsFactors = FALSE),
        membership_sets = membership$headers, membership = membership$rows, status = status$rows, lifetime = lifetime$rows,
        sessions = data.frame(venue_id = "V", session_date = as.Date(axis), status = "open", session_open = axis -
            6 * 3600, session_close = axis, knowledge_time = axis - 6 * 3600, stringsAsFactors = FALSE))
    config <- list(universe = list(instrument_ids = c("AAA", "BBB")), availability = list(universe_rule = unclass(ledgr_universe_members("U")),
        valuation_policy = unclass(ledgr_valuation_stale())), history_policy = ledgr_history_policy(segment_limit = segment_limit))
    list(axis = axis, bars = bars, data = data, config = config, substrate = ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(bars,
        c("AAA", "BBB"), axis), instrument_ids = c("AAA", "BBB"), axis = axis, availability_data = data, availability_config = config,
        snapshot_hash = "ws41"))
}

availability_strict_matrix_fixture <- function() {
    dates <- as.Date("2020-01-01") + 0:6
    is_open <- seq_along(dates) != 3L
    sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = ifelse(is_open, "open", "closed"),
        session_open = ifelse(is_open, "09:30:00", NA_character_), session_close = ifelse(is_open, "16:00:00",
            NA_character_), knowledge_time = as.POSIXct("2019-12-01", tz = "UTC"), stringsAsFactors = FALSE), venue_id = "XNYS")
    observations <- data.frame(instrument_id = c(rep("AAA", 5L), rep("BBB", 3L)), day = c(1L, 2L, 5L, 6L, 7L, 5L,
        6L, 7L), close = c(10, 12, 14, 16, 18, 20, 22, 24), stringsAsFactors = FALSE)
    observations$ts_utc <- as.POSIXct(paste(dates[observations$day], "16:00:00"), tz = "UTC")
    observations$open <- observations$close
    observations$high <- observations$close + 1
    observations$low <- observations$close - 1
    observations$volume <- 1000
    bars <- observations[, c("ts_utc", "instrument_id", "open", "high", "low", "close", "volume")]
    ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")), facts = ledgr_facts(sessions),
        price_basis = "split_adjusted")
}

availability_strict_probe_strategy <- function(ctx, params) {
    encode <- function(value) {
        if (is.na(value))
            "NA"
        else format(value, digits = 17, trim = TRUE)
    }
    values <- unname(ctx$signal[c("AAA", "BBB")])
    warning(sprintf("STRICT_MATRIX|%d|%s|%s|%s", as.integer(params$window), ctx$ts_utc, encode(values[[1L]]), encode(values[[2L]])),
        call. = FALSE)
    ctx$hold()
}

availability_strict_capture <- function(expr) {
    messages <- character()
    value <- withCallingHandlers(force(expr), warning = function(condition) {
        message <- conditionMessage(condition)
        if (startsWith(message, "STRICT_MATRIX|")) {
            messages <<- c(messages, message)
        }
        invokeRestart("muffleWarning")
    })
    list(value = value, messages = messages)
}

availability_strict_sweep_messages <- function(sweep) {
    unlist(lapply(sweep$warnings, function(conditions) vapply(conditions, conditionMessage, character(1))), use.names = FALSE)
}

availability_strict_matrix <- function(messages) {
    messages <- messages[startsWith(messages, "STRICT_MATRIX|")]
    fields <- strsplit(messages, "|", fixed = TRUE)
    out <- data.frame(window = as.integer(vapply(fields, `[[`, character(1), 2L)), ts_utc = vapply(fields, `[[`,
        character(1), 3L), AAA = suppressWarnings(as.numeric(vapply(fields, `[[`, character(1), 4L))), BBB = suppressWarnings(as.numeric(vapply(fields,
        `[[`, character(1), 5L))), stringsAsFactors = FALSE)
    out[order(out$window, out$ts_utc), , drop = FALSE]
}

availability_strict_expected <- function(window) {
    pulses <- paste0(c("2020-01-01", "2020-01-02", "2020-01-04", "2020-01-05", "2020-01-06", "2020-01-07"), "T16:00:00Z")
    values <- switch(as.character(window), `2` = list(AAA = c(NA, 11, NA, NA, 15, 17), BBB = c(NA, NA, NA, NA,
        21, 23)), `3` = list(AAA = c(NA, NA, NA, NA, NA, 16), BBB = c(NA, NA, NA, NA, NA, 22)), stop("unsupported expected window"))
    data.frame(window = rep(as.integer(window), length(pulses)), ts_utc = pulses, AAA = values$AAA, BBB = values$BBB,
        stringsAsFactors = FALSE)
}

availability_carry_expected <- function(window) {
    out <- availability_strict_expected(window)
    out$AAA <- switch(as.character(window), `2` = c(NA, 11, 12, 13, 15, 17), `3` = c(NA, NA, 34/3, 38/3, 14, 16),
        stop("unsupported expected window"))
    out
}

availability_strict_policy <- function() {
    ledgr_history_policy(price_carry = NULL)
}

ws43_dispatch_dense_snapshot <- function(n = 55L) {
    ts <- as.POSIXct("2021-01-04 21:00:00", tz = "UTC") + 86400 * (seq_len(n) - 1L)
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", close = 10 + seq_len(n))
    bars$open <- bars$high <- bars$low <- bars$close
    bars$volume <- 100
    ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
}

ws43_registry_state <- function() {
    registry <- get(".ledgr_indicator_registry", asNamespace("ledgr"))
    ids <- sort(ls(registry))
    stats::setNames(vapply(ids, function(id) ledgr:::ledgr_indicator_fingerprint(get(id, envir = registry)), character(1)),
        ids)
}

workstream37_close <- function(n = 12L) {
    100 + seq_len(n) + sin(seq_len(n))
}

workstream37_clone_function <- function(fn, env) {
    out <- fn
    environment(out) <- env
    out
}

ws42_continuity_strategy <- function(ctx, params) {
    target <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (identical(day, "2021-01-08")) {
        target[["AAA"]] <- target[["AAA"]] + params$qty
    }
    if (identical(day, "2021-01-12")) {
        target[["AAA"]] <- target[["AAA"]] - 2
    }
    target
}

# ledgr-test-profile: review
testthat::test_that("carry_test_state windows are one economic chain equal to one run", {
  ledgr_test_claim("LCL-0297", block = "LTB-0303", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth", "corporate_rows_after_fills", "cost_columns_short", "disposition_skipped", "drop_hold", "entitlement_bound_after_fills", "fault_before_append", "fill_seq_contiguous", "frozen_opening_ignored", "hold_position", "lifetime_after_blocked_scheduled", "marks_from_close", "post_cash_not_installed", "post_omitted", "targets_wrong_refusal", "worker_capacity_lowered", "wrong_origin"))
  fixture <- ws42_continuity_fixture()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  exp <- fixture$exp
  days <- fixture$days
  grid <- ledgr_grid_named(candidate_1 = list(strategy = list(qty = 1)))
  folds <- ws42_continuity_folds(days)
  single <- ledgr:::ledgr_run_window(exp, params = list(qty = 1), window = ledgr:::ledgr_experiment_window(exp, days[[3L]],
      days[[8L]]), run_id = "continuity-single")
  on.exit(close(single), add = TRUE)
  chain <- ledgr_walk_forward(exp, grid, folds, selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
  on.exit(lapply(chain$test_runs, close), add = TRUE)
  testthat::expect_identical(chain$status, "DONE")
  testthat::expect_identical(length(chain$test_runs), 2L)
  first_fills <- ledgr_results(chain$test_runs[[1L]], "fills")
  testthat::expect_identical(first_fills$instrument_id, "AAA")
  testthat::expect_identical(first_fills$side, "BUY")
  testthat::expect_identical(first_fills$qty, 1)
  testthat::expect_identical(first_fills$price, 16)
  testthat::expect_identical(as.numeric(first_fills$ts_utc), as.numeric(as.POSIXct("2021-01-11 14:30:00", tz = "UTC")))
  second_fills <- ledgr_results(chain$test_runs[[2L]], "fills")
  testthat::expect_identical(second_fills$side, "SELL")
  testthat::expect_identical(second_fills$price, 18)
  fill_cols <- c("ts_utc", "instrument_id", "side", "qty", "price", "fee")
  testthat::expect_identical(ws42_rows(chain$test_runs, "fills", character())[, fill_cols], ws42_frame(ledgr_results(single,
      "fills"))[, fill_cols])
  dividend <- function(bt) {
      ledger <- ws42_frame(ledgr_results(bt, "ledger"))
      ledger <- ledger[ledger$event_type == "CASHFLOW" & ledger$source == "corporate_action_cash", ]
      data.frame(ts_utc = as.numeric(ledger$ts_utc), entitled_quantity = ledger$entitled_quantity, stringsAsFactors = FALSE)
  }
  testthat::expect_identical(nrow(dividend(chain$test_runs[[1L]])), 0L)
  posted <- dividend(chain$test_runs[[2L]])
  testthat::expect_identical(posted$ts_utc, as.numeric(as.POSIXct("2021-01-11 21:00:00", tz = "UTC")))
  testthat::expect_identical(posted$entitled_quantity, 2)
  testthat::expect_identical(posted, dividend(single))
  equity_cols <- c("ts_utc", "cash", "positions_value", "equity")
  chain_equity <- ws42_rows(chain$test_runs, "equity", character())[, equity_cols]
  testthat::expect_identical(chain_equity, ws42_frame(ledgr_results(single, "equity"))[, equity_cols])
  testthat::expect_identical(chain_equity$equity, c(1049, 1051, 1053, 1056, 1063, 1067))
  testthat::expect_identical(chain_equity$cash, c(1000, 1000, 1000, 985, 985, 1021))
  con <- ledgr:::get_connection(fixture$snapshot)
  for (bt in chain$test_runs) {
      rebuilt <- ledgr_state_reconstruct(bt$run_id, con)$equity_curve
      testthat::expect_identical(rebuilt$equity, ws42_frame(ledgr_results(bt, "equity"))$equity)
  }
  trade_cols <- c("instrument_id", "side", "qty", "price", "fee", "realized_pnl")
  chain_trades <- ws42_frame(ledgr_results(chain$test_runs[[2L]], "trades"))
  single_trades <- ws42_frame(ledgr_results(single, "trades"))
  testthat::expect_identical(chain_trades$realized_pnl, 16)
  testthat::expect_identical(chain_trades[, trade_cols], single_trades[, trade_cols])
  notice_count <- function(bt) {
      sum(ledgr_results(bt, "diagnostics")$reason_code == "sizing_intent_unavailable")
  }
  testthat::expect_identical(vapply(chain$test_runs, notice_count, integer(1L)), rep(1L, length(chain$test_runs)))
  testthat::expect_identical(notice_count(single), 1L)
  testthat::expect_identical(ws42_economic_diagnostics(chain$test_runs), ws42_economic_diagnostics(list(single)))
  availability_cols <- c("ts_utc", "instrument_id", "priced", "mark_source", "mark_age", "target_restricted")
  testthat::expect_identical(ws42_rows(chain$test_runs, "availability", character())[, availability_cols], ws42_frame(ledgr_results(single,
      "availability"))[, availability_cols])
  bbb <- ws42_rows(chain$test_runs, "availability", character())
  bbb <- bbb[bbb$instrument_id == "BBB", ]
  testthat::expect_identical(bbb$mark_source, c("current_close", "stale_close", "frozen_close", "frozen_close", "current_close",
      "current_close"))
  standalone <- ledgr:::ledgr_run_window(exp, params = list(qty = 1), window = ledgr:::ledgr_experiment_window(exp,
      days[[3L]], days[[5L]]), run_id = "continuity-standalone")
  on.exit(close(standalone), add = TRUE)
  testthat::expect_identical(nrow(ledgr_results(standalone, "fills")), 0L)
  standalone_diag <- ws42_frame(ledgr_results(standalone, "diagnostics"))
  testthat::expect_true("final_pulse_no_execution" %in% standalone_diag$reason_code)
  flat <- suppressWarnings(ledgr_walk_forward(exp, grid, folds, selection_rule = ledgr_rule_argmax("annualized_return"),
      seed = 1L, opening_state_policy = "flat_test_state"))
  on.exit(lapply(flat$test_runs, close), add = TRUE)
  testthat::expect_identical(nrow(ledgr_results(flat$test_runs[[1L]], "fills")), 0L)
  flat_second <- ws42_frame(ledgr_results(flat$test_runs[[2L]], "equity"))
  testthat::expect_identical(flat_second$cash[[1L]], 1000)
  testthat::expect_identical(flat_second$equity[[1L]], 1000 + 2 * 16 + 23)
  testthat::expect_identical(nrow(dividend(flat$test_runs[[2L]])), 0L)
  cases <- list(late_dividend = list(args = list("ordinary_cash_dividend", ledgr_corporate_actions_research()), event = "CASHFLOW",
      ts = "2021-01-12 21:00:00", final = 1064.5, status = "DONE"), late_acquisition = list(args = list("cash_acquisition",
      ledgr_corporate_actions_research()), event = "DISPOSITION", ts = "2021-01-12 21:00:00", final = 1063, status = "DONE"),
      refused_spin_off = list(args = list("spin_off", ledgr_corporate_actions(unsupported_quantity = "refuse")),
          event = NULL, final = 1058, status = "PARTIAL", reason = "corporate_action_quantity_refused"), strict_acquisition = list(args = list("cash_acquisition",
          ledgr_corporate_actions_strict()), event = NULL, final = 1058, status = "PARTIAL", reason = "terminal_settlement_unsupported"),
      next_pulse_dividend = list(args = list("ordinary_cash_dividend", ledgr_corporate_actions(cash_posting = "next_open"),
          effective = 6L, known = 1L, buy_bbb = 3), event = "CASHFLOW", ts = "2021-01-12 21:00:00", final = 1070.5,
          status = "DONE"), next_pulse_acquisition = list(args = list("cash_acquisition", ledgr_corporate_actions_research(),
          effective = 6L, known = 8L, buy_bbb = 3), event = "DISPOSITION", ts = "2021-01-13 21:00:00", final = 1070,
          status = "DONE"))
  for (name in names(cases)) {
      case <- cases[[name]]
      late <- do.call(ws42_late_action_fixture, case$args)
      one <- ledgr:::ledgr_run_window(late$exp, params = late$params, window = ledgr:::ledgr_experiment_window(late$exp,
          late$days[[3L]], late$days[[8L]]), run_id = paste0("late-single-", name))
      late_chain <- suppressWarnings(ledgr_walk_forward(late$exp, ledgr_grid_named(candidate_1 = list(strategy = late$params)),
          ws42_continuity_folds(late$days), selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L))
      expected <- ws42_chain_record(list(one))
      testthat::expect_identical(late_chain$status, case$status, info = name)
      testthat::expect_identical(ws42_chain_record(late_chain$test_runs), expected, info = name)
      testthat::expect_identical(expected$equity$equity[[nrow(expected$equity)]], case$final, info = name)
      action <- expected$events[grepl("corporate_action", expected$events$source, fixed = TRUE), ]
      if (is.null(case$event)) {
          testthat::expect_identical(nrow(action), 0L, info = name)
          testthat::expect_true(case$reason %in% expected$diagnostics$reason_code, info = name)
      }
      else {
          testthat::expect_identical(action$event_type, case$event, info = name)
          testthat::expect_identical(as.numeric(action$ts_utc), as.numeric(as.POSIXct(case$ts, tz = "UTC")), info = name)
      }
      close(one)
      lapply(late_chain$test_runs, close)
      ledgr_snapshot_close(late$snapshot)
  }
})

# ledgr-test-profile: review
testthat::test_that("scoring starts retain data-start feature and mark values", {
  ledgr_test_claim("LCL-0298", block = "LTB-0304", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "marks_from_close", "reused_lookup", "targets_wrong_refusal", "wrong_origin"))
  seen <- new.env()
  reader <- function(ctx) {
      list(fast = ctx[["fast"]][["AAA"]], bbb_mark = ctx$holding_value[["BBB"]]/ctx$position[["BBB"]], equity = ctx$equity)
  }
  opening <- ledgr_opening(cash = 1000, positions = c(BBB = 1), cost_basis = c(BBB = 21))
  fixture <- ws42_history_fixture(strategy = ws42_spy(seen, reader), opening = opening)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  axis <- fixture$axis
  days <- fixture$days
  dated <- ledgr_experiment(fixture$snapshot, ws42_spy(seen, reader), universe = ledgr_universe_members("u"), features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000,
          date = days[[4L]], positions = c(BBB = 1), cost_basis = c(BBB = 21)))
  close(ledgr_run(dated, params = list(tag = "run"), run_id = "start-run"))
  sweep <- ledgr_sweep(dated, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep"))))
  promoted <- ledgr_promote(dated, ledgr_candidate(sweep, 1L), run_id = "start-promote")
  on.exit(close(promoted), add = TRUE)
  window <- ledgr:::ledgr_experiment_window(fixture$exp, days[[4L]], days[[8L]])
  close(ledgr:::ledgr_run_window(fixture$exp, params = list(tag = "run_window"), window = window, run_id = "start-window"))
  ledgr:::ledgr_sweep_window(fixture$exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep_window"))),
      window)
  pre_grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "precompute")))
  precomputed <- ledgr_precompute_features(dated, pre_grid)
  ledgr_sweep(dated, pre_grid, precomputed_features = precomputed)
  testthat::expect_identical(precomputed$history_axis$calculation_start_utc, ws42_iso(axis[[1L]]))
  testthat::expect_null(precomputed$warmup_range)
  expected <- list(fast = 13.5, bbb_mark = 22, equity = 1022)
  for (tag in c("run", "sweep", "run_window", "sweep_window", "precompute")) {
      testthat::expect_identical(seen[[paste(tag, ws42_iso(axis[[4L]]))]], expected, info = tag)
  }
  promoted_equity <- ws42_frame(ledgr_results(promoted, "equity"))
  testthat::expect_identical(promoted_equity$equity[[1L]], 1022)
  inspected <- ledgr_pulse_snapshot(dated, ts_utc = axis[[4L]])
  testthat::expect_identical(reader(inspected), expected)
  marks <- ws42_frame(ledgr_results(promoted, "availability"))
  marks <- marks[marks$instrument_id == "BBB", ]
  testthat::expect_identical(marks$mark_age[[1L]], 2L)
  testthat::expect_identical(marks$mark_source[[1L]], "stale_close")
  rebuilt <- ledgr_state_reconstruct("start-run", ledgr:::get_connection(fixture$snapshot))
  testthat::expect_identical(rebuilt$equity_curve$equity[[1L]], 1022)
  builds <- new.env()
  builds$n <- 0L
  original <- ledgr:::ledgr_history_substrate
  testthat::local_mocked_bindings(ledgr_history_substrate = function(...) {
      builds$n <- builds$n + 1L
      original(...)
  }, .package = "ledgr")
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(days[[1L]], days[[2L]], days[[3L]], days[[5L]], fold_seq = 1L),
      ledgr_fold(days[[1L]], days[[5L]], days[[6L]], days[[8L]], fold_seq = 2L)), constructor = list(type_id = "explicit"))
  session <- ledgr_walk_forward(fixture$exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "wf"))), folds,
      selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
  on.exit(lapply(session$test_runs, close), add = TRUE)
  testthat::expect_identical(builds$n, 1L)
  testthat::expect_identical(seen[[paste("wf", ws42_iso(axis[[3L]]))]]$fast, 12.5)
})

# ledgr-test-profile: review
testthat::test_that("civil fact dates retain venue resolution evidence", {
  ledgr_test_claim("LCL-0282", block = "LTB-0284", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  cases <- list(Sydney = c("Australia/Sydney", "XASX"), Honolulu = c("Pacific/Honolulu", "XHNL"), New_York = c("America/New_York",
      "XNYS"))
  for (case in cases) {
      sessions <- history_foundation_sessions(case[[1L]], case[[2L]])
      membership <- ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.Date("2020-01-02"),
          effective_to = as.Date("2020-01-06"), knowledge_time = as.Date("2020-01-02"), member = TRUE, source = "fixture"),
          universe_id = "research")
      bundle <- ledgr_facts(sessions, membership)
      row <- ledgr:::ledgr_facts_family(bundle, "membership")[[1L]]$rows
      evidence <- ledgr:::ledgr_json_read_nested(row$civil_time_json[[1L]])
      testthat::expect_identical(evidence$effective_from$civil_date, "2020-01-02")
      testthat::expect_identical(evidence$effective_from$timezone, case[[1L]])
      testthat::expect_identical(evidence$effective_from$venue_id, case[[2L]])
      testthat::expect_identical(evidence$effective_from$calendar_id, case[[2L]])
      testthat::expect_identical(evidence$effective_from$resolved_ts_utc, ledgr:::ledgr_fact_time_token(sessions$rows$session_open[[1L]]))
      testthat::expect_identical(as.numeric(row$effective_from[[1L]]), as.numeric(sessions$rows$session_open[[1L]]))
      testthat::expect_identical(as.numeric(row$effective_to[[1L]]), as.numeric(sessions$rows$session_open[[5L]]))
      testthat::expect_identical(as.numeric(row$knowledge_time[[1L]]), as.numeric(sessions$rows$session_open[[1L]]))
      testthat::expect_identical(evidence$effective_to$resolved_ts_utc, ledgr:::ledgr_fact_time_token(sessions$rows$session_open[[5L]]))
      testthat::expect_identical(evidence$knowledge_time$resolved_ts_utc, ledgr:::ledgr_fact_time_token(sessions$rows$session_open[[1L]]))
      testthat::expect_false(format(row$effective_from[[1L]], "%H:%M:%S", tz = "UTC") == "00:00:00")
  }
  membership <- ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.Date("2020-01-02"),
      knowledge_time = as.Date("2020-01-02"), member = TRUE, source = "fixture"), universe_id = "research")
  testthat::expect_error(ledgr_facts(membership), class = "ledgr_fact_civil_date_unresolved")
  testthat::expect_error(ledgr_facts(history_foundation_sessions("America/New_York", "A"), history_foundation_sessions("America/New_York",
      "B"), membership), class = "ledgr_fact_civil_date_unresolved")
  fixture <- history_foundation_snapshot()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  dated <- ledgr_experiment(fixture$snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 1000,
      date = as.Date("2020-01-03")), universe = ledgr_universe_members("research"), cost_model = ledgr_cost_zero())
  testthat::expect_identical(dated$opening$date, ledgr_iso_utc(fixture$sessions$rows$session_open[[2L]]))
  dated_run <- ledgr_run(dated, run_id = "civil-date-run")
  on.exit(close(dated_run), add = TRUE)
  testthat::expect_identical(dated_run$config$backtest$start_ts_utc, ledgr_iso_utc(fixture$sessions$rows$session_open[[2L]]))
  dated_sweep <- ledgr_sweep(dated, ledgr_grid_named(candidate_1 = list(strategy = list())))
  testthat::expect_identical(attr(dated_sweep, "scoring_range")$start, ledgr_iso_utc(fixture$sessions$rows$session_close[[2L]]))
  window <- ledgr_experiment_window(dated, as.Date("2020-01-03"), as.Date("2020-01-06"))
  testthat::expect_identical(as.numeric(window$scoring_start_utc), as.numeric(fixture$sessions$rows$session_open[[2L]]))
  testthat::expect_identical(as.numeric(window$scoring_end_utc), as.numeric(fixture$sessions$rows$session_close[[5L]]))
  fold <- ledgr_fold(train_start = as.Date("2020-01-02"), train_end = as.Date("2020-01-03"), test_start = as.Date("2020-01-04"),
      test_end = as.Date("2020-01-05"))
  fold_window <- ledgr:::ledgr_experiment_window_from_fold(dated, fold, "test", "flat_test_state")
  testthat::expect_identical(as.numeric(fold_window$scoring_start_utc), as.numeric(fixture$sessions$rows$session_open[[3L]]))
  testthat::expect_identical(as.numeric(fold_window$scoring_end_utc), as.numeric(fixture$sessions$rows$session_close[[4L]]))
  precomputed <- ledgr_precompute_features(dated, ledgr_grid_named(candidate_1 = list(strategy = list())), start = as.Date("2020-01-03"),
      end = as.Date("2020-01-06"))
  testthat::expect_identical(precomputed$scoring_range$start, ledgr_iso_utc(fixture$sessions$rows$session_open[[2L]]))
  testthat::expect_identical(precomputed$scoring_range$end, ledgr_iso_utc(fixture$sessions$rows$session_close[[5L]]))
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(as.Date("2020-01-02"), as.Date("2020-01-03"), as.Date("2020-01-04"),
      as.Date("2020-01-05"), fold_seq = 1L), ledgr_fold(as.Date("2020-01-03"), as.Date("2020-01-04"), as.Date("2020-01-06"),
      as.Date("2020-01-07"), fold_seq = 2L)), constructor = list(type_id = "explicit"))
  walk_forward_experiment <- ledgr_experiment(fixture$snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 1000,
      positions = c(AAA = 1), cost_basis = c(AAA = 101)), universe = ledgr_universe_members("research"), cost_model = ledgr_cost_zero())
  walk_forward <- ledgr_walk_forward(walk_forward_experiment, grid = ledgr_grid_named(candidate_1 = list(strategy = list())),
      folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"), seed = 47L)
  on.exit(invisible(lapply(walk_forward$test_runs, close)), add = TRUE)
  expected_test_start <- fixture$sessions$rows$session_open[c(3L, 5L)]
  expected_test_end <- fixture$sessions$rows$session_close[c(4L, 6L)]
  testthat::expect_identical(as.numeric(walk_forward$folds$test_start_utc), as.numeric(expected_test_start))
  testthat::expect_identical(as.numeric(walk_forward$folds$test_end_utc), as.numeric(expected_test_end))
  reopened <- ledgr_walk_forward_open(fixture$snapshot, walk_forward$session_id)
  testthat::expect_identical(as.numeric(reopened$folds$test_start_utc), as.numeric(expected_test_start))
  candidate <- ledgr_candidate(reopened, fold_seq = 1L)
  testthat::expect_identical(as.numeric(candidate$sweep_meta$scoring_range$start), as.numeric(fixture$sessions$rows$session_close[[1L]]))
  testthat::expect_identical(as.numeric(candidate$sweep_meta$scoring_range$end), as.numeric(fixture$sessions$rows$session_close[[2L]]))
  testthat::expect_error(ledgr:::ledgr_snapshot_resolve_civil_boundary(fixture$snapshot, as.Date("2020-01-12"), "open"),
      class = "ledgr_session_boundary_unresolved")
  con <- ledgr:::get_connection(fixture$snapshot)
  DBI::dbExecute(con, paste("INSERT INTO snapshot_sessions (snapshot_id, venue_id, session_date,", "effective_from, effective_to, knowledge_time, status, session_open,",
      "session_close, provenance_json)", "SELECT snapshot_id, 'XNAS', session_date, effective_from, effective_to,",
      "knowledge_time, status, session_open, session_close, provenance_json", "FROM snapshot_sessions WHERE snapshot_id = ?",
      "AND session_date = DATE '2020-01-02'"), params = list(fixture$snapshot$snapshot_id))
  testthat::expect_error(ledgr:::ledgr_snapshot_resolve_civil_boundary(fixture$snapshot, as.Date("2020-01-02"), "open"),
      class = "ledgr_session_boundary_unresolved")
})

# ledgr-test-profile: review
testthat::test_that("effective and knowledge clocks remain distinct", {
  ledgr_test_claim("LCL-0286", block = "LTB-0288", rule = "contract-context-pulse-data", kind = "invariant")
  at <- function(day) as.POSIXct(as.Date("2020-01-01") + day - 1L, tz = "UTC")
  family <- ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = at(2), effective_to = at(6),
      knowledge_time = at(4), status = "halted", source = "fixture", precedence = 1L, stringsAsFactors = FALSE))
  row <- family$rows[1L, , drop = FALSE]
  testthat::expect_identical(row$effective_from[[1L]], at(2))
  testthat::expect_identical(row$knowledge_time[[1L]], at(4))
  data <- list(families = data.frame(family = "trading_status", scope_id = "instrument"), status = family$rows, lifetime = data.frame(),
      membership = data.frame(), membership_sets = data.frame(), sessions = NULL)
  provider <- ledgr:::ledgr_availability_provider_build_prepared(data, list(universe = list(instrument_ids = "AAA"),
      availability = list(universe_rule = NULL)), "fixture")
  testthat::expect_identical(unname(provider$facts(at(3), "AAA")$status), "unknown")
  testthat::expect_identical(unname(provider$facts(at(4), "AAA")$status), "halted")
  segments <- ledgr:::ledgr_availability_prepared_segments(family$rows, key = "AAA", n_planes = 1L, default_codes = 0L,
      resolve = function(index) 1L)
  testthat::expect_identical(segments$effective_start, as.numeric(at(2)))
  testthat::expect_identical(segments$knowledge_start, as.numeric(at(4)))
})

# ledgr-test-profile: review
testthat::test_that("correction chains have one graph policy", {
  ledgr_test_claim("LCL-0283", block = "LTB-0285", rule = "contract-context-pulse-data", kind = "reference")
  at <- function(day) as.POSIXct(as.Date("2020-01-01") + day - 1L, tz = "UTC")
  rows <- function(ids, from, to, known, status, supersedes, precedence = 1L) {
      data.frame(instrument_id = "AAA", effective_from = from, effective_to = to, knowledge_time = known, status = status,
          source = "fixture", precedence = precedence, fact_id = ids, supersedes_fact_id = supersedes, stringsAsFactors = FALSE)
  }
  monotone <- rows(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "quotation_only"), c(NA, "a", "b"))
  testthat::expect_s3_class(ledgr_facts_trading_status(monotone), "ledgr_facts_trading_status")
  earlier <- rows(c("a", "b"), c(at(3), at(2)), at(7), at(2:3), c("halted", "active"), c(NA, "a"), c(5L, 1L))
  family <- ledgr_facts_trading_status(earlier)
  data <- list(families = data.frame(family = "trading_status", scope_id = "instrument"), status = family$rows, lifetime = data.frame(),
      membership = data.frame(), membership_sets = data.frame(), sessions = NULL)
  provider <- ledgr:::ledgr_availability_provider_build_prepared(data, list(universe = list(instrument_ids = "AAA"),
      availability = list(universe_rule = NULL)), "fixture")
  testthat::expect_identical(unname(provider$facts(at(4), "AAA")$status), "active")
  nonmonotone <- monotone
  nonmonotone$knowledge_time <- at(c(2, 5, 3))
  testthat::expect_error(ledgr_facts_trading_status(nonmonotone), class = "ledgr_fact_invalid_supersession")
  early_end <- rows(c("a", "b"), c(at(2), at(3)), c(at(7), at(5)), at(2:3), c("halted", "active"), c(NA, "a"))
  testthat::expect_error(ledgr_facts_trading_status(early_end), class = "ledgr_fact_invalid_supersession")
  siblings <- rows(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "quotation_only"), c(NA, "a", "a"))
  testthat::expect_error(ledgr_facts_trading_status(siblings), class = "ledgr_fact_structural_conflict")
  unrelated <- rows(c("a", "b", "c", "d"), at(2), at(7), at(2:5), c("halted", "active", "halted", "quotation_only"),
      c(NA, "a", NA, "c"), c(1L, 2L, 1L, 2L))
  testthat::expect_error(ledgr_facts_trading_status(unrelated), class = "ledgr_fact_structural_conflict")
  revival <- rows(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "halted"), c(NA, "a", "b"))
  revival_family <- ledgr_facts_trading_status(revival)
  revival_data <- data
  revival_data$status <- revival_family$rows
  revival_provider <- ledgr:::ledgr_availability_provider_build_prepared(revival_data, list(universe = list(instrument_ids = "AAA"),
      availability = list(universe_rule = NULL)), "fixture")
  testthat::expect_identical(unname(revival_provider$facts(at(4), "AAA")$status), "halted")
  same_assertion <- rows(c("a", "b", "c"), at(2), at(7), at(2:4), rep("halted", 3L), c(NA, "a", "a"))
  testthat::expect_s3_class(ledgr_facts_trading_status(same_assertion), "ledgr_facts_trading_status")
  cycle <- rows(c("a", "b"), at(2), at(7), at(2), c("halted", "active"), c("b", "a"))
  testthat::expect_error(ledgr_facts_trading_status(cycle), class = "ledgr_fact_invalid_supersession")
  dangling <- rows("a", at(2), at(7), at(2), "halted", "missing")
  testthat::expect_error(ledgr_facts_trading_status(dangling), class = "ledgr_fact_invalid_supersession")
  testthat::expect_setequal(ledgr:::ledgr_status_runtime_conflicts(siblings), c("b", "c"))
  conflict_data <- data
  conflict_data$status <- siblings
  conflict_provider <- ledgr:::ledgr_availability_provider_build_prepared(conflict_data, list(universe = list(instrument_ids = "AAA"),
      availability = list(universe_rule = NULL)), "fixture")
  testthat::expect_identical(unname(conflict_provider$facts(at(4), "AAA")$status), "conflicting")
})

# ledgr-test-profile: review
testthat::test_that("corporate-action clocks distinguish three cases", {
  ledgr_test_claim("LCL-0284", block = "LTB-0286", rule = "contract-context-pulse-data", kind = "invariant", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "drop_hold", "fault_before_append", "post_omitted", "targets_wrong_refusal"))
  base <- data.frame(subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", complete = TRUE, provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE, source = "fixture", stringsAsFactors = FALSE)
  event <- base
  event$entitlement_time <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  event_family <- ledgr_facts_equity_corporate_actions(event)
  testthat::expect_identical(event_family$rows$knowledge_time, event_family$rows$entitlement_time)
  civil_event <- base
  civil_event$entitlement_time <- as.Date("2020-01-03")
  civil_bundle <- ledgr_facts(history_foundation_sessions(), ledgr_facts_equity_corporate_actions(civil_event))
  civil_row <- ledgr:::ledgr_facts_family(civil_bundle, "equity_corporate_actions")[[1L]]$rows
  civil_sessions <- ledgr:::ledgr_facts_family(civil_bundle, "sessions")[[1L]]$rows
  session_index <- match(as.Date("2020-01-03"), civil_sessions$session_date)
  testthat::expect_identical(as.numeric(civil_row$knowledge_time), as.numeric(civil_sessions$session_open[[session_index]]))
  testthat::expect_identical(as.numeric(civil_row$entitlement_time), as.numeric(civil_sessions$session_close[[session_index]]))
  civil_evidence <- ledgr:::ledgr_json_read_nested(civil_row$civil_time_json[[1L]])
  testthat::expect_false(identical(civil_evidence$knowledge_time$resolved_ts_utc, civil_evidence$entitlement_time$resolved_ts_utc))
  rebundled <- do.call(ledgr_facts, civil_bundle$families)
  testthat::expect_identical(rebundled, civil_bundle)
  testthat::expect_identical(ledgr:::ledgr_facts_family(rebundled, "equity_corporate_actions")[[1L]]$rows$civil_time_json,
      civil_row$civil_time_json)
  audit <- ledgr_facts_equity_corporate_actions(base)
  testthat::expect_true(is.na(audit$rows$knowledge_time[[1L]]))
  malformed <- base
  malformed$knowledge_time <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  malformed <- ledgr_facts_equity_corporate_actions(malformed)$rows
  pulses <- as.POSIXct(c("2020-01-02 16:00:00", "2020-01-03 16:00:00"), tz = "UTC")
  plan <- ledgr:::ledgr_corporate_action_plan(malformed, ledgr:::ledgr_corporate_action_policy_identity(ledgr_corporate_actions_research()),
      pulses, "AAA")
  testthat::expect_no_error(plan$check_clocks(1L))
  error <- testthat::expect_error(plan$check_clocks(2L), class = "ledgr_corporate_action_clock_missing")
  testthat::expect_s3_class(error, "ledgr_invalid_corporate_action_event")
  testthat::expect_identical(error$fact_id, malformed$fact_id[[1L]])
  testthat::expect_identical(error$parent_instrument_id, "AAA")
  testthat::expect_identical(error$knowledge_time, malformed$knowledge_time[[1L]])
  testthat::expect_true(is.na(error$entitlement_time))
  testthat::expect_true(is.na(error$effective_time))
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:2,
      open = 100, high = 101, low = 99, close = 100, volume = 1000)
  clockless <- base
  clockless$knowledge_time <- bars$ts_utc[[2L]]
  snapshot <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(ledgr_facts_equity_corporate_actions(clockless)),
      price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, function(ctx, params) ctx$hold(),
      cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(experiment, run_id = "clockless-corporate-action"), class = "ledgr_corporate_action_clock_missing")
  sweep <- ledgr_sweep(experiment, ledgr_grid_named(candidate_1 = list(strategy = list())))
  testthat::expect_identical(sweep$status, "FAILED")
  testthat::expect_identical(sweep$error_class, "ledgr_corporate_action_clock_missing")
  dense_snapshot <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(event_family), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  dense_experiment <- ledgr_experiment(dense_snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 1000,
      positions = c(AAA = 2), cost_basis = c(AAA = 100)), cost_model = ledgr_cost_zero())
  dense_run <- ledgr_run(dense_experiment, run_id = "assumed-knowledge-dense")
  on.exit(close(dense_run), add = TRUE)
  dense_summary <- ledgr:::ledgr_corporate_action_summary(dense_run)
  testthat::expect_identical(dense_summary$gross_cash_posted, 2)
  testthat::expect_identical(dense_summary$choice_counts[["cash_amount.gross"]], 1L)
})

# ledgr-test-profile: review
testthat::test_that("history frame, matrix and scalar reads agree with fixture arithmetic", {
  ledgr_test_claim("LCL-0292", block = "LTB-0297", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "reused_lookup", "targets_wrong_refusal"))
  captured <- ws42_capture_run(reader = function(ctx) {
      list(close = ledgr_history_frame(ctx, bar = "close", lookback = Inf), close_long = ledgr_history_frame(ctx,
          bar = "close", lookback = Inf, layout = "long"), fast = ledgr_history_frame(ctx, feature = "fast", lookback = 2L),
          concrete = ledgr_history_frame(ctx, feature = "sma_2", lookback = 2L, layout = "long"), decision = ledgr_history_frame(ctx,
              bar = "close", lookback = 1L, instruments = "decision_axis", min_observations = 0L), explicit = ledgr_history_frame(ctx,
              bar = "close", lookback = 2L, instruments = c("CCC", "AAA"), min_observations = 0L), empty = ledgr_history_frame(ctx,
              bar = "close", lookback = 0L), empty_long = ledgr_history_frame(ctx, bar = "close", lookback = 0L,
              layout = "long"), none = ledgr_history_frame(ctx, bar = "close", lookback = 2L, instruments = character()),
          scalar = list(close = ctx$close[["AAA"]], vec_close = ctx$close, ids = ctx$universe, feature = ctx[["fast"]][["AAA"]],
              vec_fast = ctx[["fast"]]), ctx = ctx)
  })
  on.exit({
      close(captured$bt)
      ledgr_snapshot_close(captured$fixture$snapshot)
  }, add = TRUE)
  axis <- captured$fixture$axis
  at5 <- captured$seen[[ws42_iso(axis[[5L]])]]
  at7 <- captured$seen[[ws42_iso(axis[[7L]])]]
  close5 <- at5$close
  testthat::expect_s3_class(close5, "ledgr_history")
  testthat::expect_identical(names(close5), c("ts_utc", "AAA", "BBB", "CCC"))
  testthat::expect_identical(as.numeric(close5$ts_utc), as.numeric(axis[1:5]))
  testthat::expect_identical(close5$AAA, c(11, 12, 13, 14, 15))
  testthat::expect_identical(close5$BBB, c(21, 22, 22, 22, 25))
  testthat::expect_identical(close5$CCC, c(31, 32, 33, 34, 35))
  meta5 <- attr(close5, "ledgr_history")
  long5 <- at5$close_long
  testthat::expect_identical(meta5$source$id, "close")
  testthat::expect_identical(as.numeric(meta5$data_start_utc), as.numeric(axis[[1L]]))
  testthat::expect_identical(as.numeric(meta5$window_start_utc), as.numeric(axis[[1L]]))
  testthat::expect_identical(as.numeric(meta5$cutoff_utc), as.numeric(axis[[5L]]))
  testthat::expect_identical(meta5$requested_lookback, Inf)
  testthat::expect_identical(meta5$available_lookback, 5L)
  testthat::expect_identical(meta5$policy_identity$price_carry, 5L)
  testthat::expect_identical(long5$input_carried[long5$instrument_id == "BBB"], c(FALSE, FALSE, TRUE, TRUE, FALSE))
  testthat::expect_identical(long5$carry_age_sessions[long5$instrument_id == "BBB"], c(0L, 0L, 1L, 2L, 0L))
  testthat::expect_identical(as.numeric(long5$source_ts_utc[long5$instrument_id == "BBB"])[3:4], rep(as.numeric(axis[[2L]]),
      2L))
  testthat::expect_identical(long5$is_missing[long5$instrument_id == "BBB"], c(FALSE, FALSE, TRUE, TRUE, FALSE))
  testthat::expect_identical(meta5$selection$carried_input_count, c(0L, 2L, 0L))
  testthat::expect_identical(meta5$selection$carried_input_share, c(0, 0.4, 0))
  matrix5 <- ledgr_history_matrix(close5)
  testthat::expect_identical(dimnames(matrix5), list(ws42_iso(axis[1:5]), c("AAA", "BBB", "CCC")))
  testthat::expect_identical(unname(matrix5[, "BBB"]), c(21, 22, 22, 22, 25))
  testthat::expect_identical(ledgr_history_matrix(at5$close_long), matrix5)
  direct5 <- ledgr_history_matrix(at5$ctx, bar = "close", lookback = Inf)
  testthat::expect_identical(direct5, matrix5)
  testthat::expect_s3_class(direct5, "ledgr_history_matrix")
  testthat::expect_true(is.matrix(direct5))
  testthat::expect_true(is.double(direct5))
  testthat::expect_identical(ledgr_history_info(direct5), ledgr_history_info(matrix5))
  testthat::expect_identical(names(long5)[1:4], c("ts_utc", "instrument_id", "source", "value"))
  testthat::expect_identical(long5$instrument_id[1:3], c("AAA", "BBB", "CCC"))
  testthat::expect_identical(unique(long5$source), "bar:close")
  testthat::expect_identical(long5$value[long5$instrument_id == "BBB"], c(21, 22, 22, 22, 25))
  testthat::expect_identical(long5$input_carried[long5$instrument_id == "BBB"], c(FALSE, FALSE, TRUE, TRUE, FALSE))
  testthat::expect_identical(at5$scalar$close, 15)
  testthat::expect_identical(at5$scalar$ids, c("AAA", "BBB", "CCC"))
  testthat::expect_identical(at5$scalar$vec_close, matrix5[5L, ])
  fast5 <- at5$fast
  testthat::expect_identical(names(fast5), c("ts_utc", "AAA", "BBB", "CCC"))
  testthat::expect_identical(fast5$AAA, c(13.5, 14.5))
  testthat::expect_identical(fast5$BBB, c(22, 23.5))
  testthat::expect_identical(fast5$CCC, c(33.5, 34.5))
  testthat::expect_identical(attr(fast5, "ledgr_history")$source$id, "sma_2")
  testthat::expect_identical(at5$scalar$feature, 14.5)
  testthat::expect_identical(at5$scalar$vec_fast, stats::setNames(c(14.5, 23.5, 34.5), c("AAA", "BBB", "CCC")))
  testthat::expect_identical(as.matrix(ledgr_history_matrix(at5$concrete)), as.matrix(ledgr_history_matrix(fast5)))
  testthat::expect_identical(unique(at5$concrete$source), "feature:sma_2")
  testthat::expect_error(ledgr_history_frame(at5$ctx, feature = "slow", lookback = Inf), class = "ledgr_unknown_feature_id")
  testthat::expect_error(ledgr_history_frame(at5$ctx, bar = "close", feature = "fast", lookback = Inf), class = "ledgr_invalid_history_request")
  testthat::expect_error(ledgr_history_frame(at5$ctx, bar = "vwap", lookback = Inf), class = "ledgr_invalid_history_field")
  testthat::expect_identical(names(at7$close), c("ts_utc", "AAA", "BBB"))
  testthat::expect_identical(names(at7$decision), c("ts_utc", "AAA", "BBB", "CCC"))
  testthat::expect_identical(at7$decision$CCC, NA_real_)
  explicit <- at7$explicit
  testthat::expect_identical(names(explicit), c("ts_utc", "CCC", "AAA"))
  testthat::expect_identical(explicit$AAA, c(16, 17))
  explicit_selection <- attr(explicit, "ledgr_history")$selection
  ccc <- explicit_selection[explicit_selection$instrument_id == "CCC", ]
  testthat::expect_true(ccc$requested)
  testthat::expect_true(ccc$included)
  testthat::expect_false(ccc$admissible)
  testthat::expect_identical(ccc$admissibility_reason, "target_restricted")
  bbb <- explicit_selection[explicit_selection$instrument_id == "BBB", ]
  testthat::expect_false(bbb$requested)
  testthat::expect_identical(bbb$exclusion_reason, "not_requested")
  testthat::expect_error(ledgr_history_frame(at7$ctx, bar = "close", lookback = Inf, instruments = c("AAA", "ZZZ")),
      class = "ledgr_history_unknown_instrument")
  testthat::expect_error(ledgr_history_frame(at7$ctx, bar = "close", lookback = Inf, instruments = c("AAA", "AAA")),
      class = "ledgr_invalid_history_request")
  outside <- at5$ctx
  outside$.history <- ledgr:::ledgr_history_view(outside$.history$service, length(axis) + 1L)
  testthat::expect_error(ledgr_history_frame(outside, bar = "close", lookback = Inf), class = "ledgr_history_outside_axis")
  empty <- at5$empty
  testthat::expect_identical(nrow(empty), 0L)
  testthat::expect_identical(names(empty), c("ts_utc", "AAA", "BBB", "CCC"))
  testthat::expect_s3_class(empty$ts_utc, "POSIXct")
  testthat::expect_true(all(vapply(empty[-1L], is.double, logical(1))))
  testthat::expect_identical(dim(ledgr_history_matrix(empty)), c(0L, 3L))
  testthat::expect_identical(dimnames(ledgr_history_matrix(empty)), list(NULL, c("AAA", "BBB", "CCC")))
  empty_long <- at5$empty_long
  testthat::expect_identical(nrow(empty_long), 0L)
  testthat::expect_s3_class(empty_long$ts_utc, "POSIXct")
  testthat::expect_type(empty_long$instrument_id, "character")
  testthat::expect_type(empty_long$source, "character")
  testthat::expect_type(empty_long$value, "double")
  testthat::expect_identical(dim(ledgr_history_matrix(empty_long)), c(0L, 3L))
  none <- at5$none
  testthat::expect_identical(names(none), "ts_utc")
  testthat::expect_identical(as.numeric(none$ts_utc), as.numeric(axis[4:5]))
  testthat::expect_identical(dim(ledgr_history_matrix(none)), c(2L, 0L))
  testthat::expect_identical(dimnames(ledgr_history_matrix(none)), list(ws42_iso(axis[4:5]), NULL))
  dense <- ledgr_pulse_snapshot(captured$fixture$snapshot, universe = "AAA", ts_utc = axis[[2L]])
  on.exit(close(dense), add = TRUE)
  testthat::expect_error(ledgr_history_frame(dense, bar = "close", lookback = Inf), class = "ledgr_history_unavailable")
  testthat::expect_error(ledgr_history_matrix(data.frame(ts_utc = axis)), class = "ledgr_invalid_history_result")
})

# ledgr-test-profile: review
testthat::test_that("history results are cutoff-exact suffixes and stay immutable", {
  ledgr_test_claim("LCL-1137", block = "LTB-0298", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  for (policy in list(ledgr_history_policy(price_carry = 2L), ledgr_history_policy(price_carry = NULL))) {
      hostile <- ws42_hostile_substrate(policy)
      service <- ledgr:::ledgr_history_read_service(hostile$substrate)
      n <- length(hostile$axis)
      for (cutoff_col in c(n:1L, 1:n)) {
          for (field in c("close", "open", "volume")) {
              oracle <- ledgr:::ledgr_history_substrate_treated_field(hostile$substrate, field, cutoff = hostile$axis[[cutoff_col]],
                  observation_idx = seq_len(cutoff_col))
              read <- ws42_read(service, cutoff_col, field, layout = "long")
              for (plane in setdiff(ledgr:::ledgr_history_cell_fields(), "source_ts_utc")) {
                  testthat::expect_identical(unname(read[[plane]]), unname(as.vector(oracle[[plane]])), info = paste(field,
                    cutoff_col, plane))
              }
              testthat::expect_identical(unname(as.numeric(read$source_ts_utc)), unname(as.vector(oracle$source_ts_utc)),
                  info = paste(field, cutoff_col, "source_ts_utc"))
              print_cell <- !oracle$expected & oracle$observed
              value <- t(oracle$value)
              raw <- hostile$substrate$bars[[field]][, seq_len(cutoff_col), drop = FALSE]
              value[t(print_cell)] <- t(raw)[t(print_cell)]
              testthat::expect_identical(unname(as.matrix(ledgr_history_matrix(read))), unname(value), info = paste(field,
                  cutoff_col, "value"))
          }
      }
  }
  hostile <- ws42_hostile_substrate()
  service <- ledgr:::ledgr_history_read_service(hostile$substrate)
  before <- ws42_read(service, 5L, "close", ids = "AAA")
  before_bytes <- serialize(before, NULL)
  after <- ws42_read(service, 6L, "close", ids = "AAA")
  after_long <- ws42_read(service, 6L, "close", ids = "AAA", layout = "long")
  testthat::expect_identical(before$AAA, c(101, 101, 101, 110, 113))
  testthat::expect_identical(after$AAA, c(101, 101, 101, 110, 113, NA))
  testthat::expect_identical(after_long$missing_reason[4:6], c("inactive_interval_print", "inactive_interval_print",
      "not_expected"))
  testthat::expect_identical(after_long$expected[4:6], rep(FALSE, 3L))
  testthat::expect_identical(after_long$calculation_valid[4:6], rep(FALSE, 3L))
  testthat::expect_identical(after_long$barrier_reason[4:6], rep("lifetime_inactive", 3L))
  testthat::expect_identical(serialize(before, NULL), before_bytes)
  testthat::expect_identical(ws42_read(service, 5L, "close", ids = "AAA"), before)
  captured <- ws42_capture_run(reader = function(ctx) {
      list(inf = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L),
          inf_long = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L,
              layout = "long"), tail3 = ledgr_history_frame(ctx, bar = "close", lookback = 3L, instruments = "decision_axis"),
          tail3_long = ledgr_history_frame(ctx, bar = "close", lookback = 3L, instruments = "decision_axis", layout = "long"),
          tail1 = ledgr_history_frame(ctx, bar = "close", lookback = 1L, instruments = "decision_axis"), fast_inf = ledgr_history_frame(ctx,
              feature = "fast", lookback = Inf, min_observations = 0L), fast1 = ledgr_history_frame(ctx, feature = "fast",
              lookback = 1L), ctx = ctx)
  })
  on.exit({
      close(captured$bt)
      ledgr_snapshot_close(captured$fixture$snapshot)
  }, add = TRUE)
  axis <- captured$fixture$axis
  at5 <- captured$seen[[ws42_iso(axis[[5L]])]]
  at6 <- captured$seen[[ws42_iso(axis[[6L]])]]
  at7 <- captured$seen[[ws42_iso(axis[[7L]])]]
  inf <- attr(at5$inf, "ledgr_history")
  tail3 <- attr(at5$tail3, "ledgr_history")
  testthat::expect_identical(as.matrix(ledgr_history_matrix(at5$tail3)), ledgr_history_matrix(at5$inf)[3:5, , drop = FALSE])
  for (plane in ledgr:::ledgr_history_cell_fields()) {
      testthat::expect_identical(at5$tail3_long[[plane]], at5$inf_long[[plane]][at5$inf_long$ts_utc %in% at5$tail3_long$ts_utc])
  }
  testthat::expect_false(inf$used_before_window)
  testthat::expect_true(tail3$used_before_window)
  testthat::expect_false(attr(at5$tail1, "ledgr_history")$used_before_window)
  testthat::expect_false(attr(at5$fast_inf, "ledgr_history")$used_before_window)
  testthat::expect_true(attr(at5$fast1, "ledgr_history")$used_before_window)
  testthat::expect_identical(max(as.numeric(at5$inf$ts_utc)), as.numeric(axis[[5L]]))
  testthat::expect_identical(nrow(at5$inf), 5L)
  six_bytes <- serialize(at6$inf, NULL)
  testthat::expect_identical(at6$inf$CCC[[6L]], 35)
  testthat::expect_true(at6$inf_long$input_carried[at6$inf_long$instrument_id == "CCC" & at6$inf_long$ts_utc == axis[[6L]]])
  testthat::expect_identical(at7$inf$CCC[6:7], c(NA_real_, NA_real_))
  testthat::expect_identical(at7$inf_long$missing_reason[at7$inf_long$instrument_id == "CCC" & at7$inf_long$ts_utc %in%
      axis[6:7]], c("not_expected", "not_expected"))
  testthat::expect_identical(serialize(at6$inf, NULL), six_bytes)
  reread6 <- at7$ctx
  reread6$.history <- ledgr:::ledgr_history_view(reread6$.history$service, 6L)
  for (field in c("universe", "member", "buyable", "held")) {
      reread6[[field]] <- at6$ctx[[field]]
  }
  testthat::expect_identical(ledgr_history_frame(reread6, bar = "close", lookback = Inf, instruments = "decision_axis",
      min_observations = 0L), at6$inf)
  mutated <- at5$inf
  mutated$AAA[] <- -1
  testthat::expect_identical(ledgr_history_frame(at5$ctx, bar = "close", lookback = Inf, instruments = "decision_axis",
      min_observations = 0L), at5$inf)
})

# ledgr-test-profile: review
testthat::test_that("recorded readiness and estimation exclusion create no execution intent", {
  ledgr_test_claim("LCL-0293", block = "LTB-0299", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "marks_from_close", "targets_wrong_refusal"))
  returns <- ledgr_feature_map(fast = ledgr_ind_returns(1L))
  captured <- ws42_capture_run(fixture_args = list(features = returns), reader = function(ctx) {
      list(close = ledgr_history_frame(ctx, bar = "close", lookback = 3L), close4 = ledgr_history_frame(ctx, bar = "close",
          lookback = 3L, min_instruments = 4L), fast = ledgr_history_frame(ctx, feature = "fast", lookback = 2L),
          fast3 = ledgr_history_frame(ctx, feature = "fast", lookback = 2L, min_instruments = 3L), warmup = ledgr_history_frame(ctx,
              feature = "fast", lookback = 1L, min_observations = 0L, min_instruments = 3L))
  })
  on.exit({
      close(captured$bt)
      ledgr_snapshot_close(captured$fixture$snapshot)
  }, add = TRUE)
  axis <- captured$fixture$axis
  at5 <- captured$seen[[ws42_iso(axis[[5L]])]]
  at1 <- captured$seen[[ws42_iso(axis[[1L]])]]
  testthat::expect_true(ledgr_passed_warmup(at5$close))
  testthat::expect_false(ledgr_passed_warmup(at5$close4))
  testthat::expect_identical(names(at5$fast), c("ts_utc", "AAA", "CCC"))
  selection <- attr(at5$fast, "ledgr_history")$selection
  testthat::expect_identical(selection$exclusion_reason[selection$instrument_id == "BBB"], "insufficient_observations")
  testthat::expect_true(ledgr_passed_warmup(at5$fast))
  testthat::expect_false(ledgr_passed_warmup(at5$fast3))
  testthat::expect_true(all(is.na(unlist(at1$warmup[-1L]))))
  testthat::expect_true(ledgr_passed_warmup(at1$warmup))
  testthat::expect_error(ledgr:::ledgr_history_requirements(2L, 3L, 1L, 2L), class = "ledgr_invalid_history_request")
  testthat::expect_error(ledgr_passed_warmup(data.frame()), class = "ledgr_invalid_warmup_input")
  testthat::expect_error(ledgr_history_info(ledgr_history_matrix(at5$close)[, 1L, drop = FALSE]), class = "ledgr_invalid_history_result")
  decided <- new.env()
  reads_history <- function(ctx, params) {
      h <- ledgr_history_frame(ctx, feature = "fast", lookback = 2L)
      target <- ctx$hold()
      if (identical(substr(ctx$ts_utc, 1, 10), "2021-01-06"))
          target[["AAA"]] <- 1
      decided[[ctx$ts_utc]] <- list(ids = names(h)[-1L], bbb = target[["BBB"]])
      target
  }
  ignores_history <- function(ctx, params) {
      target <- ctx$hold()
      if (identical(substr(ctx$ts_utc, 1, 10), "2021-01-06"))
          target[["AAA"]] <- 1
      target
  }
  opening <- ledgr_opening(cash = 1000, positions = c(BBB = 5), cost_basis = c(BBB = 21))
  with_history <- ws42_history_fixture(strategy = reads_history, opening = opening, features = returns)
  on.exit(ledgr_snapshot_close(with_history$snapshot), add = TRUE)
  bt_history <- ledgr_run(with_history$exp, run_id = "reads_history")
  on.exit(close(bt_history), add = TRUE)
  without <- ledgr_experiment(with_history$snapshot, ignores_history, universe = ledgr_universe_members("u"), features = returns,
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = opening)
  bt_plain <- ledgr_run(without, run_id = "ignores_history")
  on.exit(close(bt_plain), add = TRUE)
  for (day in 3:5) {
      testthat::expect_identical(decided[[ws42_iso(axis[[day]])]]$ids, c("AAA", "CCC"))
      testthat::expect_identical(decided[[ws42_iso(axis[[day]])]]$bbb, 5)
  }
  fills <- ledgr_results(bt_history, "fills")
  testthat::expect_identical(fills$instrument_id, "AAA")
  testthat::expect_identical(fills$qty, 1)
  testthat::expect_identical(fills$price, 14)
  strip <- function(x, drop) as.data.frame(x)[, setdiff(names(x), drop), drop = FALSE]
  for (what in c("fills", "equity", "ledger", "diagnostics")) {
      testthat::expect_identical(strip(ledgr_results(bt_history, what), c("run_id", "event_id")), strip(ledgr_results(bt_plain,
          what), c("run_id", "event_id")), info = what)
  }
  con <- ledgr:::get_connection(with_history$snapshot)
  counts <- function(run_id) {
      vapply(c("ledger_events", "equity_curve", "run_diagnostics", "run_diagnostic_implicit", "run_diagnostic_coverage",
          "run_diagnostic_summary"), function(table) {
          DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s WHERE run_id = ?", table), params = list(run_id))$n
      }, numeric(1))
  }
  testthat::expect_identical(counts("reads_history"), counts("ignores_history"))
  snapshot_tables <- c("snapshot_bars", "snapshot_instruments", "snapshot_sessions", "snapshot_membership", "snapshot_membership_sets",
      "snapshot_lifetime", "snapshot_fact_families", "snapshot_observation_quarantine")
  snapshot_rows <- function() {
      vapply(snapshot_tables, function(table) {
          DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n
      }, numeric(1))
  }
  rows_before <- snapshot_rows()
  close(ledgr_run(with_history$exp, run_id = "reads_history_again"))
  testthat::expect_identical(snapshot_rows(), rows_before)
})

# ledgr-test-profile: review
testthat::test_that("a late-known lifetime fact changes later reads only, against a hand oracle", {
  ledgr_test_claim("LCL-0399", block = "LTB-0409", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "reused_lookup", "targets_wrong_refusal"))
  read <- function(ctx) {
      list(close = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "DDD", min_observations = 0L,
          layout = "long"), sma = ledgr_history_frame(ctx, feature = "sma", lookback = Inf, instruments = "DDD",
          min_observations = 0L, layout = "long"), bytes = serialize(list(ledgr_history_frame(ctx, bar = "close",
          lookback = Inf, instruments = "DDD", min_observations = 0L, layout = "long"), ledgr_history_frame(ctx,
          feature = "sma", lookback = Inf, instruments = "DDD", min_observations = 0L, layout = "long")), NULL),
          scalar = ctx[["sma"]][["DDD"]], vec = ctx[["sma"]])
  }
  capture <- function(policy) {
      seen <- new.env()
      spy <- function(ctx, params) {
          seen[[ctx$ts_utc]] <- NULL
          ctx$hold()
      }
      body(spy)[[2L]][[3L]] <- body(read)
      fixture <- ws44_late_fixture(strategy = spy, policy = policy)
      bt <- ledgr_run(fixture$exp, run_id = "late")
      close(bt)
      ledgr_snapshot_close(fixture$snapshot)
      list(at = function(session) seen[[ws44_iso(fixture$axis[[session]])]], axis = fixture$axis)
  }
  na <- NA_real_
  default <- capture(ledgr_history_policy())
  axis <- default$axis
  at6 <- default$at(6L)
  close6 <- ws44_cells(at6$close, "DDD")
  testthat::expect_identical(close6$value, c(41, 43, 43, 50, 55, 61))
  testthat::expect_identical(close6$expected, rep(TRUE, 6L))
  testthat::expect_identical(close6$observed, c(TRUE, TRUE, FALSE, TRUE, TRUE, TRUE))
  testthat::expect_identical(close6$input_carried, c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(close6$carry_age_sessions, c(0L, 0L, 1L, 0L, 0L, 0L))
  testthat::expect_identical(close6$source_ts_utc[[3L]], as.numeric(axis[[2L]]))
  testthat::expect_identical(close6$barrier_reason, rep("", 6L))
  sma6 <- ws44_cells(at6$sma, "DDD")
  testthat::expect_identical(sma6$value, c(na, 42, 43, 46.5, 52.5, 58))
  testthat::expect_identical(sma6$calculation_valid, c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE))
  testthat::expect_identical(sma6$input_carried, c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(sma6$missing_reason[[1L]], "not_ready")
  testthat::expect_identical(at6$scalar, 58)
  testthat::expect_identical(at6$vec, c(AAA = 15.5, DDD = 58))
  for (session in 7:8) {
      after <- default$at(session)
      close <- ws44_cells(after$close, "DDD")
      shown <- c(41, 43, 43, 50, 55, 61, 68, 76)[seq_len(session)]
      testthat::expect_identical(close$value, shown, info = paste("cutoff", session))
      expected_mask <- c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, TRUE, TRUE)[seq_len(session)]
      testthat::expect_identical(close$expected, expected_mask, info = paste("cutoff", session))
      testthat::expect_identical(close$calculation_valid, expected_mask, info = paste("cutoff", session))
      testthat::expect_identical(close$missing_reason[5:6], rep("inactive_interval_print", 2L))
      testthat::expect_identical(close$barrier_reason[5:6], rep("lifetime_inactive", 2L))
      testthat::expect_identical(close$input_carried[[3L]], TRUE)
      sma <- ws44_cells(after$sma, "DDD")
      testthat::expect_identical(sma$value[1:6], c(na, 42, 43, 46.5, 52.5, 58), info = paste("cutoff", session))
      testthat::expect_identical(sma[1:6, ], ws44_cells(at6$sma, "DDD"), info = paste("cutoff", session))
      testthat::expect_identical(sma$expected, rep(TRUE, session), info = paste("cutoff", session))
      testthat::expect_identical(sma$calculation_valid[5:6], c(TRUE, TRUE), info = paste("cutoff", session))
      testthat::expect_identical(sma$missing_reason[5:6], c("", ""), info = paste("cutoff", session))
      testthat::expect_identical(sma$barrier_reason[5:6], c("", ""), info = paste("cutoff", session))
      testthat::expect_identical(sma$value[7L], 59, info = paste("cutoff", session))
      testthat::expect_true(sma$calculation_valid[[7L]])
  }
  testthat::expect_identical(default$at(7L)$scalar, 59)
  testthat::expect_identical(default$at(8L)$scalar, 72)
  testthat::expect_identical(default$at(8L)$vec, c(AAA = 17.5, DDD = 72))
  testthat::expect_identical(ws44_cells(default$at(8L)$sma, "DDD")$value[[8L]], 72)
  testthat::expect_identical(serialize(list(at6$close, at6$sma), NULL), at6$bytes)
  testthat::expect_identical(ws44_cells(at6$close, "DDD")$expected, rep(TRUE, 6L))
  strict <- capture(ledgr_history_policy(price_carry = NULL))
  strict6 <- strict$at(6L)
  close6 <- ws44_cells(strict6$close, "DDD")
  testthat::expect_identical(close6$value, c(41, 43, na, 50, 55, 61))
  testthat::expect_identical(close6$input_carried, rep(FALSE, 6L))
  testthat::expect_identical(close6$missing_reason[[3L]], "raw_missing")
  sma6 <- ws44_cells(strict6$sma, "DDD")
  testthat::expect_identical(sma6$value, c(na, 42, na, na, 52.5, 58))
  testthat::expect_identical(sma6$missing_reason[3:4], c("required_input_missing", "not_ready"))
  testthat::expect_identical(sma6$input_carried, rep(FALSE, 6L))
  strict7 <- ws44_cells(strict$at(7L)$sma, "DDD")
  testthat::expect_identical(strict7$value, c(na, 42, na, na, 52.5, 58, 59))
  testthat::expect_identical(strict7$expected, rep(TRUE, 7L))
  testthat::expect_identical(strict7[1:6, ], ws44_cells(strict6$sma, "DDD"))
  testthat::expect_identical(strict$at(7L)$scalar, 59)
  testthat::expect_identical(ws44_cells(strict$at(7L)$close, "DDD")$value[[3L]], na)
  output <- capture(ledgr_history_policy(price_carry = NULL, output_carry = 2L))
  sma6 <- ws44_cells(output$at(6L)$sma, "DDD")
  testthat::expect_identical(sma6$value, c(na, 42, 42, na, 52.5, 58))
  testthat::expect_identical(sma6$output_carried, c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE))
  testthat::expect_identical(sma6$input_carried, rep(FALSE, 6L))
  testthat::expect_identical(sma6$carry_age_sessions[[3L]], 1L)
  testthat::expect_identical(sma6$source_ts_utc[[3L]], as.numeric(axis[[2L]]))
  testthat::expect_identical(sma6$missing_reason[3:4], c("output_carried", "not_ready"))
  testthat::expect_identical(ws44_cells(output$at(6L)$close, "DDD")$value[[3L]], na)
  output7 <- ws44_cells(output$at(7L)$sma, "DDD")
  testthat::expect_identical(output7$value, c(na, 42, 42, na, 52.5, 58, 59))
  testthat::expect_identical(output7[1:6, ], ws44_cells(output$at(6L)$sma, "DDD"))
  testthat::expect_identical(output7$output_carried[[3L]], TRUE)
})

# ledgr-test-profile: review
testthat::test_that("every entry point and read surface agrees with the hand oracle at one cutoff", {
  ledgr_test_claim("LCL-0400", block = "LTB-0410", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "post_cash_not_installed", "post_omitted", "reused_lookup", "targets_wrong_refusal", "wrong_origin"))
  seen <- new.env()
  reader <- function(ctx) {
      sma <- ledgr_history_frame(ctx, feature = "sma", lookback = 1L, instruments = c("AAA", "DDD"))
      list(close = ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "DDD", min_observations = 0L)$DDD,
          sma = c(AAA = sma$AAA, DDD = sma$DDD), matrix = ledgr_history_matrix(sma), direct_matrix = ledgr_history_matrix(ctx,
              feature = "sma", lookback = 1L, instruments = c("AAA", "DDD")), scalar = c(ctx[["sma"]][["AAA"]], ctx[["sma"]][["DDD"]]),
          vec = ctx[["sma"]], bar = ctx$close[["DDD"]])
  }
  spy <- function(ctx, params) {
      seen[[paste(params$tag, ctx$ts_utc)]] <- NULL
      ctx$hold()
  }
  body(spy)[[2L]][[3L]] <- body(reader)
  fixture <- ws44_late_fixture(strategy = spy)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  exp <- fixture$exp
  axis <- fixture$axis
  days <- fixture$days
  close(ledgr_run(exp, params = list(tag = "run"), run_id = "agree-run"))
  ledgr_sweep(exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep"))))
  pre_grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "precompute")))
  ledgr_sweep(exp, pre_grid, precomputed_features = ledgr_precompute_features(exp, pre_grid))
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(days[[1L]], days[[2L]], days[[3L]], days[[5L]], fold_seq = 1L),
      ledgr_fold(days[[1L]], days[[5L]], days[[6L]], days[[8L]], fold_seq = 2L)), constructor = list(type_id = "explicit"))
  wf <- ledgr_walk_forward(exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "wf"))), folds, selection_rule = ledgr_rule_argmax("annualized_return"),
      seed = 1L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  oracle <- list(`6` = list(close = c(41, 43, 43, 50, 55, 61), sma = c(AAA = 15.5, DDD = 58), bar = 61), `7` = list(close = c(41,
      43, 43, 50, 55, 61, 68), sma = c(AAA = 16.5, DDD = 59), bar = 68), `8` = list(close = c(41, 43, 43, 50, 55,
      61, 68, 76), sma = c(AAA = 17.5, DDD = 72), bar = 76))
  check <- function(got, session, surface) {
      want <- oracle[[as.character(session)]]
      info <- paste(surface, session)
      testthat::expect_identical(got$close, want$close, info = info)
      testthat::expect_identical(got$sma, want$sma, info = info)
      testthat::expect_identical(as.matrix(got$matrix), matrix(unname(want$sma), nrow = 1L, dimnames = list(ws44_iso(axis[[session]]),
          c("AAA", "DDD"))), info = info)
      testthat::expect_identical(as.matrix(got$direct_matrix), as.matrix(got$matrix), info = info)
      testthat::expect_identical(ledgr_history_info(got$direct_matrix), ledgr_history_info(got$matrix), info = info)
      testthat::expect_identical(got$scalar, unname(want$sma), info = info)
      testthat::expect_identical(got$vec, want$sma, info = info)
      testthat::expect_identical(got$bar, want$bar, info = info)
  }
  for (session in 6:8) {
      for (tag in c("run", "sweep", "precompute", "wf")) {
          check(seen[[paste(tag, ws44_iso(axis[[session]]))]], session, tag)
      }
      check(reader(ledgr_pulse_snapshot(exp, ts_utc = axis[[session]])), session, "inspection")
  }
  local({
    seen <- new.env()
    opening <- ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 10))
    fixture <- ws42_history_fixture(strategy = ws42_spy(seen, ws42_integration_reader), opening = opening, dividend = c(6L,
        6L))
    on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
    exp <- fixture$exp
    axis <- fixture$axis
    at <- function(tag, session) seen[[paste(tag, ws42_iso(axis[[session]]))]]
    close(ledgr_run(exp, params = list(tag = "run"), run_id = "run"))
    ledgr_sweep(exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep"))))
    pre_grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "precompute")))
    ledgr_sweep(exp, pre_grid, precomputed_features = ledgr_precompute_features(exp, pre_grid))
    window <- ledgr:::ledgr_experiment_window(exp, axis[[1L]], axis[[8L]])
    close(ledgr:::ledgr_run_window(exp, params = list(tag = "run_window"), window = window, run_id = "run_window"))
    ledgr:::ledgr_sweep_window(exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "sweep_window"))), window)
    run6 <- at("run", 6L)
    testthat::expect_identical(run6$close$AAA, c(11, 12, 13, 14, 15, 16))
    testthat::expect_identical(run6$close$BBB, c(21, 22, 22, 22, 25, 26))
    testthat::expect_identical(run6$close$CCC, c(31, 32, 33, 34, 35, 35))
    testthat::expect_identical(run6$close_long$input_carried[run6$close_long$instrument_id == "CCC"], c(FALSE, FALSE,
        FALSE, FALSE, FALSE, TRUE))
    testthat::expect_identical(as.numeric(run6$close$ts_utc), as.numeric(axis[1:6]))
    testthat::expect_identical(names(run6$fast), c("ts_utc", "AAA", "BBB", "CCC"))
    testthat::expect_identical(run6$fast$AAA, c(14.5, 15.5))
    testthat::expect_identical(run6$fast$BBB, c(23.5, 25.5))
    testthat::expect_identical(run6$fast$CCC, c(34.5, 35))
    selection <- attr(run6$fast, "ledgr_history")$selection
    testthat::expect_identical(selection$exclusion_reason[match(c("BBB", "CCC"), selection$instrument_id)], c("", ""))
    testthat::expect_identical(run6$bbb_fast$BBB, c(23.5, 25.5))
    testthat::expect_true(attr(run6$bbb_fast, "ledgr_history")$used_before_window)
    testthat::expect_identical(run6$cash, 1001)
    testthat::expect_identical(run6$equity, 1033)
    run7 <- at("run", 7L)
    testthat::expect_identical(run7$close$CCC[6:7], c(NA_real_, NA_real_))
    testthat::expect_identical(run7$planes$admissible, c(TRUE, TRUE, FALSE))
    for (tag in c("sweep", "precompute", "run_window", "sweep_window")) {
        for (session in seq_along(axis)) {
            testthat::expect_identical(at(tag, session), at("run", session), info = paste(tag, session))
        }
    }
    inspected <- ledgr_pulse_snapshot(exp, ts_utc = axis[[6L]], params = list(tag = "inspect"))
    testthat::expect_s3_class(inspected, "ledgr_pulse_context")
    testthat::expect_identical(inspected$ts_utc, ws42_iso(axis[[6L]]))
    dated <- ledgr_experiment(fixture$snapshot, ws42_spy(seen, ws42_integration_reader), universe = ledgr_universe_members("u"),
        features = ledgr_feature_map(fast = ledgr_ind_sma(2)), valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
        opening = ledgr_opening(cash = 1000, date = fixture$days[[6L]], positions = c(AAA = 2), cost_basis = c(AAA = 10)))
    close(ledgr_run(dated, params = list(tag = "dated"), run_id = "dated"))
    first <- at("dated", 6L)
    testthat::expect_identical(ws42_integration_reader(inspected), first)
    testthat::expect_identical(ws42_integration_reader(ledgr_pulse_snapshot(dated, ts_utc = as.Date(fixture$days[[6L]]))),
        first)
    testthat::expect_identical(first$cash, 1001)
    testthat::expect_identical(first$close, run6$close)
    strict <- ledgr_experiment(fixture$snapshot, function(ctx, params) ctx$hold(), universe = ledgr_universe_members("u"),
        features = ledgr_feature_map(fast = ledgr_ind_sma(2)), valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
        opening = opening, history_policy = ledgr_history_policy(price_carry = NULL))
    strict_close <- ledgr_history_frame(ledgr_pulse_snapshot(strict, ts_utc = axis[[6L]]), bar = "close", lookback = Inf,
        instruments = "decision_axis", min_observations = 0L)
    testthat::expect_identical(strict_close$BBB, c(21, 22, NA, NA, 25, 26))
    testthat::expect_identical(strict_close$CCC[[6L]], NA_real_)
    testthat::expect_identical(attr(strict_close, "ledgr_history")$policy_identity$price_carry, NULL)
    testthat::expect_false(any(c("history_policy", "policy", "data_start", "start", "experiment") %in% names(formals(ledgr_pulse_snapshot))))
    testthat::expect_error(ledgr_pulse_snapshot(exp, ts_utc = axis[[6L]], universe = "AAA"), class = "ledgr_invalid_args")
    testthat::expect_error(ledgr_pulse_snapshot(exp, ts_utc = axis[[6L]], cash = 5), class = "ledgr_invalid_args")
    testthat::expect_error(ledgr_pulse_snapshot(exp, ts_utc = axis[[6L]] + 1), class = "ledgr_history_outside_axis")
  })
})

# ledgr-test-profile: review
testthat::test_that("vintage feature evidence follows each pulse's knowledge at a pulse-instant fact, a relisting and the bounded reach", {
  ledgr_test_claim("LCL-0403", block = "LTB-0413", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "reused_lookup", "targets_wrong_refusal"))
  days <- as.Date("2021-01-04") + c(0:4, 7:11, 14:15)
  session_open <- function(d) as.POSIXct(paste(d, "14:30:00"), tz = "UTC")
  session_close <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  lifetime <- data.frame(instrument_id = "DDD", effective_from = c(session_open(days[[3L]]), session_open(days[[7L]]),
      session_open(days[[10L]])), effective_to = c(session_open(days[[5L]]), session_open(days[[10L]]), as.POSIXct(NA,
      tz = "UTC")), knowledge_time = c(session_open(days[[5L]]), session_close(days[[8L]]), session_open(days[[11L]])),
      assertion = c("known_inactive", "known_inactive", "known_active"), terminal_event = c(NA, "delisting", NA),
      stringsAsFactors = FALSE)
  seen <- new.env()
  spy <- function(ctx, params) {
      seen[[ctx$ts_utc]] <- list(sma = ledgr_history_frame(ctx, feature = "sma", lookback = Inf, instruments = "DDD",
          min_observations = 0L, layout = "long"), close = ledgr_history_frame(ctx, bar = "close", lookback = Inf,
          instruments = "DDD", min_observations = 0L, layout = "long"))
      ctx$hold()
  }
  fixture <- ws44_lifetime_fixture(days, c(40, NA, 44, 46, 50, 54, 60, 66, 70, 80, 90, 100), lifetime, spy)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  close(ledgr_run(fixture$exp, run_id = "vintage-terminal"))
  at <- function(session) seen[[ws44_iso(fixture$axis[[session]])]]
  na <- NA_real_
  sma <- ws44_cells(at(12L)$sma, "DDD")
  testthat::expect_identical(sma$value, c(na, 40, 42, 45, 45, 52, 57, na, na, na, 85, 95))
  testthat::expect_identical(sma$expected, c(rep(TRUE, 7L), FALSE, FALSE, TRUE, TRUE, TRUE))
  testthat::expect_identical(sma$missing_reason, c("not_ready", rep("", 6L), "not_expected", "not_expected", "not_ready",
      "", ""))
  testthat::expect_identical(sma$barrier_reason, c(rep("", 7L), rep("terminal", 5L)))
  testthat::expect_identical(sma$input_carried, c(FALSE, TRUE, rep(FALSE, 10L)))
  for (session in seq_len(12L)) {
      testthat::expect_identical(sma[session, ], ws44_cells(at(session)$sma, "DDD")[session, ], info = paste("own pulse",
          session))
  }
  close12 <- ws44_cells(at(12L)$close, "DDD")
  testthat::expect_identical(close12$value, c(40, 40, 44, 46, 50, 54, 60, 66, 70, 80, 90, 100))
  testthat::expect_identical(close12$expected, c(TRUE, TRUE, FALSE, FALSE, TRUE, TRUE, FALSE, FALSE, FALSE, TRUE,
      TRUE, TRUE))
  short <- data.frame(instrument_id = "DDD", effective_from = session_open(days[[5L]]), effective_to = session_open(days[[7L]]),
      knowledge_time = session_open(days[[7L]]), assertion = "known_inactive", terminal_event = NA_character_, stringsAsFactors = FALSE)
  reach <- ws44_lifetime_fixture(days[1:8], c(41, 43, 45, 50, NA, NA, 68, 76), short, function(ctx, params) ctx$hold(),
      policy = ledgr_history_policy(price_carry = NULL))
  on.exit(ledgr_snapshot_close(reach$snapshot), add = TRUE)
  window <- ledgr_history_frame(ledgr_pulse_snapshot(reach$exp, ts_utc = reach$axis[[7L]]), feature = "sma", lookback = 3L,
      instruments = "DDD", min_observations = 0L, layout = "long")
  cells <- ws44_cells(window, "DDD")
  testthat::expect_identical(cells$value, c(na, na, 59))
  testthat::expect_identical(cells$expected, c(TRUE, TRUE, TRUE))
  testthat::expect_identical(cells$missing_reason, c("required_input_missing", "required_input_missing", ""))
  testthat::expect_true(ledgr_history_info(window)$used_before_window)
})

# ledgr-test-profile: review
testthat::test_that("explicit precompute is reused only on its exact causal identity", {
  ledgr_test_claim("LCL-0295", block = "LTB-0301", rule = "contract-context-pulse-data", kind = "negative", faults = c("targets_wrong_refusal"))
  calls <- new.env()
  calls$n <- 0L
  counting <- function(ctx, params) {
      calls$n <- calls$n + 1L
      ctx$hold()
  }
  fixture <- ws42_history_fixture(strategy = counting)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  exp <- fixture$exp
  axis <- fixture$axis
  grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "a")), candidate_2 = list(strategy = list(tag = "b")))
  full <- ledgr_precompute_features(exp, grid)
  early <- ledgr_precompute_features(exp, grid, end = axis[[6L]])
  again <- ledgr_precompute_features(exp, grid)
  testthat::expect_identical(again$projection, full$projection)
  testthat::expect_identical(again$payload, full$payload)
  testthat::expect_identical(full$history_axis$cutoff_utc, ws42_iso(axis[[8L]]))
  testthat::expect_identical(early$history_axis$cutoff_utc, ws42_iso(axis[[6L]]))
  testthat::expect_identical(unname(early$projection$feature_values$sma_2), unname(full$projection$feature_values$sma_2[,
      1:6]))
  testthat::expect_identical(unname(full$projection$feature_values$sma_2["AAA", ]), c(NA, 11.5, 12.5, 13.5, 14.5,
      15.5, 16.5, 17.5))
  reused <- ledgr_sweep(exp, grid, precomputed_features = full)
  fresh <- ledgr_sweep(exp, grid)
  testthat::expect_identical(ws42_sweep_core(reused), ws42_sweep_core(fresh))
  refuses <- function(expr, class) {
      before <- calls$n
      condition <- testthat::expect_error(expr, class = class)
      if (identical(class, "ledgr_precomputed_range_mismatch"))
          ledgr_test_expect_refusal("preparation-identities", "precompute_range", stop(condition))
      testthat::expect_identical(calls$n, before)
  }
  refuses(ledgr_sweep(exp, grid, precomputed_features = early), "ledgr_precomputed_range_mismatch")
  forged <- full
  forged$history_axis$axis_hash <- "different"
  refuses(ledgr_sweep(exp, grid, precomputed_features = forged), "ledgr_precomputed_history_mismatch")
  carry2 <- ledgr_experiment(fixture$snapshot, counting, universe = ledgr_universe_members("u"), features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
      history_policy = ledgr_history_policy(price_carry = 2L))
  refuses(ledgr_sweep(carry2, grid, precomputed_features = full), "ledgr_precomputed_history_mismatch")
  sma3 <- ledgr_experiment(fixture$snapshot, counting, universe = ledgr_universe_members("u"), features = ledgr_feature_map(fast = ledgr_ind_sma(3)),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  refuses(ledgr_sweep(sma3, grid, precomputed_features = full), "ledgr_precomputed_feature_mismatch")
  window <- ledgr:::ledgr_experiment_window(exp, axis[[1L]], axis[[6L]])
  refuses(ledgr:::ledgr_sweep_window(exp, grid, window, precomputed_features = full), "ledgr_precomputed_range_mismatch")
  testthat::expect_identical(ws42_sweep_core(ledgr:::ledgr_sweep_window(exp, grid, window, precomputed_features = early)),
      ws42_sweep_core(ledgr:::ledgr_sweep_window(exp, grid, window)))
  shifted <- ws42_history_fixture(strategy = counting, ccc_known = 8L)
  on.exit(ledgr_snapshot_close(shifted$snapshot), add = TRUE)
  refuses(ledgr_sweep(shifted$exp, grid, precomputed_features = full), "ledgr_precomputed_snapshot_mismatch")
  dense_snapshot <- ws42_dense_snapshot()
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  dense <- ledgr_experiment(dense_snapshot, counting, cost_model = ledgr_cost_zero(), features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
      opening = ledgr_opening(cash = 1000))
  refuses(ledgr_sweep(dense, grid, precomputed_features = full), "ledgr_precomputed_snapshot_mismatch")
  refuses(ledgr_sweep(exp, grid, precomputed_features = ledgr_precompute_features(dense, grid)), "ledgr_precomputed_snapshot_mismatch")
  seen <- new.env()
  mutating <- function(ctx, params) {
      first <- ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L)
      m <- ledgr_history_matrix(first)
      seen[[paste(params$tag, ctx$ts_utc)]] <- first
      first$AAA[] <- -1
      m[] <- -1
      again <- ledgr_history_frame(ctx, bar = "close", lookback = Inf, instruments = "decision_axis", min_observations = 0L)
      if (!identical(again, seen[[paste(params$tag, ctx$ts_utc)]]))
          stop("history read changed")
      ctx$hold()
  }
  mutation_exp <- ledgr_experiment(fixture$snapshot, mutating, universe = ledgr_universe_members("u"), features = ledgr_feature_map(fast = ledgr_ind_sma(2)),
      valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  result <- ledgr_sweep(mutation_exp, grid, precomputed_features = full, stop_on_error = TRUE)
  testthat::expect_identical(as.data.frame(result)$status, c("DONE", "DONE"))
  for (session in seq_along(axis)) {
      testthat::expect_identical(seen[[paste("a", ws42_iso(axis[[session]]))]], seen[[paste("b", ws42_iso(axis[[session]]))]])
  }
  testthat::expect_identical(seen[[paste("b", ws42_iso(axis[[8L]]))]]$AAA, 11:18 + 0)
  local({
    bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:3)
    snapshot <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted")
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    strategy <- function(ctx, params) ctx$flat()
    features <- list(ledgr_ind_sma(2L))
    default <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = features, cost_model = ledgr_cost_zero())
    strict <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = features, cost_model = ledgr_cost_zero(),
        history_policy = ledgr_history_policy(price_carry = NULL))
    output <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = features, cost_model = ledgr_cost_zero(),
        history_policy = ledgr_history_policy(output_carry = 2L))
    grid <- ledgr_grid_named(candidate_1 = list(strategy = list()))
    precomputed <- ledgr_precompute_features(default, grid)
    candidate_calls <- 0L
    testthat::local_mocked_bindings(ledgr_sweep_eval_candidate_task = function(...) {
        candidate_calls <<- candidate_calls + 1L
        rlang::abort("A candidate ran before causal-history identity validation.", class = "ledgr_test_candidate_ran")
    }, .package = "ledgr")
    testthat::expect_error(ledgr_sweep(strict, grid, precomputed_features = precomputed), class = "ledgr_precomputed_history_mismatch")
    testthat::expect_identical(candidate_calls, 0L)
    testthat::expect_error(ledgr_sweep(output, grid, precomputed_features = precomputed), class = "ledgr_precomputed_history_mismatch")
    testthat::expect_identical(candidate_calls, 0L)
    for (field in c("axis_rule_version", "cutoff_rule_version")) {
        altered <- precomputed
        altered$history_identity[[field]] <- altered$history_identity[[field]] + 1L
        testthat::expect_error(ledgr_sweep(default, grid, precomputed_features = altered), class = "ledgr_precomputed_history_mismatch",
            info = field)
    }
    missing <- precomputed
    missing$history_identity <- NULL
    testthat::expect_error(ledgr_sweep(default, grid, precomputed_features = missing), class = "ledgr_precomputed_history_mismatch")
    testthat::expect_identical(candidate_calls, 0L)
  })
})

# ledgr-test-profile: review
testthat::test_that("pulse inspection is external, P1/P2-only and gated to availability", {
  ledgr_test_claim("LCL-0296", block = "LTB-0302", rule = "contract-context-inspection", kind = "reference", faults = c("post_cash_not_installed", "post_omitted", "reused_lookup"))
  fixture <- ws42_history_fixture(opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      dividend = c(6L, 6L))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  con <- ledgr:::get_connection(fixture$snapshot)
  run_tables <- c("runs", "ledger_events", "equity_curve", "run_diagnostics", "run_diagnostic_implicit", "run_diagnostic_coverage",
      "run_diagnostic_summary", "run_completion")
  rows <- function() {
      vapply(run_tables, function(table) {
          DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n
      }, numeric(1))
  }
  before <- rows()
  stage_fault <- function(stage) {
      function(ev) {
          rlang::abort(paste(stage, "ran during inspection"), class = "ledgr_test_inspection_fault")
      }
  }
  rec <- ledgr_test_fold_probe(wrap = list(p1_value = list(), p2_decide = list(), p3_plan = list(enter = stage_fault("P3")),
      p4_apply = list(enter = stage_fault("P4")), p5_commit = list(enter = stage_fault("P5"))))
  ctx <- ledgr_pulse_snapshot(fixture$exp, ts_utc = fixture$axis[[6L]])
  ledgr_test_probe_check(rec, fired = c("p1_value", "p2_decide"), silent = c("p3_plan", "p4_apply", "p5_commit"))
  invocations <- ledgr_test_probe_invocations(rec)
  decide <- invocations[invocations$scope == "p2_decide", , drop = FALSE]
  testthat::expect_true(is.na(decide$outcome[[nrow(decide)]]))
  testthat::expect_identical(ctx$cash, 1001)
  testthat::expect_identical(rows(), before)
  testthat::expect_false(any(c("exp", "experiment", "history_policy", "snapshot") %in% names(ctx)))
  testthat::expect_s3_class(ctx$.history, "ledgr_history_view")
  dense_snapshot <- ws42_dense_snapshot()
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  dense <- ledgr_experiment(dense_snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  dense_pulse <- ledgr_pulse_snapshot(dense, ts_utc = as.POSIXct("2021-01-06 21:00:00", tz = "UTC"))
  on.exit(close(dense_pulse), add = TRUE)
  testthat::expect_identical(dense_pulse$close[["BBB"]], 23)
  testthat::expect_s3_class(ledgr_history_frame(dense_pulse, bar = "close", lookback = 2L), "ledgr_history")
  pulse <- ledgr_pulse_snapshot(dense_snapshot, universe = c("AAA", "BBB"), ts_utc = "2021-01-06T21:00:00Z")
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(pulse$close[["BBB"]], 23)
  testthat::expect_null(unclass(pulse)[[".history"]])
  testthat::expect_error(ledgr_history_frame(pulse, bar = "close", lookback = Inf), class = "ledgr_history_unavailable")
  testthat::expect_error(ledgr_pulse_snapshot("not a snapshot"), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_pulse_snapshot(dense_snapshot, universe = "AAA", ts_utc = "2021-01-06T21:00:00Z",
      params = list()), class = "ledgr_invalid_args")
})

# ledgr-test-profile: review
testthat::test_that("history treatment is causal, bounded and disclosed", {
  ledgr_test_claim("LCL-0289", block = "LTB-0292", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "drop_hold", "fault_before_append", "post_omitted", "targets_wrong_refusal"))
  axis <- as.POSIXct("2020-01-01", tz = "UTC") + 0:6 * 86400
  value <- c(NA, 10, NA, NA, 999, 20, NA)
  expected <- c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE)
  treated <- ledgr:::ledgr_history_input_carry(value, expected, axis, max_sessions = 2L)
  testthat::expect_equal(treated$value, c(NA, 10, 10, 10, NA, 20, 20))
  testthat::expect_identical(treated$input_carried, c(FALSE, FALSE, TRUE, TRUE, FALSE, FALSE, TRUE))
  testthat::expect_identical(treated$carry_age_sessions, c(NA_integer_, 0L, 1L, 2L, NA_integer_, 0L, 1L))
  testthat::expect_true(treated$observed[[5L]])
  testthat::expect_false(treated$calculation_valid[[5L]])
  testthat::expect_identical(treated$missing_reason[[5L]], "inactive_interval_print")
  testthat::expect_identical(treated$barrier_reason[[5L]], "lifetime_inactive")
  short <- ledgr:::ledgr_history_input_carry(value, expected, axis, max_sessions = 1L)
  testthat::expect_true(is.na(short$value[[4L]]))
  testthat::expect_identical(short$missing_reason[[4L]], "carry_expired")
  boundary <- ledgr:::ledgr_history_input_carry_matrix(matrix(c(1, rep(NA_real_, 6L)), nrow = 1L), matrix(TRUE, nrow = 1L,
      ncol = 7L), axis, max_sessions = 5L)
  testthat::expect_equal(boundary$value[1L, ], c(rep(1, 6L), NA))
  testthat::expect_identical(boundary$missing_reason[1L, 7L], "carry_expired")
  strict <- ledgr:::ledgr_history_input_carry(value, expected, axis, max_sessions = NULL)
  volume <- ledgr:::ledgr_history_input_carry(value, expected, axis, max_sessions = 5L, carry_allowed = FALSE)
  testthat::expect_false(any(strict$input_carried))
  testthat::expect_false(any(volume$input_carried))
  testthat::expect_true(is.na(strict$value[[3L]]))
  testthat::expect_true(is.na(volume$value[[3L]]))
  no_refresh <- ledgr:::ledgr_history_input_carry(c(1, NA, NA, NA), rep(TRUE, 4L), axis[1:4], max_sessions = 2L)
  testthat::expect_equal(no_refresh$value, c(1, 1, 1, NA))
  testthat::expect_identical(no_refresh$carry_age_sessions, c(0L, 1L, 2L, NA_integer_))
  testthat::expect_identical(as.numeric(no_refresh$source_ts_utc[2:3]), rep(as.numeric(axis[[1L]]), 2L))
  terminal <- ledgr:::ledgr_history_input_carry(c(1, NA, 2, NA), rep(TRUE, 4L), axis[1:4], max_sessions = 5L, terminal_barrier = c(FALSE,
      TRUE, TRUE, TRUE))
  testthat::expect_equal(terminal$value, c(1, NA, 2, NA))
  testthat::expect_false(any(terminal$input_carried))
  testthat::expect_identical(terminal$barrier_reason, c("", "terminal", "terminal", "terminal"))
  terminal_matrix <- ledgr:::ledgr_history_input_carry_matrix(matrix(c(1, NA, NA, 4), nrow = 1L), matrix(TRUE, nrow = 1L,
      ncol = 4L), axis[1:4], max_sessions = 5L, terminal_barrier = matrix(c(FALSE, TRUE, FALSE, FALSE), nrow = 1L))
  testthat::expect_equal(terminal_matrix$value[1L, ], c(1, NA, NA, 4))
  testthat::expect_identical(terminal_matrix$barrier_reason[1L, 2L], "terminal")
  matrix_treatment <- ledgr:::ledgr_history_input_carry_matrix(rbind(value, c(1, NA, NA, 4, NA, 6, NA)), rbind(expected,
      rep(TRUE, 7L)), axis, max_sessions = 2L, terminal_barrier = rbind(rep(FALSE, 7L), rep(FALSE, 7L)))
  testthat::expect_equal(matrix_treatment$value[1L, ], treated$value)
  for (field in c("value", "expected", "observed", "is_missing", "input_carried", "calculated", "output_carried",
      "source_ts_utc", "carry_age_sessions", "ready", "calculation_valid", "missing_reason", "barrier_reason")) {
      actual <- unname(matrix_treatment[[field]][1L, ])
      expected_value <- unname(treated[[field]])
      if (identical(field, "source_ts_utc")) {
          actual <- as.numeric(actual)
          expected_value <- as.numeric(expected_value)
      }
      testthat::expect_equal(actual, expected_value, info = field)
  }
  testthat::expect_equal(matrix_treatment$value[2L, ], c(1, 1, 1, 4, 4, 6, 6))
  admission <- ledgr:::ledgr_history_estimator_admission(treated)
  testthat::expect_false(admission$included)
  fully_treated <- ledgr:::ledgr_history_input_carry(c(1, NA, 2), rep(TRUE, 3L), axis[1:3], max_sessions = 1L)
  admitted <- ledgr:::ledgr_history_estimator_admission(fully_treated)
  testthat::expect_true(admitted$included)
  testthat::expect_identical(admitted$carried_input_count, 1L)
  testthat::expect_equal(admitted$carried_input_share, 1/3)
  fixture <- ws41_history_fixture()
  early <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[4L]])
  early_copy <- early
  late <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[6L]])
  no_carry <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[4L]],
      carry_allowed = FALSE)
  testthat::expect_true(early$input_carried[1L, 2L])
  testthat::expect_true(is.na(no_carry$value[1L, 2L]))
  testthat::expect_false(late$expected[1L, 4L])
  testthat::expect_false(late$calculation_valid[1L, 5L])
  testthat::expect_identical(early, early_copy)
  revived <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[7L]])
  testthat::expect_true(revived$expected[1L, 7L])
  testthat::expect_true(is.na(revived$value[1L, 7L]))
  testthat::expect_false(revived$input_carried[1L, 7L])
  testthat::expect_identical(revived$barrier_reason[1L, 7L], "terminal")
  terminal_before_knowledge <- ledgr:::ledgr_history_substrate_terminal_at(fixture$substrate, fixture$axis[[4L]],
      observation_idx = 1:4)
  terminal_after_knowledge <- ledgr:::ledgr_history_substrate_terminal_at(fixture$substrate, fixture$axis[[5L]],
      observation_idx = 1:4)
  testthat::expect_false(terminal_before_knowledge[1L, 4L])
  testthat::expect_true(terminal_after_knowledge[1L, 4L])
  terminal_after_relisting <- ledgr:::ledgr_history_substrate_terminal_at(fixture$substrate, fixture$axis[[7L]],
      observation_idx = 7L)
  testthat::expect_true(terminal_after_relisting[1L, 1L])
  testthat::expect_identical(unname(ledgr:::ledgr_history_substrate_query_facts(fixture$substrate, "lifetime_terminal",
      fixture$axis[[7L]], fixture$axis[[7L]], "AAA")$state), "")
  output <- ledgr:::ledgr_history_output_carry(value = c(NA, 1, NA, NA), eligible_gap = c(FALSE, FALSE, TRUE, FALSE),
      expected = rep(TRUE, 4L), axis = axis[1:4], max_sessions = 2L)
  testthat::expect_equal(output$value, c(NA, 1, 1, NA))
  testthat::expect_identical(output$output_carried, c(FALSE, FALSE, TRUE, FALSE))
  warmup <- ledgr:::ledgr_history_output_carry(value = c(7, NA), eligible_gap = c(FALSE, TRUE), expected = c(TRUE,
      TRUE), axis = axis[1:2], max_sessions = 1L, source_eligible = c(FALSE, FALSE))
  testthat::expect_true(is.na(warmup$value[[2L]]))
  testthat::expect_false(warmup$output_carried[[2L]])
  expired_output <- ledgr:::ledgr_history_output_carry(value = c(1, NA, NA), eligible_gap = c(FALSE, TRUE, TRUE),
      expected = rep(TRUE, 3L), axis = axis[1:3], max_sessions = 1L)
  testthat::expect_equal(expired_output$value, c(1, 1, NA))
  testthat::expect_identical(expired_output$missing_reason, c("", "output_carried", "output_carry_expired"))
  testthat::expect_true(is.na(expired_output$source_ts_utc[[3L]]))
  testthat::expect_true(is.na(expired_output$carry_age_sessions[[3L]]))
  ineligible_output <- ledgr:::ledgr_history_output_carry(value = c(1, NA, NA), eligible_gap = c(FALSE, TRUE, FALSE),
      expected = rep(TRUE, 3L), axis = axis[1:3], max_sessions = 2L)
  testthat::expect_true(is.na(ineligible_output$source_ts_utc[[3L]]))
  testthat::expect_true(is.na(ineligible_output$carry_age_sessions[[3L]]))
  late_known_early <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[4L]],
      observation_idx = 1:4, carry_allowed = FALSE)
  late_known_early_copy <- late_known_early
  late_known_after <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[5L]],
      observation_idx = 1:4, carry_allowed = FALSE)
  early_output <- ledgr:::ledgr_history_output_carry(value = c(1, NA, 2, NA), eligible_gap = c(FALSE, TRUE, FALSE,
      TRUE), expected = unname(late_known_early$expected[1L, ]), axis = fixture$axis[1:4], max_sessions = 2L)
  after_output <- ledgr:::ledgr_history_output_carry(value = c(1, NA, 2, NA), eligible_gap = c(FALSE, TRUE, FALSE,
      TRUE), expected = unname(late_known_after$expected[1L, ]), axis = fixture$axis[1:4], max_sessions = 2L)
  testthat::expect_identical(unname(late_known_early$expected[1L, ]), rep(TRUE, 4L))
  testthat::expect_identical(unname(late_known_after$expected[1L, ]), c(TRUE, TRUE, TRUE, FALSE))
  testthat::expect_equal(early_output$value, c(1, 1, 2, 2))
  testthat::expect_equal(after_output$value, c(1, 1, 2, NA))
  testthat::expect_identical(early_output$output_carried, c(FALSE, TRUE, FALSE, TRUE))
  testthat::expect_identical(after_output$output_carried, c(FALSE, TRUE, FALSE, FALSE))
  testthat::expect_identical(after_output$missing_reason, c("", "output_carried", "", "not_expected"))
  testthat::expect_identical(late_known_early, late_known_early_copy)
  window_treatment <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[4L]],
      observation_idx = 2:4)
  testthat::expect_true(window_treatment$input_carried[1L, 1L])
  testthat::expect_identical(as.numeric(window_treatment$source_ts_utc[1L, 1L]), as.numeric(fixture$axis[[1L]]))
  cutoff_treatment <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "close", cutoff = fixture$axis[[3L]])
  testthat::expect_identical(ncol(cutoff_treatment$value), 3L)
  volume_treatment <- ledgr:::ledgr_history_substrate_treated_field(fixture$substrate, "volume", cutoff = fixture$axis[[3L]],
      carry_allowed = TRUE)
  testthat::expect_false(any(volume_treatment$input_carried))
  testthat::expect_true(is.na(volume_treatment$value[1L, 2L]))
  nondefault <- fixture
  nondefault$config$history_policy <- ledgr_history_policy(price_carry = 1L)
  nondefault$substrate <- ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(fixture$bars, c("AAA",
      "BBB"), fixture$axis), instrument_ids = c("AAA", "BBB"), axis = fixture$axis, availability_data = fixture$data,
      availability_config = nondefault$config, snapshot_hash = "nondefault")
  nondefault_treatment <- ledgr:::ledgr_history_substrate_treated_field(nondefault$substrate, "close", cutoff = fixture$axis[[3L]])
  testthat::expect_true(nondefault_treatment$input_carried[1L, 2L])
  testthat::expect_false(nondefault_treatment$input_carried[1L, 3L])
  bbb <- match("BBB", fixture$substrate$instrument_ids)
  bounded_feature <- ledgr:::ledgr_history_compute_feature_series(fixture$substrate, list(ledgr_ind_returns(2L)),
      calculation_start = fixture$axis[[2L]], calculation_end = fixture$axis[[4L]])[[1L]][bbb, ]
  testthat::expect_true(all(is.na(bounded_feature[c(1L, 5:7)])))
  testthat::expect_true(any(is.finite(bounded_feature[2:4])))
  iso_bounded_feature <- ledgr:::ledgr_history_compute_feature_series(fixture$substrate, list(ledgr_ind_returns(2L)),
      calculation_start = ledgr_iso_utc(fixture$axis[[2L]]), calculation_end = ledgr_iso_utc(fixture$axis[[4L]]))[[1L]][bbb,
      ]
  testthat::expect_identical(iso_bounded_feature, bounded_feature)
  admission_reasons <- ledgr:::ledgr_history_estimator_admission(list(calculation_valid = rbind(c(FALSE, TRUE), c(FALSE,
      TRUE)), input_carried = matrix(FALSE, nrow = 2L, ncol = 2L), missing_reason = rbind(c("raw_missing", ""), c("carry_expired",
      "")), barrier_reason = rbind(c("terminal", ""), c("", ""))))
  testthat::expect_identical(admission_reasons$exclusion_reason, c("structural_exclusion", "carry_expired"))
  action_data <- fixture$data
  action_data$families <- rbind(action_data$families, data.frame(family = "equity_corporate_actions", stringsAsFactors = FALSE))
  action_data$corporate_actions <- data.frame(fact_id = "cash-1", parent_instrument_id = "AAA", entitlement_time = fixture$axis[[2L]],
      effective_time = fixture$axis[[2L]], knowledge_time = fixture$axis[[1L]], stringsAsFactors = FALSE)
  assumed_config <- fixture$config
  assumed_config$data <- list(price_basis = NULL)
  declared_config <- fixture$config
  declared_config$data <- list(price_basis = "split_adjusted")
  assumed_substrate <- ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(fixture$bars, c("AAA", "BBB"),
      fixture$axis), instrument_ids = c("AAA", "BBB"), axis = fixture$axis, availability_data = action_data, availability_config = assumed_config,
      snapshot_hash = "assumed-basis")
  declared_substrate <- ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(fixture$bars, c("AAA", "BBB"),
      fixture$axis), instrument_ids = c("AAA", "BBB"), axis = fixture$axis, availability_data = action_data, availability_config = declared_config,
      snapshot_hash = "declared-basis")
  assumed_treatment <- ledgr:::ledgr_history_substrate_treated_field(assumed_substrate, "close", cutoff = fixture$axis[[3L]],
      observation_idx = 1:3)
  declared_treatment <- ledgr:::ledgr_history_substrate_treated_field(declared_substrate, "close", cutoff = fixture$axis[[3L]],
      observation_idx = 1:3)
  testthat::expect_identical(assumed_treatment$barrier_reason, declared_treatment$barrier_reason)
  testthat::expect_identical(assumed_treatment$input_carried, declared_treatment$input_carried)
  testthat::expect_true(assumed_treatment$input_carried[1L, 2L])
  action_dates <- as.Date("2020-02-03") + 0:3
  action_sessions <- ledgr_facts_sessions(data.frame(session_date = action_dates, status = "open", session_open = "14:30:00",
      session_close = "21:00:00", knowledge_time = as.POSIXct("2020-01-31", tz = "UTC"), stringsAsFactors = FALSE),
      venue_id = "XNYS", timezone = "UTC")
  dated_action <- ledgr_facts_equity_corporate_actions(data.frame(subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
      entitlement_time = action_dates[[2L]], effective_time = action_dates[[2L]], complete = TRUE, provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE, source = "ws41", stringsAsFactors = FALSE))
  action_facts <- ledgr_facts(action_sessions, dated_action)
  normalized_action <- ledgr:::ledgr_facts_family(action_facts, "equity_corporate_actions")[[1L]]$rows
  testthat::expect_identical(normalized_action$knowledge_time, action_sessions$rows$session_open[[2L]])
  testthat::expect_identical(normalized_action$entitlement_time, action_sessions$rows$session_close[[2L]])
  action_bars <- data.frame(instrument_id = "AAA", ts_utc = action_sessions$rows$session_close, open = 100, high = 101,
      low = 99, close = 100, volume = 1000, stringsAsFactors = FALSE)
  action_snapshot <- ledgr_snapshot_from_df(action_bars, facts = action_facts, price_basis = "split_adjusted")
  withr::defer(ledgr_snapshot_close(action_snapshot))
  action_experiment <- ledgr_experiment(action_snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 1000,
      positions = c(AAA = 2), cost_basis = c(AAA = 100)), cost_model = ledgr_cost_zero())
  action_run <- ledgr_run(action_experiment, run_id = "ws41-dated-action")
  withr::defer(close(action_run))
  action_summary <- ledgr:::ledgr_corporate_action_summary(action_run)
  testthat::expect_identical(action_summary$gross_cash_posted, 2)
  action_store <- ledgr:::ledgr_backtest_read_connection(action_run)
  withr::defer(action_store$close())
  action_post <- DBI::dbGetQuery(action_store$con, paste("SELECT ts_utc FROM ledger_events", "WHERE run_id = ? AND event_type = 'CASHFLOW'",
      "AND source = 'corporate_action_cash'"), params = list(action_run$run_id))
  testthat::expect_identical(nrow(action_post), 1L)
  testthat::expect_identical(as.numeric(action_post$ts_utc), as.numeric(action_sessions$rows$session_close[[2L]]))
})

# ledgr-test-profile: review
testthat::test_that("staged history identity is exact and tasks are lean", {
  ledgr_test_claim("LCL-0290", block = "LTB-0294", rule = "contract-context-pulse-data", kind = "negative")
  fixture <- ws41_history_fixture()
  fixture$substrate$feature_projection <- list(feature_engine_version = "test", feature_values = list())
  invariant <- list(history_substrate = fixture$substrate, pulses_posix = fixture$substrate$axis, availability_config = fixture$config,
      snapshot_hash = fixture$substrate$snapshot_hash)
  identity <- ledgr:::ledgr_history_stage_identity(fixture$substrate, "owner")
  invariant$staged_owner_id <- "owner"
  invariant$staged_invariant_identity <- identity
  ledgr:::ledgr_history_worker_clear()
  on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
  ledgr_test_expect_refusal("preparation-identities", "staged_empty", ledgr:::ledgr_history_worker_take(identity))
  ledgr:::ledgr_history_worker_stage(invariant, identity)
  testthat::expect_identical(ledgr:::ledgr_history_worker_take(identity)$history_substrate$snapshot_hash, "ws41")
  testthat::expect_identical(ledgr:::ledgr_history_worker_take(identity)$pulses_iso, format(fixture$substrate$axis,
      "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  testthat::expect_s3_class(ledgr:::ledgr_history_worker_take(identity)$availability_provider, "ledgr_availability_provider")
  testthat::with_mocked_bindings(testthat::expect_identical(ledgr:::ledgr_history_worker_take(identity)$history_substrate$snapshot_hash,
      "ws41"), ledgr_history_stage_identity = function(...) {
      stop("candidate tasks must not rehash the staged invariant")
  }, .package = "ledgr")
  testthat::expect_error(ledgr:::ledgr_history_worker_take(paste0(identity, "x")), class = "ledgr_staged_history_mismatch")
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original_candidate_eval <- ledgr:::ledgr_sweep_eval_candidate_task
  testthat::local_mocked_bindings(ledgr_sweep_eval_candidate_task = function(...) {
      calls$n <- calls$n + 1L
      stop("candidate work must not start")
  }, .package = "ledgr")
  testthat::expect_error(ledgr:::ledgr_sweep_worker_eval_candidate_task(list(staged_invariant_identity = paste0(identity,
      "stale"))), class = "ledgr_staged_history_mismatch")
  testthat::expect_identical(calls$n, 0L)
  altered <- invariant
  altered$history_substrate$snapshot_hash <- "altered"
  testthat::expect_error(ledgr:::ledgr_history_worker_stage(altered, identity), class = "ledgr_staged_history_mismatch")
  identity_mutations <- list(policy = function(x) {
      x$history_substrate$policy_identity <- "different-policy"
      x
  }, source_start = function(x) {
      x$history_substrate$source_start_utc <- x$history_substrate$source_start_utc + 1
      x
  }, data_start = function(x) {
      x$history_substrate$data_start_utc <- x$history_substrate$data_start_utc + 1
      x
  }, instruments = function(x) {
      x$history_substrate$instrument_ids <- rev(x$history_substrate$instrument_ids)
      x
  }, axis = function(x) {
      x$history_substrate$axis[[1L]] <- x$history_substrate$axis[[1L]] + 1
      x
  }, feature_engine = function(x) {
      x$history_substrate$feature_projection$feature_engine_version <- "different-engine"
      x
  }, feature_ids = function(x) {
      x$history_substrate$feature_projection$feature_values$extra <- matrix(NA_real_, nrow = 2L, ncol = length(x$history_substrate$axis))
      x
  })
  for (name in names(identity_mutations)) {
      testthat::expect_error(ledgr:::ledgr_history_worker_stage(identity_mutations[[name]](invariant), identity),
          class = "ledgr_staged_history_mismatch", info = name)
  }
  other_owner <- invariant
  other_owner$staged_owner_id <- "other-owner"
  testthat::expect_error(ledgr:::ledgr_history_worker_stage(other_owner, identity), class = "ledgr_staged_history_mismatch")
  invalid_version <- invariant
  invalid_version$history_substrate$substrate_version <- invalid_version$history_substrate$substrate_version + 1L
  testthat::expect_error(ledgr:::ledgr_history_worker_stage(invalid_version, identity), class = "ledgr_staged_history_mismatch")
  tasks <- list(c(list(history_substrate = fixture$substrate, pulses_posix = fixture$substrate$axis, pulses_iso = format(fixture$substrate$axis,
      "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")), list(candidate_id = "a", params = list(n = 1L))), c(list(history_substrate = fixture$substrate,
      pulses_posix = fixture$substrate$axis, pulses_iso = format(fixture$substrate$axis, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
      list(candidate_id = "b", params = list(n = 2L))))
  staged <- ledgr:::ledgr_sweep_stage_history_tasks(tasks, "owner")
  testthat::expect_true(staged$bytes > 0)
  testthat::expect_identical(staged$census$payload_class[staged$census$field == "history_substrate"], "staged_invariant")
  testthat::expect_identical(staged$census$payload_class[staged$census$field == "candidate_id"], "candidate_varying")
  testthat::expect_identical(staged$census$payload_class[staged$census$field == "pulses_iso"], "worker_reconstructed")
  testthat::expect_identical(staged$census$bytes[staged$census$field == "pulses_iso"], 0)
  testthat::expect_null(staged$invariant$pulses_iso)
  testthat::expect_true(all(vapply(staged$tasks, function(task) {
      is.null(task$history_substrate) && is.character(task$staged_invariant_identity)
  }, logical(1))))
  testthat::expect_lt(as.numeric(object.size(staged$tasks)), as.numeric(object.size(tasks)))
  ledgr:::ledgr_history_worker_clear()
  ledgr_test_expect_refusal("preparation-identities", "staged_empty", ledgr:::ledgr_history_worker_take(identity))
  snapshot <- availability_runtime_fixture(days = 4L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, function(ctx, params) ctx$flat(),
      cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(n = 1L)))
  stops <- new.env(parent = emptyenv())
  stops$n <- 0L
  dispatch_without_daemon <- function(tasks, workers) {
      lapply(tasks, original_candidate_eval, stop_on_error = FALSE)
  }
  stage_without_daemon <- function(tasks, owner_id) {
      list(tasks = tasks, invariant = NULL, identity = NULL, bytes = 0, census = ledgr:::ledgr_sweep_history_payload_census(tasks))
  }
  stop_daemon <- function() {
      stops$n <- stops$n + 1L
      invisible(NULL)
  }
  testthat::with_mocked_bindings(testthat::expect_s3_class(ledgr_sweep(experiment, grid, seed = 1L, workers = 2L),
      "ledgr_sweep_results"), ledgr_parallel_worker_setup = function(...) list(initialized = TRUE), ledgr_sweep_stage_history_tasks = stage_without_daemon,
      ledgr_parallel_mirai_stage_history = function(...) invisible(TRUE), ledgr_sweep_eval_candidate_tasks_parallel = dispatch_without_daemon,
      ledgr_parallel_mirai_stop = stop_daemon, .package = "ledgr")
  testthat::expect_identical(stops$n, 1L)
  testthat::with_mocked_bindings(testthat::expect_error(ledgr_sweep(experiment, grid, seed = 1L, workers = 2L), class = "ledgr_parallel_worker_failed"),
      ledgr_parallel_worker_setup = function(...) list(initialized = TRUE), ledgr_sweep_stage_history_tasks = stage_without_daemon,
      ledgr_parallel_mirai_stage_history = function(...) invisible(TRUE), ledgr_sweep_eval_candidate_tasks_parallel = function(...) {
          rlang::abort("simulated worker failure", class = c("ledgr_parallel_worker_failed", "ledgr_parallel_error"))
      }, ledgr_parallel_mirai_stop = stop_daemon, .package = "ledgr")
  testthat::expect_identical(stops$n, 2L)
})

# Workers compare serial and staged sweeps against the same history oracle.
# ledgr-test-profile: review
testthat::test_that("availability sweeps stage history without semantic drift", {
  ledgr_test_claim("LCL-1146", block = "LTB-0295", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  snapshot <- availability_runtime_fixture(days = 4L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
      target <- ctx$hold()
      target[["AAA"]] <- params$qty
      target
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
  strict_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero(),
      history_policy = ledgr_history_policy(price_carry = NULL))
  strict_substrate <- ledgr:::ledgr_history_substrate_for_experiment(strict_experiment)
  strict_run <- ledgr:::ledgr_run_experiment(strict_experiment, params = list(qty = 1), run_id = "ws41-strict-policy-match",
      seed = 7L, history_substrate = strict_substrate)
  withr::defer(close(strict_run))
  testthat::expect_identical(strict_substrate$history_policy$price_carry, NULL)
  default_substrate <- ledgr:::ledgr_history_substrate_for_experiment(experiment)
  testthat::expect_error(ledgr:::ledgr_run_experiment(strict_experiment, params = list(qty = 1), run_id = "ws41-strict-policy-mismatch",
      seed = 7L, history_substrate = default_substrate), class = "ledgr_invalid_history_substrate")
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)), three = list(strategy = list(qty = 3)))
  set.seed(8675309)
  caller_rng <- .Random.seed
  builds <- new.env(parent = emptyenv())
  builds$n <- 0L
  builds$result <- NULL
  compact_fields <- new.env(parent = emptyenv())
  compact_fields$sets <- list()
  original_prepare <- ledgr:::ledgr_availability_provider_prepare
  original_stage_tasks <- ledgr:::ledgr_sweep_stage_history_tasks
  testthat::local_mocked_bindings(ledgr_sweep_stage_history_tasks = function(tasks, owner_id) {
      staged <- original_stage_tasks(tasks, owner_id)
      compact_fields$sets[[length(compact_fields$sets) + 1L]] <- names(staged$tasks[[1L]])
      staged
  }, .package = "ledgr")
  local({
      testthat::local_mocked_bindings(ledgr_availability_provider_prepare = function(...) {
          builds$n <- builds$n + 1L
          original_prepare(...)
      }, .package = "ledgr")
      builds$result <- ledgr_sweep(experiment, grid, seed = 42L, workers = 1L)
  })
  sequential <- builds$result
  testthat::expect_identical(builds$n, 1L)
  testthat::expect_identical(.Random.seed, caller_rng)
  current_dispatch <- testthat::with_mocked_bindings(ledgr_sweep(experiment, grid, seed = 42L, workers = 2L), ledgr_sweep_stage_history_tasks = function(tasks,
      owner_id) {
      list(tasks = tasks, invariant = NULL, identity = NULL, bytes = 0, census = ledgr:::ledgr_sweep_history_payload_census(tasks))
  }, ledgr_parallel_mirai_stage_history = function(...) invisible(TRUE), .package = "ledgr")
  testthat::expect_identical(.Random.seed, caller_rng)
  parallel_two <- ledgr_sweep(experiment, grid, seed = 42L, workers = 2L)
  testthat::expect_identical(.Random.seed, caller_rng)
  parallel_three <- ledgr_sweep(experiment, grid, seed = 42L, workers = 3L)
  testthat::expect_identical(.Random.seed, caller_rng)
  comparable <- function(x) {
      out <- as.data.frame(x[, c("candidate_id", "candidate_row", "status", "final_equity", "n_trades", "execution_seed",
          "risk_chain_hash", "error_class", "error_msg"), drop = FALSE])
      attr(out, "sweep_id") <- NULL
      attr(out, "staged_invariant_bytes") <- NULL
      attr(out, "staged_payload_census") <- NULL
      attr(out, "history_worker_support") <- NULL
      out
  }
  testthat::expect_equal(comparable(current_dispatch), comparable(sequential))
  testthat::expect_equal(comparable(parallel_two), comparable(sequential))
  testthat::expect_equal(comparable(parallel_three), comparable(sequential))
  testthat::expect_identical(parallel_two$candidate_id, c("one", "two", "three"))
  testthat::expect_identical(parallel_three$candidate_id, c("one", "two", "three"))
  testthat::expect_gt(attr(parallel_two, "staged_invariant_bytes"), 0)
  testthat::expect_gt(attr(parallel_three, "staged_invariant_bytes"), 0)
  testthat::expect_identical(attr(sequential, "staged_invariant_bytes"), 0)
  testthat::expect_identical(attr(parallel_two, "history_worker_support"), "measured")
  testthat::expect_identical(attr(parallel_three, "history_worker_support"), "unmeasured")
  expected_compact_fields <- c("index", "run_id", "candidate_id", "candidate_row", "raw_params", "params", "feature_params",
      "execution_seed", "candidate", "candidate_feature_row", "staged_invariant_identity")
  testthat::expect_true(length(compact_fields$sets) >= 2L)
  for (fields in compact_fields$sets) {
      testthat::expect_identical(fields, expected_compact_fields)
  }
  testthat::expect_false("availability_data" %in% attr(parallel_two, "staged_payload_census")$field)
  testthat::expect_identical(attr(parallel_two, "staged_payload_census")$payload_class[attr(parallel_two, "staged_payload_census")$field ==
      "history_substrate"], "staged_invariant")
  for (field in c("snapshot_hash", "strategy_hash", "feature_union_hash", "metric_context_hash", "cost_model_hash",
      "risk_chain_hash")) {
      testthat::expect_identical(attr(current_dispatch, field), attr(sequential, field), info = paste("current dispatch",
          field))
      testthat::expect_identical(attr(parallel_two, field), attr(sequential, field), info = field)
      testthat::expect_identical(attr(parallel_three, field), attr(sequential, field), info = field)
  }
})

# Workers compare serial and staged walk-forward history.
# ledgr-test-profile: review
testthat::test_that("availability walk-forward accepts staged workers", {
  ledgr_test_claim("LCL-1147", block = "LTB-0296", rule = "contract-context-pulse-data", kind = "negative", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  snapshot <- availability_runtime_fixture(days = 13L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
      if (!any(is.finite(ctx[["return_2"]]))) {
          return(ctx$hold())
      }
      target <- ctx$flat()
      target[["AAA"]] <- params$qty
      target
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = list(ledgr_ind_returns(2L)),
      cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  dated_experiment <- ledgr_experiment(snapshot, strategy, features = list(ledgr_ind_returns(2L)), opening = ledgr_opening(cash = 1e+05,
      date = "2020-01-05T16:00:00Z"), cost_model = ledgr_cost_zero())
  dated_run <- ledgr_run(dated_experiment, list(qty = 1), seed = 7L)
  withr::defer(close(dated_run))
  dated_fills <- ledgr_results(dated_run, "fills")
  testthat::expect_identical(nrow(dated_fills), 1L)
  testthat::expect_identical(as.numeric(dated_fills$ts_utc), as.numeric(as.POSIXct("2020-01-06 09:30:00", tz = "UTC")))
  dated_equity <- ledgr_results(dated_run, "equity")
  testthat::expect_equal(dated_equity$equity[[nrow(dated_equity)]], 100007)
  dated_sweep <- ledgr_sweep(dated_experiment, ledgr_grid_named(one = list(strategy = list(qty = 1))), seed = 7L,
      workers = 1L)
  testthat::expect_equal(dated_sweep$final_equity, 100007)
  folds <- ledgr:::ledgr_fold_list(list(ledgr:::ledgr_fold("2020-01-01T16:00:00Z", "2020-01-04T16:00:00Z", "2020-01-05T16:00:00Z",
      "2020-01-08T16:00:00Z", fold_seq = 1L), ledgr:::ledgr_fold("2020-01-02T16:00:00Z", "2020-01-07T16:00:00Z",
      "2020-01-09T16:00:00Z", "2020-01-12T16:00:00Z", fold_seq = 2L)), constructor = list(type_id = "explicit"))
  set.seed(2468)
  caller_rng <- .Random.seed
  builds <- new.env(parent = emptyenv())
  builds$n <- 0L
  stages <- new.env(parent = emptyenv())
  stages$n <- 0L
  feature_bounds <- new.env(parent = emptyenv())
  feature_bounds$end <- numeric()
  original_prepare <- ledgr:::ledgr_history_substrate_for_experiment
  original_stage_tasks <- ledgr:::ledgr_sweep_stage_history_tasks
  original_compute <- ledgr:::ledgr_history_compute_feature_series
  testthat::local_mocked_bindings(ledgr_history_substrate_for_experiment = function(...) {
      builds$n <- builds$n + 1L
      original_prepare(...)
  }, ledgr_sweep_stage_history_tasks = function(...) {
      stages$n <- stages$n + 1L
      original_stage_tasks(...)
  }, ledgr_history_compute_feature_series = function(..., calculation_end = NULL) {
      feature_bounds$end <- c(feature_bounds$end, if (is.null(calculation_end)) {
          NA_real_
      } else {
          as.numeric(ledgr:::ledgr_history_utc(calculation_end))
      })
      original_compute(..., calculation_end = calculation_end)
  }, .package = "ledgr")
  sequential <- ledgr_walk_forward(experiment, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 7L, workers = 1L)
  testthat::expect_false(anyNA(feature_bounds$end))
  window_ends <- as.numeric(unlist(lapply(folds, function(fold) {
      c(fold$train_end_utc, fold$test_end_utc)
  })))
  testthat::expect_true(all(feature_bounds$end %in% window_ends))
  train_ends <- as.numeric(unlist(lapply(folds, `[[`, "train_end_utc")))
  testthat::expect_true(all(train_ends %in% feature_bounds$end))
  testthat::expect_identical(.Random.seed, caller_rng)
  sequential_test_has_fills <- vapply(sequential$test_runs, function(run) nrow(ledgr_results(run, "fills")) > 0L,
      logical(1))
  sequential_fill_times <- lapply(sequential$test_runs, function(run) ledgr_results(run, "fills")$ts_utc)
  train_final_equity <- sequential$scores[sequential$scores$fold_seq == 2L & sequential$scores$window == "train" &
      sequential$scores$candidate_label == "one" & sequential$scores$metric_name == "final_equity", "metric_value",
      drop = TRUE]
  testthat::expect_equal(train_final_equity, 100003)
  testthat::expect_identical(as.numeric(sequential_fill_times[[1L]]), as.numeric(as.POSIXct("2020-01-10 09:30:00",
      tz = "UTC")))
  lapply(sequential$test_runs, close)
  parallel <- ledgr_walk_forward(experiment, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 7L, workers = 2L)
  on.exit(lapply(parallel$test_runs, close), add = TRUE)
  testthat::expect_identical(.Random.seed, caller_rng)
  parallel_three <- ledgr_walk_forward(experiment, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 7L, workers = 3L)
  on.exit(lapply(parallel_three$test_runs, close), add = TRUE)
  testthat::expect_identical(.Random.seed, caller_rng)
  testthat::expect_identical(builds$n, 3L)
  testthat::expect_identical(stages$n, 4L)
  testthat::expect_true(all(sequential_test_has_fills))
  testthat::expect_identical(sequential$history_worker_support, "measured")
  testthat::expect_identical(parallel$history_worker_support, "measured")
  testthat::expect_identical(parallel_three$history_worker_support, "unmeasured")
  testthat::expect_identical(parallel$session_id, sequential$session_id)
  testthat::expect_identical(parallel_three$session_id, sequential$session_id)
  testthat::expect_equal(parallel$folds, sequential$folds)
  testthat::expect_equal(parallel_three$folds, sequential$folds)
  testthat::expect_equal(parallel$scores, sequential$scores)
  testthat::expect_equal(parallel_three$scores, sequential$scores)
  testthat::expect_equal(parallel$selected, sequential$selected)
  testthat::expect_equal(parallel_three$selected, sequential$selected)
})

testthat::test_that("removed history representations stay removed", {
  ledgr_test_claim("LCL-0322", block = "LTB-0332", rule = "contract-context-pulse-data", kind = "negative")
  fixture <- ws41_history_fixture()
  substrate <- fixture$substrate
  axis <- fixture$axis
  testthat::expect_identical(names(substrate), c("substrate_version", "clock_kind", "snapshot_hash", "policy_identity",
      "history_policy", "source_start_utc", "data_start_utc", "instrument_ids", "instrument_index", "axis", "pulse_index",
      "bars", "bar_gap_runs", "segments", "segment_counts", "sessions", "provider_plan", "history_memo"))
  testthat::expect_identical(names(substrate$segments), c("lifetime", "lifetime_terminal"))
  testthat::expect_identical(names(substrate$segment_counts), c("trading_status", "membership"))
  for (family in names(substrate$segment_counts)) {
      testthat::expect_identical(names(substrate$segment_counts[[family]]), c("family", "fact_count", "segment_count",
          "segment_ratio", "limit"), info = family)
  }
  testthat::expect_identical(names(substrate$bars), c("open", "high", "low", "close", "volume", "observed"))
  testthat::expect_identical(names(substrate$bar_gap_runs), c("open", "high", "low", "close", "volume"))
  testthat::expect_true(all(vapply(substrate$bar_gap_runs, function(x) identical(names(x), c("off", "count", "start",
      "end")), logical(1))))
  testthat::expect_false("sessions" %in% names(substrate$provider_plan))
  testthat::expect_identical(is.na(substrate$bars$close[, 2L]), c(TRUE, FALSE))
  testthat::expect_identical(substrate$bars$observed[, 2L], c(FALSE, TRUE))
  provider <- ledgr:::ledgr_availability_provider_from_substrate(substrate, fixture$config, "ws41")
  testthat::expect_false("history" %in% names(provider))
  testthat::expect_identical(provider$sessions, substrate$sessions)
  ns <- asNamespace("ledgr")
  for (removed in c("ledgr_history_bar_packet_frame", "ledgr_history_substrate_bar_packet", "ledgr_history_substrate_bar_frame",
      "ledgr_history_substrate_instrument_frame", "ledgr_history_substrate_history_reader", "ledgr_history_segments_diagonal_state",
      "ledgr_availability_provider_portable", "ledgr_history_segments_build", "ledgr_history_membership_segments",
      "ledgr_history_membership_complete_segments", "ledgr_history_membership_diagonal_segments", "ledgr_history_status_segments",
      "ledgr_membership_apply_prepared_header", "ledgr_history_membership_diagonal_counts", "ledgr_history_membership_is_diagonal",
      "ledgr_history_membership_state")) {
      testthat::expect_false(exists(removed, envir = ns, inherits = FALSE), info = removed)
  }
  testthat::expect_false("precomputed_features" %in% ledgr:::ledgr_sweep_history_invariant_fields())
  for (fn in c("ledgr_sweep_candidate_tasks", "ledgr_sweep_run_candidate", "ledgr_sweep_candidate_execution")) {
      testthat::expect_false("precomputed_features" %in% names(formals(get(fn, envir = ns))), info = fn)
  }
  for (fn in c("ledgr_rebuild_derived_state", "ledgr_run_open")) {
      source_text <- paste(deparse(get(fn, envir = ns)), collapse = "\n")
      testthat::expect_true(grepl("ledgr_availability_session_source(", source_text, fixed = TRUE), info = fn)
      for (call in c("ledgr_availability_provider(", "ledgr_availability_provider_data(")) {
          testthat::expect_false(grepl(call, source_text, fixed = TRUE), info = paste(fn, call))
      }
  }
  for (fn in c("ledgr_experiment_window_validate_pulses", "ledgr_walk_forward_pulse_calendar")) {
      source_text <- paste(deparse(get(fn, envir = ns)), collapse = "\n")
      testthat::expect_true(grepl("ledgr_history_substrate_for_experiment(", source_text, fixed = TRUE), info = fn)
  }
})

# ledgr-test-profile: review
testthat::test_that("surviving fact compilers match the canonical resolvers on random families", {
  ledgr_test_claim("LCL-0324", block = "LTB-0334", rule = "contract-context-pulse-data", kind = "invariant")
  set.seed(3076L)
  axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:13) * 86400
  n_axis <- length(axis)
  ids <- sprintf("I%d", 1:5)
  clock <- function(n) {
      axis[sample.int(n_axis, n, replace = TRUE)] + sample(c(0, 0, -6.5 * 3600, 3600), n, replace = TRUE)
  }
  draw <- function(build) {
      for (attempt in 1:50) {
          out <- tryCatch(build(), ledgr_invalid_args = function(e) NULL)
          if (!is.null(out)) {
              return(out)
          }
      }
      stop("no valid random family in 50 draws")
  }
  pick <- function(x, field) vapply(x, function(e) e[[field]], character(1))
  canonical_lifetime <- function(rows, s, cutoff) {
      effective <- as.numeric(rows$effective_from)
      end <- as.numeric(rows$effective_to)
      end[is.na(end)] <- Inf
      knowledge <- as.numeric(rows$knowledge_time)
      terminal <- as.character(rows$terminal_event)
      terminal[is.na(terminal)] <- ""
      rank <- order(order(effective, knowledge, seq_len(nrow(rows))))
      lapply(ids, function(id) {
          applicable <- which(rows$instrument_id == id & knowledge <= cutoff & effective <= s & s < end)
          ledgr:::ledgr_history_lifetime_resolve_applicable(applicable, as.character(rows$assertion), terminal, as.character(rows$fact_id),
              rank)
      })
  }
  canonical_status <- function(rows, s, cutoff) {
      effective <- as.numeric(rows$effective_from)
      end <- as.numeric(rows$effective_to)
      end[is.na(end)] <- Inf
      knowledge <- as.numeric(rows$knowledge_time)
      lineage <- ledgr:::ledgr_status_lineage(rows)
      vapply(ids, function(id) {
          applicable <- which(rows$instrument_id == id & knowledge <= cutoff & effective <= s & s < end)
          ledgr:::ledgr_history_status_resolve_applicable(applicable, as.character(rows$status), as.integer(rows$precedence),
              as.character(rows$fact_id), lineage)$state
      }, character(1), USE.NAMES = FALSE)
  }
  checked <- c(lifetime = 0L, sparse_lifetime = 0L, terminal = 0L, diagonal = 0L, membership = 0L)
  for (family in 1:30) {
      sparse <- family%%3L == 0L
      lifetime <- draw(function() {
          n <- if (sparse)
              4L
          else sample(4:10, 1L)
          who <- if (sparse)
              sample(ids, n)
          else sample(ids, n, replace = TRUE)
          from <- clock(n)
          to <- from + sample(c(NA, 2, 4, 7), n, replace = TRUE) * 86400
          assertion <- sample(c("known_active", "known_inactive", "unknown"), n, replace = TRUE, prob = c(0.3, 0.5,
              0.2))
          ledgr_facts_lifetime(data.frame(instrument_id = who, effective_from = from, effective_to = as.POSIXct(to,
              origin = "1970-01-01", tz = "UTC"), knowledge_time = from + sample(c(-1, 0, 1, 3, 6), n, replace = TRUE) *
              86400, assertion = assertion, terminal_event = ifelse(assertion == "known_inactive" & stats::runif(n) <
              0.5, "delisting", NA_character_), source = "random", stringsAsFactors = FALSE))$rows
      })
      lifetime <- lifetime[sample.int(nrow(lifetime)), , drop = FALSE]
      status <- draw(function() {
          n <- sample(3:8, 1L)
          from <- clock(n)
          ledgr_facts_trading_status(data.frame(instrument_id = sample(ids, n, replace = TRUE), effective_from = from,
              effective_to = as.POSIXct(from + sample(c(NA, 1, 3, 5), n, replace = TRUE) * 86400, origin = "1970-01-01",
                  tz = "UTC"), knowledge_time = from + sample(c(-1, 0, 2), n, replace = TRUE) * 86400, status = sample(c("active",
                  "halted", "quotation_only"), n, replace = TRUE), source = sample(c("a", "b", "c"), n, replace = TRUE),
              precedence = sample(0:2, n, replace = TRUE), stringsAsFactors = FALSE))$rows
      })
      sets <- draw(function() {
          n <- sample(2:5, 1L)
          from <- sort(clock(n))
          ledgr_facts_membership_snapshots(data.frame(effective_from = from, knowledge_time = from + sample(c(0,
              0, 1, 4), n, replace = TRUE) * 86400, set_id = sprintf("s%d", seq_len(n)), members = I(lapply(seq_len(n),
              function(k) sample(ids, sample(1:4, 1L)))), source = "random", stringsAsFactors = FALSE), universe_id = "U",
              complete = stats::runif(n) < 0.5)
      })
      intervals <- draw(function() {
          who <- sample(ids, 2L)
          from <- clock(2L)
          ledgr_facts_membership_intervals(data.frame(instrument_id = who, effective_from = from, effective_to = as.POSIXct(from +
              c(3, NA) * 86400, origin = "1970-01-01", tz = "UTC"), knowledge_time = from + sample(c(0, 2), 2L, replace = TRUE) *
              86400, member = sample(c(TRUE, FALSE), 2L, replace = TRUE), source = "random", stringsAsFactors = FALSE),
              universe_id = "U")
      })
      data <- list(families = data.frame(family = c("membership", "trading_status", "lifetime", "sessions")), membership_sets = sets$headers,
          membership = rbind(sets$rows, intervals$rows), status = status, lifetime = lifetime, sessions = NULL)
      lifetime_segments <- ledgr:::ledgr_history_lifetime_segments(data, ids, axis, NULL)
      terminal_segments <- ledgr:::ledgr_history_terminal_segments(data, ids, axis, NULL)
      provider <- ledgr:::ledgr_availability_provider_build_prepared(data, list(universe = list(instrument_ids = ids),
          availability = list(universe_rule = unclass(ledgr_universe_members("U")))), "random")
      members_at <- attr(ledgr:::ledgr_availability_prepared_membership(data, "U", ids), "resolve", exact = TRUE)
      cutoffs <- as.numeric(c(axis, axis + 3600, axis[[n_axis]] + 30 * 86400))
      got_two <- want_two <- list()
      for (j in seq_len(n_axis)) {
          for (cutoff in sample(cutoffs, 6L)) {
              expected <- canonical_lifetime(lifetime, as.numeric(axis[[j]]), cutoff)
              at <- as.POSIXct(cutoff, origin = "1970-01-01", tz = "UTC")
              got <- ledgr:::ledgr_history_segments_query(lifetime_segments, j, at, seq_along(ids))
              terminal <- ledgr:::ledgr_history_segments_query(terminal_segments, j, at, seq_along(ids))
              expected_terminal <- pick(expected, "terminal_event")
              got_two[[length(got_two) + 1L]] <- c(got$state, got$winner, got$reason, terminal$state, terminal$reason)
              want_two[[length(want_two) + 1L]] <- c(pick(expected, "state"), pick(expected, "winner"), pick(expected,
                  "reason"), expected_terminal, ifelse(nzchar(expected_terminal), "terminal_asserted", "terminal_not_asserted"))
          }
      }
      testthat::expect_identical(got_two, want_two, info = paste("family", family))
      key <- if (sparse)
          "sparse_lifetime"
      else "lifetime"
      checked[[key]] <- checked[[key]] + length(got_two)
      checked[["terminal"]] <- checked[["terminal"]] + length(got_two)
      diagonal <- as.numeric(c(axis, axis + 3600))
      got_diag <- want_diag <- got_members <- want_members <- list()
      for (cutoff in c(sort(diagonal), rev(sort(diagonal)), sample(diagonal))) {
          at <- as.POSIXct(cutoff, origin = "1970-01-01", tz = "UTC")
          facts <- provider$facts(at, ids)
          expected <- canonical_lifetime(lifetime, cutoff, cutoff)
          got_diag[[length(got_diag) + 1L]] <- unname(c(facts$lifetime, facts$terminal_event, facts$lifetime_fact_id,
              facts$status))
          want_diag[[length(want_diag) + 1L]] <- c(pick(expected, "state"), pick(expected, "terminal_event"), pick(expected,
              "winner"), canonical_status(status, cutoff, cutoff))
          members <- ledgr:::ledgr_membership_resolve_prepared(data, "U", at, instruments = ids, knowledge_cutoff = at)$rows
          got <- members_at(cutoff)
          got_members[[length(got_members) + 1L]] <- list(ifelse(got$known, got$member, NA), got$winner)
          want_members[[length(want_members) + 1L]] <- list(members$member, members$evidence_ids)
      }
      testthat::expect_identical(got_diag, want_diag, info = paste("family", family))
      testthat::expect_identical(got_members, want_members, info = paste("family", family))
      checked[["diagonal"]] <- checked[["diagonal"]] + length(got_diag)
      checked[["membership"]] <- checked[["membership"]] + length(got_members)
  }
  testthat::expect_true(all(checked > 0L))
  local({
    fixture <- ws41_history_fixture()
    substrate <- fixture$substrate
    axis <- fixture$axis
    reference_membership <- history_reference_membership_segments(fixture$data, "U", c("AAA", "BBB"), axis, NULL)
    reference_status <- history_reference_status_segments(fixture$data, c("AAA", "BBB"), axis, declared = TRUE, segment_limit = NULL)
    for (counted in list(list(substrate$segment_counts$membership, reference_membership), list(substrate$segment_counts$trading_status,
        reference_status))) {
        testthat::expect_identical(counted[[1L]]$segment_count, counted[[2L]]$segment_count)
        testthat::expect_identical(counted[[1L]]$fact_count, counted[[2L]]$fact_count)
        testthat::expect_identical(counted[[1L]]$limit, counted[[2L]]$limit)
    }
    reference_query <- function(segments, observation, cutoff, ids) {
        ledgr:::ledgr_history_segments_query(segments, match(as.numeric(observation), as.numeric(axis)), cutoff, match(ids,
            c("AAA", "BBB")))
    }
    before <- reference_query(reference_membership, axis[[1L]], axis[[2L]], c("AAA", "BBB"))
    learned <- reference_query(reference_membership, axis[[1L]], axis[[3L]], c("AAA", "BBB"))
    testthat::expect_identical(unname(before$state), c("unknown", "unknown"))
    testthat::expect_identical(unname(learned$state), c("active", "inactive"))
    testthat::expect_identical(history_reference_membership_state(c(TRUE, FALSE, NA, NA), c("member_asserted", "nonmember_asserted",
        "unknown", "conflicting")), c("active", "inactive", "unknown", "conflicting"))
    testthat::expect_match(unname(learned$winner[[1L]]), "members-1", fixed = TRUE)
    testthat::expect_identical(unname(learned$reason), c("member_asserted", "omitted_from_complete_set"))
    late <- ledgr:::ledgr_history_substrate_query_facts(substrate, "lifetime", axis[[4L]], axis[[5L]], "AAA")
    early_again <- ledgr:::ledgr_history_substrate_query_facts(substrate, "lifetime", axis[[4L]], axis[[4L]], "AAA")
    testthat::expect_identical(unname(late$state), "known_inactive")
    testthat::expect_identical(unname(early_again$state), "unknown")
    status_late <- reference_query(reference_status, axis[[3L]], axis[[4L]], "AAA")
    status_early <- reference_query(reference_status, axis[[3L]], axis[[3L]], "AAA")
    testthat::expect_identical(unname(status_late$state), "halted")
    testthat::expect_identical(unname(status_early$state), "unknown")
    testthat::expect_false(any(c("expected", "halted", "missing_expected_bar", "inactive_print", "families", "universe_rule",
        "valuation_policy") %in% names(substrate)))
    testthat::expect_identical(names(substrate$bars), c("open", "high", "low", "close", "volume", "observed"))
    testthat::expect_null(substrate$provider_plan$sessions)
    diagonal <- ledgr:::ledgr_availability_provider_from_substrate(substrate, fixture$config, "ws41")
    testthat::expect_identical(unname(diagonal$facts(axis[[4L]], "AAA")$status), "halted")
    expected_at <- function(col) {
        ledgr:::ledgr_history_substrate_expected_at(substrate, axis[[col]], col, 1L)[1L, 1L]
    }
    testthat::expect_true(expected_at(2L) && !substrate$bars$observed[1L, 2L])
    testthat::expect_true(!expected_at(5L) && substrate$bars$observed[1L, 5L])
    testthat::expect_true(substrate$bars$observed[1L, 5L])
    testthat::expect_identical(sort(substrate$provider_plan$families, method = "radix"), c("lifetime", "membership",
        "sessions", "trading_status"))
    testthat::expect_true(all(substrate$provider_plan$membership$header_complete))
    census <- ledgr:::ledgr_history_substrate_census(substrate)
    testthat::expect_setequal(census$family, c("membership", "trading_status", "lifetime", "lifetime_terminal"))
    testthat::expect_identical(names(census), c("instrument_id", "family", "fact_count", "segment_count", "segment_ratio",
        "segment_limit"))
    testthat::expect_true(all(census$segment_count <= census$segment_limit))
    provider <- ledgr:::ledgr_availability_provider_from_substrate(substrate, fixture$config, "ws41")
    for (pulse_idx in c(6L, 3L, 7L)) {
        current <- provider$facts(axis[[pulse_idx]], c("AAA", "BBB"))
        status_now <- reference_query(reference_status, axis[[pulse_idx]], axis[[pulse_idx]], c("AAA", "BBB"))
        lifetime_now <- ledgr:::ledgr_history_substrate_query_facts(substrate, "lifetime", axis[[pulse_idx]], axis[[pulse_idx]],
            c("AAA", "BBB"))
        testthat::expect_identical(unname(status_now$state), unname(current$status))
        testthat::expect_identical(unname(lifetime_now$state), unname(current$lifetime))
    }
    testthat::expect_error(ledgr:::ledgr_history_substrate_validate_owner(substrate, snapshot_hash = "different", history_policy = fixture$config$history_policy,
        instrument_ids = c("AAA", "BBB"), required_start = axis[[1L]], required_end = axis[[7L]]), class = "ledgr_invalid_history_substrate")
    truncated <- substrate
    truncated$source_start_utc <- axis[[2L]]
    truncated$axis <- axis[-1L]
    testthat::expect_error(ledgr:::ledgr_history_substrate_validate_owner(truncated, snapshot_hash = "ws41", history_policy = fixture$config$history_policy,
        instrument_ids = c("AAA", "BBB"), required_start = axis[[1L]], required_end = axis[[7L]]), class = "ledgr_invalid_history_substrate")
    testthat::expect_error(ws41_history_fixture(segment_limit = 1L), class = "ledgr_history_segment_limit_exceeded")
    frozen <- learned
    ignored <- reference_query(reference_membership, axis[[4L]], axis[[6L]], c("AAA", "BBB"))
    testthat::expect_identical(frozen, learned)
    testthat::expect_identical(unname(ignored$state), c("inactive", "active"))
    sparse_ids <- sprintf("I%03d", seq_len(128L))
    sparse_rows <- data.frame(instrument_id = sparse_ids, effective_from = rep(axis[[1L]], length(sparse_ids)), effective_to = as.POSIXct(NA,
        origin = "1970-01-01", tz = "UTC"), knowledge_time = rep(axis[[2L]], length(sparse_ids)), assertion = "known_active",
        terminal_event = NA_character_, fact_id = paste0("lifetime-", sparse_ids), stringsAsFactors = FALSE)
    sparse <- ledgr:::ledgr_history_lifetime_segments(list(lifetime = sparse_rows), sparse_ids, axis, NULL)
    testthat::expect_identical(sparse$segment_count, rep(2L, 128L))
    testthat::expect_identical(sparse$fact_count, rep(1L, 128L))
    sparse_rows <- rbind(sparse_rows, transform(sparse_rows[1L, , drop = FALSE], effective_from = axis[[4L]], knowledge_time = axis[[5L]],
        assertion = "known_inactive", fact_id = "lifetime-I001-correction"))
    compiled <- ledgr:::ledgr_history_lifetime_segments(list(lifetime = sparse_rows), sparse_ids, axis, NULL)
    testthat::expect_identical(compiled$fact_count[[1L]], 2L)
    testthat::expect_identical(compiled$fact_count[-1L], rep(1L, 127L))
    lagged_intervals <- ledgr_facts_membership_intervals(data.frame(instrument_id = c("AAA", "AAA", "BBB"), effective_from = axis[c(1L,
        4L, 2L)], effective_to = as.POSIXct(c(axis[[4L]], NA, axis[[6L]]), origin = "1970-01-01", tz = "UTC"), knowledge_time = axis[c(2L,
        6L, 3L)], member = c(TRUE, FALSE, TRUE), source = "test", stringsAsFactors = FALSE), universe_id = "U")
    lagged_data <- list(membership_sets = data.frame(universe_id = character(), set_id = character(), effective_from = as.POSIXct(character(),
        tz = "UTC"), knowledge_time = as.POSIXct(character(), tz = "UTC"), complete = logical(), stringsAsFactors = FALSE),
        membership = lagged_intervals$rows)
    lagged_segments <- history_reference_membership_segments(lagged_data, "U", c("AAA", "BBB"), axis, NULL)
    testthat::expect_identical(ledgr:::ledgr_history_membership_segment_counts(lagged_data, "U", c("AAA", "BBB"), axis,
        NULL)$segment_count, lagged_segments$segment_count)
    for (observation_idx in seq_along(axis)) {
        for (knowledge_idx in seq_along(axis)) {
            expected_answer <- ledgr:::ledgr_membership_resolve_prepared(lagged_data, "U", axis[[observation_idx]],
                instruments = c("AAA", "BBB"), knowledge_cutoff = axis[[knowledge_idx]])$rows
            actual_answer <- ledgr:::ledgr_history_segments_query(lagged_segments, observation_idx, axis[[knowledge_idx]],
                1:2)
            testthat::expect_identical(actual_answer$state, history_reference_membership_state(expected_answer$member,
                expected_answer$reason))
            testthat::expect_identical(actual_answer$winner, as.character(expected_answer$evidence_ids))
        }
    }
    two_clock <- ledgr_facts_membership_snapshots(data.frame(effective_from = axis[c(2L, 4L, 6L)], knowledge_time = axis[c(5L,
        4L, 7L)], set_id = c("late-first", "known-second", "last"), members = I(list(c("AAA"), c("BBB"), c("AAA", "BBB"))),
        source = "test", stringsAsFactors = FALSE), universe_id = "U", complete = TRUE)
    two_clock_data <- list(membership_sets = two_clock$headers, membership = two_clock$rows)
    two_clock_segments <- history_reference_membership_segments(two_clock_data, "U", c("AAA", "BBB"), axis, NULL)
    testthat::expect_identical(ledgr:::ledgr_history_membership_segment_counts(two_clock_data, "U", c("AAA", "BBB"),
        axis, NULL)$segment_count, two_clock_segments$segment_count)
    for (observation_idx in seq_along(axis)) {
        for (knowledge_idx in seq_along(axis)) {
            expected_answer <- ledgr:::ledgr_membership_resolve_prepared(two_clock_data, "U", axis[[observation_idx]],
                instruments = c("AAA", "BBB"), knowledge_cutoff = axis[[knowledge_idx]])$rows
            actual_answer <- ledgr:::ledgr_history_segments_query(two_clock_segments, observation_idx, axis[[knowledge_idx]],
                1:2)
            testthat::expect_identical(actual_answer$state, history_reference_membership_state(expected_answer$member,
                expected_answer$reason))
            testthat::expect_identical(actual_answer$winner, as.character(expected_answer$evidence_ids))
            testthat::expect_identical(actual_answer$reason, as.character(expected_answer$reason))
        }
    }
    scaling_n <- 40L
    scaling_axis <- as.POSIXct("2021-01-01", tz = "UTC") + seq_len(scaling_n) * 86400
    scaling_ids <- sprintf("S%02d", seq_len(10L))
    scaling_sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = scaling_axis, knowledge_time = scaling_axis,
        set_id = sprintf("set-%02d", seq_len(scaling_n)), members = I(lapply(seq_len(scaling_n), function(i) {
            scaling_ids[seq_len(1L + i%%length(scaling_ids))]
        })), source = "test", stringsAsFactors = FALSE), universe_id = "SCALE", complete = TRUE)
    scaling_plan <- ledgr:::ledgr_availability_prepared_membership_plan(list(membership_sets = scaling_sets$headers,
        membership = scaling_sets$rows), "SCALE", scaling_ids)
    membership_calls <- new.env(parent = emptyenv())
    membership_calls$n <- 0L
    original_advance_header <- ledgr:::ledgr_membership_advance_prepared_header
    testthat::with_mocked_bindings({
        scaling_resolver <- ledgr:::ledgr_availability_prepared_membership_from_plan(scaling_plan)
        invisible(lapply(scaling_axis, scaling_resolver))
    }, ledgr_membership_advance_prepared_header = function(...) {
        membership_calls$n <- membership_calls$n + 1L
        original_advance_header(...)
    }, .package = "ledgr")
    testthat::expect_identical(membership_calls$n, scaling_n)
    lagged_complete <- ledgr_facts_membership_snapshots(data.frame(effective_from = scaling_axis[c(2L, 6L)], knowledge_time = scaling_axis[c(9L,
        7L)], set_id = c("early-late-known", "late-early-known"), members = I(list(scaling_ids[1:3], scaling_ids[4:6])),
        source = "test", stringsAsFactors = FALSE), universe_id = "SCALE", complete = TRUE)
    lagged_partial <- ledgr_facts_membership_snapshots(data.frame(effective_from = scaling_axis[[8L]], knowledge_time = scaling_axis[[10L]],
        set_id = "partial-addition", members = I(list(scaling_ids[7:8])), source = "test", stringsAsFactors = FALSE),
        universe_id = "SCALE", complete = FALSE)
    lagged_mixed <- list(membership_sets = rbind(lagged_complete$headers, lagged_partial$headers), membership = rbind(lagged_complete$rows,
        lagged_partial$rows))
    lagged_resolver <- attr(ledgr:::ledgr_availability_prepared_membership(lagged_mixed, "SCALE", scaling_ids), "resolve",
        exact = TRUE)
    lagged_cutoffs <- scaling_axis[c(1:12, 12:1, 1:12)]
    for (cutoff in lagged_cutoffs) {
        expected_members <- ledgr:::ledgr_membership_resolve_prepared(lagged_mixed, "SCALE", cutoff, instruments = scaling_ids,
            knowledge_cutoff = cutoff)$rows
        actual_members <- lagged_resolver(as.numeric(cutoff))
        testthat::expect_identical(ifelse(actual_members$known, actual_members$member, NA), expected_members$member)
        testthat::expect_identical(actual_members$winner, expected_members$evidence_ids)
    }
    incomplete_sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = scaling_axis, knowledge_time = scaling_axis,
        set_id = sprintf("partial-%02d", seq_len(scaling_n)), members = I(lapply(seq_len(scaling_n), function(i) {
            scaling_ids[[1L + i%%length(scaling_ids)]]
        })), source = "test", stringsAsFactors = FALSE), universe_id = "SCALE", complete = FALSE)
    incomplete_data <- list(membership_sets = incomplete_sets$headers, membership = incomplete_sets$rows)
    advances <- 0L
    original_advance <- ledgr:::ledgr_membership_advance_prepared_header
    testthat::with_mocked_bindings({
        incomplete_resolver <- ledgr:::ledgr_availability_prepared_membership(incomplete_data, "SCALE", scaling_ids)
        for (cutoff in scaling_axis) {
            expected_members <- ledgr:::ledgr_membership_resolve_prepared(incomplete_data, "SCALE", cutoff, instruments = scaling_ids,
                knowledge_cutoff = cutoff)$rows
            actual_members <- attr(incomplete_resolver, "resolve", exact = TRUE)(as.numeric(cutoff))
            testthat::expect_identical(ifelse(actual_members$known, actual_members$member, NA), expected_members$member)
            testthat::expect_identical(actual_members$winner, expected_members$evidence_ids)
        }
    }, ledgr_membership_advance_prepared_header = function(...) {
        advances <<- advances + 1L
        original_advance(...)
    }, .package = "ledgr")
    testthat::expect_identical(advances, scaling_n)
    path_dates <- as.Date("2022-01-03") + 0:3
    path_sessions <- ledgr_facts_sessions(data.frame(session_date = path_dates, status = "open", session_open = "09:30:00",
        session_close = "16:00:00", knowledge_time = as.POSIXct(path_dates, tz = "UTC") - 1, stringsAsFactors = FALSE),
        venue_id = "XNYS")
    path_axis <- path_sessions$rows$session_close
    path_lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "AAA", "BBB"), effective_from = path_axis[c(1L,
        4L, 1L)], effective_to = as.POSIXct(c(path_axis[[4L]], NA, NA), origin = "1970-01-01", tz = "UTC"), knowledge_time = path_axis[c(1L,
        4L, 1L)], assertion = c("known_active", "known_inactive", "known_active"), terminal_event = NA_character_,
        source = "test", stringsAsFactors = FALSE))
    path_rows <- rbind(data.frame(instrument_id = "AAA", ts_utc = path_axis[c(1L, 3L)]), data.frame(instrument_id = "BBB",
        ts_utc = path_axis))
    path_rows$open <- path_rows$high <- path_rows$low <- path_rows$close <- seq_len(nrow(path_rows)) + 100
    path_rows$volume <- 1000
    path_snapshot <- ledgr_snapshot_from_df(path_rows, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
        facts = ledgr_facts(path_sessions, path_lifetime), price_basis = "split_adjusted")
    withr::defer(ledgr_snapshot_close(path_snapshot))
    path_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), path_snapshot, function(ctx, params) ctx$hold(),
        universe = c("AAA", "BBB"), cost_model = ledgr_cost_zero())
    testthat::expect_false(exists("ledgr_precompute_fetch_bars", envir = asNamespace("ledgr"), inherits = FALSE))
    path_substrate <- ledgr:::ledgr_history_substrate_for_experiment(path_experiment)
    testthat::expect_identical(unname(path_substrate$bars$observed[1L, ]), c(TRUE, FALSE, TRUE, FALSE))
    path_axis <- path_substrate$axis
    path_expected <- vapply(seq_along(path_axis), function(col) {
        ledgr:::ledgr_history_substrate_expected_at(path_substrate, path_axis[[col]], col, 1L)[1L, 1L]
    }, logical(1))
    path_observed <- unname(path_substrate$bars$observed[1L, ])
    testthat::expect_identical(path_expected, c(TRUE, TRUE, TRUE, FALSE))
    testthat::expect_identical(path_expected & !path_observed, c(FALSE, TRUE, FALSE, FALSE))
    testthat::expect_false(any(!path_expected & path_observed))
  })
  local({
    repository <- ledgr_test_source_root()
    runner <- paste(readLines(file.path(repository, "R", "backtest-runner.R")), collapse = "\n")
    sweep <- paste(readLines(file.path(repository, "R", "sweep.R")), collapse = "\n")
    envelope <- as.list(body(ledgr:::ledgr_fold_envelope_plain))[-1L]
    closure_name <- function(s) {
        if (is.call(s) && identical(s[[1L]], as.name("<-")) && is.name(s[[2L]]) && is.call(s[[3L]]) && identical(s[[3L]][[1L]],
            as.name("function"))) {
            as.character(s[[2L]])
        }
        else {
            NA_character_
        }
    }
    closures <- vapply(envelope, closure_name, character(1))
    entry <- envelope[is.na(closures)]
    calls_of <- function(stmts, name) {
        sum(vapply(stmts, function(s) sum(all.names(s) == name), integer(1)))
    }
    testthat::expect_identical(calls_of(envelope, "ledgr_history_substrate_fold_reader"), 1L)
    testthat::expect_identical(calls_of(entry, "ledgr_history_substrate_fold_reader"), 1L)
    stage_text <- function(name) {
        paste(deparse(envelope[[which(closures == name)]][[3L]]), collapse = "\n")
    }
    stages <- c("pulse_context", "p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "settle", "e_advance",
        "run_loop")
    for (stage in stages) {
        used <- all.names(envelope[[which(closures == stage)]][[3L]])
        testthat::expect_false(any(c("substrate", "history_substrate") %in% used), info = stage)
        testthat::expect_false(any(c("ledgr_history_substrate_fold_reader", "ledgr_history_substrate_bar_frame", "ledgr_history_substrate_bar_packet") %in%
            used), info = stage)
    }
    testthat::expect_match(stage_text("p1_value"), "close <- bars$close[, col]", fixed = TRUE)
    testthat::expect_match(stage_text("pulse_context"), "bars$open[r, col]", fixed = TRUE)
    testthat::expect_match(stage_text("pulse_context"), "history_reader$view(i)", fixed = TRUE)
    testthat::expect_match(stage_text("p3_plan"), "bars$open[, next_col]", fixed = TRUE)
    testthat::expect_match(runner, "ledgr_availability_provider_from_substrate", fixed = TRUE)
    testthat::expect_no_match(runner, "raw_bars_by_id", fixed = TRUE)
    testthat::expect_match(sweep, "ledgr_sweep_stage_history_tasks", fixed = TRUE)
    inspection <- paste(deparse(ledgr:::ledgr_pulse_inspection), collapse = "\n")
    testthat::expect_length(gregexpr("ledgr_execute_fold(", inspection, fixed = TRUE)[[1L]], 1L)
    for (reader in c("ledgr_history_substrate_bar_packet", "ledgr_history_substrate_fold_reader", "ledgr_history_substrate_bar_frame",
        "history_reader", "ledgr_history_read(", "ledgr_fold_stage_")) {
        testthat::expect_false(grepl(reader, inspection, fixed = TRUE), info = reader)
    }
  })
})

# ledgr-test-profile: review
testthat::test_that("facts without a knowledge time are refused before any side effect", {
  ledgr_test_claim("LCL-0326", block = "LTB-0336", rule = "contract-context-pulse-data", kind = "negative")
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  axis <- utc(days)
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = axis, close = 10 + seq_along(axis)), data.frame(instrument_id = "BBB",
      ts_utc = axis, close = 20 + seq_along(axis)))
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- ledgr_facts_sessions(data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
      "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)), venue_id = "V", knowledge = "assume_effective")
  members <- data.frame(effective_from = utc(days[[1L]] - 1), source = "t")
  members$knowledge_time <- members$effective_from
  members$members <- I(list(c("AAA", "BBB")))
  known_members <- ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)
  unknown <- list(trading_status = ledgr_facts_trading_status(data.frame(instrument_id = "BBB", effective_from = axis[[3L]],
      status = "halted", source = "t")), lifetime = ledgr_facts_lifetime(data.frame(instrument_id = "BBB", effective_from = axis[[4L]],
      assertion = "known_inactive", source = "t")), membership = ledgr_facts_membership_intervals(data.frame(instrument_id = c("AAA",
      "BBB"), effective_from = axis[[1L]] - 86400, knowledge_time = c(axis[[1L]] - 86400, NA), member = TRUE, source = "t"),
      universe_id = "u"))
  for (family in names(unknown)) {
      testthat::expect_true(anyNA(unknown[[family]]$rows$knowledge_time), info = family)
      facts <- if (identical(family, "membership")) {
          ledgr_facts(sessions, unknown[[family]])
      }
      else {
          ledgr_facts(sessions, known_members, unknown[[family]])
      }
      snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "BBB")), db_path = tempfile(fileext = ".duckdb"),
          facts = facts, price_basis = "split_adjusted")
      exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr_universe_members("u"),
          features = ledgr_feature_map(fast = ledgr_ind_sma(2)), valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
          opening = ledgr_opening(cash = 1000))
      con <- ledgr:::get_connection(snapshot)
      written <- function() {
          vapply(c("runs", "ledger_events", "sweeps", "walk_forward_sessions"), function(table) {
              as.numeric(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n)
          }, numeric(1))
      }
      before <- written()
      refused <- function(expr, entry) {
          condition <- tryCatch({
              force(expr)
              NULL
          }, error = function(e) e)
          testthat::expect_s3_class(condition, "ledgr_fact_knowledge_missing")
          ledgr_test_expect_refusal("preparation-identities", paste0("knowledge_", family), stop(condition))
          testthat::expect_identical(names(condition$missing_knowledge), family, info = paste(family, entry))
          testthat::expect_identical(written(), before, info = paste(family, entry))
      }
      grid <- ledgr_grid_named(candidate_1 = list(strategy = list(x = 1)))
      refused(ledgr_run(exp, run_id = paste0("na-", family)), "run")
      refused(ledgr_sweep(exp, grid), "sweep")
      refused(ledgr_precompute_features(exp, grid), "precompute")
      folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(days[[1L]], days[[3L]], days[[4L]], days[[6L]], fold_seq = 1L)),
          constructor = list(type_id = "explicit"))
      refused(ledgr_walk_forward(exp, grid, folds, selection_rule = ledgr_rule_argmax("annualized_return")), "walk-forward")
      refused(ledgr_pulse_snapshot(exp, ts_utc = axis[[5L]]), "inspection")
      ledgr_snapshot_close(snapshot)
  }
})

# ledgr-test-profile: review
testthat::test_that("every membership shape is counted canonically", {
  ledgr_test_claim("LCL-0327", block = "LTB-0337", rule = "contract-context-pulse-data", kind = "reference")
  axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:3) * 86400
  at <- c(axis[[1L]], axis[[2L]] - 3600, axis[[2L]])
  sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = at, knowledge_time = at, set_id = c("s", "v",
      "x"), members = I(list("AAA", "AAA", "BBB")), source = "literal", stringsAsFactors = FALSE), universe_id = "U",
      complete = c(FALSE, TRUE, TRUE))
  data <- list(membership_sets = sets$headers, membership = sets$rows)
  counted <- ledgr:::ledgr_history_membership_segment_counts(data, "U", c("AAA", "BBB"), axis, NULL)
  testthat::expect_identical(counted$fact_count, c(5L, 4L))
  testthat::expect_identical(counted$segment_count, c(4L, 3L))
  frozen <- history_reference_membership_segments(data, "U", c("AAA", "BBB"), axis, NULL)
  testthat::expect_identical(as.integer(frozen$segment_count), c(3L, 2L))
  testthat::expect_identical(history_reference_membership_segments(data, "U", c("AAA", "BBB"), axis, 3L)$segment_count,
      c(3L, 2L))
  testthat::expect_error(ledgr:::ledgr_history_membership_segment_counts(data, "U", c("AAA", "BBB"), axis, 3L), "History segment limit exceeded for instrument `AAA`, family `membership`: 4 segments for 5 facts (ratio 0.800; limit 3).",
      fixed = TRUE, class = "ledgr_history_segment_limit_exceeded")
  canonical_counts <- function(data, ids, axis) {
      known <- c(as.numeric(data$membership_sets$knowledge_time), as.numeric(data$membership$knowledge_time[is.na(data$membership$set_id)]))
      epochs <- sort(unique(known[is.finite(known)]))
      answers <- function(cutoff) {
          vapply(seq_along(axis), function(b) {
              rows <- ledgr:::ledgr_membership_resolve_prepared(data, "U", axis[[b]], instruments = ids, knowledge_cutoff = as.POSIXct(cutoff,
                  origin = "1970-01-01", tz = "UTC"))$rows
              paste(rows$member, rows$reason, rows$evidence_ids)
          }, character(length(ids)))
      }
      previous <- answers(-Inf)
      counts <- rep(1L, length(ids))
      for (epoch in epochs) {
          current <- answers(epoch)
          changed <- current != previous
          continues <- cbind(FALSE, changed[, -1L, drop = FALSE] & changed[, -ncol(changed), drop = FALSE] & current[,
              -1L, drop = FALSE] == current[, -ncol(current), drop = FALSE])
          counts <- counts + as.integer(rowSums(changed & !continues))
          previous <- current
      }
      counts
  }
  testthat::expect_identical(canonical_counts(data, c("AAA", "BBB"), axis), c(4L, 3L))
  tie_axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:5) * 86400
  tie_at <- as.POSIXct("2021-03-04 20:00:00", tz = "UTC")
  tie_ids <- sprintf("I%d", 1:5)
  tie_sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = c(tie_at, tie_at), knowledge_time = c(tie_at,
      tie_at), set_id = c("x", "z"), members = I(list("I1", tie_ids)), source = c("src_x", "src_z"), stringsAsFactors = FALSE),
      universe_id = "U", complete = c(TRUE, FALSE))
  tie <- list(membership_sets = tie_sets$headers, membership = tie_sets$rows)
  tie_counted <- ledgr:::ledgr_history_membership_segment_counts(tie, "U", tie_ids, tie_axis, NULL)
  testthat::expect_identical(tie_counted$fact_count, c(4L, 3L, 3L, 3L, 3L))
  testthat::expect_identical(tie_counted$segment_count, rep(2L, 5L))
  testthat::expect_identical(canonical_counts(tie, tie_ids, tie_axis), rep(2L, 5L))
  testthat::expect_identical(tryCatch(ledgr:::ledgr_history_membership_segment_counts(tie, "U", tie_ids, tie_axis,
      2L)$segment_count, ledgr_history_segment_limit_exceeded = function(e) conditionMessage(e)), rep(2L, 5L))
  bulk_axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:9) * 86400
  bulk_sets <- ledgr_facts_membership_snapshots(data.frame(effective_from = as.POSIXct(c("2021-03-02 21:00:00", "2021-03-05 22:00:00",
      "2021-03-06 14:30:00", "2021-03-08 21:00:00"), tz = "UTC"), knowledge_time = as.POSIXct("2021-03-09 21:00:00",
      tz = "UTC"), set_id = c("s1", "s2", "s3", "s4"), members = I(list("AAA", "BBB", "AAA", "BBB")), source = "literal",
      stringsAsFactors = FALSE), universe_id = "U", complete = TRUE)
  bulk <- list(membership_sets = bulk_sets$headers, membership = bulk_sets$rows)
  bulk_ids <- c("AAA", "BBB")
  bulk_counted <- ledgr:::ledgr_history_membership_segment_counts(bulk, "U", bulk_ids, bulk_axis, NULL)
  testthat::expect_identical(bulk_counted$fact_count, c(6L, 6L))
  testthat::expect_identical(bulk_counted$segment_count, c(4L, 4L))
  testthat::expect_identical(canonical_counts(bulk, bulk_ids, bulk_axis), c(4L, 4L))
  testthat::expect_identical(tryCatch(ledgr:::ledgr_history_membership_segment_counts(bulk, "U", bulk_ids, bulk_axis,
      4L)$segment_count, ledgr_history_segment_limit_exceeded = function(e) conditionMessage(e)), c(4L, 4L))
  testthat::expect_error(ledgr:::ledgr_history_membership_segment_counts(bulk, "U", bulk_ids, bulk_axis, 3L), "History segment limit exceeded for instrument `AAA`, family `membership`: 4 segments for 6 facts (ratio 0.667; limit 3).",
      fixed = TRUE, class = "ledgr_history_segment_limit_exceeded")
  set.seed(24L)
  axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:9) * 86400
  ids <- sprintf("I%d", 1:5)
  clock <- function(n) {
      axis[sample.int(length(axis), n, replace = TRUE)] + sample(c(0, -1, -2, -6.5, 1) * 3600, n, replace = TRUE)
  }
  draw <- function(build) {
      for (attempt in 1:50) {
          out <- tryCatch(build(), ledgr_invalid_args = function(e) NULL)
          if (!is.null(out)) {
              return(out)
          }
      }
      stop("no valid random family in 50 draws")
  }
  headers_family <- function(lag) {
      sets <- draw(function() {
          n <- sample(2:6, 1L)
          from <- clock(n)
          ledgr_facts_membership_snapshots(data.frame(effective_from = from, knowledge_time = from + if (lag)
              sample(c(0, 1, 3) * 3600 * 24, n, replace = TRUE)
          else 0, set_id = sprintf("s%d", seq_len(n)), members = I(lapply(seq_len(n), function(k) sample(ids, sample(1:4,
              1L)))), source = "random", stringsAsFactors = FALSE), universe_id = "U", complete = stats::runif(n) <
              0.5)
      })
      list(membership_sets = sets$headers, membership = sets$rows)
  }
  intervals_family <- function(lag) {
      rows <- draw(function() {
          n <- sample(2:6, 1L)
          from <- clock(n)
          ledgr_facts_membership_intervals(data.frame(instrument_id = sample(ids, n, replace = TRUE), effective_from = from,
              effective_to = as.POSIXct(from + sample(c(NA, 1, 2, 4), n, replace = TRUE) * 86400, origin = "1970-01-01",
                  tz = "UTC"), knowledge_time = from + if (lag)
                  sample(c(0, 1, 2) * 86400, n, replace = TRUE)
              else 0, member = sample(c(TRUE, FALSE), n, replace = TRUE), source = "random", stringsAsFactors = FALSE),
              universe_id = "U")$rows
      })
      empty <- data.frame(universe_id = character(), set_id = character(), effective_from = as.POSIXct(character(),
          tz = "UTC"), knowledge_time = as.POSIXct(character(), tz = "UTC"), complete = logical(), stringsAsFactors = FALSE)
      list(membership_sets = empty, membership = rows)
  }
  undercounted <- 0L
  checked <- 0L
  for (round in 1:12) {
      for (build in list(function() headers_family(FALSE), function() intervals_family(FALSE), function() headers_family(TRUE),
          function() intervals_family(TRUE))) {
          data <- build()
          counted <- ledgr:::ledgr_history_membership_segment_counts(data, "U", ids, axis, NULL)
          testthat::expect_identical(counted$segment_count, canonical_counts(data, ids, axis))
          frozen <- history_reference_membership_segments(data, "U", ids, axis, NULL)$segment_count
          undercounted <- undercounted + any(frozen < counted$segment_count)
          testthat::expect_false(any(frozen > counted$segment_count))
          checked <- checked + 1L
      }
  }
  testthat::expect_identical(checked, 48L)
  testthat::expect_gt(undercounted, 0L)
  local({
    set.seed(22L)
    axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (0:11) * 86400
    n_axis <- length(axis)
    ids <- sprintf("I%d", 1:6)
    clock <- function(n) {
        k <- sample.int(n_axis + 2L, n, replace = TRUE)
        as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + (k - 2L) * 86400 + sample(c(0, 0, -6.5 * 3600, 3600), n, replace = TRUE)
    }
    draw <- function(build) {
        for (attempt in 1:50) {
            out <- tryCatch(build(), ledgr_invalid_args = function(e) NULL)
            if (!is.null(out)) {
                return(out)
            }
        }
        stop("no valid random family in 50 draws")
    }
    empty_headers <- data.frame(universe_id = character(), set_id = character(), effective_from = as.POSIXct(character(),
        tz = "UTC"), knowledge_time = as.POSIXct(character(), tz = "UTC"), complete = logical(), stringsAsFactors = FALSE)
    status_family <- function(sparse) {
        draw(function() {
            n <- if (sparse)
                4L
            else sample(3:9, 1L)
            from <- clock(n)
            ledgr_facts_trading_status(data.frame(instrument_id = if (sparse)
                sample(ids, n)
            else sample(ids, n, replace = TRUE), effective_from = from, effective_to = as.POSIXct(from + sample(c(NA,
                1, 3, 5), n, replace = TRUE) * 86400, origin = "1970-01-01", tz = "UTC"), knowledge_time = from + sample(c(-1,
                0, 2), n, replace = TRUE) * 86400, status = sample(c("active", "halted", "quotation_only"), n, replace = TRUE),
                source = sample(c("a", "b"), n, replace = TRUE), precedence = sample(0:2, n, replace = TRUE), stringsAsFactors = FALSE))$rows
        })
    }
    refusal <- function(expr) {
        tryCatch({
            force(expr)
            NULL
        }, ledgr_history_segment_limit_exceeded = function(e) {
            list(class = class(e), message = conditionMessage(e), fields = e[c("instrument_id", "family", "fact_count",
                "segment_count", "segment_ratio", "segment_limit")])
        })
    }
    canonical_status_counts <- function(rows, ids, axis) {
      lineage <- ledgr:::ledgr_status_lineage(rows)
      from <- as.numeric(rows$effective_from)
      until <- as.numeric(rows$effective_to)
      until[is.na(until)] <- Inf
      known <- as.numeric(rows$knowledge_time)
      answers <- function(cutoff) vapply(as.numeric(axis), function(observation) {
        vapply(ids, function(id) {
          applicable <- which(rows$instrument_id == id & known <= cutoff & from <= observation & observation < until)
          if (!length(applicable)) return("unknown||status_unknown")
          answer <- ledgr:::ledgr_history_status_resolve_applicable(applicable, as.character(rows$status),
            as.integer(rows$precedence), as.character(rows$fact_id), lineage)
          paste(answer$state, answer$winner, answer$reason, sep = "|")
        }, character(1))
      }, character(length(ids)))
      previous <- answers(-Inf)
      counts <- rep(1L, length(ids))
      for (epoch in sort(unique(known[is.finite(known)]))) {
        current <- answers(epoch)
        changed <- current != previous
        continues <- cbind(FALSE, changed[, -1L, drop = FALSE] & changed[, -ncol(changed), drop = FALSE] &
          current[, -1L, drop = FALSE] == current[, -ncol(current), drop = FALSE])
        counts <- counts + as.integer(rowSums(changed & !continues))
        previous <- current
      }
      counts
    }

    for (round in 1:24) for (sparse in c(TRUE, FALSE)) {
      rows <- status_family(sparse)
      expected <- canonical_status_counts(rows, ids, axis)
      counted <- ledgr:::ledgr_history_status_segment_counts(list(status = rows), ids, axis, TRUE, NULL)
      testthat::expect_identical(counted$segment_count, expected, info = "contract-context-pulse-data: canonical status counts")
      fact_count <- vapply(ids, function(id) as.integer(sum(rows$instrument_id == id)), integer(1))
      testthat::expect_identical(counted$fact_count, unname(fact_count))
      limit <- max(expected) - 1L
      refused <- refusal(ledgr:::ledgr_history_status_segment_counts(list(status = rows), ids, axis, TRUE, limit))
      first <- which(expected > limit)[[1L]]
      testthat::expect_identical(refused$fields$instrument_id, ids[[first]])
      testthat::expect_identical(refused$fields$segment_count, expected[[first]])
      testthat::expect_identical(refused$fields$segment_limit, as.integer(limit))
    }
    fixture <- ws41_history_fixture()
    for (limit in 1:3) {
      refused <- refusal(ws41_history_fixture(segment_limit = limit))
      testthat::expect_identical(refused$fields$family, c("membership", "membership", "lifetime")[[limit]])
      testthat::expect_identical(refused$fields$instrument_id, "AAA")
      testthat::expect_identical(refused$fields$segment_count, c(3L, 3L, 4L)[[limit]])
    }
    testthat::expect_no_error(ws41_history_fixture(segment_limit = 4L))
    status_rows <- function(instruments, at) {
        ledgr_facts_trading_status(data.frame(instrument_id = instruments, effective_from = axis[at], effective_to = axis[at +
            1L], knowledge_time = axis[at], status = "halted", source = "literal", stringsAsFactors = FALSE))$rows
    }
    one_fact <- ledgr:::ledgr_history_status_segment_counts(list(status = status_rows("I1", 3L)), ids[1:2], axis, TRUE,
        NULL)
    testthat::expect_identical(one_fact$fact_count, c(1L, 0L))
    testthat::expect_identical(one_fact$segment_count, c(2L, 1L))
    testthat::expect_identical(one_fact$limit, c(16L, 16L))
    multi_fact <- ledgr:::ledgr_history_status_segment_counts(list(status = status_rows(c("I1", rep("I2", 5L)), c(3L,
        1L, 3L, 5L, 7L, 9L))), ids[1:2], axis, TRUE, NULL)
    testthat::expect_identical(multi_fact$fact_count, c(1L, 5L))
    testthat::expect_identical(multi_fact$segment_count, c(2L, 6L))
    testthat::expect_identical(multi_fact$limit, c(16L, 20L))
    testthat::expect_error(ledgr:::ledgr_history_status_segment_counts(list(status = status_rows(c("I1", rep("I2",
        5L)), c(3L, 1L, 3L, 5L, 7L, 9L))), ids[1:2], axis, TRUE, 5L), "History segment limit exceeded for instrument `I2`, family `trading_status`: 6 segments for 5 facts (ratio 1.200; limit 5).",
        fixed = TRUE, class = "ledgr_history_segment_limit_exceeded")
  })
})

# ledgr-test-profile: review
testthat::test_that("strict feature matrices survive every execution route", {
  ledgr_test_claim("LCL-0073", block = "LTB-0073", rule = "contract-context-feature-resolution", kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "marks_from_close", "reused_lookup", "targets_wrong_refusal"))
  snapshot <- availability_strict_matrix_fixture()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  opening <- ledgr_opening(cash = 1e+05, positions = c(AAA = 1), cost_basis = c(AAA = 10))
  concrete <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = ledgr_ind_sma(2)),
      opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(), history_policy = availability_strict_policy())
  parameterized <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n"))),
      opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(), history_policy = availability_strict_policy())
  grid <- ledgr_grid_named(two = list(feature = list(n = 2L), strategy = list(window = 2L)), three = list(feature = list(n = 3L),
      strategy = list(window = 3L)))
  direct_cold <- availability_strict_capture(ledgr_run(concrete, params = list(window = 2L), run_id = "strict-direct-cold"))
  on.exit(close(direct_cold$value), add = TRUE)
  direct_warm <- availability_strict_capture(ledgr_run(concrete, params = list(window = 2L), run_id = "strict-direct-warm"))
  on.exit(close(direct_warm$value), add = TRUE)
  testthat::expect_identical(direct_warm$value$config$config_hash, direct_cold$value$config$config_hash)
  one <- ledgr_sweep(concrete, ledgr_grid_named(one = list(strategy = list(window = 2L))), stop_on_error = TRUE)
  sequential <- ledgr_sweep(parameterized, grid, stop_on_error = TRUE)
  parallel <- NULL
  if (requireNamespace("mirai", quietly = TRUE) && !ledgr_test_in_coverage()) {
      parallel <- ledgr_sweep(parameterized, grid, workers = 2L, stop_on_error = TRUE)
  }
  substrate <- ledgr_test_config_substrate(direct_cold$value$config)
  partial <- availability_strict_capture(ledgr:::ledgr_run_fold(direct_cold$value$config, run_id = "strict-resume",
      control = list(max_pulses = 3L), history_substrate = substrate))
  resumed <- availability_strict_capture(ledgr_run_config(direct_cold$value$config, run_id = "strict-resume", history_substrate = substrate))
  resume_messages <- c(partial$messages, resumed$messages)
  observed <- list(direct_cold = direct_cold$messages, direct_warm = direct_warm$messages, one_candidate_sequential = availability_strict_sweep_messages(one),
      multi_candidate_sequential = availability_strict_sweep_messages(sequential), interrupted_resume = resume_messages)
  if (!is.null(parallel)) {
      observed$multi_candidate_parallel <- availability_strict_sweep_messages(parallel)
  }
  expected_windows <- list(direct_cold = 2L, direct_warm = 2L, one_candidate_sequential = 2L, multi_candidate_sequential = c(2L,
      3L), interrupted_resume = 2L, multi_candidate_parallel = c(2L, 3L))
  for (route in names(observed)) {
      actual <- availability_strict_matrix(observed[[route]])
      rownames(actual) <- NULL
      expected <- do.call(rbind, lapply(expected_windows[[route]], availability_strict_expected))
      if (identical(route, "interrupted_resume")) {
          full <- availability_strict_expected(2L)
          expected <- rbind(full[seq_len(3L), , drop = FALSE], full)
          expected <- expected[order(expected$window, expected$ts_utc), , drop = FALSE]
      }
      rownames(expected) <- NULL
      testthat::expect_identical(actual[, c("window", "ts_utc")], expected[, c("window", "ts_utc")], info = paste(route,
          "keeps the expected-session pulse and window identity"))
      testthat::expect_identical(unname(is.na(as.matrix(actual[, c("AAA", "BBB")]))), unname(is.na(as.matrix(expected[,
          c("AAA", "BBB")]))), info = paste(route, "keeps warmup, gap, recovery and late-start NA positions"))
      testthat::expect_equal(actual[, c("AAA", "BBB")], expected[, c("AAA", "BBB")], tolerance = 1e-12, info = paste(route,
          "keeps finite strict-window values"))
  }
  carried <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n"))),
      opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  carried_sweep <- ledgr_sweep(carried, grid, stop_on_error = TRUE)
  carried_concrete <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = ledgr_ind_sma(2)),
      opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  carried_direct <- availability_strict_capture(ledgr_run(carried_concrete, params = list(window = 2L), run_id = "strict-default-carry"))
  on.exit(close(carried_direct$value), add = TRUE)
  carried_expected <- rbind(availability_carry_expected(2L), availability_carry_expected(3L))
  rownames(carried_expected) <- NULL
  testthat::expect_equal(availability_strict_matrix(availability_strict_sweep_messages(carried_sweep)), carried_expected,
      tolerance = 1e-12)
  testthat::expect_equal(availability_strict_matrix(carried_direct$messages), availability_carry_expected(2L), tolerance = 1e-12)
  equity <- ledgr_results(direct_cold$value, "equity")
  missing_pulse <- format(as.POSIXct(equity$ts_utc, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") == "2020-01-04T16:00:00Z"
  testthat::expect_identical(sum(missing_pulse), 1L)
  testthat::expect_true(is.finite(equity$positions_value[missing_pulse]))
  direct_matrix <- availability_strict_matrix(direct_cold$messages)
  testthat::expect_true(is.na(direct_matrix$AAA[direct_matrix$ts_utc == "2020-01-04T16:00:00Z"]))
  defs <- ledgr:::ledgr_resolve_feature_candidates(parameterized, grid, stop_on_error = TRUE)
  testthat::expect_identical(vapply(defs$candidates, function(x) x$feature_defs[[1L]]$gap_contract, character(1)),
      c("strict_window", "strict_window"))
  testthat::expect_identical(defs$candidate_features$feature_ids, list("sma_2", "sma_3"))
  article <- readLines(testthat::test_path("..", "..", "vignettes", "missing-data-and-sessions.qmd"), warn = FALSE)
  table_start <- match("<!-- strict-gap-table:start -->", article)
  table_end <- match("<!-- strict-gap-table:end -->", article)
  testthat::expect_true(!is.na(table_start) && !is.na(table_end))
  table_lines <- article[(table_start + 1L):(table_end - 1L)]
  table_lines <- table_lines[grepl("^\\| 2020-[0-9]{2}-[0-9]{2} \\|", table_lines)]
  cells <- lapply(table_lines, function(line) {
      trimws(strsplit(sub("^\\||\\|$", "", line), "|", fixed = TRUE)[[1L]])
  })
  documented <- as.data.frame(do.call(rbind, cells), stringsAsFactors = FALSE)
  names(documented) <- c("date", "session", "AAA_bar", "AAA", "BBB_bar", "BBB", "meaning")
  testthat::expect_identical(documented$date, format(as.Date("2020-01-01") + 0:6, "%Y-%m-%d"))
  testthat::expect_identical(documented$session, c("open", "open", "closed", "open", "open", "open", "open"))
  testthat::expect_identical(documented$AAA_bar, c("10", "12", "no pulse", "missing", "14", "16", "18"))
  testthat::expect_identical(documented$BBB_bar, c("absent", "absent", "no pulse", "absent", "20", "22", "24"))
  open_rows <- documented$session == "open"
  value <- function(x) {
      out <- suppressWarnings(as.numeric(x))
      out[x == "NA"] <- NA_real_
      out
  }
  expected_two <- availability_strict_expected(2L)
  testthat::expect_identical(documented$date[open_rows], substr(expected_two$ts_utc, 1L, 10L))
  testthat::expect_equal(value(documented$AAA[open_rows]), expected_two$AAA)
  testthat::expect_equal(value(documented$BBB[open_rows]), expected_two$BBB)
})

# ledgr-test-profile: review
testthat::test_that("public TTR SMA shares the strict-window contract", {
  ledgr_test_claim("LCL-0074", block = "LTB-0074", rule = "contract-context-feature-resolution", kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append", "feat_value_perturbed", "marks_from_close", "reused_lookup", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("TTR")
  snapshot <- availability_strict_matrix_fixture()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  opening <- ledgr_opening(cash = 1e+05, positions = c(AAA = 1), cost_basis = c(AAA = 10))
  ttr_sma <- ledgr_ind_ttr("SMA", input = "close", n = 2L)
  custom_sma <- ledgr_indicator("custom_sma_2", function(window) mean(window$close), requires_bars = 2L, gap_contract = "strict_window")
  indicators <- list(built_in = ledgr_ind_sma(2L), public_ttr = ttr_sma, custom = custom_sma)
  testthat::expect_identical(vapply(indicators, `[[`, character(1), "gap_contract"), c(built_in = "strict_window",
      public_ttr = "strict_window", custom = "strict_window"))
  dense_ttr <- ttr_sma
  dense_ttr$gap_contract <- NULL
  testthat::expect_identical(ledgr_indicator_fingerprint(ttr_sma), ledgr_indicator_fingerprint(dense_ttr))
  dense_bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, close = c(10, 12, 14, 16))
  testthat::expect_identical(ws43_bars_feature_values(dense_bars, ttr_sma), ws43_bars_feature_values(dense_bars,
      dense_ttr))
  catalogue_cases <- list(certified = list("SMA", "close", NULL, list(n = 2L), 2L, "bounded"), history_dependent_ema = list("EMA",
      "close", NULL, list(n = 2L), 2L, "history_dependent"), history_dependent_rsi = list("RSI", "close", NULL, list(n = 2L),
      3L, "history_dependent"), wrong_input = list("SMA", "hl", NULL, list(n = 2L), 2L, NA_character_), selected_output = list("SMA",
      "close", "value", list(n = 2L), 2L, NA_character_), extra_argument = list("SMA", "close", NULL, list(n = 2L,
      extra = TRUE), 2L, NA_character_), wrong_requires = list("SMA", "close", NULL, list(n = 2L), 3L, NA_character_))
  for (case in catalogue_cases) {
      row <- do.call(ledgr:::ledgr_ttr_catalogue_row, stats::setNames(case[1:5], c("ttr_fn", "input", "output", "args",
          "requires_bars")))
      actual <- if (is.null(row))
          NA_character_
      else row$history_class[[1L]]
      testthat::expect_identical(actual, case[[6L]])
  }
  testthat::expect_null(ledgr_ind_ttr("EMA", input = "close", n = 2L)$gap_contract)
  testthat::expect_null(ledgr_ind_ttr("RSI", input = "close", n = 2L)$gap_contract)
  bbands_bundle <- ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 2L)
  testthat::expect_s3_class(bbands_bundle, "ledgr_indicator_bundle")
  testthat::expect_true(all(vapply(ledgr:::ledgr_indicator_bundle_indicators(bbands_bundle), function(indicator) identical(indicator$gap_contract,
      "strict_window"), logical(1))))
  root <- ledgr_test_source_root()
  if (ledgr_test_design_source_context(root)) {
      contract_text <- paste(readLines(file.path(root, "inst", "design", "contracts.md"), warn = FALSE), collapse = "\n")
      testthat::expect_match(contract_text, "A history-dependent definition runs once per contiguous segment", fixed = TRUE)
      testthat::expect_match(contract_text, "Return- and volatility-family catalogue rows never consume a carried",
          fixed = TRUE)
  }
  indicator_article <- readLines(testthat::test_path("..", "..", "vignettes", "indicators.qmd"), warn = FALSE)
  support_start <- match("<!-- strict-gap-support:start -->", indicator_article)
  support_end <- match("<!-- strict-gap-support:end -->", indicator_article)
  testthat::expect_true(!is.na(support_start) && !is.na(support_end))
  support_lines <- indicator_article[(support_start + 1L):(support_end - 1L)]
  support_lines <- support_lines[grepl("^\\| ", support_lines) & !grepl("^\\| ---", support_lines)]
  support_cells <- lapply(support_lines[-1L], function(line) {
      trimws(strsplit(sub("^\\||\\|$", "", line), "|", fixed = TRUE)[[1L]])
  })
  documented_class <- stats::setNames(vapply(support_cells, `[[`, character(1), 3L), vapply(support_cells, `[[`,
      character(1), 1L))
  class_of <- function(indicators) {
      classes <- unique(vapply(indicators, `[[`, character(1), "history_class"))
      if (length(classes) == 1L)
          classes
      else "per catalogue row"
  }
  forms <- list(`Built-in SMA, EMA, RSI or returns` = list(ledgr_ind_sma(2L), ledgr_ind_ema(2L), ledgr_ind_rsi(2L),
      ledgr_ind_returns(2L)), `Registered TTR form` = list(ttr_sma, ledgr_ind_ttr("EMA", input = "close", n = 2L),
      ledgr_ind_ttr("RSI", input = "close", n = 2L, maType = "SMA")), `TTR output bundle` = c(ledgr:::ledgr_indicator_bundle_indicators(bbands_bundle),
      ledgr:::ledgr_indicator_bundle_indicators(ledgr_ind_ttr_outputs("MACD", input = "close", nFast = 2L, nSlow = 3L,
          nSig = 2L))), `Custom bounded declaration` = list(custom_sma), `Undeclared custom or unregistered TTR form` = list(ledgr_indicator("undeclared",
      function(window) mean(window$close), requires_bars = 2L), ledgr_ind_ttr("SMA", input = "close", n = 2L, requires_bars = 3L),
      ledgr_ind_ttr("RSI", input = "close", n = 2L, requires_bars = 2L)))
  executable_class <- vapply(forms, function(indicators) {
      admitted <- tryCatch({
          ledgr:::ledgr_availability_validate_features(indicators, "list")
          TRUE
      }, error = function(e) FALSE)
      if (!admitted) {
          return("refused")
      }
      switch(class_of(indicators), bounded = "Supported: bounded", history_dependent = "Supported: history-dependent",
          "Supported: per catalogue row")
  }, character(1))
  testthat::expect_identical(documented_class, executable_class)
  source_messages <- list()
  source_runs <- list()
  for (source in names(indicators)) {
      experiment <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = indicators[[source]]),
          opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
      captured <- availability_strict_capture(ledgr_run(experiment, params = list(window = 2L), run_id = paste0("strict-source-",
          source)))
      on.exit(close(captured$value), add = TRUE)
      source_runs[[source]] <- list(experiment = experiment, backtest = captured$value)
      source_messages[[source]] <- availability_strict_matrix(captured$messages)
      testthat::expect_identical(unname(is.na(as.matrix(source_messages[[source]][, c("AAA", "BBB")]))), unname(is.na(as.matrix(availability_carry_expected(2L)[,
          c("AAA", "BBB")]))))
      testthat::expect_equal(unname(as.matrix(source_messages[[source]][, c("AAA", "BBB")])), unname(as.matrix(availability_carry_expected(2L)[,
          c("AAA", "BBB")])), tolerance = 1e-08)
  }
  testthat::expect_equal(unname(as.matrix(source_messages$public_ttr[, c("AAA", "BBB")])), unname(as.matrix(source_messages$built_in[,
      c("AAA", "BBB")])), tolerance = 1e-08)
  testthat::expect_equal(unname(as.matrix(source_messages$custom[, c("AAA", "BBB")])), unname(as.matrix(source_messages$built_in[,
      c("AAA", "BBB")])), tolerance = 1e-08)
  ttr_experiment <- source_runs$public_ttr$experiment
  ttr_cold <- availability_strict_capture(ledgr_run(ttr_experiment, params = list(window = 2L), run_id = "strict-ttr-cold"))
  on.exit(close(ttr_cold$value), add = TRUE)
  ttr_warm <- availability_strict_capture(ledgr_run(ttr_experiment, params = list(window = 2L), run_id = "strict-ttr-warm"))
  on.exit(close(ttr_warm$value), add = TRUE)
  testthat::expect_identical(availability_strict_matrix(ttr_warm$messages), availability_strict_matrix(ttr_cold$messages))
  ttr_one <- ledgr_sweep(ttr_experiment, ledgr_grid_named(one = list(strategy = list(window = 2L))), stop_on_error = TRUE)
  testthat::expect_identical(ttr_one$status, "DONE")
  testthat::expect_equal(unname(as.matrix(availability_strict_matrix(availability_strict_sweep_messages(ttr_one))[,
      c("AAA", "BBB")])), unname(as.matrix(availability_carry_expected(2L)[, c("AAA", "BBB")])), tolerance = 1e-08)
  ttr_parameterized <- ledgr_experiment(snapshot, availability_strict_probe_strategy, features = ledgr_feature_map(signal = ledgr_ind_ttr("SMA",
      input = "close", n = ledgr_param("n"))), opening = opening, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  ttr_grid <- ledgr_grid_named(two = list(feature = list(n = 2L), strategy = list(window = 2L)), three = list(feature = list(n = 3L),
      strategy = list(window = 3L)))
  ttr_sweep <- ledgr_sweep(ttr_parameterized, ttr_grid, stop_on_error = TRUE)
  testthat::expect_identical(ttr_sweep$status, c("DONE", "DONE"))
  testthat::expect_equal(unname(as.matrix(availability_strict_matrix(availability_strict_sweep_messages(ttr_sweep))[,
      c("AAA", "BBB")])), unname(as.matrix(rbind(availability_carry_expected(2L)[, c("AAA", "BBB")], availability_carry_expected(3L)[,
      c("AAA", "BBB")]))), tolerance = 1e-08)
  ttr_substrate <- ledgr_test_config_substrate(ttr_cold$value$config)
  partial <- availability_strict_capture(ledgr:::ledgr_run_fold(ttr_cold$value$config, run_id = "strict-ttr-resume",
      control = list(max_pulses = 3L), history_substrate = ttr_substrate))
  resumed <- availability_strict_capture(ledgr_run_config(ttr_cold$value$config, run_id = "strict-ttr-resume", history_substrate = ttr_substrate))
  ttr_restart_expected <- availability_carry_expected(2L)
  ttr_restart_expected <- rbind(ttr_restart_expected[seq_len(3L), , drop = FALSE], ttr_restart_expected)
  ttr_restart_expected <- ttr_restart_expected[order(ttr_restart_expected$ts_utc), , drop = FALSE]
  testthat::expect_equal(unname(as.matrix(availability_strict_matrix(c(partial$messages, resumed$messages))[, c("AAA",
      "BBB")])), unname(as.matrix(ttr_restart_expected[, c("AAA", "BBB")])), tolerance = 1e-08)
  for (history_feature in list(list(ledgr_ind_ttr("EMA", input = "close", n = 2L)), list(ledgr_ind_ttr("RSI", input = "close",
      n = 2L)), list(ledgr_ind_ttr_outputs("MACD", input = "close", nSlow = 3L, nFast = 2L, nSig = 2L)))) {
      experiment <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, function(ctx, params) ctx$hold(),
          features = history_feature, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
      testthat::expect_s3_class(experiment, "ledgr_experiment")
  }
})

# ledgr-test-profile: review
testthat::test_that("a custom indicator with a built-in id runs its own function", {
  ledgr_test_claim("LCL-0313", block = "LTB-0321", rule = "contract-context-indicator-computation", kind = "negative", faults = c("batch_fault", "drop_hold", "fault_before_append", "feat_value_perturbed", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  registry <- get(".ledgr_indicator_registry", asNamespace("ledgr"))
  saved_sma_200 <- get("sma_200", envir = registry)
  on.exit(assign("sma_200", saved_sma_200, envir = registry), add = TRUE)
  before <- ws43_registry_state()
  observe <- function(snapshot, features, availability, run_id, ids = c("sma_50", "return_1")) {
      seen <- new.env(parent = emptyenv())
      for (id in ids) seen[[id]] <- numeric()
      strategy <- function(ctx, params) {
          for (id in names(seen)) seen[[id]] <- c(seen[[id]], ctx[[id]][["AAA"]])
          ctx$hold()
      }
      args <- list(snapshot, strategy, features = features, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
      if (isTRUE(availability))
          args$valuation_policy <- ledgr_valuation_stale(1L)
      exp <- do.call(ledgr_experiment, args)
      close(ledgr_run(exp, run_id = run_id))
      lapply(as.list(seen), function(x) x[!is.na(x)])
  }
  sma_oracle <- function(base, width, sessions) {
      vapply(sessions, function(k) base + mean(seq.int(k - width + 1L, k)), numeric(1))
  }
  custom <- list(ledgr_indicator("sma_50", function(window) 42, requires_bars = 3L, gap_contract = "strict_window"),
      ledgr_indicator("return_1", function(window) -7, requires_bars = 2L, gap_contract = "strict_window"))
  builtins <- list(ledgr_ind_sma(50L), ledgr_ind_returns(1L))
  custom_3 <- list(ledgr_indicator("sma_3", function(window) 43, requires_bars = 3L, gap_contract = "strict_window"))
  builtin_3 <- list(ledgr_ind_sma(3L))
  dense <- ws43_dispatch_dense_snapshot()
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  availability <- availability_runtime_fixture(days = 55L)
  on.exit(ledgr_snapshot_close(availability), add = TRUE)
  for (mode in c("dense", "availability")) {
      snapshot <- if (identical(mode, "dense"))
          dense
      else availability
      active <- identical(mode, "availability")
      base <- if (active)
          100
      else 10
      mine <- observe(snapshot, custom, active, paste(mode, "custom"))
      testthat::expect_identical(mine$sma_50, rep(42, 53L), info = mode)
      testthat::expect_identical(mine$return_1, rep(-7, 54L), info = mode)
      theirs <- observe(snapshot, builtins, active, paste(mode, "builtin"))
      testthat::expect_identical(theirs$sma_50, sma_oracle(base, 50L, 50:55), info = mode)
      testthat::expect_equal(theirs$return_1, 1/(base + seq.int(2L, 55L) - 1), info = mode)
      testthat::expect_false(any(theirs$return_1 == -7), info = mode)
      first <- observe(snapshot, builtin_3, active, paste(mode, "sma3-builtin-1"), "sma_3")
      second <- observe(snapshot, custom_3, active, paste(mode, "sma3-custom-1"), "sma_3")
      third <- observe(snapshot, builtin_3, active, paste(mode, "sma3-builtin-2"), "sma_3")
      testthat::expect_identical(first$sma_3, sma_oracle(base, 3L, 3:55), info = mode)
      testthat::expect_identical(second$sma_3, rep(43, 53L), info = mode)
      testthat::expect_identical(third$sma_3, first$sma_3, info = mode)
  }
  mine_200 <- ledgr_indicator("sma_200", function(window) 7, requires_bars = 2L)
  ledgr_indicator_register(mine_200, "sma_200", overwrite = TRUE)
  after_registration <- ws43_registry_state()
  observe(dense, list(ledgr_ind_sma(200L)), FALSE, "dense-sma200", "sma_200")
  testthat::expect_identical(ledgr_indicator_get("sma_200"), mine_200)
  grid <- ledgr_grid_named(one = list(strategy = list()))
  sweep_exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), availability, function(ctx, params) ctx$hold(),
      features = c(custom, custom_3), valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  ledgr_sweep(sweep_exp, grid, stop_on_error = TRUE)
  if (requireNamespace("mirai", quietly = TRUE) && !ledgr_test_in_coverage()) {
      ledgr_sweep(sweep_exp, ledgr_grid_named(one = list(strategy = list()), two = list(strategy = list())), workers = 2L,
          stop_on_error = TRUE)
  }
  testthat::expect_identical(ws43_registry_state(), after_registration)
  assign("sma_200", saved_sma_200, envir = registry)
  testthat::expect_identical(ws43_registry_state(), before)
  clash <- list(custom_3[[1L]], ledgr_indicator("sma_3", function(window) 44, requires_bars = 3L))
  testthat::expect_error(ledgr_experiment(opening = ledgr_opening(cash = 1e+05), dense, function(ctx, params) ctx$hold(),
      features = clash, cost_model = ledgr_cost_zero()), class = "ledgr_duplicate_feature_id")
  testthat::expect_error(ledgr:::ledgr_feature_indicator_index(clash), class = "ledgr_invalid_args")
  registered_b2 <- ledgr_indicator("ws43_registered_b2", function(window) 1, requires_bars = 1L)
  ledgr_indicator_register(registered_b2)
  on.exit(ledgr_indicator_remove("ws43_registered_b2"), add = TRUE)
  reopened <- list(features = list(enabled = TRUE, defs = list(list(id = "ws43_registered_b2", fingerprint = "stale"))))
  testthat::expect_null(attr(reopened, "ledgr_feature_indicators"))
  testthat::expect_error(ledgr:::ledgr_feature_defs_from_config(reopened), class = "ledgr_run_hash_mismatch")
  testthat::expect_false(exists("sma_997", envir = registry, inherits = FALSE))
  testthat::expect_error(ledgr:::ledgr_feature_defs_from_config(list(features = list(enabled = TRUE, defs = list(list(id = "sma_997",
      fingerprint = "not-the-builtin"))))), class = "ledgr_run_hash_mismatch")
})

# ledgr-test-profile: review
testthat::test_that("used_before_window reports every returned value that used earlier history", {
  ledgr_test_claim("LCL-0314", block = "LTB-0322", rule = "contract-context-indicator-computation", kind = "reference", faults = c("targets_wrong_refusal"))
  level <- ledgr_indicator("level", fn = function(window) window$close[[nrow(window)]], requires_bars = 1L, history_class = "bounded")
  reader <- function(ctx) {
      attr(ledgr_history_frame(ctx, feature = "level", lookback = 1L, instruments = "decision_axis"), "ledgr_history")$used_before_window
  }
  used <- function(policy) {
      seen <- new.env()
      fixture <- ws42_history_fixture(strategy = ws42_spy(seen, reader), policy = policy, features = ledgr_feature_map(level = level))
      on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
      ledgr_sweep(fixture$exp, ledgr_grid_named(candidate_1 = list(strategy = list(tag = "s"))), stop_on_error = TRUE)
      vapply(2:3, function(k) seen[[paste("s", ws42_iso(fixture$axis[[k]]))]], logical(1))
  }
  testthat::expect_identical(used(ledgr_history_policy(price_carry = NULL, output_carry = 2L)), c(FALSE, TRUE))
  testthat::expect_identical(used(ledgr_history_policy()), c(FALSE, TRUE))
  axis <- ws43_history_axis(8L)
  inactive <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = axis[[5L]], effective_to = axis[[7L]],
      knowledge_time = axis[[1L]] - 3600, assertion = "known_inactive", source = "ws43", stringsAsFactors = FALSE))
  substrate <- ws43_history_substrate(c(10, 11, 12, 13, 99, 99, 16, 17), lifetime = inactive)
  sma <- ledgr_ind_sma(2L)
  values <- ledgr:::ledgr_history_compute_feature_series(substrate, list(feature = sma))
  projection <- ledgr:::ledgr_projection_from_feature_matrix(values, universe = "AAA", pulses_posix = axis, feature_engine_version = "test")
  bound <- ledgr:::ledgr_history_substrate_bind_features(substrate, projection)
  window <- function(columns) {
      ev <- ledgr:::ledgr_history_feature_evidence(bound, "feature", 1L, columns, max(columns))
      ledgr:::ledgr_history_used_before_window("feature", ev, 1L, columns, ledgr:::ledgr_precompute_feature_def_from_indicator(sma),
          as.numeric(axis[[columns[[1L]]]]))
  }
  testthat::expect_identical(as.numeric(values$feature[1L, 7L]), mean(c(13, 16)))
  testthat::expect_true(window(6:7))
  testthat::expect_false(window(1:2))
  late <- ws43_history_substrate(c(rep(NA, 8L), 19:30))
  slow <- ledgr_indicator("slow", fn = function(window) mean(window$close), requires_bars = 2L, stable_after = 4L,
      gap_contract = "strict_window")
  slow_values <- ledgr:::ledgr_history_compute_feature_series(late, list(feature = slow))
  slow_bound <- ledgr:::ledgr_history_substrate_bind_features(late, ledgr:::ledgr_projection_from_feature_matrix(slow_values,
      universe = "AAA", pulses_posix = late$axis, feature_engine_version = "test"))
  slow_window <- function(columns) {
      ev <- ledgr:::ledgr_history_feature_evidence(slow_bound, "feature", 1L, columns, max(columns))
      ledgr:::ledgr_history_used_before_window("feature", ev, 1L, columns, ledgr:::ledgr_precompute_feature_def_from_indicator(slow),
          as.numeric(late$axis[[columns[[1L]]]]))
  }
  testthat::expect_identical(as.numeric(slow_values$feature[1L, 12L]), mean(c(21, 22)))
  testthat::expect_true(slow_window(10:14))
  testthat::expect_false(slow_window(9:14))
})

# Original feature-preparation protocol workload.
# ledgr-test-profile: heavy_protocol
testthat::test_that("precomputed features refuse after a direct capture changes", {
  ledgr_test_claim("LCL-1182", block = "LTB-1181", rule = "contract-context-feature-resolution", kind = "negative")
  make_indicator <- function(scale) {
      ledgr_indicator(id = "captured_scale", fn = function(window) tail(window$close, 1L) * scale, series_fn = function(bars,
          params) bars$close * scale, requires_bars = 1L)
  }
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
      target <- ctx$flat()
      value <- ctx[["captured_scale"]][["AAA"]]
      if (is.finite(value) && value > params$threshold)
          target[["AAA"]] <- 1
      target
  }
  experiment <- function(scale) {
      ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = list(make_indicator(scale)),
          cost_model = ledgr_cost_zero())
  }
  grid <- ledgr_grid_named(one = list(strategy = list(threshold = 0)))
  original <- experiment(1)
  changed <- experiment(2)
  precomputed <- ledgr_precompute_features(original, grid)
  local({
      executed <- FALSE
      testthat::local_mocked_bindings(ledgr_execute_fold = function(...) {
          executed <<- TRUE
          stop("candidate executed")
      }, .package = "ledgr")
      ledgr_test_expect_refusal("preparation-identities", "captured_scale", ledgr_sweep(changed, grid, precomputed_features = precomputed))
      testthat::expect_false(executed)
  })
  rebuilt <- ledgr_precompute_features(changed, grid)
  with_precompute <- ledgr_sweep(changed, grid, precomputed_features = rebuilt)
  fresh <- ledgr_sweep(changed, grid)
  testthat::expect_identical(with_precompute$status, fresh$status)
  testthat::expect_identical(with_precompute$final_equity, fresh$final_equity)
  testthat::expect_identical(with_precompute$n_trades, fresh$n_trades)
  local({
    bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:29)
    db_path <- tempfile(fileext = ".duckdb")
    on.exit(unlink(db_path), add = TRUE)
    snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    windows <- c(fast = 5, slow = 20)
    strategy <- function(ctx, params) {
        target <- ctx$flat()
        value <- ctx[["trend"]][["AAA"]]
        if (is.finite(value))
            target[["AAA"]] <- 1
        target
    }
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = function(params) {
        ledgr_feature_map(trend = ledgr_ind_sma(windows[[params$speed]]))
    }, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(fast = list(strategy = list(speed = "fast")), slow = list(strategy = list(speed = "slow")))
    precomputed <- ledgr_precompute_features(exp, grid)
    original_union <- sort(precomputed$feature_union$fingerprint, method = "radix")
    windows <- c(fast = 20, slow = 5)
    con <- ledgr:::get_connection(snapshot)
    count_rows <- function(table) {
        if (!DBI::dbExistsTable(con, table)) {
            return(0L)
        }
        DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n[[1L]]
    }
    runs_before <- count_rows("runs")
    fills_before <- count_rows("fills")
    local({
        executed <- FALSE
        testthat::local_mocked_bindings(ledgr_execute_fold = function(...) {
            executed <<- TRUE
            stop("candidate executed")
        }, .package = "ledgr")
        testthat::expect_error(ledgr_sweep(exp, grid, precomputed_features = precomputed), class = "ledgr_precomputed_feature_mismatch")
        testthat::expect_false(executed)
        testthat::expect_identical(count_rows("runs"), runs_before)
        testthat::expect_identical(count_rows("fills"), fills_before)
    })
    rebuilt <- ledgr_precompute_features(exp, grid)
    testthat::expect_identical(sort(rebuilt$feature_union$fingerprint, method = "radix"), original_union)
    testthat::expect_identical(rebuilt$candidate_features$feature_fingerprints[[1L]], precomputed$candidate_features$feature_fingerprints[[2L]])
    testthat::expect_identical(rebuilt$candidate_features$feature_fingerprints[[2L]], precomputed$candidate_features$feature_fingerprints[[1L]])
    stale_alias <- rebuilt
    stale_alias$candidate_features$alias_map_hash[[1L]] <- strrep("0", 64L)
    testthat::expect_error(ledgr:::ledgr_validate_precomputed_features(stale_alias, exp, grid), class = "ledgr_precomputed_feature_mismatch")
    nm <- c("fast", "slow")
    alias_strategy <- function(ctx, params) {
        target <- ctx$flat()
        value <- ctx[["fast"]][["AAA"]]
        if (is.finite(value) && ctx$close[["AAA"]] > value)
            target[["AAA"]] <- 1
        target
    }
    alias_exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, alias_strategy, features = function(params) {
        indicators <- list(ledgr_ind_sma(5), ledgr_ind_sma(20))
        names(indicators) <- nm
        do.call(ledgr_feature_map, indicators)
    }, cost_model = ledgr_cost_zero())
    alias_precomputed <- ledgr_precompute_features(alias_exp, grid)
    testthat::expect_identical(alias_precomputed$candidate_features$feature_fingerprints[[1L]], alias_precomputed$candidate_features$feature_fingerprints[[2L]])
    testthat::expect_silent(ledgr:::ledgr_validate_precomputed_features(alias_precomputed, alias_exp, grid))
    nm <- c("slow", "fast")
    alias_current <- ledgr:::ledgr_precompute_resolve_grid(alias_exp, grid)$candidate_features
    testthat::expect_identical(alias_current$feature_fingerprints, alias_precomputed$candidate_features$feature_fingerprints)
    testthat::expect_identical(alias_current$alias_map_hash, alias_precomputed$candidate_features$alias_map_hash)
    testthat::expect_false(identical(alias_current$alias_map_json, alias_precomputed$candidate_features$alias_map_json))
    runs_before_alias_refusal <- count_rows("runs")
    fills_before_alias_refusal <- count_rows("fills")
    local({
        executed <- FALSE
        testthat::local_mocked_bindings(ledgr_execute_fold = function(...) {
            executed <<- TRUE
            stop("candidate executed")
        }, .package = "ledgr")
        testthat::expect_error(ledgr_sweep(alias_exp, grid, precomputed_features = alias_precomputed), class = "ledgr_precomputed_feature_mismatch")
        testthat::expect_false(executed)
        testthat::expect_identical(count_rows("runs"), runs_before_alias_refusal)
        testthat::expect_identical(count_rows("fills"), fills_before_alias_refusal)
    })
  })
})

# ledgr-test-profile: review
testthat::test_that("strict TTR cleanup is exact and provenance-bounded", {
  ledgr_test_claim("LCL-0274", block = "LTB-0276", rule = "contract-context-indicator-computation", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  close <- workstream37_close()
  gapped_close <- replace(close, c(1L, 7L, 12L), NA_real_)
  strict <- ledgr_history_policy(price_carry = NULL)
  dense <- ws43_history_substrate(close, policy = strict)
  gapped <- ws43_history_substrate(gapped_close, policy = strict)
  ttr <- ledgr:::ledgr_precompute_feature_def_from_indicator(ledgr_ind_ttr("SMA", input = "close", n = 3L))
  certified <- ledgr:::ledgr_feature_certify(ttr)
  testthat::expect_identical(certified$certification, "catalogue")
  testthat::expect_identical(certified$declarations$history_class, "bounded")
  segment_oracle <- function(x, segments) {
      out <- rep(NA_real_, length(x))
      for (segment in segments) out[segment] <- as.numeric(TTR::SMA(x[segment], n = 3L))
      out
  }
  testthat::expect_identical(ws43_feature_values(dense, ttr), segment_oracle(close, list(1:12)))
  testthat::expect_identical(ws43_feature_values(gapped, ttr), segment_oracle(gapped_close, list(2:6, 8:11)))
  original_ttr_call <- ledgr:::ledgr_ttr_call
  original_raw_call <- ledgr:::ledgr_ttr_raw_call
  ttr_calls <- 0L
  testthat::local_mocked_bindings(ledgr_ttr_raw_call = function(...) {
      ttr_calls <<- ttr_calls + 1L
      original_raw_call(...)
  }, .package = "ledgr")
  ws43_feature_values(dense, ttr)
  dense_calls <- ttr_calls
  ttr_calls <- 0L
  ws43_feature_values(gapped, ttr)
  testthat::expect_identical(c(dense_calls, ttr_calls), c(2L + 5L, 3L + 5L))
  macd <- ledgr:::ledgr_indicator_bundle_indicators(ledgr_ind_ttr_outputs("MACD", input = "close", nFast = 2L, nSlow = 3L,
      nSig = 2L))
  ttr_calls <- 0L
  shared <- ledgr:::ledgr_history_compute_feature_series(gapped, macd)
  testthat::expect_identical(ttr_calls, 3L + 2L + 3L)
  for (output in seq_along(macd)) {
      testthat::expect_identical(as.numeric(shared[[output]][1L, ]), ws43_feature_values(gapped, macd[[output]]))
  }
  hand_built <- ledgr_indicator(id = "hand_built_ttr_label", fn = function(window, params) mean(window$close) + 1,
      series_fn = function(bars, params) {
          as.numeric(stats::filter(bars$close, rep(1/3, 3), sides = 1))
      }, requires_bars = 3L, params = ttr$params, source = "TTR", gap_contract = "strict_window")
  hand_built <- ledgr:::ledgr_precompute_feature_def_from_indicator(hand_built)
  testthat::expect_identical(ledgr:::ledgr_feature_certify(hand_built)$certification, "custom")
  testthat::expect_error(ws43_feature_values(dense, hand_built), class = "ledgr_indicator_gap_parity")
  canonical_values <- ws43_feature_values(dense, ttr)
  mismatched_body <- ttr
  mismatched_body_env <- new.env(parent = asNamespace("ledgr"))
  mismatched_body$fn <- workstream37_clone_function(ttr$fn, mismatched_body_env)
  body(mismatched_body$fn) <- quote(stop("replaced fn must not run"))
  mismatched_body$series_fn <- workstream37_clone_function(ttr$series_fn, mismatched_body_env)
  body(mismatched_body$series_fn) <- quote(stop("replaced series_fn must not run"))
  non_namespace_parent <- new.env(parent = asNamespace("ledgr"))
  wrong_parent_env <- new.env(parent = non_namespace_parent)
  wrong_parent <- ttr
  wrong_parent$fn <- workstream37_clone_function(ttr$fn, wrong_parent_env)
  wrong_parent$series_fn <- workstream37_clone_function(ttr$series_fn, wrong_parent_env)
  distinct <- ttr
  distinct$series_fn <- workstream37_clone_function(distinct$series_fn, new.env(parent = asNamespace("ledgr")))
  shadow_calls <- 0L
  shadow_env <- new.env(parent = asNamespace("ledgr"))
  assign("ledgr_ttr_call", function(...) {
      shadow_calls <<- shadow_calls + 1L
      original_ttr_call(...)
  }, envir = shadow_env)
  shadowed <- ttr
  shadowed$fn <- workstream37_clone_function(ttr$fn, shadow_env)
  shadowed$series_fn <- workstream37_clone_function(ttr$series_fn, shadow_env)
  for (case in list(mismatched_body, wrong_parent, distinct, shadowed)) {
      testthat::expect_identical(ledgr:::ledgr_feature_certify(case)$certification, "catalogue")
      testthat::expect_identical(ws43_feature_values(dense, case), canonical_values)
  }
  testthat::expect_identical(shadow_calls, 0L)
  recomputed <- mismatched_body
  recomputed$fingerprint <- NULL
  body(recomputed$fn) <- quote(mean(window$close) + 1)
  body(recomputed$series_fn) <- quote(as.numeric(stats::filter(bars$close, rep(1/3, 3), sides = 1)))
  testthat::expect_identical(ledgr:::ledgr_feature_certify(recomputed)$certification, "custom")
  testthat::expect_error(ws43_feature_values(dense, recomputed), class = "ledgr_indicator_gap_parity")
  for (indicator in list(ledgr_ind_ttr("EMA", input = "close", n = 3L), ledgr_ind_ttr("RSI", input = "close", n = 3L),
      ledgr_ind_ttr("MACD", input = "close", output = "macd", nFast = 2L, nSlow = 3L, nSig = 2L))) {
      testthat::expect_null(indicator$gap_contract)
      testthat::expect_identical(indicator$history_class, "history_dependent")
  }
  runtime_source <- paste(deparse(body(ledgr:::ledgr_run_fold_impl)), collapse = "\n")
  sweep_source <- paste(deparse(body(ledgr:::ledgr_sweep_impl)), collapse = "\n")
  payload_source <- paste(deparse(body(ledgr:::ledgr_history_precompute_payload)), collapse = "\n")
  testthat::expect_match(runtime_source, "ledgr_history_compute_feature_series", fixed = TRUE)
  testthat::expect_match(payload_source, "ledgr_history_compute_feature_series", fixed = TRUE)
  testthat::expect_match(sweep_source, "ledgr_history_precompute_payload", fixed = TRUE)
  testthat::expect_match(sweep_source, "feature_engine_version", fixed = TRUE)
  testthat::expect_no_match(payload_source, "availability", fixed = TRUE)
  under_covr <- requireNamespace("covr", quietly = TRUE) && covr::in_covr()
  if (!under_covr) {
      testthat::expect_identical(ledgr:::ledgr_feature_engine_version(), "834831cfc631866412af863723997ef4cceb72babbeeb77661a68c9e8bbb905c")
  }
})
