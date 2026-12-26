# Run against an installed candidate. Expectations are the unchanged
# pre-implementation predictions, never values written by this script.
library(ledgr)
pins <- read.table(commandArgs(TRUE)[1], colClasses = "character")
expected <- setNames(pins$V2, pins$V1)
seen <- character()
check <- function(name, value) {
  if (!identical(unname(value), expected[[name]])) {
    stop(name, " expected ", expected[[name]], " received ", value)
  }
  seen <<- c(seen, name)
}
layout <- ledgr:::ledgr_snapshot_layout
key <- ledgr:::ledgr_native_key
query <- ledgr:::ledgr_native_query
bytes <- function(frame, fields) {
  query(frame, paste0("SELECT lower(hex(", key(fields), ")) AS h FROM @input"))$h
}
wire <- function(table, frame) bytes(frame[names(layout[[table]])], layout[[table]])
section <- ledgr:::ledgr_frame_section
blocks <- function(table, rows) {
  fields <- layout[[table]]
  ordering <- paste(ledgr:::ledgr_r5_key_expr(ledgr:::ledgr_snapshot_keys[[table]], fields),
                    "ASC NULLS LAST", collapse = ", ")
  sql <- ledgr:::ledgr_r5_block_sql(table, ledgr:::ledgr_r5_row(fields), ordering, "@input")
  got <- query(rows, sql)
  got$digest[order(got$block_no)]
}
at <- as.POSIXct(0, origin = "1970-01-01", tz = "UTC")
day <- as.Date("1970-01-01")
before <- at - 1
scalar <- function(x) query(data.frame(x),
  "SELECT lower(hex(create_sort_key(x, 'ASC NULLS LAST'))) h FROM @input")$h
check("null", scalar(NA_character_))
check("empty", scalar(""))
check("utf8", scalar("\u00e9"))
check("minus_one", query(data.frame(x = before),
  "SELECT lower(hex(create_sort_key(epoch_us(x)//1000000, 'ASC NULLS LAST'))) h FROM @input")$h)
check("signed", bytes(data.frame(a = -1/Inf, b = 0), c(a = "n", b = "n")))
bar <- data.frame(instrument_id = "A", ts_utc = before, open = 1, high = 2,
                  low = .5, close = 1, volume = -1/Inf)
check("bar", wire("snapshot_bars", bar))
check("bar_block", blocks("snapshot_bars", bar))
check("bar_section", section("snapshot_bars", bar))
many <- bar[rep(1L, 10001L), ]
many$ts_utc <- at + 0:10000
check("block2", blocks("snapshot_bars", many)[2])
check("boundary", section("snapshot_bars", many))
src <- data.frame(source_metadata_id = c("x", "y"), canonical_build_id = c("build1", "build2"))
sets <- function(s = "a", keys = c("x", "y")) {
  x <- data.frame(instrument_id = NA_character_, effective_from = c(before, at),
    knowledge_time = c(before, at), set_id = c("one", "two"), source = c(s, "b"),
    set_source_text = "", set_source_metadata_id = keys)
  ledgr_facts_membership_snapshots(x, "U", source_metadata = src)
}
u <- sets()
check("set", wire("snapshot_membership_sets", u$headers[1, ]))
check("set_block", blocks("snapshot_membership_sets", u$headers[names(layout$snapshot_membership_sets)]))
check("set_section", section("snapshot_membership_sets", u$headers))
check("family", u$fact_hash)
check("bundle", ledgr_facts(u)$bundle_hash)
generated <- ledgr_facts_membership_snapshots(data.frame(instrument_id = NA_character_,
  effective_from = before, knowledge_time = before, source = "a"), "U")
stopifnot(generated$headers$set_id == paste0("set_", substr(expected[["generated_set"]], 1, 24)))
v <- function(note) ledgr_facts_membership_snapshots(data.frame(instrument_id = NA_character_,
  effective_from = before, knowledge_time = before, source = "a", set_id = "one", set_source_text = note), "V")
check("other_scope", v("a")$fact_hash)
check("other_changed", v("b")$fact_hash)
venue <- ledgr_facts_sessions(data.frame(session_date = day, status = "open", session_open = "01:00:00",
  session_close = "02:00:00", knowledge_time = before, source = "s"), "X")
check("venue", venue$fact_hash)
check("multi", ledgr_facts(venue, u, v("a"))$bundle_hash)
check("multi_changed", ledgr_facts(venue, v("b"), u)$bundle_hash)
con <- ledgr_db_init(":memory:")
ledgr_snapshot_create(con, "empty")
check("empty_root", ledgr:::ledgr_snapshot_hash(con, "empty"))
DBI::dbDisconnect(con, shutdown = TRUE)
seal <- function(f) {
  snap <- ledgr_snapshot_from_df(bar, instruments_df = data.frame(instrument_id = "A", asset_class = "stock"),
    facts = ledgr_facts(f), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snap))
  ledgr_snapshot_info(snap)$snapshot_hash
}
check("root", seal(u))
check("changed", seal(sets("c")))
check("swap", seal(sets(keys = rev(c("x", "y")))))
limit <- ledgr:::ledgr_native_empty(layout$snapshot_source_metadata, 10001L)
limit$family <- "membership"
limit$scope_id <- "U"
limit$source_metadata_id <- sprintf("k%05d", 1:10001)
limit$canonical_build_id <- "b"
check("r6_block2", blocks("snapshot_source_metadata", limit)[2])
check("r6_boundary", section("snapshot_source_metadata", limit))
life <- data.frame(instrument_id = "A", effective_from = day, knowledge_time = before,
                   assertion = "known_active", source = "s", source_text = "n")
l <- ledgr_facts_lifetime(life)
supplied <- ledgr_facts_lifetime(transform(life, fact_id = "a"))
stopifnot(supplied$rows$fact_id == paste0("fact_", substr(expected[["supplied"]], 1, 32)),
          l$rows$fact_id == paste0("fact_", substr(expected[["assertion"]], 1, 32)))
resolved <- ledgr_facts(l, venue)$families[[1]]$rows
check("life", wire("snapshot_lifetime", resolved))
check("life_section", section("snapshot_lifetime", resolved))
member <- ledgr_facts_membership_snapshots(data.frame(instrument_id = "A", effective_from = day,
  knowledge_time = before, source = "s", set_id = "one", source_text = "m", source_metadata_id = "x"),
  "U", source_metadata = src[1, ])
check("membership", wire("snapshot_membership", ledgr_facts(member, venue)$families[[1]]$rows))
status <- ledgr_facts_trading_status(data.frame(instrument_id = "A", effective_from = at,
  knowledge_time = at + 0:1, status = c("halted", "active"), source = "feed", precedence = 1:2,
  fact_id = c("a", "b"), revision_id = c("r1", "r2"), supersedes_fact_id = c(NA, "a"),
  source_text = c(NA, "revision"), source_metadata_id = c(NA, "y")), source_metadata = src[2, ])
check("trading_status", wire("snapshot_trading_status", status$rows[status$rows$revision_id == "r2", ]))
override <- data.frame(session_date = day, status = "open", session_open = "09:30:00",
  session_close = "13:00:00", knowledge_time = before, source = "s", source_text = "early", source_metadata_id = "z")
cal <- ledgr_facts_sessions_qlcal(qlcal::getCalendar("UnitedStates/NYSE"), day, day + 1,
  "X", "UTC", "09:30:00", "16:00:00", "evidenced", before, override, source = "s",
  source_metadata = data.frame(source_metadata_id = "z"))
check("session_overrides", wire("snapshot_session_overrides", cal$metadata$overrides))
act <- ledgr:::ledgr_native_empty(layout$snapshot_equity_corporate_actions, 2L)
act$fact_id <- "f"
act$subtype <- "ordinary_cash_dividend"
act$parent_instrument_id <- "A"
act$entitlement_time <- act$effective_time <- at
act$knowledge_time <- before
act$complete <- TRUE
act$provenance_tier <- "snapshot_bound"
act$gross_cash_per_parent_unit <- c(-1/Inf, NA_real_)
act$gross_cash_validated <- c(TRUE, FALSE)
act$recipient_identity_validated <- FALSE
act$recipient_quantity_per_parent_unit <- rev(act$gross_cash_per_parent_unit)
act$recipient_quantity_validated <- !act$gross_cash_validated
act$source <- "s"
act$knowledge <- "evidenced"
check("action", wire("snapshot_equity_corporate_actions", act)[1])
check("action_mask2", wire("snapshot_equity_corporate_actions", act)[2])
nan <- ledgr:::ledgr_observation_fields(data.frame(x = NaN), 1L)
check("cell", ledgr:::ledgr_cell_hashes(nan$fields, nan$levels))
# No tzone attribute in this particular submitted-field fixture.
invalid <- data.frame(instrument_id = "A", ts_utc = at, open = 10, high = 9, low = 10, close = 10)
attr(invalid$ts_utc, "tzone") <- NULL
for (name in c("reject", "reject_extra")) {
  if (name == "reject_extra") invalid$extra <- "vendor"
  bars <- invalid[c(1, 1), ]
  bars$ts_utc[2] <- at + 7200
  bars$high[2] <- 10
  snap <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(venue), invalid_observations = "quarantine",
                                 db_path = tempfile(fileext = ".duckdb"))
  q <- ledgr_snapshot_quarantine(snap)
  stopifnot(q$quarantine_id == paste0("quarantine_", substr(expected[[name]], 1, 32)))
  con <- ledgr:::get_connection(snap)
  check("quarantine", ledgr:::ledgr_observation_section(con, ledgr:::ledgr_r5_store(con, NULL),
                                                        snap$snapshot_id, TRUE))
  ledgr_snapshot_close(snap)
}
short <- c("assertion", "supplied", "generated_set", "reject", "reject_extra")
stopifnot(setequal(c(seen, short), names(expected)))
message(length(unique(seen)), " full pins and ", length(short), " published ID prefixes agree")
