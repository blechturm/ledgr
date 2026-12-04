# Session-local keys: in-process lookup keys stay deterministic and
# unambiguous and never weaken durable identity.
# contracts.md#contract-json-session-local-keys
#
# Independent reference: duplicate patterns and canonical JSON bytes written
# by hand from the inputs.

test_that("the pair key keeps the duplicates of the text it replaced and never collides across the separator", {
  a <- c("x", "x", "y", NA, "NA", "y")
  b <- c("t1", "t1", "t1", "t2", "t2", NA)
  # Row 2 repeats row 1; row 5 repeats row 4, since a missing value reads as
  # the text NA, as the pasted keys it replaced did (Cut 11 LDG-2989).
  keys <- ledgr:::ledgr_pair_key(a, b)
  expect_identical(duplicated(keys), c(FALSE, TRUE, FALSE, FALSE, TRUE, FALSE))
  expect_identical(ledgr:::ledgr_pair_key(a, b), keys)
  # Pasted with a carriage return, ("a\rb", "c") and ("a", "b\rc") read alike;
  # the pair key keeps them apart.
  expect_false(anyDuplicated(ledgr:::ledgr_pair_key(c("a\rb", "a"), c("c", "b\rc"))) > 0L)
  # Distinct UTC instants are distinct keys.
  instants <- as.POSIXct("2021-11-07 05:30:00", tz = "UTC") + c(0, 3600, 0)
  expect_identical(duplicated(ledgr:::ledgr_pair_key(c("A", "A", "A"), instants)), c(FALSE, FALSE, TRUE))
})

test_that("ingest finds one instrument and instant given in two spellings as a duplicate", {
  bars <- data.frame(instrument_id = "AAA", ts_utc = c("2020-01-01", "2020-01-01T00:00:00Z"), open = 1, high = 1, low = 1,
                     close = 1, volume = 1)
  expect_error(ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb")),
               "duplicate (instrument_id, ts_utc) rows", fixed = TRUE, class = "ledgr_invalid_args")
})

test_that("ingest keeps two instants that print alike in a local zone as two bars", {
  # 05:30 and 06:30 UTC on 2021-11-07 both print as 01:30 in New York (the
  # fall-back hour); the instrument-and-instant key must keep them apart.
  instants <- .POSIXct(c(1636263000, 1636266600), tz = "America/New_York")
  expect_identical(format(instants[[1L]]), format(instants[[2L]]))
  snapshot <- ledgr::ledgr_snapshot_from_df(data.frame(instrument_id = "AAA", ts_utc = instants, open = 1, high = 1, low = 1,
                                                       close = 1, volume = 1), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  stored <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT ts_utc FROM snapshot_bars ORDER BY ts_utc")$ts_utc
  expect_identical(as.numeric(stored), c(1636263000, 1636266600))
})

test_that("canonical JSON's session cache never returns one input's bytes for another", {
  expect_identical(as.character(ledgr:::canonical_json(list(x = 1L))), "{\"x\":1}")
  expect_identical(as.character(ledgr:::canonical_json(list(x = 1))), "{\"x\":1.0}")
  expect_identical(as.character(ledgr:::canonical_json(list(x = 1L))), "{\"x\":1}")
  expect_identical(as.character(ledgr:::canonical_json(list(y = 1L))), "{\"y\":1}")
  # A list changed in place after it was encoded.
  params <- list(a = 1, b = "x")
  expect_identical(as.character(ledgr:::canonical_json(params)), "{\"a\":1.0,\"b\":\"x\"}")
  params$a <- 2
  expect_identical(as.character(ledgr:::canonical_json(params)), "{\"a\":2.0,\"b\":\"x\"}")
  names(params) <- c("b", "a")
  expect_identical(as.character(ledgr:::canonical_json(params)), "{\"a\":\"x\",\"b\":2.0}")
})
