# Usage: Rscript --vanilla lifetime_density.R <existing-store> <new-output.csv>
# Schema: origin/integration/v0.3.0 (a44bc0134dcf), R/db-schema-current.R:310-432.
# Lifetime:374-386; membership:347-358; trading status:360-372; fields exclude snapshot_id.
# All store rows; only sealed rule-6 headers allowed. This does not verify hashes.
# column=NA means table row count; otherwise count/share mean SQL non-NULL.
# Empty-table shares are NA; joint missing counts appear only on lifetime's count row.
# Errors exit silently with status 1; success prints only the CSV path.
main <- function() {
  args <- commandArgs(TRUE)
  stopifnot(length(args) == 2L, file.exists(args[1]), !dir.exists(args[1]),
            !file.exists(args[2]), grepl("\\.csv$", args[2], ignore.case = TRUE))
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = args[1], read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbBegin(con)
  header <- DBI::dbGetQuery(con, paste("SELECT count(*) AS n, count(*) FILTER (WHERE",
    "status IS DISTINCT FROM 'SEALED' OR hash_rule_version IS DISTINCT FROM 6 OR",
    "snapshot_hash IS NULL OR snapshot_hash = '') AS bad FROM main.snapshots"))
  stopifnot(header$n > 0, header$bad == 0)
  civil <- as.vector(outer(c("effective_from", "effective_to", "knowledge_time"),
    c("civil_date", "calendar_id", "timezone", "venue_id"), paste, sep = "_"))
  provenance <- c("source", "knowledge", "knowledge_reason", "source_text", "source_metadata_id")
  fields <- list(snapshot_lifetime = c(civil, provenance),
    snapshot_membership = c("fact_id", "instrument_id", "universe_id", "set_id", "effective_from",
      "effective_to", "knowledge_time", "member", civil, provenance),
    snapshot_trading_status = c("fact_id", "instrument_id", "effective_from", "effective_to",
      "knowledge_time", "status", "precedence", "revision_id", "supersedes_fact_id", civil, provenance))
  tables <- paste0("snapshot_", c("fact_families", "source_metadata", "session_overrides",
    "membership_sets", "membership", "trading_status", "lifetime", "equity_corporate_actions",
    "sessions", "observation_quarantine", "observation_fields", "observation_levels"))
  quote <- function(x) paste0('"', x, '"')
  missing <- function(x) paste0("count(*) FILTER (WHERE ",
    paste(paste(quote(x), "IS NULL"), collapse = " AND "), ")::DOUBLE")
  out <- lapply(tables, function(table) {
    cols <- fields[[table]]
    lifetime <- identical(table, "snapshot_lifetime")
    expressions <- c("count(*)::DOUBLE", if (length(cols)) paste0("count(", quote(cols), ")::DOUBLE"),
      if (lifetime) c(missing(civil), missing(provenance)))
    values <- unlist(DBI::dbGetQuery(con, paste("SELECT", paste(expressions, collapse = ", "),
      "FROM", paste0("main.", quote(table)))), use.names = FALSE)
    n <- values[1]; stopifnot(is.finite(n), n < 2^53)
    counts <- values[seq_len(1L + length(cols))]
    joint <- if (lifetime) tail(values, 2L) else c(NA_real_, NA_real_)
    data.frame(table = table, column = c(NA_character_, cols), count = counts,
      share = if (n == 0) rep(NA_real_, length(counts)) else counts / n,
      all_civil_missing_count = c(joint[1], rep(NA_real_, length(cols))),
      all_provenance_missing_count = c(joint[2], rep(NA_real_, length(cols))))
  })
  DBI::dbCommit(con)
  utils::write.csv(do.call(rbind, out), args[2], row.names = FALSE, na = "")
  cat(args[2], "\n", sep = "")
}
invisible(tryCatch(suppressWarnings(suppressMessages(main())),
  error = function(e) quit(save = "no", status = 1L, runLast = FALSE)))
