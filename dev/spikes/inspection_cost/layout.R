# Isolate the same logical data in fresh, closed files, pricing indexes too.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "core.R"))
where <- commandArgs(TRUE)[1L]
open <- function(path) dbConnect(duckdb::duckdb(shared_home = FALSE), path)
source_db <- open(file.path(where, "two.duckdb"))
raw <- dbReadTable(source_db, "walk_forward_scores")
dbDisconnect(source_db, shutdown = TRUE)
source_db <- open(file.path(where, "trace.duckdb"))
physical <- dbReadTable(source_db, "run_diagnostics")
dbDisconnect(source_db, shutdown = TRUE)
keys <- c("session_id", "fold_seq", "window", "candidate_key")
raw <- raw[do.call(order, raw[c(keys,"metric_name")]), ]
evals <- unique(raw[setdiff(names(raw), c("metric_name", "metric_value"))])
stopifnot(nrow(evals) * 9L == nrow(raw), !anyDuplicated(evals[keys]))
json <- evals$completion_json
stopifnot(!anyNA(json))
parsed <- lapply(unique(json), ledgr:::ledgr_json_read_nested)
idx <- match(json, unique(json))
field <- function(name, default = NA_character_) {
  vapply(parsed, function(r) if (is.null(r[[name]])) default else r[[name]], default)[idx]
}
ev <- as.data.frame(ledgr:::ledgr_add_completion_columns(evals))
ev$completion_json <- NULL
# Keep the fixture's known empty IDs as VARCHAR[] on disk.
native <- function(x) {
  x$completion_evidence_available <- TRUE
  x$completion_status <- field("intended_terminal_status")
  for (n in c("intended_start_utc", "intended_end_utc", "achieved_start_utc", "achieved_end_utc",
              "last_fully_valued_ts_utc", "last_executed_ts_utc", "affected_exposure_ts_utc")) {
    x[[sub("intended", "requested", n)]] <- as.POSIXct(field(n), format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  }
  x$complete_performance <- field("complete_performance", NA)
  x$affected_exposure <- field("affected_exposure", NA_real_)
  x$affected_exposure_basis <- field("affected_exposure_basis")
  x$assumptions_available <- vapply(parsed, function(r) !is.null(r$assumptions), TRUE)[idx]
  x
}
ev <- native(ev)
stopifnot(all(lengths(ev$affected_instrument_ids) == 0L), any(ev$assumptions_available), any(!ev$assumptions_available))
print(table(ev$window, ev$assumptions_available))
ev$affected_instrument_ids <- NULL
met <- raw[c(keys, "metric_name", "metric_value")]
key <- function(x) do.call(paste, c(x[keys], sep = "\r"))
by_eval <- match(key(met), key(ev))
stopifnot(!anyNA(by_eval), !anyDuplicated(key(ev)))
rec <- reconcile(physical)
p <- physical
p$detail_json <- p$feature_identity_json <- NULL
p$explicit_empty <- p$stage != "reconciliation"
p$feature_identity_id <- NA_integer_
run <- function(kind, indexed = TRUE) {
  db <- tempfile(fileext = ".duckdb")
  con <- open(db)
  put <- function(tab, x, key, extra = "") {
    duckdb::duckdb_register(con, "src55", x)
    on.exit(duckdb::duckdb_unregister(con, "src55"))
    dbExecute(con, paste0("CREATE TABLE ", tab, " AS SELECT *", extra, " FROM src55"))
    if (indexed) dbExecute(con, paste0("ALTER TABLE ", tab, " ADD PRIMARY KEY (",
      paste(dbQuoteIdentifier(con, key), collapse = ","), ")"))
  }
  k <- c("run_id", "diagnostic_seq")
  tm <- system.time(dbWithTransaction(con, {
    switch(kind,
      current = put("scores", raw, c(keys, "metric_name")),
      normalized = {
        put("evaluations", ev, keys, ", []::VARCHAR[] AS affected_instrument_ids")
        put("metrics", met, c(keys, "metric_name"))
      },
      compact = {
        e <- ev
        e$evaluation_id <- seq_len(nrow(e))
        put("evaluations", e, keys, ", []::VARCHAR[] AS affected_instrument_ids")
        if (indexed) dbExecute(con, "CREATE UNIQUE INDEX eval_key ON evaluations(evaluation_id)")
        small <- data.frame(evaluation_id = e$evaluation_id[by_eval],
                            metric_name = met$metric_name, metric_value = met$metric_value)
        put("metrics", small, c("evaluation_id", "metric_name"))
      },
      inline = {
        x <- p
        take <- match(p$diagnostic_seq, rec$diagnostic_seq)
        for (nm in c(cash, "exposure_basis")) x[[nm]] <- rec[[nm]][take]
        put("details", x, k)
      },
      residual = put("details", physical, k),
      native = { put("details", p, k); put("cash", rec, k) })
  }))[["elapsed"]]
  dbDisconnect(con, shutdown = TRUE)
  con <- open(db)
  query <- switch(kind,
    current = "SELECT * FROM scores",
    normalized = 'SELECT * FROM evaluations JOIN metrics USING(session_id,fold_seq,"window",candidate_key)',
    compact = "SELECT * EXCLUDE(evaluation_id) FROM evaluations JOIN metrics USING(evaluation_id)",
    inline = "SELECT * FROM details",
    residual = "SELECT * FROM details",
    native = "SELECT * FROM details LEFT JOIN cash USING(run_id,diagnostic_seq)")
  if (kind %in% c("normalized", "current", "compact")) {
    query <- paste(query, 'ORDER BY session_id,fold_seq,"window",candidate_key,metric_name')
  }
  elapsed <- system.time({
    ans <- dbGetQuery(con, query)
    if (kind == "current") ans <- ledgr:::ledgr_add_completion_columns(ans)
  })[["elapsed"]]
  if (kind %in% c("normalized", "compact")) {
    stopifnot(identical(ans$metric_value, raw$metric_value), identical(ans$metric_name, raw$metric_name),
              all(lengths(ans$affected_instrument_ids) == 0L))
    for (nm in names(ev)) {
      stopifnot(identical(ans[[nm]], ev[[nm]][by_eval]))
    }
  }
  if (kind %in% c("native", "inline")) {
    j <- match(ans$diagnostic_seq, rec$diagnostic_seq)
    stopifnot(sum(!is.na(j)) == nrow(rec), nrow(ans) == nrow(physical))
    for (nm in c(cash, "exposure_basis")) stopifnot(identical(ans[[nm]], rec[[nm]][j]))
  }
  dbDisconnect(con, shutdown = TRUE)
  data.frame(kind, indexed, rows = nrow(ans), columns = ncol(ans), bytes = file.size(db), write_s = tm,
             query_s = elapsed, object_size = as.numeric(object.size(ans)))
}
arms <- c("current","normalized","compact","residual","native","inline")
out <- rbind(do.call(rbind, lapply(arms, run)), do.call(rbind, lapply(arms, run, indexed = FALSE)))
print(out)
write.csv(out, file.path(where, "layout.csv"), row.names = FALSE)
