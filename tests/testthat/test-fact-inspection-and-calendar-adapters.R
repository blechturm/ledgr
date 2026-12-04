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

test_that("qlcal materializes civil dates holiday closures and complete overrides without retaining a calendar", {
  skip_if_not_installed("qlcal")
  calendar <- qlcal::getCalendar("UnitedStates/NYSE")
  original <- qlcal::getId()
  override <- data.frame(session_date = as.Date("2024-07-03"), status = "open",
    session_open = "09:30:00", session_close = "13:00:00")
  family <- ledgr::ledgr_facts_sessions_qlcal(calendar, as.Date("2024-07-03"), as.Date("2024-07-05"),
    "NY", "America/New_York", "09:30:00", "16:00:00", overrides = override, provenance = list(source = "test"))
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
      "NY", "America/New_York", "09:30:00", "16:00:00", overrides = override, provenance = list(source = source))$fact_hash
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
