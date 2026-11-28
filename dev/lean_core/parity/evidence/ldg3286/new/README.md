# LDG-3286: new supplement rows and the census dispositions

Part of LDG-3286 (Cut 28, workstream 48): the census units no LDG-3280 row
covers, and the new rows R198 to R228. Existing rows are reconciled in
`../reconcile/`, not here. Nothing in R/ or tests/ changes.

## Files

- `census_dispositions.csv`: one row per examined unit (file, test, kind,
  census status, decision, row_id, reason). It covers every census.csv unit
  that is "not rowed" or "covered by a helper row", plus the gap census below.
- `new_rows.csv`: R198 to R228 with every inventory column, plus
  `before_block`, `after_block`, `replacement_detector`,
  `registered_witness` and `demonstration`.
- `gap_census.R`, `gap_census.csv`: census3286.R's unit and helper logic
  rerun with four subjects its patterns miss (see "Gaps" below).
- `build_new.R`: writes both CSVs from the decisions it holds.
- `remaps/`: R205 (identity probe) and R214 (remap_demo.R), with
  `helper-candidate.R` copied beside them.

## Counts

| | Units |
| --- | ---: |
| examined | 294 |
| no test change | 253 |
| change, new row | 37 |
| change, existing row to reconcile | 4 |

The 253 no-change units: 101 census "not rowed", 104 "covered by a helper
row", 14 rowed units met again by the gap census, and 34 gap-census units
that reach a remapped helper. Each has its reason.

New rows: 31 (R198 to R228).

| Handling | Rows |
| --- | --- |
| a (seam design, LDG-3284) | R198, R199, R200 |
| b | R201-R212, R214, R215, R221-R225, and R205 |
| b,c | R213 |
| c | R216-R220, R226-R228 |

- **Demonstrated:**
  - R205: identity probe. 7 of 7 fixture substrates equal the pin's, and
    two witnesses are rejected.
  - R214: remap_demo.R, positive preparatory evidence only, no witness run;
    its final demonstration is a Cut 28 gate (WS48 close review C3).
- **Named Cut 28 gates:** the other 29 rows and R214. Each row says why: the code it
  needs exists only after LDG-3287 to LDG-3290 (the merged kernel, the
  rebuilt context builder, the successor schema, the new engine digest, the
  retired-key refusal, the seam helpers).

## What the reading found

1. **The runner needs a substrate (A H4, B H7).** 31 blocks call
   `ledgr_run_config()` or `ledgr_run_fold()` with no `history_substrate`.
   census3286.R matched only `ledgr_run_fold(`, so most were missed. B H7
   says these calls "need a remap with its own stated reason".
   - R202 is a new helper, `ledgr_test_config_substrate()`.
   - R203, R204 and R206 to R212 change the call sites.
   - LDG-3280 excluded five of these blocks as "ledgr_run_fold (kept)". A H4
     changes that function's contract, so those exclusions no longer hold.
2. **The substrate constructor takes hydrated bars only (B H7).** After the
   switch, `ledgr_history_substrate_bar_matrices()` is lean preparation's,
   and it refuses a bar data frame.
   - Nine test call sites build substrates from in-memory frames, and about
     60 blocks use them through six helpers.
   - The LDG-3280 suite run could not see this. The harness replaced
     bar_matrices only inside the lean environment (prepare.R:10-13).
   - R205 adds a test-side builder, `ledgr_test_hydrated_bars()`, and is
     demonstrated: every fixture's substrate equals the pin's apart from
     environment identity (the pin built twice differs the same way). The
     duplicate-bar refusal keeps its class. A transposed index is caught in
     5 of 7 fixtures; one-instrument fixtures cannot show a transposition. A
     lost duplicate flag is caught.
3. **The merged lot kernel moves three checks to debug.** With debug off:
   - the merged `ledgr_lot_input` checks only economic rules (fifo.R:74-102);
   - the general kernel does not refuse duplicate positions;
   - the kernel calls `ledgr_lot_applied()` only in debug (fifo.R:579).

   R216 (V-lot-input), R217 (D18) and R218 (the close/open split) run those
   expectations in debug only. The suite runs in both modes (LDG-3291), so
   the unchanged blocks would fail with debug off.
4. **Feature engine version.** Three blocks pin the exact digest (R219). The
   dependency-replacement block needs the promoted preparation helpers
   (R220, A H1).
5. **Deleted helpers in fixtures:**
   - `ledgr_lot_dust_tolerance`: R214;
   - `ledgr_history_substrate_bar_packet`: R213, where the cutoff cell is
     kept on the plane;
   - `ledgr_update_pulse_context_helpers` and
     `ledgr_filter_pulse_context_features`: R222 to R225.
6. **D17 (R215).** `ws4a_kernel_names` is shared with R131 and R135. D17
   takes R131's extended set and moves its injection to `ledgr_lot_general`.
   None of the added bodies has a `cash` symbol.
7. **The new infrastructure:**
   - helper-fold-probe.R (R198);
   - helper-debug-mode.R (R199);
   - testthat.R's default (R200);
   - helper-candidate.R (R201). Cut 28 adds it, but no row named it.
8. **New witnesses LDG-3288 and LDG-3289 add:**
   - the retired-key refusal (R226), which the refusal census names for 9
     retired sites;
   - the fee-split reader (R227);
   - Q3's setup refusal (R228).
9. **The diagnostic writers (B H5, LR-17).** No test expects "Diagnostic
   block columns differ from the writer schema." or "Implicit diagnostics
   require a durable codec writer." (grep by message, and by the writer
   calls in test-availability-diagnostic-production.R and
   test-diagnostic-decoder.R). `availability_v201_run_case`'s tracer still
   overrides `chunk_rows`. No row is needed.
10. **The rebuilt `ledgr_pulse_context()`.** 16 not-rowed blocks call it
    with its signature and assert the context contract. Six more hit only
    the class string. They need no change: they
    are the rebuild's witnesses (addendum 1 rule 4). If one fails on the
    switched package, that is a product defect, not a test change. This
    includes the bar-frame refusals in test-strategy-contracts.R, which live
    in `ledgr_refresh_pulse_context_lookup` (kept).

## Rechecked LDG-3280 exclusions

Changed by the final plan:
- test-schema.R "runs.status does not accept DONE": R221;
- LTB-0054, LTB-0036, the two position-facts restarts, the two
  experiment-run restarts and the runner resume: A H4 (finding 1);
- test-lot-accounting.R "fails closed on invalid fill input": still holds,
  for a new reason. The kernel is replaced, but its four refusals are
  production economic rules.

Still hold:
- the unmarked schema-108 block;
- LTB-0528;
- LTB-0259 (unless LDG-3289 adds or removes a binding);
- the rng tracer (the seat keeps its name);
- the diagnostic tracer;
- LTB-0549;
- LTB-0084, which also builds a context (rebuild witness).

## Against the reconciliation (`../reconcile/`)

These rows are marked "confirmed" or "corrected" there, but finding 1 or 2
also reaches them:
- **R022, R078, R079:** their blocks call the private runner without a
  substrate. They need R202 as well as their identity and checkpoint edits.
- **R182, R186:** their spec helpers also build a frame substrate. They need
  R205's call-site edit beside the A H6 field drops.
- **R164:** consistent with R218; nothing to add.

## Maintainer questions

1. **R202: the substrate for config-level runner tests.** These tests hold
   a config, not an experiment. The options:
   - (a) a helper prepares it through the one preparation function. That
     needs a config-to-preparation entry, or a minimal experiment built from
     the config. This supplement assumes (a): fixtures and oracles stay.
   - (b) the blocks build experiments and call `ledgr_run()`. That is a
     fixture change, so c rows.

   Linked: LTB-0564 counts snapshot validations "once". Does the
   preparation's verification count?
2. **R205: hydrated bars for in-memory fixtures.** The options:
   - a test-side builder (proposed and demonstrated);
   - sealed-snapshot fixtures, which change the fixtures;
   - a data-frame branch in the product, against B H7's "one hydration".

   The class string follows the renamed hydrated-bars class, which is not in
   the name map yet.
3. **R216-R218: debug-only checks in the kernel.** The refusal census has
   no disposition for the kernel's `ledgr_lot_applied()` call becoming
   debug-only. It records the function as production_unchanged. Approve
   that disposition, or keep the call in production.
4. **R222-R225: the rebuilt context builder.** Should Cut 28 expose its
   optional inputs (availability view, projection with pulse index and
   feature ids, active alias map, context ids) at top level? The
   alternative is that the blocks capture fold contexts from runs, which
   changes fixtures.
5. **R226: the class of the retired-key refusal.** An unused-argument error
   is not classed. Can `ledgr_experiment()`'s `...` swallow the key?
6. **R199: the debug-only assertion.** Which class (a) site is seed 8.6
   point 3's? LDG-3285 has not named it.
7. **R219:** LTB-0276 pins a different digest from the other two blocks.
   Record why before updating it.
