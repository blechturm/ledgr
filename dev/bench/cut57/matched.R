# Private scratch only. Run with the archived rule-5 writer installed.
# Compare complete observations, no provider rows or paths in the output.
args <- commandArgs(TRUE)
library(ledgr)
library(DBI)
stopifnot(ledgr:::ledgr_experiment_store_schema_version == 134L)
arm <- function(tag) file.path(args[1], tag, "w1")
get_witness <- function(tag) readRDS(file.path(arm(tag), "private", "witness-rows.rds"))
w <- get_witness("base")
stopifnot(identical(w, get_witness("candidate"), num.eq = FALSE), all(w$group_n == 1L))
family <- "equity_corporate_actions"
submitted <- paste("div", w$parent_instrument_id, format(w$ex_date, "%Y-%m-%d"), w$ordinal, sep = ":")
stopifnot(!anyDuplicated(submitted))
state <- function(tag) jsonlite::read_json(file.path(arm(tag), "build-state.json"), simplifyVector = TRUE)
b <- state("base")
cnd <- state("candidate")
stopifnot(identical(b$canonical_fingerprint, cnd$canonical_fingerprint),
          identical(b$canonical_build_id, cnd$canonical_build_id), b$snapshot_hash != cnd$snapshot_hash)
read_only <- function(st) dbConnect(duckdb::duckdb(shared_home = FALSE), st$snapshot_path, read_only = TRUE)
db <- read_only(b)
dbExecute(db, paste("ATTACH", dbQuoteString(db, cnd$snapshot_path), "AS other (READ_ONLY)"))
common <- function(table, fields) {
  sql <- sprintf("SELECT %s FROM snapshot_%s", fields, table)
  alt <- sub("FROM snapshot_", "FROM other.snapshot_", sql)
  count <- dbGetQuery(db, paste0("SELECT count(*) n FROM ((", sql, " EXCEPT ALL ", alt,
    ") UNION ALL (", alt, " EXCEPT ALL ", sql, "))"))$n
  if (count != 0) stop(table)
}
common("bars", "instrument_id, ts_utc, open, high, low, close, volume")
common("instruments", "instrument_id, symbol, currency, asset_class, multiplier, tick_size")
common("membership", "instrument_id, universe_id, effective_from, effective_to, knowledge_time, member")
common("membership_sets", "universe_id, effective_from, knowledge_time, complete")
common("lifetime", "instrument_id, effective_from, effective_to, knowledge_time, assertion, terminal_event")
common("sessions", "venue_id, session_date, status, effective_from, effective_to, knowledge_time, session_open, session_close")
old <- dbGetQuery(db, "SELECT * FROM snapshot_equity_corporate_actions")
new <- dbGetQuery(db, "SELECT * FROM other.snapshot_equity_corporate_actions")
dbDisconnect(db, shutdown = TRUE)
notes <- unique(old$provenance_json)
lineage <- lapply(notes, ledgr:::ledgr_json_read_nested)
old$source <- vapply(lineage, "[[", "", "source")[match(old$provenance_json, notes)]
old$knowledge <- vapply(lineage, "[[", "", "knowledge")[match(old$provenance_json, notes)]
old$knowledge_reason <- vapply(lineage, "[[", "", "knowledge_reason")[match(old$provenance_json, notes)]
stopifnot(nrow(old) == nrow(w), nrow(new) == nrow(w), length(unique(old$source)) == 1L)
# Derive both identifiers from the original provider key, before matching
# any cash, validation, provenance, refusal or clock fields.
old_ids <- ledgr:::ledgr_fact_ids(family, data.frame(source = rep(old$source[1], nrow(w))), submitted)
oracle <- readLines(file.path(args[2], "oracle.R"))
eval(parse(text = oracle[4:(grep("^sections <-", oracle) - 1L)]))
prefix <- txt("LEDGR-R6-SUPPLIED:")
new_ids <- unname(vapply(submitted, function(id) paste0("fact_", substr(H(c(prefix,
  typed("SSS", family, old$source[1], id))), 1L, 32L)), ""))
stopifnot(!anyDuplicated(new_ids), !anyDuplicated(old_ids),
          setequal(old_ids, old$fact_id), setequal(new_ids, new$fact_id))
oi <- match(old_ids, old$fact_id)
ni <- match(new_ids, new$fact_id)
fields <- setdiff(names(old), c("snapshot_id", "fact_id", "provenance_json", "civil_time_json"))
for (field in fields) {
  if (!identical(old[[field]][oi], new[[field]][ni], num.eq = FALSE)) stop(field)
}
stopifnot(identical(new$parent_instrument_id[ni], w$parent_instrument_id),
          identical(as.Date(new$entitlement_time[ni], tz = "UTC"), w$ex_date))
saveRDS(list(base = old_ids, candidate = new_ids), file.path(args[1], "action-map.rds"))
cat(length(submitted), "one-to-one supplied action keys and", length(fields), "exact common action fields. All other source populations match.\n")
