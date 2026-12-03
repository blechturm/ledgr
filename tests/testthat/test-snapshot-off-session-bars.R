# contracts.md#contract-snapshot-off-session-bars
#
# Reference: Saturday bar evidence, exceptional JSON bytes and serializer counts.
# Invariant: off-session evidence leaves identity and quarantine counts unchanged.
#
# Not tested here: bar admission (test-snapshot-bar-validation.R);
# fact construction (test-snapshot-point-in-time-facts.R).


testthat::test_that("an off-session bar is sealed, recorded and reported, never a pulse", {
  ledgr_test_claim("LCL-1418", block = "LTB-0226",
    rule = "contract-snapshot-off-session-bars", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  days <- ledgr_test_pit_days()
  saturday <- as.POSIXct(paste(days[[5]] + 1, "21:00:00"), tz = "UTC")
  add_off_session <- function(bars) {
    extra <- bars[bars$instrument_id == "AAA", , drop = FALSE][1L, ]
    extra$ts_utc <- saturday
    extra[c("open", "high", "low", "close")] <- 999
    rbind(bars, extra)
  }
  snapshot <- scale_test_events_snapshot(edit_bars = add_off_session)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  info <- ledgr_snapshot_info(snapshot)
  testthat::expect_identical(info$off_session_bar_count, 1L)
  evidence <- ledgr_snapshot_quarantine(snapshot)
  testthat::expect_identical(evidence$reason, "off_session_bar")
  testthat::expect_identical(evidence$disposition, "sealed_not_a_pulse")
  testthat::expect_true(grepl("\"close\":999", evidence$original_row_json, fixed = TRUE))
  testthat::expect_identical(evidence$supplied_instrument_id, "AAA")
  testthat::expect_equal(evidence$supplied_ts_utc, saturday, ignore_attr = TRUE)
  # The bar stays sealed and the record stays outside the hash: the snapshot
  # reopens with verification.
  con <- ledgr:::get_connection(snapshot)
  testthat::expect_identical(
    DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshot_bars WHERE close = 999")$n,
    1
  )
  db_path <- snapshot$db_path
  snapshot_id <- snapshot$snapshot_id
  ledgr_snapshot_close(snapshot)
  snapshot <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)

  seen <- new.env()
  seen$ts <- character()
  spy <- function(ctx, params) {
    seen$ts <- c(seen$ts, ctx$ts_utc)
    ctx$hold()
  }
  exp <- ledgr_experiment(
    snapshot, spy,
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
  )
  bt <- ledgr_run(exp, run_id = "off_session_run")
  testthat::expect_false(any(substr(seen$ts, 1, 10) == as.character(days[[5]] + 1)))
  testthat::expect_false(any(as.Date(ledgr_results(bt, "equity")$ts_utc) == days[[5]] + 1))
  testthat::expect_true(any(grepl("Off-session bars: 1 sealed bar in the snapshot", utils::capture.output(summary(bt)), fixed = TRUE)))
  # The record is derived evidence: it is not counted as quarantined, and
  # removing it leaves the snapshot hash verifying.
  meta <- ledgr:::ledgr_json_read_nested(ledgr_snapshot_info(snapshot)$meta_json)
  testthat::expect_identical(as.integer(meta$quarantined_observation_count), 0L)
  close(bt)
  DBI::dbExecute(ledgr:::get_connection(snapshot), "DELETE FROM snapshot_observation_quarantine WHERE reason = 'off_session_bar'")
  ledgr_snapshot_close(snapshot)
  snapshot <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)
  testthat::expect_identical(ledgr_snapshot_info(snapshot)$off_session_bar_count, 0L)

  clean <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(clean), add = TRUE)
  testthat::expect_identical(ledgr_snapshot_info(clean)$off_session_bar_count, 0L)

  cafe <- "caf\u00e9"
  # The record serializer never visits a row on its own, even when every row
  # holds an exceptional value: the whole frame is one NDJSON write, the bytes
  # match the per-row form, and that form is never called.
  exceptional <- data.frame(
    instrument_id = "AAA", ts_utc = saturday + 86400 * 0:2, open = 1, high = 1, low = 1,
    close = 1, volume = 1, score = c(Inf, -Inf, Inf), note = iconv(cafe, "UTF-8", "latin1")
  )
  testthat::expect_identical(Encoding(exceptional$note), rep("latin1", 3L))
  expected <- vapply(1:3, function(i) ledgr:::ledgr_availability_original_row_json(exceptional[i, , drop = FALSE]), character(1))
  writes <- 0L
  write_ndjson <- ledgr:::ledgr_json_write_canonical_ndjson
  testthat::local_mocked_bindings(
    ledgr_availability_original_row_json = function(...) stop("per-row serializer used"),
    ledgr_json_write_canonical_ndjson = function(frame) {
      writes <<- writes + 1L
      write_ndjson(frame)
    },
    .package = "ledgr"
  )
  testthat::expect_identical(ledgr:::ledgr_availability_original_rows_json(exceptional), expected)
  testthat::expect_identical(writes, 1L)

})

# Seals separate quarantine and exceptional-value snapshots.
# ledgr-test-profile: review
testthat::test_that("Off-session records beside quarantine preserve exceptional text and numbers", {
  ledgr_test_claim("LCL-1449", block = "LTB-1449",
    rule = "contract-snapshot-off-session-bars", kind = "reference")
  days <- ledgr_test_pit_days()
  saturday <- as.POSIXct(paste(days[[5]] + 1, "21:00:00"), tz = "UTC")
  add_off_session <- function(bars) {
    extra <- bars[bars$instrument_id == "AAA", , drop = FALSE][1L, ]
    extra$ts_utc <- saturday
    extra[c("open", "high", "low", "close")] <- 999
    rbind(bars, extra)
  }
  # Under quarantine the record sits beside a quarantined row; the
  # acknowledgement counts only the quarantined one.
  both <- scale_test_events_snapshot(
    edit_bars = function(bars) {
      bars <- add_off_session(bars)
      k <- bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct(paste(days[[2]], "21:00:00"), tz = "UTC")
      bars$high[k] <- bars$low[k] - 1
      bars
    },
    invalid_observations = "quarantine"
  )
  on.exit(ledgr_snapshot_close(both), add = TRUE)
  testthat::expect_setequal(ledgr_snapshot_quarantine(both)$reason, c("off_session_bar", "ohlc_invalid"))
  testthat::expect_identical(ledgr_snapshot_info(both)$off_session_bar_count, 1L)

  # Records keep the supplied row: latin1 text is written as UTF-8 and an
  # infinite extra value as a string, both as canonical JSON.
  cafe <- "café"
  odd <- scale_test_events_snapshot(edit_bars = function(bars) {
    extra <- rbind(bars[bars$instrument_id == "AAA", , drop = FALSE][1L, ], bars[bars$instrument_id == "BBB", , drop = FALSE][1L, ])
    extra$ts_utc <- saturday
    bars <- rbind(bars, extra)
    bars$note <- "plain"
    bars$score <- 1
    off <- bars$ts_utc == saturday
    bars$note[off] <- iconv(cafe, "UTF-8", "latin1")
    bars$score[off & bars$instrument_id == "AAA"] <- Inf
    bars
  })
  on.exit(ledgr_snapshot_close(odd), add = TRUE)
  records <- ledgr_snapshot_quarantine(odd)
  records <- records[order(records$supplied_instrument_id), , drop = FALSE]
  testthat::expect_identical(records$supplied_instrument_id, c("AAA", "BBB"))
  testthat::expect_true(all(grepl(paste0("\"note\":\"", cafe, "\""), records$original_row_json, fixed = TRUE)))
  testthat::expect_true(grepl("\"score\":\"Inf\"", records$original_row_json[[1L]], fixed = TRUE))
  testthat::expect_true(grepl("\"score\":1", records$original_row_json[[2L]], fixed = TRUE))
  testthat::expect_true(all(vapply(records$original_row_json, ledgr:::ledgr_snapshot_valid_canonical_json, logical(1))))
})
