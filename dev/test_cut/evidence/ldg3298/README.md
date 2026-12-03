# LDG-3298: prune the rest, run 2, and retire the old fold-core blocks

Cut 29, workstream 52. The disposition table applied to every block outside
LDG-3297's topic files, the retained fold-core blocks rewritten into their
topic files, run 2 on the final surviving selection, and then the deletion
that run 2 and the claim proof allow.

## Result

- Test files (`tests/testthat/*.R`, helpers included): 274 files and 96,764
  lines before (c15535e8), 107 files and 59,397 lines after.
- Blocks: 370 fast, 385 review, 66 heavy protocol (821); 811 claims in the
  one claims view. `tests/heavy-protocols.yml` states the new count.
- Verification on the final tree 063cc915 with `tools/run-test-profile.R`
  (Windows, R 4.6.1, Balanced, loaded host): fast 370 of 370 pass, 107.0 s
  debug off and 104.6 s debug on (306 s before); review 385 of 385 pass,
  1,291.8 s, debug off. The timing records of decision 10 are LDG-3299's.
- Product: ten private functions without a caller were deleted, 371 lines in
  six `R/` files (maintainer decisions of 2026-12-02, a recorded exception to
  the product freeze; d9f1faca and ac4921e5). Nothing else in `R/` changed.

## The block list

`blocks.csv` holds one row per old block that LDG-3298 handled (1,461 rows
from the eleven bundle ledgers, `dev/test_cut/ldg3298/ledger/<B>.csv`): its
disposition (`fate`), what was done (`action`), where it went (`new_file`,
`new_block_id`), the claims it ends or declares (`claim_ends`), its profile
and the reason (`note`). `fold_core` marks the retained and retiring
fold-core blocks; `old_block_removed` marks rows whose old block no longer
exists (1,049; 511 of them fold-core). Integrator settlements across bundles
are in `dev/test_cut/ldg3298/ledger/integrator.csv`. The fold-core blocks
LDG-3297 replaced are mapped in `dev/test_cut/ws52/mapping/`.

## How it was built

Eleven author bundles (`dev/test_cut/ldg3298/BRIEF.md`, `owners.csv`,
`work/<B>.csv`): Claude F1, F2, F5, N2, N4, N6; Codex F3, F4, N1, N3, N5. Each
worked in its own worktree. The integrator merged them on the side branch
`l98-int`, composed the claims (`merge_claims.R`), and settled the
hand-offs between bundles. Bundle reports are in `dev/test_cut/ldg3298/reports/`.

Cross-review, all in `dev/test_cut/ldg3298/reviews/`: Codex reviewed the
Claude bundles (R1 F1+F2, R2 F5+N2, R3 N4+N6), and clean-context Claude
agents reviewed the Codex bundles (R4 F3, R5 F4+N5, R6 N1+N3).

- Round 1: all six CHANGES_REQUIRED. Fix round 1 (`FIX_BRIEF_1.md`), bundle
  responses `<B>-response-1.md`.
- Fix round 2: the one targeted speed round (`FIX_BRIEF_2.md`), responses
  `<B>-response-2.md`.
- Re-review of both rounds: R4 and R5 PASS; R1, R2, R3 and R6
  CHANGES_REQUIRED.
- Third correction round, by the maintainer's decision: the integrator
  fixed it directly (`FIX_ROUND_3.md`, `round3-response.md`, 063cc915).
  The six reviewers then confirmed: all PASS at 063cc915.

Ratio: 18 verdicts, three correction passes.

## Maintainer decisions (2026-12-01 and 2026-12-02)

- Rewrite all 317 retained real fold-gap blocks compactly into their topic
  files.
- Delete the dead private functions now (nine, then
  `ledgr_history_substrate_census`).
- The article lint keeps its old population. The four vignettes with
  `eval: false` (custom-indicators, data-input-and-snapshots, indicators,
  metric-contexts) go to the product cleanup cut.
- Move the eight merge-target blocks N4 and F5 proposed to review.
- Narrowings: every narrowing in `narrowing.csv`, and N4's LCL-0112 and
  LCL-0538, is accepted as recorded, except LCL-0171. For LCL-0171, F5 added
  a terminal-append witness.
- One targeted speed round.
- Third round:
  - The integrator fixes directly.
  - LTB-0945 and LTB-0331 return to fast.
  - The TTR-only detectors (the LCL-1720 TTR rows, LCL-1937) move to review,
    so fast and CRAN stay package-free.
  - The preflight's loading of the `tools` namespace and the dead
    collapse-settings wrapper go to the product cleanup cut.

The routed TTR guard (old `test-feature-adapters.R:52`) needed no edit. That
file is gone, and its TTR blocks now skip without TTR. LDG-3299's isolated
CRAN run confirms this.

## Run 2

Run on a frozen worktree at 063cc915 against `ledgr-wt/run2-lib`, the
trimmed product installed from that tree's export, under run 1's conditions
(`trace.R`, `plan_runs.R`, `run_driver.sh`, one fresh R process per fault).
The records are in `run2/`.

**Clean gate.** Five clean runs (debug 0/1, bounds 1, 8, 65536) passed
(`check_clean.log`, `CLEAN_OK 5`). The only failures were the listed
default-bound exclusions, which `dev/test_cut/clean_exclusions.csv` now
carries: the rewritten forms of run 1's LTB-1305, LTB-0136 and LTB-0280
exclusions, with the same reasons.

**Faults.** All 127 fault jobs ran (`fault_outcomes.csv`). Product faults:
123 of 123 detected. Run 1 had 88 detected, 35 missed and 4 unreached.
Controls: the three unrelated controls are detected and the unreached
control stays unreached, as in run 1.

**Against run 1** (`run1_vs_run2.csv`, `dev/test_cut/ldg3298/compare_runs.R`):
85 kept, 38 gained, none lost.

**Value-only detections.** Fourteen product faults are `weak_only`, meaning
each is detected only by blocks without a matching error signal (run 1 had
six). Read one by one, each detection is the fault's own symptom:

- a frozen pin table that differs: commit_late, early_wrap,
  kahan_step_on_openings, ordered_total_by_sum,
  transition_groups_interleaved;
- published row ranges that differ at bound 1 or 8: expand_extra,
  expand_whole, hold_in_loop;
- more than one corporate-action append per block: nonfill_block_unsplit;
- durable rows left after a raising handler: leg_rollback_skipped;
- a leaked store connection: the four store faults. Run 1 required this
  symptom to be re-detected.

**LDG-3297's moved runs.** `moved_to_review_run2.csv` covers the 20 fault
cases whose same-topic fast detectors moved to review. All 20 are detected.
Sixteen keep a fast detector elsewhere in the suite. Four are detected only
by review blocks, so they are caught at review time rather than on every
push: capture_lost_at_growth, entitlement_bound_after_fills,
post_cash_not_installed and mark_metadata. This detection delay goes to the
maintainer at LDG-3299.

**Incident.** The integrator mistakenly stopped the first eight fault jobs.
They were re-run unchanged in fresh processes (`run2/rerun_killed_jobs.txt`), and the summary was then run on the complete set. The
bound-1 runs take about 72 minutes, almost all of it in the strategy-ports
block of `test-availability-context.R`. That is slow, not hung.

## Deletion

The old fold-core blocks and the blocks pruned outside the fold core were
removed on the side branch `l98-int`. Run 2 ran on that branch's final tree,
063cc915, whose selection by construction excludes every block scheduled for
retirement. The claim proof also passed there: the claims view reconciled in
both profiles, every narrowing was accepted, and all six confirmations were
PASS. Only then was `l98-int` merged into `cut29-tests` (0a711daa). The
merged tree differs from 063cc915 only in the test-lanes RFC's design files.
Run 2 and the claim proof are the stated reason for every row of
`blocks.csv` with `old_block_removed`.

**Order against decision 8 (WS52 close review, finding 1).** Old fold-core
blocks were deleted on `l98-int` before run 2 and the claim proof; for
example, 8175ce11 deleted `test-ws4a-carrier.R`. Both proofs exercised the
already-pruned tree at 063cc915. They preceded its integration into
`cut29-tests` at 0a711daa, not the deletions. This deviates from decision 8's
required order. **Maintainer disposition (2026-12-03, "A"): accepted.** Run 2
had to test the pruned selection, so the deletions had to exist first; the
merge into `cut29-tests` was the point of no return, and a failed run 2
would have meant dropping the side branch.

## Open for LDG-3299

- The fast-lane speed exception: local ~105 s, which suggests about 130 s
  hosted against the 112 s bound. The hosted records decide.
- The fold-layer line budget.
- M1 of the test-lanes RFC.
- The four review-only detections above.

Routed to the product cleanup cut:

- the preflight's `tools` load;
- the collapse wrapper;
- the four vignettes;
- the pin-versus-contract refusal class for an unresolved `ledgr_param()`
  risk value.

Open by design:

- LTB-0245 stays converted, because its merge target was retired with no
  receiver.
- The walk-forward refusal LTB-1874 masks generated run IDs.
- Some fixture file names and string data keep history words, because they
  are regeneration records.
