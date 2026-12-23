# Workstream 90 close review, round 1

Role: record, independent Type 1 review, 2026-12-23.
Status: under review, subject to maintainer disposition.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent full WS90 close review. Codex drafted this brief at the maintainer's request under delegation. Review framing provisional.
Can WS90 (LDG-3384 and 3385) and Cut 52 close? Separately, is the implementation and engineering evidence green apart from any explicit maintainer gates? Independently check the inputs and identify any remaining agent-addressable defect. Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml at Cut 52 (especially the 2026-12-22 amendment, M1, resource gate), WS90 and both tickets. Review the relevant contracts, helper synthesis v2 S18 and Section 11 as revised by reproducibility synthesis SR3-S9 and Sections 8, 12 and 16. Use the realistic supported workflow and the maintainer's standard R evaluation boundary. Preflight is not a sandbox.
Review the working tree against WS89 21121cef. Product pin 22613550, later QMD execution correction, no executable package code changes. Check R/experiment.R, strategy-extract.R and strategy-preflight.R help, corresponding Rd and NEWS, vignettes/strategy-authoring-tools, reproducibility and experiment-store (QMD and rendered MD), existing R callers as needed. Check dev/bench/v0_2_3_cut51_portability/handoff.R and dev/bench/v0_2_3_cut52_helpers/README.md WS90, handoff.R, second-host.R, inline.R, new-actions.R, audit-profile.R, attribution.R, profiles-90.csv, frozen exchange.R and timing/protocols/cut52-helpers-1, timing/records/cut52-helpers-1/ws90-final/attempt-1, contract and planning changes. Challenge evidence of coverage, the two over-target folds, the earlier WS86 miss, component costs, resource disclosures and routing. No waivers. Distinguish those checks from cut acceptance. The maintainer cold read is outstanding. H1 failed two memory gates and the transport fraction exceeds the decision threshold. A later gate needs maintainer disposition. Do not retry or relax a gate.
Fresh read-only session. Use only Read, Grep and Glob on relevant committed and working-tree repository material. No external files, private research or H1 inputs, .tmp, .git, libraries, credentials, network, shell, delegation or edits. Assess H1 from published aggregates only. State the verification limits. Return verdict on engineering and separate cut-close disposition, numbered findings if any with file:line, credible workflow and consequence, concise focused corrections and any maintainer decisions. No file output.

## Independent response

**Verdict.** Cut 52 and WS90 cannot close. Engineering is green except for one evidence gap (finding 1) and four small corrections, apart from the H1 failure and the cold read, which are yours. Review framing is provisional until you accept it; nothing here waives a gate.

## Cut-close disposition

Close is blocked by three open maintainer gates, and the record routes all three correctly:

- **H1 memory.** Run parent private 1.132087 and sweep tree private 1.139224 against 1.10. The release-gate rule requires a correction or your explicit exception with a user-visible limit and a routed follow-up (`inst/design/contracts.md:3996-4001`). The one attempt is preserved and not retried.
- **Transport fraction.** 11.105% on the candidate, 12.651% on base. Cut 51 WS82 already routed this at 11.16% (`tickets.yml:12543-12546`) and I found no recorded disposition since, so it is the same decision still pending.
- **Cold read** of the three rendered examples (`tickets.yml:24873-24874`).

## What I confirmed

- **Timing gate.** All 624 slots report `ok` and no cell is over its bound; verdicts show 24 TARGET and 2 INVESTIGATE. Session pins, the 12×26 matrix, and CPU median 4 / max 42 match the record.
- **Two over-target folds.** Recomputed by hand from `raw.csv`: `fold_10x7200` 1.000610 (gap 2.62 ms, 6 of 12 pairs slower) and `fold_schur` 1.001755 (gap 5.59 ms, 6 of 12). Both are inside their frozen bounds with identical call counts per arm. No confirmed regression.
- **Earlier WS86 miss.** Recomputed 1.0234 with 9 of 12 slower pairs on 36d210b8. Pre-slot CPU samples were symmetric across arms (medians about 10 and 8.5), so interference is not shown. On the final candidate the wide fold is 0.998319 with 4 of 12 slower. The failed record is retained and its cause stays unestablished, as the README says.
- **Profiles.** Stage totals in `profiles-90.csv` reproduce the README table for all six cells.
- **H1 aggregates.** All six ratios, both transport fractions and both elapsed ratios recompute from the published bytes.
- **Handoff scripts.** Their assertions cover closed copies, removed script, missing packages, sweep-only inspection, explicit recovery with the same digest for ordinary, signal and composed kinds, promotion under B and publication without code.
- **Help, Rd, NEWS and contracts** agree with each other and with SR1–SR11 and Section 16.

## Findings

1. **Per-call strategy cost is real, unexplained and undisposed.** (`dev/bench/v0_2_3_cut52_helpers/README.md:1469-1488`, `R/strategy-definition.R:59-66`)
   - Workflow: any ordinary strategy on every pulse, helpers or not.
   - Evidence: a direct call of the flat transition function costs 3.6–3.9 µs on base and 4.9 µs on the candidate; nested goes from 4.5–4.6 to 6.0–6.1 µs. WS89 saw the same twice.
   - Consequence: at most about 0.5% of a long fold, which is below what the frozen window resolves, so the passing cells neither confirm nor exclude it. A base action exists, so it is not a new operation. `slowdown_review` names unexplained added work.
   - Correction: one targeted probe on both installed arms to find the mechanism (compiled state and enclosure of the admitted function, fold context versus pulse snapshot), recorded as attribution, not a gate attempt. Then your call on M1.

2. **Reproducibility article omits the remedy this cut ships.** (`vignettes/reproducibility.qmd:461-465,498`)
   - Workflow: a user hits Tier 3 for a workspace helper. The printed reason says "Use an explicit helper", but the article offers only inlining and never mentions `helpers =`. The preflight help links only this article.
   - Correction: add the `helpers = list(my_helper = my_helper)` remedy with a link to the authoring article, and amend the table row. LDG-3384 requires refusal remedies.
   - Lesser, my reading: the "data references" item is shown only as `data = training`; the `d$w` form for data-masked arguments is not shown.

3. **Final package check is weaker than the contract target.** (`README.md:1517-1519` against `contracts.md:3974-3975`)
   - WS90 changed three vignettes, but the tarball was built with `--no-build-vignettes` and checked with `--no-tests --ignore-vignettes`. Tests ran separately on both hosts.
   - Consequence: no recorded normal build of the changed articles on the final tree.
   - Correction: run `R CMD build .` and the contract check on Windows and WSL at the final commit. Also name the rule-5 pin result that LDG-3385 lists; it is only implied by the full suites.

4. **`second-host.R` asserts less than the README says.** (`second-host.R:20-21`, `README.md:1240-1243`)
   - The fresh recipient asserts only `hash_verified` and `!trust`. The fill at 11 and the cash refusal are asserted in the sender's own process, and the sender's temporary directory vanishing is not checked.
   - Correction: assert the fill in the recipient process, or reword the claim.

5. **Small record precision.** (`README.md:1223-1228,1413-1414`)
   - Four of the sixteen Cut 51 cells are identical in both helper modes, because bare stores never take the helper branch (`dev/bench/v0_2_3_cut51_portability/handoff.R:70`).
   - The long fold reports strategy-call samples falling 102 to 94; the wide fold's rise from 26 to 38 and GC from 1 to 9 are not mentioned (`profiles-90.csv:237-240`).

## Maintainer decisions

1. **H1 misses.** Things to weigh from the published aggregates:
   - Trial ranges overlap across arms, and the OS lifetime high-water went the other way.
   - Sweep-tree peaks fall on three levels about one staged copy apart, which looks like sampling phase.
   - The candidate median (4249 MiB) sits where both Cut 51 arms did (4246 and 4228 MiB, `tickets.yml:12532-12533`); the WS90 base is the low outlier. This is cross-session and partly different code, so it cannot rescue the gate.
   - Effective sampling was 0.30–0.35 s against the registered 0.2 s (0.28–0.31 s in Cut 51).
2. **Shared-memory transport** at or above 10%, pending since Cut 51.
3. **Finding 1** once the mechanism is known: an M1 regression needing an offset, or accepted.
4. **Audited repeat promotion.** The profile total rose 508 to 542 samples, with 107 in the new bar-axis read. The record treats it as changed semantics and routes it to WS9; confirm that reading.
5. **Cold read**, after finding 2 is corrected.
6. **This brief's framing.**

## Verification limits

- I ran nothing: no suites, checks, renders, handoffs, timing or H1.
- I could not diff against 21121cef, so "roxygen only" and "no executable change after 22613550" are unverified. The timing session shows `src` and `DESCRIPTION` unchanged from base.
- Medians were recomputed by hand for three cells only; the other 23 are taken from `verdicts.csv`.
- I did not recompute the calibration limits or the record hashes.
- H1 was assessed from published aggregates alone.
- Rendered Markdown was spot-checked against the QMD, not re-rendered.

## Author verification and routing

Checked F1 with both installed arms. The slower component also occurs for
a sourced ordinary strategy. See call-probe.R and the WS90 correction 1
table. R bytecode is present at the baseline call boundary and absent
on the candidate. A matched compiled control recovers the difference.
Treat it as a confirmed direct-call regression. Preserve M1 and the
two H1 failures. No retry or release claim.

F2 adds the actual helper remedy, explicit model weights and an article
link. F3 exposed an example that worked under knitr but failed as an
extracted script. The corrected example passes the path directly. The
existing installed rule-5 oracle now has explicit evidence. F4 checks
the vanished sender directory, actual fill and cash refusal separately
in the recipient. F5 clarifies the four duplicated controls and reports
both directions of decision-stage variation. See the WS90 benchmark
README for results. The audited-repeat comparison remains disclosed and
routed for maintainer review with the transport and cold-read decisions.
