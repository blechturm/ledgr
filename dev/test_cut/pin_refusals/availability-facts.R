# The refusals of the availability fact, inspection and activation files whose
# literal message contracts.md does not carry, made on the pin by capture.R.
# Each case makes the call that tests/testthat/test-availability-facts.R
# (LTB-1901, LTB-1905), test-availability-fact-inspection.R (LTB-1909) and
# test-availability-activation.R (LTB-1915) make, on the same input.
utc <- function(x) as.POSIXct(x, tz = "UTC")
same_key_status <- function() {
  data.frame(instrument_id = c("AAA", "AAA"), effective_from = utc("2024-01-01"), knowledge_time = utc("2023-12-31"),
             status = c("active", "halted"), source = "exchange")
}
# test-availability-facts.R: availability_test_bars() and availability_test_facts().
fact_bars <- function() {
  dates <- as.Date("2024-01-02") + 0:2
  data.frame(instrument_id = "AAA", ts_utc = dates, open = c(10, 11, 12), high = c(11, 12, 13), low = c(9, 10, 11),
             close = c(10, 11, 12), volume = 100, stringsAsFactors = FALSE)
}
fact_sessions <- function() {
  dates <- as.Date("2024-01-01") + 0:4
  weekday <- as.POSIXlt(dates)$wday %in% 1:5
  ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = ifelse(weekday, "open", "closed"),
    session_open = ifelse(weekday, "09:30:00", NA_character_), session_close = ifelse(weekday, "16:00:00", NA_character_),
    knowledge_time = utc("2023-12-01"), stringsAsFactors = FALSE), venue_id = "XNYS", timezone = "America/New_York"))
}
# test-availability-fact-inspection.R: availability_inspection_membership().
inspection_membership <- function() {
  ledgr::ledgr_facts_membership_intervals(data.frame(
    instrument_id = c("AAA", "BBB", "CCC", "DDD", "EEE"),
    effective_from = utc(c("2024-01-01", "2024-01-01", "2024-02-01", "2024-01-01", "2024-01-01")),
    knowledge_time = utc(c("2023-12-31", "2023-12-31", "2024-01-01", "2024-02-01", NA)),
    member = c(TRUE, FALSE, TRUE, TRUE, TRUE), source = "vendor", stringsAsFactors = FALSE), universe_id = "research")
}
# test-availability-activation.R: three daily bars of AAA, as built there, with
# trading status only, and helper-availability-runtime.R's
# availability_runtime_fixture(days = 3L).
activation_bars <- function() {
  data.frame(ts_utc = utc("2020-01-01") + 86400 * 0:2, instrument_id = "AAA", open = 100:102, high = 101:103,
             low = 99:101, close = 100:102, volume = 1000)
}
runtime_fixture <- function() {
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE),
    venue_id = "XNYS")
  bars <- data.frame(ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), instrument_id = "AAA", open = 101:103,
                     high = 102:104, low = 100:102, close = 101:103, volume = 1000, stringsAsFactors = FALSE)
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"),
                                facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted")
}
hold <- function(ctx, params) ctx$hold()

cases <- list(
  status_same_key = function() ledgr::ledgr_facts_trading_status(same_key_status()),
  status_missing_supersession = function() {
    bad <- same_key_status()
    bad$fact_id <- c("one", "two")
    bad$supersedes_fact_id <- c(NA_character_, "missing")
    ledgr::ledgr_facts_trading_status(bad)
  },
  quarantine_without_sessions = function() ledgr::ledgr_snapshot_from_df(fact_bars(), invalid_observations = "quarantine"),
  quarantine_duplicate_key = function() {
    bars <- fact_bars()
    ledgr::ledgr_snapshot_from_df(rbind(bars, bars[1L, , drop = FALSE]), facts = fact_sessions(),
                                  invalid_observations = "quarantine")
  },
  quarantine_no_valid_row = function() {
    bars <- fact_bars()
    bars$high <- 0
    ledgr::ledgr_snapshot_from_df(bars, facts = fact_sessions(), invalid_observations = "quarantine")
  },
  history_unsupported_family = function() ledgr::ledgr_facts_history(inspection_membership(), "status", "research"),
  history_empty_instruments = function() {
    ledgr::ledgr_facts_history(inspection_membership(), "membership", "research", instruments = character())
  },
  history_reversed_range = function() {
    ledgr::ledgr_facts_history(inspection_membership(), "membership", "research",
                               from = "2024-02-01T00:00:00Z", to = "2024-01-01T00:00:00Z")
  },
  resolve_date_only_cutoff = function() ledgr::ledgr_facts_resolve(inspection_membership(), "membership", "research", "2024-01-15"),
  resolve_not_facts = function() ledgr::ledgr_facts_resolve(data.frame(), "membership", "research", "2024-01-15T00:00:00Z"),
  construction_without_sessions = function() {
    status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = utc("2020-01-01"),
      knowledge_time = utc("2020-01-01") - 1, status = "active", source = "test", precedence = 1L))
    snapshot <- ledgr::ledgr_snapshot_from_df(activation_bars(), facts = ledgr::ledgr_facts(status), price_basis = "split_adjusted")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot, hold,
                            valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  },
  construction_unknown_universe = function() {
    snapshot <- runtime_fixture()
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_experiment(opening = ledgr::ledgr_opening(cash = 100000), snapshot, hold,
                            universe = ledgr::ledgr_universe_members("missing"),
                            valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  }
)
