# Workstream 84 close review, round 1

Role: record, independent workstream review for v0.3.0.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). See [Cut 51](tickets.yml).
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh session with a fixed synthetic rerun.
Date: 2026-12-21.
Verdict: CHANGES_REQUIRED

## Brief supplied to the reviewer

Mode: Type 1 independent workstream 84 close review. Brief drafted by Codex for the maintainer, who requested the usual Claude CLI review rounds.

Does Cut 51 workstream 84 implement accepted revision 3 faithfully? Independently ask whether the inputs are right and how you know. Check proof and write consistency against a reconnected store and independently reproduce the moved-file workflow. Probe the transaction and catalogue boundaries, exact equality, refusals, ledger authority, prefix handling, both clocks, pre-cut comparator, controls and contract consolidation. Look for wrong answers, false refusals or gaps in the claims. Give NEEDS_TYPE_2 for a design concern. Respect the accepted scope of 82 and 83 and the separate later helper, teaching and second-machine obligations.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0. Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts, snapshot portability synthesis revision 2, macro plan and Cut 51 reviews. Inspect inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (Cut 51 at 10728, workstream 84 at 12233 and LDG-3371 and LDG-3372 at 23192ff), actual code, tests, dev/bench/v0_2_3_cut51_portability recovery.R and handoff.R, and recorded verification. Walk the seven named shapes verbatim per inst/design/manual/optimization_coding_style.qmd and check end-to-end timing. Distinguish reported measurements from your own evidence. Windows and Ubuntu package checks are running separately.

Read and search only this repository and C:/Users/maxth/AppData/Local/Temp/ledgr-ws84-review-fcf2cab1. That directory holds candidate.diff (SHA-256 315e7a05, WS84 alone against accepted uncommitted WS83 excluding planning), the before tree and synthetic verification logs. For your independent rerun only, use Bash with exactly the following single command verbatim, no shell additions. It runs both synthetic probes in fresh temporary stores against the Windows check installation. Allow 300000 ms. If unavailable, state that limit and audit the evidence.
C:/PROGRA~1/R/R-46~1.1/bin/x64/Rscript.exe --vanilla C:/Users/maxth/AppData/Local/Temp/ledgr-ws84-review-fcf2cab1/reproduce.R

No other shell, private data, edits, implementation, delegation, commit or push. Return one overall verdict and concise Markdown with verification limits, independent evidence and file:line support. For findings state severity, consequence and actionable correction. Do not write a file.

## Independent review

### Workstream 84 close review (Type 1): **CHANGES_REQUIRED**

The recovery design matches accepted revision 3, and the moved-file workflow reproduced. However, recovery now refuses healthy bar-native walk-forward windows that the previous code could rebuild. Interrupting recovery also returns normally instead of stopping. Both can be fixed inside the accepted design, so this is not `NEEDS_TYPE_2`.

### Findings

#### F1. High, blocking: recovery refuses healthy bar-native carry windows
This is a code-derived finding. I could not run it under the single-command limit.

**How it happens**
- `carry_test_state` is the default (`R/walk-forward.R:88`). It gives every test window except the last a final execution time at the next session's open (`R/walk-forward.R:1191-1212`).
- Bar-native runs are included. Their internal sessions are all open, with open and close both at the bar time (`R/history-substrate.R:27-43`).
- The runner passes that instant into the run calendar for both clocks (`R/backtest-runner.R:450-455`).
- If the window's last decision trades, `last_executed_ts_utc` falls after the last pulse (`R/fold-loop.R:669`).
- Recovery passes the final execution time only for declared sessions. Its bar-native calendar holds pulses alone (`R/derived-state.R:29-38`).
- The validator then falls back to the intended end and aborts (`R/run-finalize.R:81-90`).

**Consequence**
- A valid `DONE` run is refused with `ledgr_run_terminal_evidence_invalid`, so its missing or damaged equity cannot be repaired.
- The code before this workstream did not read completion evidence for bar-native runs. It dropped later events and rebuilt the window (`before/R/derived-state.R:44-46,84-90`), so this is a regression.
- It breaks LDG-3371's rule to preserve "later executed fills outside that prefix", and `contracts.md:3411-3412`.

**Why the tests missed it**
- The only carry reconstruction test uses declared sessions, and its one fill lands inside the last window (`test-walk-forward-fold-lifecycle.R:436-512`).
- `handoff.R` recovers only `bars`, `sessions` and `short`, never a walk-forward window.

**Correction**
- Give the bar-native calendar the run's recorded final execution instant, checked as the next bar in the proven source. Do not relax the validator.
- Add a witness on each clock with a trade on a non-last window's final decision. Cover equal, absent and partial equity, and check that the later fill stays in the ledger.
- The bar-native fixture at `test-walk-forward-fold-lifecycle.R:534-569` needs only a day-7 target change.

#### F2. Medium, required: an interrupted recovery returns as if it finished
- `ledgr_state_reconstruct()` returns the value of a bare `DBI::dbWithTransaction()` (`R/public-api.R:219-230`).
- The package's own sink records that this call "rolls back on an interrupt but then returns normally", and it re-raises for that reason (`R/output-handler.R:90-108`).
- The transaction now spans the full hash and replay, not just the delete and append, so an interrupt is much more likely to land inside it.

**Consequence:** stored rows stay safe, but Ctrl-C yields no error and no valid state. A script would continue with the curve unrepaired.

**Correction:** re-raise after rollback, ideally by sharing the sink's wrapper. Test an interrupt between delete and append, checking the condition, the rows after reconnect and the released alias. The test titled "rolls back an interrupted replacement" raises only an error (`test-state-reconstruction.R:226-253`).

#### F3. Low, required: source records still call the landed amendments pending
- LDG-3372 requires the four amendments and pending notices to be reconciled.
- Four notices still say "pending WS11": `rfc_snapshot_verification_policy_v0_2_2_synthesis.md:126,156,173` and `rfc_snapshot_hash_rule_5_v0_2_3_amendment.md:248`. The amendment's header also says so at line 5.

**Correction:** mark each as implemented by Cut 51 and link the contract group. Leave the historical text unchanged.

#### F4. Low, optional: the tracked rendered article is stale
`vignettes/experiment-store.md:453-475` still describes recovery as "low-level inspection". It omits the warning that recovery can replace stored equity, and the sharing section. Re-render it, or record who will.

### What holds up

| Area | Result |
| --- | --- |
| Transaction boundary | Caller state is checked before the store markers, without a trial `BEGIN`. The record is re-read inside the transaction (`R/public-api.R:207-229`). |
| Proof and rows | The full hash is forced, and proof and reads use the same source catalogue (`R/snapshot-source.R:203-207`, `R/snapshot-verification.R:119-166`). |
| Catalogue | Relations are qualified, aliases are owned, and the split, embedded and shadow-view cases are tested. |
| Exact equality | Instants and values are compared without tolerance. Summation follows the fold's run order (`R/derived-state.R:117-165`, `R/fold-loop.R:385-387`). |
| Refusals | Five embedded and three external faults are each crossed with three destinations and rechecked after reconnect. These crosses are bar-native only. |
| Ledger authority | The coherent edit from 1001 to 1002 is kept and documented as a limit. |
| Contracts | The reconstruction notice is gone and the bridge names all eight groups. I read the identity, trust and reconstruction text in full and sampled the others. |

### The seven shapes

1. **One-row frame per element, bound at the end.** Removed; one typed projection replaces it.
2. **Full-table subset inside a loop over ids.** None. Events are split by instrument once.
3. **Per-element parsing or formatting where a vectorised call exists.** Removed.
4. **Per-row JSON on repetitive strings.** None. One config is decoded twice per call, which the recheck needs.
5. **Work computed and discarded, or recomputed on every call.** The fresh proof is required, and equal rows are not rewritten.
6. **Quadratic validators.** None added.
7. **Scalar writes into an environment-held vector.** None.

### Evidence

**My own runs.** I ran the supplied command twice, and both passed.
- **Recovery:** four hashes, no writes on equality and one repair. It returned 1001 although another connection had committed a close of 42.
- **Handoff:** all eight moves passed with zero hits on the old path.
- **Timing, populated copies:** inspection took 5.36–6.27 s. Three recoveries together took 0.28–0.38 s.
- **Timing, bare copies:** inspection took 0.41–0.58 s.

**Reported only.** I read the logs but did not rerun these:
- The pre-cut comparison. `reproduce.R` passes no baseline library, so my runs did not repeat it.
- 1,005 topic expectations, 57 debug comparisons and 328 census entries.
- The pre-cut failure, where equal rows were rewritten and 1031 was persisted (`topic-smoke.log`).

**Are the inputs right?** Mostly. Literal prices, a valid same-ID decoy store and positive path controls make the move test convincing. The gap is the boundary-fill window, on both clocks.

**Limits**
- The runs used one Windows host and tiny fixtures, so the timings say nothing about scale.
- I did not verify the diff's checksum.
- Package checks, the helper repeat, teaching and the second machine remain with their owners.

A focused re-review of F1–F3 is enough. Rerun the reconstruction and walk-forward topics on the corrected install.

## Disposition

The first review covered diff 315e7a05 against accepted workstream 83.
The new tests reproduced both defects against that installation. The
bar-native window refused the real next-bar execution and the split
append interrupt failed to reach the caller.

F1. Recovery builds the bar-native clock through the recorded continuation
from the proved source. Both clocks use the runner's calendar checks.
The mark query and replay still end at the valued prefix. The new
walk-forward test checks both clocks with a day-seven decision and a
day-eight fill at 18, equal, absent and partial equity, an unchanged
fill and 982 carried into the next window.

F2. Recovery and the durable sink now share the transaction helper that
preserves the first error and re-raises interrupts after rollback.
The split-store test interrupts append, checks that the original aliases
survive and verifies the unchanged projection after reconnect.

F3. The four notices and their header summaries now point to the
receiving contracts and Cut 51. The original decision text remains.

F4. Regenerated the tracked Markdown with Quarto's GFM writer against the
corrected installation. The article includes the write warning and
closed-file example.
