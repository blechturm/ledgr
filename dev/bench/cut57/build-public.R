# Build same-source public fixtures with one installed arm per invocation.
# Output directory must be new; no existing store is opened for writing.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L))
lib <- normalizePath(args[[1L]], winslash = "/")
.libPaths(c(lib, .libPaths()))
library(ledgr)
stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), lib))
out <- args[[2L]]
stopifnot(!file.exists(out), dir.create(out, recursive = TRUE))
schema <- ledgr:::ledgr_experiment_store_schema_version

describe <- function(id, path, source) {
  snapshot <- ledgr_snapshot_open(path, id)
  on.exit(ledgr_snapshot_close(snapshot))
  data.frame(schema = schema, fixture = id, path = normalizePath(path, winslash = "/"),
             id = id, root = ledgr_snapshot_info(snapshot)$snapshot_hash, source = source,
             universe = "")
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

large <- function(id, n, order = NULL) {
  path <- file.path(out, paste0(id, ".duckdb"))
  con <- ledgr_db_init(path)
  stopifnot(schema %in% c(134L, 135L))
  native <- schema == 135L
  inst <- if (native) "NULL, NULL, NULL, NULL, NULL" else "'{}'"
  DBI::dbWithTransaction(con, {
    ledgr_snapshot_create(con, id, meta = list(price_basis = "split_adjusted"))
    if (is.null(order)) {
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
    } else {
      DBI::dbExecute(con, paste("INSERT INTO snapshot_instruments SELECT ?, printf('I%04d', i),",
        "printf('I%04d', i), 'USD', 'equity', 1, 0.01,", inst, "FROM range(1000) t(i)"), params = list(id))
      sql <- paste("INSERT INTO snapshot_bars SELECT ?, printf('I%04d', i % 1000),",
        "TIMESTAMP '2000-01-01' + (i // 1000) * INTERVAL 1 MINUTE, 10, 11, 9, 10, 1 FROM range(?) t(i)",
        if (order == "instrument") "ORDER BY (i % 1000), (i // 1000)" else "ORDER BY i")
      DBI::dbExecute(con, sql, params = list(id, n))
    }
  })
  ledgr_snapshot_seal(con, id)
  DBI::dbDisconnect(con, shutdown = TRUE)
  describe(id, path, id)
}

keep <- if (length(args) == 3L) strsplit(args[[3L]], ",", fixed = TRUE)[[1L]] else c("tiny", "dense", "growth")
records <- list()
if ("tiny" %in% keep) records <- c(records, list(tiny(FALSE), tiny(TRUE)))
if ("dense" %in% keep) {
  path <- file.path(out, "dense.duckdb")
  snapshot <- ledgr_snapshot_from_df(ledgr_sim_bars(100L, 756L, seed = 420L), db_path = path,
                                     snapshot_id = "dense", price_basis = "split_adjusted")
  ledgr_snapshot_close(snapshot)
  records <- c(records, list(describe("dense", path, "dense")))
}
if ("growth" %in% keep) {
  records <- c(records, lapply(c(100000L, 400000L, 800000L), function(n) {
    large(if (n == 800000L) "large_facts" else paste0("facts_", n), n)
  }))
  for (order in c("instrument", "date")) {
    records <- c(records, lapply(c(500000L, 1000000L, 2000000L, 5000000L), function(n) {
      large(paste(order, n, sep = "_"), n, order)
    }))
  }
}
stopifnot(length(records) > 0L)
utils::write.csv(do.call(rbind, records), file.path(out, "inputs.csv"), row.names = FALSE)
