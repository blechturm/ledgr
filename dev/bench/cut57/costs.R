# Fresh installed process per arm and fixture. Descriptive only.
library(ledgr)
library(DBI)
args <- commandArgs(TRUE)
case <- match.arg(args[1], c("shared", "distinct", "long", "mixed"))
out <- args[2]
stopifnot(dir.create(out), !ledgr:::.ledgr_debug)
typed <- ledgr:::ledgr_experiment_store_schema_version == 135L
n <- as.integer(args[3])
i <- seq_len(n)
at <- as.POSIXct("2024-01-02 16:00:00", tz = "UTC")
ids <- sprintf("T%06d", i)
bars <- data.frame(instrument_id = ids, ts_utc = at, open = 10, high = 10, low = 10, close = 10, volume = 100)
mixed <- case == "mixed"
key <- if (case == "distinct") i else rep_len(if (case == "long") 1:2 else 1L, n)
owner <- sprintf("build-%043d", key)
policy <- strrep("p", 36)
note <- if (case == "long") paste0(strrep("t", 1024), i) else rep(NA_character_, n)
clock <- function(expr) {
  t <- Sys.time()
  force(expr)
  as.numeric(difftime(Sys.time(), t, units = "secs"))
}
construct <- clock({
  d <- data.frame(instrument_id = ids, source = strrep("s", 36), status = "active",
                  effective_from = at, knowledge_time = at - 86400 + i)
  if (mixed) {
    d$fact_id <- paste0("a", i)
    d$revision_id <- "r1"
    d$supersedes_fact_id <- NA_character_
    rev <- transform(d, fact_id = paste0("b", i), revision_id = "r2", status = "halted",
                     knowledge_time = at + i, supersedes_fact_id = d$fact_id)
    d <- rbind(d, rev)
  }
  if (typed) {
    d$source_text <- note
    d$source_metadata_id <- owner
    src <- data.frame(source_metadata_id = unique(owner), canonical_build_id = unique(owner),
                      adapter_policy_version = policy)
    f <- ledgr_facts_trading_status(d, source_metadata = src)
  } else {
    d$provenance <- rep_len(lapply(i, function(j) list(canonical_build_id = owner[j],
      adapter_policy_version = policy, note = note[j])), nrow(d))
    f <- ledgr_facts_trading_status(d)
  }
  if (mixed) {
    sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(at) + 0:2,
      status = c("open", "open", "closed"), session_open = c("09:30:00", "09:30:00", NA),
      session_close = c("16:00:00", "16:00:00", NA), knowledge_time = at - 86400), "TEST")
    sets <- data.frame(source = "feed", effective_from = at + c(0, 86400), knowledge_time = at)
    sets$members <- list(ids, character())
    members <- ledgr_facts_membership_snapshots(sets, "U")
    a <- ledgr_facts_equity_corporate_actions(data.frame(subtype = "ordinary_cash_dividend",
      parent_instrument_id = ids, entitlement_time = at, effective_time = at, knowledge_time = at,
      complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = .01,
      gross_cash_validated = TRUE, source = "feed"))
    facts <- ledgr_facts(f, sessions, members, a)
    bars <- rbind(bars, transform(bars, ts_utc = at + 86400, high = 9),
                  transform(bars, ts_utc = at + 172800))
    bars$extra <- seq_len(nrow(bars))
  } else facts <- ledgr_facts(f)
})
path <- file.path(out, "input.duckdb")
moved <- file.path(out, "moved.duckdb")
create <- clock({
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "width", facts = facts,
                              invalid_observations = if (mixed) "quarantine" else "error")
  dbExecute(ledgr:::get_connection(s), "CHECKPOINT")
  ledgr_snapshot_close(s)
})
stopifnot(file.rename(path, moved), !file.exists(path))
verify <- clock(s <- ledgr_snapshot_open(moved, "width", verify = TRUE))
read <- clock({
  if (mixed) {
    q <- ledgr_snapshot_quarantine(s)
    stopifnot(nrow(q) == 2L * n, sum(q$reason == "off_session_bar") == n)
  } else stopifnot(ledgr_snapshot_info(s)$status == "SEALED")
})
narrow <- clock({
  con <- ledgr:::get_connection(s)
  suffix <- "WHERE f.snapshot_id = 'width' ORDER BY f.instrument_id, f.knowledge_time LIMIT 100"
  if (typed) {
    x <- dbGetQuery(con, paste("SELECT instrument_id, canonical_build_id, adapter_policy_version, source_text",
      "FROM snapshot_trading_status f JOIN snapshot_source_metadata m",
      "ON f.snapshot_id=m.snapshot_id AND m.family='trading_status' AND m.scope_id='instrument'",
      "AND f.source_metadata_id=m.source_metadata_id", suffix))
  } else {
    x <- dbGetQuery(con, paste("SELECT instrument_id, provenance_json FROM snapshot_trading_status f", suffix))
    payload <- lapply(x$provenance_json, function(p) ledgr:::ledgr_json_read_nested(p)$payload)
    x$canonical_build_id <- vapply(payload, function(v) v$canonical_build_id, "")
    x$adapter_policy_version <- vapply(payload, function(v) v$adapter_policy_version, "")
    x$source_text <- vapply(payload, function(v) if (is.null(v$note)) NA_character_ else v$note, "")
  }
})
which_id <- match(x$instrument_id, ids)
stopifnot(nrow(x) == 100L, identical(which_id, rep(i, each = if (mixed) 2L else 1L)[1:100]),
          identical(x$canonical_build_id, owner[which_id]), all(x$adapter_policy_version == policy),
          identical(x$source_text, note[which_id]))
ledgr_snapshot_close(s)
peak_mib <- unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20
write.csv(data.frame(case, typed, n, construct, create, bytes = file.size(moved), verify, read,
                     narrow, peak_mib), file.path(out, "cost.csv"), row.names = FALSE)
