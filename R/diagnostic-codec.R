# The physical diagnostic codec is a store-format rule only. It does not
# participate in economic run identity. Rule 4: typed residual rows,
# certified clean-fill pairs, one header per nonempty instrument decision
# block with the digest of the ordered member list the strategy was handed,
# and exact position anchors; a clean hold is not stored
# (diagnostic-decoder.R generates it).
ledgr_diagnostic_codec_rule_version <- 4L

# The digest of one ordered member list: lower-case hex SHA-256 of the tag,
# a line feed and, per ID in the order given, the decimal byte length of its
# UTF-8 bytes, a colon and those bytes. No case folding or normalization.
ledgr_member_digest_tag <- "ledgr:membership-axis:1"
ledgr_member_digest <- function(ids) {
  ids <- enc2utf8(as.character(ids))
  frames <- if (length(ids) > 0L) paste0(nchar(ids, type = "bytes"), ":", ids)
  framed <- paste0(c(ledgr_member_digest_tag, "\n", frames), collapse = "")
  digest::digest(charToRaw(framed), algo = "sha256", serialize = FALSE)
}
ledgr_member_digest_empty <- "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2"

# The same digest in SQL over the rows of one group: `id` in ascending
# `ordinal`. An empty group gives the empty list's digest. Every function is
# named in DuckDB's own catalogue and no operator is used, so a caller's
# macro of the same name cannot stand in for one.
ledgr_member_digest_sql <- function(id, ordinal) {
  paste0("system.main.sha256(system.main.concat('", ledgr_member_digest_tag, "', system.main.chr(10), ",
         "COALESCE(system.main.string_agg(system.main.concat(CAST(system.main.strlen(", id, ") AS VARCHAR), ':', ", id,
         "), '' ORDER BY ", ordinal, " ASC), '')))")
}

# Every registered attempt has a valid empty logical trace before execution.
# This makes CREATED and crash-orphan RUNNING rows readable without inventing
# a read-time missing-evidence exception. Registration and attempt
# replacement know the trace is empty (a new run, or one whose derived tables
# were cleared in the same transaction), so they write the zero coverage and
# the empty summary directly, without validating or reading the trace.
ledgr_diagnostic_initialize_run <- function(con, run_id) {
  DBI::dbExecute(
    con,
    paste(
      ledgr_sql(con, "INSERT INTO {run}run_diagnostic_coverage"),
      "(run_id, logical_count, codec_rule_version) VALUES (?, 0, ?)",
      "ON CONFLICT(run_id) DO UPDATE SET logical_count = 0,",
      "codec_rule_version = excluded.codec_rule_version"
    ),
    params = list(run_id, ledgr_diagnostic_codec_rule_version)
  )
  ledgr_diagnostic_summary_write(con, ledgr_diagnostic_summary_collector()$row(run_id))
  invisible(TRUE)
}

ledgr_diagnostic_summary_write <- function(con, row) {
  run_id <- as.character(row$run_id[[1L]])
  row$summary_hash <- ledgr_diagnostic_summary_hash(row)
  DBI::dbExecute(con, ledgr_sql(con, "DELETE FROM {run}run_diagnostic_summary WHERE run_id = ?"), params = list(run_id))
  ledgr_store_append(con, "run_diagnostic_summary", row)
  invisible(TRUE)
}

# Collects the summary's inputs from the fold's own diagnostic records as its
# writer receives them, block by block in diagnostic sequence order: the four
# counts, the sizing rows and the times of the instrument decisions. row()
# reduces them once. Nothing is read back from the store.
#   add_explicit(block): one block of stored-form rows (the writer's schema).
#   add_implicit(ts_utc): the pulse times of one block of clean-fill pairs;
#     each is one instrument decision marked at the current close.
#   add_holds(ts_utc, holds): header pulses and their omitted clean holds;
#     each hold is one instrument decision marked at the current close.
ledgr_diagnostic_summary_collector <- function() {
  decisions <- stale <- frozen <- assumed <- 0L
  cash <- list()
  sizing <- list()
  times <- list()
  add_explicit <- function(block) {
    stage <- block$stage
    if (length(stage) == 0L) return(invisible(NULL))
    at <- which(stage == "reconciliation")
    if (length(at)) {
      cash[[length(cash) + 1L]] <<- lapply(.ledgr_reconciliation_fields, function(k) block[[k]][at])
    }
    decision <- stage %in% "decision"
    # The stored comparison `quantity <> 0`: a missing quantity is not
    # counted, a NaN one is.
    held <- is.nan(block$quantity) | (!is.na(block$quantity) & block$quantity != 0)
    marked <- held & (decision | (stage %in% "valuation" & block$outcome %in% "marked"))
    decisions <<- decisions + sum(decision)
    stale <<- stale + sum(marked & block$mark_source %in% "stale_close")
    frozen <<- frozen + sum(marked & block$mark_source %in% "frozen_close")
    assumed <<- assumed + sum(stage %in% "valuation" & block$reason_code %in% "terminal_disposition")
    instrument <- decision & !is.na(block$instrument_id) & block$instrument_id != ""
    if (any(instrument)) times[[length(times) + 1L]] <<- unique(as.numeric(block$ts_utc[instrument]))
    sz <- which(stage %in% "sizing")
    if (length(sz) > 0L) {
      sizing[[length(sizing) + 1L]] <<- list(
        time = as.numeric(block$ts_utc[sz]), reason_code = block$reason_code[sz],
        instrument_id = block$instrument_id[sz], price = block$price[sz], target = block$target[sz],
        quantity = block$quantity[sz], target_before_risk = block$target_before_risk[sz]
      )
    }
    invisible(NULL)
  }
  add_implicit <- function(ts_utc) {
    if (length(ts_utc) == 0L) return(invisible(NULL))
    decisions <<- decisions + length(ts_utc)
    times[[length(times) + 1L]] <<- unique(as.numeric(ts_utc))
    invisible(NULL)
  }
  add_holds <- function(ts_utc, holds) {
    held <- holds > 0L
    if (!any(held)) return(invisible(NULL))
    decisions <<- decisions + sum(holds[held])
    times[[length(times) + 1L]] <<- unique(as.numeric(ts_utc[held]))
    invisible(NULL)
  }
  row <- function(run_id) {
    column <- function(name) unlist(lapply(sizing, `[[`, name), use.names = FALSE)
    out <- ledgr_diagnostic_summary_reduce(
      run_id,
      counts = list(decisions = decisions, stale = stale, frozen = frozen, assumed = assumed),
      rows = if (length(sizing) == 0L) NULL else list(
        time = column("time"), reason_code = column("reason_code"), instrument_id = column("instrument_id"),
        price = column("price"), target = column("target"), quantity = column("quantity"),
        target_before_risk = column("target_before_risk")
      ),
      decision_time = sort(unique(as.numeric(unlist(times, use.names = FALSE))), method = "radix")
    )
    # Bind the original ordered columns before any readback. A physical
    # row can lose all its cash evidence and still cover one sequence.
    out$reconciliation_hash <- ledgr_reconciliation_hash(run_id,
      lapply(seq_along(.ledgr_reconciliation_fields), function(i) {
        unlist(lapply(cash, `[[`, i), use.names = FALSE)
      }))
    out
  }
  list(add_explicit = add_explicit, add_implicit = add_implicit, add_holds = add_holds, row = row)
}

# One terminal reduction over the exact logical rows: the counts, the sizing
# rows in diagnostic sequence order (`rows`, NULL when there are none) and the
# sorted distinct times of the instrument decisions, in seconds. This
# intentionally mirrors the former read-time reduction rather than
# incrementally adding per-pulse floating-point subtotals.
ledgr_diagnostic_summary_reduce <- function(run_id, counts, rows, decision_time) {
  decisions <- as.integer(counts$decisions)
  stale <- as.integer(counts$stale)
  frozen <- as.integer(counts$frozen)
  assumed <- as.integer(counts$assumed)
  evidenced_decisions <- unavailable_decisions <- rounded_to_zero <- 0L
  no_instruction <- length(decision_time)
  raw_notice <- FALSE
  available <- FALSE
  pooled_numerator <- pooled_denominator <- NA_real_
  minimum_coverage <- last_coverage <- NA_real_
  requested_total <- post_guard_total <- rounded_total <- NA_real_
  if (!is.null(rows) && length(rows$time) > 0L) {
    time <- rows$time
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
    paste0(ledgr_sql(con, "SELECT * FROM {run}run_diagnostic_summary WHERE run_id COLLATE C IN ("), marks, ")"),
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
