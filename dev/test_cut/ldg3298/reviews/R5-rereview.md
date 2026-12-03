# R5 re-review: LDG-3298 bundles F4 and N5 (Type 1)

Verdict: PASS

Worktree `C:/Users/maxth/ledgr-wt/l98-rev` at `b4d4a680`. F4 and N5 changed in round 1
(`42e81e95`, `1b9100b7`) and in the integrator's rename (`b4d4a680`). They have no round-2 commit:
FIX_BRIEF_2 holds both at their current speed. I ran all ten owned files against the installed
`cut29-lib`, debug off, one R process at a time: every block passed, with no failures, errors or
skips. The host was shared with other R jobs, so the timings below are relative only. I reran
the old-vs-new comparison of `expect_*` calls for every converted, rewritten and merged row. Each
call reported missing was read by hand, and each is explained in the table below.

## Earlier findings

| Finding | Status | Where / note |
| --- | --- | --- |
| F4-1 | fixed | The original economics:584 input and all its literals are a `local()` in LTB-0064 (`test-fold-availability.R:908-950`, run id `valuation-exhaustion`). The ledger row and fault credits are corrected. |
| F4-2 | fixed (decision 4) | LTB-1237 (0.07 s), LTB-1246 (0.56 s), LTB-0217 (0.20 s), LTB-0454 (0.09 s) and LTB-0228 (1.67 s, its original single-run input) are fast again. The durable arms are separate review blocks with their own claims: LTB-1262/LCL-1266, LTB-1264/LCL-1264, LTB-1265/LCL-1258. The remaining fast-to-review rows (refused-facts:55/118, pit:606/740, composition:281) run several durable runs or follow an explicit disposition "review". |
| F4-3 | fixed, with overshoot | The MODELED live and reopened print/summary literals are back in LTB-0034. See F4-N1. |
| F4-4 | fixed | Both dead helpers were removed. |
| F4-5 | fixed (F4 plus integrator rename) | Residue: see F4-N2 and F4-N4. |
| F4-6 | fixed | Both headers name real neighbours. Every pointer I checked exists: LTB-0815, LTB-0808, LTB-0571, LTB-1876, `test-strategy-sizing-evidence.R`, and the PIT sealed-field block. The `ca_day` input-shape comment is back. |
| F4-7 | fixed | LTB-1233 has one reason line per normalisation, and the perturbed-summary self-check is restored (`:1318-1320`). |
| F4-8 | fixed | LCL-0064 has one end (`absorbed>LCL-1218`), LCL-0019 is `kept` (LTB-0023 declares it), and scopes are single sentences with no ticket words. |
| F4-9 | accepted by decision | LTB-0068 is retired and LCL-0067 recorded `narrowed>LCL-0041`. All round-1 narrowings were accepted by the maintainer on 2026-12-02 (FIX_BRIEF_2 decision 1). |
| F4-10 | fixed | LTB-1202 and LTB-1204 are back to their original regexp/class and class-only oracles. No recorded fixture was edited. |
| N5-1 | fixed | LTB-0180 is fast again (0.45 s) and declares LCL-0180. The durable arm is its own block, LTB-0406/LCL-0396 in review, which detects a different claim. |
| N5-2 | fixed / stopped (reason holds) | Both disclosure blocks are anchored at `contract-availability-disclosure`, which is now in the header. LTB-1852 has no truthful anchor because contracts.md never mentions `ledgr_temp_store`; it waits on the integrator. |
| N5-3 | fixed | LTB-1876 now checks the raw `meta_json`, fold rows and score windows before reopening (`test-execution-walk-forward-folds.R:1016-1031`). |
| N5-4 | fixed | The ledger now states reasons for the LTB-1849 failed-candidate extension and the schema-2 isolation in LTB-1833. |
| N5-5 | fixed (N5 plus integrator rename) | The orphan comments, the dangling compiled-kernel comment and the misindentation are gone. The duplicate helpers moved to the shared helper unchanged, and no `ws42_*` names remain. |
| N5-6 | fixed, with one residue | The markers now state their actual work. Residue: see N5-N1. |
| N5-7 | accepted by decision | The FIX_BRIEF_2 speed table says "hold" for N5. The sweep.R:937 trim to one pattern plus the counter is the disposition's own step (decision 6), and the per-pattern cases live in LTB-1931. |
| N5-8 | fixed | LTB-0025 declares LCL-0021 and LTB-0180 declares LCL-0180, both as `declared`. The replacement claims LCL-1819 and LCL-1824 are removed. |

On check 2 (no regressions), the round-1 splits keep their oracles. The new LTB-1878 is a verbatim copy of test-rng:1's seed assertions, now fast and no longer duplicated in heavy LTB-1859. The comparison found no dropped case beyond those the disposition already sanctioned. Every absorbed end names an assertion present in its target.

On check 3 (round-2 speed changes), there were no round-2 moves in F4 or N5. The shared caches (`availability_retained_scenarios`, `sweep_retention_reference`) hold detached tables built from one identical input. They are read only by review and heavy blocks, so no fast block depends on another block's run.

## New findings

F4-N1 (minor) `tests/testthat/test-fold-corporate-actions.R:1752-1764` (LTB-0034).
Restoring LCL-0491's MODELED output also brought back the `exists("ledgr_corporate_action_summary", ...)` check and a source-file grep: `readLines(R/corporate-action-results.R)`, a retired-text check and a function-definition match. The accepted disposition for cross-asset-corrections:680 retired exactly these ("The source-file grep for retired text and the exists() check are retired"). FIX_BRIEF_1 decision 6 makes that step binding, and a grep of product source is a copied-text oracle.
Fix: delete those lines and keep the four headline literals and the MODELED live/reopen checks.

F4-N2 (minor) `tests/testthat/test-fold-corporate-actions.R:2019,2027,2049-2053` (LTB-0499, metric calendars).
The rename replaced `ws59-` with `fractional-`: `fractional-default-calendar`, `fractional-explicit-calendar`, `fractional-default-sweep` and `fractional-default-promotion`. "fractional" names the lot-dust topic, not this calendar block.
Fix: name the IDs after this block's input, e.g. `default-calendar`.

F4-N3 (minor) `dev/test_cut/ldg3298/ledger/F4.csv`.
FIX_BRIEF_2 decision 1 asks each accepted narrowing row to carry the note "accepted by the maintainer, 2026-12-02". F4 had no round-2 pass, so its four `narrowed` rows (LCL-0067, LCL-0217 ×2, LCL-0463, LCL-0226) lack it.
Fix: the integrator or F4 adds the note.

F4-N4 (minor) `tests/testthat/test-fold-availability.R:429-438`.
The option keys `ledgr.v201.interrupt_at`, `.fail_at`, `.increase_nonmember_at` and `.exit_eee_from` still carry the version word. They are identifiers shared with the helper, not frozen data, so the rename's frozen-data exemption does not cover them.
Fix: the integrator renames them with the helper, or records that they are kept.

N5-N1 (minor) `tests/testthat/test-execution-event-staging.R:50,83` (LTB-1807, LTB-1808).
The marker lines read "Review profile covers the optional parallel-backend setup refusal" and "Review profile covers dry-run worker package setup ...". They say what the block checks, not why it is in review. Both blocks start no workers, write no store, and run in under 0.1 s. The profile itself was inherited from the base and the disposition.
Fix: give the true reason, e.g. that the blocks exercise the optional mirai setup path, or ask the maintainer whether these cheap blocks should be fast.
