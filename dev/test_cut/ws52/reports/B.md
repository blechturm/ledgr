Bundle B / WS52 / LDG-3297: preparation and context.

The new files pass, including both assigned missed faults. Retirement proof
remains incomplete: 99 input rows are mapped, two primitive-context rows
transfer in full, and 97 retain their original detectors. This bundle does
not authorize deleting those retained rows or narrowing their claims.

| File | Blocks / claims | Physical lines |
| --- | --- | ---: |
| `tests/testthat/test-fold-preparation.R` | LTB/LCL-0650 through 0653; 1 fast, 3 review | 67 |
| `tests/testthat/test-fold-context.R` | LTB/LCL-0660 through 0668; 5 fast, 4 review | 227 |
| `tests/testthat/helper-shared-fixtures.R` | Append-only Bundle B section: one fixture, two self-contained scenarios | 96 added; 428 total |
| `tools/pin-reference/preparation.R`, `context.R` | Verified pin readers only | 12 + 20 |
| `tests/claims.yml` | 13 new claims below Converted claims | 91 added |
| `dev/test_cut/ws52/mapping/preparation.csv`, `context.csv` | Every original row, including its faults, input, oracle and retention reason | 42 + 59 |
| `dev/test_cut/ws52/preview/preparation.csv`, `context.csv` | Clean cases and registered conditions, reach and attributable detector | 33 + 31 |

`tests/testthat/fixtures/preparation/` holds three CSVs and `PROVENANCE.md`;
`fixtures/context/` holds eight CSVs and `PROVENANCE.md`. The eleven frozen
CSVs total 35,052 bytes. Both provenance files name sources, digests,
selection, canonical form and accepted differences (none in selected
cells). The requested extractor commands and claims-index generator pass.
`tests/claims-index.md` is regenerated output; the integrator regenerates it
after merging. No old test, product file or ticket state changes; no commit.

Fresh-process installed-package measurements, serially, using the existing
control-plane scanner/source selection on these files only:

| File | Fast debug 0 | Fast debug 1 | Review debug 0 | Review debug 1 |
| --- | ---: | ---: | ---: | ---: |
| preparation | 0.10 s | 0.06 s | 3.27 s | 3.22 s |
| context | 0.29 s | 0.28 s | 8.65 s | 8.03 s |

All selected blocks pass without skips. Each file's measurement includes
its cold fixture/reference setup; it is not a hosted gate or whole-suite
measurement. Both files meet the 1 s fast aim. The initial reference
placement exceeded it (about 1.8-2.4 s per file). Those pin scenarios use
optional TTR; the claims runner refuses a claim guarded only by skipped
blocks when TTR is absent. Their reference, shared invariant and second
durable perturbation runs therefore stay together in review. Fast has no
TTR-dependent block. Review work is relocated, not eliminated; its measured
time includes those references. The several independent non-fill durable
runs also use the pre-approved review placement. Measurements
and their runner are under `C:/Users/maxth/ledgr-wt/ws52-out/b/timing-*`
and `measure.R`.

The run-1 harness ran both new files alone for all 39 registered fault
conditions (36 names, including two controls), using the registered debug
and bound. Five clean combinations pass all 13 blocks: d0/b1, d0/b8,
d0/b65536, d1/b1 and d1/b65536. Fault attribution credits a reached,
declared assertion or a specific registered signal. A generic error,
including the registry's broad `.` signal, receives no credit. Thus 22 of
37 product conditions, covering 20 of 34 product fault names, have credited
detections; 15 conditions still require their old detectors. Preparation's
preview credits 18/27 listed conditions; context's credits 16/25. These
topic populations overlap. Both controls receive no product credit.

The assigned missed `moves_lost_at_growth` fails LTB-0668's literal earlier
net-buffer assertion. `nonfill_position_history_ignored` fails LTB-0663's
pin diagnostic quantities at both b1 and b65536. Context growth also fails
LTB-0668 directly. The full-run growth corruption can abort before the
table comparison; that incidental error is not the credited witness.
Likewise `write_in_loop`, `fill_seq_contiguous` and
`zv_valued_prefix_reported` produce errors without a credited assertion or
specific registered signal here. Their old witnesses remain required.

Every raw output is under `C:/Users/maxth/ledgr-wt/ws52-out/b/`, named
`<fault>_d<debug>_b<bound>.csv`, with its `_meta.csv`. The preview CSVs name
the exact raw path, block and assertion/signal. Three newly declared
specific debug/capacity signals were rerun after declaration; final metadata
pruning removed only uncredited expectations. The final module witness
adds a non-fill reopening and close after the pin's eight dispositions to
cross the second move boundary; its two growth faults were rerun. No
credited assertion or selection changed after its final preview. Clean
cases were rerun after the assertion changes. The later profile placement
does not change the harness's whole-file selection; both complete profiles
were remeasured and pass in each debug mode. The full suite and package check were not run, as the brief forbids
them for this bundle.

The only full transfers are `test-flat-lazy-context.R:52` to LTB-0666
(held but unpriced means named NA holding value), and `:64` to LTB-0667
(literal holdings-only and changed-axis vectors). All other rows retain
their original input and oracle. The following lists every retain address;
addresses are relative to `tests/testthat/`, and the mapping supplies each
title, original claims, assertions/oracle and any undetected old faults.

The A/B/C grouping below records the first pass only. The block-specific
mapping reasons and the follow-up section supersede that grouping.

Reason A: the complete entry-point, precompute, carried/restarted or worker
scope is not proved by these committed runs.

| Retained file | Original lines |
| --- | --- |
| `test-availability-features.R` | 238, 477 |
| `test-feature-engine-census.R` | 31 |
| `test-history-continuity.R` | 133, 350 |
| `test-history-foundation.R` | 748 |
| `test-history-frame.R` | 287 |
| `test-history-integrated-proof.R` | 192, 336, 572 |
| `test-history-integration.R` | 30, 154, 287 |
| `test-history-substrate.R` | 629, 1206, 1458, 1630, 1817, 2341 |
| `test-precompute-features.R` | 344 |
| `test-context-frame-retirement.R` | 75 |
| `test-position-facts-context.R` | 186, 246, 294 |
| `test-strategy-authoring-ws16.R` | 255 |
| `test-strategy-context-entrances.R` | 109, 253, 286, 770, 829, 912 |
| `test-strategy-private-context.R` | 12 |

Reason B: the complete original value/refusal/ownership or structural rule
has no independent replacement in these selected pin/negative cases.

| Retained file | Original lines |
| --- | --- |
| `test-feature-engine-census.R` | 14 |
| `test-history-foundation.R` | 300, 530 |
| `test-history-frame.R` | 437 |
| `test-history-substrate.R` | 96, 1140, 1928, 2135, 2430 |
| `test-indicator-dispatch.R` | 307, 317 |
| `test-indicator-tools.R` | 35 |
| `test-strict-ttr-cleanup.R` | 12 |
| `test-context-frame-retirement.R` | 511 |
| `test-flat-lazy-context.R` | 96 |
| `test-hold-owner.R` | 10 |
| `test-position-facts-context.R` | 1, 71, 153, 230, 346, 405, 451 |
| `test-pulse-context-accessors.R` | 1, 80, 156, 244, 324, 380, 421, 457, 575, 625 |
| `test-pulse-feature-parity.R` | 63, 145 |
| `test-signal-strategy.R` | 25, 66 |
| `test-strategy-context-projection.R` | 56 |
| `test-strategy-context-surface.R` | 1, 174, 310 |
| `test-strategy-reference.R` | 39, 91 |
| `test-strategy-types.R` | 45 |

Reason C: a public helper, constructor, identity or inspection witness has
scope outside this fold pin selection; keep its distinguishing assertions.

| Retained file | Original lines |
| --- | --- |
| `test-feature-inspection.R` | 364 |
| `test-history-foundation.R` | 62, 394, 659 |
| `test-history-frame.R` | 2 |
| `test-indicator-dispatch.R` | 21 |
| `test-indicator-evidence.R` | 221 |
| `test-precompute-features.R` | 400 |
| `test-current-only-records.R` | 3 |
| `test-flat-lazy-context.R` | 1, 44 |
| `test-pulse-context-accessors.R` | 200 |
| `test-strategy-context-entrances.R` | 216, 354, 426, 537, 621, 695, 991, 1114 |
| `test-strategy-reference.R` | 1 |

Unresolved within this brief: retiring those 97 complete scopes and
extending the shared lot invariant to
supplied openings/non-fill changes. Its present lot rules assume fill-only
position changes. LTB-0663 therefore uses its applicable cash/fee rules and
independent complete pin ledger/diagnostic quantities, with explicit future
perturbation; it does not claim the full generic lot checker covers those
cases. The append-only helper permission does not authorize rewriting that
checker. No production defect was exposed. Bundle B is not a complete
retirement-ready replacement for its original topic population.

## Follow-up pass

Read the assertions at all 97 retained source addresses. Each mapping now
names the distinguishing assertion and either its non-fold owner or the
missing record/scenario needed to replace it. Retains stay in their original
files for LDG-3298; historical merge dispositions are not applied here.

| Topic | Converted | Merged | Not fold core | No pin record |
| --- | ---: | ---: | ---: | ---: |
| preparation | 0 | 0 | 8 | 33 |
| context | 0 | 0 | 31 | 25 |
| Total | 0 | 0 | 39 | 58 |

No additional complete block fits the permitted oracle: for example, the
target-unwrapping block also rejects direct `ledgr_weights`, whose literal
refusal is not in the pin, and lazy-column blocks also count forces that
the pin never recorded. Existing surviving blocks proposed by the old
disposition also lack assertions identified in the mapping. The two
first-pass transfers remain unchanged. No topic code, claims or fixtures
changed, so the claims-index generator was not needed.

Fresh-process installed-build fast measurements, serially with the same
profile-selection runner and cold setup:

| File | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| test-fold-preparation.R | 0.06 s | 0.07 s |
| test-fold-context.R | 0.30 s | 0.29 s |

All six fast blocks pass in each mode. Fresh clean previews at bound 65536
also pass all 13 blocks in each mode; both preview CSVs point their matching
clean rows to these new outputs. No rows were converted or merged in this
pass, so there are no associated faults to rerun. The earlier product-fault
preview evidence and detection credits remain unchanged, not remeasured.
All follow-up scripts, timing CSVs and raw clean outputs are under
`C:/Users/maxth/ledgr-wt/ws52-out/b/followup/`.

No classification remains undecided. The 58 missing-record scopes remain
explicit replacement work, and no retained assertion is authorized for
deletion. No commit was made.
