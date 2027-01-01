# Off-session bars: sealed, recorded and reported, never a pulse.
# contracts.md#contract-snapshot-off-session-bars
#
# Independent reference: the inputs' own calendar (2024-01-06 is a Saturday,
# closed) and literal reasons, dispositions and summary text.

# AAA and BBB at the 16:00 UTC close of the five weekday sessions from
# 2024-01-01, a calendar running to the closed Sunday 2024-01-07, and
# `edit(bars)` applied before sealing.
off_session_snapshot <- function(edit = identity, invalid_observations = "error") {
  dates <- as.Date("2024-01-01") + 0:6
  open <- as.POSIXlt(dates)$wday %in% 1:5
  sessions <- ledgr::ledgr_facts_sessions(data.frame(
    session_date = dates, status = ifelse(open, "open", "closed"), session_open = ifelse(open, "09:30:00", NA),
    session_close = ifelse(open, "16:00:00", NA), knowledge_time = as.POSIXct("2023-12-01", tz = "UTC")), venue_id = "XNYS")
  bars <- constant_bars(list(AAA = 10 + 0:4, BBB = 20 + 0:4), start = "2024-01-01 16:00:00")
  ledgr::ledgr_snapshot_from_df(edit(bars), instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
                                facts = ledgr::ledgr_facts(sessions), invalid_observations = invalid_observations,
                                price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
}
saturday <- as.POSIXct("2024-01-06 16:00:00", tz = "UTC")
add_saturday <- function(bars) {
  extra <- bars[bars$instrument_id == "AAA", ][1L, ]
  extra$ts_utc <- saturday
  extra[c("open", "high", "low", "close")] <- 999
  rbind(bars, extra)
}

test_that("an off-session bar is sealed and recorded outside the hash, and is never a pulse", {
  snapshot <- off_session_snapshot(add_saturday)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(snapshot)$off_session_bar_count, 1L)
  record <- ledgr::ledgr_snapshot_quarantine(snapshot)
  expect_identical(record$reason, "off_session_bar")
  expect_identical(record$disposition, "sealed_not_a_pulse")
  expect_identical(record$supplied_instrument_id, "AAA")
  expect_identical(as.numeric(record$supplied_ts_utc), as.numeric(saturday))
  saved <- record$original_row[[1L]]
  expect_identical(c(saved$open, saved$high, saved$low, saved$close), c(999, 999, 999, 999))
  expect_identical(saved$instrument_id, "AAA")
  expect_identical(saved$ts_utc, saturday)
  con <- ledgr:::get_connection(snapshot)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshot_bars WHERE close = 999")$n, 1)
  # Derived evidence: no quarantined observation is counted.
  meta <- ledgr::ledgr_snapshot_info(snapshot)$metadata[[1L]]
  expect_identical(as.integer(meta$quarantined_observation_count), 0L)

  seen <- new.env()
  seen$ts <- character()
  withCallingHandlers({
    spy <- function(ctx, params) {
      signalCondition(structure(list(value = ctx$ts_utc),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }
    bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, spy, opening = ledgr::ledgr_opening(cash = 1000),
                                                   cost_model = ledgr::ledgr_cost_zero()), run_id = "off-session")
    on.exit(close(bt), add = TRUE)
    expect_identical(seen$ts, sprintf("2024-01-0%dT16:00:00Z", 1:5))
    expect_false(any(as.numeric(ledgr::ledgr_results(bt, "equity")$ts_utc) == as.numeric(saturday)))
    expect_true(any(startsWith(utils::capture.output(summary(bt)), "Off-session bars: 1 sealed bar in the snapshot")))

    # A partial removal leaves dangling cells and is malformed.
    # Removing the complete descriptor still leaves verification passing.
    DBI::dbExecute(con, "DELETE FROM snapshot_observation_quarantine WHERE reason = 'off_session_bar'")
    ledgr:::ledgr_snapshot_verified_reset()
    expect_error(ledgr:::ledgr_snapshot_validate(snapshot), class = "ledgr_snapshot_observation_invalid")
    DBI::dbExecute(con, "DELETE FROM snapshot_observation_fields WHERE starts_with(quarantine_id,'off_session_')")
    expect_silent(ledgr:::ledgr_snapshot_validate(snapshot))
    expect_identical(ledgr::ledgr_snapshot_info(snapshot)$off_session_bar_count, 0L)

    clean <- off_session_snapshot()
    on.exit(ledgr::ledgr_snapshot_close(clean), add = TRUE)
    expect_identical(ledgr::ledgr_snapshot_info(clean)$off_session_bar_count, 0L)
    expect_identical(nrow(ledgr::ledgr_snapshot_quarantine(clean)), 0L)
    clean_bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(clean, function(ctx, params) ctx$hold(),
                                                         opening = ledgr::ledgr_opening(cash = 1000),
                                                         cost_model = ledgr::ledgr_cost_zero()), run_id = "on-session")
    on.exit(close(clean_bt), add = TRUE)
    expect_false(any(startsWith(utils::capture.output(summary(clean_bt)), "Off-session bars")))
  }, decision_observed = function(event) {
    seen$ts <- c(seen$ts, event$value) })
})

test_that("under quarantine an off-session record sits beside a quarantined row and keeps the supplied text", {
  both <- off_session_snapshot(function(bars) {
    bars <- add_saturday(bars)
    broken <- bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct("2024-01-02 16:00:00", tz = "UTC")
    bars$high[broken] <- bars$low[broken] - 1
    bars
  }, invalid_observations = "quarantine")
  on.exit(ledgr::ledgr_snapshot_close(both), add = TRUE)
  records <- as.data.frame(ledgr::ledgr_snapshot_quarantine(both))
  records <- records[order(records$reason), ]
  expect_identical(records$reason, c("off_session_bar", "ohlc_invalid"))
  expect_identical(records$disposition, c("sealed_not_a_pulse", "excluded"))
  expect_identical(ledgr::ledgr_snapshot_info(both)$off_session_bar_count, 1L)
})

# LDG-3319: encoded JSON must keep its UTF-8 mark before the store binds text.
test_that("off-session and invalid records preserve UTF-8 text in the C locale", {
  cafe <- "caf\u00e9"
  read_records <- function(locale) {
    withr::local_locale(c(LC_CTYPE = locale))
    if (identical(locale, "C")) expect_false(isTRUE(l10n_info()[["UTF-8"]]))
    odd <- off_session_snapshot(function(bars) {
      extra <- rbind(bars[bars$instrument_id == "AAA", ][1L, ], bars[bars$instrument_id == "BBB", ][1L, ])
      extra$ts_utc <- saturday
      bars <- rbind(bars, extra)
      bars$note <- "plain"
      bars$score <- 1
      off <- bars$ts_utc == saturday
      invalid <- bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct("2024-01-02 16:00:00", tz = "UTC")
      bars$high[invalid] <- bars$low[invalid] - 1
      bars$note[off | invalid] <- iconv(cafe, "UTF-8", "latin1")
      bars$score[off & bars$instrument_id == "AAA"] <- Inf
      bars
    }, invalid_observations = "quarantine")
    on.exit(ledgr::ledgr_snapshot_close(odd), add = TRUE)
    records <- ledgr::ledgr_snapshot_quarantine(odd)
    records[order(records$reason, records$supplied_instrument_id), ]
  }
  native_utf8 <- if (isTRUE(l10n_info()[["UTF-8"]])) Sys.getlocale("LC_CTYPE") else NULL
  records <- read_records("C")
  expect_identical(records$reason, c("off_session_bar", "off_session_bar", "ohlc_invalid"))
  expect_identical(records$supplied_instrument_id, c("AAA", "BBB", "BBB"))
  saved <- records$original_row
  expect_identical(lapply(saved, function(row) charToRaw(row$note)), rep(list(charToRaw(cafe)), 3L))
  expect_identical(saved[[1L]]$score, Inf)
  expect_identical(saved[[2L]]$score, 1)
  if (!is.null(native_utf8)) {
    expect_identical(read_records(native_utf8)$original_row, records$original_row)
  }
})
