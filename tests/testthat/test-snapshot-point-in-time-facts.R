# Point-in-time facts: session calendars, civil and instant clocks, knowledge,
# corrections, corporate-action clocks, membership shapes, validation and
# quarantine.
# contracts.md#contract-snapshot-point-in-time-facts
#
# Independent reference: UTC instants worked out by hand from each venue's
# zone and the inputs' calendars, literal reasons and refusal classes, and the
# pin's recorded entitlement refusals in fixtures/snapshot-evidence (inputs
# as in dev/test_cut/pin_refusals/snapshot-evidence.R, built by
# entitlement_run() in helper-workloads.R).

utc <- function(x) as.POSIXct(x, tz = "UTC")

# New York sessions 2021-01-04 to 2021-01-08, 09:30 to 16:00 local, which is
# 14:30 to 21:00 UTC in January.
ny_sessions <- function() {
  ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2021-01-04") + 0:4, status = "open",
                                         session_open = "09:30:00", session_close = "16:00:00",
                                         knowledge_time = utc("2020-12-31")),
                              venue_id = "XNYS", timezone = "America/New_York")
}

# A complete, validated ordinary dividend of 1 per AAA share, with `...`
# setting or adding columns.
dividend <- function(...) {
  row <- data.frame(fact_id = "ca-1", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", complete = TRUE,
                    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
                    source = "fact_clock", stringsAsFactors = FALSE)
  extra <- list(...)
  for (name in names(extra)) row[[name]] <- extra[[name]]
  row
}

# The resolved rows of `family` in `bundle`.
resolved_rows <- function(bundle, family) ledgr:::ledgr_facts_family(bundle, family)[[1L]]$rows

refused_with <- function(expr) {
  tryCatch({
    force(expr)
    NULL
  }, error = identity)
}

test_that("session calendars are complete, knowledge-bounded and resolve local times across DST", {
  # Closed New York days across the spring-forward last 24, 23 and 24 hours.
  closed <- data.frame(session_date = as.Date("2024-03-09") + 0:2, status = "closed", session_open = NA_character_,
                       session_close = NA_character_, knowledge_time = utc("2024-03-01"))
  family <- ledgr::ledgr_facts_sessions(closed, "XNYS", timezone = "America/New_York")
  expect_identical(as.numeric(difftime(family$rows$effective_to, family$rows$effective_from, units = "hours")), c(24, 23, 24))
  expect_identical(family$metadata$timezone, "America/New_York")

  # 09:30 New York is 14:30 UTC on Friday 2024-03-08 and 13:30 UTC on Monday 2024-03-11.
  open <- data.frame(session_date = as.Date("2024-03-08") + 0:3, status = c("open", "closed", "closed", "open"),
                     session_open = c("09:30:00", NA, NA, "09:30:00"), session_close = c("16:00:00", NA, NA, "16:00:00"),
                     knowledge_time = utc("2024-03-01"))
  rows <- ledgr::ledgr_facts_sessions(open, "XNYS", timezone = "America/New_York")$rows
  expect_identical(as.numeric(rows$session_open[rows$status == "open"]),
                   as.numeric(utc(c("2024-03-08 14:30:00", "2024-03-11 13:30:00"))))
  expect_identical(as.numeric(rows$session_close[rows$status == "open"]),
                   as.numeric(utc(c("2024-03-08 21:00:00", "2024-03-11 20:00:00"))))

  # Knowledge must be supplied or explicitly assumed, and known by the open.
  unknown <- closed[, setdiff(names(closed), "knowledge_time")]
  expect_error(ledgr::ledgr_facts_sessions(unknown, "XNYS", timezone = "America/New_York"), class = "ledgr_session_knowledge_late")
  assumed <- ledgr::ledgr_facts_sessions(unknown, "XNYS", knowledge = "assume_effective", timezone = "America/New_York")
  expect_identical(assumed$metadata$knowledge_assumption, "effective")
  expect_false(anyNA(assumed$rows$knowledge_time))
  late <- open[1L, ]
  late$knowledge_time <- utc("2024-03-08 15:00:00")
  expect_error(ledgr::ledgr_facts_sessions(late, "XNYS", timezone = "America/New_York"), class = "ledgr_session_knowledge_late")
  # One row per civil date, with no gap.
  expect_error(ledgr::ledgr_facts_sessions(closed[c(1L, 3L), ], "XNYS", timezone = "America/New_York"),
               class = "ledgr_session_coverage_incomplete")

  # Local labels in the fall-back hour are ambiguous and in the spring-forward
  # hour do not exist; an explicit instant is already resolved.
  ambiguous <- data.frame(session_date = as.Date("2024-11-03"), status = "open", session_open = "01:30:00",
                          session_close = "03:00:00", knowledge_time = utc("2024-01-01"))
  expect_error(ledgr::ledgr_facts_sessions(ambiguous, "XNYS", timezone = "America/New_York"), class = "ledgr_session_time_ambiguous")
  nonexistent <- data.frame(session_date = as.Date("2024-03-10"), status = "open", session_open = "02:30:00",
                            session_close = "04:00:00", knowledge_time = utc("2024-01-01"))
  expect_error(ledgr::ledgr_facts_sessions(nonexistent, "XNYS", timezone = "America/New_York"),
               class = "ledgr_session_time_nonexistent")
  explicit <- ambiguous
  explicit$session_open <- utc("2024-11-03 05:30:00")
  explicit$session_close <- utc("2024-11-03 08:00:00")
  expect_identical(as.numeric(ledgr::ledgr_facts_sessions(explicit, "XNYS", timezone = "America/New_York")$rows$session_open),
                   as.numeric(utc("2024-11-03 05:30:00")))
})

test_that("a session's instants must fall on its date and no two sessions share one", {
  days <- as.Date("2021-03-01") + 0:4
  at <- function(d, hms) as.POSIXct(paste(d, hms), tz = "America/New_York")
  build <- function(open, close) {
    ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open", session_open = open, session_close = close),
                                venue_id = "XNYS", timezone = "America/New_York", knowledge = "assume_effective")
  }
  open <- do.call(c, lapply(days, at, hms = "09:30:00"))
  close <- do.call(c, lapply(days, at, hms = "16:00:00"))
  expect_s3_class(build(open, close), "ledgr_facts_sessions")
  # The 2021-03-02 session placed on the next date.
  moved_open <- open
  moved_close <- close
  moved_open[[2L]] <- at(days[[3L]], "07:00:00")
  moved_close[[2L]] <- at(days[[3L]], "08:00:00")
  expect_error(build(moved_open, moved_close), class = "ledgr_session_instant_off_date")
  # A vendor off-by-one: 2021-03-02 repeats 2021-03-03's instants.
  repeated_open <- open
  repeated_close <- close
  repeated_open[[2L]] <- open[[3L]]
  repeated_close[[2L]] <- close[[3L]]
  expect_error(build(repeated_open, repeated_close), class = "ledgr_session_instant_duplicate")
  # A close past local midnight is off its date.
  late_close <- close
  late_close[[4L]] <- at(days[[5L]], "00:30:00")
  expect_error(build(open, late_close), class = "ledgr_session_instant_off_date")
})

test_that("a Date fact resolves to its venue session's open and records its civil evidence", {
  # 09:30 local on 2020-01-02 and 2020-01-06, in UTC.
  cases <- list(
    list(zone = "Australia/Sydney", venue = "XASX", from = "2020-01-01T22:30:00Z", to = "2020-01-05T22:30:00Z"),
    list(zone = "Pacific/Honolulu", venue = "XHNL", from = "2020-01-02T19:30:00Z", to = "2020-01-06T19:30:00Z"),
    list(zone = "America/New_York", venue = "XNYS", from = "2020-01-02T14:30:00Z", to = "2020-01-06T14:30:00Z")
  )
  membership <- ledgr::ledgr_facts_membership_intervals(
    data.frame(instrument_id = "AAA", effective_from = as.Date("2020-01-02"), effective_to = as.Date("2020-01-06"),
               knowledge_time = as.Date("2020-01-02"), member = TRUE, source = "fixture"), universe_id = "research")
  sessions <- function(zone, venue) {
    ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-02") + 0:4, status = "open",
                                           session_open = "09:30:00", session_close = "16:00:00"),
                                venue_id = venue, timezone = zone, knowledge = "assume_effective")
  }
  for (case in cases) {
    row <- resolved_rows(ledgr::ledgr_facts(sessions(case$zone, case$venue), membership), "membership")
    expect_identical(as.numeric(row$effective_from), as.numeric(utc(sub("T", " ", sub("Z", "", case$from)))))
    expect_identical(as.numeric(row$effective_to), as.numeric(utc(sub("T", " ", sub("Z", "", case$to)))))
    expect_identical(as.numeric(row$knowledge_time), as.numeric(row$effective_from))
    evidence <- row$civil_time[[1L]]
    start <- evidence[evidence$field == "effective_from", ]
    expect_identical(start$civil_date, as.Date("2020-01-02"))
    expect_identical(c(start$timezone, start$venue_id, start$calendar_id), c(case$zone, case$venue, case$venue))
    times <- evidence$resolved_ts_utc[match(c("effective_from", "effective_to"), evidence$field)]
    expect_identical(format(times, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), c(case$from, case$to))
  }
  # Without exactly one declared venue a civil date cannot resolve.
  expect_error(ledgr::ledgr_facts(membership), class = "ledgr_fact_civil_date_unresolved")
  expect_error(ledgr::ledgr_facts(sessions("America/New_York", "A"), sessions("America/New_York", "B"), membership),
               class = "ledgr_fact_civil_date_unresolved")
})

test_that("assume_effective fills only missing knowledge times, and set headers order by resolved knowledge", {
  # Effective 2021-01-05 resolves to 14:30 UTC; row 1 supplies a later knowledge time.
  supplied <- utc(c("2021-01-06 18:00:00", NA))
  expected <- as.numeric(utc(c("2021-01-06 18:00:00", "2021-01-05 14:30:00")))
  by_id <- function(rows) rows[order(rows$instrument_id), ]
  intervals <- by_id(resolved_rows(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_membership_intervals(
    data.frame(instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"), knowledge_time = supplied,
               member = TRUE, source = "fact_clock"), universe_id = "u", knowledge = "assume_effective")), "membership"))
  expect_identical(as.numeric(intervals$knowledge_time), expected)
  expect_false("knowledge_time" %in% intervals$civil_time[[1L]]$field)
  evidence <- intervals$civil_time[[2L]]
  expect_identical(evidence$civil_date[evidence$field == "knowledge_time"], as.Date("2021-01-05"))
  status <- by_id(resolved_rows(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_trading_status(
    data.frame(instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"), knowledge_time = supplied,
               status = "halted", source = "fact_clock"), knowledge = "assume_effective")), "trading_status"))
  expect_identical(as.numeric(status$knowledge_time), expected)
  lifetime <- by_id(resolved_rows(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_lifetime(
    data.frame(instrument_id = c("AAA", "BBB"), effective_from = as.Date("2021-01-05"), knowledge_time = supplied,
               assertion = "known_active", source = "fact_clock"), knowledge = "assume_effective")), "lifetime"))
  expect_identical(as.numeric(lifetime$knowledge_time), expected)
  sets <- ledgr:::ledgr_facts_family(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_membership_snapshots(
    data.frame(effective_from = as.Date("2021-01-05"), knowledge_time = supplied, instrument_id = c("AAA", "BBB"),
               set_id = c("s1", "s2"), source = "fact_clock"), universe_id = "u", knowledge = "assume_effective")),
    "membership")[[1L]]$headers
  expect_identical(as.numeric(sets$knowledge_time[order(sets$set_id)]), expected)

  # Set headers order by their resolved knowledge times: set_z, known at its
  # 10:00 UTC effective time, before set_a, known at the 14:30 UTC open.
  input <- data.frame(effective_from = utc("2021-01-05 10:00:00"), instrument_id = c("AAA", "CCC", "AAA", "BBB"),
                      set_id = c("set_a", "set_a", "set_z", "set_z"), source = "fact_clock")
  input$knowledge_time <- as.Date(c("2021-01-05", "2021-01-05", NA, NA))
  headers <- ledgr:::ledgr_facts_family(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_membership_snapshots(
    input, "u", knowledge = "assume_effective")), "membership")[[1L]]$headers
  expect_identical(headers$set_id, c("set_z", "set_a"))
  expect_identical(as.numeric(headers$knowledge_time), as.numeric(utc(c("2021-01-05 10:00:00", "2021-01-05 14:30:00"))))
})

test_that("corporate-action clocks are ordered on resolved instants and knowledge defaults to the effective session", {
  actions <- function(...) {
    resolved_rows(ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_equity_corporate_actions(dividend(...))),
                  "equity_corporate_actions")
  }
  # A Date entitlement is its session's close (21:00 UTC): a 15:00 UTC
  # effective time the same day precedes it; a UTC-midnight reading would not.
  expect_error(actions(entitlement_time = as.Date("2021-01-05"), effective_time = utc("2021-01-05 15:00:00")),
               class = "ledgr_fact_invalid_clock_order")
  early <- actions(entitlement_time = utc("2021-01-05 15:00:00"), effective_time = as.Date("2021-01-05"))
  expect_identical(as.numeric(c(early$entitlement_time, early$effective_time)),
                   as.numeric(utc(c("2021-01-05 15:00:00", "2021-01-05 21:00:00"))))
  # An interval ending on a Date ends at that session's open.
  interval <- function(from) {
    ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_membership_intervals(
      data.frame(instrument_id = "AAA", effective_from = utc(from), effective_to = as.Date("2021-01-05"),
                 knowledge_time = utc(from), member = TRUE, source = "fact_clock"), universe_id = "u"))
  }
  expect_identical(as.numeric(resolved_rows(interval("2021-01-05 10:00:00"), "membership")$effective_to),
                   as.numeric(utc("2021-01-05 14:30:00")))
  expect_error(interval("2021-01-05 15:00:00"), class = "ledgr_fact_invalid_interval")

  # Without a knowledge time an event is known when it becomes effective: at
  # the open of a Date effective session, at an instant itself.
  dated <- actions(entitlement_time = as.Date("2021-01-05"), effective_time = as.Date("2021-01-06"))
  expect_identical(as.numeric(c(dated$knowledge_time, dated$effective_time)),
                   as.numeric(utc(c("2021-01-06 14:30:00", "2021-01-06 21:00:00"))))
  evidence <- dated$civil_time[[1L]]
  expect_identical(evidence$civil_date[evidence$field == "knowledge_time"], as.Date("2021-01-06"))
  entitled <- actions(entitlement_time = as.Date("2021-01-05"))
  expect_identical(as.numeric(entitled$knowledge_time), as.numeric(utc("2021-01-05 14:30:00")))
  exact <- actions(entitlement_time = as.Date("2021-01-05"), effective_time = utc("2021-01-06 21:00:00"))
  expect_identical(as.numeric(exact$knowledge_time), as.numeric(utc("2021-01-06 21:00:00")))
  instant <- ledgr::ledgr_facts_equity_corporate_actions(dividend(entitlement_time = utc("2020-01-03 16:00:00")))$rows
  expect_identical(as.numeric(instant$knowledge_time), as.numeric(utc("2020-01-03 16:00:00")))
  # A supplied knowledge time is kept and carries no civil evidence.
  supplied <- actions(effective_time = as.Date("2021-01-06"), knowledge_time = utc("2021-01-07 12:00:00"))
  expect_identical(as.numeric(supplied$knowledge_time), as.numeric(utc("2021-01-07 12:00:00")))
  expect_false("knowledge_time" %in% supplied$civil_time[[1L]]$field)
  # A fact with no event clock and no knowledge is audit-only.
  expect_true(is.na(ledgr::ledgr_facts_equity_corporate_actions(dividend())$rows$knowledge_time))
})

test_that("filled corporate-action knowledge is recorded as assumed and supplied knowledge as evidenced", {
  rows <- rbind(dividend(fact_id = "filled", entitlement_time = utc("2021-01-08 21:00:00"), knowledge_time = utc(NA)),
                dividend(fact_id = "supplied", parent_instrument_id = "BBB", entitlement_time = utc("2021-01-08 21:00:00"),
                         knowledge_time = utc("2021-01-04 21:00:00")))
  mixed <- ledgr::ledgr_facts_equity_corporate_actions(rows)
  filled <- mixed$rows[mixed$rows$parent_instrument_id == "AAA", ]
  given <- mixed$rows[mixed$rows$parent_instrument_id == "BBB", ]
  expect_identical(c(filled$knowledge, filled$knowledge_reason), c("assumed", "knowledge_assume_effective"))
  expect_identical(given$knowledge, "evidenced")
  expect_identical(given$knowledge_reason, NA_character_)
  expect_identical(mixed$metadata$knowledge, "assume_effective")
  expect_identical(as.numeric(mixed$rows$knowledge_time[mixed$rows$parent_instrument_id == "AAA"]),
                   as.numeric(utc("2021-01-08 21:00:00")))
  evidenced <- ledgr::ledgr_facts_equity_corporate_actions(rows[2L, ])
  expect_identical(evidenced$rows$knowledge, "evidenced")
  expect_null(evidenced$metadata$knowledge)
})

test_that("a dated dividend is known at its session's open and posts its cash once at the effective close", {
  members <- data.frame(effective_from = utc("2021-01-03"), knowledge_time = utc("2021-01-03"), source = "dated")
  members$members <- I(list("AAA"))
  snapshot <- ledgr::ledgr_snapshot_from_df(
    constant_bars(list(AAA = rep(10, 5)), start = "2021-01-04 21:00:00"), data.frame(instrument_id = "AAA"),
    facts = ledgr::ledgr_facts(ny_sessions(), ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u"),
                               ledgr::ledgr_facts_equity_corporate_actions(
                                 dividend(entitlement_time = as.Date("2021-01-06"), effective_time = as.Date("2021-01-06")))),
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  stored <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT knowledge_time FROM snapshot_equity_corporate_actions")
  expect_identical(as.numeric(stored$knowledge_time), as.numeric(utc("2021-01-06 14:30:00")))
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
                                                 universe = ledgr::ledgr_universe_members("u"),
                                                 opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2),
                                                                                cost_basis = c(AAA = 10)),
                                                 cost_model = ledgr::ledgr_cost_zero()), run_id = "dated-dividend")
  on.exit(close(bt), add = TRUE)
  ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
  cash <- ledger[ledger$source == "corporate_action_cash", ]
  expect_identical(nrow(cash), 1L)
  expect_identical(as.numeric(cash$ts_utc), as.numeric(utc("2021-01-06 21:00:00")))
  # 2 shares x 1.0 per share.
  expect_identical(cash$cash_delta, 2)
  expect_identical(cash$late_arrival, FALSE)
})

# Runs `exp` over the window from `start` to `end` (instants) and returns the
# refusal, or NULL when the window completes.
window_outcome <- function(exp, start, end, run_id) {
  bt <- tryCatch(ledgr:::ledgr_run_window(exp, window = ledgr:::ledgr_experiment_window(exp, start, end), run_id = run_id),
                 error = identity)
  if (inherits(bt, "error")) return(bt)
  close(bt)
  NULL
}

test_that("a known corporate action without an event clock refuses exactly at its knowledge pulse, in a run and a sweep", {
  bars <- constant_bars(list(AAA = rep(100, 4)), start = "2020-01-01 16:00:00")
  clockless <- dividend(knowledge_time = utc("2020-01-03 16:00:00"))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(clockless)),
                                            price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  # Through the pulse before the knowledge time the run completes; a window
  # ending at the knowledge pulse refuses.
  expect_null(window_outcome(exp, utc("2020-01-01 16:00:00"), utc("2020-01-02 16:00:00"), "before"))
  refusal <- window_outcome(exp, utc("2020-01-01 16:00:00"), utc("2020-01-03 16:00:00"), "due")
  expect_s3_class(refusal, "ledgr_corporate_action_clock_missing")
  expect_s3_class(refusal, "ledgr_invalid_corporate_action_event")
  expect_identical(refusal$parent_instrument_id, "AAA")
  expect_identical(as.numeric(refusal$knowledge_time), as.numeric(utc("2020-01-03 16:00:00")))
  expect_true(is.na(refusal$entitlement_time))
  expect_true(is.na(refusal$effective_time))
  expect_match(refusal$fact_id, "^fact_")
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(candidate_1 = list(strategy = list())))
  expect_identical(sweep$status, "FAILED")
  expect_identical(sweep$error_class, "ledgr_corporate_action_clock_missing")

  # With only an entitlement instant the dividend is known then and posts.
  entitled <- ledgr::ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"),
    facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(dividend(entitlement_time = utc("2020-01-02 16:00:00")))))
  on.exit(ledgr::ledgr_snapshot_close(entitled), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(entitled, function(ctx, params) ctx$hold(),
                                                 opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2),
                                                                                cost_basis = c(AAA = 100)),
                                                 cost_model = ledgr::ledgr_cost_zero()), run_id = "entitled")
  on.exit(close(bt), add = TRUE)
  ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
  expect_identical(ledger$cash_delta[ledger$source == "corporate_action_cash"], 2)
})

test_that("an effect without an entitlement clock refuses exactly at the pulse it would act on and posts nothing", {
  recorded <- fixture_table("snapshot-evidence", "refusals.csv")
  expect_recorded <- function(condition, id) {
    expect_s3_class(condition, "error")
    expect_identical(paste(class(condition), collapse = "/"), recorded$class[recorded$id == id], label = id)
    expect_identical(conditionMessage(condition), recorded$message[recorded$id == id], label = id)
  }
  # Effective at session 4 (2021-01-07 21:00 UTC), known at session 7
  # (2021-01-12, 6.5 hours before its 21:00 UTC close), so due at session 7.
  for (case in list(c("cash_acquisition", "late_acquisition"), c("ordinary_cash_dividend", "late_dividend"))) {
    # Sessions 3 to 6 complete; sessions 3 to 7 refuse.
    expect_null(entitlement_run(case[[1L]], effective = 4L, known = 7L, window = c(3L, 6L)))
    db_path <- tempfile(fileext = ".duckdb")
    refusal <- entitlement_run(case[[1L]], effective = 4L, known = 7L, window = c(3L, 7L), db_path = db_path)
    expect_recorded(refusal, case[[2L]])
    expect_identical(c(refusal$subtype, refusal$parent_instrument_id), c(case[[1L]], "BBB"))
    expect_identical(as.numeric(c(refusal$effective_time, refusal$knowledge_time)),
                     as.numeric(utc(c("2021-01-07 21:00:00", "2021-01-12 14:30:00"))))
    # Only the two opening postings were written.
    ledger <- with_store(db_path, function(con) DBI::dbGetQuery(con, "SELECT source FROM ledger_events"))
    expect_identical(ledger$source, c("opening_position", "opening_position"))
    # A carried walk-forward chain whose first test window holds the effective
    # clock: tested through session 6 it completes, through session 7 it
    # refuses with the same fact.
    expect_null(entitlement_run(case[[1L]], effective = 4L, known = 7L, folds = list(c(3L, 4L), c(5L, 6L))))
    chain <- entitlement_run(case[[1L]], effective = 4L, known = 7L, folds = list(c(3L, 4L), c(5L, 7L)))
    expect_recorded(chain, case[[2L]])
    expect_identical(chain$fact_id, refusal$fact_id)
  }
  # Effective and known at session 7.
  expect_null(entitlement_run("spin_off", effective = 7L, window = c(3L, 6L)))
  spin_off <- entitlement_run("spin_off", effective = 7L, window = c(3L, 7L))
  expect_recorded(spin_off, "inside_spin_off")
  expect_identical(as.numeric(spin_off$knowledge_time), as.numeric(utc("2021-01-12 21:00:00")))

  # Without declared sessions the same rule applies: effective at the third of
  # four daily bars.
  actions <- list(
    stock_acquisition = data.frame(subtype = "stock_acquisition", parent_instrument_id = "AAA",
                                   effective_time = utc("2021-01-06 21:00:00"), complete = TRUE,
                                   provenance_tier = "snapshot_bound", source = "fact_clock"),
    ordinary_cash_dividend = dividend(effective_time = utc("2021-01-06 21:00:00"))
  )
  dense_case <- function(subtype) {
    dense <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 4)), start = "2021-01-04 21:00:00"),
                                           facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(actions[[subtype]])),
                                           price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(dense), add = TRUE)
    exp <- ledgr::ledgr_experiment(dense, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
                                   opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)))
    expect_null(window_outcome(exp, utc("2021-01-04 21:00:00"), utc("2021-01-05 21:00:00"), "before"))
    refusal <- window_outcome(exp, utc("2021-01-04 21:00:00"), utc("2021-01-06 21:00:00"), "due")
    expect_recorded(refusal, "late_acquisition")
    expect_identical(refusal$subtype, subtype)
    expect_identical(as.numeric(refusal$effective_time), as.numeric(utc("2021-01-06 21:00:00")))
  }
  for (subtype in names(actions)) dense_case(subtype)
})

test_that("corporate-action rows refuse unvalidated terms, inconsistent completeness, incomplete tiers and payment before effect", {
  rows <- data.frame(
    fact_id = c("cash_1", "spin_1"), subtype = c("ordinary_cash_dividend", "spin_off"), parent_instrument_id = "PARENT",
    entitlement_time = utc(c("2020-01-02 16:00:00", "2020-01-03 16:00:00")),
    effective_time = utc(c("2020-01-02 16:00:00", "2020-01-03 16:00:00")),
    knowledge_time = utc(c("2020-01-01 12:00:00", "2020-01-02 12:00:00")), payment_time = utc(c(NA, NA)),
    complete = c(TRUE, FALSE), refusal_reason = c(NA, "recipient_quantity_unavailable"),
    provenance_tier = c("snapshot_bound", "upstream_vintage_bound"), upstream_build_id = c(NA, "build_1"),
    bar_vintage_id = c(NA, "bars_1"), gross_cash_per_parent_unit = c(1.25, NA), gross_cash_validated = c(TRUE, FALSE),
    recipient_instrument_id = c(NA, "CHILD"), recipient_identity_validated = c(FALSE, TRUE),
    recipient_quantity_per_parent_unit = c(NA, NA), recipient_quantity_validated = c(FALSE, FALSE), source = "fictional",
    stringsAsFactors = FALSE)
  family <- ledgr::ledgr_facts_equity_corporate_actions(rows)
  expect_s3_class(family, "ledgr_facts_equity_corporate_actions")
  expect_identical(c(family$family, family$scope_id), c("equity_corporate_actions", "equity"))
  refuses <- function(field, row, value, class) {
    changed <- rows
    changed[[field]][[row]] <- value
    expect_error(ledgr::ledgr_facts_equity_corporate_actions(changed), class = class, label = paste(field, row))
  }
  refuses("gross_cash_validated", 1L, FALSE, "ledgr_fact_unvalidated_term")
  refuses("recipient_identity_validated", 2L, FALSE, "ledgr_fact_unvalidated_term")
  refuses("recipient_quantity_per_parent_unit", 2L, 0.5, "ledgr_fact_unvalidated_term")
  refuses("refusal_reason", 2L, NA, "ledgr_fact_invalid_completeness")
  refuses("refusal_reason", 1L, "not_actually_complete", "ledgr_fact_invalid_completeness")
  refuses("upstream_build_id", 1L, "unexpected_build", "ledgr_fact_invalid_provenance_tier")
  refuses("bar_vintage_id", 2L, NA, "ledgr_fact_invalid_provenance_tier")
  refuses("upstream_build_id", 2L, NA, "ledgr_fact_invalid_provenance_tier")
  refuses("payment_time", 1L, utc("2020-01-01 16:00:00"), "ledgr_fact_invalid_clock_order")
})

test_that("trading-status corrections form an acyclic forest and only true conflicts refuse", {
  at <- function(day) utc("2020-01-01") + (day - 1) * 86400
  status <- function(ids, from, to, known, status, supersedes, precedence = 1L, source = "fixture", instrument = "AAA") {
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = instrument, effective_from = from, effective_to = to,
                                                 knowledge_time = known, status = status, source = source,
                                                 precedence = precedence, fact_id = ids, supersedes_fact_id = supersedes))
  }
  chain <- status(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "quotation_only"), c(NA, "a", "b"))
  expect_s3_class(chain, "ledgr_facts_trading_status")
  # A successor may start earlier than its predecessor.
  expect_s3_class(status(c("a", "b"), c(at(3), at(2)), at(7), at(2:3), c("halted", "active"), c(NA, "a")), "ledgr_facts_trading_status")
  # Same-assertion siblings and a later revival are valid.
  expect_s3_class(status(c("a", "b", "c"), at(2), at(7), at(2:4), rep("halted", 3L), c(NA, "a", "a")), "ledgr_facts_trading_status")
  expect_s3_class(status(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "halted"), c(NA, "a", "b")),
                  "ledgr_facts_trading_status")
  invalid <- list(
    known_before_predecessor = function() {
      status(c("a", "b", "c"), at(2), at(7), at(c(2, 5, 3)), c("halted", "active", "quotation_only"), c(NA, "a", "b"))
    },
    ends_early = function() status(c("a", "b"), c(at(2), at(3)), c(at(7), at(5)), at(2:3), c("halted", "active"), c(NA, "a")),
    cycle = function() status(c("a", "b"), at(2), at(7), at(2), c("halted", "active"), c("b", "a")),
    unknown_reference = function() status("a", at(2), at(7), at(2), "halted", "missing"),
    other_source = function() status(c("a", "b"), at(2), at(7), at(2:3), c("halted", "active"), c(NA, "a"), source = c("x", "y"))
  )
  for (name in names(invalid)) expect_error(invalid[[name]](), class = "ledgr_fact_invalid_supersession", label = name)
  conflicts <- list(
    tied_siblings = function() {
      status(c("a", "b", "c"), at(2), at(7), at(2:4), c("halted", "active", "quotation_only"), c(NA, "a", "a"))
    },
    unrelated_descendants = function() {
      status(c("a", "b", "c", "d"), at(2), at(7), at(2:5), c("halted", "active", "halted", "quotation_only"),
             c(NA, "a", NA, "c"), precedence = c(1L, 2L, 1L, 2L))
    },
    tied_sources = function() status(c("a", "b"), at(2), at(7), at(1), c("active", "halted"), NA)
  )
  for (name in names(conflicts)) expect_error(conflicts[[name]](), class = "ledgr_fact_structural_conflict", label = name)
  # Another source, another precedence, or another instrument does not conflict,
  # also when the IDs would collide as pasted text.
  expect_s3_class(status(c("a", "b"), at(2), at(7), at(1), c("active", "halted"), NA, source = c("x", "y")), "ledgr_facts_trading_status")
  expect_s3_class(status(c("a", "b"), at(2), at(7), at(1), c("active", "halted"), NA, precedence = c(1L, 2L)),
                  "ledgr_facts_trading_status")
  expect_s3_class(status(c("a", "b"), at(2), at(7), at(1), c("active", "halted"), NA, source = c("C", "B\rC"),
                         instrument = c("A\rB", "A")), "ledgr_facts_trading_status")
})

test_that("membership and lifetime intervals are half-open and refuse incompatible overlapping states", {
  at <- function(day) utc("2024-01-01") + day * 86400
  membership <- function(member, from, to, instrument = "AAA", universe = "U") {
    ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = instrument, effective_from = at(from), effective_to = at(to),
                                                       knowledge_time = at(-1), member = member, source = "v"),
                                            universe_id = universe)
  }
  expect_error(membership(c(TRUE, FALSE), c(0, 2), c(10, 8)), class = "ledgr_fact_structural_conflict")
  expect_error(membership(c(TRUE, FALSE), c(0, 0), c(10, 10)), class = "ledgr_fact_structural_conflict")
  expect_s3_class(membership(c(TRUE, FALSE), c(0, 10), c(10, 20)), "ledgr_fact_family")
  expect_s3_class(membership(c(TRUE, TRUE), c(0, 2), c(10, 8)), "ledgr_fact_family")
  expect_s3_class(membership(c(TRUE, FALSE), c(0, 0), c(10, 10), instrument = c("AAA", "BBB")), "ledgr_fact_family")
  expect_s3_class(ledgr::ledgr_facts(membership(TRUE, 0, 10), membership(FALSE, 0, 10, universe = "V")), "ledgr_facts")
  lifetime <- function(from, to) {
    ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", assertion = c("known_active", "known_inactive"),
                                           effective_from = at(from), effective_to = to, knowledge_time = at(-1)))
  }
  expect_s3_class(lifetime(c(0, 10), c(at(10), NA)), "ledgr_fact_family")
  expect_error(lifetime(c(0, 5), c(at(10), NA)), class = "ledgr_fact_structural_conflict")

  # An empty interval refuses in every interval family, with its literal message.
  stamp <- at(1)
  empty <- data.frame(fact_id = "shared", instrument_id = "AAA", effective_from = stamp, effective_to = stamp, member = TRUE,
                      status = "active", assertion = "known_active", source = "m")
  messages <- c(membership = "membership intervals", trading_status = "trading status", lifetime = "lifetime")
  calls <- list(membership = function() ledgr::ledgr_facts_membership_intervals(empty, universe_id = "m"),
                trading_status = function() ledgr::ledgr_facts_trading_status(empty),
                lifetime = function() ledgr::ledgr_facts_lifetime(empty))
  for (family in names(calls)) {
    expect_error(calls[[family]](), paste0(messages[[family]], " effective intervals must be half-open with ",
                                           "`effective_to > effective_from`."),
                 fixed = TRUE, class = "ledgr_fact_invalid_interval")
  }
  expect_error(ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(c("2020-01-01", "2020-01-01")), status = "closed",
                                                      session_open = NA_character_, session_close = NA_character_),
                                           venue_id = "M"),
               "Session calendar contains duplicate `session_date` values.", fixed = TRUE, class = "ledgr_session_invalid")
})

test_that("identical fact rows collapse and one identity with two payloads refuses", {
  row <- data.frame(instrument_id = "AAA", effective_from = utc("2020-01-02"), effective_to = utc("2020-01-05"),
                    knowledge_time = utc("2020-01-01"), status = "halted", source = "venue")
  expect_identical(nrow(ledgr::ledgr_facts_trading_status(rbind(row, row))$rows), 1L)
  family <- ledgr::ledgr_facts_trading_status(row)$rows
  conflicting <- rbind(family, family)
  conflicting$source[[2L]] <- "other"
  refusal <- refused_with(ledgr:::ledgr_fact_deduplicate(conflicting, "trading_status"))
  expect_s3_class(refusal, "ledgr_fact_identity_conflict")
  expect_identical(conditionMessage(refusal), "trading_status contains incompatible payloads for the same canonical fact identity.")
  expect_identical(refusal$fact_ids, family$fact_id)
  named <- rbind(row, row)
  named$fact_id <- "same"
  named$status[[2L]] <- "active"
  expect_error(ledgr::ledgr_facts_trading_status(named), class = "ledgr_fact_identity_conflict")
  expect_error(ledgr::ledgr_facts_equity_corporate_actions(rbind(dividend(entitlement_time = utc("2020-01-02")),
                                                                 dividend(entitlement_time = utc("2020-01-02"),
                                                                          gross_cash_per_parent_unit = 2))),
               "Equity corporate-action `fact_id` values must be non-empty and unique.", fixed = TRUE,
               class = "ledgr_fact_identity_conflict")
})

test_that("a family edited after construction is refused whatever else the bundle holds", {
  at <- function(day) utc("2021-01-01") + day * 86400
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = at(3), effective_to = at(6),
                                                         knowledge_time = at(3), status = "halted", source = "venue"))
  civil <- ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = "AAA", effective_from = as.Date("2021-01-04"),
                                                              knowledge_time = as.Date("2021-01-04"), member = TRUE,
                                                              source = "fact_clock"), universe_id = "u")
  expect_s3_class(ledgr::ledgr_facts(ny_sessions(), civil, status), "ledgr_facts")
  untampered <- "`facts` must be an untampered ledgr_facts object."
  edited <- status
  edited$rows$status <- "active"
  # Check the earlier admission refusal and the independent bundle guard.
  expect_error(ledgr::ledgr_facts(edited), untampered, fixed = TRUE, class = "ledgr_invalid_facts")
  expect_error(ledgr::ledgr_facts(ny_sessions(), civil, edited), class = "ledgr_invalid_facts")
  for (bundle in list(ledgr::ledgr_facts(status), ledgr::ledgr_facts(ny_sessions(), civil, status))) {
    bundle$families[[length(bundle$families)]] <- edited
    expect_error(ledgr:::ledgr_facts_assert(bundle), untampered, fixed = TRUE, class = "ledgr_invalid_facts")
    expect_error(ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11))), facts = bundle,
                                               db_path = tempfile(fileext = ".duckdb")),
                 untampered, fixed = TRUE, class = "ledgr_invalid_facts")
  }
  # A civil family is rehashed by ledgr_facts(), which checks its recorded hash first.
  edited_civil <- civil
  edited_civil$rows$member <- FALSE
  expect_error(ledgr::ledgr_facts(ny_sessions(), edited_civil), class = "ledgr_invalid_facts")
  shifted <- ny_sessions()
  shifted$rows$session_open <- shifted$rows$session_open - 3600
  expect_error(ledgr::ledgr_facts(shifted, civil), class = "ledgr_invalid_facts")
  # Any field of any family, edited inside a constructed bundle.
  bundle <- ledgr::ledgr_facts(status, ledgr::ledgr_facts_equity_corporate_actions(dividend(entitlement_time = at(2))))
  for (i in seq_along(bundle$families)) {
    field <- intersect(c("effective_from", "entitlement_time"), names(bundle$families[[i]]$rows))[[1L]]
    tampered <- bundle
    tampered$families[[i]]$rows[[field]][[1L]] <- tampered$families[[i]]$rows[[field]][[1L]] + 1
    expect_error(ledgr:::ledgr_facts_assert(tampered), untampered, fixed = TRUE, class = "ledgr_invalid_facts")
  }
  # A fact time must be a whole second.
  fractional <- refused_with(ledgr::ledgr_facts_membership_intervals(
    data.frame(instrument_id = "AAA", effective_from = utc("2020-01-01 16:00:00") + 0.5, member = TRUE),
    universe_id = "fractional", knowledge = "assume_effective"))
  expect_s3_class(fractional, "LEDGR_SUBSECOND_TIMESTAMP")
  expect_s3_class(fractional, "ledgr_fact_invalid_time")
})

test_that("a halt superseded by its correction gives way before precedence, and applies only once known", {
  day <- function(d) utc(paste(as.Date("2020-01-01") + d - 1, "16:00:00"))
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-01") + 0:7, status = "open",
                                                     session_open = "09:30:00", session_close = "16:00:00",
                                                     knowledge_time = utc("2019-12-01")), venue_id = "V")
  reasons <- function(status, days, run_id) {
    snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 8)), start = "2020-01-01 16:00:00"),
                                              facts = ledgr::ledgr_facts(sessions, status), price_basis = "split_adjusted",
                                              db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
                                                   opening = ledgr::ledgr_opening(cash = 1000),
                                                   cost_model = ledgr::ledgr_cost_zero()), run_id = run_id)
    on.exit(close(bt), add = TRUE)
    vapply(days, function(d) ledgr::ledgr_run_explain(bt, "AAA", day(d))$target_restriction_reason, character(1))
  }
  # A precedence-5 halt from day 3, known day 2, corrected by a precedence-1
  # active status from day 2, known day 3.
  corrected <- function(supersedes) {
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = c(day(3), day(2)), effective_to = day(7),
                                                 knowledge_time = c(day(2), day(3)), status = c("halted", "active"),
                                                 source = "venue", precedence = c(5L, 1L), fact_id = c("a", "b"),
                                                 supersedes_fact_id = supersedes))
  }
  expect_identical(reasons(corrected(c(NA, "a")), 3:5, "corrected"), c("", "", ""))
  # Without the correction link precedence keeps the halt.
  expect_identical(reasons(corrected(NA), 3:5, "uncorrected"), rep("trading_halted", 3L))

  # A halt effective from day 2 but known only on day 4.
  late <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = day(2), effective_to = day(6),
                                                       knowledge_time = day(4), status = "halted", source = "venue"))
  expect_identical(reasons(late, 3:6, "late"), c("status_unknown", "trading_halted", "trading_halted", "status_unknown"))
})

test_that("membership snapshots take rows or member lists, never both, and keep completeness per set", {
  effective <- utc(c("2024-01-01", "2024-02-01"))
  knowledge <- effective - 86400
  row_form <- data.frame(effective_from = effective[c(1L, 1L, 2L)], knowledge_time = knowledge[c(1L, 1L, 2L)],
                         instrument_id = c("AAA", "BBB", "BBB"), source = "vendor")
  list_form <- data.frame(effective_from = effective, knowledge_time = knowledge, source = "vendor")
  list_form$members <- list(c("AAA", "BBB"), "BBB")
  from_rows <- ledgr::ledgr_facts_membership_snapshots(row_form, "research", complete = TRUE)
  from_lists <- ledgr::ledgr_facts_membership_snapshots(list_form, "research", complete = TRUE)
  expect_identical(from_lists$headers, from_rows$headers)
  expect_identical(from_lists$rows, from_rows$rows)
  expect_identical(from_lists$fact_hash, from_rows$fact_hash)

  empty <- list_form[1L, ]
  empty$members <- list(character())
  empty_family <- ledgr::ledgr_facts_membership_snapshots(empty, "empty", complete = TRUE)
  expect_identical(c(nrow(empty_family$headers), nrow(empty_family$rows)), c(1L, 0L))
  partial <- ledgr::ledgr_facts_membership_snapshots(list_form[1L, ], "partial", complete = FALSE)
  expect_false(partial$headers$complete)
  expect_true(all(partial$rows$member))
  per_set <- ledgr::ledgr_facts_membership_snapshots(
    data.frame(effective_from = effective, knowledge_time = knowledge, instrument_id = c("AAA", NA)), "per_set",
    complete = c(FALSE, TRUE))
  expect_identical(per_set$headers$complete, c(FALSE, TRUE))
  expect_identical(nrow(per_set$rows), 1L)

  both <- list_form
  both$instrument_id <- c("AAA", "BBB")
  expect_error(ledgr::ledgr_facts_membership_snapshots(both, "both"), class = "ledgr_fact_ambiguous_membership_shape")
  repeated <- list_form[1L, ]
  repeated$members <- list(c("AAA", "AAA"))
  expect_error(ledgr::ledgr_facts_membership_snapshots(repeated, "repeated"), class = "ledgr_fact_invalid_membership_list")
  inconsistent <- list_form
  inconsistent$effective_from[[2L]] <- inconsistent$effective_from[[1L]]
  inconsistent$knowledge_time[[2L]] <- inconsistent$knowledge_time[[1L]]
  expect_error(ledgr::ledgr_facts_membership_snapshots(inconsistent, "inconsistent", complete = c(TRUE, FALSE)),
               class = "ledgr_fact_invalid_complete")
})

# Membership sets of universe "U", all effective at `at`, one per element of
# `lists`, each from its own source so that it is its own declaration.
tied_sets <- function(lists, complete, at = utc("2024-01-02"), known = rep(at, length(lists)), ids = NULL, reversed = FALSE) {
  input <- data.frame(effective_from = rep(at, length(lists)), knowledge_time = known,
                      source = paste0("vendor_", seq_along(lists)), stringsAsFactors = FALSE)
  if (!is.null(ids)) input$set_id <- ids
  input$members <- I(lists)
  complete <- rep(complete, length.out = length(lists))
  if (reversed) {
    input <- input[rev(seq_len(nrow(input))), , drop = FALSE]
    complete <- rev(complete)
  }
  ledgr::ledgr_facts_membership_snapshots(input, "U", complete = complete)
}

# Cut 69 LDG-3456 (investigation A). Two lists tied on both clocks were both
# admitted, and the run took whichever sorted last by set name under the
# session collation, with no refusal and no record of the choice.
test_that("membership sets tied on both clocks must not depend on order: complete lists agree and partial lists stay inside", {
  tie <- "ledgr_fact_membership_tie_conflict"
  # The six disagreements of investigation A refuse, however the sets are
  # sized, named or submitted.
  expect_error(tied_sets(list("AAA", "BBB"), TRUE), class = tie)
  expect_error(tied_sets(list(c("AAA", "BBB"), "AAA"), TRUE), class = tie)
  expect_error(tied_sets(list("AAA", "BBB"), TRUE, ids = c("z", "a")), class = tie)
  expect_error(tied_sets(list("AAA", "BBB"), TRUE, ids = c("a", "z")), class = tie)
  expect_error(tied_sets(list("AAA", "BBB"), TRUE, reversed = TRUE), class = tie)
  expect_error(tied_sets(list("AAA", "BBB"), c(TRUE, FALSE)), class = tie)

  conflict <- refused_with(tied_sets(list("AAA", "BBB"), TRUE, ids = c("z", "a")))
  expect_s3_class(conflict, "ledgr_fact_structural_conflict")
  expect_identical(conflict$universe_id, "U")
  expect_identical(conflict$set_ids, c("a", "z"))
  expect_identical(c(conflict$effective_from, conflict$knowledge_time), utc(c("2024-01-02", "2024-01-02")))
  # The whole bundle is checked, so a tie years after any bar refuses too.
  expect_error(tied_sets(list("AAA", "BBB"), TRUE, at = utc("2031-01-02")), class = tie)

  # Admitted: lists that cannot disagree, in either submission order.
  members_of <- function(family) {
    rows <- ledgr::ledgr_facts_resolve(family, "membership", "U", utc("2024-02-01"), c("AAA", "BBB"))$rows
    sort(rows$instrument_id[rows$member %in% TRUE], method = "radix")
  }
  for (reversed in c(FALSE, TRUE)) {
    expect_identical(members_of(tied_sets(list(c("AAA", "BBB"), c("BBB", "AAA")), TRUE, reversed = reversed)), c("AAA", "BBB"))
    expect_identical(members_of(tied_sets(list("AAA", "BBB"), FALSE, reversed = reversed)), c("AAA", "BBB"))
    expect_identical(members_of(tied_sets(list(c("AAA", "BBB"), "AAA"), c(TRUE, FALSE), reversed = reversed)), c("AAA", "BBB"))
  }
  # A list known later is no tie: precedence decides, as before.
  later <- tied_sets(list("AAA", "BBB"), TRUE, known = utc(c("2024-01-02", "2024-01-03")))
  expect_identical(members_of(later), "BBB")
  # A declaration without a knowledge time joins no group.
  unknown <- tied_sets(list("AAA", "BBB"), TRUE, known = utc(c(NA, NA)))
  expect_identical(nrow(unknown$headers), 2L)
})

# New York sessions 2024-01-01 to 2024-01-05 (closes 21:00 UTC) and AAA's
# daily labels for 2024-01-02 to 2024-01-04.
ny_2024_facts <- function(...) {
  ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2024-01-01") + 0:4, status = "open",
                                                             session_open = "09:30:00", session_close = "16:00:00",
                                                             knowledge_time = utc("2023-12-01")),
                                                  venue_id = "XNYS", timezone = "America/New_York"), ...)
}
daily_labels <- function() {
  data.frame(instrument_id = "AAA", ts_utc = as.Date("2024-01-02") + 0:2, open = c(10, 11, 12), high = c(11, 12, 13),
             low = c(9, 10, 11), close = c(10, 11, 12), volume = 100)
}

test_that("validation is a dry run that maps daily labels to session closes and classifies every row and fact", {
  report <- ledgr::ledgr_facts_validate(ny_2024_facts(), daily_labels())
  expect_s3_class(report, "ledgr_facts_report")
  expect_true(report$can_seal)
  expect_identical(report$observations$ts_utc, c("2024-01-02T21:00:00Z", "2024-01-03T21:00:00Z", "2024-01-04T21:00:00Z"))
  expect_false(any(c("con", "db_path", "snapshot_id") %in% names(report)))
  # A row on no session close is accepted and reported.
  off <- daily_labels()[1L, ]
  off$ts_utc <- utc("2024-01-06 21:00:00")
  off_report <- ledgr::ledgr_facts_validate(ny_2024_facts(), off)
  expect_identical(c(off_report$observations$outcome, off_report$observations$reason), c("accepted", "observed_row_outside_expectation"))

  broken <- daily_labels()
  broken$high[[2L]] <- 8
  refused <- ledgr::ledgr_facts_validate(ny_2024_facts(), broken)
  expect_false(refused$can_seal)
  expect_identical(c(refused$observations$outcome[[2L]], refused$observations$reason[[2L]]), c("quarantine_candidate", "ohlc_invalid"))
  quarantined <- ledgr::ledgr_facts_validate(ny_2024_facts(), broken, invalid_observations = "quarantine")
  expect_true(quarantined$can_seal)
  expect_identical(quarantined$summary$n[quarantined$summary$category == "observations_quarantine_candidate"], 1L)
  expect_false(ledgr::ledgr_facts_validate(ny_2024_facts(), daily_labels(), data.frame(instrument_id = "BBB"))$can_seal)
  stamped <- daily_labels()
  stamped$ts_utc <- utc(paste(stamped$ts_utc, "21:00:00"))
  stamped$ts_utc[[2L]] <- stamped$ts_utc[[2L]] + 0.5
  stamped_report <- ledgr::ledgr_facts_validate(ny_2024_facts(), stamped, invalid_observations = "quarantine")
  expect_identical(stamped_report$observations$reason, c("accepted", "timestamp_invalid", "accepted"))

  # Tied contradictory statuses from two sources are a runtime conflict; a
  # higher precedence resolves only the part it covers.
  statuses <- function(precedence, from = utc("2024-01-01"), to = utc("2024-02-01")) {
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = from, effective_to = to,
                                                 knowledge_time = utc("2023-12-31"), status = c("active", "halted", "active")[seq_along(precedence)],
                                                 source = c("exchange", "vendor", "authority")[seq_along(precedence)],
                                                 precedence = precedence))
  }
  tied <- ledgr::ledgr_facts_validate(ny_2024_facts(statuses(c(1L, 1L))), daily_labels())
  expect_true(tied$can_seal)
  tied_rows <- tied$facts[tied$facts$family == "trading_status", ]
  expect_identical(unique(c(tied_rows$outcome, tied_rows$reason)), c("runtime_conflict", "status_unknown_or_conflicting"))
  resolved <- ledgr::ledgr_facts_validate(ledgr::ledgr_facts(statuses(c(1L, 1L, 5L))), daily_labels())
  expect_true(all(resolved$facts$outcome == "accepted"))
  partly <- statuses(c(1L, 1L, 5L), from = utc(c("2024-01-01", "2024-01-01", "2024-01-10")),
                     to = utc(c("2024-02-01", "2024-02-01", "2024-01-20")))
  partly_report <- ledgr::ledgr_facts_validate(ledgr::ledgr_facts(partly), daily_labels())
  outcome <- stats::setNames(partly_report$facts$outcome, partly_report$facts$fact_id)
  expect_identical(unname(outcome[partly$rows$fact_id[partly$rows$precedence == 1L]]), rep("runtime_conflict", 2L))
  expect_identical(unname(outcome[partly$rows$fact_id[partly$rows$precedence == 5L]]), "accepted")

  # A lifetime fact without knowledge is audit-only unless knowledge is assumed.
  lifetime <- function(...) {
    ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = utc("2024-01-01"), assertion = "unknown"), ...)
  }
  audit <- ledgr::ledgr_facts_validate(ledgr::ledgr_facts(lifetime()), daily_labels())
  expect_identical(c(audit$facts$outcome, audit$facts$reason), c("audit_only", "knowledge_time_missing"))
  expect_null(lifetime()$metadata$knowledge_assumption)
  assumed <- lifetime(knowledge = "assume_effective")
  expect_identical(assumed$metadata$knowledge_assumption, "effective")
  expect_identical(ledgr::ledgr_facts_validate(ledgr::ledgr_facts(assumed), daily_labels())$facts$outcome, "accepted")
})

test_that("explicit quarantine is hashed, reopenable and read back as stored", {
  bars <- daily_labels()
  bars$high[[2L]] <- 8
  unknown <- bars[1L, ]
  unknown$instrument_id <- "UNKNOWN"
  bars <- rbind(bars, unknown)
  instruments <- data.frame(instrument_id = "AAA")
  db_path <- tempfile(fileext = ".duckdb")
  expect_error(ledgr::ledgr_snapshot_from_df(bars, instruments_df = instruments, facts = ny_2024_facts(), db_path = db_path),
               class = "ledgr_availability_validation_failed")
  expect_identical(with_store(db_path, function(con) DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshots")$n), 0)

  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = instruments, facts = ny_2024_facts(), db_path = db_path,
                                            invalid_observations = "quarantine")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  expect_match(paste(utils::capture.output(print(snapshot)), collapse = "\n"), "Quarantined:  2", fixed = TRUE)
  id <- snapshot$snapshot_id
  root <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash
  ledgr::ledgr_snapshot_close(snapshot)
  changed <- bars
  changed$high[[2L]] <- 7
  other <- ledgr::ledgr_snapshot_from_df(changed, instruments_df = instruments, facts = ny_2024_facts(),
                                         invalid_observations = "quarantine", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
  expect_false(identical(ledgr::ledgr_snapshot_info(other)$snapshot_hash, root))

  reopened <- ledgr::ledgr_snapshot_open(db_path, id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  con <- ledgr:::get_connection(reopened)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshot_bars")$n, 2)
  expect_identical(DBI::dbGetQuery(con, "SELECT instrument_id FROM snapshot_instruments")$instrument_id, "AAA")
  stored <- DBI::dbGetQuery(con, paste("SELECT quarantine_id, supplied_instrument_id, reason, source, disposition",
                                       "FROM snapshot_observation_quarantine ORDER BY quarantine_id"))
  public <- as.data.frame(ledgr::ledgr_snapshot_quarantine(reopened))
  public <- public[order(public$quarantine_id), ]
  rownames(public) <- NULL
  expect_identical(public[names(stored)], stored)
  expect_identical(sort(public$reason), c("instrument_unknown", "ohlc_invalid"))
  expect_identical(public$disposition, c("excluded", "excluded"))
  expect_true(any(vapply(public$original_row, function(row) isTRUE(row$high == 8), TRUE)))
  expect_identical(ledgr::ledgr_snapshot_info(reopened)$snapshot_hash, root)
  DBI::dbExecute(con, "UPDATE snapshot_observation_quarantine SET reason = 'tampered'")
  expect_error(ledgr:::ledgr_snapshot_validate(reopened), class = "ledgr_snapshot_observation_invalid")
  DBI::dbExecute(con, "UPDATE snapshot_observation_quarantine SET reason = 'volume_non_finite'")
  expect_error(ledgr:::ledgr_snapshot_validate(reopened), class = "ledgr_invalid_snapshot")

  clean <- ledgr::ledgr_snapshot_from_df(daily_labels(), facts = ny_2024_facts(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(clean), add = TRUE)
  none <- ledgr::ledgr_snapshot_quarantine(clean)
  expect_s3_class(none, "tbl_df")
  expect_identical(nrow(none), 0L)
  expect_identical(names(none), names(public))
})

test_that("quarantine needs declared sessions and never hides a duplicate or an empty valid partition", {
  expect_error(ledgr::ledgr_snapshot_from_df(daily_labels(), invalid_observations = "quarantine",
                                             db_path = tempfile(fileext = ".duckdb")),
               class = "ledgr_quarantine_requires_sessions")
  duplicated <- rbind(daily_labels(), daily_labels()[1L, ])
  expect_error(ledgr::ledgr_snapshot_from_df(duplicated, facts = ny_2024_facts(), invalid_observations = "quarantine",
                                             db_path = tempfile(fileext = ".duckdb")),
               "duplicate_valid_observation_key", fixed = TRUE, class = "ledgr_availability_validation_failed")
  all_bad <- daily_labels()
  all_bad$high <- 0
  expect_error(ledgr::ledgr_snapshot_from_df(all_bad, facts = ny_2024_facts(), invalid_observations = "quarantine",
                                             db_path = tempfile(fileext = ".duckdb")),
               "ohlc_non_positive", fixed = TRUE, class = "ledgr_availability_validation_failed")
})

test_that("seal validation checks a complete membership set's stored rows", {
  members <- data.frame(effective_from = utc("2023-12-01"), knowledge_time = utc("2023-12-01"), source = "v")
  members$members <- I(list(c("AAA", "BBB")))
  bars <- rbind(daily_labels(), transform(daily_labels(), instrument_id = "BBB"))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ny_2024_facts(ledgr::ledgr_facts_membership_snapshots(
    members, universe_id = "U", complete = TRUE)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  expect_true(ledgr:::ledgr_snapshot_validate_availability_for_seal(con, snapshot$snapshot_id))
  DBI::dbExecute(con, "UPDATE snapshot_membership SET member = FALSE WHERE instrument_id = 'AAA'")
  expect_error(ledgr:::ledgr_snapshot_validate_availability_for_seal(con, snapshot$snapshot_id),
               class = "ledgr_snapshot_membership_set_invalid")
})

# Cut 69 LDG-3456. Close review round 1: the seal's check joined universe and
# set ID into one key, so a set of one universe could count in another's tie.
test_that("a membership tie refuses after civil labels resolve and on stored declarations at seal, one universe at a time", {
  tie <- "ledgr_fact_membership_tie_conflict"
  # Two Date-labelled lists are only known to tie once the sessions resolve them.
  dated <- data.frame(effective_from = as.Date(c("2024-01-03", "2024-01-03")),
                      knowledge_time = as.Date(c("2024-01-03", "2024-01-03")), source = c("vendor_1", "vendor_2"))
  dated$members <- I(list("AAA", "BBB"))
  pending <- ledgr::ledgr_facts_membership_snapshots(dated, "U", complete = TRUE)
  expect_error(ny_2024_facts(pending), class = tie)

  # Rows appended below the constructors do not seal an ambiguous universe.
  members <- data.frame(effective_from = utc("2023-12-01"), knowledge_time = utc("2023-12-01"), source = "v")
  members$members <- I(list(c("AAA", "BBB")))
  bars <- rbind(daily_labels(), transform(daily_labels(), instrument_id = "BBB"))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ny_2024_facts(ledgr::ledgr_facts_membership_snapshots(
    members, universe_id = "U", complete = TRUE)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  expect_true(ledgr:::ledgr_snapshot_validate_availability_for_seal(con, snapshot$snapshot_id))
  # Two complete lists that disagree, both dated years after the last bar.
  late <- "TIMESTAMP '2031-01-01 00:00:00' AS effective_from, TIMESTAMP '2031-01-01 00:00:00' AS knowledge_time"
  for (set in c("late_a", "late_b")) {
    DBI::dbExecute(con, sprintf("INSERT INTO snapshot_membership_sets SELECT * REPLACE ('%s' AS set_id, %s) FROM snapshot_membership_sets WHERE set_id NOT LIKE 'late%%'",
                                set, late))
    DBI::dbExecute(con, sprintf(paste("INSERT INTO snapshot_membership SELECT * REPLACE ('%s' AS set_id, 'fact_%s' AS fact_id, %s)",
                                      "FROM snapshot_membership WHERE instrument_id = '%s' AND set_id NOT LIKE 'late%%'"),
                                set, set, late, if (set == "late_a") "AAA" else "BBB"))
  }
  stored <- refused_with(ledgr:::ledgr_snapshot_validate_availability_for_seal(con, snapshot$snapshot_id))
  expect_s3_class(stored, tie)
  expect_identical(stored$set_ids, c("late_a", "late_b"))
  expect_identical(stored$effective_from, utc("2031-01-01"))

  # Universe "U" holds two equal empty lists; universe "U<sep>x" holds a list
  # "y" with a member. Joined with the separator, ("U<sep>x", "y") reads as
  # ("U", "x<sep>y") and would give one empty list a member.
  sep <- "\037"
  empty <- data.frame(effective_from = utc("2023-12-01"), knowledge_time = utc("2023-12-01"),
                      source = c("v1", "v2"), set_id = c(paste0("x", sep, "y"), "z"))
  empty$members <- I(list(character(), character()))
  other <- data.frame(effective_from = utc("2023-12-01"), knowledge_time = utc("2023-12-01"), source = "v", set_id = "y")
  other$members <- I(list("AAA"))
  apart <- ledgr::ledgr_snapshot_from_df(daily_labels(), db_path = tempfile(fileext = ".duckdb"), facts = ny_2024_facts(
    ledgr::ledgr_facts_membership_snapshots(empty, universe_id = "U", complete = TRUE),
    ledgr::ledgr_facts_membership_snapshots(other, universe_id = paste0("U", sep, "x"), complete = TRUE)))
  on.exit(ledgr::ledgr_snapshot_close(apart), add = TRUE)
  expect_true(ledgr:::ledgr_snapshot_validate_availability_for_seal(ledgr:::get_connection(apart), apart$snapshot_id))
})
