# Cut 51 review, round 1 (revision 1)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-21.
Authority: the maintainer accepted the Codex-drafted
brief and independent response together under [the brief rule](../rfc_cycle.md#briefs).
See [Cut 51](tickets.yml) for the current draft. No implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: CHANGES_REQUIRED

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Brief drafted by Codex for the maintainer, who requests fresh Claude CLI review and iteration.

Review ledgr v0.3.0 Cut 51 revision 1, release/v0.3.0 at fcf2cab1 in C:/Users/maxth/Documents/GitHub/ledgr. Uncommitted inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (b0dacfed, lines 10728-10852, 11850-11870, 22429-22682) and sibling README.md (6eaeed47). Read AGENTS.md, inst/design/rfc_cycle.md, the accepted RFC inst/design/rfc/rfc_snapshot_portability_v0_2_3_synthesis.md, relevant plan, contracts and probes. Check code and tests independently.
Type 1: Are these the right inputs and does every accepted requirement have an owner and a detecting gate? Respect the NEEDS_TYPE_2 stop rule.
Type 2: Challenge the scope, grouping, sequencing and review points. Assess the proposed Section 8 choices, including public behaviour, recovery and evidence. What would fail in practice? The maintainer owns acceptance.
Use only read-only file and search tools in this repo. No shell, edits, implementation, delegation, commit or push. Return the Markdown review with a single overall verdict, findings by mode and severity, actionable reasons, file:line evidence and verification limits. Do not write a file.

## Independent review

**Verdict: CHANGES_REQUIRED.** The direction, workstream order and most proposed choices are sound. F1, F2 and F6 are gaps that would otherwise surface as maintainer decisions during implementation. All fixes are edits to the cut text, so a focused re-review is enough.

This verdict stays provisional until the maintainer accepts the Codex-drafted framing.

### Type 1: inputs, owners and detecting gates

**The inputs are the right ones.**
- I checked the cut's main source citations against `R/` and they hold.
- G1–G5, all thirteen witnesses, the eight receiving contract groups and the four amendments have owners.
- I found no defect in the accepted design, so `NEEDS_TYPE_2` is not triggered. The open points below concern the cut, or the Section 8 choices this brief sends to Type 2.

#### F1. Blocking: the paired resource gate is left undecided
- The cut plans no change to preparation "algorithms" and applies the gate "if triggered" (`tickets.yml:10843-10846`).
- The contract covers any "change to causal-history preparation" (`contracts.md:3791`), with no exemption for small changes.
- The RFC makes qualified relations mandatory, and preparation reads `snapshot_bars` unqualified (`R/history-prepare.R:29-34`, `R/precompute-features.R:483-495`). Those statements must change.
- The gate runs on the private Sharadar workload. No ticket owns it, and the candidate arm would need a schema-130 store.
- Planning rule 11 requires this to be settled before acceptance.

**Fix:** record one maintainer decision now.
- Either the gate does not apply because only relation names change, with batches, columns and allocation unchanged.
- Or name the owner, the host and the point where it runs.

I recommend the first option, with a check of the final diff at the workstream 82 close.

#### F2. Blocking: `ledgr_run_compare()` has no owner
- Neither the RFC table nor the cut names it, yet the cut changes it.
- It takes `snapshot_hash` from the shared fetch that LDG-3368 rewrites (`R/run-store.R:138-149,735-743`). It also uses the valuation projection being replaced (`R/run-store.R:786`).
- After the change, a run bound to a different root is ranked beside healthy runs with no warning. The only trace is a hash column outside the curated print (`R/run-store.R:811-815`).

**Fix:** add it to LDG-3368. I recommend refusing with `ledgr_run_snapshot_mismatch` and naming the run, for explicit and default selection alike. The researcher can then pass the healthy IDs. Silent exclusion would need a new disclosure.

#### F3. Medium: a known contract violation is missing from the baseline
- A repeated `INCOMPLETE` run reaches the snapshot guard before its early return (`R/backtest-runner.R:419-430,487-495`).
- A failure there calls `abort_run()`, which sets `FAILED` with no status condition (`R/output-handler.R:109-115,528-536`).
- The contract says `INCOMPLETE` rows never change (`contracts.md:1889`).
- Public runs verify during preparation first, so the clearest route is a split run whose source is absent.

**Fix:** name this site in LDG-3367 and show the old failure. The acceptance text already requires the right result.

#### F4. Medium: nothing detects an incomplete qualification
- A simple search finds 199 table references across 45 files in `R/`. Appends also use bare names (`R/rng.R:238`).
- The planned shadow tests sample a few names, so a missed relation would pass.

**Fix:** in LDG-3366, take every table name from the current schema and create a misleading temporary object for each. Do this on a caller-supplied connection and on a split run, then require unchanged answers. For the remaining ledgr-owned connections, a recorded one-off inventory at close is enough.

#### F5. Low: an obsolete condition is not retired
`LEDGR_SNAPSHOT_SOURCE_ERROR` (`R/run-snapshot.R:11-19`) is replaced by the new class. Say so in LDG-3367, so that two names do not survive.

### Type 2: scope, grouping and proposed choices

#### F6. Blocking: the refusal rules do not cover the cases that will occur
The cut says a non-store "retains" `ledgr_store_rebuild_required`. That holds for a DuckDB file without markers. From the code, a file that is not DuckDB should fail at `ATTACH` with a raw error (`R/snapshot-source.R:48`). So should a valid file that is locked or already open in the session, and the split test releases its handle for that reason (`test-result-reads-and-explanations.R:218`). An absent snapshot ID is also unassigned.

**Fix:** state the order explicitly. I suggest:

| Observation | Condition |
| --- | --- |
| Path missing, or file exists but cannot be opened | `ledgr_snapshot_source_unavailable`, with a message separating the two |
| Not a DuckDB database, or no current marker | `ledgr_store_rebuild_required` |
| Snapshot ID absent, or root differs from the record | `ledgr_run_snapshot_mismatch` |
| Header not sealed, or unsupported hash rule | Existing specific class |
| Root agrees but rows do not hash to it | `LEDGR_SNAPSHOT_CORRUPTED` |

If DuckDB gives no reliable way to separate "not a database" from "locked", put both under unavailable. Do not match message text.

#### F7. Medium: LDG-3366 is too large and overlaps later tickets
- It carries the format change, registration, the resolver, qualification and proof authority as one evidence record.
- Removing the stored paths also breaks code owned by later tickets. Recovery aborts without `cfg$db_path` (`R/derived-state.R:35-38`). An external run would silently resolve to its own store (`R/snapshot-source.R:14-21`).

**Fix:**
- Split it inside workstream 82. The first ticket covers the projection gate, DDL and stored record. The second covers the resolver, qualification and proof key.
- State that workstream 82 moves reader and recovery callers across mechanically. Workstreams 83 and 84 then change dependencies and policy.
- Run the full debug suite once at the workstream 82 close. It took 832 s on Windows in Cut 50 (`tickets.yml:10702`), and every later review rests on this layer.

Keep three serial workstreams in one cut. The review points are sensible.

#### F8. Medium: some required evidence conflicts with the test rules
- The cut asks to count proofs and fold entries, observe the write boundary and instrument path access. It also sends evidence to the plain topics (`tickets.yml:10836`).
- Those rules forbid statement probes and general observers (`tests/README.md:59-64`). The split test records that such counters were already rejected (`test-result-reads-and-explanations.R:202-204`).

**Fix:** put counting and instrumentation in a one-off probe under `dev/`, with its positive control. Keep behavioural witnesses in the suite. For example, a damaged copy refuses after the original is verified, and stored row IDs are unchanged when recovery finds equality.

#### F9. Medium: field placement breaks an existing assertion
- A test requires `schedule_evidence_invalid` to sit immediately before `completion_evidence_available` (`test-persistence-run-discovery.R:157-158`). The proposed columns go between them.

**Fix:** insert the two fields before `schedule_evidence_invalid`. That satisfies the RFC and leaves the test alone.
- Also state that the info print shows them with the snapshot identity, after completion, as the contract requires (`contracts.md:2028-2029`).

#### F10. Low: clarifications worth one line each
- **Hash rule marker.** A `DONE` run currently reopens over an unsupported marker (`test-result-reads-and-explanations.R:170-179`). Say that local agreement covers ID, root and sealed status only.
- **Swallowed refusals.** `summary()` turns any warmup error into a missing section (`R/backtest-results.R:917-920`). LDG-3369 should let the named refusals through.
- **Coverage failures.** A new ID that fails the runner's universe or window checks is recorded as `FAILED` today (`R/run-snapshot.R:47-90`). Say this is unchanged.
- **Caller transactions.** Check for one before the store gate reads (`R/public-api.R:199`), and cover an already aborted transaction. The existing helper is suitable (`R/diagnostic-decoder.R:80-90`). Do not detect one by attempting `dbBegin()`, which may disturb the caller.
- **Read-only locations.** Files open read-write (`R/public-api.R:19`). A recipient using a read-only share may fail to open one, so test it or document copying to a writable folder.

### Section 8 choices

| Item | Assessment |
| --- | --- |
| 1. Names and three-state flag | Accept. `NA` for unchecked external evidence is honest. Fix placement (F9). |
| 2. Two new classes | Accept, once the order is complete (F6). |
| 3. One recovery transaction | Accept. It addresses the proof-and-read mismatch, and refusing caller transactions is right. |
| 4. No row after failed proof | Accept, with the coverage clarification. |
| 5. Delete the null-substrate branch | Accept. The only production caller supplies a substrate (`R/walk-forward.R:203-216`). |
| 6. Separate format bumps | Accept. |
| 7. Workstreams and review points | Accept the three workstreams. Split LDG-3366 (F7). |

### Verification limits

- This was a read-only inspection. I ran no code, tests, probes or Git commands.
- I did not confirm the quoted commit and file hashes, the 872 expectations, the 57 matched outputs or the W1–W13 results.
- My statements about `ATTACH` errors, locking and read-only files come from the code and general DuckDB behaviour. Test them before fixing the F6 table.
- The 199-reference count comes from one search pattern and is approximate.
- I did not inspect private data or the registered H1 workload.

## Revision 2 disposition by Codex

- F1. Retain the contract gate. LDG-3368 names the host and protocol.
  Qualifying preparation reads changes the queries. No exception assumed.
- F2. LDG-3369 covers selected comparisons, with a named refusal and
  unchanged status, order, archive and reporting rules.
- F3, F5 and F10. The unchanged build reproduced the terminal downgrade.
  See Cut 51's revision 2 checks. LDG-3368 protects the terminal record
  and preserves post-registration failures. LDG-3370 keeps durable reads
  independent and propagates warmup errors. LDG-3371 covers both caller
  transaction states. LDG-3372 teaches the writable-copy requirement.
- F4, F7 and F8. Split the first ticket into LDG-3366 and LDG-3367.
  Subsequent draft tickets advance by one. Keep the three reviews. Cover
  the catalogue and owned queries. Instrument only outside the suite.
- F6. Ambiguous attachment failures have identical error metadata in
  the Windows control. Keep the accepted non-store refusal when the file
  can be shown to be invalid. A readable negative header check can
  distinguish plain text from a locked file. See DuckDB's
  [header check](https://github.com/duckdb/duckdb/blob/main/src/storage/single_file_block_manager.cpp)
  and the local observations in revision_2_checks. No proof derives from
  that check. Reject indeterminate access as unavailable.
- F9. Preserve the tested schedule/completion adjacency and info print
  order. The new list fields go immediately before the schedule flag.
