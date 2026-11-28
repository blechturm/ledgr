# Cut 28 measuring step: the switch's deletion list, measured again

Input to the Cut 28 draft, not evidence: Cut 28 reruns the list on its final
code (deletion-readiness Q2). Run on 2026-11-28 against the pin library
7f65733f (R/ is unchanged on release/v0.2.3 since then) and the lean core on
release/v0.2.3 at 196b2ae0.

## Why again

Holistic review B, H2, found the switch probe's list
(`dev/spikes/switch_probe/c_reachability.csv`) wrong in two directions:
- it counted the lean core's debug comparators and the old P3 seat
  (`lean_stage_plan` and its helpers) as production, so it kept package
  functions that only those reach;
- it missed registered S3 methods as roots, so "unreached today" held 205
  functions that are reached.

`reachability_v2.R` fixes both:
- S3 roots come from `getNamespaceInfo(ns, "S3methods")`;
- the old seat and the harness installers are dropped;
- each lean function's debug-only branches (`if (.lean_debug ...)`, and
  fifo.R's local `debug`) are cut from its production body. A branch whose
  condition also runs in production (`.lean_debug || x`) stays;
- prepare.R is part of the lean core, replacing
  `ledgr_history_substrate_for_experiment`.

Corrected after the Cut 28 cut review, round 1 (R1):
- it reads whole functions, formals and defaults included. The first
  version read bodies only and missed calls in default arguments, so five
  live schema and session helpers looked unreached;
- each lean function is its own node, and production and debug reach
  propagate through lean helpers from the entry points: the envelope, which
  in production runs the compiled body of `lean_fold_envelope_plain`, the
  context method's fast path and lean preparation.

The graph does not model top-level initialisers in the lean files: a helper
called only while a file is sourced (`lean_name_set`, `lean_hooks_inert`)
shows as not reached in `out/lean_functions.csv`. The graph is static.
Dynamic calls it cannot see make "unreached" an upper bound. LDG-3285 owns
the controls and the final list.

## Result (`out/reachability_v2.csv`, `out/lean_functions.csv`)

| Status after the switch | Functions | Code lines |
| --- | ---: | ---: |
| kept | 1,935 | 51,543 |
| old fold only | 42 | 2,005 |
| reached only from lean debug sites | 5 | 87 |
| unreached today | 42 | 1,001 |

- **Old fold only (42).** These are R/fold-engine.R's stages and helpers,
  most of R/fold-phase-contract.R, the fold carrier's staging, diagnostic
  and equity helpers, the diagnostic codec's implicit-block builders, the
  old planner, and the compiled-FIFO wrappers. The wrappers stay inert until
  WS14 (Cut 27 decision 10), so they are not deleted.
- **Reached only from lean debug sites (5):**
  - `ledgr_availability_marked_gross`, `ledgr_plan_affordability`: replaced,
    deletion-readiness addendum 1 rules 5 and 6;
  - `ledgr_carrier_execution_view`: merged, addendum rule 7;
  - `ledgr_carrier_plan`: a debug property check on the lean plan, kept
    (pulse plumbing R1);
  - `ledgr_validate_post_risk_quantities`: debug only by deletion-readiness
    Q3.
- **Unreached today (42).** Test-only production functions, among them
  `ledgr_write_fill_events`, the feature-accessor states and
  `ledgr_pulse_context`'s neighbours. These go to the test cut and the
  product cleanup cut, not to Cut 28, except where Cut 28 deletes them for
  its own reasons (`ledgr_write_fill_events`, pulse plumbing Section 7).

## What changed against the list the census used (`compare_v1.R`, `out/compare_v1_all_changes.csv`, `out/compare_v1.csv`)

The complete comparison covers 2,024 functions, of which 177 changed class:
- 163 from "unreached today" to "kept": the S3 roots;
- 14 related to deletion, below.

No function moved from "kept" to "unreached".

The 14 deletion-related changes:
- 5 "kept" are now reached only from debug sites (above);
- 9 "kept" are now old fold only: `ledgr_diagnostic_implicit_block`,
  `ledgr_diagnostic_implicit_hold_block`, `ledgr_diagnostic_segment_at`,
  `ledgr_fold_diagnostic_rows`, `ledgr_fold_diagnostic_segment`,
  `ledgr_fold_staging_write`, `ledgr_plan_kind_text`,
  `ledgr_fold_plan_event_kinds` and `ledgr_fold_stop_result`.

The LDG-3280 inventory was built on the old list, so rows whose blocks call
these functions assumed them kept. For example, R043 keeps a direct test of
`ledgr_fold_stop_result()` and `ledgr_fold_diagnostic_rows()`. Cut 28
reconciles each such row before it deletes a function. 41 of the 47 rows in
the comparison have test callers. Five have test callers and are not named
in the inventory, all in test-ws4a-carrier.R census lists:
- `ledgr_plan_affordability`, `ledgr_fold_staging_write`,
  `ledgr_plan_kind_text`, `ledgr_fold_diagnostic_capacity` and
  `ledgr_carrier_result_state`;
- R131, R150 and R169 cover their files' scans by name.

`ledgr_fold_plan_event_kinds` stays: LR-29 has Cut 28 move it beside lean P3
and call it there in debug.

## Commands

```
Rscript dev/spikes/cut28_probe/reachability_v2.R --lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --tree=C:/Users/maxth/Documents/GitHub/ledgr --out=C:/Users/maxth/Documents/GitHub/ledgr/dev/spikes/cut28_probe/out
Rscript dev/spikes/cut28_probe/compare_v1.R --tree=C:/Users/maxth/Documents/GitHub/ledgr --out=C:/Users/maxth/Documents/GitHub/ledgr/dev/spikes/cut28_probe/out
```
