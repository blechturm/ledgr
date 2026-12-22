# Workstream 88 close review, round 3

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 focused independent close re-review of Cut 52 WS88, correction 2. Codex drafted the brief under the maintainer's delegation. Framing is provisional. This is a fresh read-only session.
Can WS88 close on d89ef2a2? Focus on reconciling live admission with store-only reconstruction and publication, plus any regression from this last correction. The first review and its response are in inst/design/ledgr_v0_2_3_spec_packet/ws88_close_review_1.md. Round 2 PASS at 8f0055a0 confirmed mixed config identity and counts, but the wider suite then detected a live admission regression in the author's additional split change. No status edit until all gates pass.
Read AGENTS.md, Briefs in inst/design/rfc_cycle.md, tickets.yml WS88 and LDG-3381 plus Cut 51 around 23758, contracts.md on early exit, source proof, terminal publication and reconstruction, S15 in helper synthesis v2. Verify against the unchanged Cut 51 witnesses tests/testthat/test-persistence-run-lifecycle.R:86-117,171-195, the new split store and publication refusal controls in test-state-reconstruction.R, R/run-registration.R, R/backtest-runner.R, R/derived-state.R and the WS88 correction 2 record in dev/bench/v0_2_3_cut52_helpers/README.md. The registration and runner files now match the initial fe318121 exactly. Independently assess whether the distinction protects both contracts. Check that the added split witness is an adequate control. I own Git diff and test execution. The fresh installed full debug suite is running separately, with the six focused topics green. Performance and H1 are reserved to LDG-3385.
Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo. Return a concise disposition PASS, REVISE or NEEDS_TYPE_2. Number findings with severity, file:line, supported consequence and required correction. Keep observations and verification limits separate.

## Independent response

**Disposition: PASS** for WS88 at d89ef2a2, by reading only. Close still waits on the full installed debug suite and on the record items in finding 1; neither needs a code correction.

## Does the distinction protect both contracts?

Yes. The two rules attach to different phases, and the code separates them cleanly.

- **Live admission (Cut 51, LDG-3368).** The registration guard at `R/run-registration.R:125-133` is armed before bind and proof (`:134-137`). A missing source, failed proof or interrupt on a matching unfinished row records FAILED, whether or not a completion row exists. This is what the unchanged witnesses at `test-persistence-run-lifecycle.R:113-116` and `:187-194` require.
- **Publication (S15).** The live branch enters `ledgr_recover_run()` after admission and before the attempt guard is registered (`R/backtest-runner.R:394-401`). A refusal in the transaction therefore writes nothing. The store-only entry has no guard anywhere (`R/public-api.R:229-232`).
- **No harm from the live write.** The admission failure changes only `status` and `error_msg`. FAILED and RUNNING both publish (`R/derived-state.R:101`), and publication clears the error (`:138`). Completion, ledger and equity are untouched, so neither rule can strand a committed fold or publish on an unproven source.
- **Contract text agrees.** `contracts.md:2143-2148` now states the ordering, consistent with `:1973-1975` and `:3476`.

## Is the split witness adequate?

Yes, `test-state-reconstruction.R:399-424` is an adequate control. On one RUNNING row with committed completion and a missing external source it asserts:

- a store-only refusal with the whole store identical (`:408-412`);
- a live refusal recording FAILED with a "missing" message (`:413-416`);
- every other field and row unchanged, by patching only those two cells into the earlier whole-store capture (`:417-420`);
- DONE on the same retry once the file is restored (`:421-423`).

It discriminates in both directions: the 8f0055a0 behaviour fails `:415`, and a store-only write would fail `:412`. Together with the embedded proof-failure and interrupt witnesses, the three admission failure modes are covered.

## Findings

**1. Low. The packet record still describes the withdrawn rule as the accepted fix.**
- **Where:** `inst/design/ledgr_v0_2_3_spec_packet/ws88_close_review_1.md:73-78`; `tickets.yml:12985-12991` and `:24652`.
- **Gap:** the author response says to "determine whether completion exists before binding" and that the split test asserts unchanged rows on refusal. Correction 2 reversed both. No round 2 record exists in the packet, and nothing under `inst/design` names 8f0055a0 or d89ef2a2.
- **Consequence:** a later reader takes the superseded no-write rule for live admission as reviewed direction, which is the confusion that caused this regression.
- **Required correction:** in the close commit, add a supersession note to the review 1 response pointing to README correction 2. Add the round 2 and this round's records, the WS88 `close_review` field, and LDG-3381 evidence naming d89ef2a2 and the final suite result.

## Observations (not blocking)

- **Final assertion is thin.** `test-state-reconstruction.R:423` checks only `status` after the restored retry. Asserting `error_msg` is NA would confirm publication clears the message that live admission just wrote on the split path; the embedded case already does this at `:461-462`.
- **Warm proof decides the write.** On a live retry, source damage records FAILED if registration's proof runs cold (`run-registration.R:136`). If registration hits warm trust, the forced proof in the transaction catches it and writes nothing (`derived-state.R:32`). Both outcomes satisfy the contract as worded and leave the row publishable, but the warm live case has no witness.
- **Early-exit wording.** `contracts.md:1927-1933` says an admitted attempt that exits by a condition records FAILED. The publication branch is admitted yet exits without a guard. This is coherent only because publication is not an attempt (`backtest-runner.R:390-393`). A cross-reference could go to the LDG-3385 consolidation.
- **Count table still matches the path.** By reading, the live retry makes two source proofs, two completion reads and two strategy evidence fetches, as in the README table.
- **Correction 1 retained.** The whole-config array fix (`derived-state.R:38-55`), its witness (`test-state-reconstruction.R:599-626`) and the CREATED contradiction (`derived-state.R:91-93`) are in the tree.

## Verification limits

- **No Git access.** I could not confirm that the registration and runner files equal fe318121, or that the two Cut 51 tests are unchanged. I reviewed the current tree, which matches the described behaviour.
- **Nothing executed.** The 1,148 expectations, retry counts, handoff, economics, version refusals, debug comparison and package checks are the author's. I did not open `retry-counts.R`.
- **Full suite outstanding.** The fresh full installed debug suite on d89ef2a2 was still running.
- **Reserved.** Timing and H1 belong to LDG-3385 and were not assessed.
- **Provisional framing.** Codex drafted the brief, so this review stays provisional until the maintainer accepts the framing.

## Author verification and routing

- F1 accepted as a close-record correction. Added a dated supersession
  note to [round 1](ws88_close_review_1.md) and recorded all three
  verdicts in tickets.yml. Round 2, fresh Claude CLI Fable 5.2 high,
  was a finding-free focused PASS at 8f0055a0 on the array proof, counts
  and split change, subject to the installed suite. Its one-line record
  belongs in tickets.yml under the RFC cycle record rule.
- The full suite then rejected the additional split change. See
  [correction 2](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws88-correction-2).
  The registration and runner files match fe318121 and the existing
  Cut 51 lifecycle tests match fc18de5c. Verified both by Git comparison.
  The final suite result and acceptance are in WS88 and LDG-3381.
- The independent disposition requires no further code change.
  Timing and memory remain open at LDG-3385.
