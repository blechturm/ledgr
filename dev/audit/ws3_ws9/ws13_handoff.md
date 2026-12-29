# Handoff to WS13 from the WS3/WS9 preparation

Role: handoff note, 2026-12-29. Items found during the performance and
correctness preparation that belong to release certification. Nothing here
is fixed on this branch: tests, fixtures and release evidence are not ours
to change.

## 1. Terminal release fixture calls two removed functions

`dev/bench/v0_2_2_long_window_regression/terminal_release.R` lines 140 and
141:

```r
valuation <- ledgr_valuation_summary(bt)
corporate <- ledgr_corporate_action_summary(bt)
```

Cut 58 removed both. Neither is defined in `R/` or exported. The contract
runs this fixture only through `run_release.R --release`
([terminal gates](../../../inst/design/contracts.md#contract-verification-terminal-and-snapshot-gates)),
and the definition of done asks for it on the committed candidate.

What was checked, by execution on the installed baseline
([script](tools/ws13_summary_fields.R)):

| Fixture reads | From the replacement | Result |
| --- | --- | --- |
| Twelve named fields of the valuation object (`valuation_state` through `total_return_if_frozen_worthless`) | `summary(bt, what = "valuation")`, class `ledgr_valuation_summary` | All twelve present |
| `$terminal_outcomes` with `instrument_id`, `source`, `terminal_event`, `choice`, `assumption_label`, `price`, `quantity`, `proceeds` | `summary(bt, what = "actions")`, class `ledgr_corporate_action_summary` | Present, all eight columns |
| The internal `ledgr_result_assumption_warning(valuation, corporate)` | same two objects | Still defined; accepts them |
| The internal `ledgr_diagnostic_decode()` and `ledgr_snapshot_connection()` | - | Still defined |

So the two-line substitution is structurally sound:

```r
valuation <- summary(bt, what = "valuation")
corporate <- summary(bt, what = "actions")
```

**Correction (2026-12-28, from the release lead).** The substitution is
right but not sufficient. Two more breaks stop the fixture, found in WS13
preparation (`dev/audit/ws13_prep/readiness.md` on `audit/ws11b-v0.3.0`):

| Line | Break |
| --- | --- |
| 111 | The strategy calls `getOption()`, which strategy admission has refused since WS85 |
| 190 | `equity` now carries a `run_id` column (LDG-3436), so the comparison's column set differs |

Any edit to the strategy changes `strategy_source_hash` and `config_hash` in
the fixture's identity pin, which needs an authorized transition. WS13 owns
the migration (proposed as Cut 71). This note's check covered the two
readers only and missed both.

**Not checked:** whether the fixture then reproduces its checked-in record.
It was not run end to end here. It loads the package from source and
verifies the compiled library's hash, which this shared machine cannot do
safely beside other agents. Keep the economic assertions, the immutable
comparison and the terminal requirements. If the values differ from the
record, that is a finding, not a reason to regenerate the reference.

## 2. Minimal dependencies

CI on `4168ab82` fails `tests/testthat/test-native-run-record.R` under
minimal dependencies. Confirmed by reading: line 56 builds a feature with
`ledgr_ind_ttr("ATR", ...)` and the file has no `skip_if_not_installed("TTR")`.
For the certification owner: keep the native record behaviour tested without
making an optional provider mandatory (a native indicator in the setup, or a
guarded second case).

## 3. Formatting lint

The same CI run reports 387 blocking formatting findings. WS11b owns the
comparative lint investigation. Nothing from WS3/WS9 adds product code; the
scripts on this branch live under `dev/` and are outside the product lint.
No formatting cleanup is proposed here.

## 4. Release-evidence inconsistencies found on the way

| Item | Where | Owner |
| --- | --- | --- |
| A timing record calls `14252ffb` "the v0.2.2 release base"; it is the Cut 6 head | [parity readiness, 3.1](parity_readiness.md#3-corrections-the-dispositions-call-for-proposed-text) has the proposed dated correction | WS3 (benchmark record) |
| Session-identity input list omits the schema version and the package version; reproduction-key version stated three ways; stale line links | [parity readiness, 3.2 and 3.3](parity_readiness.md#3-corrections-the-dispositions-call-for-proposed-text) | Contract and plan reconciliation (WS12, WS13) |
| NEWS still points to `ledgr_run_completion(bt)$insufficient_cash_count` while saying that function is removed | [baseline record, A5](baseline_and_pmwr.md#a5-intended-differences-since-v022) | WS12 |
| The benchmark manual still presents the in-repository peer driver as current | [obligation 11](obligations.md) | WS3, with the first cut that changes a clock or label |
| Revision 35 names PMwR 1.3-0 and unchanged clock and memory clauses; the bench repository uses 1.3-1 and a container | [PMwR amendment draft](pmwr_amendment_draft.md) | Maintainer, then WS3 |
| The Cut 56 sweep protocol's pinned result digest no longer matches the current product | [parity readiness, 1](parity_readiness.md#1-which-existing-workloads-still-run) | WS3 |

## 5. What WS13 will receive later

- The WS3 and WS9 records on the retained product, each with its two
  commits, library paths, input identity, dependency versions and host state.
- Their invalidation sets ([matrix, section 5](measurement_matrix.md#5-reuse-and-invalidation)):
  what must be rerun on the frozen build and what may be reused.
- The PMwR record's owner, invalidation set and rerun-or-reuse disposition.
- For each of the two correctness obligations: the installed baseline
  failure, the corrected integrated-build evidence and the independent
  acceptance. C3 acceptance closes neither.
