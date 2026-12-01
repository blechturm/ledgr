# F1 response to review round 1 (R1)

All F1 findings are fixed except the second half of R1-6, which goes to the
maintainer. R1-3 is addressed to F2.

## Findings

- **R1-1, F1 part (LCL-0209 to LCL-0979): fixed.**
  - LCL-0209 is restored unchanged and declared by LTB-0209, now fast again (decision 4). The block adds a replay counter: the timeline makes exactly one ledger replay (test-fold-sweeps-and-walk-forward.R, LTB-0209).
  - LCL-0216 is restored the same way and declared by LTB-0216 (fast). Its "once, never per time" count is restored (decision 5).
  - LCL-0979 is withdrawn.
  - The ledger rows for test-research-cycle-scale.R:24 and :225 are updated.
- **R1-2: fixed.** In test-fold-entry.R, LTB-0153 again asserts the old work and call totals:
  - 80 and 2 at 40 sessions, 160 and 2 at 80, and the ratio of 2.
  - Ten causality-check calls, with work at most five passes.
  - The run status DONE.
  - The ledger note records that LTB-0143 no longer counts calls.
- **R1-4: fixed.** dev/test_cut/ws52/mapping/sweeps-and-walk-forward.csv now names the surviving blocks, with assertions, inputs and oracles, and the retains cleared:
  - test-sweep.R:363 maps to LTB-0006 and test-walk-forward-folds.R:292 to LTB-0015 (both test-fold-entry.R).
  - test-research-cycle-scale.R:24 maps to LTB-0209 and :225 to LTB-0216.
- **R1-5, F1 part: fixed.** reports/F1.md compares the full owned fast total with the budget: 13.85 s (debug off) and 14.22 s (debug on) against 5 s. The overrun is routed to the maintainer as a measured exception, with its sources.
- **R1-6: fixed in part; the decision goes to the maintainer.** LTB-0945 runs one in-memory sweep and one durable promotion, which the pre-approved rule does not cover. It stays in review, and reports/F1.md now asks the maintainer to decide (decision 4 there). The cost of restoring it to fast is about 2 s.
- **R1-7: fixed.** The dead pointers now name surviving files:
  - test-runner-snapshots.R: test-result-read-surfaces.R.
  - test-fold-pulse-seeds.R: test-persistence-current-format.R for the store gate, and test-execution-event-staging.R for parallel ambient draws.
  - test-fold-sweeps-and-walk-forward.R: test-execution-event-staging.R, test-result-fills-and-sweep-restoration.R and test-execution-walk-forward-folds.R.
  - Every file pointer in the headers of F1's seven files was checked to exist.

## Integrator decisions applied to F1 without a finding

- **Decision 4.** Fast checks that had merged into review or heavy blocks now have fast blocks of their own:
  - #101, test-experiment.R:182: LTB-0914, under the new claim LCL-0914. LTB-0904 keeps only the once-per-run count.
  - #104, test-research-cycle-scale.R:124: LTB-0210 in test-fold-execution-timing.R, under the restored LCL-0210. Its random-fill and source checks left review LTB-0975, and LCL-0975's scope dropped those clauses.
  - #103 and #106: LTB-0209 and LTB-0216, as in R1-1.
- **Decision 5.**
  - LCL-0022, LCL-0054 and LCL-0182 are recorded as narrowed in the ledger, with the lost clause in `note`, and listed in the table below.
  - The fork's seven rewritten test-rng-isolation.R rows had an empty `assertion`. It is now filled in.
  - LCL-0547's end is corrected to absorbed into LCL-0913 (this block's split-store half). N3 ended the claim itself.
- **Decision 8.**
  - Each review and heavy marker in F1's files has its own one-line reason, replacing the shared pin-run comment and the two identical heavy-protocol comments.
  - The new heavy blocks LTB-0904, 0905, 0906, 0907 and 0910 got reasons.
  - Two header lines were re-wrapped.
  - test-runner-snapshots.R lost the dead status branches of its store helper.
  - test-fold-pulse-seeds.R no longer calls `ws42_iso()`.
- **Verification.**
  - Every changed file passes `test_file` with debug off and on.
  - The fault preview was rerun for the changed blocks and appended to preview/F1.csv: every clean run passes, and every fault is detected.
  - The ledger, the preview, reports/F1.md and `tools/generate-claims-index.R` (clean) are all updated.

## For the integrator

- `ws42_history_fixture()` in helper-history-fixtures.R carries a workstream word. test-fold-pulse-seeds.R and eleven other files call it; renaming it is the helper owner's change.
- `completed()` is defined separately, with the same body, in test-fold-entry.R, test-fold-pulse-seeds.R and test-fold-sweeps-and-walk-forward.R. One shared definition would belong in helper-shared-fixtures.R, which F1 did not edit.
- Three faults reach LTB-0209 only through the registered signal ".", which matches any error: fill_seq_contiguous, marks_from_close and reused_lookup.

## Narrowing table

| Claim | Clause lost | Block | Why |
| --- | --- | --- | --- |
| LCL-0022 -> LCL-0507 | Pulse plans declare only FILL because the planner takes its kinds from a guarded literal on every exit | LTB-0026 -> LTB-0517 | The disposition drops the planner-literal premise guard (source parsing, about 2.5 s) |
| LCL-0054 -> LCL-0507 | Pulse plans declare only FILL by construction (the same premise) | LTB-0026 -> LTB-0517 | As above |
| LCL-0182 -> LCL-0154 | The checked-in terminal release record crosses every promised case | LTB-0182 -> LTB-0154 | The disposition retires the expected.json assertions as a governance record |

The review's other F1 rows are no longer losses:

- LCL-0153 keeps its full oracle (R1-2).
- LCL-0209 and LCL-0216 are restored and declared (R1-1).
