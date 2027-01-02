# contracts.md#contract-snapshot-identity-and-verification
# Cut 57 LDG-3419 through LDG-3422. Inputs are independent of stored IDs.

test_that("a complete set, a partial set and intervals retain only exact scoped support", {
  at <- as.POSIXct("2024-01-02 16:00:00", tz = "UTC")
  bars <- constant_bars(list(AAA = 10:11, BBB = 10:11, CCC = 10:11), "2024-01-02")
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  probe <- function(second, full, interval) {
    facts <- data.frame(instrument_id = c("AAA", "BBB"), effective_from = at + c(0, 86400),
                        knowledge_time = at + c(0, 86400), source = "data",
                        source_text = c("first", "future"), source_metadata_id = c("a", "b"))
    sources <- data.frame(source_metadata_id = c("a", "b", "c", "d"),
                          canonical_build_id = c("first", "future", "header", "later"))
    if (interval) {
      facts$fact_id <- c("index|v1", second)
      facts$member <- TRUE
      f <- ledgr::ledgr_facts_membership_intervals(facts, "u", source_metadata = sources[1:2, ])
    } else {
      facts$set_id <- c("index|v1", second)
      facts$set_source_metadata_id <- c("c", "d")
      f <- ledgr::ledgr_facts_membership_snapshots(facts, "u", full, source_metadata = sources)
    }
    bundle <- ledgr::ledgr_facts(f)
    path <- tempfile(fileext = ".duckdb")
    moved <- tempfile(fileext = ".duckdb")
    snap <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, facts = bundle)
    on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE)
    inspect <- function(x) {
      for (id in c("AAA", "CCC")) {
        got <- ledgr::ledgr_facts_resolve(x, "membership", "u", at, instruments = id)
        header <- !interval && (full || id == "AAA")
        expected <- as.character(c(if (header) "set:index|v1",
          if (id == "AAA") paste0("fact:", f$rows$fact_id[f$rows$instrument_id == id])))
        expect_setequal(got$evidence$evidence_id, expected)
        expect_identical(got$evidence$knowledge_time, rep(at, length(expected)))
        expect_identical(got$rows$member, if (id == "AAA") TRUE else if (header) FALSE else NA)
        expect_setequal(as.character(got$metadata$source_metadata$canonical_build_id),
                        as.character(c(if (header) "header", if (id == "AAA") "first")))
        expect_false(any(grepl("2024-01-03", capture.output(print(got)))))
      }
      expect_true(any(ledgr::ledgr_facts_history(x, "membership", "u")$evidence$knowledge_time > at))
    }
    inspect(f)
    inspect(bundle)
    inspect(snap)
    ledgr::ledgr_snapshot_close(snap)
    expect_true(file.rename(path, moved))
    snap <- ledgr::ledgr_snapshot_open(moved, verify = TRUE)
    inspect(snap)
  }
  probe("index", TRUE, FALSE)
  probe("other", TRUE, FALSE)
  probe("index", FALSE, FALSE)
  probe("index", TRUE, TRUE)
})

test_that("set notes are independent of member notes and family versions precede interpretation", {
  at <- as.POSIXct("2024-01-02", tz = "UTC")
  x <- data.frame(instrument_id = c("AAA", "BBB"), effective_from = at, knowledge_time = at,
                  source_text = c("a", "b"), set_source_text = "bulletin")
  make <- function(x) ledgr::ledgr_facts_membership_snapshots(x, "u")
  f <- make(x)
  expect_identical(f$headers$source_text, "bulletin")
  expect_identical(f$rows$source_text, c("a", "b"))
  list_input <- data.frame(effective_from = at, knowledge_time = at, set_source_text = "bulletin")
  list_input$members <- list(c("BBB", "AAA"))
  list_input$source_text <- list(c("b", "a"))
  expect_identical(make(list_input), f)
  expect_identical(make(x[2:1, ]), f)
  expect_identical(make(x[c(2, 1, 2), ]), f)
  expect_error(make(transform(x, set_source_text = c("", NA))), class = "ledgr_fact_invalid_membership_set")
  expect_error(make(transform(x, instrument_id = "AAA")), class = "ledgr_fact_invalid_membership_set")
  expect_error(make(transform(x, provenance_json = "{}")), class = "ledgr_fact_invalid_provenance")
  x$set_source_text <- NULL
  x$source_text <- "a"
  expect_identical(make(x)$headers$source_text, NA_character_)
  bundle <- ledgr::ledgr_facts(f)
  for (marker in list(NULL, NA_integer_, 1L, 3L, 2, 2.1, "2", c(2L, 2L))) {
    old <- f
    old$schema_version <- marker
    old$schema_version_extra <- 2L
    expect_error(ledgr::ledgr_facts(old), class = "ledgr_invalid_facts")
    expect_error(ledgr::ledgr_facts_history(old, "membership", "u"), class = "ledgr_invalid_facts")
    for (child in c(TRUE, FALSE)) {
      b <- bundle
      if (child) b$families[[1]] <- old else b$schema_version <- marker
      expect_error(ledgr::ledgr_facts_validate(b, NULL), class = "ledgr_invalid_facts")
      expect_error(ledgr::ledgr_facts_resolve(b, "membership", "u", at), class = "ledgr_invalid_facts")
      expect_error(ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 1:2)), facts = b,
                   db_path = tempfile(fileext = ".duckdb")), class = "ledgr_invalid_facts")
    }
  }
  f$metadata$universe_id <- "wrong"
  expect_error(ledgr::ledgr_facts(f), class = "ledgr_invalid_facts")
})

test_that("recorded metadata has a separate owner, typed absence and no effect on seal identity", {
  bars <- constant_bars(list(AAA = 1:3))
  inst <- instrument_rows("AAA")
  user <- list(tag = factor("two", levels = c("one", "two")), when = as.Date("2001-01-01"))
  built <- direct_snapshot(inst, bars, meta = list(n_bars = 999, price_basis = NULL, note = user))
  expect_identical(direct_snapshot(inst, bars)$root, built$root)
  with_store(built$path, function(con) {
    info <- ledgr::ledgr_snapshot_info(con, built$snapshot_id)
    expect_identical(info$bar_count, 3L)
    expect_identical(info$metadata[[1]]$n_bars, 999L)
    expect_identical(info$metadata[[1]]$note, user)
    expect_identical(ledgr::ledgr_snapshot_list(con)$metadata, info$metadata)
    created <- ledgr::ledgr_snapshot_create(con, "new", list(start_date = NULL, n_bars = NA, price_basis = ""))
    meta <- ledgr::ledgr_snapshot_info(con, created)$metadata[[1]]
    expect_setequal(names(meta), c("start_date", "n_bars", "price_basis"))
    expect_s3_class(meta$start_date, "POSIXct")
    expect_identical(meta$n_bars, NA_integer_)
    expect_identical(meta$price_basis, NA_character_)
    for (bad in list(list(n_bars = "999"), list(1), list(x = raw(1)), list(x = matrix(1)),
                     list(x = 1, x = 2), list(x = ordered("a")))) {
      expect_error(ledgr::ledgr_snapshot_create(con, "bad", bad), class = "ledgr_invalid_snapshot_metadata")
    }
    expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM snapshots WHERE snapshot_id='bad'")$n, 0)
    DBI::dbExecute(con, "DELETE FROM parameter_nodes WHERE owner_kind='snapshot' AND parent_id='new'")
    expect_error(ledgr::ledgr_snapshot_info(con, "new"), class = "ledgr_parameter_evidence_invalid")
    expect_identical(ledgr::ledgr_snapshot_info(con, built$snapshot_id)$metadata, info$metadata)
  })
})

test_that("opening verifies even empty notes and keeps recorded counts independent", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = 1:3)),
                           meta = list(n_bars = 999L))
  id <- built$snapshot_id
  for (key in list(NULL, id)) {
    handle <- ledgr::ledgr_snapshot_open(built$path, key, verify = TRUE)
    expect_identical(handle$metadata$n_bars, 999L)
    expect_identical(handle$metadata, ledgr::ledgr_snapshot_info(handle)$metadata[[1L]])
    ledgr::ledgr_snapshot_close(handle)
  }
  with_store(built$path, function(con) {
    release <- ledgr:::ledgr_store_register(built$path, con)
    on.exit(release())
    damage <- function(sql) {
      DBI::dbBegin(con)
      on.exit(DBI::dbRollback(con))
      DBI::dbExecute(con, sql)
      expect_error(ledgr::ledgr_snapshot_open(built$path, id), class = "ledgr_parameter_evidence_invalid")
      expect_error(ledgr::ledgr_snapshot_open(built$path), class = "ledgr_parameter_evidence_invalid")
    }
    damage("DELETE FROM parameter_owners")
    damage("UPDATE parameter_owners SET binding = 'other'")
    damage("UPDATE parameter_owners SET fingerprint = 'other'")
    damage("UPDATE parameter_owners SET element_count = 1")
    damage("UPDATE parameter_nodes SET strings = []")
    damage("UPDATE parameter_nodes SET kind = 'NULL'")
    damage("UPDATE parameter_nodes SET sibling = 2")
    damage("INSERT INTO parameter_nodes SELECT * REPLACE (2 AS node, 1 AS parent_node) FROM parameter_nodes")
    expect_identical(ledgr::ledgr_snapshot_info(con, id)$bar_count, 3L)
    ledgr::ledgr_snapshot_create(con, "sibling")
    DBI::dbExecute(con, "DELETE FROM parameter_nodes WHERE parent_id = 'sibling'")
    expect_error(ledgr::ledgr_snapshot_open(built$path), class = "ledgr_parameter_evidence_invalid")
    handle <- ledgr::ledgr_snapshot_open(built$path, id)
    expect_identical(handle$metadata$n_bars, 999L)
    ledgr::ledgr_snapshot_close(handle)
  })
})

test_that("one instrument block reuses a read-only connection only after exhaustion", {
  built <- direct_snapshot(instrument_rows(c("AAA", "BBB")), constant_bars(list(AAA = 1:3, BBB = 2:4)))
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), built$path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  testthat::local_mocked_bindings(ledgr_admission_connection = function() stop("extra engine"), .package = "ledgr")
  source <- ledgr:::ledgr_r5_store(con, NULL)
  tables <- sort(DBI::dbListTables(con))
  DBI::dbBegin(con)
  expect_identical(ledgr:::ledgr_snapshot_hash(con, built$snapshot_id, chunk_size = 1L), built$root)
  expect_identical(sort(DBI::dbListTables(con)), tables)
  expect_error(ledgr:::ledgr_instrument_section(con, source, built$snapshot_id, 1L, 1L),
               "Unexpected instrument row")
  expect_identical(ledgr:::ledgr_snapshot_hash(con, built$snapshot_id), built$root)
  DBI::dbRollback(con)
  expect_identical(sort(DBI::dbListTables(con)), tables)
})

test_that("a relocated envelope resolves only its own nodes alongside decoys and a distinct copy", {
  bars <- constant_bars(list(AAA = 1:3))
  original <- direct_snapshot(instrument_rows("AAA"), bars, meta = list(note = "original"))
  id <- original$snapshot_id
  fingerprint <- function(con) ledgr:::ledgr_snapshot_read_header(con, id, with_counts = TRUE)$user_fingerprint
  old <- with_store(original$path, fingerprint)
  empty <- direct_snapshot(instrument_rows("AAA"), bars)
  expect_identical(empty$root, original$root)
  damaged <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(empty$path, damaged))
  with_store(damaged, function(con) DBI::dbExecute(con, "DELETE FROM parameter_nodes"))
  path <- tempfile(fileext = ".duckdb")
  other <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(original$path, path))
  expect_false(file.exists(original$path))
  expect_true(file.copy(path, other))
  with_store(other, function(con) {
    user <- list(note = "copy")
    hash <- ledgr:::ledgr_run_record_hash(user, "metadata")
    DBI::dbWithTransaction(con, {
      DBI::dbExecute(con, "DELETE FROM parameter_nodes")
      DBI::dbExecute(con, "DELETE FROM parameter_owners")
      ledgr:::ledgr_parameter_write(con, "snapshot", id, 0L, "metadata", hash, list(user))
      DBI::dbExecute(con, "UPDATE snapshots SET user_fingerprint=?", params = list(hash))
    })
    expect_false(identical(old, fingerprint(con)))
  })
  with_store(tempfile(fileext = ".duckdb"), function(con) {
    ledgr::ledgr_snapshot_create(con, id, meta = list(note = "decoy"))
    for (table in c("parameter_nodes", "parameter_owners", "snapshots")) {
      DBI::dbExecute(con, paste("CREATE TEMP TABLE", table, "AS SELECT * FROM", table))
    }
    bind <- function(file) {
      ledgr:::ledgr_bind_source(con, list(kind = "external", id = id, locator = file,
                                         root = original$root))
    }
    first <- bind(path)
    on.exit(first$release(), add = TRUE)
    second <- bind(other)
    on.exit(second$release(), add = TRUE)
    ledgr:::ledgr_prove_source(first$con, force = TRUE)
    ledgr:::ledgr_prove_source(second$con, force = TRUE)
    expect_identical(fingerprint(first$con), old)
    expect_identical(ledgr::ledgr_snapshot_info(first$con, id)$metadata[[1]]$note, "original")
    expect_identical(ledgr::ledgr_snapshot_info(second$con, id)$metadata[[1]]$note, "copy")
    expect_identical(ledgr::ledgr_snapshot_info(con, id)$metadata[[1]]$note, "decoy")
    plain <- bind(empty$path)
    on.exit(plain$release(), add = TRUE)
    broken <- bind(damaged)
    on.exit(broken$release(), add = TRUE)
    expect_null(ledgr::ledgr_snapshot_info(plain$con, id)$metadata[[1]]$note)
    expect_error(ledgr::ledgr_snapshot_info(broken$con, id), class = "ledgr_parameter_evidence_invalid")
  })
})

test_that("retained submissions keep actual typed slots and exclude only extras from the root", {
  time <- as.POSIXct("2024-01-02", tz = "UTC")
  session <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(time), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = time), "X")
  bars <- data.frame(instrument_id = "AAA", ts_utc = time + c(57600, 1, 2), open = 10,
                     high = c(10, 10, 9), low = 9, close = 10,
                     vendor = factor(c("a", "b", "c"), levels = c("b", "c", "a")),
                     when = as.Date(time), rank = 1:3, code = c(NA_real_, Inf, NaN),
                     note = c("", "\u00e9", NA_character_), flag = c(TRUE, FALSE, NA))
  make <- function(x) {
    ledgr::ledgr_snapshot_from_df(x, db_path = tempfile(fileext = ".duckdb"),
      facts = ledgr::ledgr_facts(session), invalid_observations = "quarantine")
  }
  snap <- make(bars)
  on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE)
  q <- ledgr::ledgr_snapshot_quarantine(snap)
  for (i in 2:3) {
    original <- q$original_row[[match(bars$ts_utc[i], q$supplied_ts_utc)]]
    expect_identical(original, lapply(bars, `[`, i))
  }
  changed <- make(transform(bars, code = 40L))
  on.exit(ledgr::ledgr_snapshot_close(changed), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(changed)$snapshot_hash, ledgr::ledgr_snapshot_info(snap)$snapshot_hash)
  for (extra in list(as.raw(1:3), as.difftime(1:3, units = "secs"), as.list(1:3))) {
    x <- bars
    x$extra <- extra
    expect_error(make(x), class = "ledgr_invalid_observation_field")
    # Default mode retains off-session bars but discards a rejected submission.
    expect_error(ledgr::ledgr_facts_validate(ledgr::ledgr_facts(session), x),
                 class = "ledgr_invalid_observation_field")
    without_off <- x[c(1, 3), ]
    facts <- ledgr::ledgr_facts(session)
    report <- ledgr::ledgr_facts_validate(facts, without_off)
    expect_false(report$can_seal)
    expect_identical(report$observations$reason, c("accepted", "ohlc_invalid"))
    refusal <- tryCatch(ledgr::ledgr_snapshot_from_df(without_off, facts = facts,
      db_path = tempfile(fileext = ".duckdb")), error = identity)
    expect_s3_class(refusal, "ledgr_availability_validation_failed")
    expect_identical(refusal$validation$observations, report$observations)
  }
  con <- ledgr:::get_connection(snap)
  for (sql in c("UPDATE snapshot_observation_fields SET text='bad' WHERE field_name='rank'",
                "UPDATE snapshot_observation_fields SET ordinal=999 WHERE field_name='flag'",
                "DELETE FROM snapshot_observation_levels WHERE level_index=1",
                "DELETE FROM snapshot_observation_fields WHERE field_name='close'",
                "UPDATE snapshot_observation_quarantine SET disposition='excluded'")) {
    DBI::dbBegin(con)
    DBI::dbExecute(con, sql)
    expect_error(ledgr:::ledgr_snapshot_hash(con, snap$snapshot_id), class = "ledgr_snapshot_observation_invalid")
    DBI::dbRollback(con)
  }
})
