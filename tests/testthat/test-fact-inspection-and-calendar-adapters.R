# contracts.md#contract-availability-fact-inspection
# References: literal bitemporal membership states, evidence and UTC instants.

test_that("history retains future assertions and resolution returns requested true false and unknown states", {
  rows <- data.frame(instrument_id = c("A", "B", "C", "D"), member = c(TRUE, FALSE, TRUE, TRUE),
    effective_from = as.POSIXct(c("2020-01-01", "2020-01-01", "2020-02-01", "2020-01-01"), tz = "UTC"),
    knowledge_time = as.POSIXct(c("2019-12-31", "2019-12-31", "2019-12-31", "2020-02-01"), tz = "UTC"))
  facts <- ledgr::ledgr_facts_membership_intervals(rows, "U")
  history <- ledgr::ledgr_facts_history(facts, "membership", "U")
  expect_s3_class(history, "ledgr_facts_history")
  expect_setequal(history$rows$instrument_id, c("A", "B", "C", "D"))
  resolved <- ledgr::ledgr_facts_resolve(facts, "membership", "U", "2020-01-15T00:00:00Z",
    c("D", "B", "A", "C", "missing", "A"))
  expect_s3_class(resolved, "ledgr_facts_resolution")
  expect_identical(resolved$rows$instrument_id, c("D", "B", "A", "C", "missing"))
  expect_identical(resolved$rows$member, c(NA, FALSE, TRUE, NA, NA))
  expect_identical(resolved$rows$reason,
    c("unknown_no_usable_evidence", "nonmember_asserted", "member_asserted", rep("unknown_no_usable_evidence", 2)))
  expect_setequal(resolved$evidence$instrument_id, c("A", "B"))
  expect_identical(ledgr::ledgr_facts_resolve(facts, "membership", "U", "2020-01-15T00:00:00Z")$rows$instrument_id, "A")
  empty <- ledgr::ledgr_facts_resolve(facts, "membership", "U", "2019-12-01T00:00:00Z")
  expect_equal(nrow(empty$rows), 0L)
  expect_type(empty$rows$instrument_id, "character")
  expect_type(empty$rows$member, "logical")
  expect_s3_class(empty$evidence, "tbl_df")
  expect_identical(unserialize(serialize(resolved$metadata, NULL)), resolved$metadata)
  before <- resolved
  expect_output(print(resolved), "Rows:", fixed = TRUE)
  expect_identical(resolved, before)
  expect_error(ledgr::ledgr_facts_resolve(facts, "membership", "U", as.Date("2020-01-15")),
    "full UTC instant", class = "ledgr_facts_inspection_invalid_args")
  expect_error(ledgr::ledgr_facts_history(facts, "other", "U"), class = "ledgr_facts_inspection_invalid_args")
  expect_error(ledgr::ledgr_facts_history(facts, "membership", "absent"), class = "ledgr_facts_scope_not_found")
})

test_that("complete-set omission cites its header while a later partial set and setless assertion add members", {
  sets <- availability_membership(list(c("A", "old"), "A", "B"), complete = c(TRUE, TRUE, FALSE))
  interval <- ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = "I", member = TRUE,
    effective_from = as.POSIXct("2020-01-01", tz = "UTC"), knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")), "U")
  # The resolver's ordinary normalized input allows snapshot and interval rows together.
  data <- list(membership_sets = sets$headers, membership = rbind(sets$rows, interval$rows))
  result <- ledgr:::ledgr_membership_resolve_at(data, "U", as.POSIXct("2020-01-04", tz = "UTC"),
    c("old", "B", "I", "A", "absent"))
  expect_identical(result$rows$member, c(FALSE, TRUE, TRUE, TRUE, FALSE))
  expect_identical(result$rows$evidence_ids[c(1, 5)], c("set:set-2", "set:set-2"))
  expect_false(any(result$evidence$instrument_id %in% c("old", "absent"), na.rm = TRUE))
  partial <- availability_membership(list("A"), complete = FALSE)
  unknown <- ledgr::ledgr_facts_resolve(partial, "membership", "U", "2020-01-04T00:00:00Z", c("A", "B"))
  expect_identical(unknown$rows$member, c(TRUE, NA))
})

test_that("civil sessions cross DST with exact UTC instants and resolution knowledge is presentation-only", {
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2024-03-08") + 0:3,
    status = c("open", "closed", "closed", "open"),
    session_open = c("09:30:00", NA, NA, "09:30:00"), session_close = c("16:00:00", NA, NA, "16:00:00"),
    knowledge_time = as.POSIXct("2024-03-01", tz = "UTC")), "NY", timezone = "America/New_York")
  history <- ledgr::ledgr_facts_history(sessions, "sessions", "NY", from = as.Date("2024-03-08"), to = as.Date("2024-03-11"))
  expect_identical(history$rows$session_open[c(1, 4)],
    as.POSIXct(c("2024-03-08 14:30:00", "2024-03-11 13:30:00"), tz = "UTC"))
  expect_identical(history$rows$session_close[c(1, 4)],
    as.POSIXct(c("2024-03-08 21:00:00", "2024-03-11 20:00:00"), tz = "UTC"))
  resolved <- ledgr::ledgr_facts_resolve(sessions, "sessions", "NY", "2024-03-11T21:00:00Z")
  expect_false("knowledge_time" %in% names(resolved$rows))
  before <- resolved
  expect_output(print(resolved), "knowledge_time", fixed = TRUE)
  expect_output(print(resolved), "evidence", fixed = TRUE)
  expect_identical(resolved, before)
  expect_error(ledgr::ledgr_facts_resolve(sessions, "sessions", "NY", "2024-03-11T21:00:00Z", "AAA"),
    class = "ledgr_facts_inspection_invalid_args")
})

test_that("snapshot fact inspection leaves stored rows and caller connections unchanged and closes its own connection", {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- availability_snapshot(families = list(availability_membership(list("AAA"))), db_path = path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  before <- DBI::dbGetQuery(con, "SELECT * FROM snapshot_membership ORDER BY fact_id")
  resolved <- ledgr::ledgr_facts_resolve(snapshot, "membership", "U", "2020-01-02T00:00:00Z", c("AAA", "absent"))
  expect_identical(resolved$rows$member, c(TRUE, FALSE))
  expect_true(DBI::dbIsValid(con))
  expect_identical(DBI::dbGetQuery(con, "SELECT * FROM snapshot_membership ORDER BY fact_id"), before)
  expect_equal(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  id <- snapshot$snapshot_id
  ledgr::ledgr_snapshot_close(snapshot)
  reopened <- ledgr::ledgr_snapshot_open(path, id, verify = FALSE)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  expect_identical(ledgr::ledgr_facts_resolve(reopened, "membership", "U", "2020-01-02T00:00:00Z",
    c("AAA", "absent"))$rows, resolved$rows)
  expect_null(ledgr:::snapshot_state(reopened)$con)
  # Tamper at the persistent dependency boundary, then force a fresh verification.
  own <- ledgr:::get_connection(reopened)
  DBI::dbExecute(own, "UPDATE snapshot_membership SET member = FALSE")
  ledgr:::ledgr_snapshot_verified_reset()
  expect_error(ledgr::ledgr_facts_resolve(reopened, "membership", "U", "2020-01-02T00:00:00Z"),
    class = "ledgr_facts_snapshot_hash_mismatch")
})

test_that("synthetic point-in-time inputs are deterministic, calendar-first and locate each teaching case", {
  ids <- paste0("EX", 1:4)
  inputs <- ledgr::ledgr_sim_pit_inputs(ids, "2020-01-01", "2020-01-31", seed = 7L)
  expect_identical(names(inputs), c("bars", "instruments", "sessions", "membership", "lifetime", "trading_status",
    "corporate_actions", "recipe", "cases"))
  expect_identical(ledgr::ledgr_sim_pit_inputs(ids, "2020-01-01", "2020-01-31", seed = 7L), inputs)
  # A changed seed changes prices and volumes only.
  reseeded <- ledgr::ledgr_sim_pit_inputs(ids, "2020-01-01", "2020-01-31", seed = 8L)
  expect_identical(reseeded[names(inputs) != "bars"], inputs[names(inputs) != "bars"])
  expect_identical(reseeded$bars[c("ts_utc", "instrument_id")], inputs$bars[c("ts_utc", "instrument_id")])
  expect_true(all(reseeded$bars$close != inputs$bars$close))
  # January 2020 weekdays: the 4th (Jan 6) closes the venue, the 7th (Jan 9)
  # misses EX4's print, the 10th (Jan 14) delists EX1, the 3rd (Jan 3) halts
  # EX2 and the 8th (Jan 10) pays EX3's dividend.
  # Dates compare as days (integer- or double-backed Date), exactly.
  expect_equal(inputs$cases, data.frame(type = c("venue_closure", "missing_observation", "delisting", "halt",
    "cash_dividend"), instrument_id = c(NA, "EX4", "EX1", "EX2", "EX3"),
    date = as.Date(c("2020-01-06", "2020-01-09", "2020-01-14", "2020-01-03", "2020-01-10"))), tolerance = 0)
  closed <- inputs$sessions$session_date[inputs$sessions$status == "closed"]
  expect_equal(closed, as.Date(c("2020-01-04", "2020-01-05", "2020-01-06", "2020-01-11", "2020-01-12",
    "2020-01-18", "2020-01-19", "2020-01-25", "2020-01-26")), tolerance = 0)
  close_at <- function(day) as.POSIXct(paste0("2020-01-", day, " 16:00:00"), tz = "UTC")
  bar_days <- function(id) format(inputs$bars$ts_utc[inputs$bars$instrument_id == id], "%d")
  # 22 open sessions: EX1 stops after its delisting close, EX2 skips the
  # halted Jan 7 and EX4 misses Jan 9.
  expect_identical(nrow(inputs$bars), 73L)
  expect_identical(tail(bar_days("EX1"), 1L), "14")
  expect_identical(bar_days("EX2")[1:5], c("01", "02", "03", "08", "09"))
  expect_false("09" %in% bar_days("EX4"))
  expect_identical(length(bar_days("EX3")), 22L)
  halt <- inputs$trading_status[inputs$trading_status$status == "halted", ]
  expect_identical(halt[c("instrument_id", "effective_from", "effective_to", "knowledge_time")],
    data.frame(instrument_id = "EX2", effective_from = close_at("03"), effective_to = close_at("08"),
      knowledge_time = close_at("07"), row.names = 5L))
  delisted <- inputs$lifetime[inputs$lifetime$assertion == "known_inactive", ]
  expect_identical(c(delisted$instrument_id, delisted$terminal_event), c("EX1", "delisted"))
  expect_identical(delisted$effective_from, close_at("14"))
  dividend <- inputs$corporate_actions
  expect_identical(c(dividend$parent_instrument_id, dividend$subtype), c("EX3", "ordinary_cash_dividend"))
  expect_identical(dividend$entitlement_time, close_at("10"))
  expect_identical(dividend$gross_cash_per_parent_unit, 0.75)
})

test_that("the shipped point-in-time demo is its recorded generator recipe and runs through a sealed, reopened snapshot", {
  demo <- ledgr::ledgr_demo_pit_inputs
  # The recipe of data-raw/make_demo_pit_inputs.R.
  expect_identical(demo, ledgr::ledgr_sim_pit_inputs(sprintf("DEMO_%02d", 1:5), from = "2020-01-01", to = "2020-01-31",
    seed = 1702L, venue_id = "DEMO_VENUE", universe_id = "demo_members", timezone = "America/New_York"))
  recipe <- demo$recipe$constructors
  facts <- ledgr::ledgr_facts(
    ledgr::ledgr_facts_sessions(demo$sessions, venue_id = recipe$sessions$venue_id, knowledge = recipe$sessions$knowledge,
      timezone = recipe$sessions$timezone),
    ledgr::ledgr_facts_membership_snapshots(demo$membership, universe_id = recipe$membership$universe_id,
      complete = recipe$membership$complete, knowledge = recipe$membership$knowledge),
    ledgr::ledgr_facts_trading_status(demo$trading_status, knowledge = recipe$trading_status$knowledge),
    ledgr::ledgr_facts_lifetime(demo$lifetime, knowledge = recipe$lifetime$knowledge),
    ledgr::ledgr_facts_equity_corporate_actions(demo$corporate_actions))
  path <- tempfile(fileext = ".duckdb")
  built <- ledgr::ledgr_snapshot_from_df(demo$bars, instruments_df = demo$instruments, facts = facts, db_path = path,
    snapshot_id = "demo", price_basis = demo$recipe$price_basis)
  ledgr::ledgr_snapshot_close(built)
  snapshot <- ledgr::ledgr_snapshot_open(path, "demo")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("demo_members"), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(DEMO_03 = 2), cost_basis = c(DEMO_03 = 50)))
  bt <- ledgr::ledgr_run(exp, run_id = "demo")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, "demo")$status, "DONE")
  equity <- ledgr::ledgr_results(bt, "equity")
  # 22 New York closes; the 0.75 dividend on two DEMO_03 shares posts at the Jan 10 close.
  expect_identical(nrow(equity), 22L)
  expect_identical(equity$ts_utc[[1L]], as.POSIXct("2020-01-01 21:00:00", tz = "UTC"))
  expect_identical(equity$cash[equity$ts_utc < as.POSIXct("2020-01-10 21:00:00", tz = "UTC")], rep(1000, 6L))
  expect_identical(unique(equity$cash[equity$ts_utc >= as.POSIXct("2020-01-10 21:00:00", tz = "UTC")]), 1001.5)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  halted <- d[d$stage == "decision" & d$reason_code == "trading_halted", ]
  expect_identical(halted$instrument_id, "DEMO_02")
  expect_identical(halted$ts_utc, as.POSIXct("2020-01-07 21:00:00", tz = "UTC"))
})

test_that("qlcal materializes civil dates holiday closures and complete overrides without retaining a calendar", {
  skip_if_not_installed("qlcal")
  calendar <- qlcal::getCalendar("UnitedStates/NYSE")
  original <- qlcal::getId()
  override <- data.frame(session_date = as.Date("2024-07-03"), status = "open",
    session_open = "09:30:00", session_close = "13:00:00")
  family <- ledgr::ledgr_facts_sessions_qlcal(calendar, as.Date("2024-07-03"), as.Date("2024-07-05"),
    "NY", "America/New_York", "09:30:00", "16:00:00", overrides = override, source = "test")
  expect_identical(qlcal::getId(), original)
  expect_identical(family$rows$session_date, as.Date("2024-07-03") + 0:2)
  expect_identical(family$rows$status, c("open", "closed", "open"))
  expect_identical(family$rows$session_close[c(1, 3)],
    as.POSIXct(c("2024-07-03 17:00:00", "2024-07-05 20:00:00"), tz = "UTC"))
  expect_true(is.na(family$rows$session_close[2]))
  expect_identical(family$metadata$provider, "qlcal")
  expect_identical(family$metadata$calendar_id, "UnitedStates/NYSE")
  expect_identical(family$metadata$schedule_basis, "generated")
  expect_type(family$metadata$provider_version, "character")
  expect_false("generated_at" %in% names(family$metadata))
  expect_identical(unserialize(serialize(family, NULL)), family)
  # Provenance is hashed evidence, and a regeneration hashes identically (no generation time).
  regenerate <- function(source) {
    ledgr::ledgr_facts_sessions_qlcal(calendar, as.Date("2024-07-03"), as.Date("2024-07-05"),
      "NY", "America/New_York", "09:30:00", "16:00:00", overrides = override, source = source)$fact_hash
  }
  expect_identical(regenerate("test"), family$fact_hash)
  expect_false(identical(regenerate("other"), family$fact_hash))
  expect_error(ledgr::ledgr_facts_sessions_qlcal(calendar, as.Date("2024-07-03"), as.Date("2024-07-05"),
    "NY", "America/New_York", "09:30:00", "16:00:00", overrides = rbind(override, override)),
    class = "ledgr_session_override_invalid")
})

test_that("materialized qlcal sessions reopen inspect and run in a fresh process without loading qlcal", {
  skip_if_not_installed("qlcal")
  family <- ledgr::ledgr_facts_sessions_qlcal(qlcal::getCalendar("UnitedStates/NYSE"),
    as.Date("2024-07-03"), as.Date("2024-07-05"), "NY", "America/New_York", "09:30:00", "16:00:00")
  bars <- constant_bars(list(AAA = c(10, 10)), start = "2024-07-03")
  bars$ts_utc <- as.Date(c("2024-07-03", "2024-07-05"))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(family),
    price_basis = "split_adjusted", db_path = path)
  id <- snapshot$snapshot_id
  ledgr::ledgr_snapshot_close(snapshot)
  script <- tempfile(fileext = ".R")
  output <- tempfile(fileext = ".rds")
  on.exit(unlink(c(script, output)), add = TRUE)
  writeLines(c(
    sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    "library(ledgr)",
    "main <- function() {",
    "  stopifnot(!'qlcal' %in% loadedNamespaces())",
    sprintf("  snapshot <- ledgr_snapshot_open(%s, %s)", deparse(path), deparse(id)),
    "  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)",
    "  history <- ledgr_facts_history(snapshot, 'sessions', 'NY')",
    "  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),",
    "    opening = ledgr_opening(cash = 100), cost_model = ledgr_cost_zero())",
    "  bt <- ledgr_run(exp)",
    "  on.exit(close(bt), add = TRUE)",
    "  stopifnot(!'qlcal' %in% loadedNamespaces())",
    sprintf("  saveRDS(list(rows = history$rows, equity = ledgr_results(bt, 'equity')$equity), %s)", deparse(output)),
    "}", "main()"
  ), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  status <- system2(rscript, c("--vanilla", shQuote(script)), stdout = FALSE, stderr = FALSE)
  expect_identical(status, 0L)
  result <- readRDS(output)
  expect_identical(result$rows$session_date, as.Date("2024-07-03") + 0:2)
  expect_identical(result$rows$status, c("open", "closed", "open"))
  expect_equal(result$equity, c(100, 100), tolerance = 0)
})

test_that("a closure override seals identically with blank and missing local times", {
  skip_if_not_installed("qlcal")
  day <- as.Date("2024-07-03")
  at <- as.POSIXct("2024-07-02", tz = "UTC")
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2024-07-05 20:00:00", tz = "UTC"),
                     open = 1, high = 1, low = 1, close = 1)
  check <- function(clock) {
    override <- data.frame(session_date = day, status = "closed", session_open = clock,
                           session_close = clock, knowledge_time = at)
    x <- ledgr::ledgr_facts_sessions_qlcal(qlcal::getCalendar("UnitedStates/NYSE"), day, day + 2,
      "NY", "America/New_York", "09:30:00", "16:00:00", "evidenced", at, override, source = "exchange")
    path <- tempfile(fileext = ".duckdb")
    s <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(x), db_path = path)
    ledgr::ledgr_snapshot_close(s)
    s <- ledgr::ledgr_snapshot_open(path, verify = TRUE)
    on.exit(ledgr::ledgr_snapshot_close(s))
    con <- ledgr:::get_connection(s)
    stored <- ledgr:::ledgr_snapshot_availability_read(con, s$snapshot_id)
    expect_identical(stored$snapshot_session_overrides$session_open, NA_character_)
    expect_identical(stored$snapshot_session_overrides$session_close, NA_character_)
    expect_identical(stored$snapshot_sessions$status[1], "closed")
    stored$snapshot_sessions$knowledge_time[1] <- NA
    expect_error(ledgr:::ledgr_stored_facts_check(stored), class = "ledgr_snapshot_fact_evidence_invalid")
    c(x$fact_hash, ledgr::ledgr_snapshot_info(s)$snapshot_hash)
  }
  expect_identical(check(""), check(NA_character_))
})
