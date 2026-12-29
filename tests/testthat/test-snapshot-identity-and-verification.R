# Snapshot identity: the rule-6 content root, what it binds and excludes, the
# stored hash-rule marker and the process-local verified entry.
# contracts.md#contract-snapshot-identity-and-verification
# contracts.md#contract-verification-terminal-and-snapshot-gates (the cross-platform rule-6 roots)
#
# Independent reference: literal rule-6 roots re-derived for the conformance
# corpus (verify on Windows and Ubuntu CI), and the pin's recorded refusals
# in fixtures/snapshot-validation and fixtures/snapshot-evidence.

shadow_r5_operators <- function(con) {
  for (scope in c("TEMP ", "")) {
    for (op in c("||", "+", "-", "//", "%")) {
      DBI::dbExecute(con, paste0("CREATE ", scope, "MACRO \"", op, "\"(a,b) AS 77"))
    }
  }
}

# The conformance corpus: instruments `ids` at `times`, ordered by instrument
# and time, open 100 + k/100 for row k, high and low one above and below,
# close open + 0.25, volume 1000 + k.
corpus_bars <- function(ids, times) {
  out <- expand.grid(instrument_id = ids, ts_utc = times, KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  out <- out[order(out$instrument_id, out$ts_utc, method = "radix"), , drop = FALSE]
  rownames(out) <- NULL
  k <- seq_len(nrow(out))
  out$open <- 100 + k / 100
  out$high <- out$open + 1
  out$low <- out$open - 1
  out$close <- out$open + 0.25
  out$volume <- 1000 + k
  out
}

# The root a store recomputes for its snapshot, read in chunks of `chunk_size` rows.
recomputed_root <- function(path, snapshot_id, chunk_size = 10000L) {
  with_store(path, function(con) ledgr:::ledgr_snapshot_hash(con, snapshot_id, chunk_size = chunk_size))
}

# One open session on 2020-01-02 in `timezone` and a membership fact dated
# that day, so the root carries hashed civil-time evidence.
civil_root <- function(timezone, venue_id, open, close) {
  date <- as.Date("2020-01-02")
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = date, status = "open", session_open = open,
                                                     session_close = close),
                                          venue_id = venue_id, timezone = timezone, knowledge = "assume_effective")
  membership <- ledgr::ledgr_facts_membership_intervals(
    data.frame(instrument_id = "AAA", effective_from = date, knowledge_time = date, member = TRUE, source = "fixture"),
    universe_id = "u")
  snapshot <- ledgr::ledgr_snapshot_from_df(
    data.frame(instrument_id = "AAA", ts_utc = sessions$rows$session_close, open = 100, high = 101, low = 99,
               close = 100, volume = 1000),
    facts = ledgr::ledgr_facts(sessions, membership), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
}

# A snapshot holding every fact family and one quarantined bar: AAA and BBB on
# four daily sessions (closes 16:00 UTC), a complete membership set, a halt
# of AAA, lifetime facts, a dividend of `dividend` per AAA share and BBB's
# second bar quarantined (high below low). `extra` adds a family; `reversed`
# supplies the families in reverse order.
all_family_snapshot <- function(dividend = 0.5, extra = NULL, reversed = FALSE, path = tempfile(fileext = ".duckdb")) {
  utc <- function(x) as.POSIXct(x, tz = "UTC")
  closes <- utc(paste(as.Date("2020-01-02") + 0:3, "16:00:00"))
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = closes, open = 10, high = 11, low = 9, close = 10, volume = 100),
                data.frame(instrument_id = "BBB", ts_utc = closes, open = 20, high = 21, low = 19, close = 20, volume = 100))
  bars$high[[6L]] <- 18
  members <- data.frame(effective_from = utc("2020-01-01"), knowledge_time = utc("2020-01-01"), source = "v")
  members$members <- I(list(c("AAA", "BBB")))
  families <- list(
    ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-02") + 0:3, status = "open",
                                           session_open = "09:30:00", session_close = "16:00:00",
                                           knowledge_time = utc("2020-01-01")), venue_id = "V"),
    ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE),
    ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", effective_from = closes[[2L]],
                                                 effective_to = closes[[3L]], knowledge_time = closes[[1L]],
                                                 status = "halted", source = "venue")),
    ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "BBB"), effective_from = utc("2020-01-01"),
                                           knowledge_time = utc("2020-01-01"), assertion = "known_active", source = "v")),
    ledgr::ledgr_facts_equity_corporate_actions(data.frame(
      fact_id = "div", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = closes[[2L]],
      effective_time = closes[[2L]], knowledge_time = closes[[1L]], complete = TRUE, provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = dividend, gross_cash_validated = TRUE, source = "v"))
  )
  if (!is.null(extra)) families <- c(families, list(extra))
  if (reversed) families <- rev(families)
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
                                facts = do.call(ledgr::ledgr_facts, families), invalid_observations = "quarantine",
                                price_basis = "split_adjusted", db_path = path)
}

all_family_experiment <- function(snapshot) {
  ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
                          valuation_policy = ledgr::ledgr_valuation_stale(2), cost_model = ledgr::ledgr_cost_zero(),
                          opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)))
}

# The pin's recorded refusal `id` of fixture folder `dir`, as class chain and message.
recorded_refusal <- function(dir, id) {
  refusals <- fixture_table(dir, "refusals.csv")
  refusals[refusals$id == id, c("class", "message")]
}
expect_recorded_refusal <- function(condition, dir, id) {
  recorded <- recorded_refusal(dir, id)
  expect_s3_class(condition, "error")
  expect_identical(paste(class(condition), collapse = "/"), recorded$class, label = id)
  expect_identical(conditionMessage(condition), recorded$message, label = id)
}

test_that("rule 6 reproduces the conformance roots of the bar corpus", {
  roots <- c(
    dense = "3a1371d003dd28276038e2fc6464b997ccb321ed9ea1e67b3571e8cb07ad09d5",
    boundary = "1ef0b270a34db48d025029066543007eeaba79aceac883ea252433b77e3099a1",
    unicode = "c15d87be5607927a2114e4a6d3c5336f39f0fe4e5b6952bff7f724a5d231a406",
    dst = "98a425b8782efa0591451f1bcb9cad1e396ae60d6c60d9454a9146c7b42fdf89",
    numeric = "e57057d791508a2948d61f0b0316bac658cc51f7f3285d3b45ec7c7be6380841",
    mutation = "cde1550ce0fef568e48a0ceca601b853e570fcd964283c4ed95c2bd7db1f56b5"
  )
  days <- as.POSIXct("2020-01-01", tz = "UTC") + 0:2 * 86400
  instruments <- instrument_rows(c("AAA", "BBB"))
  bars <- corpus_bars(c("AAA", "BBB"), days)

  dense <- direct_snapshot(instruments, bars)
  expect_identical(dense$root, roots[["dense"]])
  expect_identical(recomputed_root(dense$path, dense$snapshot_id, chunk_size = 1L), roots[["dense"]])
  expect_identical(with_store(dense$path, function(con) ledgr::ledgr_snapshot_info(con, dense$snapshot_id)$hash_rule_version),
                   6L)
  # Insertion order, DuckDB threads and an in-memory store do not move it.
  expect_identical(direct_snapshot(instruments[2:1, ], bars[c(6L, 2L, 5L, 1L, 4L, 3L), ], threads = 2L)$root,
                   roots[["dense"]])
  expect_identical(direct_snapshot(instruments, bars, path = ":memory:")$root, roots[["dense"]])

  # 10,001 rows cross the 10,000-row block boundary; the read chunk size does not matter.
  boundary <- direct_snapshot(instrument_rows("AAA"), corpus_bars("AAA", as.POSIXct("2000-01-01", tz = "UTC") + 0:10000 * 60),
                              threads = 2L)
  expect_identical(boundary$root, roots[["boundary"]])
  expect_identical(recomputed_root(boundary$path, boundary$snapshot_id, chunk_size = 4096L), roots[["boundary"]])
  expect_identical(recomputed_root(boundary$path, boundary$snapshot_id, chunk_size = 7777L), roots[["boundary"]])
  expect_identical(with_store(boundary$path, function(con) {
    ledgr:::ledgr_snapshot_hash(con, boundary$snapshot_id, batch_rows = 10000L)
  }), roots[["boundary"]])

  # Instrument IDs order by their UTF-8 bytes, whatever order they arrive in.
  ids <- c("A", "B", "a", "b", "z", "é")
  expect_identical(direct_snapshot(instrument_rows(ids)[c(6L, 2L, 5L, 1L, 4L, 3L), ],
                                   corpus_bars(ids, as.POSIXct("2020-01-01", tz = "UTC"))[c(3L, 6L, 1L, 5L, 2L, 4L), ])$root,
                   roots[["unicode"]])

  # One instant in the New York fall-back hour, spelled in UTC and with an offset.
  for (instant in list(as.POSIXct("2020-11-01 05:30:00", tz = "UTC"),
                       as.POSIXct("2020-11-01 01:30:00 -0400", format = "%Y-%m-%d %H:%M:%S %z", tz = "UTC"))) {
    expect_identical(direct_snapshot(instrument_rows("AAA"), corpus_bars("AAA", instant))$root, roots[["dst"]])
  }

  numeric_instruments <- instrument_rows("AAA")
  numeric_instruments$multiplier <- NA_real_
  numeric_instruments$tick_size <- -1e-10
  numeric_bars <- corpus_bars("AAA", as.POSIXct("2020-01-01", tz = "UTC"))
  numeric_bars[c("open", "high", "low", "close", "volume")] <- list(1.234567895, 9e14 + 0.25, 1.000000005, 2.500000005,
                                                                    NA_real_)
  expect_identical(direct_snapshot(numeric_instruments, numeric_bars)$root, roots[["numeric"]])

  mutated <- bars
  mutated$close[[1L]] <- mutated$close[[1L]] + 0.01
  expect_identical(direct_snapshot(instruments, mutated)$root, roots[["mutation"]])
})

test_that("rule 6 reproduces the conformance roots of civil-time session and membership facts", {
  expect_identical(civil_root("Australia/Sydney", "XASX", "10:00:00", "16:00:00"),
                   "b1022d01d9f81715a88f9580c90ca883c5385729db344708cb8e48d73aac43e0")
  expect_identical(civil_root("America/New_York", "XNYS", "09:30:00", "16:00:00"),
                   "798b7e1a24d65e20f64c119c7fff23a19a6c886ddfaeca585119a5996bbfda2e")
})

test_that("the root excludes the snapshot ID and envelope metadata and binds bar and instrument values", {
  days <- as.POSIXct("2020-01-01", tz = "UTC") + 0:2 * 86400
  instruments <- instrument_rows(c("AAA", "BBB"))
  bars <- corpus_bars(c("AAA", "BBB"), days)
  built <- direct_snapshot(instruments, bars)
  root <- built$root
  expect_identical(direct_snapshot(instruments[2:1, ], bars[rev(seq_len(nrow(bars))), ])$root, root)
  with_store(built$path, function(con) {
    # Applies `change`, recomputes the root, then applies `restore`.
    root_after <- function(change, restore) {
      DBI::dbExecute(con, change, params = list(built$snapshot_id))
      out <- ledgr:::ledgr_snapshot_hash(con, built$snapshot_id)
      DBI::dbExecute(con, restore, params = list(built$snapshot_id))
      out
    }
    expect_false(identical(root_after(
      "UPDATE snapshot_bars SET close = close + 0.01 WHERE snapshot_id = ? AND instrument_id = 'AAA'",
      "UPDATE snapshot_bars SET close = close - 0.01 WHERE snapshot_id = ? AND instrument_id = 'AAA'"), root))
    expect_false(identical(root_after(
      "UPDATE snapshot_instruments SET multiplier = 2 WHERE snapshot_id = ? AND instrument_id = 'AAA'",
      "UPDATE snapshot_instruments SET multiplier = 1 WHERE snapshot_id = ? AND instrument_id = 'AAA'"), root))
    expect_identical(ledgr:::ledgr_snapshot_hash(con, built$snapshot_id), root)
    DBI::dbExecute(con, "UPDATE snapshots SET n_bars = 999 WHERE snapshot_id = ?",
                   params = list(built$snapshot_id))
    expect_identical(ledgr:::ledgr_snapshot_hash(con, built$snapshot_id), root)
    # The same content under another snapshot ID.
    for (table in c("snapshots", "snapshot_instruments", "snapshot_bars")) {
      DBI::dbExecute(con, paste("UPDATE", table, "SET snapshot_id = 'renamed' WHERE snapshot_id = ?"),
                     params = list(built$snapshot_id))
    }
    expect_identical(ledgr:::ledgr_snapshot_hash(con, "renamed"), root)
  })
})

test_that("rule 6 reproduces the conformance roots of real inputs holding every fact family", {
  # Instant clocks: sessions, a complete membership set, a halt, lifetime
  # facts, a dividend and one quarantined bar.
  snapshot <- all_family_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash,
                   "7a513b4084f08200fdbb189b7d2b290e422714e9119659466a1b58220fb0a27f")
  con <- ledgr:::get_connection(snapshot)
  # Off-session descriptors are excluded, but a fabricated descriptor
  # without retained fields must fail structural validation.
  DBI::dbExecute(con, paste(
    "INSERT INTO snapshot_observation_quarantine SELECT * REPLACE",
    "('also-off-session' AS quarantine_id, 'off_session_bar' AS reason, 'sealed_not_a_pulse' AS disposition)",
    "FROM snapshot_observation_quarantine LIMIT 1"
  ))
  expect_error(ledgr:::ledgr_snapshot_hash(con, snapshot$snapshot_id), class = "ledgr_snapshot_observation_invalid")
  DBI::dbExecute(con, "DELETE FROM snapshot_observation_quarantine WHERE quarantine_id='also-off-session'")
  expect_identical(ledgr:::ledgr_snapshot_hash(con, snapshot$snapshot_id),
                   "7a513b4084f08200fdbb189b7d2b290e422714e9119659466a1b58220fb0a27f")

  # Civil dates in New York: sessions, a membership set, a membership
  # interval, a halt, a lifetime fact and a dividend dated by session, plus a
  # bar quarantined for a zero low.
  days <- as.Date("2021-01-04") + 0:4
  closes <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = closes, open = 10, high = 11, low = 9, close = 10, volume = 100),
                data.frame(instrument_id = "BBB", ts_utc = closes, open = 20, high = 21, low = 19, close = 20, volume = 100))
  bars$low[[7L]] <- 0
  set <- data.frame(effective_from = days[[1L]], knowledge_time = days[[1L]], source = "v")
  set$members <- I(list(c("AAA", "BBB")))
  civil <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr::ledgr_facts(
      ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open", session_open = "09:30:00",
                                             session_close = "16:00:00"),
                                  venue_id = "XNYS", timezone = "America/New_York", knowledge = "assume_effective"),
      ledgr::ledgr_facts_membership_snapshots(set, universe_id = "u", complete = TRUE),
      ledgr::ledgr_facts_membership_intervals(data.frame(instrument_id = "BBB", effective_from = days[[2L]],
                                                         effective_to = days[[4L]], knowledge_time = days[[2L]], member = TRUE,
                                                         source = "v"), universe_id = "w"),
      ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "BBB", effective_from = days[[3L]], effective_to = days[[4L]],
                                                   status = "halted", source = "venue"), knowledge = "assume_effective"),
      ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = days[[1L]], assertion = "known_active",
                                             source = "v"), knowledge = "assume_effective"),
      ledgr::ledgr_facts_equity_corporate_actions(data.frame(
        fact_id = "div", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = days[[2L]],
        effective_time = days[[3L]], complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.25,
        gross_cash_validated = TRUE, source = "v"))),
    invalid_observations = "quarantine", price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(civil), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(civil)$snapshot_hash,
                   "5b6971e315b91f5155b06b1813d9e49ca9b9ca7829c6755076194399f0882a36")

  # 10,001 lifetime facts: the fact section crosses the 10,000-row block.
  ids <- sprintf("L%05d", 1:10001)
  many <- ledgr::ledgr_snapshot_from_df(
    constant_bars(list(AAA = c(10, 11, 12))), instruments_df = data.frame(instrument_id = c("AAA", ids)),
    facts = ledgr::ledgr_facts(ledgr::ledgr_facts_lifetime(data.frame(
      instrument_id = ids, effective_from = as.POSIXct("2020-01-01", tz = "UTC"),
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), assertion = "known_active", source = "v"))),
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(many), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(many)$snapshot_hash,
                   "cc500dd7a65f92dca55ccfdf241c7890f9ce343ff8118a476503f0978e48fe0e")
  many_con <- ledgr:::get_connection(many)
  shadow_r5_operators(many_con)
  expect_identical(ledgr:::ledgr_snapshot_hash(many_con, many$snapshot_id, batch_rows = 10000L),
                   "cc500dd7a65f92dca55ccfdf241c7890f9ce343ff8118a476503f0978e48fe0e")
})

test_that("fact content moves the root, while the order facts and rows arrive in does not", {
  snapshot <- all_family_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  root <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  expect_identical(ledgr::ledgr_snapshot_info(snapshot)$hash_rule_version, 6L)

  reversed <- all_family_snapshot(reversed = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(reversed), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(reversed)$snapshot_hash[[1L]], root)
  richer <- all_family_snapshot(dividend = 0.75)
  on.exit(ledgr::ledgr_snapshot_close(richer), add = TRUE)
  expect_false(identical(ledgr::ledgr_snapshot_info(richer)$snapshot_hash[[1L]], root))
  later <- ledgr::ledgr_facts_membership_intervals(
    data.frame(instrument_id = "AAA", effective_from = as.POSIXct("2030-01-01", tz = "UTC"),
               knowledge_time = as.POSIXct("2029-12-31", tz = "UTC"), member = TRUE), universe_id = "later")
  added <- all_family_snapshot(extra = later)
  on.exit(ledgr::ledgr_snapshot_close(added), add = TRUE)
  expect_false(identical(ledgr::ledgr_snapshot_info(added)$snapshot_hash[[1L]], root))

  # Every fact table rewritten in reverse physical order hashes the same.
  con <- ledgr:::get_connection(snapshot)
  tables <- c("snapshot_fact_families", "snapshot_membership_sets", "snapshot_membership", "snapshot_trading_status",
              "snapshot_lifetime", "snapshot_equity_corporate_actions", "snapshot_sessions",
              "snapshot_observation_quarantine")
  for (table in tables) {
    rows <- DBI::dbGetQuery(con, sprintf("SELECT * FROM %s WHERE snapshot_id = ?", table), params = list(snapshot$snapshot_id))
    DBI::dbExecute(con, sprintf("DELETE FROM %s WHERE snapshot_id = ?", table), params = list(snapshot$snapshot_id))
    DBI::dbAppendTable(con, table, rows[rev(seq_len(nrow(rows))), , drop = FALSE])
  }
  expect_identical(ledgr:::ledgr_snapshot_hash(con, snapshot$snapshot_id), root)
  expect_silent(ledgr:::ledgr_snapshot_validate(snapshot))
})

test_that("a tampered fact table keeps the stored root but refuses the next run and fact read", {
  tampers <- c(
    snapshot_fact_families = "UPDATE snapshot_fact_families SET shape = 'tampered' WHERE snapshot_id = ? AND family = 'membership'",
    snapshot_membership_sets = "UPDATE snapshot_membership_sets SET complete = FALSE WHERE snapshot_id = ?",
    snapshot_membership = "UPDATE snapshot_membership SET member = FALSE WHERE snapshot_id = ? AND instrument_id = 'BBB'",
    snapshot_trading_status = "UPDATE snapshot_trading_status SET status = 'active' WHERE snapshot_id = ?",
    snapshot_lifetime = "UPDATE snapshot_lifetime SET assertion = 'unknown' WHERE snapshot_id = ? AND instrument_id = 'BBB'",
    snapshot_equity_corporate_actions = "UPDATE snapshot_equity_corporate_actions SET gross_cash_per_parent_unit = 0.75 WHERE snapshot_id = ?",
    snapshot_sessions = "UPDATE snapshot_sessions SET status = 'closed' WHERE snapshot_id = ? AND session_date = DATE '2020-01-05'",
    snapshot_observation_quarantine = "UPDATE snapshot_observation_quarantine SET reason = 'tampered' WHERE snapshot_id = ?",
    changed_reason = "UPDATE snapshot_observation_quarantine SET reason = 'volume_non_finite' WHERE snapshot_id = ?"
  )
  tamper <- function(table) {
    snapshot <- all_family_snapshot()
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    root <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
    expect_gt(DBI::dbExecute(ledgr:::get_connection(snapshot), tampers[[table]], params = list(snapshot$snapshot_id)), 0)
    # A metadata read still returns the stored root.
    expect_identical(ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]], root, label = table)
    ledgr:::ledgr_snapshot_verified_reset()
    failure <- if (table == "snapshot_observation_quarantine") "ledgr_snapshot_observation_invalid" else
      "LEDGR_SNAPSHOT_CORRUPTED"
    expect_error(ledgr::ledgr_run(all_family_experiment(snapshot), run_id = "tampered"),
                 class = failure, label = table)
    if (identical(table, "snapshot_membership")) {
      expect_error(ledgr::ledgr_facts_resolve(snapshot, "membership", "u", "2020-01-03T16:00:00Z"),
                   "Snapshot hash mismatch; facts inspection refuses corrupted evidence.", fixed = TRUE,
                   class = "ledgr_facts_snapshot_hash_mismatch")
    }
  }
  for (table in names(tampers)) tamper(table)
})

test_that("a stored hash-rule marker other than 6 refuses at every content boundary", {
  ids <- c(marker_missing = NA_integer_, marker_one = 1L, marker_three = 3L,
           marker_four = 4L, marker_five = 5L, marker_unknown = 99L)
  marker_case <- function(id) {
    path <- tempfile(fileext = ".duckdb")
    snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(1, 1, 1))), db_path = path, snapshot_id = "marker")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero())
    DBI::dbExecute(ledgr:::get_connection(snapshot), "UPDATE snapshots SET hash_rule_version = ? WHERE snapshot_id = 'marker'",
                   params = list(ids[[id]]))
    ledgr:::ledgr_snapshot_verified_reset()
    refusals <- list(
      open = tryCatch(ledgr::ledgr_snapshot_open(path, "marker", verify = TRUE), error = identity),
      validate = tryCatch(ledgr:::ledgr_snapshot_validate(snapshot), error = identity),
      seal = tryCatch(ledgr::ledgr_snapshot_seal(snapshot), error = identity),
      run = tryCatch(ledgr::ledgr_run(exp, run_id = "marker-run"), error = identity),
      pulse = tryCatch(ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = "2020-01-02T00:00:00Z"),
                       error = identity),
      # Its per-instrument rows are content, not metadata.
      summary = tryCatch(utils::capture.output(summary(snapshot)), error = identity)
    )
    for (boundary in names(refusals)) expect_recorded_refusal(refusals[[boundary]], "snapshot-validation", id)
    # Metadata-only reads still answer.
    expect_identical(ledgr::ledgr_snapshot_info(snapshot)$hash_rule_version, ids[[id]])
  }
  for (id in names(ids)) marker_case(id)
})

test_that("a committed seal or a successful verification establishes the process-local verified entry", {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path, snapshot_id = "entry")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  verified <- function(x) ledgr::ledgr_snapshot_info(x)$verified_in_process[[1L]]
  expect_true(verified(snapshot))

  ledgr:::ledgr_snapshot_verified_reset()
  expect_false(verified(snapshot))
  cold <- ledgr::ledgr_snapshot_open(path, "entry", verify = FALSE)
  on.exit(ledgr::ledgr_snapshot_close(cold), add = TRUE)
  expect_false(verified(cold))
  expect_match(paste(utils::capture.output(print(cold)), collapse = "\n"), "not verified in this process", fixed = TRUE)
  # A committed run recomputes on a miss and enters the snapshot.
  exp <- ledgr::ledgr_experiment(cold, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(exp, run_id = "entry-run"))
  expect_true(verified(cold))
  expect_true(verified(snapshot))

  # A byte-identical copy at another path is another store, verified on its own.
  ledgr::ledgr_snapshot_close(cold)
  ledgr::ledgr_snapshot_close(snapshot)
  copy_path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(path, copy_path))
  original <- ledgr::ledgr_snapshot_open(path, "entry", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(original), add = TRUE)
  copy <- ledgr::ledgr_snapshot_open(copy_path, "entry", verify = FALSE)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_true(verified(original))
  expect_false(verified(copy))
  ledgr:::ledgr_snapshot_validate(copy)
  expect_true(verified(copy))
})

test_that("a seal whose hash read or commit fails, or one in an in-memory store, enters nothing", {
  bars <- constant_bars(list(AAA = c(10, 11, 12)))
  failed <- direct_snapshot(instrument_rows("AAA"), bars, seal = FALSE)
  execute <- DBI::dbExecute
  with_store(failed$path, function(con) {
    expect_error(
      testthat::with_mocked_bindings(
        dbExecute = function(conn, statement, ...) {
          if (identical(statement, "COMMIT")) stop("injected commit failure")
          execute(conn, statement, ...)
        },
        ledgr::ledgr_snapshot_seal(con, failed$snapshot_id),
        .package = "DBI"
      ),
      "injected commit failure", fixed = TRUE
    )
    info <- ledgr::ledgr_snapshot_info(con, failed$snapshot_id)
    expect_identical(info$status, "CREATED")
    expect_identical(info$snapshot_hash, NA_character_)
    expect_false(info$verified_in_process)
  })

  # A read failure while hashing, at the DBI boundary, fails the seal: FAILED
  # with its error recorded, no root, no seal time, no entry.
  unreadable <- direct_snapshot(instrument_rows("AAA"), bars, seal = FALSE)
  query <- DBI::dbSendQuery
  with_store(unreadable$path, function(con) {
    refusal <- tryCatch(testthat::with_mocked_bindings(
      dbSendQuery = function(conn, statement, ...) {
        if (startsWith(statement, 'SELECT "instrument_id", "symbol", "currency", "asset_class",')) stop("injected hash read failure")
        query(conn, statement, ...)
      },
      ledgr::ledgr_snapshot_seal(con, unreadable$snapshot_id), .package = "DBI"), error = identity)
    expect_s3_class(refusal, "LEDGR_SNAPSHOT_SEAL_FAILED")
    info <- ledgr::ledgr_snapshot_info(con, unreadable$snapshot_id)
    expect_identical(info$status, "FAILED")
    expect_identical(c(info$snapshot_hash, info$sealed_at_utc), c(NA_character_, NA_character_))
    expect_identical(info$error_msg, "LEDGR_SNAPSHOT_SEAL_FAILED: injected hash read failure")
    expect_false(info$verified_in_process)
  })

  con <- ledgr::ledgr_db_init(":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  id <- ledgr::ledgr_snapshot_create(con, "memory")
  DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instrument_rows("AAA")))
  DBI::dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars))
  ledgr::ledgr_snapshot_seal(con, id)
  expect_identical(ledgr::ledgr_snapshot_info(con, id)$status, "SEALED")
  expect_false(ledgr::ledgr_snapshot_info(con, id)$verified_in_process)
})

test_that("a seal stores its status, time and root, and sealing again returns the same root", {
  built <- direct_snapshot(instrument_rows(c("AAA", "BBB")), corpus_bars(c("AAA", "BBB"), as.POSIXct("2020-01-01", tz = "UTC")),
                           seal = FALSE)
  with_store(built$path, function(con) {
    root <- ledgr::ledgr_snapshot_seal(con, built$snapshot_id)
    expect_match(root, "^[0-9a-f]{64}$")
    row <- DBI::dbGetQuery(con, "SELECT status, sealed_at_utc, snapshot_hash, error_msg FROM snapshots WHERE snapshot_id = ?",
                           params = list(built$snapshot_id))
    expect_identical(row$status, "SEALED")
    expect_s3_class(row$sealed_at_utc, "POSIXct")
    expect_false(is.na(row$sealed_at_utc))
    expect_identical(row$snapshot_hash, root)
    expect_identical(row$error_msg, NA_character_)
    expect_match(ledgr::ledgr_snapshot_info(con, built$snapshot_id)$sealed_at_utc, "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$")
    expect_identical(ledgr::ledgr_snapshot_seal(con, built$snapshot_id), root)
  })
})

test_that("a failed check removes every proof for the snapshot, so restoring the old root revives none", {
  # The twelve daily bars of the pin's verification case.
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11,
                     open = 100 + 1:12, high = 101 + 1:12, low = 99 + 1:12, close = 100 + 1:12, volume = 1000)
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "n1-verification")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  sql <- function(statement, ...) DBI::dbExecute(con, statement, params = list(...))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  verified <- function() ledgr::ledgr_snapshot_info(snapshot)$verified_in_process[[1L]]
  root <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  expect_true(verified())

  # The bound run refuses a different root. A plain content check still detects corruption.
  sql("UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'n1-verification'", strrep("0", 64L))
  sql("UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = 'n1-verification'")
  expect_error(ledgr::ledgr_run(exp, run_id = "a"), class = "ledgr_run_snapshot_mismatch")
  expect_false(verified())
  expect_recorded_refusal(tryCatch(ledgr:::ledgr_snapshot_ensure_handle(snapshot), error = identity),
                          "snapshot-evidence", "ensure_changed_root")
  # The old root restored with the close still changed: the old proof is gone.
  sql("UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'n1-verification'", root)
  expect_false(verified())
  expect_recorded_refusal(tryCatch(ledgr::ledgr_run(exp, run_id = "b"), error = identity),
                          "snapshot-evidence", "ensure_changed_close")
  expect_recorded_refusal(tryCatch(ledgr:::ledgr_snapshot_validate(snapshot), error = identity),
                          "snapshot-evidence", "validate_changed_close")
  # The summary's instrument rows are content: it recomputes and refuses as the run did.
  expect_recorded_refusal(tryCatch(utils::capture.output(summary(snapshot)), error = identity),
                          "snapshot-evidence", "ensure_changed_close")
  expect_false(verified())
  expect_match(paste(utils::capture.output(print(snapshot)), collapse = "\n"), "not verified in this process", fixed = TRUE)

  # Restored content verifies again.
  sql("UPDATE snapshot_bars SET close = close - 1 WHERE snapshot_id = 'n1-verification'")
  ledgr:::ledgr_snapshot_validate(snapshot)
  expect_true(verified())

  # A FAILED status refuses and removes the entry.
  sql("UPDATE snapshots SET status = 'FAILED' WHERE snapshot_id = 'n1-verification'")
  expect_recorded_refusal(tryCatch(ledgr::ledgr_run(exp, run_id = "c"), error = identity),
                          "snapshot-evidence", "ensure_failed_status")
  expect_false(verified())

  # A timestamp shifted by one second refuses at an explicit verification.
  sql("UPDATE snapshots SET status = 'SEALED' WHERE snapshot_id = 'n1-verification'")
  sql("UPDATE snapshot_bars SET ts_utc = ts_utc + INTERVAL 1 SECOND WHERE snapshot_id = 'n1-verification'")
  ledgr:::ledgr_snapshot_verified_reset()
  expect_recorded_refusal(tryCatch(ledgr::ledgr_snapshot_open(path, "n1-verification", verify = TRUE), error = identity),
                          "snapshot-evidence", "open_changed_time")
})

test_that("cold verification refuses a fact clock mutation before the scoring window", {
  snapshot <- all_family_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, date = as.Date("2020-01-04")),
    universe = ledgr::ledgr_universe_members("u"), cost_model = ledgr::ledgr_cost_zero())
  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(con, paste("UPDATE snapshot_membership_sets",
    "SET knowledge_time = knowledge_time + INTERVAL 1 SECOND",
    "WHERE knowledge_time < TIMESTAMP '2020-01-04'"))
  ledgr:::ledgr_snapshot_verified_reset()
  expect_error(ledgr::ledgr_snapshot_open(snapshot$db_path, snapshot$snapshot_id, verify = TRUE),
               "Snapshot hash mismatch", class = "ledgr_invalid_snapshot")
  expect_error(ledgr::ledgr_run(exp), class = "LEDGR_SNAPSHOT_CORRUPTED")
})

test_that("snapshot prints use typed UTC bounds and keep identity, proof and connection state", {
  id <- "snapshot-0123456789-abcdefghij-ABCDEFGHI"
  bars <- constant_bars(list(AAA = c(10, 11, 12)))
  for (intraday in c(FALSE, TRUE)) {
    if (intraday) bars$ts_utc <- bars$ts_utc + c(14 * 3600 + 30 * 60 + 5, 21 * 3600, 21 * 3600 + 5)
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = id, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    opened <- ledgr::ledgr_snapshot_open(snapshot$db_path, id, verify = TRUE)
    on.exit(ledgr::ledgr_snapshot_close(opened), add = TRUE)
    metadata <- opened$metadata
    con <- ledgr:::get_connection(opened)
    for (width in c(48L, 80L, 120L)) {
      withr::local_options(width = width)
      printed <- capture.output(returned <- withVisible(print(opened)))
      expect_false(returned$visible)
      expect_s3_class(returned$value, "ledgr_snapshot")
      expect_identical(returned$value, opened)
      expect_identical(returned$value$metadata, metadata)
      expect_true(DBI::dbIsValid(con))
      expect_true(all(nchar(printed, type = "width") <= width))
      end <- grep("[|] Snapshot$", printed)[1L]
      expect_identical(paste0(sub(" ?[|] Snapshot$", "", printed[seq_len(end)]), collapse = ""), id)
      expect_match(paste(trimws(printed), collapse = " "), if (intraday)
        "2020-01-01 14:30:05 to 2020-01-03 21:00:05 UTC" else "2020-01-01 to 2020-01-03 UTC", fixed = TRUE)
      expect_false(any(grepl("\\b[0-9]{10}\\b", grep(" to ", printed, value = TRUE))))
      expect_match(paste(trimws(printed), collapse = " "), "\\(verified in this process\\)")
      expect_match(grep("Connection", printed, value = TRUE), "Open$")
    }
    ledgr::ledgr_snapshot_close(opened)
    closed <- capture.output(print(opened))
    expect_match(grep("Connection", closed, value = TRUE), "Closed .*opens on demand")
    expect_false(DBI::dbIsValid(con))
  }
})

test_that("an explicit verification recomputes the root even for a verified handle", {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path, snapshot_id = "recheck")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  DBI::dbExecute(ledgr:::get_connection(snapshot), "UPDATE snapshot_bars SET close = close + 1 WHERE snapshot_id = 'recheck'")
  # The entry still stands: nothing has recomputed the root yet.
  expect_true(ledgr::ledgr_snapshot_info(snapshot)$verified_in_process)
  expect_error(ledgr::ledgr_snapshot_open(path, "recheck", verify = TRUE), "Snapshot hash mismatch",
               class = "ledgr_invalid_snapshot")
  expect_false(ledgr::ledgr_snapshot_info(snapshot)$verified_in_process)
})

test_that("serialized research objects start unverified in a fresh R process", {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_true(ledgr::ledgr_snapshot_info(snapshot)$verified_in_process)
  ledgr::ledgr_snapshot_close(snapshot)
  objects <- tempfile(fileext = ".rds")
  saveRDS(list(snapshot = snapshot, experiment = exp), objects)

  ns_path <- getNamespaceInfo("ledgr", "path")
  load <- if (file.exists(file.path(ns_path, "Meta", "package.rds"))) {
    sprintf("library(ledgr, lib.loc = %s)", deparse(dirname(ns_path)))
  } else {
    sprintf("pkgload::load_all(%s, quiet = TRUE)", deparse(ns_path))
  }
  script <- tempfile(fileext = ".R")
  on.exit(unlink(c(script, objects)), add = TRUE)
  writeLines(c(
    sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    load,
    sprintf("objects <- readRDS(%s)", deparse(objects)),
    "cat('SNAPSHOT=', ledgr::ledgr_snapshot_info(objects$snapshot)$verified_in_process, '\\n', sep = '')",
    "cat('EXPERIMENT=', ledgr::ledgr_snapshot_info(objects$experiment$snapshot)$verified_in_process, '\\n', sep = '')",
    "ledgr:::ledgr_snapshot_validate(objects$snapshot)",
    "cat('VALIDATED=', ledgr::ledgr_snapshot_info(objects$snapshot)$verified_in_process, '\\n', sep = '')",
    "ledgr::ledgr_snapshot_close(objects$snapshot)"
  ), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  out <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)), stdout = TRUE, stderr = TRUE))
  expect_null(attr(out, "status"))
  expect_identical(out[grepl("^(SNAPSHOT|EXPERIMENT|VALIDATED)=", out)],
                   c("SNAPSHOT=FALSE", "EXPERIMENT=FALSE", "VALIDATED=TRUE"))
})

test_that("rule 6 matches independent bar and fact block and section literals", {
  con <- disposable_connection()
  bar <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(-1, origin = "1970-01-01", tz = "UTC"),
                    open = 1, high = 2, low = 0.5, close = 1, volume = -0)
  fact <- data.frame(family = "caf\u00e9", scope_id = "", family_schema_version = 2L,
    knowledge = NA_character_, knowledge_assumption = NA_character_, shape = NA_character_, contract = NA_character_,
    snapshot_bound = NA, upstream_vintage_bound = NA, calendar_id = NA_character_, timezone = NA_character_,
    coverage_start = as.Date(NA_character_), coverage_end = as.Date(NA_character_), schedule_basis = NA_character_,
    provider = NA_character_, provider_version = NA_character_, calendar_name = NA_character_,
    adapter_normalization_version = NA_integer_, declared_session_open = NA_character_, declared_session_close = NA_character_,
    schedule_source = NA_character_, schedule_source_text = NA_character_, schedule_source_metadata_id = NA_character_,
    disposition = NA_character_, invalid_observations = NA_character_, acknowledged = NA, row_count = NA_integer_)
  expected <- list(
    snapshot_bars = c(paste0("0101014200017FFFFFFFFFFFFFFF01BFF000000000000001C000000000000000",
                            "01BFE000000000000001BFF0000000000000018000000000000000019000"),
                      "faad9c503e9fcf6cc0751778373d0d7f36bec005146abae29e24b8bba6cd06d8"),
    snapshot_fact_families = c("010101646267C4AA000100018000000202020202020202020202020202020202020202020202020200",
                               "5cf5ab1f2b8e32f656c289cce047d2991f27d63c55221391d6adb8be4b2826f8")
  )
  for (table in names(expected)) {
    bars <- table == "snapshot_bars"
    frame <- if (bars) bar else fact
    DBI::dbWriteTable(con, table, frame)
    if (bars) DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = '-0.0'::DOUBLE")
    # Bind the expected TIMESTAMP (not TIMESTAMPTZ) for the public witness.
    if (bars) DBI::dbExecute(con, "ALTER TABLE snapshot_bars ALTER ts_utc TYPE TIMESTAMP")
    row <- ledgr:::ledgr_r5_row(ledgr:::ledgr_r5_layout[[table]], bars)
    raw <- DBI::dbGetQuery(con, paste0("WITH numbered AS (SELECT 1 rn, ", row, " AS content FROM ", table,
      ") SELECT hex(", ledgr:::ledgr_r5_bytes(), ") AS bytes FROM numbered"))$bytes
    expect_identical(raw, expected[[table]][[1L]])
    ref <- r5_reference_block(frame, fact = !bars)
    expect_identical(paste(sprintf("%02X", as.integer(ref)), collapse = ""), raw)
    order <- if (bars) "instrument_id ASC NULLS LAST" else "family ASC NULLS LAST"
    section <- ledgr:::ledgr_r5_section_sql(table, ledgr:::ledgr_r5_block_sql(table, row, order, table))
    expect_identical(DBI::dbGetQuery(con, section)$digest, expected[[table]][[2L]])
    expect_identical(r5_reference_section(frame, table), expected[[table]][[2L]])
  }
})

test_that("the rule-6 canary runs once and refuses drift before seal or proof", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(1, 2, 3))), seal = FALSE)
  ledgr:::ledgr_snapshot_verified_reset()
  calls <- 0L
  original <- ledgr:::ledgr_r5_engine_read
  broken <- TRUE
  local_mocked_bindings(ledgr_r5_engine_read = function(con) {
    calls <<- calls + 1L
    ret <- original(con)
    if (broken) ret$bytes <- "00"
    ret
  }, .package = "ledgr")
  with_store(built$path, function(con) {
    expect_error(ledgr::ledgr_snapshot_seal(con, built$snapshot_id),
                 class = "ledgr_snapshot_hash_engine_incompatible")
    info <- ledgr::ledgr_snapshot_info(con, built$snapshot_id)
    expect_identical(info$status, "CREATED")
    expect_true(is.na(info$snapshot_hash))
    expect_false(info$verified_in_process)
    broken <<- FALSE
    ledgr::ledgr_snapshot_seal(con, built$snapshot_id)
  })
  opened <- ledgr::ledgr_snapshot_open(built$path, built$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(opened), add = TRUE)
  expect_identical(calls, 2L)
  ledgr:::ledgr_snapshot_verified_reset()
  broken <- TRUE
  expect_error(ledgr:::ledgr_snapshot_validate(opened), class = "ledgr_snapshot_hash_engine_incompatible")
  expect_false(ledgr::ledgr_snapshot_info(opened)$verified_in_process)
  expect_identical(calls, 3L)
})

test_that("borrowed and attached verification keep canonical order and the actual thread setting", {
  ids <- c("B", "a", "A")
  bars <- constant_bars(setNames(rep(list(c(1, 2, 3)), length(ids)), ids))
  candidate <- direct_snapshot(instrument_rows(ids), bars, seal = FALSE,
                               path = tempfile("quoted-store-", fileext = ".duckdb"))
  baseline <- direct_snapshot(instrument_rows(ids), bars)
  threads <- function(con) DBI::dbGetQuery(con, "SELECT current_setting('threads') n")$n
  with_store(candidate$path, function(con) {
    DBI::dbExecute(con, "SET threads = 2")
    brother <- DBI::dbConnect(con@driver, dbdir = candidate$path)
    on.exit(DBI::dbDisconnect(brother), add = TRUE)
    DBI::dbExecute(con, "SET default_order='DESC'")
    DBI::dbExecute(con, "SET default_null_order='NULLS_FIRST'")
    DBI::dbExecute(con, "SET default_collation='NOCASE'")
    # A caller macro must never replace a built-in even after the engine
    # check has already succeeded on a different connection.
    DBI::dbExecute(con, "CREATE MACRO sha256(x) AS 'wrong'")
    shadow_r5_operators(con)
    # Cut 70 LDG-3459: maintainer disposition 2026-12-29 retains the public
    # refusal and unchanged snapshot, alongside Cut 57's hash-level immunity.
    before <- DBI::dbGetQuery(con, "SELECT * FROM snapshots WHERE snapshot_id = ?",
                             params = list(candidate$snapshot_id))
    expect_error(ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id),
                 class = "ledgr_duckdb_setting_unsupported")
    after <- DBI::dbGetQuery(con, "SELECT * FROM snapshots WHERE snapshot_id = ?",
                            params = list(candidate$snapshot_id))
    expect_identical(after, before)
    expect_identical(after$status, "CREATED")
    expect_true(is.na(after$snapshot_hash))
    expect_true(is.na(after$snapshot_hash_rule_version))
    expect_identical(ledgr:::ledgr_snapshot_hash(con, candidate$snapshot_id), baseline$root)
    expect_identical(r5_reference_root(con, candidate$snapshot_id), baseline$root)
    DBI::dbExecute(con, "SET SESSION default_order = 'ASC'")
    DBI::dbExecute(con, "SET SESSION default_null_order = 'NULLS_LAST'")
    DBI::dbExecute(con, "SET SESSION default_collation = ''")
    expect_identical(ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id), baseline$root)
    expect_equal(threads(con), 2)
    expect_equal(threads(brother), 2)
  })
  run_path <- tempfile(fileext = ".duckdb")
  with_store(run_path, function(con) {
    DBI::dbExecute(con, "SET threads = 2")
    sibling <- DBI::dbConnect(con@driver, dbdir = run_path)
    on.exit(DBI::dbDisconnect(sibling), add = TRUE)
    shadow_r5_operators(con)
    bound <- ledgr:::ledgr_bind_source(con, list(kind = "external", locator = candidate$path,
      id = candidate$snapshot_id, root = baseline$root))
    on.exit(bound$release(), add = TRUE)
    expect_identical(ledgr:::ledgr_prove_source(bound$con, force = TRUE), baseline$root)
    expect_equal(threads(con), 2)
    expect_equal(threads(sibling), 2)
  })
})

test_that("rule 6 refuses malformed ordinary evidence and keeps unrelated DBI errors", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(1, 2, 3))))
  with_store(built$path, function(con) {
    hash <- function() ledgr:::ledgr_snapshot_hash(con, built$snapshot_id)
    DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = 'nan'::DOUBLE")
    expect_error(hash(), class = "ledgr_snapshot_hash_encoding_invalid")
    DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = 0")
    DBI::dbExecute(con, "SET errors_as_json = true")
    DBI::dbExecute(con, "UPDATE snapshot_bars SET ts_utc = TIMESTAMP 'infinity' WHERE ts_utc = (SELECT max(ts_utc) FROM snapshot_bars)")
    expect_error(hash(), class = "ledgr_snapshot_hash_invalid_timestamp")
    DBI::dbExecute(con, "DELETE FROM snapshot_bars WHERE NOT isfinite(ts_utc)")
    for (date in c("infinity", "-infinity")) {
      DBI::dbExecute(con, paste0("INSERT INTO snapshot_sessions VALUES ('direct','V', DATE '", date,
        "', TIMESTAMP '2020-01-01', TIMESTAMP '2020-01-02', NULL, 'closed', NULL, NULL,",
        "'user', 'evidenced', NULL, NULL, NULL)"))
      expect_error(hash(), class = "ledgr_snapshot_hash_invalid_timestamp")
      DBI::dbExecute(con, "DELETE FROM snapshot_sessions")
    }
    DBI::dbExecute(con, "CREATE TABLE substitute AS SELECT * FROM snapshot_bars")
    DBI::dbExecute(con, "DROP TABLE snapshot_bars")
    DBI::dbExecute(con, "ALTER TABLE substitute RENAME TO snapshot_bars")
    DBI::dbExecute(con, "INSERT INTO snapshot_bars SELECT * FROM snapshot_bars LIMIT 1")
    expect_error(hash(), class = "ledgr_snapshot_hash_order_invalid")

    # A primary key that includes another column does not prove hash-key
    # uniqueness, even though its members include every hash key column.
    DBI::dbExecute(con, "DELETE FROM snapshot_bars WHERE rowid = (SELECT max(rowid) FROM snapshot_bars)")
    DBI::dbExecute(con, "ALTER TABLE snapshot_bars ADD PRIMARY KEY (snapshot_id, instrument_id, ts_utc, open)")
    DBI::dbExecute(con, "INSERT INTO snapshot_bars SELECT * REPLACE (open + 1 AS open) FROM snapshot_bars LIMIT 1")
    expect_error(hash(), class = "ledgr_snapshot_hash_order_invalid")
    expect_error(ledgr:::ledgr_r5_query(con, "SELECT error('prefix ledgr-r5:invalid-timestamp')"),
                 class = "duckdb_error")
  })
})

test_that("rule 6 pins delimiter text, both signed zeros, and extreme timestamp and double bytes", {
  con <- disposable_connection()
  expected <- paste0(
    "010101423B4300017FFFF79C842FA50A0180080000000000000180000000000000000180000000000000000184",
    "010143C49D0001800008637BD05AF601BFF0000000000001018000000000000000018000000000000000018200"
  )
  pairs <- data.frame(s = c("A:B", "B\u00dc"),
    t = as.POSIXct(c(-9223372036854, 9223372036854), origin = "1970-01-01", tz = "UTC"),
    n = c(.Machine$double.xmin / 2, 1 + .Machine$double.eps), z = c(0, -0), u = c(-0, 0))
  row <- ledgr:::ledgr_r5_row(c(s = "s", t = "t", n = "n", z = "n", u = "n"))
  out <- DBI::dbGetQuery(con, paste0(
    "WITH inputs(rn,s,t,n,z,u) AS (VALUES ",
    "(1,'A:B',make_timestamp(-9223372036854000000), '1.1125369292536007e-308'::DOUBLE, 0::DOUBLE, '-0'::DOUBLE), ",
    "(2,'B\u00dc',make_timestamp(9223372036854000000), '1.0000000000000002'::DOUBLE, '-0'::DOUBLE, 0::DOUBLE)), ",
    "numbered AS (SELECT rn, ", row, " AS content FROM inputs) SELECT hex(", ledgr:::ledgr_r5_bytes(),
    ") AS bytes FROM numbered"
  ))
  expect_identical(out$bytes, expected)
  expect_identical(paste(sprintf("%02X", as.integer(r5_reference_block(pairs))), collapse = ""), expected)
  tick <- instrument_rows("A")
  tick$tick_size <- 0.010000005
  built <- direct_snapshot(tick, constant_bars(list(A = c(1, 2, 3))))
  with_store(built$path, function(con) {
    got <- ledgr:::ledgr_instrument_section(con, ledgr:::ledgr_r5_store(con, NULL), built$snapshot_id, 1L, 10000L)
    expect_identical(got, "436f75adc6aa29c4aa4a5d7f289e8d88d2ac1a37444459a2663ebafab3e2fc06")
  })
})

test_that("binary composite ranges do not lose rows when the first key changes", {
  con <- disposable_connection()
  expect_true(ledgr:::ledgr_create_schema(con))
  id <- ledgr::ledgr_snapshot_create(con, "ranged")
  DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instrument_rows(c("B", "A", "C", "a"))))
  # With 10,000 rows per batch the first boundary lands exactly at B;
  # another is inside a. C has no boundary and sorts between B and a.
  DBI::dbExecute(con, paste(
    "INSERT INTO snapshot_bars SELECT 'ranged',",
    "CASE WHEN i < 10000 THEN 'A' WHEN i < 11500 THEN 'B' WHEN i < 13000 THEN 'C' ELSE 'a' END,",
    "TIMESTAMP '2000-01-01' + i * INTERVAL 1 MINUTE, 1, 1, 1, 1, i::DOUBLE",
    "FROM range(23000) q(i) ORDER BY i DESC"
  ))
  ref <- r5_reference_root(con, id)
  DBI::dbExecute(con, "SET default_order='DESC'")
  DBI::dbExecute(con, "SET default_collation='NOCASE'")
  shadow_r5_operators(con)
  expect_identical(ledgr:::ledgr_snapshot_hash(con, id, batch_rows = 10000L), ref)
  expect_identical(ledgr:::ledgr_snapshot_hash(con, id, batch_rows = 20000L), ref)
})
