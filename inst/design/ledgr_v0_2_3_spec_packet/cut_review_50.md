# Cut 50 review, round 1 (revision 1)

Role: record, independent ticket-cut review and WS10 H10 recommendation.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). The review below
records the assessment at the time. See [Cut 50](tickets.yml) for the
maintainer's H10 decision and revision 2 acceptance.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Brief drafted by Codex for the maintainer, who requested a fresh Claude CLI review.

Review ledgr v0.3.0 Cut 50 revision 1 on release/v0.3.0, base 0d8fd659, at C:/Users/maxth/Documents/GitHub/ledgr. The uncommitted draft is in inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (3e338195, lines 10414-10549, 11532-11538, 21965-22046) and sibling README.md (cd0222c3). Read AGENTS.md, inst/design/rfc_cycle.md, the applicable macro plan, contracts and code. C:/Users/maxth/AppData/Local/Temp/ledgr49-mxwft85z/h10 holds draft1.diff and the scratch R probes and logs. Verify independently.

Type 1: Are these the right inputs, how do you know, and does each accepted requirement have an owner? Respect the NEEDS_TYPE_2 stop rule.
Type 2: Challenge the scope, grouping and review points. Separately give the substantive WS10 H10 Type 2 recommendation on what, if anything, should change, including the evidence, economic and identity implications and appropriate decision route. The maintainer owns acceptance.

Use absolute paths and read-only file and search tools. No shell, edits, implementation, delegation, commit or push. Return the Markdown review with a single overall verdict, findings by mode and severity, actionable reasons, file:line evidence and verification limits. Do not write a file.

## Independent review

**Verdict: PASS_AFTER_PATCHES.** The inputs are right, every H10 requirement has an owner, and the grouping is sound. Four text patches are needed before acceptance (F1 to F4); none changes the fix or adds a ticket.

**H10 recommendation: adopt the proposed ordered booking and keep the handover as it is.** The maintainer still has to record that decision.

`NEEDS_TYPE_2` was not triggered. The only design question is the fold output change, which the cut already sends to this review (`tickets.yml:10539-10549`). Codex drafted the brief, so this review stays provisional until the maintainer accepts its framing (`rfc_cycle.md:356-360`).

### Type 1: inputs and ownership

#### How I checked the inputs
- **Defect:** `R/corporate-action-settlement.R:514` adds `sum(cash_delta)` once, while the rows it publishes at `:493-513` are separate ordered events. Replay adds them one at a time (`R/accounting-replay.R:489`, `R/lot-accounting.R:235-243`). Fills and dispositions already do the same (`R/fold-loop.R:668`, `R/terminal-outcomes.R:181`).
- **Case B, by hand:** one last-place unit (ulp) at 1000 is 2^-43. Two additions land 663e9-scale units up, ending in …663; the batch sum ends in …662. That gives 1000.3000000000001 against 1000.3, as logged.
- **Case C, by hand:** the forward order ends in …556, while the reverse and batch sums both end in …554. C therefore detects a reversed scan, and B cannot. The draft says this correctly.
- **Case A and final values:** the cash and equity path, 980.30000000000007 and 1022.3000000000001 all follow by hand.
- **Logs:** they support the ten dividend cases, the six other probes, the debug-off split, the reopen and rebuild results, and the topic counts.

#### Ownership of H10 (`macro_plan.md:772-787`)

| Requirement | Owner |
| --- | --- |
| Sell at the handover open, late knowledge, original quantity, one credit | LDG-3364, item 1 |
| Compare cash and equity with one continuous run | LDG-3364 item 1, LDG-3365 item 2 |
| Record why reconstruction suffices | LDG-3365 scope |
| Correct the measured problem | LDG-3365 |
| Separate Type 2 decision | `review_lifecycle`, and this review |

#### Findings

**F1 (medium): the draft understates how far the defect reaches.**
- It is presented through late facts and window handovers. The code needs neither: any run with two or more nonzero dividends due on one pulse takes this path, including two companies with the same ex-date.
- Bar-native runs use it too, because runs and sweeps share the plan (`R/backtest-runner.R:685`, `R/sweep.R:1749`). Every probe used one parent and late knowledge.
- *Patch:* say this in `diagnosis` and the impact text. Add one ordinary witness to LDG-3364: AAA and BBB, one share each, 0.1 and 0.2, same entitlement day, known in advance, and a plain `ledgr_run()`.
- Same-day facts are ordered by `fact_id` (`R/corporate-action-settlement.R:6`), but these amounts give 1000.3000000000001 in either order. The expected value therefore does not depend on ID order.

**F2 (medium): "no oracle refresh" is not reconciled with release evidence.**
- The release must reproduce the v0.2.2 reference and pin outcomes, or record explicit dispositions (`macro_plan.md:2846-2849`). Any reference with several dividends on one pulse can move in its last digits.
- The Cut 49 terminal fixture appears safe: I found no dividend facts in its folder, only a policy setting (`terminal_release.R:128`).
- *Patch:* have LDG-3365 list the retained references that contain same-pulse credits. Expected last-digit differences then go to the integrated evidence stage as dispositions. No private run is needed in this cut.

**F3 (medium): the identity choice lacks its reason.**
- Cut 44 advanced the identity rule to 7 when booked prices changed (`contracts.md:820-832`). This cut also changes results for the same config and keeps rule 7, without explaining the difference.
- *Patch:* add the reasoning given under "Identity" below, so the maintainer decides it knowingly.

**F4 (low): two impact statements are imprecise.**
- "Downstream opening values and their config hashes can change" holds only when the fills or events themselves change. The handover already uses the ordered value, so B's third window opens at 1000.3000000000001 before and after the fix.
- "Economic correctness fix" overclaims. In B the old value, 1000.3, is closer to the decimal answer. This makes the books agree with each other; it does not make cash more accurate. NEWS should say that, and that last digits can change.

**F5 (low, optional): one consumer is missing from the diagnosis.** Terminal recovery also rebuilds equity from replayed cash (`R/run-finalize.R:170-189`). A run recovered there can differ from an uninterrupted one today. Citing it strengthens the case; no extra test is needed.

### Type 2: scope, grouping and review points

- **Scope:** right. The fix belongs at the one shared posting site. Excluding FIFO, affordability and general optimization is correct.
- **Grouping:** one workstream with two serial tickets is sensible, because the failing case is recorded before the product changes. Do not push between them, since LDG-3364 leaves the suite red by design.
- **Review point:** correct. One Type 1 close review after LDG-3365 is enough.

**F6 (low): trim the verification list.** The paired resource gate covers history preparation, worker transport and fold memory (`contracts.md:3771-3783`). A short temporary vector per pulse is none of these. State that the gate does not apply, and drop "account for the transient scan vector". Keep the full suite, the package checks, WSL and the debug comparison.

### Type 2: H10 recommendation

**Keep the handover.** Reconstruction carries the original fact, bound quantity and posting clock, even when the position is flat. A second stored pending record would duplicate the plan and would not fix case B.

**Change the live booking.** Use `ledgr_cash_scan()` from incoming cash over the published deltas in event order. The contracts already point this way:
- Cash is an ordered scan of computed effects (`contracts.md:370-377`).
- Rebuilt equity equals stored equity exactly (`contracts.md:3314-3315`).
- Chained windows equal one continuous run (`contracts.md:518-521`).

| Alternative | Why not |
| --- | --- |
| Make replay add credits per pulse | Changes the ledger's rule for every reader to match one writer |
| Carry the live cash into the next window | Misses the boundary fill and leaves standalone rebuilds wrong |
| Round, or add a tolerance | Cannot undo a trade that has already differed |
| Leave it and disclose it | Would mean weakening three exact contract statements |

**Economic effect.** The measured differences are one last-place unit, about 1e-13 on 1,000 of cash. A trade changes only when a decision sits exactly on such a boundary, and B and C are built to do that. The reason to fix it is the exactness promise, not expected profit or loss.

**Identity.** Keep rule 7, the schema and the store fingerprint. Rule 7 has not shipped in a published release, so only development stores are affected. The cost is that an old and a new development run can share a `config_hash` with different last digits. Rerunning a walk-forward in an old store also returns the old finished windows (`R/walk-forward.R:1160-1166`). The draft's fresh-store instruction covers both. If the maintainer wants those stores to refuse instead, that means rule 8 and a revised cut.

**Decision route.** No RFC is needed, because this restores existing contract behaviour and the contract edit only clarifies it. Record the maintainer's decision on the booking order and on keeping rule 7, apply F1 to F4, then accept the cut. A focused re-review is unnecessary if the patches stay within this text.

### Verification limits

- I used read-only file and search tools. I ran no R code, tests or Git commands.
- I did not confirm the blob hashes, that the probed install came from `b425098d`, or that package sources are unchanged since then.
- My arithmetic for A to C is by hand. The two-company case in F1 is derived from the code and that arithmetic, not executed.
- I did not inspect the private Sharadar reference, so F2 identifies a possible difference, not a measured one.

## Recorder's checks

The reviewer supplied the response above. Two details of the hand
calculation need correction. In units of 2^-43 above 1000, the increases
in B are 2,638,827,906,663 and 2,638,827,906,662. In C the spacing at
the final value is 2^-42. In those units the two final values are
4,503,907,490,626,274 and 4,503,907,490,626,273. The logged doubles and
the conclusions about order agree. The verdict summary names four
patches. Revision 2 also addresses F5 and F6.

Codex ran the two-company control in both clocks on the unchanged
package and inspected the recorded ledgers. See Cut 50 revision 2,
revision_2_probe and reference_inventory. The final inventory groups
the stored ISO timestamps directly and checks that every selected row
is counted. A preliminary numeric conversion dropped character timestamps
with warnings and was discarded. No private reference was run.
