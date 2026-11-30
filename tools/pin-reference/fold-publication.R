# Pin reference values for test-fold-publication.R (fixtures/fold-publication/),
# sourced by tools/extract-pin-reference.R, which provides the verified
# readers, fmt() and write().

# 1. s3_many_gaps (dev/lean_core/parity/loop_workloads_slice3.R): 70
# instruments with many gaps; its stale-mark rows (stage valuation or risk)
# are the run-long mark record the fold grows several times.
marks <- pin_gate_table("s3_many_gaps", "run", "run_diagnostics",
                        c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome", "reason_code", "price",
                          "mark_source", "mark_age"))
write(marks[marks$stage %in% c("valuation", "risk"), , drop = FALSE], "many-gaps-mark-rows.csv")
write(pin_gate_table("s3_many_gaps", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "many-gaps-equity-curve.csv")

# 2. The retaining handler's room (loop_workloads_slice4.R): one-candidate
# sweeps on A alone with an opening row. s4_capacity_block posts twelve
# dividends on day 1; s4_capacity_fill posts three and buys on day 1, and its
# prefix observer records the strategy calls.
write(do.call(rbind, lapply(c("s4_capacity_block", "s4_capacity_fill"), function(w) {
  cbind(workload = w, pin_gate_table(w, "sweep", "sweep", c("candidate_id", "status", "error_class", "error_msg")))
})), "capacity-sweeps.csv")
write(pin_gate_table("s4_capacity_fill", "sweep", "prefix_reads", c("ts_utc", "events")), "capacity-fill-prefix-reads.csv")
# The pin's recorded refusals (dev/test_cut/pin_refusals/fold-publication.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("fold-publication"), "refusals.csv")
