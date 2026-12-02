# Small boundary cases from cut18_witness.R. No ledgr is loaded here.
selected <- list(
  R3 = c("plain_in_order", "plain_integer_in_order", "plain_reordered", "plain_extra_attribute",
    "helper_in_order", "helper_reordered", "helper_empty_axis", "empty_axis_empty_targets",
    "plain_unnamed", "plain_nan", "helper_nan", "helper_extra_class", "helper_missing_instrument",
    "signal_intermediate", "extra_instrument", "duplicate_names", "character_targets", "list_targets"),
  R4 = c("valid", "null", "stale_rounded", "stale_position", "stale_price", "wrong_class",
    "length_mismatch", "requested_nan", "unavailable_row_valid", "unavailable_row_with_price", "unavailable_row_with_quantities",
    "atomic_numeric", "empty_list_classed", "column_classed_plain", "column_subset_dispatch"),
  R5 = c(paste0("value_", c("asset_logical_named", "asset_logical_na", "asset_double_named",
    "asset_double_na", "asset_double_nan", "asset_double_inf", "asset_character", "asset_broadcast_scalar",
    "asset_reordered_names", "asset_unnamed_full", "asset_partial_names", "asset_wrong_type", "asset_classed",
    "asset_extra_attribute", "asset_integer_for_double", "portfolio_integer", "portfolio_integer_na",
    "portfolio_double", "portfolio_double_nan", "portfolio_logical", "portfolio_named_scalar",
    "portfolio_length_two", "portfolio_double_for_integer", "portfolio_attribute")),
    "patch_full_with_reset", "patch_broadcast", "patch_reordered", "patch_subset", "patch_unknown_field",
    "patch_data_frame", "patch_not_a_list"))
write(do.call(rbind, lapply(names(selected), function(group) {
  do.call(rbind, lapply(selected[[group]], function(id) {
  r <- pin_cut18_case(paste0(group, "|", id))
  data.frame(group = group, case = id, value = if (is.null(r$error)) paste(deparse(r$value,
    control = c("keepNA", "keepInteger", "showAttributes", "digits17")), collapse = "\n") else NA_character_,
    class = if (is.null(r$error)) NA_character_ else r$error$class[[1L]],
    message = if (is.null(r$error)) NA_character_ else r$error$fields$message)
}))
})), "boundary-cases.csv")

# First four pulses carry sizing with/without a reason, intent, and raw notice.
d <- pin_gate_table("s2_sizing_notice", "run", "run_diagnostics",
  c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "reason_code", "reasons",
    "target", "quantity", "price", "target_before_risk", "target_after_risk", "position_before"))
write(d[d$ts_utc <= "2021-01-07T00:00:00Z", ], "sizing-diagnostics.csv")
write(pin_gate_table("s2_sizing_notice", "run", "fills",
  c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")), "sizing-fills.csv")
write(pin_gate_table("s2_sizing_notice", "run", "ledger_events",
  c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta")), "sizing-ledger.csv")
write(pin_gate_table("s2_sizing_notice", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")), "sizing-equity.csv")

# The pin's recorded refusals (dev/test_cut/pin_refusals/strategy-outputs.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("strategy-outputs"), "refusals.csv")
