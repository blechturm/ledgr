# Fact inspection and calendar adapters
# (contracts.md#contract-availability-fact-inspection): the retrospective
# history, the causal cutoff resolution and its membership precedence, the
# curated prints, sealed-snapshot reads and the qlcal session adapter.
#
# Reference: literal members, reasons, evidence IDs, session rows and printed
# column orders written from the inputs.
# Invariant: inspection leaves its inputs, the snapshot's tables, the RNG
# state and the caller's connection unchanged.
# Negative: the pin's recorded class chain and literal message for invalid
# arguments (fixtures/availability-facts/refusals.csv); the contracted
# refusal classes for a tampered snapshot and an unsealed one.
#
# Not tested here: fact construction and validation
# (test-availability-facts.R), activation of the declared-session clock by
# facts (test-availability-activation.R) and the fold's own membership and
# session reads (test-fold-availability.R).

availability_inspection_membership <- function() {
  ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = c("AAA", "BBB", "CCC", "DDD", "EEE"),
      effective_from = as.POSIXct(c(
        "2024-01-01", "2024-01-01", "2024-02-01", "2024-01-01", "2024-01-01"
      ), tz = "UTC"),
      knowledge_time = as.POSIXct(c(
        "2023-12-31", "2023-12-31", "2024-01-01", "2024-02-01", NA
      ), tz = "UTC"),
      member = c(TRUE, FALSE, TRUE, TRUE, TRUE),
      source = "vendor",
      stringsAsFactors = FALSE
    ),
    universe_id = "research"
  )
}

availability_inspection_sessions <- function(start = as.Date("2024-01-01"), days = 5L) {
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

availability_inspection_bars <- function(date = as.Date("2024-01-02")) {
  data.frame(
    instrument_id = "AAA",
    ts_utc = date,
    open = 10, high = 11, low = 9, close = 10, volume = 100,
    stringsAsFactors = FALSE
  )
}

# Four set headers supplied out of order (a later partial set, an older
# complete set, an early partial set, the current complete set) and one
# set-less interval assertion.
membership_precedence_data <- function() {
  at <- as.POSIXct(c(
    "2024-01-01", "2024-01-20", "2024-02-01", "2024-03-01"
  ), tz = "UTC")
  headers <- data.frame(
    universe_id = "research",
    set_id = c("later", "complete_old", "early", "complete"),
    effective_from = at[c(4L, 2L, 1L, 3L)],
    knowledge_time = at[c(4L, 2L, 1L, 3L)] - 86400,
    complete = c(FALSE, TRUE, FALSE, TRUE),
    provenance_json = "{}",
    source = "vendor",
    stringsAsFactors = FALSE
  )
  rows <- data.frame(
    fact_id = c(
      "f-later", "f-complete-old", "f-early", "f-complete", "f-interval"
    ),
    instrument_id = c("BBB", "OLD", "EARLY", "AAA", "INTERVAL"),
    universe_id = "research",
    set_id = c("later", "complete_old", "early", "complete", NA_character_),
    effective_from = as.POSIXct(c(
      "2024-03-01", "2024-01-20", "2024-01-01", "2024-02-01",
      "2024-01-15"
    ), tz = "UTC"),
    effective_to = as.POSIXct(rep(NA_real_, 5L), origin = "1970-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct(c(
      "2024-02-29", "2024-01-19", "2023-12-31", "2024-01-31",
      "2024-01-14"
    ), tz = "UTC"),
    member = TRUE,
    provenance_json = "{}",
    source = "vendor",
    stringsAsFactors = FALSE
  )
  list(membership_sets = headers, membership = rows)
}

testthat::test_that("history is retrospective while cutoff resolution uses only knowable evidence", {
  ledgr_test_claim("LCL-1906", block = "LTB-1906", rule = "contract-availability-fact-inspection",
                   kind = "reference")
  membership <- availability_inspection_membership()
  facts <- ledgr_facts(membership)
  history <- ledgr_facts_history(facts, "membership", "research")
  testthat::expect_s3_class(history, "ledgr_facts_history")
  testthat::expect_s3_class(history$rows, "tbl_df")
  testthat::expect_s3_class(history$evidence, "tbl_df")
  testthat::expect_equal(nrow(history$rows), 5L)
  testthat::expect_setequal(history$rows$instrument_id, c("AAA", "BBB", "CCC", "DDD", "EEE"))
  testthat::expect_output(print(history), "Rows:   5", fixed = TRUE)
  bounded <- ledgr_facts_history(
    facts,
    "membership",
    "research",
    instruments = c("AAA", "CCC"),
    from = "2024-01-15T00:00:00Z",
    to = "2024-03-01T00:00:00Z"
  )
  testthat::expect_setequal(bounded$rows$instrument_id, c("AAA", "CCC"))

  requested <- c("AAA", "BBB", "CCC", "DDD", "EEE", "ZZZ", "AAA")
  resolved <- ledgr_facts_resolve(
    facts,
    "membership",
    "research",
    as.POSIXct("2024-01-15", tz = "UTC"),
    requested
  )
  testthat::expect_s3_class(resolved, "ledgr_facts_resolution")
  testthat::expect_identical(
    resolved$rows$instrument_id,
    c("AAA", "BBB", "CCC", "DDD", "EEE", "ZZZ")
  )
  testthat::expect_identical(resolved$rows$member, c(TRUE, FALSE, NA, NA, NA, NA))
  testthat::expect_identical(
    resolved$rows$reason,
    c(
      "member_asserted", "nonmember_asserted",
      rep("unknown_no_usable_evidence", 4L)
    )
  )
  testthat::expect_setequal(resolved$evidence$instrument_id, c("AAA", "BBB"))
  testthat::expect_false(any(grepl("CCC|DDD|EEE", resolved$rows$evidence_ids)))
  testthat::expect_false(any(resolved$evidence$instrument_id %in% c("CCC", "DDD", "EEE")))
  testthat::expect_output(print(resolved), "ledgr facts resolution", fixed = TRUE)

  # Default resolution enumerates current members only.
  default <- ledgr_facts_resolve(
    membership,
    "membership",
    "research",
    "2024-01-15T00:00:00Z"
  )
  testthat::expect_identical(default$rows$instrument_id, "AAA")
})

testthat::test_that("membership resolution applies the last complete set, later changes and set-less assertions, citing the set for omissions", {
  ledgr_test_claim("LCL-0146", block = "LTB-0146", rule = "contract-availability-fact-inspection",
                   kind = "reference")
  data <- membership_precedence_data()
  at <- as.POSIXct("2024-03-15", tz = "UTC")
  requested <- c("EARLY", "OLD", "AAA", "BBB", "INTERVAL", "UNKNOWN")
  result <- ledgr:::ledgr_membership_resolve_at(
    data,
    "research",
    at,
    requested
  )
  testthat::expect_identical(result$rows$instrument_id, requested)
  testthat::expect_identical(
    result$rows$member,
    c(FALSE, FALSE, TRUE, TRUE, TRUE, FALSE)
  )
  testthat::expect_identical(
    result$rows$reason,
    c(
      "omitted_from_complete_set",
      "omitted_from_complete_set",
      "member_asserted",
      "member_asserted",
      "member_asserted",
      "omitted_from_complete_set"
    )
  )
  testthat::expect_identical(
    result$rows$evidence_ids,
    c(
      "set:complete",
      "set:complete",
      "set:complete|fact:f-complete",
      "set:later|fact:f-later",
      "fact:f-interval",
      "set:complete"
    )
  )
  before <- ledgr:::ledgr_membership_resolve_at(
    data,
    "research",
    as.POSIXct("2023-12-01", tz = "UTC"),
    requested
  )
  testthat::expect_true(all(is.na(before$rows$member)))
  testthat::expect_true(all(before$rows$reason == "unknown_no_usable_evidence"))

  # Through the public reader, a complete set omits BBB citing the set header;
  # a partial set leaves BBB unknown.
  input <- data.frame(
    effective_from = as.POSIXct("2024-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
    stringsAsFactors = FALSE
  )
  input$members <- list("AAA")
  complete <- ledgr_facts_membership_snapshots(input, "complete", complete = TRUE)
  partial <- ledgr_facts_membership_snapshots(input, "partial", complete = FALSE)
  complete_result <- ledgr_facts_resolve(
    complete, "membership", "complete", "2024-01-15T00:00:00Z", c("AAA", "BBB")
  )
  partial_result <- ledgr_facts_resolve(
    partial, "membership", "partial", "2024-01-15T00:00:00Z", c("AAA", "BBB")
  )
  testthat::expect_identical(complete_result$rows$member, c(TRUE, FALSE))
  testthat::expect_identical(
    complete_result$rows$reason[[2L]],
    "omitted_from_complete_set"
  )
  testthat::expect_match(complete_result$rows$evidence_ids[[2L]], "^set:")
  testthat::expect_false(any(
    complete_result$evidence$evidence_type == "membership_assertion" &
      complete_result$evidence$instrument_id == "BBB"
  ))
  testthat::expect_identical(partial_result$rows$member, c(TRUE, NA))
})

testthat::test_that("session history and resolution read civil dates and need an exact cutoff instant", {
  ledgr_test_claim("LCL-1907", block = "LTB-1907", rule = "contract-availability-fact-inspection",
                   kind = "reference")
  sessions <- ledgr_facts_sessions(
    availability_inspection_sessions(start = as.Date("2024-01-01"), days = 5L),
    "XNYS",
    timezone = "America/New_York"
  )
  history <- ledgr_facts_history(
    sessions,
    "sessions",
    "XNYS",
    from = as.Date("2024-01-02"),
    to = as.Date("2024-01-04")
  )
  testthat::expect_identical(history$rows$session_date, as.Date("2024-01-02") + 0:2)
  testthat::expect_error(
    ledgr_facts_history(sessions, "sessions", "XNYS", instruments = "AAA"),
    class = "ledgr_facts_inspection_invalid_args"
  )
  resolved <- ledgr_facts_resolve(
    sessions,
    "sessions",
    "XNYS",
    "2024-01-02T17:00:00Z"
  )
  testthat::expect_identical(resolved$rows$status, "open")
  testthat::expect_identical(resolved$rows$reason, "session_asserted")
  testthat::expect_equal(nrow(resolved$evidence), 1L)
  testthat::expect_error(
    ledgr_facts_resolve(sessions, "sessions", "XNYS", as.Date("2024-01-02")),
    class = "ledgr_facts_inspection_invalid_args"
  )
  testthat::expect_error(
    ledgr_facts_resolve(sessions, "sessions", "missing", "2024-01-02T17:00:00Z"),
    class = "ledgr_facts_scope_not_found"
  )
})

testthat::test_that("inspection prints curated columns without mutating results, deriving knowledge time from supporting evidence only", {
  ledgr_test_claim("LCL-1908", block = "LTB-1908", rule = "contract-availability-fact-inspection",
                   kind = "reference")
  membership <- availability_inspection_membership()
  membership_history <- ledgr_facts_history(membership, "membership", "research")
  membership_resolution <- ledgr_facts_resolve(
    membership,
    "membership",
    "research",
    "2024-01-15T00:00:00Z",
    c("AAA", "CCC")
  )
  sessions <- ledgr_facts_sessions(
    availability_inspection_sessions(as.Date("2024-01-02"), 2L),
    "XNYS",
    timezone = "America/New_York"
  )
  session_history <- ledgr_facts_history(sessions, "sessions", "XNYS")
  session_resolution <- ledgr_facts_resolve(
    sessions, "sessions", "XNYS", "2024-01-02T17:00:00Z"
  )
  future_rows <- data.frame(
    session_date = as.Date("2024-01-02"),
    status = "open",
    session_open = "09:30:00",
    session_close = "16:00:00",
    knowledge_time = as.POSIXct("2024-01-02 08:00:00", tz = "UTC"),
    stringsAsFactors = FALSE
  )
  future_sessions <- ledgr_facts_sessions(
    future_rows, "XNYS", timezone = "UTC"
  )
  future_resolution <- ledgr_facts_resolve(
    future_sessions, "sessions", "XNYS", "2024-01-02T07:00:00Z"
  )
  testthat::expect_identical(nrow(future_resolution$evidence), 0L)
  results <- list(
    membership_history, membership_resolution, session_history,
    session_resolution, future_resolution
  )
  before <- lapply(results, serialize, connection = NULL)
  output <- lapply(results, function(result) utils::capture.output(print(result)))
  after <- lapply(results, serialize, connection = NULL)

  testthat::expect_identical(after, before)
  testthat::expect_match(
    paste(output[[1L]], collapse = "\n"),
    "evidence_type.+instrument_id.+member.+effective_from.+knowledge_time.+complete"
  )
  testthat::expect_match(
    paste(output[[2L]], collapse = "\n"),
    "instrument_id.+member.+reason"
  )
  testthat::expect_match(
    paste(output[[3L]], collapse = "\n"),
    "session_date.+status.+session_open.+session_close.+knowledge_time"
  )
  testthat::expect_match(
    paste(output[[4L]], collapse = "\n"),
    "session_date.+status.+session_open.+session_close.+reason.+knowledge_time"
  )
  testthat::expect_match(paste(output[[4L]], collapse = "\n"), "2023-12-01")
  testthat::expect_match(
    paste(output[[4L]], collapse = "\n"),
    "knowledge_time is derived from $evidence; it is not stored in $rows.",
    fixed = TRUE
  )
  testthat::expect_match(paste(output[[5L]], collapse = "\n"), "not_yet_knowable")
  testthat::expect_match(paste(output[[5L]], collapse = "\n"), "NA")
  testthat::expect_no_match(paste(output[[5L]], collapse = "\n"), "2024-01-02 08:00")
  for (printed in output) {
    text <- paste(printed, collapse = "\n")
    testthat::expect_match(text, "Rows:", fixed = TRUE)
    testthat::expect_match(text, "Omitted stored columns:", fixed = TRUE)
    testthat::expect_match(text, "Full rows remain in $rows", fixed = TRUE)
  }

  # Evidence the row does not cite does not set the derived knowledge time.
  supporting_time <- as.POSIXct("2024-01-01 08:00:00", tz = "UTC")
  unsupported_time <- as.POSIXct("2024-01-02 08:00:00", tz = "UTC")
  result <- list(
    rows = tibble::tibble(evidence_ids = "session:XNYS:2024-01-02"),
    evidence = tibble::tibble(
      evidence_id = c("session:XNYS:2024-01-02", "future:unsupported"),
      knowledge_time = c(supporting_time, unsupported_time)
    )
  )
  testthat::expect_identical(
    ledgr_facts_resolution_knowledge_time(result),
    supporting_time
  )
})

testthat::test_that("invalid inspection argument combinations refuse with the typed inspection error", {
  ledgr_test_claim("LCL-1909", block = "LTB-1909", rule = "contract-availability-fact-inspection",
                   kind = "negative")
  membership <- availability_inspection_membership()
  ledgr_test_expect_refusal("availability-facts", "history_unsupported_family",
                            ledgr_facts_history(membership, "status", "research"))
  ledgr_test_expect_refusal("availability-facts", "history_empty_instruments",
                            ledgr_facts_history(membership, "membership", "research", instruments = character()))
  ledgr_test_expect_refusal("availability-facts", "history_reversed_range",
    ledgr_facts_history(membership, "membership", "research", from = "2024-02-01T00:00:00Z", to = "2024-01-01T00:00:00Z"))
  ledgr_test_expect_refusal("availability-facts", "resolve_date_only_cutoff",
                            ledgr_facts_resolve(membership, "membership", "research", "2024-01-15"))
  ledgr_test_expect_refusal("availability-facts", "resolve_not_facts",
                            ledgr_facts_resolve(data.frame(), "membership", "research", "2024-01-15T00:00:00Z"))
})

# A sealed snapshot, two reopens and a store tamper.
# ledgr-test-profile: review
testthat::test_that("sealed snapshot inspection verifies its evidence, writes nothing and closes only its own connections", {
  ledgr_test_claim("LCL-1910", block = "LTB-1910", rule = "contract-availability-fact-inspection",
                   kind = "invariant")
  membership <- availability_inspection_membership()
  bars <- availability_inspection_bars(as.Date("2024-01-02"))
  instruments <- data.frame(
    instrument_id = c("AAA", "BBB", "CCC", "DDD", "EEE"),
    stringsAsFactors = FALSE
  )
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    bars,
    instruments_df = instruments,
    facts = ledgr_facts(membership),
    db_path = db_path
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  in_memory <- ledgr_facts_resolve(
    membership, "membership", "research", "2024-01-15T00:00:00Z", c("AAA", "BBB", "ZZZ")
  )
  con <- ledgr:::get_connection(snapshot)
  before_tables <- ledgr:::ledgr_snapshot_availability_read(con, snapshot$snapshot_id)
  set.seed(2708)
  rng_before <- .Random.seed
  from_snapshot <- ledgr_facts_resolve(
    snapshot, "membership", "research", "2024-01-15T00:00:00Z", c("AAA", "BBB", "ZZZ")
  )
  testthat::expect_true(DBI::dbIsValid(con))
  testthat::expect_identical(from_snapshot$rows, in_memory$rows)
  testthat::expect_identical(from_snapshot$evidence, in_memory$evidence)
  testthat::expect_identical(from_snapshot$metadata$source, "snapshot")
  testthat::expect_identical(from_snapshot$metadata$snapshot_id, snapshot$snapshot_id)
  testthat::expect_identical(.Random.seed, rng_before)
  testthat::expect_identical(
    ledgr:::ledgr_snapshot_availability_read(con, snapshot$snapshot_id),
    before_tables
  )
  testthat::expect_false(any(c("callback", "strategy") %in% names(formals(ledgr_facts_resolve))))

  ledgr_snapshot_close(snapshot)
  reopened <- ledgr_snapshot_open(db_path, snapshot$snapshot_id, verify = FALSE)
  reopened_result <- ledgr_facts_resolve(
    reopened, "membership", "research", "2024-01-15T00:00:00Z", c("AAA", "BBB")
  )
  testthat::expect_identical(reopened_result$rows, in_memory$rows[1:2, ])
  state <- ledgr:::snapshot_state(reopened)
  testthat::expect_null(state$con)

  corrupt <- ledgr_snapshot_open(db_path, snapshot$snapshot_id, verify = FALSE)
  corrupt_con <- ledgr:::get_connection(corrupt)
  DBI::dbExecute(
    corrupt_con,
    "UPDATE snapshot_membership SET member = FALSE WHERE snapshot_id = ? AND instrument_id = 'AAA'",
    params = list(snapshot$snapshot_id)
  )
  ledgr:::ledgr_snapshot_verified_reset()
  testthat::expect_error(
    ledgr_facts_resolve(corrupt, "membership", "research", "2024-01-15T00:00:00Z"),
    class = "ledgr_facts_snapshot_hash_mismatch"
  )
  ledgr_snapshot_close(corrupt)

  created_path <- tempfile(fileext = ".duckdb")
  created_con <- ledgr_db_init(created_path)
  created_id <- ledgr_snapshot_create(created_con)
  DBI::dbDisconnect(created_con, shutdown = TRUE)
  created <- ledgr:::new_ledgr_snapshot(created_path, created_id)
  testthat::expect_error(
    ledgr_facts_history(created, "membership", "research"),
    class = "ledgr_facts_snapshot_not_sealed"
  )
})

# Needs qlcal; seven snapshot builds and two plans.
# ledgr-test-profile: review
testthat::test_that("the qlcal adapter materializes closures and complete overrides into hashed calendar metadata", {
  ledgr_test_claim("LCL-1911", block = "LTB-1911", rule = "contract-availability-fact-inspection",
                   kind = "reference")
  testthat::skip_if_not_installed("qlcal")
  calendar <- qlcal::getCalendar("UnitedStates/NYSE")
  global_before <- qlcal::getId()
  overrides <- data.frame(
    session_date = as.Date("2024-07-03"),
    status = "open",
    session_open = "09:30:00",
    session_close = "13:00:00",
    stringsAsFactors = FALSE
  )
  family <- ledgr_facts_sessions_qlcal(
    calendar,
    from = as.Date("2024-07-03"),
    to = as.Date("2024-07-05"),
    venue_id = "XNYS",
    timezone = "America/New_York",
    session_open = "09:30:00",
    session_close = "16:00:00",
    overrides = overrides,
    provenance = list(source = "test-calendar")
  )
  testthat::expect_identical(qlcal::getId(), global_before)
  testthat::expect_identical(family$rows$session_date, as.Date("2024-07-03") + 0:2)
  testthat::expect_identical(family$rows$status, c("open", "closed", "open"))
  testthat::expect_identical(
    format(family$rows$session_close[[1L]], "%H:%M:%S", tz = "America/New_York"),
    "13:00:00"
  )
  testthat::expect_identical(family$metadata$schedule_basis, "generated")
  testthat::expect_identical(family$metadata$calendar_id, "UnitedStates/NYSE")
  testthat::expect_identical(family$metadata$provider, "qlcal")
  testthat::expect_identical(family$metadata$adapter_normalization_version, 1L)
  testthat::expect_false("generated_at" %in% names(family$metadata))
  testthat::expect_false(any(vapply(family, inherits, logical(1), "externalptr")))

  duplicate <- rbind(overrides, overrides)
  testthat::expect_error(
    ledgr_facts_sessions_qlcal(
      calendar, as.Date("2024-07-03"), as.Date("2024-07-05"), "XNYS",
      "America/New_York", "09:30:00", "16:00:00", overrides = duplicate
    ),
    class = "ledgr_session_override_invalid"
  )
  outside <- overrides
  outside$session_date <- as.Date("2024-07-06")
  testthat::expect_error(
    ledgr_facts_sessions_qlcal(
      calendar, as.Date("2024-07-03"), as.Date("2024-07-05"), "XNYS",
      "America/New_York", "09:30:00", "16:00:00", overrides = outside
    ),
    class = "ledgr_session_override_invalid"
  )
  testthat::expect_error(
    ledgr_facts_sessions_qlcal(
      "UnitedStates/NYSE", as.Date("2024-07-03"), as.Date("2024-07-05"), "XNYS",
      "America/New_York", "09:30:00", "16:00:00"
    ),
    class = "ledgr_session_adapter_invalid"
  )

  # Knowledge basis, hours, overrides and provider version each change the
  # fact hash and the snapshot hash; rebuilding the same input does not.
  make_family <- function(close = "16:00:00",
                          knowledge = "assume_effective",
                          knowledge_time = NULL,
                          overrides = NULL) {
    ledgr_facts_sessions_qlcal(
      calendar,
      as.Date("2024-07-01"),
      as.Date("2024-07-03"),
      "XNYS",
      "America/New_York",
      "09:30:00",
      close,
      knowledge = knowledge,
      knowledge_time = knowledge_time,
      overrides = overrides,
      provenance = list(source = "test-calendar")
    )
  }
  assumed <- make_family()
  evidenced <- make_family(
    knowledge = "evidenced",
    knowledge_time = as.POSIXct("2024-01-01", tz = "UTC")
  )
  different_hours <- make_family(close = "15:59:00")
  override <- data.frame(
    session_date = as.Date("2024-07-03"), status = "open",
    session_open = "09:30:00", session_close = "13:00:00"
  )
  different_override <- make_family(overrides = override)
  testthat::expect_length(unique(c(
    assumed$fact_hash,
    evidenced$fact_hash,
    different_hours$fact_hash,
    different_override$fact_hash
  )), 4L)

  changed_metadata <- assumed$metadata
  changed_metadata$provider_version <- "different"
  changed_provider <- ledgr:::ledgr_new_fact_family(
    assumed$family,
    assumed$scope_id,
    assumed$rows,
    assumed$headers,
    changed_metadata
  )
  testthat::expect_false(identical(changed_provider$fact_hash, assumed$fact_hash))
  testthat::expect_identical(make_family()$fact_hash, assumed$fact_hash)

  open_bars <- function(family) {
    dates <- family$rows$session_date[family$rows$status == "open"]
    data.frame(
      instrument_id = "AAA",
      ts_utc = dates,
      open = seq_along(dates) + 99,
      high = seq_along(dates) + 100,
      low = seq_along(dates) + 98,
      close = seq_along(dates) + 99,
      volume = 100
    )
  }
  snapshot_hash <- function(family) {
    snapshot <- ledgr_snapshot_from_df(open_bars(family), facts = ledgr_facts(family), price_basis = "split_adjusted")
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  }
  hashes <- vapply(
    list(assumed, evidenced, different_hours, different_override, changed_provider),
    snapshot_hash,
    character(1)
  )
  testthat::expect_length(unique(hashes), 5L)
  testthat::expect_identical(snapshot_hash(make_family()), hashes[[1L]])

  # The plan discloses the generated schedule, and an assumed knowledge clock,
  # as assumption-backed.
  make_plan <- function(family) {
    snapshot <- ledgr_snapshot_from_df(open_bars(family), facts = ledgr_facts(family), price_basis = "split_adjusted")
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot,
      function(ctx, params) ctx$hold(),
      valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero()
    )
    ledgr_experiment_plan(experiment)
  }
  assumed_plan <- make_plan(assumed)
  evidenced_plan <- make_plan(evidenced)
  session_row <- assumed_plan$checks[assumed_plan$checks$family == "sessions", ]
  evidenced_row <- evidenced_plan$checks[evidenced_plan$checks$family == "sessions", ]
  testthat::expect_identical(session_row$status, "assumption_backed")
  testthat::expect_identical(
    session_row$assumption_reasons,
    "knowledge_assume_effective|generated_schedule"
  )
  testthat::expect_identical(evidenced_row$status, "assumption_backed")
  testthat::expect_identical(evidenced_row$assumption_reasons, "generated_schedule")
})

# A fresh R process; qlcal stays in Suggests.
# ledgr-test-profile: review
testthat::test_that("materialized qlcal sessions reopen, inspect and run in a fresh process that never loads qlcal", {
  ledgr_test_claim("LCL-1912", block = "LTB-1912", rule = "contract-availability-fact-inspection",
                   kind = "negative")
  testthat::skip_on_covr()
  testthat::skip_if_not_installed("qlcal")
  testthat::skip_if_not_installed("pkgload")
  family <- ledgr_facts_sessions_qlcal(
    qlcal::getCalendar("UnitedStates/NYSE"),
    as.Date("2024-07-01"),
    as.Date("2024-07-03"),
    "XNYS",
    "America/New_York",
    "09:30:00",
    "16:00:00",
    provenance = list(source = "test-calendar")
  )
  open_dates <- family$rows$session_date[family$rows$status == "open"]
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(data.frame(
    instrument_id = "AAA",
    ts_utc = open_dates,
    open = 100 + seq_along(open_dates),
    high = 101 + seq_along(open_dates),
    low = 99 + seq_along(open_dates),
    close = 100 + seq_along(open_dates),
    volume = 100
  ), facts = ledgr_facts(family), db_path = db_path, price_basis = "split_adjusted")
  snapshot_id <- snapshot$snapshot_id
  ledgr_snapshot_close(snapshot)

  script <- tempfile(fileext = ".R")
  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  installed_root <- normalizePath(system.file(package = "ledgr"), winslash = "/")
  writeLines(c(
    "args <- commandArgs(trailingOnly = TRUE)",
    "if (file.exists(file.path(args[[1L]], 'DESCRIPTION')) && !identical(Sys.getenv('R_COVR'), 'true')) {",
    "  pkgload::load_all(args[[1L]], quiet = TRUE)",
    "} else {",
    "  library(ledgr, lib.loc = dirname(args[[4L]]))",
    "}",
    "stopifnot(!'qlcal' %in% loadedNamespaces())",
    "snapshot <- ledgr_snapshot_open(args[[2L]], args[[3L]], verify = TRUE)",
    "history <- ledgr_facts_history(snapshot, 'sessions', 'XNYS')",
    "stopifnot(nrow(history$rows) == 3L)",
    "experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$hold(),",
    "  valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())",
    "run <- ledgr_run(experiment)",
    "stopifnot(ledgr_run_info(snapshot, run$run_id)$status == 'DONE')",
    "close(run)",
    "ledgr_snapshot_close(snapshot)",
    "stopifnot(!'qlcal' %in% loadedNamespaces())",
    "cat('DONE')"
  ), script)
  output <- ledgr_test_system2(
    file.path(R.home("bin"), "Rscript"),
    c(
      shQuote(script), shQuote(root), shQuote(db_path), shQuote(snapshot_id),
      shQuote(installed_root)
    ),
    stdout = TRUE,
    stderr = TRUE
  )
  testthat::expect_identical(attr(output, "status"), NULL)
  testthat::expect_match(paste(output, collapse = "\n"), "DONE", fixed = TRUE)
})
