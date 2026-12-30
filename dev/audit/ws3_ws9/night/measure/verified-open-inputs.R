# Usage: Rscript --vanilla <this script> <installed library> <new output directory>
# Tiny recipe copied unchanged from dev/bench/cut57/build-public.R:21-41.
# Large SQL copied unchanged from that file's :48-64; n = 800000, native = schema 137.
# Only exported ledgr creation/seal/open APIs and DBI calls; no historical sourcing.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L, !file.exists(a[[2L]]))
lib <- normalizePath(a[[1L]], winslash = "/", mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), lib))
build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt")))
stopifnot(length(build) == 1L, grepl("^[0-9a-f]{40}$", build))
out <- a[[2L]]
stopifnot(dir.create(out, recursive = TRUE))
schema <- get("ledgr_experiment_store_schema_version", asNamespace("ledgr"))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L]))
content <- new.env(); sys.source(file.path(here, "../../protocol_draft/ws9-verified-open-1/workloads.R"), content)
describe <- function(id, path, source) {
  snapshot <- ledgr_snapshot_open(path, id, verify = TRUE)
  info <- ledgr_snapshot_info(snapshot)
  ledgr_snapshot_close(snapshot)
  common <- content$verified_open_content(path, id, info$snapshot_hash)
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  count <- function(table) DBI::dbGetQuery(con, paste("SELECT count(*) n FROM", table))$n[[1L]]
  data.frame(schema = schema, fixture = id, path = normalizePath(path, winslash = "/"),
    id = id, root = info$snapshot_hash, source = source, universe = "", build = build,
    bars = info$bar_count, instruments = info$instrument_count,
    sessions = count("snapshot_sessions"), lifetime = count("snapshot_lifetime"),
    fact_families = count("snapshot_fact_families"), content_digest = common)
}
tiny <- function(facts) {
  id <- if (facts) "tiny_facts" else "tiny_bars"
  path <- file.path(out, paste0(id, ".duckdb"))
  bars <- ledgr_sim_bars(2L, 64L, seed = 420L)
  if (facts) {
    open_days <- unique(as.Date(bars$ts_utc))
    days <- seq(min(open_days), max(open_days), by = "day")
    open <- days %in% open_days
    bars$ts_utc <- as.POSIXct(as.Date(bars$ts_utc), tz = "UTC") + 16 * 3600
    family <- ledgr_facts(ledgr_facts_sessions(data.frame(
      session_date = days, status = ifelse(open, "open", "closed"),
      session_open = ifelse(open, "09:30:00", NA_character_),
      session_close = ifelse(open, "16:00:00", NA_character_),
      knowledge_time = as.POSIXct(days, tz = "UTC") - 1
    ), venue_id = "CUT33", timezone = "UTC"))
  } else family <- NULL
  snapshot <- ledgr_snapshot_from_df(bars, facts = family, db_path = path, snapshot_id = id,
                                     price_basis = "split_adjusted")
  ledgr_snapshot_close(snapshot)
  describe(id, path, id)
}
large <- function() {
  id <- "large_facts"; path <- file.path(out, paste0(id, ".duckdb"))
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  stopifnot(schema %in% c(134L, 137L))
  n <- 800000L; native <- schema == 137L
  inst <- if (native) "NULL, NULL, NULL, NULL, NULL" else "'{}'"
  DBI::dbWithTransaction(con, {
    ledgr_snapshot_create(con, id, meta = list(price_basis = "split_adjusted"))
    DBI::dbExecute(con, paste0("INSERT INTO snapshot_instruments VALUES (?, 'A', 'A', 'USD', 'equity', 1, 0.01, ", inst, ")"),
                   params = list(id))
    DBI::dbExecute(con, paste("INSERT INTO snapshot_bars SELECT ?, 'A',",
      "TIMESTAMP '2000-01-01' + i * INTERVAL 1 DAY, 10, 11, 9, 10, 1 FROM range(2) t(i)"), params = list(id))
    DBI::dbExecute(con, if (native) paste(
      "INSERT INTO snapshot_fact_families (snapshot_id, \"family\", scope_id, family_schema_version, knowledge)",
      "VALUES (?, 'lifetime', 'instrument', 2, 'evidenced')") else "INSERT INTO snapshot_fact_families VALUES (?, 'lifetime', 'instrument', 1, '{}')",
                   params = list(id))
    DBI::dbExecute(con, paste("INSERT INTO snapshot_lifetime SELECT ?, printf('L%07d', i), 'A',",
      "TIMESTAMP '1900-01-01' + i * INTERVAL 1 DAY, TIMESTAMP '1900-01-02' + i * INTERVAL 1 DAY,",
      "NULL, 'known_active', NULL,",
      if (native) paste0(strrep("NULL, ", 12L), "'user', 'evidenced', NULL, NULL, NULL") else "'{}', '{}'",
      "FROM range(?) t(i)"), params = list(id, n))
  })
  ledgr_snapshot_seal(con, id)
  DBI::dbDisconnect(con, shutdown = TRUE); on.exit(NULL)
  describe(id, path, id)
}
# Persist each completed fixture even if a later build refuses; no library patch.
records <- list()
for (builder in list(function() tiny(FALSE), function() tiny(TRUE), large)) {
  t0 <- as.numeric(Sys.time())
  row <- builder()
  row$build_seconds <- as.numeric(Sys.time()) - t0
  records <- c(records, list(row))
  write.csv(do.call(rbind, records), file.path(out, "inputs.csv"), row.names = FALSE)
  cat(row$fixture, row$bars, row$lifetime, row$root, row$build_seconds, "\n")
  flush.console()
}
