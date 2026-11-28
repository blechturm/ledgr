# The physical diagnostic codec is a store-format rule only. It does not
# participate in economic run identity.
ledgr_diagnostic_codec_rule_version <- 1L

# Every registered attempt has a valid empty logical trace before execution.
# This makes CREATED and crash-orphan RUNNING rows readable without inventing
# a read-time missing-evidence exception.
ledgr_diagnostic_initialize_run <- function(con, run_id) {
  DBI::dbExecute(
    con,
    paste(
      "INSERT INTO run_diagnostic_coverage",
      "(run_id, logical_count, codec_rule_version) VALUES (?, 0, ?)",
      "ON CONFLICT(run_id) DO UPDATE SET logical_count = 0,",
      "codec_rule_version = excluded.codec_rule_version"
    ),
    params = list(run_id, ledgr_diagnostic_codec_rule_version)
  )
  row <- ledgr_diagnostic_summary_from_store(con, run_id)
  row$summary_hash <- ledgr_diagnostic_summary_hash(row)
  DBI::dbExecute(con, "DELETE FROM run_diagnostic_summary WHERE run_id = ?", params = list(run_id))
  ledgr_store_append(con, "run_diagnostic_summary", row)
  invisible(TRUE)
}






# One terminal reduction over the exact logical rows, in diagnostic sequence
# order. This intentionally mirrors the former read-time reduction rather
# than incrementally adding per-pulse floating-point subtotals.
ledgr_diagnostic_summary_from_store <- function(con, run_id) {
  ledgr_diagnostic_require_coverage(con, run_id)
  flags <- ledgr_diagnostic_db_get_query(
    con,
    paste0(
      "SELECT COUNT(*) FILTER (WHERE stage = 'decision') AS decisions, ",
      "COUNT(*) FILTER (WHERE quantity <> 0 AND (stage = 'decision' OR ",
      "(stage = 'valuation' AND outcome = 'marked')) AND mark_source = 'stale_close') AS stale, ",
      "COUNT(*) FILTER (WHERE quantity <> 0 AND (stage = 'decision' OR ",
      "(stage = 'valuation' AND outcome = 'marked')) AND mark_source = 'frozen_close') AS frozen, ",
      "COUNT(*) FILTER (WHERE stage = 'valuation' AND reason_code = 'terminal_disposition') AS assumed ",
      "FROM (", ledgr_diagnostic_logical_sql(), ") logical WHERE run_id = ?"
    ),
    params = list(run_id)
  )
  decisions <- as.integer(flags$decisions[[1L]])
  stale <- as.integer(flags$stale[[1L]])
  frozen <- as.integer(flags$frozen[[1L]])
  assumed <- as.integer(flags$assumed[[1L]])
  rows <- ledgr_diagnostic_db_get_query(
    con,
    "SELECT * FROM run_diagnostics WHERE run_id = ? AND stage = 'sizing' ORDER BY diagnostic_seq",
    params = list(run_id)
  )
  decision_times <- ledgr_diagnostic_db_get_query(
    con,
    paste0(
      "SELECT DISTINCT ts_utc FROM (", ledgr_diagnostic_logical_sql(),
      ") logical WHERE run_id = ? AND stage = 'decision' AND instrument_id <> '' ORDER BY ts_utc"
    ),
    params = list(run_id)
  )$ts_utc
  evidenced_decisions <- unavailable_decisions <- rounded_to_zero <- 0L
  no_instruction <- length(decision_times)
  raw_notice <- FALSE
  available <- FALSE
  pooled_numerator <- pooled_denominator <- NA_real_
  minimum_coverage <- last_coverage <- NA_real_
  requested_total <- post_guard_total <- rounded_total <- NA_real_
  if (nrow(rows) > 0L) {
    time <- as.numeric(as.POSIXct(rows$ts_utc, tz = "UTC"))
    decision_time <- as.numeric(as.POSIXct(decision_times, tz = "UTC"))
    unavailable <- rows$reason_code == "sizing_unavailable"
    raw_notice <- any(rows$reason_code == "sizing_intent_unavailable")
    instrument_row <- !is.na(rows$instrument_id) & nzchar(rows$instrument_id)
    priced <- instrument_row & !unavailable & is.finite(rows$price) & rows$price > 0 &
      is.finite(rows$target) & is.finite(rows$quantity)
    requested_value <- abs(rows$target_before_risk * rows$price)
    post_guard_value <- abs(rows$target * rows$price)
    rounded_value <- abs(rows$quantity * rows$price)
    requested_value[!priced] <- NA_real_
    post_guard_value[!priced] <- NA_real_
    rounded_value[!priced] <- NA_real_
    unique_time <- sort(unique(time[instrument_row]), method = "radix")
    coverage <- rep(NA_real_, length(unique_time))
    if (length(unique_time) > 0L) {
      group <- match(time[instrument_row], unique_time)
      denominator_by_time <- rowsum(
        ifelse(priced[instrument_row], post_guard_value[instrument_row], 0),
        group, reorder = FALSE, na.rm = TRUE
      )[, 1L]
      numerator_by_time <- rowsum(
        ifelse(priced[instrument_row], rounded_value[instrument_row], 0),
        group, reorder = FALSE, na.rm = TRUE
      )[, 1L]
      covered <- denominator_by_time > 0
      coverage[covered] <- numerator_by_time[covered] / denominator_by_time[covered]
    }
    evidenced_times <- unique(time[instrument_row & !unavailable])
    missing_times <- decision_time[!decision_time %in% unique(time[instrument_row])]
    unavailable_times <- unique(c(time[unavailable], if (raw_notice) missing_times else numeric()))
    denominator <- sum(post_guard_value, na.rm = TRUE)
    available <- any(instrument_row)
    evidenced_decisions <- length(evidenced_times)
    unavailable_decisions <- length(unavailable_times)
    no_instruction <- if (raw_notice) 0L else length(missing_times)
    rounded_to_zero <- sum(rows$reason_code %in% c(
      "sizing_rounded_to_zero_addition", "sizing_rounded_to_zero_liquidation"
    ))
    if (denominator > 0) {
      pooled_numerator <- sum(rounded_value, na.rm = TRUE)
      pooled_denominator <- denominator
    }
    finite_coverage <- coverage[is.finite(coverage)]
    minimum_coverage <- if (length(finite_coverage)) min(finite_coverage) else NA_real_
    last_coverage <- if (length(coverage)) utils::tail(coverage, 1L) else NA_real_
    if (any(priced)) {
      requested_total <- sum(requested_value, na.rm = TRUE)
      post_guard_total <- sum(post_guard_value, na.rm = TRUE)
      rounded_total <- sum(rounded_value, na.rm = TRUE)
    }
  }
  data.frame(
    run_id = run_id, decisions = as.integer(decisions), stale = as.integer(stale),
    frozen = as.integer(frozen), assumed = as.integer(assumed), sizing_available = available,
    evidenced_decisions = as.integer(evidenced_decisions),
    unavailable_decisions = as.integer(unavailable_decisions),
    no_instruction_decisions = as.integer(no_instruction),
    raw_intent_unavailable = raw_notice,
    rounded_to_zero_instructions = as.integer(rounded_to_zero),
    pooled_numerator = pooled_numerator, pooled_denominator = pooled_denominator,
    minimum_decision_coverage = minimum_coverage,
    last_decision_coverage = last_coverage,
    requested_value_diagnostic = requested_total,
    post_guard_value_diagnostic = post_guard_total,
    rounded_value_diagnostic = rounded_total,
    stringsAsFactors = FALSE
  )
}

ledgr_diagnostic_summary_hash <- function(row) {
  payload <- as.list(row[1L, setdiff(names(row), "summary_hash"), drop = FALSE])
  digest::digest(payload, algo = "sha256")
}

ledgr_diagnostic_summary_read <- function(con, run_ids) {
  run_ids <- unique(as.character(run_ids))
  if (length(run_ids) == 0L) return(data.frame())
  marks <- paste(rep("?", length(run_ids)), collapse = ", ")
  rows <- ledgr_diagnostic_db_get_query(
    con,
    paste0("SELECT * FROM run_diagnostic_summary WHERE run_id IN (", marks, ")"),
    params = as.list(run_ids)
  )
  if (nrow(rows) != length(run_ids) || !setequal(as.character(rows$run_id), run_ids)) {
    affected <- unique(c(
      setdiff(run_ids, as.character(rows$run_id)),
      as.character(rows$run_id[duplicated(rows$run_id)])
    ))
    if (length(affected) == 0L) affected <- run_ids
    rlang::abort(
      sprintf(
        "Run diagnostic summary evidence is missing or duplicated for run `%s`.",
        affected[[1L]]
      ),
      class = "ledgr_diagnostic_corrupt"
    )
  }
  expected <- vapply(seq_len(nrow(rows)), function(i) {
    ledgr_diagnostic_summary_hash(rows[i, , drop = FALSE])
  }, character(1L))
  if (!identical(as.character(rows$summary_hash), unname(expected))) {
    bad <- which(as.character(rows$summary_hash) != unname(expected))
    rlang::abort(
      sprintf(
        "Run diagnostic summary evidence is corrupt for run `%s`.",
        as.character(rows$run_id[[bad[[1L]]]])
      ),
      class = "ledgr_diagnostic_corrupt"
    )
  }
  rows
}
