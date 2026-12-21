# Cut 50 review, round 2 (revision 2)

Role: record, independent focused ticket-cut re-review.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). The review below
records the assessment at the time. See [Cut 50](tickets.yml) for the
maintainer's H10 decision and revision 2 acceptance.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS

## Brief supplied to the reviewer

Mode: Type 1 focused ticket-cut re-review. Brief drafted by Codex for the maintainer, who requested fresh Claude CLI review and iteration.

Does ledgr v0.3.0 Cut 50 revision 2 resolve F1-F6 in cut_review_50.md? Are the inputs right, how do you know independently, and has the revision introduced any new defect? Limit scope to the corrections and their interactions. Apply the NEEDS_TYPE_2 stop rule for design concerns. The maintainer owns the pending H10 and cut decisions.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0 at 0d8fd659. Read AGENTS.md, inst/design/rfc_cycle.md and the uncommitted inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (1231922d, lines 10414-10610, 11593-11599, 22026-22120), sibling README.md (0b10d7cb) and cut_review_50.md (b7c50b6e). Verify against the relevant plan, contracts, code and records. C:/Users/maxth/AppData/Local/Temp/ledgr49-mxwft85z/h10 holds draft1.diff, draft2.diff and scratch R probes and logs including plain50, checkA, pin50c and pin50d. Ignore unrelated files.

Read-only file and search tools only. Use absolute paths. No shell, edits, implementation, delegation, commit or push. Return one overall verdict, a concise disposition per finding, file:line evidence and verification limits. If there are findings, return the Markdown review with severity and actionable reasons. Do not write a file.

## Independent review

**Verdict: PASS.** F1-F6 are resolved, the inputs are right, and I found no new defect in the proposed fix. There is one low, non-blocking note (N1) on the reference inventory. `NEEDS_TYPE_2` is not triggered.

This verdict covers only the corrections. The H10 booking decision, keeping identity rule 7 and accepting the cut remain with the maintainer. Codex drafted the brief, so the review is provisional until the maintainer accepts it (`rfc_cycle.md:356-360`).

### Disposition of F1-F6

| Finding | Status | Evidence |
| --- | --- | --- |
| **F1** reach of the defect | Resolved | The opening, diagnosis and impact text now cover on-time credits, several parents and both clocks (`tickets.yml:10424`, `10540-10541`, `10558-10560`). Case D is recorded (`10491-10505`) and required (`22056-22059`). |
| **F2** release references | Resolved, see N1 | The inventory is at `10506-10521`. LDG-3365 hands unresolved coverage and differences to integrated verification (`22114-22120`), matching `macro_plan.md:2846-2851`. |
| **F3** identity reason | Resolved | The text gives the Cut 44 contrast, says rule 7 is unpublished, and states the shared-`config_hash` cost (`10566-10573`). This matches `contracts.md:820-832`. |
| **F4** impact wording | Resolved | The accuracy claim is gone (`10561-10562`), and the carried-opening statement is now conditional (`10562-10565`). NEWS must mention last digits and later trades (`22079-22081`). |
| **F5** terminal recovery | Resolved | Cited at `10542-10543`; confirmed at `R/run-finalize.R:170-189`. |
| **F6** resource gate | Resolved | The gate is declared not applicable, with a reason (`22110-22113`). That fits `contracts.md:3771-3783`: the scan result is a temporary vector for one pulse. |

### How I checked the inputs

- **Defect:** `R/corporate-action-settlement.R:514` still adds one batch sum after publishing separate ordered rows. Replay, fills and dispositions use the ordered scan (`R/accounting-replay.R:489`, `R/fold-loop.R:668`, `R/terminal-outcomes.R:181`).
- **Case D, by hand:** in units of 2^-43 above 1000, both addition orders end in …663 and the batch sum ends in …662. Adding 30 of holdings gives two different equity values. This matches `plain50.log` on both clocks, so D's expected value does not depend on fact order.
- **Case C, by hand:** the forward result is one unit of 2^-42 above both the reverse and batch results. The threshold 1024.07 equals the lower value. The draft is right that only C detects a reversed scan. The recorder's corrections to round 1 are also right.
- **Case A:** `checkA.log` shows exact cash and equity rebuilds for the continuous run and both windows.
- **"A carried opening already uses replay":** true. `R/walk-forward.R:1199` can read stored live equity, but only when there is no prepared history (`:807-816`). `ledgr_walk_forward()` always prepares it before that point.
- **Inventory counts:** `pin50c.log` supports 236 verified hashes, 176 ledgers, 29 cash rows and two groups with several credits. `pin50d.log` shows both addition methods agree for those two groups. The terminal fixture supplies only sessions and lifetimes (`terminal_release.R:98-101`).

### Finding

**N1 (low, non-blocking): the inventory misses some sweep references.**

- `pin50c.R:24` reads only `ledger_events`. The pinned sweeps store their events as `memory_events` (`oracle_tables.csv:387`, for example), so those tables were not inspected.
- Some sweep cases post several credits on one pulse and then fail, leaving an empty event table. Examples are `s4_capacity_fill` and `s4_wrap_plan_p1_eq` (`loop_workloads_slice4.R:300-303`, `1191-1194`). Scanning event tables alone would never show them.
- **No result changes.** Each of those credits is exactly 5 on 10,000 of cash, so both addition methods agree. The successful dividend sweeps I found have one credit per candidate.
- The draft already says it cannot clear paths without ledgers, and LDG-3365 routes unresolved coverage. That is why this does not block acceptance.
- *Suggested text for `reference_inventory`:* "Sweep `memory_events` were not scanned. The multi-credit sweep witnesses in `loop_workloads_slice4.R` use exact credits of 5, so both reductions agree."

### Interactions between the corrections

- D adds an ordinary `ledgr_run()` test within LDG-3364's existing topics. It needs no new harness and does not change the grouping.
- LDG-3364 leaves the suite red by design, and the draft now forbids pushing it in that state (`10584`).
- "No oracle refresh" is consistent with the later integrated gate, which owns any differences.
- The packet README matches the draft and correctly shows both decisions as pending (`README.md:47-53`).

### Verification limits

- I used read-only file and search tools. I ran no R code, tests or Git commands.
- I did not confirm the blob hashes, or that the probed install matches `b425098d` and the current sources.
- I did not open the binary pin records. N1 rests on their manifest and the workload definitions.
- The private v0.2.2 reference was not inspected and remains open for the integrated gate.

## Recorder's follow-up on N1

After the verdict, Codex ran Rscript --vanilla mem50.R in scratch on
the same Windows R 4.6.1 host and checked the pin manifest at base
0d8fd659. All 236 file hashes matched. For each of the 235 gate
records, count source corporate_action_cash by path, run_id and stored
UTC timestamp in memory_events. All four selected rows were counted,
with no group larger than one. The manifest confirms 68 tables, 24
populated and 44 empty. All populated tables have a source field.
The two named failure cases have empty tables. Their inputs, not the
empty output, establish the exact credit arithmetic. Cut 50 now records
this limit and retains the integrated verification requirement.
The round 1 status header was standardized to under review after this
verdict. Its brief and independent response are unchanged.
