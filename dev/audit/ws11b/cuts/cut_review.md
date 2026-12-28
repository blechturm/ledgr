# WS11b cut review

Independent Type 1 review of the cut proposals. The product baseline is
`4168ab82`. The installed probes ran with debug enabled. No finding requires
reopening the accepted design.

| Cut | Verdict | Reason |
| --- | --- | --- |
| 66 / WS128 | CHANGES_REQUIRED | Keep P3 and P2 together. Correct the history reader boundary, make the print witnesses discriminating and bind M1 coordination. |
| 67 / WS129 | PASS_AFTER_PATCHES | Keep the Cut 62 prerequisite. Make the selective read and inherited cross-build proof explicit. |
| 68 / WS130 | CHANGES_REQUIRED | Keep both Cut 61 prerequisites. Extend the witness plan to assert the returned slots and preserve publication and ownership. |

## Coverage against the acceptance

Line numbers in the first column are in `maintainer_acceptance.md`. Cut line
numbers refer to the drafts under review. Findings below give the exact
acceptance text where coverage is missing, weakened or ambiguous.

| Acceptance | Cut sentences and witness coverage |
| --- | --- |
| P1 16–18, resolution, selectivity and three refusals | `cut67.md:24–27` resolves before reading, keeps the audit selective and names `ledgr_run_not_found`. Lines 42–45 name all three cases and the deleted-lookup control. See finding 3 for the selective-read control. |
| P1 19–22, valid-owner refusals, three `NULL` docs, committed run, compact encoding, retry and identity | `cut67.md:28–38` and 41–48 carry all items. Lines 41–43 cover direct, promoted, failed insert, malformed and incompatible evidence. Lines 47–49 and 55 bind equality and identity. Findings 3 and 5 tighten the evidence. |
| P1 24–26 and §5 225–227 | `cut67.md:11–13` prepares now, waits for integrated Cut 62 and keeps its compact record. Lines 40–49 bind the witnesses, control and cross-build retry. Lines 60–61 carry Cut 63 and 64. See finding 5 for later integration. |
| P2 32–42, preview and preservation | `cut66.md:66–78` uses projected printed rows, existing projection order, visible missingness, clipping, one-row and below-preview controls, width and row budgets, candidate order, IDs, rank and values. It prohibits a second full scan. Finding 2 makes the render inputs and checks explicit. |
| P2 44–46 and §5 215–221 | `cut66.md:79–87` carries the large-sweep measurement, 80/120-column sweep and review, constants, several varying, missing, ties, truncated preview, alternate orders, numeric, character, Date, structured values and the declaration-order fault. Lines 11–15 and 66–70 carry immediate preparation and coordination. See finding 2 for Cut 62's ownership. |
| P3 52–63, check, fallback, provenance and preservations | `cut66.md:26–42` covers bounded fallback, exact names and types, long `value` and `source`, classed refusals, the originating-read label, value edits, intact frames, valid long reordering, supported appended columns and strict metadata helpers. Lines 50–58 name the accepted witnesses and faults. See finding 1 for the overbroad reader promise and the missing source-sensitive assertion. |
| P3 65–69 and §5 215–217 | `cut66.md:11–15,43–47` carries immediate preparation, no M1 production overlap, representative wide/long measurement and the measured trade-off with a safe alternative. It excludes general integration, reconstruction, dependencies and S3 redesign. |
| P5 89–116, list invariants, prefix and preservation | `cut68.md:28–52` carries plain length, names, exact fold owner, live handles, reopened strings, explicit `NULL`s, status and exposure, compact unwind, shared private constructor, no open to build it and classed validation of the recorded prefix including empty. Lines 11–16, 79–89 cover the M1 ownership boundary and lifecycle cases. Preserve semantics explicitly and check the returned object (finding 4). |
| P5 118–127, docs and callers | `cut68.md:53–65` carries all seven documentation items in order. Lines 66–68 link the caller map and name tests, examples, vignettes and maintained scripts. Clarify the production cleanup boundary and shared callers (findings 4 and 6). |
| P5 129–133 and §5 231–237 | `cut68.md:72–91` names all-complete, leading unavailable, two skips, no tests, carry, DONE/PARTIAL, terminal and scoring failure, interruption, rollback, live/reopen/copy, indexing, cleanup, gap and compact fault. Lines 11–16 and 69–70 carry preparation now, both Cut 61 prerequisites, M1 coordination and the export/class/format/execution/identity limits. Finding 4 specifies which assertions detect the defects. |
| §5 241–245, integrated revalidation and closure | `cut66.md:102–103`, `cut67.md:60–61` and `cut68.md:104–105` cite the inventory and carry parts of the sequence. Cut 65 and the shared closure evidence are not bound across all three drafts (finding 5). |

## Findings and exact replacement text

### 1. Cut 66 P3 needs a source-sensitive witness and an accurate reader boundary

Acceptance at 52 and 62: “Implement the bounded print fallback, exact column-name and type checks, long-layout value and source validation, and classed helper refusals.” “Strict metadata-helper validation.” The promise to preserve “every non-print reader” at `cut66.md:38–39` conflicts with correcting the matrix adapter and other helpers that share the check. “Console output only” at line 95 omits the new refusals. `R/history-frame.R:1402` checks class and metadata presence, while `:1418`, `:1547`, `:1660` and `:1767` put structural validation on the actual helper paths.

`presentation.R` reproduced `select` and `mutate` errors in both layouts, stale rich prints, a raw `simpleError` for long `rename(value)`, success after a long partial-match rename and numeric coercion to `NA` after replacing values with text. Its `classify()` model accepts long mixed source because it never checks `source`. The extra probe observed `ok ok` for matrix and info with a wrong source and with a supported long append. An ordinary table or a supported long append alone cannot detect presence-only printing. A wide rename alone cannot detect removal of the long exact-name check. `test-context-pulse-data.R:242,431` is the right topic.

Replace `cut66.md:38–42,51–56,95`:

> Preserve intact reads and helper results, valid long reordering and supported appended long columns. For transformed frames the header labels the originating read. A same-shape mixture can pass when no row-level evidence distinguishes it, including wide frames without a source column. When long `source` is present, validate its type and agreement with the originating read. Structurally valid cell edits can retain the header. Explain those limits in help.
>
> Exercise `select()` and `mutate()` in both layouts, plus a metadata-retaining stale frame in each layout. Assert a bounded ordinary table without the rich header and a classed refusal from strict helpers on invalid structure. Keep intact, reordered long and appended long controls with the originating-read header and unchanged helper results. Require `ledgr_invalid_history_result` on a long partial-match rename, `rename(value)`, nonnumeric values and an otherwise intact long frame with a changed source. Use the stale-frame case against presence-only printing and the long malformed cases against bypassing the corresponding exact-name, value and source checks.
>
> **Release impact** History presentation and classed refusals from history-frame helpers on invalid structure.

### 2. Cut 66 P2 needs the real display inputs and explicit Cut 62 ownership

Acceptance at 32, 37, 40, 44 and 221: “Judge variation on the actual printed preview rows using already-projected values and the existing display ordering.” “Existing clipping semantics.” “Existing behaviour where only one row is displayed or variation occurs exclusively outside the preview.” “Retain the proposed console witnesses, planted-fault control and large-sweep cost measurement.” “Cut 62 retains ownership of admission, population validation and promotion evidence.” The draft carries the intended behavior, but the witness list at `cut66.md:83–87` only says “ties” and “a truncated preview”. It does not distinguish a ranking tie from a clipping tie or assert the below-preview and one-row controls. The challenge model reprojects the prefix and compares raw `unique()` at `challenge/presentation.R:34–40`. That can promote clipped ties and miss drift in the original projection order.

`display.csv` shows both 80-column economic previews hide `z_qty` on the baseline and show it under the preference model. Constant-only, reverse-declaration with the varying columns already first, variation below the preview and single-row cases give the same header under both orders. These are preservation controls. The extra probe verified a clipped-equal string pair and showed that at 120 columns mere presence of `qty` can pass the baseline. Require order or competition for a visible position. `test-candidate-evidence.R:136,188,217` owns the top display. `test-selection-status-and-eligibility.R:100,170` is the companion for status and issue disclosure.

Replace `cut66.md:11–15,66–70,83–87`:

> Base: release `4168ab82`. Prepare both tickets now in WS128. P3 has no identified M1 production overlap. Coordinate P2's print hunks and shared fixtures before implementation, and rebase on integrated Cut 62 if it lands first. Cut 62 retains admission, population validation and promotion evidence.
>
> Use the setting columns already projected into the sweep display and the review's top display. Use the same row selection and clipping as the existing formatter at the actual print width, with minimal changes at the two call sites and isolated changes to the presentation helpers.
>
> At 80 and 120 columns, exercise sweep and review with genuine terminal evidence. Use leading constants that hide a later varying setting at 80 columns, and assert visible preference or order at 120. Revert preference to declaration order and require the economic-grid assertions to fail for both printers. Test multiple varying settings, distinct projection orders, tied ranks, visible missing versus present values, raw strings that clip identically, one printed row and variation exclusively below the printed rows. Include numeric, character, Date and structured settings. Check stable order within each group, unchanged return objects and the existing budgets and disclosures.

### 3. Cut 67 needs a public selectivity witness and the full retry proof

Acceptance at 17, 24 and 227: “Preserve the selective promotion-context read.” “Retain all proposed witnesses and the planted-fault control.” “Implementation follows integrated Cut 62. Preserve the existing compact promotion record and repeat the appropriate cross-build and retry equality checks.” The listed healthy-owner cases would pass if the reader delegated to full run info. `promotion-scope.csv` shows the scoped model still reads the audit on unrelated run corruption, while run info refuses `ledgr_invalid_run`. The same evidence distinguishes the scoped refusal from baseline outcomes for unknown (`NULL`), foreign (`ledgr_promotion_context`) and orphan (`ledgr_parameter_evidence_invalid`). A generic orphan error assertion passes on the baseline. The cut's retry line mentions full Cut 62 checks but its stated pass criterion is limited to equality across three readers and a timestamp. Three readers could agree after the same record changed. `plan/m1-cut62:dev/audit/m1/cut62.md` requires the original closed schema 136 store, native member records, binding, key, execution count and a changed-audit control. `test-promotion-commit-and-audit.R:4,128,323` is the correct topic.

Replace `cut67.md:41–49`:

> Through the public readers check a direct run, a promoted run and an audit-insert failure that warns with `ledgr_promotion_context_write_failed` and leaves a readable committed DONE run. Require `ledgr_run_not_found` for unknown, foreign-snapshot and orphaned IDs. Remove the scoped lookup and require those assertions to fail. Check the foreign run from its owning snapshot. Preserve the valid-owner incompatible-version and malformed-binding refusal classes. In a disposable store with an intact audit and independently damaged full-run evidence, require the scoped reader to return the same audit while `ledgr_run_info()` refuses. Replay the original and challenge scope probes as baseline controls.
>
> Repeat Cut 62's cross-build retry on a copy of the closed schema 136 store. Compare the original full compact audit, first timestamp, native members, binding and key to the post-retry record, require no repeated economic execution and agreement through all three readers, and keep the changed-audit refusal and ordinary sweep promotion as controls. Repeat applicable comparisons on new same-format pairs after the format transition.

### 4. Cut 68 needs direct slot assertions and explicit lifecycle preservation

Acceptance at 110, 112, 120 and 129: “Existing ownership, interruption, recovery and publication semantics.” “Add the missing stored-reader validation that recorded fold sequences form a contiguous prefix beginning at one, including appropriate handling of valid empty prefixes.” “A failed fold may nevertheless have an associated committed run.” “Preserve the proposed executable witnesses and positive controls, including planted sequence gaps, leading unavailable folds, terminal failures, partial execution, failed scoring, interruption, publication rollback and copied stores.” The P5 draft names the cases, but `challenge/folds.R:27–66` builds its own aligned view from the compact result. Its alignment assertions pass on the defect. Agreement between copied and reopened lists also passes when both are compact. The replay shows slot 2 serves fold 3 in all three modes. The extra probe confirms an INTERRUPTED empty prefix passes length alone but fails names, and open, folds and scores all accept the planted `1,3,4` gap. `folds.csv` shows a failed scoring case with a DONE run and a failed invocation with only an intended ID. Keep cleanup and rollback as preservation controls. They can pass on the compact baseline, as can numeric indexing when every recorded fold has a test. Use `test-walk-forward-fold-lifecycle.R:617,785,823` for shape and exposure. Reuse the atomic-publication and strict-reader controls in `test-native-selection.R:212,458` and the Cut 61 evidence.

Replace `cut68.md:45–52,56–57,66–68,73–90`:

> Preserve the compact acquired handles for unwind and retain existing ownership, scoring, interruption, recovery and publication semantics. Validate the stored sequences in the shared session reader before returning or extracting any evidence. A valid zero-record prefix returns a plain list with `character(0)` names and length zero. Refuse a non-prefix with `ledgr_walk_forward_evidence_invalid`.
>
> A failed fold may have a committed run after failed scoring, or only an intended `test_run_id` after failed invocation. Use the fold record to find the ID and the existing verified run readers to establish what is available.
>
> Migrate every affected maintained caller in the challenge map, including the compact-index and unlisted-ID assertions, examples, vignettes, maintained scripts and shared M1 tests. Guard result consumers that close owned live handles and use filtered slots where the caller means available tests. Keep the existing internal acquired-handle cleanup and historical records.
>
> Assert the two published invariants and exact slot contents directly on the live, reopened and verified copied results. Use the recorded fold rows and explicit expected exposure as the oracle. Cover all-complete, one and two leading skips, no exposed tests, previous selection, DONE and PARTIAL, a terminal execution failure, and a scoring failure after committed execution. Check an existing PARTIAL score error and its exposure separately. Prove an unavailable slot is `NULL` while the next available numeric and character lookups identify their own fold. Check unknown-name membership and the valid interruption prefixes with zero and with completed folds. Verify published state and handle release on interruption and last-append rollback, with borrowed snapshots and independent handles still usable. Require the exact public refusal for the planted gap through open and the shared by-ID readers. Reverting result assembly to compact accumulation must fail the public slot assertions. Use the challenge script as a baseline reproducer and observe the returned list directly in the implementation tests.

### 5. All cuts need one explicit integrated closure statement

Acceptance at 26 and 241–245: “Sequence after Cut 62 integration. Revalidate after Cut 63 and the subsequent relevant M1 changes.” “Repeat affected witnesses after Cut 64's format transition, Cut 65's export changes and final M1 integration.” “Use the revised m1_revalidation.md as the starting inventory.” “Final WS11b closure requires integrated behavioural evidence.” None of `cut66.md:102`, `cut67.md:60` or `cut68.md:104` specifies the full sequence. `m1_revalidation.md:28–42` names the affected controls, final workflow replays and export inventory. The repo requires package checks for API, runner and release work (`AGENTS.md`, Ticket Workflow step 4). Cut 67 omits them and Cut 68 should identify the cut candidate used.

Keep the early revalidation checks in each cut and append this text to its revalidation bullet:

> Use `m1_revalidation.md` as the starting inventory. Repeat this cut's affected witnesses after Cut 64's format transition, Cut 65's export changes and final M1 integration. Record the integrated behavioural evidence before WS11b closure.

In Cuts 67 and 68, add to Evidence:

> Record package build and check evidence for this cut's candidate under the existing verification rules.

### 6. The shared-surfaces table misses reader and test hunks

Acceptance at 131 and 235–237: “Sequence after the integrated Cut 61 recovery work. Coordinate shared lifecycle surfaces with M1.” “Coordinate with M1 on any subsequent changes to R/walk-forward-inspection.R.” “Keep the session writer, economic execution, recovery and identity responsibilities with M1.” The prerequisite and authority are correct. The table at `reservation_handoff.md:40–43` understates the overlap. Cut 61 WS123 owns `R/run-store.R` reopening, where P1 also corrects the `ledgr_run_info()` roxygen at `:958`. Cut 62's local WS124 diff includes `ledgr_walk_forward_verify_linked_runs()` as well as the single-test row. The Cut 61 draft names session persistence coverage. The WS122 diff confirms `test-persistence-current-format.R`, `test-native-selection.R` and `helper-data.R`. WS124 also edits native selection, the two P2 topics, promotion and fold lifecycle. `rg -n 'test_runs' R tests/testthat` finds the shared callers and the WS122 diff identifies the shared fixture file. P3 has no M1 production overlap. P2 plus P3 can be reviewed as one presentation workstream with coordination by hunk. Cuts 67 and 68 are independently reviewable after their respective prerequisites.

Replace the last four rows of the shared-surfaces table:

> | `R/promotion-context.R`, `R/run-store.R` and generated help | P1 scoped reader and three help entries | Cut 62 owns admission and compact projection. Cut 61 WS123 owns verified run opening, in a different `R/run-store.R` hunk. |
> | `R/walk-forward.R` | P5 exposed result assembly | Cut 61 WS122 owns admission, unwind and publication. |
> | `R/walk-forward-inspection.R` | P5 reopened view and recorded-prefix validation | Cut 62 owns the single-test row and linked evidence handoff. Coordinate reader hunks with M1. |
> | Candidate-evidence, selection-status, promotion, fold lifecycle, native selection and current-format tests, plus shared fixtures, help and contracts | P1/P2/P5 witnesses and affected callers | Coordinate actual WS122/WS123/WS124 hunks. Preserve terminal evidence in print fixtures and the existing M1 retry, reopen, publication and promotion checks. |

### 7. Update the handoff with the verified live tips

Acceptance at 203 and 205: “Check the latest remote references and planning branches before registration.” “Preserve M1's existing reservations through Cut 65, WS127 and LDG-3451.” The local `git fetch origin` failed with `cannot open '.git/FETCH_HEAD': Permission denied`. Direct `git ls-remote --heads origin` also could not connect. GitHub's branch listing and ref self-comparisons provided all 20 live hashes. All were available as local objects for the subsequent `git grep` and section-aware register scan. No competing registration appeared. M1 and WS3/WS9 explicitly recognize the reservations at `096da92d:dev/audit/m1/ws11b-handoff.md:29–31` and `173cff96:dev/audit/ws3_ws9/m1_ws11b_dependencies.md:13,470`. The active register scan distinguishes prior workstream IDs 66–68 from proposed cut IDs 66–68. See [reservation evidence](review_evidence/reservations.txt).

Replace the collision-check heading and table at `reservation_handoff.md:18–27`:

> ## Collision check (2026-12-28 live GitHub heads)
>
> The live branch hashes and active packet registers have no competing reservation or registration for Cuts 66–68, WS128–130 or LDG-3452–3455. Release `4168ab82` registers through Cut 58. M1 planning `096da92d` registers through Cut 62, WS124 and LDG-3446 and acknowledges these WS11b reservations. The integration and Cut 61/62 proposal refs (`346216d7`, `f9aa2f1e`, `fc668128`) register through Cut 60. WS3/WS9 `173cff96` acknowledges the reservations and keeps its work outside the range. WS11b `07836003` carries the proposal. Recheck before registration and keep M1's range through Cut 65, WS127 and LDG-3451.

## Verified inputs and scope

- Code anchors match the described baseline. P3 uses `R/history-frame.R:1402,1418,1546,1812`. P2 uses `R/display-text.R:238`, `R/sweep.R:1033` and `R/sweep-review.R:132`. P1 uses `R/promotion-context.R:226–247,416,428` with the call at 425. P5 uses `R/walk-forward.R:256,340` and `R/walk-forward-inspection.R:80–84,286–342,422`. `git diff --name-only 4168ab82 07836003 -- R src tests man NAMESPACE DESCRIPTION` returned no paths.
- Contract homes are `contract-context-pulse-data` for history shape and helpers, `contract-promotion-candidate-evidence` for the sweep print, `contract-promotion-commit` for the audit and `contract-execution-walk-forward-folds` for P5. The loose instruction to preserve every non-print reader is addressed in finding 1. No draft adds exports, public classes, dependencies, workstreams, new gates or execution paths. P4 remains with WS12. P5's NEWS entry follows its result-shape rule.
- The [probe record](review_evidence/README.md) lists commands and observed results. These are baseline and model runs. Implementation red/green, planted faults on the candidate build and integrated M1 evidence remain cut deliverables.
