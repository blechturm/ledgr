# Inspection and reporting · Focused Stage 8 verification of revision 3

**PASS · Type 1 · 2026-12-22 · F1 only.** Revision 3 closes the
[original finding](rfc_inspection_reporting_api_v0_2_3_final_review.md#L11-L45)
and the [scoring failure](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#L10-L61)
in the proposed rules and proof. No material residual. F2–F5 remain closed.
Codex drafted this brief for the maintainer. On 2026-12-22 the maintainer
accepted the [framing](../rfc_cycle.md#briefs), this F1-only PASS and
[revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md). [Stage 9](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#stage-9-acceptance) closes the design review.

## What protects the reader

A colleague diagnosing a failed session can see a test attributed to the wrong
candidate even when every test metric is missing. [Section 3.5](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L157-L165)
now requires agreement on **both** parameter fingerprints whenever even one
test row exists. A selected `DONE` or `PARTIAL` fold also requires all three
links if its entire test evaluation is missing. A second test key or duplicate
metric within the test still refuses. [Proof 6](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L269)
and the [contract map](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L294)
carry those requirements through. A failed fold remains ineligible for extraction.

I checked the inputs independently. The [writer](../../../R/walk-forward.R#L552-L581)
retains the selected pair when deriving the test key. The [score rows](../../../R/walk-forward.R#L1020-L1041)
and [run config](../../../R/backtest-config.R#L289-L294) each supply that pair.
The [score primary key](../../../R/db-schema-current.R#L214-L229) cannot
establish agreement across roles. The two intact cases below show why key
equality cannot decide it either. This follows [seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md#L224-L234),
[D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#L44-L55) and
[native Section 13](rfc_native_representation_v0_2_3_synthesis.md#L368-L400).
The run owns execution inputs. Ordinary checks need no grid payload.

[Opening](../../../R/walk-forward-inspection.R#L51-L68),
[both by-ID readers](../../../R/walk-forward-inspection.R#L87-L95) and
[extraction](../../../R/walk-forward-inspection.R#L149-L171) all read the
[session](../../../R/walk-forward-inspection.R#L414-L434) before returning
results. Today's [run check](../../../R/walk-forward-inspection.R#L560-L575)
skips failed folds. The proposed extra read is bounded to one such run in
an intact session because the [loop stops](../../../R/walk-forward.R#L257-L265)
on failure. An [interrupt](../../../R/walk-forward.R#L221-L232) adds no fold.

## Independent controls on current ledgr

| Case | What the package recorded and reopened |
| --- | --- |
| Seed 1, ordinary | `DONE`, nine test rows, different train and test keys, both fingerprints matched the run. |
| Unseeded, scoring error | `FAILED` fold, nine failed test rows, same train and test key, both fingerprints matched the `DONE` run. |
| Unseeded, invocation error before execution | `FAILED`, selection and intended run ID, 18 training rows, no test rows. |
| Scoring error on fold 3 using `previous` | `FAILED`, nine failed test rows, both fingerprints matched the `DONE` run. |
| Scoring error on an incomplete run | Fold 2 was `PARTIAL`, nine `INCOMPLETE` test rows, both fingerprints matched the `INCOMPLETE` run. |
| No selection | Three `none` folds, no test run IDs. |

On separate verified copies of each of the first two cases I changed only
the selected key from the training key for `two` to that for `one`, or cleared
only `test_run_id`. Today's open and both by-ID readers succeeded on all four.
The key change put `one` in degradation while the run still held quantity 2.
Extraction returned quantity 2 on the finished wrong-key copy and refused
the failed fold throughout. Revision 3 rejects all four damaged reads.

The [invocation exit](../../../R/walk-forward.R#L735-L747) precedes test row
creation. Even a recorded [failed attempt](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L273-L282)
there need not satisfy the [terminal run reader](../../../R/walk-forward-inspection.R#L520-L525).
The [scoring exits](../../../R/walk-forward.R#L924-L972) instead retain
[test rows](../../../R/walk-forward.R#L750-L807). The rule accommodates both.
It preserves the [fold contract](../contracts.md#contract-execution-walk-forward-folds)
on current training evidence and missing selection score for `previous`.
The [native pair repair](rfc_native_representation_v0_2_3_synthesis.md#L148-L152)
remains a [delivery dependency](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L167).

## Reproduction and limits

`release/v0.3.0` at `90fd1b91` plus working files. Inspection synthesis SHA-256
`be8e2164b796870ae3bffb70149f683e37c65846981e884e337dac27f0172523`.
Native synthesis and register hashes match [revision 2's record](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#L104-L111).
Windows R 4.6.1, `Rscript --vanilla -`, UTC, `LEDGR_INTERNAL_DEBUG=1` before
loading ledgr 0.3.0 from the absolute `.tmp/indicator53-24299/ws95/ledgr.Rcheck`
library plus the Windows 4.6 user library. All 148 R files matched checked
sources by `readLines()`.

Use the [one-fold reproduction](rfc_inspection_reporting_api_v0_2_3_final_review.md#L154-L161)
and [metric trace](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md#L117-L129)
with `seed = NULL` for both failures. For invocation instead stop at entry to
`ledgr_walk_forward_run_or_open`. For the missing-ID copies use
`UPDATE walk_forward_folds SET test_run_id = NULL`. For the other controls
source [helper-data.R](../../../tests/testthat/helper-data.R) and use the
[previous and none](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L207-L246)
and [incomplete](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L616-L647)
fixtures. Stop only on metric call three and two respectively, removing the
trace before the cash control. Compare each selected training pair and every
test pair with the linked run config.

These are current writer and reader observations. I did not implement the
refusals or test the future format. This review verifies the pending F1
correction only. It changes no shipped behavior, decision or cut order.
