# contracts.md#contract-native-parameter-storage
# Witnesses: raw DuckDB rows, hand-authored R inputs, and executed equity.

storage_hash <- function(values, role) {
  vapply(values, function(x) {
    ledgr:::ledgr_parameter_hex(ledgr:::ledgr_parameter_fingerprint(x, role))
  }, "")
}

storage_damage <- function(con, sql, read) {
  DBI::dbBegin(con)
  on.exit(DBI::dbRollback(con))
  for (statement in sql) expect_gt(DBI::dbExecute(con, statement), 0)
  expect_error(read(), class = "ledgr_parameter_evidence_invalid")
}

test_that("a bulk publication preserves shared, empty and heterogeneous inputs by position", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  repeated <- rep(intToUtf8(233L), 2)
  mixed <- list(
    a = structure(c(2L, NA_integer_), levels = c(intToUtf8(27700L), NA_character_), class = "factor"),
    b = structure(c(1L, NA_integer_), class = "Date"),
    c = structure(c(-0, NA_real_), class = "Date"),
    d = structure(-1L, class = c("POSIXct", "POSIXt"), tzone = "UTC"),
    e = structure(c(0, NA_real_), class = c("POSIXct", "POSIXt"), tzone = "UTC"),
    f = structure(list(NULL, list()), names = repeated),
    g = structure(c(NA_character_, intToUtf8(27700L)), names = repeated),
    h = list(integer(), character(), double(), logical(), structure(list(), names = character())),
    i = c(TRUE, NA, FALSE), j = c(-0, 0, NA_real_, 1 + .Machine$double.eps)
  )
  a <- rep(list(list(qty = 1L)), 1000)
  b <- lapply(1:1000, function(i) list(window = i))
  b[1:3] <- list(list(), mixed, list(nested = list(x = NULL, y = list(n = 2L))))
  deep <- 1
  for (i in 1:16) deep <- list(deep)
  b[[4]] <- list(x = deep)
  roles <- rep(c("strategy", "feature"), each = 1000)
  hashes <- c(storage_hash(a, "strategy"), storage_hash(b, "feature"))
  write <- function() {
    ledgr:::ledgr_parameter_write(
      con, "sweep", "bulk", rep(1:1000, 2), roles, hashes, c(a, b)
    )
  }
  expect_error(write(), class = "ledgr_internal_error")
  expect_error(DBI::dbWithTransaction(con, {
    write()
    stop("abort publication")
  }), "abort publication")
  for (table in c("parameter_nodes", "parameter_owners")) {
    expect_equal(DBI::dbGetQuery(con, paste("SELECT count(*) n FROM", table))$n, 0)
  }
  DBI::dbWithTransaction(con, write())
  result <- ledgr:::ledgr_parameter_read(con, "sweep", "bulk", rep(1:1000, 2), roles, hashes)
  expect_true(identical(result, c(a, b), num.eq = FALSE, attrib.as.set = FALSE))
  raw <- DBI::dbGetQuery(con, paste(
    "SELECT kind, backing, levels, labels, ints, strings FROM parameter_nodes",
    "WHERE role='feature' AND member=2 ORDER BY node"
  ))
  expect_identical(raw$levels[[2]], c(intToUtf8(27700L), NA_character_))
  expect_identical(raw$ints[[2]], c(2L, NA_integer_))
  expect_identical(raw$backing[3:6], rep(c("integer", "double"), 2))
  expect_identical(raw$labels[[7]], repeated)
  expect_identical(raw$ints[raw$kind == "integer"], list(integer()))
  expect_identical(raw$strings[raw$kind == "NULL"], list(NULL))
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM parameter_owners")$n, 2000)
})

test_that("the run catalogue, parent, role and member independently qualify a read", {
  con <- disposable_connection(tempfile(fileext = ".duckdb"))
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "ATTACH ':memory:' AS other")
  DBI::dbExecute(con, "USE other")
  attr(con, "ledgr_source_database") <- ledgr:::ledgr_database(con, "other")
  DBI::dbExecute(con, "CREATE TEMP TABLE parameter_nodes(decoy INTEGER)")
  x <- list(list(x = 1L))
  h <- storage_hash(x, "strategy")
  read <- function(kind = "run", id = "same", member = 1L, role = "strategy", hash = h) {
    ledgr:::ledgr_parameter_read(con, kind, id, member, role, hash)
  }
  id <- intToUtf8(233L)
  if (l10n_info()[["UTF-8"]]) Encoding(id) <- "unknown"
  DBI::dbWithTransaction(con, {
    ledgr:::ledgr_parameter_write(con, "run", id, 1L, "strategy", h, x)
    for (kind in c("run", "sweep", "promotion", "run_indicator", "sweep_indicator")) {
      role <- if (endsWith(kind, "indicator")) "indicator" else "strategy"
      ledgr:::ledgr_parameter_write(con, kind, "same", 1L, role, storage_hash(x, role), x)
    }
    ledgr:::ledgr_parameter_write(con, "run", "second", 1L, "strategy", h, x)
    ledgr:::ledgr_parameter_write(con, "promotion", "same", 2L, "feature",
                                 storage_hash(list(list()), "feature"), list(list()))
  })
  expect_identical(read(), x)
  expect_identical(read(id = intToUtf8(233L)), x)
  expect_error(read("alias"), class = "ledgr_parameter_evidence_invalid")
  expect_error(read("fold"), class = "ledgr_parameter_evidence_invalid")
  expect_identical(read("promotion", member = 2L, role = "feature",
                        hash = storage_hash(list(list()), "feature")), list(list()))
  for (kind in c("run_indicator", "sweep_indicator")) {
    expect_identical(read(kind, role = "indicator", hash = storage_hash(x, "indicator")), x)
  }
  expect_error(read(id = "absent"), class = "ledgr_invalid_run")
  expect_error(read("sweep", member = 2L), class = "ledgr_sweep_schema_incompatible")
  expect_error(read(role = "feature"), class = "ledgr_parameter_evidence_invalid")
  expect_error(read(hash = storage_hash(list(list(x = 2L)), "strategy")),
               class = "ledgr_parameter_evidence_invalid")
  DBI::dbExecute(con, ledgr:::ledgr_sql(con, paste(
    "UPDATE {run}parameter_owners SET binding=(SELECT binding FROM {run}parameter_owners",
    "WHERE parent_id='second') WHERE owner_kind='run' AND parent_id='same'"
  )))
  expect_error(read(), class = "ledgr_parameter_evidence_invalid")
  expect_identical(read("sweep"), x)
  expect_identical(read(id = "second"), x)
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM parameter_nodes")$n, 0)
})

test_that("a bounded read rejects corrupt counts and trees without exposing or repairing data", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  x <- list(list(a = NULL, b = 1:2, c = factor("a", levels = c("a", "b")),
                 d = structure(1, class = "Date"), e = list(y = 3)))
  h <- storage_hash(x, "strategy")
  DBI::dbWithTransaction(con, ledgr:::ledgr_parameter_write(con, "run", "r", 1L, "strategy", h, x))
  read <- function() ledgr:::ledgr_parameter_read(con, "run", "r", 1L, "strategy", h)
  local({
    testthat::local_mocked_bindings(
      ledgr_parameter_payload = function(...) stop("crossed payload boundary"), .package = "ledgr"
    )
    expect_error(read(), "crossed payload boundary")
    for (sql in c(
      "DELETE FROM parameter_nodes WHERE node=1",
      "DELETE FROM parameter_owners",
      "UPDATE parameter_owners SET node_count=65537",
      "UPDATE parameter_owners SET element_count=16777217",
      "UPDATE parameter_nodes SET size=1 WHERE node=3",
      "UPDATE parameter_nodes SET size=3 WHERE node=3",
      "UPDATE parameter_nodes SET ints=[NULL,NULL,NULL] WHERE node=3",
      "UPDATE parameter_nodes SET strings=[] WHERE node=2",
      "UPDATE parameter_nodes SET levels=['bad'] WHERE node=3",
      "UPDATE parameter_nodes SET labels=['a'] WHERE node=1",
      "UPDATE parameter_nodes SET backing='integer' WHERE node=5",
      "UPDATE parameter_nodes SET kind='call' WHERE node=3",
      "UPDATE parameter_nodes SET sibling=-2147483648 WHERE node=3"
    )) storage_damage(con, sql, read)
  })
  for (sql in c(
    "UPDATE parameter_nodes SET node=9 WHERE node=7",
    "UPDATE parameter_nodes SET parent_node=0 WHERE node=2",
    "UPDATE parameter_nodes SET parent_node=7 WHERE node=7",
    "UPDATE parameter_nodes SET parent_node=2 WHERE node=7",
    "UPDATE parameter_nodes SET sibling=1 WHERE node=3",
    "UPDATE parameter_nodes SET sibling=8 WHERE node=3",
    "UPDATE parameter_nodes SET ints=[3] WHERE node=4",
    "UPDATE parameter_nodes SET levels=[NULL,NULL] WHERE node=4",
    "UPDATE parameter_nodes SET levels=['a',chr(0)] WHERE node=4",
    "UPDATE parameter_nodes SET doubles=[0.5] WHERE node=5",
    "UPDATE parameter_nodes SET doubles=['NaN'::DOUBLE] WHERE node=5",
    "UPDATE parameter_nodes SET doubles=['Inf'::DOUBLE] WHERE node=5",
    "UPDATE parameter_nodes SET ints=[-2147483648,2] WHERE node=3",
    "UPDATE parameter_nodes SET labels=['a','a','c','d','e'] WHERE node=1",
    "UPDATE parameter_nodes SET labels=['b','a','c','d','e'] WHERE node=1",
    "UPDATE parameter_nodes SET labels=[' ','b','c','d','e'] WHERE node=1",
    "UPDATE parameter_nodes SET ints=[2,1] WHERE node=3"
  )) storage_damage(con, sql, read)
  expect_identical(read(), x)
  # Plant a legal-sized chain one list too deep, with a matching digest.
  deep <- 1
  for (i in 1:17) deep <- list(deep)
  deep <- list(list(x = deep))
  hash <- storage_hash(deep, "strategy")
  DBI::dbWithTransaction(con, ledgr:::ledgr_parameter_write(con, "run", "deep", 1L,
                                                           "strategy", hash, deep))
  expect_error(ledgr:::ledgr_parameter_read(con, "run", "deep", 1L, "strategy", hash),
               class = "ledgr_parameter_evidence_invalid")
})

test_that("a verified copy keeps the full map independent of the requested result order", {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sw <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)),
    three = list(strategy = list(qty = 3))), seed = 12L)
  expect_identical(sw$final_equity, c(1001, 1002, 1003))
  a <- list(list(qty = 1), list(qty = 2), list(qty = 3))
  b <- rep(list(list()), 3)
  view <- sw[c(2, 1), ]
  parent <- ledgr:::ledgr_sweep_storage_parent_row(view, sweep_id = "subset")
  saved <- ledgr:::ledgr_sweep_storage_candidate_rows(view, sweep_id = "subset")
  map <- tibble::tibble(
    candidate_row = 1:3, label = c("one", "two", "three"),
    strategy_hash = storage_hash(a, "strategy"), feature_hash = storage_hash(b, "feature"),
    resolution = "resolved", definition_links = rep(list(integer()), 3)
  )
  native <- ledgr:::ledgr_sweep_map(attr(view, "candidate_features"))
  expect_identical(native[names(map)], map)
  map <- native
  ledgr::ledgr_snapshot_close(snapshot)
  original <- disposable_connection(path)
  root <- ledgr:::ledgr_snapshot_hash(original, snapshot$snapshot_id)
  expect_error(ledgr:::ledgr_parameter_sweep_write(original, parent, map, saved, a, b),
               class = "ledgr_internal_error")
  wrong <- saved
  wrong$candidate_id <- rev(saved$candidate_id)
  expect_error(DBI::dbWithTransaction(original, ledgr:::ledgr_parameter_sweep_write(
    original, parent, map, wrong, a, b
  )), class = "ledgr_internal_error")
  DBI::dbWithTransaction(original, ledgr:::ledgr_parameter_sweep_write(
    original, parent, map, saved, a, b
  ))
  DBI::dbDisconnect(original, shutdown = TRUE)
  moved <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(path, moved))
  reopened <- ledgr::ledgr_snapshot_open(moved, verify = TRUE)
  expect_identical(reopened$snapshot_id, snapshot$snapshot_id)
  ledgr::ledgr_snapshot_close(reopened)
  con <- disposable_connection(moved)
  expect_identical(ledgr:::ledgr_snapshot_hash(con, snapshot$snapshot_id), root)
  read <- function() ledgr:::ledgr_parameter_sweep_read(con, "subset")
  expect_identical(DBI::dbGetQuery(con, paste(
    "SELECT doubles[1] qty FROM parameter_nodes WHERE role='strategy' AND node=2 ORDER BY member"
  ))$qty, c(1, 2, 3))
  restored <- read()
  expect_identical(restored$map$strategy, a)
  expect_identical(restored$map$feature, b)
  expect_identical(restored$saved$map_position, c(2L, 1L))
  expect_identical(restored$saved$execution_seed, sw$execution_seed[c(2, 1)])
  storage_damage(con, c("DELETE FROM parameter_nodes WHERE member=3",
                        "DELETE FROM parameter_owners WHERE member=3",
                        "DELETE FROM sweep_parameter_map WHERE map_position=3"), read)
  for (sql in c(
    "DELETE FROM sweep_candidates WHERE saved_position=2",
    "UPDATE sweep_candidates SET map_position=3-map_position",
    "UPDATE sweep_candidates SET saved_position=3-saved_position",
    "UPDATE sweep_candidates SET execution_seed=execution_seed+1",
    "UPDATE sweep_candidates SET saved_position=1",
    "UPDATE sweep_parameter_map SET definition_links=[2,1] WHERE map_position=3",
    "UPDATE sweep_parameter_map SET resolution='failed' WHERE map_position=3",
    "UPDATE sweep_parameter_map SET label='other' WHERE map_position=3",
    "UPDATE sweeps SET map_digest=saved_digest",
    "UPDATE sweeps SET saved_count=1"
  )) storage_damage(con, sql, read)
  expect_identical(read(), restored)
  # A separate isolated map with two aliases of one definition, one
  # mapping-only failure, nonsequential original rows and no seed.
  parent$sweep_id <- "links"
  saved$sweep_id <- "links"
  saved$candidate_row <- c(7L, 9L)
  saved$execution_seed <- NA_integer_
  map$candidate_row <- c(9L, 7L, 11L)
  map$resolution[3] <- "failed"
  grown <- integer()
  grown[1L] <- 1L
  grown[2L] <- 2L
  map$definition_links <- list(grown, 1:2, integer())
  definitions <- list(list(n = 3L), list(n = 2L))
  DBI::dbWithTransaction(con, {
    ledgr:::ledgr_parameter_write(con, "sweep_indicator", "links", 1:2, rep("indicator", 2),
                                  storage_hash(definitions, "indicator"), definitions)
    ledgr:::ledgr_parameter_sweep_write(con, parent, map, saved, a, b)
  })
  linked <- function() ledgr:::ledgr_parameter_sweep_read(con, "links")
  expect_identical(linked()$map$definition_links, list(1:2, 1:2, integer()))
  expect_identical(ledgr:::ledgr_parameter_read(
    con, "sweep_indicator", "links", 1:2, rep("indicator", 2),
    storage_hash(definitions, "indicator")
  ), definitions)
  expect_equal(DBI::dbGetQuery(con, paste(
    "SELECT count(*) n FROM parameter_owners WHERE parent_id='links' AND role='indicator'"
  ))$n, 2)
  storage_damage(con, paste("UPDATE sweep_parameter_map SET definition_links=[2,1]",
                            "WHERE sweep_id='links' AND map_position=2"), linked)
})
