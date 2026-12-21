# Workstream 81 close review, round 1

Role: record, independent workstream close review.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs), including the
N1 evidence follow-up. [Cut 50](tickets.yml) closed on 2026-12-21.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS

## Brief supplied to the reviewer

Mode: Type 1 independent workstream 81 close review. Brief drafted by Codex for the maintainer, who requested the usual independent Claude CLI review rounds.

Does ledgr v0.3.0 Cut 50 implement the accepted revision 2 and H10 decision faithfully? Are the inputs right, how do you know independently, and does the evidence establish the workstream's claim? Apply the standing NEEDS_TYPE_2 stop rule for design concerns.

Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts, macro plan and both accepted cut reviews. Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0, uncommitted changes against 0d8fd659. Review inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (db3e138b, lines 10414-10707, 11690-11696, 22123-22254), its README.md and the actual code, tests, teaching and release evidence. Include the standing seven-shape and end-to-end timing review. C:/Users/maxth/AppData/Local/Temp/ledgr50-0d8fd659-92791603-final contains candidate.diff, scratch probes and final verification logs. The initial base run predates the final build and is summarized in the packet.

Use read-only file and search tools and absolute paths. No shell, edits, implementation, delegation, commit or push. Return one overall verdict and concise Markdown with verification limits, independent evidence and file:line support. For any findings state severity, consequence and actionable correction. Do not write a file.

## Independent review

**Verdict: PASS.** Cut 50 implements revision 2 and the H10 decision faithfully, and the inputs are right. The evidence supports the claim that live settlement, reconstruction and continuous carry agree exactly on cash. I have one low, non-blocking evidence finding (N1). `NEEDS_TYPE_2` is not triggered. Codex drafted the brief, so this verdict is provisional until the maintainer accepts brief and response together (`rfc_cycle.md:356-360`).

### Implementation

- **Scope:** the only production change is `R/corporate-action-settlement.R:514-515`. It replaces the batch sum with `ledgr_cash_scan()`, starting from incoming cash.
- **Order:** the scanned `cash_delta` vector is the one published at `:502`, with ascending `event_seq` from `:493`. Each credit is therefore added once, in ledger order.
- **Refusals:** the empty, zero-quantity and policy-refusal exits come before the change (`:469-485`). The non-finite check runs at append (`:513`, `R/fold-facts.R:90-100`), before cash moves, so its class and stage are unchanged. Run and sweep overflow tests remain at `test-fold-accounting.R:799-821`.
- **Consistency:** replay, fills and dispositions use the same scan (`R/accounting-replay.R:489`, `R/fold-loop.R:668`, `R/terminal-outcomes.R:181`). The batch sums still in the fold and rebuild feed reconciliation checks or the derived `cash_before`, not booked cash.
- **Paths:** runs and sweeps build the same plan (`R/backtest-runner.R:685`, `R/sweep.R:1749`) and post through one call (`R/fold-facts.R:143`). There is no new execution branch.
- **Decision limits:** the handover code, identity rule 7 and schema are untouched. `contracts.md:372-374` clarifies the existing rule. `NEWS.md:3-9` warns about last digits and later trades without claiming better accuracy.

### Are the inputs right?

I recomputed the arithmetic by hand instead of relying on the logs.

| Case | Ordered result | Batch result | What it shows |
| --- | --- | --- | --- |
| B and D, in 2^-43 above 1000 | 2,638,827,906,663 | …662 | `1000.3` equals the batch value, so `cash > 1000.3` separates the two |
| C, in 2^-42 above 1024 | 307,863,255,778 | …777 | Reversed order also gives …777, so C catches a reversed scan |

- **C** depends on a tie that rounds to even. The Windows and Linux suites both pass it.
- **D** gives the same ordered result in either order, so it does not depend on fact order.
- **A** follows from two shares sold at 16 and one credit of 1: cash 1032, then 1033.
- **B's ending** is one share bought at 20 and two held at 21: cash 980.30000000000007 and equity 1022.3000000000001.

### Does the evidence establish the claim?

- **The tests can fail.** On the base, A passes 18 checks, while B, C and D fail 18, 1 and 8 (`base-final.log:71-75`). The day 8 cash error comes first, then the missed day 10 target and day 11 buy.
- **The candidate passes.** All 81 assertions pass with debug off and on.
- **Expected values are independent.** They are literals or plain R arithmetic (`test-walk-forward-fold-lifecycle.R:430-431,461-469,526-529`).
- **Recovery is tested properly.** Original rows are saved and reopened before the rebuild replaces them (`:503-511`).
- **The entitlement controls hold.** A pins the bound quantity, original clock, late flag and single credit (`:416-428`). A buyer at the entitlement day's open earns nothing on those shares (`test-persistence-fold-evidence.R:470-491`).
- **Suite totals reconcile.** Cut 48 recorded 9,008 passes on Windows and 9,007 on Linux (`tickets.yml:10004-10010`). Adding 81 gives today's 9,089 and 9,088. Both checks report `Status: OK`.
- **Reference handoff is honest.** The packet keeps the dense, pin, private and terminal comparisons open for the integrated gate. That matches `macro_plan.md:2846-2851`.
- **Teaching is unaffected.** `corporate-action-cash.qmd` shows one distribution. My search of the vignettes found no example that sums credits in a batch.

### Seven shapes and timing

| Shape | Result |
| --- | --- |
| 1. One-row frames | None. P1 still builds one typed batch |
| 2. Table subsets in a loop | None |
| 3. Per-element parsing | None added |
| 4. Per-row JSON | None |
| 5. Discarded or repeated work | Only the last prefix is used. The temporary vector has one double per credit on that pulse |
| 6. Quadratic validators | None |
| 7. Environment-held writes | The scan fills a local vector |

The scalar loop has a stated reason: `cumsum()` can round differently (`R/lot-accounting.R:231-234`). The three-case script took 21.36 s on the base and 20.98 s on the candidate, both with debug on, and 20.81 s with debug off. Other checks were running, so the packet rightly makes no performance claim. The H1 resource gate does not apply (`contracts.md:3774-3785`).

### Finding

**N1 (low, non-blocking): one output-change statement goes further than its retained log.**

- **Evidence:** `tickets.yml:10662-10663` says window 2 changed only equity data and "the cash fields in reconciliation details". `diff.R:16-19` compares whole components, and `diff.log:10,18` reports only `equity,diag`.
- **Consequence:** the log does not show which diagnostic fields changed. The statement is plausible, because window 2 has no trade and P5 records cash there (`R/fold-loop.R:734-743`). The correctness claim does not depend on it.
- **Correction:** record a field-level comparison of the saved base and candidate results, or say "equity and diagnostics changed". No code, test or re-review is needed.

**At closure:** `macro_plan.md:301` and `:772-787` still list H10 as open work. That is correct until the cut closes, then both need a pointer to Cut 50.

### Verification limits

- I used read-only file and search tools and ran no R code, tests or Git commands.
- The blob IDs in `candidate.diff` match the packet, and its changes match the files I read. I did not recompute any hashes, including the archive's.
- I did not independently tie the base install to `b425098d`. Its failures do show the old behaviour.
- I did not open the binary `.rds` results, and I did not inspect the private v0.2.2 reference.

## Recorder's follow-up on N1

Codex ran `Rscript --vanilla details.R` against the saved
`base-native.rds` and `candidate-on.rds` in the verification directory.
For B and C, the second window's equity table changed in `equity`,
`cash` and `running_max`. The only diagnostic column that changed was
`detail_json`, on rows 5 and 7 (the January 8 and 9 reconciliations).
Comparing the parsed objects showed the same three changes in both rows.

| Case | Fields | Base | Candidate |
| --- | --- | ---: | ---: |
| B | `cash_before`, `recorded_final_cash`, `virtual_final_cash` | 1000.3 | 1000.3000000000001 |
| C | `cash_before`, `recorded_final_cash`, `virtual_final_cash` | 1024.07 | 1024.0700000000002 |

The script and raw JSON comparisons are in `details.R` and `details.log`.
No change to the package, tests or release archive followed this review.
