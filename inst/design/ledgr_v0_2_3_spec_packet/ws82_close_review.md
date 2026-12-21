# Workstream 82 close review, round 1

Role: record, independent workstream review for v0.3.0.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). See [Cut 51](tickets.yml).
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Type 1 independent workstream 82 close review. Brief drafted by Codex for the maintainer, who requested the usual Claude CLI review rounds.

Does Cut 51 workstream 82 implement the accepted revision 3 faithfully? Are the inputs right, how do you know independently, and does the evidence establish the workstream's claim? Stop with NEEDS_TYPE_2 for a design concern. Respect the separate scope of 83 and 84.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0, uncommitted changes against fcf2cab1. Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts, snapshot portability synthesis revision 2, macro plan and Cut 51 reviews. Inspect inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (f4817092, Cut 51 at 10728, workstream 82 at 11943-12082 and LDG-3366 through LDG-3368 at 22655-22862), actual code, tests, dev/bench/v0_2_3_cut51_portability/admission.R and recorded verification. Walk the seven named shapes verbatim per inst/design/manual/optimization_coding_style.qmd and check end-to-end timing. The private workload stays outside the review. Distinguish reported measurements from your own evidence.

Read-only file and search tools inside this repository and C:/Users/maxth/AppData/Local/Temp/ledgr-ws82-review-dd8f291d only. That directory holds candidate.diff (e8d81c02, excludes the two golden CSVs) and synthetic verification logs. No shell, private data, edits, implementation, delegation, commit or push. Return one overall verdict and concise Markdown with verification limits, independent evidence and file:line support. For any findings state severity, consequence and actionable correction. Do not write a file.

## Independent review

**Verdict: PASS_AFTER_PATCHES**

Workstream 82 implements accepted revision 3 faithfully, and the inputs are right. One defect needs a small patch: an interrupt during the source proof is turned into an error. I found no design concern, so `NEEDS_TYPE_2` does not apply. Nothing below asks 82 to do 83's or 84's work.

### Findings

#### F1 (medium, required): an uncaught interrupt during the proof becomes an ordinary error
- **Location:** `R/snapshot-verification.R:172-175`, new in this diff.
- **Mechanism:** The handler removes the cached proof, then calls `stop(e)` on the interrupt condition. A real R interrupt has no message. `stop()` signals it, and if nothing catches it, falls through to R's default error path with a NULL message. R then raises `bad error message`. This is from my knowledge of R's source. I did not run it.
- **Consequence for the user:** Pressing Esc during a cold proof gives an error instead of an interrupt. This affects runs, sweeps and verified opens.
- **Consequence for the record:**
  - On a matching unfinished run, `observe` (`R/backtest-runner.R:271-279`) sees the interrupt first and then the substitute error.
  - The exit guard (`R/backtest-runner.R:298-312`) therefore stores `bad error message`.
  - `contracts.md:1900-1905` requires `Run interrupted before completion.` and that the original condition reaches the caller.
  - The row still ends `FAILED`, and I see no route to wrong economics.
- **Evidence gap:** LDG-3368 asks for interrupts to be exercised, but no test interrupts the proof. `test-persistence-fold-evidence.R:177-196` interrupts feature preparation, after registration. It also uses a catching handler, which would hide this fault.
- **Correction:**
  1. Remove the entry in a calling handler or a failure-only `on.exit`, so the original interrupt continues. Re-raising with `rlang::interrupt()` also works and is already used at `R/output-handler.R:106`.
  2. Extend the lifecycle topic with an interrupt during the proof of a matching unfinished run. Check the stored message, the removed proof and the unchanged evidence.
  3. Check the uncaught case once in a child process. `tryCatch(interrupt = )` alone cannot fail here.

#### N1 (low, optional): a new production branch exists only for tests
- **Location:** `R/derived-state.R:211-218`.
- **Issue:** `snapshot_id = NULL` makes the dense close map read the run store's `bars` table. The only production caller always passes an ID (line 81). The NULL route is used only at `test-state-reconstruction.R:34,38,90-97`.
- **Consequence:** There is no wrong result today, but recovery code keeps a route to unbound rows.
- **Correction:** Make `snapshot_id` required and have those tests write `snapshot_bars`. This can go to workstream 84, which rewrites the function.

### Are the inputs right?

I checked these by reading source and fixtures, not by relying on the ticket.

| Input | Independent evidence |
| --- | --- |
| **Format** | The DDL at `R/db-schema-current.R:40-57` matches the accepted fields, order, nullability and CHECK. The golden rows agree (ordinals 6-9, lines 1038-1041 and 1864-1867). The counts add up: 35 + 2478 + 441 + 54 = 3,008, which is 2,983 + 18 + 7. |
| **Identity** | `R/config-hash.R:28-40` already excludes both paths and the snapshot ID. Dropping the paths from stored config therefore cannot change execution identity. A different ID at the same root needs the separate binding check, which is at `R/run-registration.R:98-101`. |
| **Registration** | All four binding fields go in one insert with config and hash (`R/run-registration.R:125-156`). The later `snapshot_id` update is gone. |
| **Admission order** | Stored agreement, request conflicts and metric context come first. Binding, proof, fact knowledge and preparation follow, then any write (`R/run-registration.R:62-121`). The lazy substrate in `R/backtest.R:237-247` keeps preparation behind the proof. |
| **Sweep and walk-forward** | Both check the expected root before their first snapshot read (`R/sweep.R:209`, `R/walk-forward.R:138`). |
| **Proof** | The envelope, hash and cache key use one catalogue. The expected root is compared before a cache hit (`R/snapshot-verification.R:119-166`). |
| **Terminal rows** | `INCOMPLETE` uses a non-writing refusal (`R/backtest-runner.R:400-402`). The exit guard cannot update `DONE` or `INCOMPLETE` rows. |
| **Qualification** | My search of `R/` found no bare persistent table in a `FROM`, `JOIN`, `INTO` or `UPDATE`. Persistent appends go through `DBI::Id` (`R/rng.R:227-240`). |
| **Attachment** | The alias is fresh, read-only and gated, and only the owned alias is detached (`R/snapshot-source.R:137-178`). |

A `DONE` repeat of a split run still needs its source, because admission includes the proof. That follows synthesis 3.3 and `contracts.md:2083-2089`, so it is not a finding.

### Does the evidence establish the claim?

Yes, apart from the interrupt path in F1.

- **Adverse controls:** The tests are not self-confirming.
  - All 35 tables are shadowed, with positive controls.
  - Two same-ID sources give literal 1001, 1004 and 1001.
  - Opposing fact evidence is tested in both directions.
  - Freeze weight is checked against 11/1011.
- **Changed tests:** The mock changes follow the new qualified names. In `test-snapshot-identity-and-verification.R`, the run now refuses with the mismatch class, and the plain corruption check is retained. I found no weakened expectation.
- **Logs I read:**
  - The full suite shows 9,418 passes with no failures, errors, warnings or skips.
  - The debug comparison matched 57 outputs, and the census passed.
  - The probe shows one full hash on a cold run and none on the warm repeat, sweep or folds.
  - A conflict made no attachment and no change statements.

**Reported end-to-end measurements, not reproduced:**

| Measure | Baseline | Candidate |
| --- | --- | --- |
| Run elapsed, median | 18.44 s | 18.42 s |
| Sweep elapsed, median | 20.60 s | 20.82 s |

I recomputed the five memory ratios from the reported medians: 1.0450, 1.0444, 0.9936, 0.9938 and 0.9957. All are under the 1.10 limit. The 11.16% transport share also recomputes and is correctly routed to the maintainer. The roughly one-second explanation cost is routed to WS9, with a repeat in LDG-3370.

### Seven shapes

1. **One-row frame per element, bound at the end.** None added over market or ledger rows. Discovery binds one part per source file (`R/diagnostic-decoder.R:803-825`).
2. **Full-table subset inside a loop over ids.** None added. Runs are grouped once by locator.
3. **Per-element parsing or formatting where a vectorised call exists.** None added on growing data. SQL is expanded per statement.
4. **Per-row JSON on repetitive strings.** One config is parsed per run, with none per event or diagnostic.
5. **Work computed and discarded, or recomputed on every call.** Improved: `DONE` skips preparation and eligible proofs are reused. Raw caller connections look up their catalogue again per statement, which does not grow with data.
6. **Quadratic validators.** None added.
7. **Scalar writes into an environment-held vector.** None added. The environment holds only the operation's lifetime state.

### Verification limits

- This was a read-only source review. I ran no R, tests, probes or timing.
- I could not confirm the file hashes or that `dd8f291d` equals the working tree. The working-tree files I opened matched the diff where I compared them.
- The private workload, raw resource samples and `R CMD check` output were outside the review. Those results are as reported.
- The recorded evidence is from Windows only. It does not support a cross-machine claim, and the workstream does not make one.

After F1 is patched, a focused check of that handler and its test is enough. The paired resource gate need not be repeated if the patch touches only the interrupt path.

## Disposition

F1 reproduced on the reviewed install. In a separate Rscript process,
run the lifecycle fixture, reset its proof, and interrupt ledgr_snapshot_hash
with rlang::interrupt() on the matching RUNNING repeat without a catcher.
On reconnect the original install had FAILED with `bad error message`.
A failure-only exit guard now evicts the proof while the original
condition unwinds. The child again exited 1, with no substitute error.
Reconnection showed FAILED with `Run interrupted before completion.`
The lifecycle test also interrupts a forced warm proof and checks
invalidation and the unchanged evidence after a cold interruption.

N1 addressed here. The dense close map takes a required snapshot ID
and selects only the bound snapshot's bars. The direct cases now use
snapshot rows, including a different ID with misleading closes. The
missing, duplicate, nonfinite and first-failing-pulse cases remain.

The changes after the paired run affect failure cleanup and the explicit
reconstruction helper. Neither changes H1 preparation, transport, the
fold or its outputs. See workstream 82 for the focused verification.
