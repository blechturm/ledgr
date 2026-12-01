# Point-in-time fact construction and validation
# (contracts.md#contract-snapshot-point-in-time-facts): session calendars and
# their civil-time instants, membership sets, trading-status conflicts and
# supersession, lifetime knowledge, vendor label mapping, the dry-run
# validator and explicit quarantine.
#
# Reference: literal instants, outcomes and reasons written from the inputs,
# and the scalar local-time resolver kept in this file as an independent
# reference for the vector one.
# Invariant: the row form and the list form of a membership input normalize
# to the same family.
# Negative: the pin's recorded class chain and literal message for the
# status and quarantine refusals (fixtures/availability-facts/refusals.csv);
# the contracted refusal classes elsewhere.
#
# Not tested here: hash rule 4 and fact identity across reopening
# (test-snapshot-identity.R, LTB-0249), the refusal of an edited fact bundle
# (test-snapshot-point-in-time-facts.R, LTB-0354), fact history and resolution
# (test-availability-fact-inspection.R) and activation by facts
# (test-availability-activation.R).

availability_test_sessions <- function(start = as.Date("2024-01-01"), days = 5L) {
  dates <- start + seq_len(days) - 1L
  weekday <- as.POSIXlt(dates)$wday %in% 1:5
  data.frame(
    session_date = dates,
    status = ifelse(weekday, "open", "closed"),
    session_open = ifelse(weekday, "09:30:00", NA_character_),
    session_close = ifelse(weekday, "16:00:00", NA_character_),
    knowledge_time = as.POSIXct("2023-12-01", tz = "UTC"),
    stringsAsFactors = FALSE
  )
}

availability_test_bars <- function(dates = as.Date("2024-01-02") + 0:2) {
  data.frame(
    instrument_id = "AAA",
    ts_utc = dates,
    open = c(10, 11, 12)[seq_along(dates)],
    high = c(11, 12, 13)[seq_along(dates)],
    low = c(9, 10, 11)[seq_along(dates)],
    close = c(10, 11, 12)[seq_along(dates)],
    volume = 100,
    stringsAsFactors = FALSE
  )
}

availability_test_facts <- function() {
  ledgr_facts(
    ledgr_facts_sessions(
      availability_test_sessions(),
      venue_id = "XNYS",
      timezone = "America/New_York"
    )
  )
}

# Twenty civil dates from 2024-02-25 (weekdays open), crossing the 2024-03-10
# New York spring-forward.
scaling_sessions <- function(from = as.Date("2024-02-25"), days = 20L) {
  dates <- from + seq_len(days) - 1L
  open <- as.POSIXlt(dates)$wday %in% 1:5
  data.frame(
    session_date = dates,
    status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "09:30:00", NA_character_),
    session_close = ifelse(open, "16:00:00", NA_character_),
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"),
    source = "vendor",
    stringsAsFactors = FALSE
  )
}

# The independent reference: the scalar resolver applied one label at a time.
scalar_local_times <- function(labels, timezone) {
  resolved <- lapply(
    labels,
    ledgr:::ledgr_local_time_resolve,
    timezone = timezone
  )
  counts <- lengths(resolved)
  values <- as.POSIXct(
    rep(NA_real_, length(labels)),
    origin = "1970-01-01",
    tz = "UTC"
  )
  unique_match <- counts == 1L
  values[unique_match] <- as.POSIXct(
    vapply(resolved[unique_match], `[[`, numeric(1), 1L),
    origin = "1970-01-01",
    tz = "UTC"
  )
  list(values = values, counts = counts)
}

testthat::test_that("session calendars resolve civil times to exact instants, complete, knowledge-bounded and DST-safe", {
  ledgr_test_claim("LCL-0145", block = "LTB-0145", rule = "contract-snapshot-point-in-time-facts",
                   kind = "reference")
  input <- scaling_sessions()
  candidate <- ledgr_facts_sessions(
    input,
    "XNYS",
    timezone = "America/New_York"
  )
  reference <- testthat::with_mocked_bindings(
    ledgr_facts_sessions(
      input,
      "XNYS",
      timezone = "America/New_York"
    ),
    ledgr_local_times_resolve = scalar_local_times,
    .package = "ledgr"
  )
  testthat::expect_identical(candidate$rows, reference$rows)
  testthat::expect_identical(candidate$fact_hash, reference$fact_hash)

  labels <- c(
    "2024-03-10 01:30:00",
    "2024-03-10 02:30:00",
    "2024-03-10 03:30:00",
    "2024-11-03 01:30:00",
    "2024-11-03 02:30:00",
    "2024-02-29 09:30:00"
  )
  expected <- scalar_local_times(labels, "America/New_York")
  actual <- ledgr:::ledgr_local_times_resolve(labels, "America/New_York")
  testthat::expect_identical(actual$counts, expected$counts)
  testthat::expect_identical(actual$values, expected$values)

  # Construction resolves every label in one vector pass, never per label.
  calls <- 0L
  original <- ledgr:::ledgr_local_time_resolve
  testthat::with_mocked_bindings(
    ledgr_facts_sessions(
      input[1:20, ],
      "XNYS",
      timezone = "America/New_York"
    ),
    ledgr_local_time_resolve = function(...) {
      calls <<- calls + 1L
      original(...)
    },
    .package = "ledgr"
  )
  testthat::expect_identical(calls, 0L)

  # Closed days across the spring-forward last 24, 23 and 24 hours.
  dst <- data.frame(
    session_date = as.Date("2024-03-09") + 0:2,
    status = "closed",
    session_open = NA_character_,
    session_close = NA_character_,
    knowledge_time = as.POSIXct("2024-03-01", tz = "UTC")
  )
  family <- ledgr_facts_sessions(dst, "XNYS", timezone = "America/New_York")
  duration_hours <- as.numeric(difftime(
    family$rows$effective_to,
    family$rows$effective_from,
    units = "hours"
  ))
  testthat::expect_identical(duration_hours, c(24, 23, 24))
  testthat::expect_identical(family$metadata$timezone, "America/New_York")

  assumed <- dst[, setdiff(names(dst), "knowledge_time"), drop = FALSE]
  assumed_family <- ledgr_facts_sessions(
    assumed,
    "XNYS",
    knowledge = "assume_effective",
    timezone = "America/New_York"
  )
  testthat::expect_identical(assumed_family$metadata$knowledge_assumption, "effective")
  testthat::expect_false(anyNA(assumed_family$rows$knowledge_time))
  testthat::expect_error(
    ledgr_facts_sessions(assumed, "XNYS", timezone = "America/New_York"),
    class = "ledgr_session_knowledge_late"
  )

  incomplete <- dst[c(1L, 3L), ]
  testthat::expect_error(
    ledgr_facts_sessions(incomplete, "XNYS", timezone = "America/New_York"),
    class = "ledgr_session_coverage_incomplete"
  )
  late <- availability_test_sessions()
  late$knowledge_time[late$status == "open"] <- as.POSIXct("2024-01-03 16:00:00", tz = "UTC")
  testthat::expect_error(
    ledgr_facts_sessions(late, "XNYS", timezone = "America/New_York"),
    class = "ledgr_session_knowledge_late"
  )

  ambiguous <- data.frame(
    session_date = as.Date("2024-11-03"),
    status = "open",
    session_open = "01:30:00",
    session_close = "03:00:00",
    knowledge_time = as.POSIXct("2024-01-01", tz = "UTC")
  )
  testthat::expect_error(
    ledgr_facts_sessions(ambiguous, "XNYS", timezone = "America/New_York"),
    class = "ledgr_session_time_ambiguous"
  )
  nonexistent <- ambiguous
  nonexistent$session_date <- as.Date("2024-03-10")
  nonexistent$session_open <- "02:30:00"
  nonexistent$session_close <- "04:00:00"
  testthat::expect_error(
    ledgr_facts_sessions(nonexistent, "XNYS", timezone = "America/New_York"),
    class = "ledgr_session_time_nonexistent"
  )
  explicit <- ambiguous
  explicit$session_open <- as.POSIXct("2024-11-03 05:30:00", tz = "UTC")
  explicit$session_close <- as.POSIXct("2024-11-03 08:00:00", tz = "UTC")
  explicit_family <- ledgr_facts_sessions(explicit, "XNYS", timezone = "America/New_York")
  testthat::expect_identical(
    explicit_family$rows$session_open,
    as.POSIXct("2024-11-03 05:30:00", tz = "UTC")
  )
})

testthat::test_that("fact constructors keep completeness and knowledge, and validation reports status conflicts", {
  ledgr_test_claim("LCL-1900", block = "LTB-1900", rule = "contract-snapshot-point-in-time-facts",
                   kind = "reference")
  membership <- ledgr_facts_membership_snapshots(
    data.frame(
      effective_from = as.POSIXct(c("2024-01-01", "2024-02-01"), tz = "UTC"),
      knowledge_time = as.POSIXct(c("2023-12-31", "2024-01-31"), tz = "UTC"),
      instrument_id = c("AAA", NA_character_)
    ),
    universe_id = "research",
    complete = c(FALSE, TRUE)
  )
  testthat::expect_s3_class(membership, "ledgr_fact_family")
  testthat::expect_equal(nrow(membership$headers), 2L)
  testthat::expect_equal(nrow(membership$rows), 1L)
  testthat::expect_identical(membership$headers$complete, c(FALSE, TRUE))

  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = c("AAA", "AAA"),
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    effective_to = as.POSIXct("2024-02-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
    status = c("active", "halted"),
    source = c("exchange", "vendor"),
    precedence = 1L
  ))
  facts <- ledgr_facts(membership, status)
  report <- ledgr_facts_validate(facts, availability_test_bars())
  testthat::expect_s3_class(report, "ledgr_facts_report")
  conflict <- report$facts[report$facts$family == "trading_status", , drop = FALSE]
  testthat::expect_true(report$can_seal)
  testthat::expect_true(all(conflict$outcome == "runtime_conflict"))
  testthat::expect_true(all(conflict$reason == "status_unknown_or_conflicting"))

  resolved_status <- ledgr_facts_trading_status(data.frame(
    instrument_id = "AAA",
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    effective_to = as.POSIXct("2024-02-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
    status = c("active", "halted", "active"),
    source = c("exchange", "vendor", "authority"),
    precedence = c(1L, 1L, 5L)
  ))
  resolved_report <- ledgr_facts_validate(
    ledgr_facts(resolved_status),
    availability_test_bars()
  )
  testthat::expect_true(all(resolved_report$facts$outcome == "accepted"))

  # A higher precedence over part of the interval resolves only that part.
  partial_rows <- resolved_status$rows
  high <- partial_rows$precedence == 5L
  partial_rows$effective_from[high] <- as.POSIXct("2024-01-10", tz = "UTC")
  partial_rows$effective_to[high] <- as.POSIXct("2024-01-20", tz = "UTC")
  partial <- ledgr_facts_trading_status(data.frame(
    instrument_id = partial_rows$instrument_id,
    effective_from = partial_rows$effective_from,
    effective_to = partial_rows$effective_to,
    knowledge_time = partial_rows$knowledge_time,
    status = partial_rows$status,
    source = partial_rows$source,
    precedence = partial_rows$precedence
  ))
  partial_report <- ledgr_facts_validate(ledgr_facts(partial), availability_test_bars())
  partial_outcome <- stats::setNames(partial_report$facts$outcome, partial_report$facts$fact_id)
  testthat::expect_true(all(
    partial_outcome[partial$rows$fact_id[partial$rows$precedence == 1L]] == "runtime_conflict"
  ))
  testthat::expect_identical(
    unname(partial_outcome[partial$rows$fact_id[partial$rows$precedence == 5L]]),
    "accepted"
  )

  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    assertion = "unknown"
  ))
  audit <- ledgr_facts_validate(ledgr_facts(lifetime), availability_test_bars())
  testthat::expect_identical(audit$facts$outcome, "audit_only")
  testthat::expect_identical(audit$facts$reason, "knowledge_time_missing")
  assumed <- ledgr_facts_lifetime(
    data.frame(
      instrument_id = "AAA",
      effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
      assertion = "unknown"
    ),
    knowledge = "assume_effective"
  )
  testthat::expect_null(lifetime$metadata$knowledge_assumption)
  testthat::expect_identical(assumed$metadata$knowledge_assumption, "effective")
  assumed_report <- ledgr_facts_validate(ledgr_facts(assumed), availability_test_bars())
  testthat::expect_identical(assumed_report$facts$outcome, "accepted")
})

testthat::test_that("trading-status supersession is source-local and names an existing fact", {
  ledgr_test_claim("LCL-1901", block = "LTB-1901", rule = "contract-snapshot-point-in-time-facts",
                   kind = "negative")
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = c("AAA", "AAA"),
    effective_from = as.POSIXct(c("2024-01-01", "2024-01-02"), tz = "UTC"),
    knowledge_time = as.POSIXct(c("2023-12-31", "2024-01-02"), tz = "UTC"),
    status = c("halted", "active"),
    source = "exchange",
    fact_id = c("halt-1", "resume-1"),
    supersedes_fact_id = c(NA_character_, "halt-1")
  ))
  testthat::expect_identical(status$rows$supersedes_fact_id[[2L]], status$rows$fact_id[[1L]])

  bad <- data.frame(
    instrument_id = c("AAA", "AAA"),
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
    status = c("active", "halted"),
    source = "exchange"
  )
  ledgr_test_expect_refusal("availability-facts", "status_same_key", ledgr_facts_trading_status(bad))
  bad$fact_id <- c("one", "two")
  bad$supersedes_fact_id <- c(NA_character_, "missing")
  ledgr_test_expect_refusal("availability-facts", "status_missing_supersession", ledgr_facts_trading_status(bad))
})

testthat::test_that("row and list membership inputs normalize to the same canonical sets", {
  ledgr_test_claim("LCL-1902", block = "LTB-1902", rule = "contract-snapshot-point-in-time-facts",
                   kind = "invariant")
  effective <- as.POSIXct(c("2024-01-01", "2024-02-01"), tz = "UTC")
  knowledge <- effective - 86400
  row_form <- data.frame(
    effective_from = c(effective[[1L]], effective[[1L]], effective[[2L]]),
    knowledge_time = c(knowledge[[1L]], knowledge[[1L]], knowledge[[2L]]),
    instrument_id = c("AAA", "BBB", "BBB"),
    source = "vendor",
    stringsAsFactors = FALSE
  )
  list_form <- data.frame(
    effective_from = effective,
    knowledge_time = knowledge,
    source = "vendor",
    stringsAsFactors = FALSE
  )
  list_form$members <- list(c("AAA", "BBB"), "BBB")
  list_form$provenance <- list(list(dataset = "constituents"), list(dataset = "constituents"))
  row_form$provenance <- list(
    list(dataset = "constituents"),
    list(dataset = "constituents"),
    list(dataset = "constituents")
  )
  from_rows <- ledgr_facts_membership_snapshots(row_form, "research", complete = TRUE)
  from_lists <- ledgr_facts_membership_snapshots(list_form, "research", complete = TRUE)
  testthat::expect_identical(from_lists$headers, from_rows$headers)
  testthat::expect_identical(from_lists$rows, from_rows$rows)
  testthat::expect_identical(from_lists$fact_hash, from_rows$fact_hash)

  # character(0) is an empty set; a partial set asserts members only.
  empty <- list_form[1L, , drop = FALSE]
  empty$members <- list(character())
  empty_family <- ledgr_facts_membership_snapshots(empty, "empty", complete = TRUE)
  testthat::expect_equal(nrow(empty_family$headers), 1L)
  testthat::expect_equal(nrow(empty_family$rows), 0L)

  partial <- ledgr_facts_membership_snapshots(
    list_form[1L, , drop = FALSE],
    "partial",
    complete = FALSE
  )
  testthat::expect_false(partial$headers$complete[[1L]])
  testthat::expect_true(all(partial$rows$member))

  mixed <- list_form
  mixed$instrument_id <- c("AAA", "BBB")
  testthat::expect_error(
    ledgr_facts_membership_snapshots(mixed, "mixed"),
    class = "ledgr_fact_ambiguous_membership_shape"
  )
  invalid <- list_form[1L, , drop = FALSE]
  invalid$members <- list(c("AAA", "AAA"))
  testthat::expect_error(
    ledgr_facts_membership_snapshots(invalid, "invalid"),
    class = "ledgr_fact_invalid_membership_list"
  )
  inconsistent <- list_form
  inconsistent$effective_from[[2L]] <- inconsistent$effective_from[[1L]]
  inconsistent$knowledge_time[[2L]] <- inconsistent$knowledge_time[[1L]]
  testthat::expect_error(
    ledgr_facts_membership_snapshots(inconsistent, "inconsistent", complete = c(TRUE, FALSE)),
    class = "ledgr_fact_invalid_complete"
  )
})

testthat::test_that("daily labels map to declared session closes and the expected clock keeps sessions without bars", {
  ledgr_test_claim("LCL-1903", block = "LTB-1903", rule = "contract-snapshot-point-in-time-facts",
                   kind = "reference")
  facts <- availability_test_facts()
  report <- ledgr_facts_validate(facts, availability_test_bars())
  testthat::expect_true(report$can_seal)
  testthat::expect_identical(
    report$observations$ts_utc,
    c("2024-01-02T21:00:00Z", "2024-01-03T21:00:00Z", "2024-01-04T21:00:00Z")
  )
  testthat::expect_identical(
    format(ledgr:::ledgr_session_decision_pulses(facts), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    c("2024-01-01T21:00:00Z", "2024-01-02T21:00:00Z", "2024-01-03T21:00:00Z",
      "2024-01-04T21:00:00Z", "2024-01-05T21:00:00Z")
  )
  testthat::expect_identical(
    format(
      ledgr:::ledgr_session_execution_opportunities(
        ledgr:::ledgr_session_open_rows(facts)
      ),
      "%Y-%m-%dT%H:%M:%SZ",
      tz = "UTC"
    ),
    c("2024-01-02T14:30:00Z", "2024-01-03T14:30:00Z", "2024-01-04T14:30:00Z",
      "2024-01-05T14:30:00Z")
  )

  off_calendar <- availability_test_bars(as.Date("2024-01-02"))[1L, ]
  off_calendar$ts_utc <- as.POSIXct("2024-01-06 21:00:00", tz = "UTC")
  off_report <- ledgr_facts_validate(facts, off_calendar)
  testthat::expect_true(off_report$can_seal)
  testthat::expect_identical(off_report$observations$outcome, "accepted")
  testthat::expect_identical(
    off_report$observations$reason,
    "observed_row_outside_expectation"
  )
})

testthat::test_that("validation is a dry run that fails closed and classifies each invalid observation row", {
  ledgr_test_claim("LCL-1904", block = "LTB-1904", rule = "contract-snapshot-point-in-time-facts",
                   kind = "negative")
  facts <- availability_test_facts()
  bars <- availability_test_bars()
  bars$high[[2L]] <- 8
  report <- ledgr_facts_validate(facts, bars)
  testthat::expect_false(report$can_seal)
  testthat::expect_identical(report$observations$outcome[[2L]], "quarantine_candidate")
  testthat::expect_identical(report$observations$reason[[2L]], "ohlc_invalid")

  report_q <- ledgr_facts_validate(facts, bars, invalid_observations = "quarantine")
  testthat::expect_true(report_q$can_seal)
  testthat::expect_identical(report_q$summary$n[report_q$summary$category == "observations_quarantine_candidate"], 1L)
  testthat::expect_false(any(c("con", "db_path", "snapshot_id") %in% names(report_q)))

  instruments <- data.frame(instrument_id = "BBB")
  testthat::expect_false(ledgr_facts_validate(facts, bars, instruments)$can_seal)

  # A fractional-second timestamp is invalid for its own row only.
  stamped <- availability_test_bars()
  stamped$ts_utc <- as.POSIXct(
    paste(as.character(stamped$ts_utc), "21:00:00"),
    tz = "UTC"
  )
  stamped$ts_utc[[2L]] <- stamped$ts_utc[[2L]] + 0.5
  stamped_report <- ledgr_facts_validate(
    facts,
    stamped,
    invalid_observations = "quarantine"
  )
  testthat::expect_true(stamped_report$can_seal)
  testthat::expect_identical(stamped_report$observations$outcome, c(
    "accepted", "quarantine_candidate", "accepted"
  ))
  testthat::expect_identical(
    stamped_report$observations$reason,
    c("accepted", "timestamp_invalid", "accepted")
  )
})

# Several snapshots, a reopen and a store tamper.
# ledgr-test-profile: review
testthat::test_that("explicit quarantine is hashed, reopenable and publicly readable as stored", {
  ledgr_test_claim("LCL-0062", block = "LTB-0062", rule = "contract-snapshot-point-in-time-facts",
                   kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  facts <- availability_test_facts()
  bars <- availability_test_bars()
  bars$high[[2L]] <- 8
  unknown <- bars[1L, , drop = FALSE]
  unknown$instrument_id <- "UNKNOWN"
  bars <- rbind(bars, unknown)
  instruments <- data.frame(instrument_id = "AAA", stringsAsFactors = FALSE)

  testthat::expect_error(
    ledgr_snapshot_from_df(
      bars,
      instruments_df = instruments,
      db_path = db_path,
      facts = facts
    ),
    class = "ledgr_availability_validation_failed"
  )
  con <- ledgr_db_init(db_path)
  testthat::expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshots")$n[[1L]], 0)
  DBI::dbDisconnect(con, shutdown = TRUE)

  snapshot <- ledgr_snapshot_from_df(
    bars,
    instruments_df = instruments,
    db_path = db_path,
    facts = facts,
    invalid_observations = "quarantine"
  )
  printed <- paste(capture.output(print(snapshot)), collapse = "\n")
  testthat::expect_match(printed, "Fact families:", fixed = TRUE)
  testthat::expect_match(printed, "Quarantined:  2", fixed = TRUE)
  id <- snapshot$snapshot_id
  hash <- ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  changed_bars <- bars
  changed_bars$high[[2L]] <- 7
  changed_snapshot <- ledgr_snapshot_from_df(
    changed_bars,
    instruments_df = instruments,
    facts = facts,
    invalid_observations = "quarantine"
  )
  on.exit(ledgr_snapshot_close(changed_snapshot), add = TRUE)
  testthat::expect_false(
    identical(ledgr_snapshot_info(changed_snapshot)$snapshot_hash[[1L]], hash)
  )
  ledgr_snapshot_close(snapshot)
  reopened <- ledgr_snapshot_open(db_path, id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened), add = TRUE)
  con <- ledgr:::get_connection(reopened)
  stored_bars <- DBI::dbGetQuery(
    con,
    "SELECT * FROM snapshot_bars WHERE snapshot_id = ? ORDER BY ts_utc",
    params = list(id)
  )
  quarantine <- ledgr:::ledgr_snapshot_availability_read(con, id)$snapshot_observation_quarantine
  public_quarantine <- ledgr_snapshot_quarantine(reopened)
  testthat::expect_equal(nrow(stored_bars), 2L)
  testthat::expect_equal(nrow(quarantine), 2L)
  testthat::expect_setequal(quarantine$reason, c("ohlc_invalid", "instrument_unknown"))
  testthat::expect_identical(public_quarantine$disposition, c("excluded", "excluded"))
  stored_columns <- setdiff(names(public_quarantine), "disposition")
  testthat::expect_identical(
    as.data.frame(public_quarantine)[, stored_columns, drop = FALSE],
    quarantine[, stored_columns, drop = FALSE]
  )
  testthat::expect_true(any(grepl('"high":8', quarantine$original_row_json, fixed = TRUE)))
  testthat::expect_identical(
    DBI::dbGetQuery(
      con,
      "SELECT instrument_id FROM snapshot_instruments WHERE snapshot_id = ?",
      params = list(id)
    )$instrument_id,
    "AAA"
  )
  testthat::expect_identical(ledgr_snapshot_info(reopened)$snapshot_hash[[1L]], hash)

  DBI::dbExecute(
    con,
    "UPDATE snapshot_observation_quarantine SET reason = 'tampered' WHERE snapshot_id = ?",
    params = list(id)
  )
  testthat::expect_error(ledgr_snapshot_validate(reopened), class = "ledgr_invalid_snapshot")

  clean <- ledgr_snapshot_from_df(
    availability_test_bars(),
    facts = facts
  )
  on.exit(ledgr_snapshot_close(clean), add = TRUE)
  empty <- ledgr_snapshot_quarantine(clean)
  testthat::expect_s3_class(empty, "tbl_df")
  testthat::expect_identical(nrow(empty), 0L)
  testthat::expect_identical(names(empty), names(public_quarantine))
})

testthat::test_that("quarantine requires declared sessions and never hides duplicates or an empty valid partition", {
  ledgr_test_claim("LCL-1905", block = "LTB-1905", rule = "contract-snapshot-point-in-time-facts",
                   kind = "negative")
  bars <- availability_test_bars()
  ledgr_test_expect_refusal("availability-facts", "quarantine_without_sessions",
                            ledgr_snapshot_from_df(bars, invalid_observations = "quarantine"))
  duplicated <- rbind(bars, bars[1L, , drop = FALSE])
  ledgr_test_expect_refusal("availability-facts", "quarantine_duplicate_key",
    ledgr_snapshot_from_df(duplicated, facts = availability_test_facts(), invalid_observations = "quarantine"))
  all_bad <- bars
  all_bad$high <- 0
  ledgr_test_expect_refusal("availability-facts", "quarantine_no_valid_row",
    ledgr_snapshot_from_df(all_bad, facts = availability_test_facts(), invalid_observations = "quarantine"))
})
