# WS100 selection and first promotion audit

Windows x64, R 4.6.1, DuckDB 2.0.1. Disposable byte-compiled installation
over c5914141. [LDG-3399 and LDG-3400](../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
own these controls. WS101 retains PARAM-1 and cut-level qualification.

## Fallback and strict reads

- Ran [the original twelve-bar probe](../spikes/parameter_identity/probe_previous.R)
  on the WS99 installation. Reversing SMA 2, 3 left the session ID fixed
  and changed the previous fold's final equity from 1,001.25 to 1,002.25.
  After the change both orders select SMA 2. The fallback buys at 14.75,
  sells at 16 and buys at 17, giving 1,000, 1,000, 1,001.25, 1,001.25.
  The previous fold has no selection score. Its training evidence stays.
- In a disposable process mocked `ledgr_walk_forward_previous_index` to
  take the first strategy-only match again. In order 3, 2 this ran SMA 3
  and returned 1,002.25. Strict open caught the changed pair with
  `ledgr_walk_forward_evidence_invalid`. Returning no match instead gave
  `ledgr_walk_forward_no_selection`, a FAILED second fold and only one run.
- [Selection tests](../../tests/testthat/test-native-selection.R) use
  separate verified copies for corrupted links. They include a scoring
  failure after a committed run. The [lifecycle controls](../../tests/testthat/test-walk-forward-fold-lifecycle.R)
  also reopen a failed invocation with an intended failed run and only
  training scores. Failed folds refuse extraction in both cases.
- Group metric rows before verifying selected pairs. One linked read per
  recorded test, retaining only the requested configuration for extraction.
  No grid payload, per-candidate lookup query or extra pulse work.

## Promotion

- Replayed [baseline.R lines 36-51](../spikes/native_layout/baseline.R)
  on the same two installations. WS99 committed twice but warned, lost
  both audits and refused repeats. WS100 committed, retained and repeated
  both. Selected and executed seeds stayed 778526531 and 626765703.
  Missing test Sharpe for training and missing train Sharpe for previous
  remain missing doubles. The other side is about 9.165151. Both promoted
  full-calendar runs end at 1,003.25. Unseeded previous promotion also
  preserved the exact selection record and first audit on both readers.
- Reversed detached views retain the selected position independently of
  unknown original ordinals. Check each heterogeneous pair at selection
  and again before commit. Group both typed roles into one write and
  one owner read. Only parameter-free summary fields use the residual
  codec. The selected pointer and all members share the audit transaction.
  The [late failure control](../../tests/testthat/test-promotion-commit-and-audit.R)
  checks members and nodes inside it, then verifies rollback, the intact
  run and the refusal to backfill. The [catalogue delta](../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md)
  starts from the independent frozen columns and keys.
- [Native tests](../../tests/testthat/test-native-selection.R) compare
  full equity, fills and diagnostics to a direct run on an equal calendar.
  The original four-bar test and twelve-bar promotion share a seed only.

## Review controls

The [selection topic](../../tests/testthat/test-native-selection.R)
checks a failed fold with a recorded test on separate copies. Remove
the run link, replace the training key with a different admitted key,
or delete the linked run while preserving its link. Open, both by-ID
readers and extraction all refuse. In a separate R process, skipping
FAILED folds in the linked-run loop let open through on the deleted run
and failed the test. Bypassing admission under the promoting experiment
by calling `ledgr_validate_selection(candidate)` without `exp` reached
the unexpected-run trap. With the check in place, a named scalar
admitted as an unused setting at source but stripped by the target
refused before execution and left zero runs. No package edits for
these two negative controls.

For the previous selection in tested fold 2, the source of the decision
is fold 1. The existing `candidate_row` denotes tested fold 2 in the
candidate, key and context. Selection position is 1 in the one-member
view. No original training grid position can be inferred.

## Installed verification

Set `LEDGR_INTERNAL_DEBUG=1` before loading the installed package and
run `testthat::test_dir("tests/testthat", load_package = "installed",
package = "ledgr")`. The complete run returned 14,093 passes and two
failures. Both expected 39 tables while the frozen catalogue and DDL
have 40 with `run_promotion_members`. Replaced that count with an exact
comparison against all frozen table names before shadowing every table.
No changes to the package or fixture for those failures.

The [83 topic totals](selection_tests.csv) replace only the selection
topic with its strengthened 198 checks and the catalogue and reconstruction
topics with their 710 rerun checks. Combined result, 14,124 passes, no
failures, errors, warnings or skips. All 156 R source files matched the
installed source by parsed expression. Two files had help-only updates.
The [engine census](../feature_parity/census.R) passed with 340 reachable
helpers, 174 engine bindings and 166 exclusions. [Debug comparison](../../tools/debug-comparison.R)
matched all 57 outputs across 12 workloads with debug off and on.

## Exploratory observation

Original price fixture above with seed 42 for warmup then 43, 44 and 45,
debug off, fresh session and promotion IDs, other checks active. Elapsed
seconds for walk-forward were 1.72, 1.89, 1.84. Open 0.21, 0.19, 0.17.
Select fold two 0.25, 0.23, 0.22. Promote 0.61, 0.62, 0.68. Read audit
0.06, 0.08, 0.10. Repeat 0.17, 0.19, 0.21. No speed inference or gate.

During the suite, ran the [1,000-row setup](../spikes/native_layout/cost.R#L6-L15)
once with debug off. Stopped before closing the snapshot and ran these
additional commands in the same disposable process.

```r
system.time(p <- ledgr_candidate(sw, 500L))
system.time(bt <- ledgr_promote(ex, p, run_id = "large"))
system.time(ctx <- ledgr_promotion_context(bt))
system.time(again <- ledgr_promote(ex, p, run_id = "large"))
stopifnot(identical(ledgr_promotion_context(again), ctx),
          length(ctx$candidate_summary) == 1000L, ctx$selected_position == 500L,
          identical(ctx$selected_candidate$params, list(n = 500L)))
object.size(ctx)
close(again)
close(bt)
ledgr_snapshot_close(s)
```

Elapsed seconds. The five-bar sweep took 14.66,
selecting position 500 took 0.18, first promotion 1.26, audit read 0.30
and equal repeat 0.62. Verified all 1,000 summary members were present,
selected n = 500 and identical context on repeat. The materialized R
context measured 12,004,592 bytes with `object.size()`. This measures
the returned object only. A single observation
under load gives scale only. WS101 retains its own qualification.
