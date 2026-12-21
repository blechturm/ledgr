# Workstream 82 focused re-review, round 2

Role: record, independent workstream review for v0.3.0.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). See [Cut 51](tickets.yml).
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS

## Brief supplied to the reviewer

Mode: Type 1 focused re-review of workstream 82. Brief drafted by Codex for the maintainer, who requested the usual Claude CLI review rounds.

Are the inputs independently right, are F1 and N1 resolved and have the changes introduced any blocker within workstream 82? Follow the NEEDS_TYPE_2 stop rule for design concerns. Limit review to those corrections and their evidence.
Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts, inst/design/ledgr_v0_2_3_spec_packet/ws82_close_review.md and its sibling tickets.yml for Cut 51. Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0 against fcf2cab1. Inspect R/snapshot-verification.R, R/derived-state.R and the affected tests. The local review packet C:/Users/maxth/AppData/Local/Temp/ledgr-ws82-review-dd8f291d has the original candidate.diff (e8d81c02), corrected.diff (9f2de7c4), interrupt child and synthetic logs.
Use read-only file and search tools inside this repository and that review packet only. No shell, private data, edits, delegation, commit or push. Return one overall verdict and concise Markdown with verification limits, independent evidence and file:line support for any findings. Do not write a file.

## Independent review

**Verdict: PASS**

F1 and N1 are resolved, the inputs are right, and I found no blocker introduced by the corrections. There is no design concern, so `NEEDS_TYPE_2` does not apply. One optional note (N2) follows.

### Scope of the correction

I compared the blob hashes in the two diffs. Only four files changed:
- `R/snapshot-verification.R`
- `R/derived-state.R`
- `test-persistence-run-lifecycle.R`
- `test-state-reconstruction.R`

Contracts, registration, the fold, preparation and transport code are identical in both. The passages I compared in those four working-tree files match `corrected.diff`.

#### F1: resolved

- **Mechanism:** The interrupt handler that called `stop(e)` is gone. A failure-only `on.exit` now evicts the proof while the original condition unwinds (`R/snapshot-verification.R:121-124`). The remaining handlers on the proof path catch errors only (`R/snapshot-verification.R:125-133`, `R/snapshot-hash-sql.R:48-72`).
- **No lost invalidation:** Every exit that used to evict explicitly still does: envelope error, unsealed status, missing root, old rule, wrong expected root, hash error and corruption. Only a warm hit or a completed proof sets `verified` (lines 157 and 165). This meets `contracts.md:1104-1108`.
- **Stored status:** The interrupt is observed before unwinding (`R/backtest-runner.R:271-279`). Registration then writes `FAILED` before releasing the source (`R/run-registration.R:108-116`), with the message required by `contracts.md:1900-1906`.
- **Uncaught case:** `uncaught-old.log` shows `Error in stop(e) : bad error message`, which confirms the original finding. `uncaught-fixed.log` shows a halt with no substitute error and never reaches the script's `interrupt was lost` line.
- **Permanent test:** `test-persistence-run-lifecycle.R:164-188` would fail if warm eviction were lost. It also checks the stored message and eight evidence tables after reconnecting. It uses a catching handler, so it would not detect a return of `stop(e)`. The one-off child run covers that, as round 1 asked.

#### N1: resolved

- `snapshot_id` is now required, and the query reads only the bound snapshot's rows (`R/derived-state.R:211-223`). The sole production caller passes the recorded ID (line 81), which has already been checked against the config (`R/snapshot-source.R:98-112`).
- The test adds a second snapshot ID with a close of 42 on every row (`test-state-reconstruction.R:89-93`). Dropping the filter would double the row count per pulse and fail the test.
- The missing, duplicate, nonfinite and first-failing-pulse checks keep their original expectations.

### Optional note

**N2 (low, not blocking): the same kind of unbound route remains in the sibling function.**
- **Location:** `R/derived-state.R:287-299`. With `history_pulses = NULL`, the availability marks read `{run}bars`.
- **Reach:** The only caller always supplies both the snapshot ID and the history pulses (lines 75-79). I found no test that calls it directly.
- **Consequence:** There is no wrong result today. The branch predates this cut.
- **Correction:** Workstream 84 can delete it when it handles recovery.

### Evidence

| Check | What the log shows |
| --- | --- |
| Focused tests | 685 passed across six topics, with no failures, errors, warnings or skips |
| Debug comparison | 57 outputs identical over 12 workloads |
| Admission probe | `PROBE_PASS` and `STATEMENTS_PASS`; one full hash on a cold run, none on the warm repeat, sweep or folds |

The paired resource gate does not need repeating. The changes add only a flag and an exit handler to a successful proof, and the close map is not on the run or sweep path. The feature census is also unaffected, because no function was added or removed.

### Verification limits

- This was a source and log review. I ran no R, tests or probes.
- I did not confirm the diff file hashes or that install pin `26a7224d` equals the working tree.
- The reconnected `FAILED` rows from the uncaught child runs are as reported. Neither the logs nor `interrupt.R` contain that step.
- The interrupt is injected at entry to the hash function. No evidence covers pressing Esc during a long DuckDB query.
- The full suite of 9,418 passes predates these corrections. `AGENTS.md` still requires the whole suite before pushing.

## Disposition

F1 and N1 resolved. The reviewer returned PASS. The maintainer owns
acceptance of the briefs and reviews. Route N2 to workstream 84,
LDG-3371, when it revisits the recovery boundary. The only caller
supplies both arguments at R/derived-state.R:75-79. The unused branch
predates this cut and does not participate in run admission. No further
product change follows this review.
