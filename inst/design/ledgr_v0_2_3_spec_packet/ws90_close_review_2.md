# Workstream 90 close review, round 2

Role: record, independent Type 1 review, 2026-12-23.
Status: under review, subject to maintainer disposition.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 focused independent WS90 re-review at 2f731471. Codex drafted this brief at the maintainer's request under delegation. Review framing provisional. Inspect AGENTS.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/ws90_close_review_1.md and the WS90 tickets and Cut 52 amendments in tickets.yml. Check whether each F1-F5 evidence or documentation correction from round 1 is adequate. In particular evaluate the bytecode probe and its limits, helper remedy, explicit model data, cross-platform vignette correction, installed rule-5 oracle, recipient assertions and record precision. Check dev/bench/v0_2_3_cut52_helpers/README.md (WS90 and correction 1), call-probe.R and second-host.R, affected R callers, vignettes/reproducibility and strategy-authoring-tools (QMD and MD), and contracts as needed. Independently challenge the inputs.
Return a focused correction verdict plus separate WS90 and Cut 52 close disposition. The confirmed per-call regression is a real unresolved M1 blocker on this candidate. No executable change or new gate is presented. Distinguish the question of whether the cause was identified from whether it has been fixed. The two H1 failures, transport decision and cold read remain open. No waivers. Flag any remaining actionable correction to the evidence or implementation with file:line and user consequence. No artificial sandbox extensions. Fresh read-only session. Only use Read, Grep and Glob on relevant repository files. No .tmp, .git, libraries, credentials, private research or H1 files, external files, shell, delegation, edits or network. State verification limits. No file output.

## Independent response

# WS90 re-review at 2f731471 (Type 1, focused)

**Verdict: REVISE, one evidence correction on F1.** F2–F5 are adequate. Neither WS90 nor Cut 52 can close. Framing is provisional until you accept it, and nothing here waives a gate.

## Correction adequacy

| Finding | Result | Basis |
| --- | --- | --- |
| F1 probe | Proximate cause identified, not fixed, record incomplete | See findings 1 and 2 |
| F2 helper remedy | Adequate | `vignettes/reproducibility.qmd:462-475,512` declares the same list at preflight and construction; the rendered MD shows `Included helpers: my_helper`; the link anchor matches the authoring heading |
| F2 model data | Adequate, terse | `reproducibility.qmd:314-316` shows `weights = training$w`; no sentence says why (optional) |
| F3 vignette | Adequate | `strategy-authoring-tools.qmd:775-794` sources an explicit path that a hidden chunk points at a temporary file, so it no longer depends on knitr's working directory |
| F3 rule-5 oracle | Adequate | The named pin exists at `tests/testthat/test-snapshot-identity-and-verification.R:725`; it is named for Windows only |
| F4 recipient | Adequate | `second-host.R:21,26-32` checks the vanished sender directory, then asserts the fill at 11 and the cash refusal in the second process |
| F5 precision | Adequate | `README.md:1226-1227,1415-1417` agree with `profiles-90.csv:237-240,250` |

## F1: identified versus fixed

- **Identified (proximate):** yes. The candidate's callable has no bytecode at the live boundary, forcing bytecode in a matched enclosure recovers base timing, and the interpreted control reproduces the candidate.
- **Trigger:** asserted, not demonstrated (finding 2).
- **Fixed:** no. The record presents no executable change, and `R/strategy-definition.R:59-65` still rebuilds the closure. M1 blocks.

## Findings

1. **The frozen gate probably cannot see this regression, and the record does not say so.**
   - **Verified:** the gate and the attribution profiles load workloads into a private environment (`dev/bench/timing/measure.R:54-55`, `attribution.R:17-18`). Every probe that shows the gap sources them at top level (`call-probe.R:3`, `inline.R:4`, `helper-cost.R:3`, `helper-profile.R:4`).
   - **From memory of R's JIT rule, not verified here:** a short loop-free closure is compiled only when its enclosure is the global environment itself; elsewhere it is never compiled. Larger bodies compile on second call anywhere.
   - **If so:** in registered cells the base arm's small strategies are interpreted too (`workloads.R:82-90,113-117`), and the fold strategy (`workloads.R:16-27`) compiles on both arms. Both arms match in every cell.
   - **Fit with the record:** 14,400 calls at 1.0–1.5 µs predicts 14–22 ms; the long fold shows 2.62 ms and strategy-call samples falling 102 to 94 (`README.md:1411-1414`). Round 1's "below what the window resolves" was the wrong explanation.
   - **User consequence:** a strategy defined at the top level of a script or console, the taught workflow, is in the probe's state. Rerunning the frozen cells would pass before and after any fix, so they cannot certify one.
   - **Correction:** run the existing probe once per arm with workloads loaded as `measure.R` does and record the boundary flag. Record the limit under correction 1 (`README.md:1551-1587`) and in `tickets.yml:13053-13055,24947-24949`. This is attribution, not a gate attempt.

2. **Probe limits to state** (`call-probe.R:50-52`, `README.md:1575-1587`).
   - The `global` control is a child of the global environment, and lock and parent vary together, so the probe does not show why R declines to compile. The "locked" wording at `README.md:1578` may be incidental.
   - No input is large or contains a loop, so "No claim that all strategies have this cost" leaves the affected population open for your M1 decision. One such input would bound it.
   - The `global` and `global_bc` results and the after-warmup flags are printed but not reported, and no output is retained.
   - A package build ran during measurement (`README.md:1566-1567`). The gap is about six 10 ms CPU ticks per batch, so direction is sound and magnitudes are soft.

3. **Record precision, low.**
   - `README.md:1209-1212` still says rendered Markdown is unchanged; correction 1 re-rendered two articles.
   - `README.md:1601-1608` gives no commit or hash for "the same corrected archive".
   - The debug-suite counts (`README.md:1514-1515`, `tickets.yml:24956`) predate correction 1. Afterwards only the Windows 302-expectation filter and the package-check tests ran.

4. **Optional hardening** (`second-host.R:20-21`). `!dir.exists(path)` also passes for a mis-parsed string. A sender-side `dir.exists(folder)` assertion would close that.

## Close disposition

- **WS90: cannot close, not green.** Both tickets correctly stay `in_progress`.
  - LDG-3384 is open only on your cold read, which should use the re-rendered articles.
  - LDG-3385 is open on F1 under M1, the two H1 failures (1.132087 and 1.139224 against 1.10) and the 11.105% transport decision.
- **Cut 52: cannot close.** The same items remain, plus the audited-repeat reading and this framing.
- **Delegated acceptance does not apply**, because the review is not green.

## Maintainer decisions

1. How a corrected candidate is certified for F1, given the immutable protocol (`tickets.yml:11376`) and finding 1.
2. Authority for new attempts. A fix creates a new candidate, and the timing and H1 records bind to 22613550 (`tickets.yml:11334-11337,11396-11398`).
3. Any remedy that changes what admission builds is a design question; I would route it to Type 2 when proposed.

## Verification limits

- I ran nothing. The JIT rule and my body-size counts are from memory and by hand.
- I could not diff against 21121cef or 22613550, so "no executable change" is unverified.
- Probe outputs are not retained, so the table and compile flags are taken from the README.
- H1 was not re-examined.
- Rendered Markdown was compared with the QMD for the changed chunks only.
- One oversized search result was saved by the harness outside the repository; I did not open it.

## Author verification and routing

Confirmed the gap by execution. See correction 2 in the Cut 52 bench
README and call-observations.txt. Small strategies in the private
workload environment stayed interpreted on both builds. Larger strategies
compiled on both. Only the top-level script control warmed to bytecode
among the five flat controls. The lock alone does not explain it.
Retained the original observations, distinguished suite and archive
checks, identified the corrected archive and checked sender existence
before handoff. No new gate or product change. F1, H1 and maintainer
decisions still block close.
