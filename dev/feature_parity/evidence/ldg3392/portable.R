# LDG-3392. Three fresh installed R processes and an empty scratch directory.
library(ledgr)
args <- commandArgs(TRUE)
arm <- match.arg(args[[1L]], c("before", "after", "read"))
root <- normalizePath(args[[2L]], mustWork = TRUE)
path <- function(...) file.path(root, paste0(...))
if (arm == "read") {
  # Only installed imports plus base/recommended packages may be visible.
  stopifnot(!"TTR" %in% loadedNamespaces(), !length(find.package("TTR", quiet = TRUE)),
            !requireNamespace("TTR", quietly = TRUE))
  cat("TTR absent from", .libPaths(), "\n")
} else {
  stopifnot(requireNamespace("TTR", quietly = TRUE))
}
version <- ledgr:::ledgr_experiment_store_schema_version
engine <- ledgr:::ledgr_feature_engine_version()
stopifnot(version == if (arm == "before") 131L else 132L)
cat(arm, "format", version, "engine", engine, "\n")

create <- function(db, declared, feature) {
  dates <- as.Date("2020-01-01") + 0:7
  ts <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  facts <- if (declared) ledgr_facts(ledgr_facts_sessions(data.frame(
    session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1
  ), venue_id = "XNYS"))
  x <- 101:108
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = x, high = x + 1,
                     low = x - 1, close = x, volume = 1000)
  snap <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"),
    db_path = db, snapshot_id = "portable", facts = facts, price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snap))
  exp <- ledgr_experiment(snap, function(ctx, params) ctx$hold(),
    features = ledgr_feature_map(weighted = feature, mean_price = ledgr_ind_sma(2)),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  close(ledgr_run(exp, run_id = "original"))
}

read_record <- function(db) {
  con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  sql <- function(q) DBI::dbGetQuery(con, q)
  run <- sql("SELECT snapshot_hash, config_hash, config_json FROM runs")
  cfg <- ledgr:::ledgr_json_read_nested(run$config_json)
  stopifnot(identical(run$config_hash, ledgr:::config_hash(
    ledgr:::ledgr_publication_identity(cfg, run$config_json))))
  list(run = run, versions = sql("SELECT dependency_versions_json FROM run_provenance"),
       format = sql("SELECT value FROM ledgr_schema_metadata WHERE key = 'format_fingerprint'")$value,
       rows = if (version == 132L) sql("SELECT * FROM run_features ORDER BY feature_id"))
}

if (arm == "read") {
  # Tripwires are local to the reader process. Open and inspect the real file.
  for (fn in c("ledgr_call_strategy_fn", "ledgr_feature_certify", "ledgr_ttr_raw_call",
               "ledgr_history_compute_feature_series")) {
    invisible(trace(fn, quote(stop("unexpected execution on read")), print = FALSE, where = asNamespace("ledgr")))
  }
}
if (arm == "before") saveRDS(ledgr_ind_ttr("WMA", "close", n = 1), path("saved.rds"))
for (clock in c("bars", "sessions")) {
  db <- path(arm, "-", clock, ".duckdb")
  old <- path("before-", clock, ".duckdb")
  copy <- path("copy-", clock, ".duckdb")
  reference <- path(clock, ".rds")
  if (arm == "read") {
    snap <- ledgr_snapshot_open(copy, verify = TRUE)
    bt <- ledgr_run_open(snap, "original")
    stopifnot(identical(ledgr_results(bt, "equity")$equity, rep(1000, 8)))
    close(bt)
    ledgr_snapshot_close(snap)
    stopifnot(identical(read_record(copy), readRDS(reference)), !"TTR" %in% loadedNamespaces())
    cat(clock, "verified copy, original run, config, versions and rows identical\n")
    next
  }
  stopifnot(!file.exists(db))
  create(db, clock == "sessions", readRDS(path("saved.rds")))
  record <- read_record(db)
  cat(clock, "snapshot", record$run$snapshot_hash, "config", record$run$config_hash, "\n")
  if (arm == "before") {
    saveRDS(c(record, list(engine = engine)), reference)
    next
  }
  prior <- readRDS(reference)
  hash <- tools::md5sum(old)
  refusal <- tryCatch(ledgr_snapshot_open(old, verify = TRUE), error = identity)
  stopifnot(inherits(refusal, "ledgr_store_rebuild_required"), identical(hash, tools::md5sum(old)),
    !identical(prior$format, record$format), !identical(prior$engine, engine),
    identical(prior$run$snapshot_hash, record$run$snapshot_hash),
    identical(prior$run$config_hash, record$run$config_hash),
    identical(record$rows, data.frame(run_id = "original", feature_id = c("sma_2", "ttr_wma_1"),
      kind = c("native", "verified_adapter"), history_class = c("bounded", "history_dependent"),
      required_fields = "close", input_carry = "eligible")),
    !file.exists(paste0(db, ".wal")), file.copy(db, copy))
  saveRDS(record, reference)
  cat(clock, "old store refused unchanged, format changed, one closed file copied\n")
}
