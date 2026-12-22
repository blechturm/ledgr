# Workstream 87 close review, round 1

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent full close review, Cut 52 WS87. Codex drafted this brief at the maintainer's request under delegation. Review framing is provisional.
Can WS87 close, and are its inputs and evidence sound? Review the implementation at c1054692 against 83e3c20e and its WS87 evidence section in dev/bench/v0_2_3_cut52_helpers/README.md in this checkout. Read AGENTS.md, tests/README.md and the Briefs and record rule in inst/design/rfc_cycle.md. In inst/design/ledgr_v0_2_3_spec_packet/tickets.yml read Cut 52 revision 4 defaults as amended (measurement_amendment and ws86_timing_disposition), WS87, LDG-3379 and LDG-3380. Use the accepted helper bundles synthesis v2 S6, S11-S14, U3, the strategy reproducibility synthesis SR9-10 and maintainer amendments and contracts.md. Check R/strategy-extract.R, strategy-identity.R, strategy-definition.R, promotion-context.R, sweep.R, sweep-persistence.R, their dependencies, help, contract and tests test-strategy-provenance.R, test-promotion-commit-and-audit.R, dev/bench/v0_2_3_cut52_helpers/handoff.R and relevant existing controls. Separate duties delivered by WS86 from this integrated review. Helpers are WS89 and store-only publication WS88.
Check inert inspection and explicit trust, truthful executable recovery, moved sweeps, promotion under B across all selection paths and first-audit integrity on repeats and restarts. Assess the seven shapes, rule 17, counts and performance implications independently. The maintainer preserved WS86's failed timing attempt and moved timing and H1 gates to LDG-3385 at cut close. Topic and probe evidence is ready. Broader package checks and the full debug suite run separately. Ticket status will be updated only after review.
Give a concise PASS, CHANGES_REQUIRED or NEEDS_TYPE_2 and verification limits. For each finding cite file:line, a supported workflow, what fails and which promise is affected. Separate evidence gaps and plausible advanced use from out-of-contract observations. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

**Verdict: CHANGES_REQUIRED (narrow).** I found no product logic defect in the five claims. One accepted S9 display item is missing, and five evidence or record items need closing. A focused recheck is enough.

## Required change

1. **Signal inspection omits two S9 items** (`R/strategy-extract.R:310-314`).
   - **Workflow:** a recipient inspects a saved signal sweep or run before promoting or trusting it.
   - **What fails:** the print shows kind, quantities and the inner source. It does not say the function receives `ctx` only, or that ineligible holdings keep their current quantity.
   - **Promise:** helper synthesis v2 S9 "Inspection" (`rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md:203-206`).
   - **Input gap:** LDG-3379's acceptance list omits these items. Fix here (two print lines, one expectation) or have the maintainer route it to LDG-3384.

## Evidence gaps

2. **Equal repeat after a restart is not witnessed.**
   - `test-promotion-commit-and-audit.R:34-36` and `:280-281` reuse the same candidate object, and `handoff.R` has no repeat.
   - A real restart re-derives the selection from the store. From `R/promotion-context.R:81-86,176-268` I expect a re-derived saved selection to compare equal, but nothing shows it.
   - **Promise:** S14 equal-audit repeat, LDG-3380 item 2.
3. **The package-load marker cannot fire.**
   - `handoff.R:106` asserts `ws87research` is not installed for the recipient, so the hook checks at `:119` and `:171` are vacuous.
   - `promote()` asserts parse and build counts only (`:163`), not the requirement count.
   - By reading, no loader sits on those paths (`R/strategy-identity.R:186-208`, `R/sweep.R:805-865`). README `:738-739` overstates what the marker showed.
4. **Tree state of the 1,829 run is unstated** (README `:721-726`). The record does not say whether product code changed between that run and the 310 rerun. State it, or cite the full debug suite at `c1054692`.
5. **No count rows for the new operations.** `counts.R:38-52` has no sweep-reader or audited-repeat operation. Matching `counts-86.csv` shows no regression on existing traced paths only. Add rows or record the deferral to LDG-3385.
6. **The README is modified in the working tree.** The WS87 section I reviewed is not bound to a commit.

## For the maintainer

7. **Identity change without a marker** (`R/strategy-identity.R:45-47`).
   - Non-ASCII definitions admitted in a UTF-8 session now get a different text hash, digest and keys than at `36d210b8`.
   - It is disclosed (README `:746-750`, `contracts.md:2700-2701`) and correct under the locale rule.
   - My inference, not run: WS86-era stores with such strategies fail closed, with a hash mismatch on inspection and a run hash mismatch on same-ID repeat.
   - The cut's identity field (`tickets.yml:11210-11224`) does not list it, and delegated acceptance should not settle it alone. I do not think it needs Type 2.
8. **Repeat from another representation of the same sweep.**
   - `:282-285` pins a conflict for a saved copy under another ID. A same-ID saved copy of an in-memory selection is untested and likely also conflicts.
   - **Workflow:** promote in session, restart, repeat from the saved sweep. The user is sent to a fresh ID and gets a duplicate run.
   - It fails closed. This is a product choice plus one help sentence.

## Out of contract

9. **Display escaping** (`R/strategy-extract.R:284-289`) covers C0, DEL and C1. Bidirectional and zero-width format characters pass through. The contract names terminal controls only. `handoff.R:57` has no C1 case.
10. **Ordinary `ledgr_run` DONE repeats** still return without validating completion (`R/backtest-runner.R:387-389`). WS87 closes this for promotion only.
11. **Audited repeats re-serialise the whole selection view row by row** (`R/promotion-context.R:232-240`). This is the WS86 guard and is uncounted. Carry it to LDG-3385 beside the shape 5 note.
12. **Stale help:** `@param note` at `R/sweep.R:717`; run-only return fields described for the sweep reader (`R/strategy-extract.R:113-123`).

## What held

- **Inert inspection:** the reader validates data only (`R/strategy-identity.R:127-155`, `R/sweep-persistence.R:497-517`). The six-boundary trace is a real witness.
- **Explicit trust:** the order is evidence, versions, providers, parse, single-function shape, build (`R/strategy-identity.R:157-178`, `R/strategy-definition.R:32-49`). Build evaluates only the `function` expression.
- **Moved sweeps:** covered by `handoff.R:78-119` and `test-strategy-provenance.R:413-437`.
- **Promotion under B:** in-memory, detached, saved and walk-forward paths carry no A source. The comparison is hash-only.
- **First audit:** the guard runs before `ledgr_run` and covers each S14 case (`R/promotion-context.R:67-93`). The DONE check mirrors `R/derived-state.R:24-43`.

## Shapes, rule 17, counts, performance

- **Shapes and rule 17:** I agree with the README walk for the new code, subject to item 11.
- **Counts:** the trust, promote, inspect and select rows in `counts-86.csv` match the current code by reading.
- **Performance:** fresh promotion adds no query beyond the single keyed join. Trusted recovery still checks requirements and providers twice, as WS86 recorded. No offset is shown; that stays with LDG-3385.

## WS86 versus WS87

I could not diff, so attribution follows the README and tickets.

- **WS86:** identity, evidence format, row checks, insert-only audit and the pre-run guard.
- **WS87:** the sweep reader, display escaping, UTF-8 marking, the DONE completion check, help and contract text.

## Verification limits

- Read-only; nothing was executed. Recorded results (1,829, 310, counts match, debug comparison) are taken as stated.
- No diff of `c1054692` against `83e3c20e`. I reviewed the working tree and cannot confirm that fold, worker or compiled files are unchanged.
- Not read: walk-forward candidate extraction, signal wrapper internals, fold code, `versions.R`, `inert.R`, `economics.R`.
- Help files were spot-checked in three Rd files only.

## Author verification and routing

1. Accepted. S9 applies to both readers. Added the call convention and ineligible-holdings rule to signal display and the provenance topic.
2. Accepted. A fresh process now selects again from disk and compares the entire audit including timestamp, rechecks requirements and observes zero fold calls.
3. Accepted. Repeated the passive and promotion paths with the package installed but unloaded, then showed the load hook firing on explicit construction. Each promotion checks exactly one requirements entry.
4–6. Accepted. The WS87 command record separates both test runs and their product state. The extended counters and CSV cover both sweep reads and the audited repeat. Committed the evidence with this correction.
7. Verified on the WS86 and WS87 installs. Both readers rejected a WS86 run with unmarked native non-ASCII text. WS87 same-ID execution refused the old key. The WS86 writer could not round-trip its own output. Correcting its input representation implements the pinned text rule, with no second hash scheme, migration or change to accepted versions. Added the identity impact to the Cut 52 card for maintainer visibility. Rebuild affected disposable stores.
8. The proposed conflict did not reproduce. The default saved ID and same ordered rows preserved the full v4 audit across a process restart. A changed ID or changed selection view refuses as required. Help now describes this workflow.
9–12. Added a C1 witness and corrected both help items. General Unicode presentation and direct-run DONE reuse are outside this workstream. Counted the inherited per-row summary serialization separately and carried the cost to LDG-3385.
