# Cut 43 (LDG-3340): the field map's claims about a clean hold, counted on a
# store of the base form (codec rule 1), where every hold is still a row.
# Sourced by run.R and used only with --base-form; its table is not part of
# the frozen records, because the new form has no hold rows to count.
#
# One row per run:
#   blocks, cells, holds   pulses with instrument decisions, their decision
#                          cells and the cells stored as clean holds
#   all_hold_blocks, no_hold_blocks
#   noncontiguous_blocks   blocks whose decision sequences are not one
#                          unbroken range: zero means a decision's ordinal is
#                          its sequence minus the block's base
#   ordinal_mismatches     compact rows whose stored decision order gives
#                          another ordinal than sequence minus base
#   unequal_fields         holds whose target, position before and position
#                          after are not one value, zero sign included
#   not_current_close      holds whose mark is not the current close at age 0
#   price_not_sealed_close holds whose price is not the sealed bar's finite close
#   negative_zero          holds whose position is negative zero

c43_fieldmap <- function(bt, store_rows) {
  axis <- length(bt$config$universe$instrument_ids)
  id <- bt$run_id
  blocks <- store_rows(bt$db_path, paste(
    "WITH dec AS (",
    "SELECT ts_utc, diagnostic_seq AS seq, FALSE AS compact, NULL::BIGINT AS ord, FALSE AS hold FROM run_diagnostics",
    "WHERE run_id = ? AND stage = 'decision' AND instrument_id <> ''",
    "UNION ALL SELECT ts_utc, decision_seq, TRUE, decision_order, execution_seq IS NULL",
    "FROM run_diagnostic_implicit WHERE run_id = ?),",
    "blk AS (SELECT ts_utc, MIN(seq) - 1 AS base, COUNT(*) AS cells, MAX(seq) AS hi,",
    "COUNT(*) FILTER (WHERE hold) AS holds FROM dec GROUP BY ts_utc)",
    "SELECT COUNT(*) AS blocks, COALESCE(SUM(cells), 0) AS cells, COALESCE(SUM(holds), 0) AS holds,",
    "COUNT(*) FILTER (WHERE holds = cells) AS all_hold_blocks, COUNT(*) FILTER (WHERE holds = 0) AS no_hold_blocks,",
    "COUNT(*) FILTER (WHERE hi - base <> cells) AS noncontiguous_blocks,",
    "(SELECT COUNT(*) FROM dec d JOIN blk b USING (ts_utc)",
    "WHERE d.compact AND ((d.ord - 1) // ?) + 1 <> d.seq - b.base) AS ordinal_mismatches FROM blk"),
    list(id, id, max(axis, 1L)))
  holds <- store_rows(bt$db_path, paste(
    "SELECT COUNT(*) FILTER (WHERE i.target IS DISTINCT FROM i.position_before",
    "OR i.position_after IS DISTINCT FROM i.position_before OR signbit(i.target) <> signbit(i.position_before)",
    "OR signbit(i.position_after) <> signbit(i.position_before)) AS unequal_fields,",
    "COUNT(*) FILTER (WHERE i.decision_mark_source <> 'current_close' OR i.decision_mark_age <> 0) AS not_current_close,",
    "COUNT(*) FILTER (WHERE b.close IS NULL OR NOT isfinite(b.close)",
    "OR b.close IS DISTINCT FROM i.decision_price) AS price_not_sealed_close,",
    "COUNT(*) FILTER (WHERE i.position_before = 0 AND signbit(i.position_before)) AS negative_zero",
    "FROM run_diagnostic_implicit i JOIN runs r ON r.run_id = i.run_id",
    "LEFT JOIN snapshot_bars b ON b.snapshot_id = r.snapshot_id AND b.instrument_id = i.instrument_id",
    "AND b.ts_utc = i.ts_utc WHERE i.run_id = ? AND i.execution_seq IS NULL"), list(id))
  out <- cbind(blocks, holds)
  out[] <- lapply(out, as.integer)
  out
}
