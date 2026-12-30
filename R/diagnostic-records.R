# Codec 4. Reconciliation belongs to its physical sequence. The summary
# binds the projection independently of the logical coverage check.
.ledgr_reconciliation_fields <- c(
  "diagnostic_seq", "ts_utc", "cash_before", "virtual_final_cash", "recorded_final_cash",
  "intended_gross_exposure", "post_risk_gross_exposure", "actual_gross_exposure", "exposure_basis"
)

ledgr_reconciliation_hash <- function(run_id, columns) {
  # Bind timestamp at DuckDB TIMESTAMP precision. Normalize attributes and
  # empty vectors on both sides of the producer/store boundary.
  fields <- if (length(columns[[1L]])) {
    list(as.integer(columns[[1L]]), round(as.numeric(columns[[2L]]) * 1e6),
         lapply(columns[3:8], as.double), as.character(columns[[9L]]))
  }
  digest::digest(list(enc2utf8(as.character(run_id)), fields), algo = "sha256", serializeVersion = 2L)
}

ledgr_reconciliation_read <- function(con, ids, summaries) {
  # Reject a wrong discriminator as well as a missing or surplus value.
  # Keep the three P3 comparison values on a failed affordability stop.
  marks <- paste(rep("?", length(ids)), collapse = ", ")
  bad <- ledgr_diagnostic_db_get_query(con, paste0(
    ledgr_sql(con, "SELECT run_id FROM {run}run_diagnostics WHERE run_id COLLATE C IN ("), marks, ") AND (",
    "(stage = 'reconciliation') IS DISTINCT FROM (outcome = 'reconciled') OR ",
    "(stage = 'reconciliation') IS DISTINCT FROM (reason_code = 'affordability_reconciled') OR ",
    "(stage = 'reconciliation' AND (instrument_id COLLATE C <> '' OR reasons <> reason_code OR ",
    "exposure_basis IS DISTINCT FROM 'decision_mark_gross' OR NOT COALESCE(",
    "isfinite(intended_gross_exposure) AND isfinite(post_risk_gross_exposure) AND ",
    "isfinite(actual_gross_exposure), FALSE))) OR ",
    "(stage <> 'reconciliation' AND (exposure_basis IS NOT NULL OR intended_gross_exposure IS NOT NULL OR ",
    "post_risk_gross_exposure IS NOT NULL OR actual_gross_exposure IS NOT NULL)) OR ",
    "CASE WHEN stage = 'reconciliation' OR (stage = 'affordability' AND outcome = 'stopped') THEN ",
    "NOT COALESCE(isfinite(cash_before) AND isfinite(virtual_final_cash) AND isfinite(recorded_final_cash), FALSE) ",
    "ELSE cash_before IS NOT NULL OR virtual_final_cash IS NOT NULL OR recorded_final_cash IS NOT NULL END OR ",
    "(outcome = 'error') IS DISTINCT FROM (condition_class IS NOT NULL) OR ",
    "(outcome = 'error') IS DISTINCT FROM (message IS NOT NULL) OR ",
    "len(condition_class) = 0 OR len(condition_class) <> list_count(condition_class) OR ",
    "(stage = 'risk' AND outcome = 'stopped') IS DISTINCT FROM (risk_step IS NOT NULL) OR ",
    "(risk_step IS NOT NULL AND risk_step <> 'availability_risk_mark_gate') OR ",
    "(stage = 'valuation' AND outcome = 'stopped') IS DISTINCT FROM (mark_permissible IS NOT NULL) OR ",
    "(mark_permissible IS NULL AND (source_ts_utc IS NOT NULL OR contribution IS NOT NULL)) OR ",
    "(mark_permissible IS NOT NULL AND (quantity IS NULL OR contribution IS DISTINCT FROM ",
    "CASE WHEN quantity = 0 THEN 0 WHEN isfinite(price) THEN abs(quantity * price) END)) OR ",
    "(feature_set_hash IS NULL AND feature_fingerprints IS NOT NULL) OR feature_set_hash = '' OR ",
    "len(feature_fingerprints) <> list_count(feature_fingerprints) OR ",
    "(feature_set_hash IS NOT NULL AND (stage <> 'decision' OR instrument_id COLLATE C = ''))) LIMIT 1"
  ), params = as.list(ids))
  if (nrow(bad)) ledgr_diagnostic_abort_corrupt("residual evidence", bad$run_id[[1L]])
  rows <- ledgr_diagnostic_db_get_query(con, paste0(
    "SELECT run_id, ", paste(.ledgr_reconciliation_fields, collapse = ", "),
    ledgr_sql(con, " FROM {run}run_diagnostics WHERE stage = 'reconciliation' AND run_id COLLATE C IN ("),
    marks, ") ORDER BY run_id COLLATE C ASC, diagnostic_seq ASC"
  ), params = as.list(ids))
  pos <- split(seq_len(nrow(rows)), factor(rows$run_id, levels = ids))
  hashes <- summaries$reconciliation_hash[match(ids, summaries$run_id)]
  for (i in seq_along(ids)) {
    block <- rows[pos[[i]], .ledgr_reconciliation_fields, drop = FALSE]
    if (anyDuplicated(block$ts_utc) ||
        !identical(ledgr_reconciliation_hash(ids[[i]], unname(as.list(block))), hashes[[i]])) {
      ledgr_diagnostic_abort_corrupt("reconciliation evidence", ids[[i]])
    }
  }
  rows
}

# Transpose only exceptional detail at the result boundary. Split an
# unclassed list in base, preserving scalar types and character vectors.
ledgr_diagnostic_transpose <- function(fields) {
  n <- length(fields[[1L]])
  flat <- do.call(c, unname(lapply(fields, as.list)))
  names(flat) <- rep(names(fields), each = n)
  unname(split(flat, rep.int(seq_len(n), length(fields))))
}

ledgr_diagnostic_records <- function(rows) {
  n <- nrow(rows)
  feature <- vector("list", n)
  # Normal rows explicitly carried an empty record, including compact pairs
  # and implicit holds. Only reconciliation has no residual.
  detail <- rep(list(list()), n)
  detail[rows$stage == "reconciliation"] <- list(NULL)
  at <- which(rows$stage == "affordability" & rows$outcome == "stopped")
  if (length(at)) detail[at] <- ledgr_diagnostic_transpose(list(
    cash_before = rows$cash_before[at], recorded_final_cash = rows$recorded_final_cash[at],
    virtual_final_cash = rows$virtual_final_cash[at]))
  at <- which(rows$stage == "valuation" & rows$outcome == "stopped")
  if (length(at)) detail[at] <- ledgr_diagnostic_transpose(list(
    instrument_id = rows$instrument_id[at], quantity = rows$quantity[at], reference_price = rows$price[at],
    source_ts_utc = rows$source_ts_utc[at], mark_age = rows$mark_age[at],
    mark_permissible = rows$mark_permissible[at], contribution = rows$contribution[at]))
  at <- which(rows$stage == "risk" & rows$outcome == "stopped")
  if (length(at)) detail[at] <- list(list(risk_step = rows$risk_step[[at[[1L]]]]))
  at <- which(rows$outcome == "error")
  if (length(at)) detail[at] <- ledgr_diagnostic_transpose(list(
    condition_class = rows$condition_class[at], message = rows$message[at]))
  at <- which(!is.na(rows[["feature_set_hash"]]))
  if (length(at)) {
    # A configured set is never evidence of use. Keep the absent and
    # explicitly empty fingerprint sets distinct.
    unique_sets <- unique(rows[at, c("feature_set_hash", "feature_fingerprints")])
    if (anyDuplicated(unique_sets$feature_set_hash)) {
      ledgr_diagnostic_abort_corrupt("feature evidence", rows$run_id[[at[[1L]]]])
    }
    records <- lapply(seq_len(nrow(unique_sets)), function(i) {
      value <- list(feature_set_hash = unique_sets$feature_set_hash[[i]])
      value$feature_fingerprints <- unique_sets$feature_fingerprints[[i]]
      value
    })
    feature[at] <- records[match(rows$feature_set_hash[at], unique_sets$feature_set_hash)]
  }
  out <- rows[seq_len(20L)]
  out$feature_identity <- feature
  out$detail <- detail
  out
}
