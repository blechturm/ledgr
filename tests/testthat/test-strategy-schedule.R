# Strategy schedules: declarations and the one compiler that maps them onto
# the parent session axis (contracts.md#contract-execution-fold-core),
# schedule identity beside the strategy's own (#contract-execution-identity)
# and the persisted schedule evidence readers disclose and check
# (#contract-persistence-run-discovery).
# Reference: literal due masks, canonical JSON, hashes and disclosure lines.
# Invariant: serialization round trips and identity separation.
# Negative: refusal classes of malformed declarations and tampered evidence.
# Not tested here: compile-once, the stage bypass of a skip, skip valuation
# evidence and orchestration carriers (test-fold-strategy-outputs.R).

schedule_test_axis <- function() {
  dates <- as.Date(c(
    "2024-01-30", "2024-01-31", "2024-02-01", "2024-02-02",
    "2024-02-05", "2024-02-29", "2024-03-01", "2024-03-04"
  ))
  data.frame(
    session_date = dates,
    status = "open",
    session_close = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"),
    stringsAsFactors = FALSE
  )
}

# Review profile as the accepted disposition placed it (no fixture, about 0.1 s).
# ledgr-test-profile: review
testthat::test_that("public schedule constructors make inert declarations that survive serialization and JSON, and malformed ones refuse", {
  ledgr_test_claim("LCL-0492", block = "LTB-0501", rule = "contract-execution-fold-core", kind = "invariant")
  rules <- list(
    ledgr_schedule_month_start(), ledgr_schedule_month_end(),
    ledgr_schedule_week_start(), ledgr_schedule_quarter_start(),
    ledgr_schedule_year_start(),
    ledgr_schedule_weekday("wednesday"), ledgr_schedule_month_day(15),
    ledgr_schedule_dates(as.Date(c("2024-02-03", "2024-02-03"))),
    ledgr_schedule_from_param("when")
  )

  for (rule in rules) {
    validated <- ledgr:::ledgr_schedule_validate(rule)
    testthat::expect_identical(unserialize(serialize(validated, NULL)), validated)
    json_declaration <- ledgr:::ledgr_json_read_nested(
      as.character(canonical_json(unclass(rule)))
    )
    testthat::expect_identical(
      unclass(ledgr:::ledgr_schedule_validate(json_declaration)),
      unclass(ledgr:::ledgr_schedule_validate(rule))
    )
  }
  testthat::expect_error(
    ledgr:::ledgr_schedule_validate(
      list(type_id = "month_start", version = 1.5, args = list())
    ),
    class = "ledgr_invalid_strategy_schedule"
  )
  malformed_dates <- list(
    list(type_id = "dates", version = 1L, args = list(dates = "foo")),
    list(type_id = "dates", version = 1L, args = list(dates = "2024-13-45")),
    list(type_id = "dates", version = 1L, args = list(dates = "2024-01-05junk")),
    list(type_id = "dates", version = 1L, args = list(dates = "2024-01-05"), extra = TRUE)
  )
  for (declaration in malformed_dates) {
    testthat::expect_error(
      ledgr:::ledgr_schedule_validate(declaration),
      class = "ledgr_invalid_strategy_schedule"
    )
  }
})

# Review profile as the accepted disposition placed it (compiler calls, no run).
# ledgr-test-profile: review
testthat::test_that("one compiler maps fixed, date, parameter, weekday and month-day schedules onto the parent session axis with exact boundaries and refusals", {
  ledgr_test_claim("LCL-0493", block = "LTB-0502", rule = "contract-execution-fold-core", kind = "reference")
  sessions <- schedule_test_axis()
  pulses <- sessions$session_close[c(2L, 3L, 5L, 6L, 7L)]
  compile <- function(rule, params = list()) {
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(rule), params, sessions, pulses
    )$decision_due
  }

  # Jan 31 is not a month start; Feb 1 and Mar 1 are. Feb 29 is a month end,
  # while the partial executable range does not turn its final pulse into one.
  testthat::expect_identical(
    compile(ledgr_schedule_month_start()),
    c(FALSE, TRUE, FALSE, FALSE, TRUE)
  )
  testthat::expect_identical(
    compile(ledgr_schedule_month_end()),
    c(TRUE, FALSE, FALSE, TRUE, FALSE)
  )
  testthat::expect_identical(
    compile(ledgr_schedule_week_start()),
    c(FALSE, FALSE, TRUE, TRUE, FALSE)
  )
  testthat::expect_identical(
    compile(ledgr_schedule_dates(as.Date(c("2024-02-03", "2024-02-04")))),
    c(FALSE, FALSE, TRUE, FALSE, FALSE)
  )
  testthat::expect_identical(
    compile(ledgr_schedule_from_param("when"), list(when = "month_start")),
    compile(ledgr_schedule_month_start())
  )
  compile_slice <- function(rule, pulse_index) {
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(rule), list(), sessions, sessions$session_close[pulse_index]
    )$decision_due
  }
  testthat::expect_identical(
    compile_slice(ledgr_schedule_month_start(), 3:4),
    c(TRUE, FALSE)
  )
  testthat::expect_identical(
    compile_slice(ledgr_schedule_month_end(), 5:6),
    c(FALSE, TRUE)
  )
  testthat::expect_identical(
    compile_slice(ledgr_schedule_month_end(), 8L),
    FALSE
  )
  testthat::expect_identical(
    compile(ledgr_schedule_dates(sessions$session_date[[1L]])),
    rep(FALSE, length(pulses))
  )

  boundary_sessions <- data.frame(
    session_date = as.Date(c("2023-12-29", "2024-01-02", "2024-03-28", "2024-04-01")),
    status = "open",
    session_close = as.POSIXct(
      paste(c("2023-12-29", "2024-01-02", "2024-03-28", "2024-04-01"), "21:00:00"),
      tz = "UTC"
    )
  )
  boundary_compile <- function(rule) {
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(rule), list(), boundary_sessions, boundary_sessions$session_close
    )$decision_due
  }
  testthat::expect_identical(
    boundary_compile(ledgr_schedule_quarter_start()),
    c(FALSE, TRUE, FALSE, TRUE)
  )
  testthat::expect_identical(
    boundary_compile(ledgr_schedule_year_start()),
    c(FALSE, TRUE, FALSE, FALSE)
  )
  for (token in ledgr:::ledgr_schedule_fixed_types) {
    direct <- do.call(get(paste0("ledgr_schedule_", token)), list())
    testthat::expect_identical(
      compile(ledgr_schedule_from_param("when"), list(when = token)),
      compile(direct)
    )
  }
  long_dates <- seq(as.Date("2023-12-01"), as.Date("2025-02-28"), by = "day")
  long_dates <- long_dates[!as.POSIXlt(long_dates)$wday %in% c(0L, 6L)]
  long_sessions <- data.frame(
    session_date = long_dates,
    status = "open",
    session_close = as.POSIXct(paste(long_dates, "21:00:00"), tz = "UTC")
  )
  parameter_masks <- lapply(ledgr:::ledgr_schedule_fixed_types, function(token) {
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_from_param("when")), list(when = token),
      long_sessions, long_sessions$session_close
    )$decision_due
  })
  testthat::expect_length(unique(vapply(
    parameter_masks, function(mask) paste(as.integer(mask), collapse = ""), character(1)
  )), length(ledgr:::ledgr_schedule_fixed_types))

  testthat::expect_error(
    compile(ledgr_schedule_dates(as.Date("2025-01-01"))),
    class = "ledgr_schedule_date_out_of_range"
  )
  testthat::expect_error(
    compile(ledgr_schedule_from_param("when"), list()),
    class = "ledgr_schedule_param_unresolved"
  )
  for (bad in list("week_end", 1L, NA_character_, c("month_start", "month_end"))) {
    testthat::expect_error(
      compile(ledgr_schedule_from_param("when"), list(when = bad)),
      class = "ledgr_schedule_param_unresolved"
    )
  }
  testthat::expect_error(
    compile(ledgr_schedule_dates(as.Date("2023-01-01"))),
    class = "ledgr_schedule_date_out_of_range"
  )
  testthat::expect_error(
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_month_start()), list(), NULL, pulses
    ),
    class = "ledgr_schedule_sessions_required"
  )
  duplicated <- c(pulses[[1L]], pulses[[1L]])
  testthat::expect_error(
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_month_start()), list(), sessions, duplicated
    ),
    class = "ledgr_schedule_intraday_unsupported"
  )
  distinct_intraday <- sort(c(pulses[[1L]] - 60, pulses[[1L]]))
  testthat::expect_error(
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_month_start()), list(), sessions, distinct_intraday
    ),
    class = "ledgr_schedule_intraday_unsupported"
  )
  duplicate_sessions <- rbind(sessions, sessions[1L, , drop = FALSE])
  testthat::expect_error(
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_month_start()), list(), duplicate_sessions, pulses
    ),
    class = "ledgr_schedule_axis_invalid"
  )
  testthat::expect_error(
    ledgr:::ledgr_compile_strategy_schedule(
      unclass(ledgr_schedule_month_start()), list(), sessions,
      pulses + 60
    ),
    class = "ledgr_schedule_axis_invalid"
  )
  absent <- ledgr:::ledgr_compile_strategy_schedule(NULL, list(), NULL, pulses)
  testthat::expect_null(absent$decision_due)
  testthat::expect_identical(absent$decision_pulse_count, length(pulses))
  testthat::expect_identical(absent$scheduled_skip_count, 0L)

  # Weekday and month-day anchors resolve to the first open session on or
  # after them inside the same week or month; earlier declarations keep
  # their canonical JSON and hashes.
  sessions_from_dates <- function(dates) {
    data.frame(
      session_date = dates,
      status = "open",
      session_close = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"),
      stringsAsFactors = FALSE
    )
  }
  due_dates <- function(rule, dates, pulse_dates = dates) {
    sessions <- sessions_from_dates(dates)
    pulse_index <- match(pulse_dates, dates)
    compiled <- ledgr:::ledgr_compile_strategy_schedule(
      unclass(rule), list(), sessions, sessions$session_close[pulse_index]
    )
    as.Date(format(pulse_dates[compiled$decision_due], "%Y-%m-%d"))
  }

  seven_day_dates <- seq(as.Date("2024-01-01"), as.Date("2024-01-07"), by = "day")
  for (index in seq_along(ledgr:::ledgr_schedule_weekday_tokens)) {
    token <- ledgr:::ledgr_schedule_weekday_tokens[[index]]
    testthat::expect_identical(
      due_dates(ledgr_schedule_weekday(token), seven_day_dates),
      as.Date(format(seven_day_dates[index], "%Y-%m-%d")),
      info = token
    )
  }

  weekday_dates <- as.Date(c(
    "2024-01-01", "2024-01-02", "2024-01-03", "2024-01-04",
    "2024-01-08", "2024-01-09", "2024-01-10", "2024-01-11"
  ))
  testthat::expect_identical(
    due_dates(ledgr_schedule_weekday("friday"), weekday_dates),
    as.Date(character())
  )
  testthat::expect_identical(
    due_dates(ledgr_schedule_weekday("monday"), weekday_dates),
    as.Date(c("2024-01-01", "2024-01-08"))
  )
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_weekday("wednesday"),
      as.Date(c("2024-01-01", "2024-01-02", "2024-01-04", "2024-01-05"))
    ),
    as.Date("2024-01-04")
  )
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_weekday("wednesday"),
      as.Date(c("2024-01-04", "2024-01-05", "2024-01-08", "2024-01-10"))
    ),
    as.Date("2024-01-10")
  )
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_weekday("wednesday"),
      as.Date(c("2024-01-03", "2024-01-04", "2024-01-08", "2024-01-10"))
    ),
    as.Date(c("2024-01-03", "2024-01-10"))
  )
  long_weekdays <- seq(as.Date("2024-01-01"), as.Date("2024-01-18"), by = "day")
  long_weekdays <- long_weekdays[as.integer(format(long_weekdays, "%u")) <= 5L]
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_weekday("wednesday"),
      long_weekdays,
      long_weekdays[long_weekdays >= as.Date("2024-01-11")]
    ),
    as.Date("2024-01-17")
  )

  calendar_dates <- seq(as.Date("2024-01-01"), as.Date("2024-04-30"), by = "day")
  calendar_dates <- calendar_dates[as.integer(format(calendar_dates, "%u")) <= 5L]
  month_cases <- list(
    `1` = as.Date(c("2024-01-01", "2024-02-01", "2024-03-01", "2024-04-01")),
    `15` = as.Date(c("2024-01-15", "2024-02-15", "2024-03-15", "2024-04-15")),
    `28` = as.Date(c("2024-01-29", "2024-02-28", "2024-03-28", "2024-04-29")),
    `29` = as.Date(c("2024-01-29", "2024-02-29", "2024-03-29", "2024-04-29")),
    `30` = as.Date(c("2024-01-30", "2024-04-30")),
    `31` = as.Date("2024-01-31")
  )
  for (day in names(month_cases)) {
    testthat::expect_identical(
      due_dates(ledgr_schedule_month_day(as.integer(day)), calendar_dates),
      month_cases[[day]],
      info = day
    )
  }
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_month_day(15),
      calendar_dates[calendar_dates >= as.Date("2024-01-16")]
    )[1L],
    as.Date("2024-02-15")
  )
  testthat::expect_identical(
    due_dates(
      ledgr_schedule_month_day(15),
      calendar_dates[calendar_dates >= as.Date("2024-01-15")]
    )[1L],
    as.Date("2024-01-15")
  )
  january <- calendar_dates[format(calendar_dates, "%Y-%m") == "2024-01"]
  testthat::expect_identical(
    due_dates(ledgr_schedule_month_day(1), january),
    as.Date("2024-01-01")
  )
  testthat::expect_identical(
    due_dates(ledgr_schedule_month_start(), january),
    as.Date(character())
  )

  testthat::expect_identical(
    unclass(ledgr_schedule_month_day(15)),
    unclass(ledgr_schedule_month_day(15L))
  )
  round_trip <- ledgr:::ledgr_json_read_nested(as.character(canonical_json(
    unclass(ledgr_schedule_month_day(15))
  )))
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(round_trip)),
    unclass(ledgr_schedule_month_day(15L))
  )
  testthat::expect_identical(
    ledgr:::ledgr_strategy_schedule_label(ledgr_schedule_weekday("wednesday")),
    "wednesday"
  )
  testthat::expect_identical(
    ledgr:::ledgr_strategy_schedule_label(ledgr_schedule_month_day(15)),
    "month day 15"
  )

  for (bad in list("Wednesday", "funday", NA_character_, c("monday", "tuesday"))) {
    testthat::expect_error(
      ledgr_schedule_weekday(bad),
      "exactly one of: monday, tuesday, wednesday, thursday, friday, saturday, sunday",
      class = "ledgr_invalid_strategy_schedule"
    )
  }
  for (bad in list(0, 32, 1.5, NA_real_, "15", c(15, 16))) {
    testthat::expect_error(
      ledgr_schedule_month_day(bad),
      "one whole number from 1 through 31",
      class = "ledgr_invalid_strategy_schedule"
    )
  }
  testthat::expect_error(
    ledgr:::ledgr_schedule_validate(list(
      type_id = "weekday", version = 1L, args = list(day = "Wednesday")
    )),
    class = "ledgr_invalid_strategy_schedule"
  )
  testthat::expect_error(
    ledgr:::ledgr_schedule_validate(list(
      type_id = "month_day", version = 1L, args = list(day = 32)
    )),
    class = "ledgr_invalid_strategy_schedule"
  )

  old_rules <- list(
    month_start = ledgr_schedule_month_start(),
    month_end = ledgr_schedule_month_end(),
    week_start = ledgr_schedule_week_start(),
    quarter_start = ledgr_schedule_quarter_start(),
    year_start = ledgr_schedule_year_start(),
    dates = ledgr_schedule_dates(as.Date("2024-01-05")),
    param = ledgr_schedule_from_param("when")
  )
  old_json <- c(
    month_start = '{"args":[],"type_id":"month_start","version":1}',
    month_end = '{"args":[],"type_id":"month_end","version":1}',
    week_start = '{"args":[],"type_id":"week_start","version":1}',
    quarter_start = '{"args":[],"type_id":"quarter_start","version":1}',
    year_start = '{"args":[],"type_id":"year_start","version":1}',
    dates = '{"args":{"dates":"2024-01-05"},"type_id":"dates","version":1}',
    param = '{"args":{"name":"when"},"type_id":"param","version":1}'
  )
  old_hashes <- c(
    month_start = "2764ab3064839f43dc7bff55101ce2da5bef1b7aba95344b8a647ee8c795c432",
    month_end = "06b70481ba748ef9f0dac2c5d47d7bcf6195894474de8144aa87578aace43504",
    week_start = "223c74557f761049094c7dc391327c134b68c218b43b41a64c518c932075a55e",
    quarter_start = "93df3cb4e876a4706a75cd23ad91903c553771cdf31c26e05aedc0de1fe659e8",
    year_start = "2df9e2d9bf595db35a967cb902bacf45b008f72302e4a3c297aad7d1a409c661",
    dates = "29701d4a33267c968d9caf36dd5096f072cff76c11ee643692895c53d7f516cb",
    param = "fce98ddc8161d67402fff61e67b7863f774eb46da56da510f9dc0ed0dcec6bfb"
  )
  testthat::expect_identical(
    vapply(old_rules, function(rule) as.character(canonical_json(unclass(rule))), character(1)),
    old_json
  )
  testthat::expect_identical(
    vapply(old_rules, ledgr:::ledgr_strategy_schedule_hash, character(1)),
    old_hashes
  )
  testthat::expect_false(identical(
    ledgr:::ledgr_strategy_schedule_hash(ledgr_schedule_weekday("monday")),
    ledgr:::ledgr_strategy_schedule_hash(ledgr_schedule_weekday("tuesday"))
  ))
  testthat::expect_false(identical(
    ledgr:::ledgr_strategy_schedule_hash(ledgr_schedule_month_day(15)),
    ledgr:::ledgr_strategy_schedule_hash(ledgr_schedule_month_day(16))
  ))

  compiler_source <- paste(
    deparse(body(ledgr:::ledgr_compile_strategy_schedule)),
    collapse = "\n"
  )
  testthat::expect_false(grepl("grepl(\"_start$\"", compiler_source, fixed = TRUE))
  testthat::expect_false(grepl("weekdays(", compiler_source, fixed = TRUE))
  testthat::expect_false(grepl("for (", compiler_source, fixed = TRUE))
})

# Review profile as the accepted disposition placed it (one history fixture, no run).
# ledgr-test-profile: review
testthat::test_that("a schedule changes schedule identity while the strategy's ID, parameters, provenance and preflight stay those of the undecorated function", {
  ledgr_test_claim("LCL-0494", block = "LTB-0503", rule = "contract-execution-identity", kind = "invariant")
  strategy <- function(ctx, params) ctx$hold()
  fixture <- ws42_history_fixture(strategy = strategy, features = list())
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  month <- ws42_with_schedule(fixture$exp, ledgr_schedule_month_start())$strategy
  year <- ws42_with_schedule(fixture$exp, ledgr_schedule_year_start())$strategy
  plain <- ledgr:::ledgr_strategy_spec(strategy)
  month_spec <- ledgr:::ledgr_strategy_spec(month)
  year_spec <- ledgr:::ledgr_strategy_spec(year)

  testthat::expect_identical(month_spec$id, plain$id)
  testthat::expect_identical(month_spec$params, plain$params)
  testthat::expect_identical(month_spec$provenance, plain$provenance)
  testthat::expect_identical(year_spec$provenance, plain$provenance)
  testthat::expect_false(identical(
    month_spec$strategy_schedule,
    year_spec$strategy_schedule
  ))
  testthat::expect_identical(
    ledgr_strategy_preflight(month),
    ledgr_strategy_preflight(strategy)
  )
  tier3 <- function(ctx, params) missing_user_helper(ctx)
  testthat::expect_false(ledgr_strategy_preflight(tier3)$allowed)
})

# Four durable runs on three history fixtures, with reopens of tampered stores.
# ledgr-test-profile: review
testthat::test_that("the current schema stores, reopens and discloses a run's schedule and counts, and readers refuse tampered schedule evidence", {
  ledgr_test_claim("LCL-0497", block = "LTB-0506", rule = "contract-persistence-run-discovery", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
    "fault_before_append", "targets_wrong_refusal"))
  strategy <- function(ctx, params) {
    list(targets = ctx$hold(), intent_reason = "rebalanced")
  }
  fixture <- ws42_history_fixture(
    strategy = strategy,
    features = list(),
    schedule = ledgr_schedule_week_start()
  )
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  run <- ledgr_run(fixture$exp, run_id = "scheduled-persistence")
  on.exit(close(run), add = TRUE)

  opened <- ledgr:::ledgr_run_store_open(fixture$snapshot$db_path)
  provenance <- DBI::dbGetQuery(
    opened$con,
    "SELECT schedule_json, schedule_hash FROM run_provenance WHERE run_id = ?",
    params = list(run$run_id)
  )
  telemetry <- DBI::dbGetQuery(
    opened$con,
    "SELECT pulse_count, decision_pulse_count, scheduled_skip_count FROM run_telemetry WHERE run_id = ?",
    params = list(run$run_id)
  )
  ledgr:::ledgr_run_store_close(opened)
  declaration <- unclass(ledgr_schedule_week_start())
  testthat::expect_identical(
    provenance$schedule_json[[1]],
    ledgr:::ledgr_strategy_schedule_json(declaration)
  )
  testthat::expect_identical(
    provenance$schedule_hash[[1]],
    ledgr:::ledgr_strategy_schedule_hash(declaration)
  )
  testthat::expect_identical(
    as.integer(telemetry$decision_pulse_count + telemetry$scheduled_skip_count),
    as.integer(telemetry$pulse_count)
  )

  info <- ledgr_run_info(fixture$snapshot, run$run_id)
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(info$strategy_schedule)),
    unclass(ledgr:::ledgr_schedule_validate(declaration))
  )
  recovered <- ledgr_run_strategy(fixture$snapshot, run$run_id, trust = TRUE)
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(recovered$strategy_schedule)),
    declaration
  )
  testthat::expect_null(attr(recovered$strategy_function, "ledgr_schedule", exact = TRUE))
  testthat::expect_false(inherits(recovered$strategy_function, "ledgr_scheduled_strategy"))
  rebuilt <- ws42_with_schedule(
    fixture$exp,
    recovered$strategy_schedule,
    strategy = recovered$strategy_function
  )
  testthat::expect_identical(
    ledgr:::ledgr_strategy_schedule_hash(rebuilt$schedule),
    provenance$schedule_hash[[1L]]
  )
  reopened <- ledgr_run_open(fixture$snapshot, run$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(reopened$config$strategy_schedule)),
    unclass(ledgr:::ledgr_schedule_validate(declaration))
  )

  schedule_surfaces <- list(
    experiment = capture.output(print(fixture$exp)),
    plan = capture.output(print(ledgr_experiment_plan(fixture$exp))),
    info = capture.output(print(info)),
    run = capture.output(print(reopened)),
    summary = capture.output(summary(reopened))
  )
  for (surface in names(schedule_surfaces)) {
    text <- schedule_surfaces[[surface]]
    testthat::expect_true(
      any(grepl("Strategy schedule: week start", text, fixed = TRUE)),
      info = surface
    )
  }
  for (text in schedule_surfaces[c("info", "run", "summary")]) {
    expected_counts <- sprintf(
      "Decision pulses: %d; scheduled skips: %d",
      info$decision_pulse_count,
      info$scheduled_skip_count
    )
    testthat::expect_true(expected_counts %in% text)
  }

  mutate_store <- function(sql, params = list()) {
    store <- ledgr:::ledgr_run_store_open(fixture$snapshot$db_path)
    on.exit(ledgr:::ledgr_run_store_close(store))
    DBI::dbExecute(store$con, sql, params = c(params, list(run$run_id)))
    invisible(NULL)
  }
  restore_provenance <- function() {
    mutate_store(
      "UPDATE run_provenance SET schedule_json = ?, schedule_hash = ? WHERE run_id = ?",
      list(provenance$schedule_json[[1L]], provenance$schedule_hash[[1L]])
    )
    mutate_store(
      "UPDATE run_telemetry SET decision_pulse_count = ?, scheduled_skip_count = ? WHERE run_id = ?",
      list(telemetry$decision_pulse_count[[1L]], telemetry$scheduled_skip_count[[1L]])
    )
  }
  expect_readers_refuse <- function() {
    testthat::expect_error(
      ledgr_run_info(fixture$snapshot, run$run_id),
      class = "ledgr_schedule_identity_mismatch"
    )
    testthat::expect_error(
      ledgr_run_open(fixture$snapshot, run$run_id),
      class = "ledgr_schedule_identity_mismatch"
    )
    testthat::expect_error(
      ledgr_run_strategy(fixture$snapshot, run$run_id),
      class = "ledgr_schedule_identity_mismatch"
    )
    testthat::expect_error(
      print(run),
      class = "ledgr_schedule_identity_mismatch"
    )
    testthat::expect_error(
      summary(run),
      class = "ledgr_schedule_identity_mismatch"
    )
  }

  mutate_store(
    "UPDATE run_provenance SET schedule_json = NULL WHERE run_id = ?"
  )
  expect_readers_refuse()
  restore_provenance()

  mutate_store(
    "UPDATE run_provenance SET schedule_hash = NULL WHERE run_id = ?"
  )
  expect_readers_refuse()
  restore_provenance()

  mutate_store(
    "UPDATE run_provenance SET schedule_json = '{' WHERE run_id = ?"
  )
  expect_readers_refuse()
  restore_provenance()

  forged <- unclass(ledgr_schedule_month_start())
  mutate_store(
    "UPDATE run_provenance SET schedule_json = ?, schedule_hash = ? WHERE run_id = ?",
    list(
      ledgr:::ledgr_strategy_schedule_json(forged),
      ledgr:::ledgr_strategy_schedule_hash(forged)
    )
  )
  expect_readers_refuse()
  restore_provenance()

  mutate_store(
    "UPDATE run_telemetry SET decision_pulse_count = NULL WHERE run_id = ?"
  )
  testthat::expect_error(
    ledgr_run_info(fixture$snapshot, run$run_id),
    class = "ledgr_schedule_identity_mismatch"
  )
  testthat::expect_error(
    ledgr_run_open(fixture$snapshot, run$run_id),
    class = "ledgr_schedule_identity_mismatch"
  )
  testthat::expect_error(
    print(run),
    class = "ledgr_schedule_identity_mismatch"
  )
  testthat::expect_error(
    summary(run),
    class = "ledgr_schedule_identity_mismatch"
  )
  restore_provenance()

  mutate_store(
    "UPDATE run_telemetry SET scheduled_skip_count = NULL WHERE run_id = ?"
  )
  testthat::expect_error(
    ledgr_run_info(fixture$snapshot, run$run_id),
    class = "ledgr_schedule_identity_mismatch"
  )
  restore_provenance()

  mutate_store(
    "UPDATE run_telemetry SET decision_pulse_count = -1 WHERE run_id = ?"
  )
  testthat::expect_error(
    ledgr_run_info(fixture$snapshot, run$run_id),
    class = "ledgr_schedule_identity_mismatch"
  )
  restore_provenance()

  mutate_store("UPDATE runs SET status = 'RUNNING' WHERE run_id = ?")
  finalized <- ledgr_run(fixture$exp, run_id = run$run_id)
  on.exit(close(finalized), add = TRUE)
  finalized_info <- ledgr_run_info(fixture$snapshot, run$run_id)
  testthat::expect_identical(
    finalized_info$decision_pulse_count,
    as.integer(telemetry$decision_pulse_count[[1L]])
  )
  testthat::expect_identical(
    finalized_info$scheduled_skip_count,
    as.integer(telemetry$scheduled_skip_count[[1L]])
  )

  mutate_store("UPDATE runs SET status = 'RUNNING' WHERE run_id = ?")
  mutate_store("DELETE FROM run_telemetry WHERE run_id = ?")
  unfinished_info <- ledgr_run_info(fixture$snapshot, run$run_id)
  testthat::expect_identical(unfinished_info$status, "RUNNING")
  testthat::expect_true(is.na(unfinished_info$decision_pulse_count))
  testthat::expect_true(is.na(unfinished_info$scheduled_skip_count))
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(unfinished_info$strategy_schedule)),
    declaration
  )

  unresolved <- ws42_history_fixture(
    strategy = function(ctx, params) ctx$hold(),
    features = list(),
    schedule = ledgr_schedule_from_param("when")
  )
  on.exit(ledgr_snapshot_close(unresolved$snapshot), add = TRUE)
  testthat::expect_error(
    ledgr_run(
      unresolved$exp,
      params = list(when = "bogus"),
      run_id = "scheduled-failed-before-counts"
    ),
    class = "ledgr_schedule_param_unresolved"
  )
  failed_info <- ledgr_run_info(
    unresolved$snapshot,
    "scheduled-failed-before-counts"
  )
  testthat::expect_identical(failed_info$status, "FAILED")
  testthat::expect_match(failed_info$error_msg, "supported fixed schedule")
  testthat::expect_true(is.na(failed_info$decision_pulse_count))
  testthat::expect_true(is.na(failed_info$scheduled_skip_count))
  testthat::expect_identical(
    unclass(ledgr:::ledgr_schedule_validate(failed_info$strategy_schedule)),
    unclass(ledgr_schedule_from_param("when"))
  )

  plain <- ws42_history_fixture(
    strategy = function(ctx, params) ctx$hold(),
    features = list()
  )
  on.exit(ledgr_snapshot_close(plain$snapshot), add = TRUE)
  plain_run <- ledgr_run(plain$exp, run_id = "unscheduled-print-no-schedule-read")
  on.exit(close(plain_run), add = TRUE)
  schedule_reads <- 0L
  testthat::local_mocked_bindings(
    ledgr_run_schedule_evidence = function(...) {
      schedule_reads <<- schedule_reads + 1L
      stop("unscheduled print read schedule evidence")
    },
    .package = "ledgr"
  )
  invisible(capture.output(print(plain_run)))
  testthat::expect_identical(schedule_reads, 0L)
})
