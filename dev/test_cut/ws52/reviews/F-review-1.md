VERDICT: CHANGES_REQUIRED

Reviewed at `C:/Users/maxth/ledgr-wt/cut29-review`, commit `28bb8300`. Paths below are relative to that worktree.

## Real defects

F1. `dev/test_cut/ws52/mapping/risk.csv`, the row for `test-risk-fold.R:824` ("max-weight preserves negative target direction"), replaced by LTB-0850. The old claim is not carried.
- What is wrong: the old block caps a negative target that is over the cap (-50 becomes -10). No selected R1 case has a binding cap on a negative target. `max_weight_negative_reducing_short` gives -100 against a cap of about 1346, so the cap never applies to it. The pin records no such case at all; `cut18_witness.R:235-254` has none.
- Consequence: a fault in `R/risk-model.R:446` such as `out[nonzero] <- pmin(out[nonzero], cap)` is not caught. That fault drops `sign`/`abs`, so negative exposure is never capped. Every LTB-0850 value stays the same (-100 passes through; the positive caps are unchanged). The old block fails (-50 stays -50). The costed run is long-only, so LTB-0852 and LTB-0572 miss it too. LCL-0850's scope says "negative direction", which claims more than the block checks.
- Smallest fix: make the row `retain` with a reason: no recorded binding-negative cap. Narrow LCL-0850's scope to "negative targets within the cap pass unchanged".

F2. `dev/test_cut/ws52/mapping/strategy-outputs.csv`, the row for `test-strategy-contracts.R:139`, replaced by LTB-0860/0861. Two parts of the old claim are not carried.
- (a) The old block asserts the combined `missing instruments: B; extra instruments: C`. The pin records only `helper_missing_instrument` (missing only) and `extra_instrument` (extra only). A fault that reports only one list when both apply (an `if/else` in place of the two `if`s at `R/strategy-contracts.R:98-99`) is not caught.
- (b) The old block refuses `Inf`. The pin records only `NaN` (`plain_nan`, `helper_nan`). A fast-path fault at `R/strategy-contracts.R:34`, `all(is.finite(targets))` becoming `!anyNA(targets)`, admits `Inf` and still refuses `NaN`. LTB-0861 does not catch it. The old block does, because its `c(A=0, B=Inf)` is plain, named and in axis order.
- No recorded literal exists for either case, so the author did not miss one.
- Smallest fix: make the row `retain` with these two reasons, or keep it mapped with a note that names both gaps and leave the old block in place.

F3. `tests/testthat/test-fold-strategy-outputs.R:140-142` (LTB-0866) and `test-fold-risk.R:65-67` (LTB-0852): fold-level references sit in `review` for reasons outside the brief.
- The brief allows `review` for workers, real data or several durable runs. LTB-0866 needs one durable run; only its invariant twin LTB-0867 adds a second run (the lookahead). LTB-0852 reads `costed_run`, which the fast LTB-0572 already builds; its comment admits the only cost is when the file runs alone.
- Consequence: `sizing_intent_dropped` is a missed fault owned by F, and LTB-0866 is its only detector, so the fast profile does not detect it. The same holds for the fold-level sizing-row and notice reference. The report says strategy outputs "remain under 1 s fast" and does not say that the fold reference was moved out to get there. That is a silent trade of a rule for time, which the brief's "measure and report" rule forbids.
- Smallest fix: move LTB-0866 (and LTB-0852) to `fast` and keep LTB-0867 in `review`. Alternatively, record the trade in `reports/F.md` as an open budget decision for the maintainer.

F4. `tools/pin-reference/strategy-outputs.R` (R5 selection) and the retain rows for `test-strategy-state-ws17.R:22` [LTB-0532] and `:192` [LTB-0533]: a retain reason is untrue, and the new layer could carry the fault cheaply.
- What is wrong: both retains say "no pin record" for the broadcast, reordered and invalid-value behaviour. The pin does record it: `R5|value_asset_broadcast_scalar`, `patch_broadcast`, `patch_reordered`, `patch_subset`, `patch_unknown_field` and the 24 `value_*` cases (`cut18_witness.R:139-201`; all IDENTICAL in `ldg3292/o4_final/cut18_witness_d0.csv`). The selection takes 3 of the 50 R5 cases.
- Consequence: the preview reaches `state_broadcast_accepted` but does not detect it. That fault adds `|| length(value) == 1L` to the fast path at `R/strategy-state.R:247`. A broadcast scalar would then come back unnamed and length 1 instead of as the recorded named full-axis vector, so `value_asset_broadcast_scalar` would catch it. Today only the retained old blocks catch it.
- Smallest fix: add those R5 cases to the selection and to `strategy_boundary_inputs()`. Rewrite the two retain reasons to name only what is still missing (the live callback sequence, axis lifecycle and view identity).

## Minor

F5 (minor). `test-fold-risk.R:84-101` (LTB-0853, LCL-0853): a handler-retention (event-staging) block sits in the risk file.
- The file header names only the target-risk anchor.
- The expected values (`entry` 1, `bseq` 7, `hmax` 3, the `pre`, `bts` fields) are worked out by hand from the code comment at `R/fold-facts.R:20-30` and read the private environment's field names. They come from neither the pin nor a contracts.md literal.
- The missed-fault guidance named recorded workloads (`s4_life_capacity_p1`, `s4_wrap_plan_p1`).
- `kind = "negative"`, but nothing is refused.
- Fix: move the block to the event-staging/publication topic, or name `contract-execution-event-staging` in the header. Prefer the recorded workload's prefix and room as the oracle.

F6 (minor). `tests/claims.yml` LCL-0851, and `test-fold-risk.R:53-63`: the anchor is wrong for part of the block. The block also asserts the new-short refusal (`short_refused_after_risk`, `ledgr_short_exposure_unsupported`). That rule lives at `contracts.md#contract-availability-targets` ("New or enlarged short exposure fails before any fill"), not in target-risk. Fix: cite both anchors in the header, or split the short case out.

F7 (minor). `test-fold-risk.R:76-82` (LTB-0854, LCL-0854) repeats LTB-0573 and LTB-0574 exactly: the same run, checkers and cutoff, with `5000` written out in place of the reference's opening cash. LCL-0852's `oracle_class` says "shared invariant checker", but LTB-0852 runs none. Fix: drop LTB-0854 and LCL-0854, and correct LCL-0852's `oracle_class`.

F8 (minor). Declared faults and the preview disagree in two blocks.
- LTB-0866 declares `sizing_rows_after_decisions`. In the preview, LTB-0866 fails with `ledgr_diagnostic_corrupt`, which gets no credit (`ws52-out/f/followup/sizing_rows_after_decisions_d0_b65536.csv`).
- LTB-0850 declares `risk_steps_reversed`. Under that fault, the value case `order_long_only_first_bad_price` refuses outside any `tryCatch`, so the block errors instead of failing an assertion; the preview credits LTB-0851 only.
- Fix: drop the two declarations, or wrap the value cases (as `strategy_boundary_check()` does) so that a refusal fails `expect_identical`.

F9 (minor). `mapping/accounting.csv`, the row for `test-fifo-torture.R:2`, says "not fold core". The block checks the stored-fills replay through the shared lot kernel. That is the accounting-replay topic (`test-fold-accounting-replay.R`), which is fold core. Fix: keep the retain and point the reason at that topic.

## Checked and sound

- Fast-profile time measured here (standalone `test_file`, installed cut29-lib, debug off / on). All 22 blocks pass in both modes.
  - test-fold-risk.R: 0.12 / 0.13 s (LTB-0850, 0851, 0853). Review blocks: 2.56 / 2.49 s.
  - test-fold-strategy-outputs.R: 0.23 / 0.27 s (LTB-0860 to 0865). Review blocks: 2.50 / 1.93 s.
  - test-fold-accounting.R: 3.59 / 3.55 s for all 9 blocks; F's LTB-0870 and 0871 take 0.08 / 0.09 s.
- Reference layer: 9 F blocks read. All of their expected values come from the frozen pin records through the selections in `tools/pin-reference/{risk,strategy-outputs,accounting,fold-accounting}.R`, which use only the verified readers. The test inputs match `cut18_witness.R` R1/R3/R4/R5, `fifo_streams.R` and `loop_workloads_slice2.R` `s2_sizing_notice`. The selections are small.
- PROVENANCE files: all three new ones plus the fold-accounting extension name their sources and projections. The accepted differences they cite match the evidence: RISK_MERGE_CALL rows in `o4_final/accepted_cut18.csv`; `s2_sizing_notice` runs/run_telemetry only in `o1_final/accepted.csv`; the O3 stream and simple-case files are identical in both modes.
- Negative layer: every refusal in LTB-0851, 0861, 0863, 0865, 0870 asserts its class and a literal message from the pin record or `contracts.md:852`. None is class-only, and none copies product source.
- Replaced rows: all 13 read, old block and new block. 11 are carried: risk-fold 688, 731, 775, 787, 836, 848, 888; cost-model 203; fill-model 50, 380; lot-accounting 3. Two are not (F1, F2).
- Retain rows: all 72 reasons read. 15 checked against the old block or the pin: risk-config 145; risk-fold 443, 645, 907, 1028, 1043; cost-model 229; lot-accounting 24; fill-model 420, 446, 456; fifo-opening 245; fifo-torture 2; strategy-state-ws17 22, 192, 344; derived-state 61. They are specific and true, except F4 and F9.
- Claims: the 15 LCL-0850 to 0871 entries were checked against their blocks. Promised profiles match the block profiles. Anchors are right except F6.
- Fault preview: every fault an old block detected and the new files miss (`write_in_loop`, `afford_generators_last`, `leg_rollback_skipped`, `state_broadcast_accepted`, `state_view_fast`, `captured_row_duplicated`, `skip_calls_strategy`, and the unreached schedule/mark faults) has a retained detector row. All 16 owned missed faults are detected; `sizing_intent_dropped` is detected only in review (F3).
- Form: the titles are sentences. There are no ticket, cut or bundle IDs in the test files, no verbatim old blocks and no dead helpers. Line counts are 101, 160 and 177.
