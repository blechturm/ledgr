# Cut 51 focused re-review, round 2 (revision 2)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-21.
Authority: the maintainer accepted the Codex-drafted
brief and independent response together under [the brief rule](../rfc_cycle.md#briefs).
See [Cut 51](tickets.yml) for the current draft. No implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Type 1 focused ticket-cut re-review, then Type 2 for the revised choices. Brief drafted by Codex for the maintainer, who requested fresh Claude CLI review and iteration.

In C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0 at fcf2cab1, review Cut 51 revision 2 in inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (395fd22f, lines 10728-10914, 11912-11932, 22491-22796), sibling README.md (802f5dc0) and cut_review_51.md (02dd36d7). Read AGENTS.md, inst/design/rfc_cycle.md, the accepted snapshot portability synthesis revision 2 and relevant contracts, code and tests.
Are the inputs independently right, are F1-F10 resolved, and has the revision introduced any new blocking defect? Respect the NEEDS_TYPE_2 stop rule. Challenge the revised choices and review points in Type 2. Scope is draft quality, not implementation acceptance.
Use only read-only file and search tools inside this repo. No shell, edits, implementation, delegation, commit or push. Return a concise Markdown review with a single verdict, file:line evidence for findings by mode and severity, and verification limits. Do not write a file.

## Independent review

**Verdict: PASS_AFTER_PATCHES.** The inputs are right, F1-F10 are resolved in substance, and I found no new blocking defect. Three medium points need short edits to the cut text before acceptance (N1-N3). `NEEDS_TYPE_2` is not triggered.

This verdict is provisional until the maintainer accepts the Codex-drafted brief together with this response (`rfc_cycle.md:356-359`).

### Type 1: inputs and F1-F10

**The inputs hold independently.** I compared the cut's main citations with the code:
- **Terminal downgrade:** it is real. An `INCOMPLETE` repeat reaches the snapshot guard (`R/backtest-runner.R:419-430`) before its return (`:487-495`). `abort_run()` then writes `FAILED` and telemetry (`R/output-handler.R:532-535`).
- **Preparation reads:** both use the unqualified name `snapshot_bars` (`R/history-prepare.R:29-34`, `R/precompute-features.R:483-495`).
- **Identity:** removing both stored paths leaves the identity payload unchanged (`R/config-hash.R:30,35`).

| Finding | Result |
| --- | --- |
| F1 | Resolved. LDG-3368 owns the gate, and the five limits match `contracts.md:3791-3803`. N3 covers the read-side record. |
| F2 | Resolved in LDG-3369. |
| F3, F5 | Resolved. The failure is reproduced, its reversal is required and the old condition is retired. |
| F4 | Resolved by the schema-wide shadow test and the relation inventory. |
| F6 | Resolved for the listed cases. N2 is a remaining attachment case. |
| F7 | Resolved by the split. It introduced one overlap (N1). |
| F8 | Resolved. Counting and instrumentation move to a one-off probe. |
| F9 | Resolved. The placement keeps the adjacency asserted at `test-persistence-run-discovery.R:157-158`. |
| F10 | Resolved. All five clarifications are present. |

#### N1. Medium: LDG-3367 requires work assigned to LDG-3370
- LDG-3367 must attach external sources "only for dependent work" and leave no binding on a handle (`tickets.yml:22553-22555`).
- Every split-handle read attaches eagerly today, and the attachment stays on the connection (`R/backtest-handle.R:186-199`).
- Removing that is LDG-3370's scope, in the next workstream (`tickets.yml:22678-22679`).
- Read literally, workstream 82 cannot close without workstream 83's change.

**Fix:** let LDG-3367 own fresh aliases, qualification and release on exit. State that a split reader may still attach for each operation until LDG-3370 removes the unnecessary attachments.

#### N2. Medium: one attachment failure has no assigned refusal
- The rules classify only "ambiguous attachment IO failure" (`tickets.yml:10843`).
- From general DuckDB behaviour, attaching a file already attached to that instance under another alias fails with a different error type. I have not tested this on 2.0.1.
- A caller who attached the source, or a nested ledgr operation, could trigger it. The planned test covers a colliding alias, not the same file under another name (`tickets.yml:22556-22558`).

**Fix:**
- Run that control now, as planning rule 11 requires (`macro_plan.md:245-249`).
- Reuse the outer binding for nested work.
- Give any other attachment failure `ledgr_snapshot_source_unavailable`, without claiming the file is locked, and leave the caller's attachment intact.

#### N3. Medium: the read-side resource record will be out of date
- The contract requires the read peaks of diagnostics and explanations (`contracts.md:3809-3813`).
- LDG-3368 records them (`tickets.yml:22627-22628`). LDG-3370 then changes when those same readers attach and prove the snapshot.
- The general "rerun affected checks" line (`tickets.yml:10908`) has no owner in workstream 83.

**Fix:** add the two read-side measurements to LDG-3370. The full H1 gate need not be repeated unless preparation, transport or fold memory changes.

#### N4. Low: three wording gaps
- **Conflict class.** A repeat with the same root but a different snapshot ID fits both rules at `tickets.yml:10835-10838`. Today it raises `ledgr_run_hash_mismatch` (`R/run-registration.R:135-137`), because the ID is outside the config hash. Keep that class for request conflicts, and use the new one for disagreement within stored evidence or a read handle.
- **Knowledge refusal.** LDG-3368 protects a new ID, but does not cover an existing unfinished row. The contract requires refusal before any side effect (`contracts.md:1495-1498`). Say that the row stays unchanged.
- **"W1 inputs"** (`tickets.yml:10898`). In this cut W1 also names a portability witness. Say "Sharadar build W1".

### Type 2: revised choices and review points

| Choice | Assessment |
| --- | --- |
| Keep the full H1 gate | Accept. My earlier exemption was cheaper, but the contract has no small-change exception and the queries do change. |
| Refuse comparison on a known mismatch | Accept for default and explicit selection. Silent omission would change the ranking. See N5. |
| Three-state discovery flag | Accept. See N5 for unreadable configs. |
| File-signature check | Accept as limited. It only rejects a file, and every attached store still passes the normal gate. |
| One recovery transaction | Accept. Refusing active and aborted caller transactions is right. |
| Schema and projection gate | Accept. Checking projections before fixing the DDL avoids a second format bump. |
| Three serial workstreams | Accept, with the N1 correction. The review points come before dependent work. |

#### N5. Low: two public details
- **Unreadable config.** `NA` should mean only "consistent external evidence, not checked". The cut does not say what a missing or malformed stored config yields, and one current list helper tolerates it (`R/run-store.R:286-295`). If listing reaches such a row, report `TRUE`.
- **Comparison message.** Name every selected mismatched run, not just the first. Otherwise a default comparison with several bad runs fails one run at a time.

### Before acceptance

Apply N1-N3, and N4-N5 in the same edit. These are text corrections plus one small DuckDB control. A check of the resulting diff is enough, unless that control contradicts the proposed refusal.

### Verification limits

- I used read-only file and search tools inside this repository. I ran no code, tests, probes or Git commands.
- I did not confirm the commit or file hashes, the 872 expectations, the 57 matched outputs, the W1-W13 results or the revision 2 DuckDB controls.
- I did not inspect ledgr-research, so the H1 protocol, its checker and the reported `H1_GATE_PASS` are unverified.
- I checked citations selectively, not every line reference in the cut.
- This review covers draft quality only and does not accept any implementation.

## Revision 3 disposition by Codex

- N1. LDG-3367 owns qualification and cleanup. LDG-3370 removes eager
  attachment on independent reads.
- N2. DuckDB 2.0.1 accepted two read-only aliases on this host. A
  read-write first attachment produced the predicted conflict. The caller
  retained its data in both controls. See revision_3_check and refusal_order.
- N3. LDG-3370 refreshes both read peaks after the dependency changes.
- N4. Preserve request-conflict precedence and the side-effect-free
  knowledge refusal. Distinguish the Sharadar build from witness W1.
- N5. Flag unreadable config where a row can be listed and report all
  selected mismatches in a comparison refusal.
