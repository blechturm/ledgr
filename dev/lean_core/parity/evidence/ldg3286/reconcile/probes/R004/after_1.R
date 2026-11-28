# LDG-3286 round 1 (review F10), rows R004-R006: the file helper of
# test-availability-diagnostic-production.R without ledgr_fold_diagnostic_rows()
# and ledgr_fold_diagnostic_block(), which the switch deletes. The typed block is
# written literally, with the columns and storage types the fold's terminal
# expansion hands to writer$append_block().
diagnostic_production_block <- function(n, first_seq = 1L, id_offset = 0L) {
  ts_num <- as.numeric(as.POSIXct("2020-01-02 21:00:00", tz = "UTC"))
  utc <- function(x) .POSIXct(x, tz = "UTC")
  na_num <- rep(NA_real_, n)
  list(
    run_id = rep("diagnostic-production", n),
    diagnostic_seq = as.integer(first_seq) + seq_len(n) - 1L,
    ts_utc = utc(rep(ts_num, n)),
    instrument_id = sprintf("I%02d", id_offset + seq_len(n)),
    stage = rep("decision", n),
    outcome = rep("observed", n),
    reason_code = rep("member_asserted", n),
    reasons = rep("member_asserted", n),
    target = as.numeric(seq_len(n)),
    quantity = na_num,
    price = na_num,
    mark_source = rep("", n),
    mark_age = seq_len(n) - 1L,
    decision_ts_utc = utc(rep(ts_num, n)),
    execution_ts_utc = utc(na_num),
    event_seq = rep(NA_integer_, n),
    target_before_risk = na_num,
    target_after_risk = na_num,
    position_before = na_num,
    position_after = na_num,
    feature_identity_json = rep(NA_character_, n),
    detail_json = rep("{}", n)
  )
}
