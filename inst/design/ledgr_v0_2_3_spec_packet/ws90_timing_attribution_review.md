# WS90 timing attribution and Schur exception review

Role: record, independent Type 1 review.
Authority: maintainer request for WS90 timing attribution and Schur disposition.
Status: accepted. The maintainer accepted the framing and R1.
Reviewer: fresh Claude CLI Fable 5.2 at high effort, read-only. One invocation.

The independent verdict remains REVISE. See the [disposition](#maintainer-disposition).

Reviewed at `c6b0c8f3` with the uncommitted attempt 2 record, attribution
evidence and Schur disposition. The measured builds were `19c05266` and
`e4c46f11`. H1 evidence was limited to aggregates.

## Brief

Mode: Type 1 independent review of Cut 52 WS90 timing attribution and the scoped maintainer disposition. Codex drafted this provisional brief at the maintainer's request.
Is the evidence and its interpretation sound enough to act on? Independently challenge whether the inputs are right. What, if anything, remains blocking within this scope? Review the current checkout including uncommitted evidence, not all of WS90 or release readiness.
Read AGENTS.md, inst/design/rfc_cycle.md (Briefs), the benchmark manual's timing, exception and profiling rules, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (Cut 52 timing rules around 11240–11435 and LDG-3385), macro_plan.md WS9b and Cut 52, and the relevant code.
Inspect dev/bench/v0_2_3_cut52_helpers/README.md (WS90 admission timing attempt 2, attribution, H1 revision 3 and Schur exception), attribution.R, admission-components.R, schur-live.R, profiles-90-admission.csv, exchange.R, limits.csv and the relevant frozen protocol and records under dev/bench/timing/{protocols,records}/cut52-helpers-1. Compare claims to code and recorded data. Product pins 19c05266 and e4c46f11. HEAD c6b0c8f3 has the candidate R code.
The maintainer accepted the specific Schur residual risk and routed follow-up to WS9. No rescoring, waiver by the reviewer, gate retries, or production changes. Only aggregate H1 evidence is available. State limits explicitly.
Give a concise PASS, REVISE or NEEDS_TYPE_2 and findings by severity with file:line, supported workflow, user consequence and promise at stake. Separate required changes from optional observations. Return Markdown via stdout only.
Read-only within this ledgr repository. Use only Read, Grep and Glob on the named topics. No shell, execution, edits, delegation, remote tools, web, private research or raw H1 materials, .tmp, local libraries, credentials or unrelated files.

## Independent response

### Type 1 review: Cut 52 WS90 timing attribution and Schur disposition

**Verdict: REVISE**, for one text change to the follow-up routing. The evidence and its interpretation otherwise hold, and nothing else in this scope blocks. `fold_schur` stays FAIL; it stops blocking only through the maintainer's exception, which I neither endorse nor waive. This review is provisional until the maintainer rereads the brief and response together (`inst/design/rfc_cycle.md:356-360`).

### Required change

**R1 (medium). The WS9b follow-up, as worded, can come back clean without testing what the evidence leaves open.**
`inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:894-900`, `tickets.yml:11395`, `dev/bench/v0_2_3_cut52_helpers/README.md:2179-2181`.

- **What the gate compared:** it changed two things at once, the build (`19c05266` to `e4c46f11`) and the rule form (handwritten to composed) (`dev/bench/timing/protocols/cut52-helpers-1/workloads.R:131-138`).
- **What attribution tested:** rule form only, inside the candidate build, on warm repeated calls. It found no penalty.
- **What stays open:** the build factor on the paths only the Schur cells exercise (`ledgr_history_matrix`, `ledgr_align_weights`, `ledgr_target_rebalance`, per-pulse fills; `workloads.R:74-79`), plus first access per pulse. The other fold cells are below 1.000 but never call these.
- **The gap in the routing:** "Compare the handwritten and composed rules … on the retained build" names no baseline. Read as a within-build comparison, it repeats the one contrast already shown clean and cannot "record whether the difference persists".
- **Supported workflow:** any strategy using those exports, with or without helpers.
- **User consequence:** if the cost is build-level, ordinary handwritten strategies carry it too (about 0.7% of fold time here), and the follow-up closes on a null.
- **Promise at stake:** M1, no confirmed regression per comparable operation (`tickets.yml:11279-11287`, `macro_plan.md:1229-1231`).
- **Change:** name the arms. Keep `19c05266` as the fixed baseline, and on the fold clock measure the handwritten rule on both builds and the composed rule on the retained build, with the same fixture and economics. This is text only, in maintainer-owned records, so it is a maintainer turn and not another implementer round.

### How to read the accepted risk

The README does not call the miss noise, and the record supports that restraint. These are descriptive readings, not a rescore:

- **The window was not noisy.** Across-slot spread for this cell was 17/27 ms in attempt 2 against about 32/31 ms in the A/A calibration. Pre-slot CPU in the 24 Schur slots was 0–17% with no arm asymmetry.
- **The shift is consistent in direction.** The mean paired difference is +22.5 ms (standard error about 7.9), and both run orders are positive.
- **The earlier candidate also leaned slower.** Attempt 1 on `22613550` gave a +5.6 ms median with a 6/6 split. By the record's own account the timed Schur code is the same in both candidates.

The exception is best read as accepting a probable small real slowdown of unknown cause, not an unlucky draw. Its wording is compatible with that (`README.md:2173-2175`).

### Optional observations

- **O1. Profiles cannot locate this gap.** At roughly 64 samples/s, the whole 20.6 ms gap is about 1.3 samples per process, and the totals moved the other way (409 to 401). The cited application shift of 43 to 52 samples is about three times the entire gap. One sentence at `README.md:2066-2071` would stop a causal reading.
- **O2. The live probe is stronger than the README says.** On base, "actual" and "reference" are two instances of the same definition (`workloads.R:133`, `schur-live.R:11,15`), so base −0.04/−1.63 µs is its noise floor. Carrying the gap inside the strategy call would need about +11.7 µs per call; the candidate shows −2.73/−2.10.
- **O3. An unreported number bears on R1.** The script prints absolute warm medians per arm (`schur-live.R:48-50`), which speak to the build factor. Report them if stdout was kept.
- **O4. Some load-bearing numbers exist only as prose.** These are the live-probe medians, the compile checkpoints, the 32 instruction sequences, the Rprofmem bytes, the per-pair application samples and the staged request/collection split (144/146, 3/103). Retaining stdout as `call-observations.txt` does would fix this.
- **O5. Attempt 2 has no host-load summary line.** Attempt 1 has one. From `host.csv`, the pre-slot maximum is 45% (slot 449) and no foreign R session appears in any snapshot.
- **O6. Landing.** The attempt-2 record, both probe scripts, the edited `attribution.R` and the aggregate CSV are untracked. Commit the record byte-for-byte with the exception (`inst/design/manual/benchmark_methodology.qmd:368-371`).

### Verified independently

- **Raw seconds, attempt 2:** recomputed from `raw.csv` for both cells. The medians, both ratios, the gaps (+20.63 and +8.49 ms), the 9/12 and 8/12 slower pairs, the order-split medians (+20.45/+30.17 ms) and the spreads (17.12/27.31 ms) all match the README.
- **Calibration and attempt 1:** the A/A repair ratio 1.003591 and the attempt-1 6/6 split match.
- **Verdicts and session:** `verdicts.csv` bounds equal the window-90 rows of `limits.csv`, with 24 TARGET, one INVESTIGATE and one FAIL. `session.csv` shows gate mode, all cells, both pins, inputs verified at start and end, and a maintainer disposition referencing `timing_certification`.
- **Foreign R:** empty on all 48 rows for the two cells.
- **Aggregate CSV:** `profiles-90-admission.csv` reproduces every stage total and count quoted for Schur, repair, the H1 run, dispatch and the staged sweep.
- **Code citations at HEAD:** `R/fold-loop.R:444,777-788`, `R/strategy-definition.R:59-65`, `R/strategy-identity.R:88-99`, `R/derived-state.R:24-36,99-133,285-297`, `R/config-canonical-json.R:11-24`, `R/parallel-workers.R:402-428` and `R/sweep.R:1891-1893` match their descriptions.
- **Exception record:** it is a separate maintainer record, the result stays FAIL, and it is scoped to one cell, one record and one build, as the manual requires (`benchmark_methodology.qmd:350-351`).
- **Repair and H1:** I agree there is no confirmed regression on the available evidence. The repair path is identical in both candidates yet scored 0.9876 and 1.0028 across the two windows.

### Limits

- **No execution.** I could not rerun `check.R` or `exchange.R`, recompute the attempt hash, or repeat any probe or profile.
- **No git.** "Unchanged source" claims and "the only diff is `strategy-identity.R:88-96`" are taken from the record. I could not see what the uncommitted edits changed or confirm who wrote the exception text.
- **H1 is aggregate only.** There are three trials, and the recorded seconds resolve to 0.01 s, so the +0.01 s run median is one clock step. The private scripts and raw records were not examined.
- **Not opened:** `R/history-substrate.R:180-181` and `R/sweep.R:352-366,1645-1652`.
- **Scope.** This does not cover all of WS90 or release readiness.

## Maintainer disposition

R1 accepted. The [workload](../../../dev/bench/timing/protocols/cut52-helpers-1/workloads.R)
changes both factors at lines 131–138. The [live probe](../../../dev/bench/v0_2_3_cut52_helpers/schur-live.R)
compares repeated calls on a warmed context within each build. It cannot
exclude a cost shared by both strategies on the newer build.

The [WS9b follow-up](macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
now specifies the baseline and both retained-build strategies.
Use the same Schur fixture and require identical economics across three arms.

| Build | Strategy |
| --- | --- |
| Fixed baseline `19c05266` | Handwritten |
| Retained release build | Handwritten |
| Retained release build | Composed with helpers |

Compare the first two for the effect of changing builds and the last two
for the effect of helper composition. Compare the first and last to track
the original combined difference. Report the isolated fold and full run
separately. This decision authorizes no Cut 52 gate retry.

O6 concerns the eventual commit. Git already tracks `attribution.R` with
local edits. The new records, probes and aggregate CSV remain to be added.
The calibrated failure and the narrow maintainer exception stand. WS90
and Cut 52 remain open.
