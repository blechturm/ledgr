# Workstream 87 close review, round 2

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 focused independent close re-review of Cut 52 WS87. Codex drafted the brief at the maintainer's request under delegation. Review framing is provisional.
Can WS87 close after correction 1? Verify the round 1 findings, evidence and routing and any regression introduced by the correction only. Read AGENTS.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/ws87_close_review_1.md and the WS87 and LDG-3379–3380 entries and Cut 52 identity and measurement amendments in tickets.yml. Check the S9/S11–S14 and SR9–10 obligations against the relevant code, tests, help, dev/bench/v0_2_3_cut52_helpers/README.md (WS87 and WS87 correction 1), handoff.R, counts.R and counts-87.csv. The original implementation is c1054692. I committed the correction and evidence together at 121c1123. Git state and running the commands are my verification duties. Full timing, the retained WS86 failure and H1 are LDG-3385. Helpers are WS89. Do not reopen unrelated work.
Give a concise PASS, CHANGES_REQUIRED or NEEDS_TYPE_2 and verification limits. For each unresolved issue cite file:line, a supported workflow and the affected promise. Separate any optional observations. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

**Verdict: PASS** on the focused scope, provisional until you reread brief and response together. All twelve round 1 items are closed or correctly routed, and I found no regression from the correction by reading. Two record items belong in the pending ticket update, and one new item outside this scope needs your routing.

## Round 1 findings

| # | Status | Where |
| --- | --- | --- |
| 1 S9 display | Closed. Both lines print for kind `signal` in the print method shared by both readers; one expectation each; contract updated. | `R/strategy-extract.R:314-316`, `tests/testthat/test-strategy-provenance.R:427-430`, `inst/design/contracts.md:2709-2711` |
| 2 Fresh-process equal repeat | Closed. The repeat process re-derives both selections from disk, compares the whole audit, and asserts one requirements check, no parse or build, no strategy call and no fold. | `dev/bench/v0_2_3_cut52_helpers/handoff.R:106-123` |
| 3 Package-load marker | Closed. Passive paths and promotion run with the package installed but unloaded; the hook fires only on constructing B. Each promotion asserts one requirements call. | `handoff.R:199-209`, `handoff.R:182` |
| 4 Tree state of the runs | Closed as stated. 312 matches 310 plus the two new expectations. | `README.md:725-728`, `README.md:789-796` |
| 5 Count rows | Closed. Three new operations with self-checks; shared cells are asserted identical to `counts-86.csv`, and my spot checks agree. | `counts.R:57-62`, `counts.R:80-93`, `counts-87.csv:674-817` |
| 6 Uncommitted README | Closed per your statement on `121c1123`; not checked by me. | — |
| 7 Identity change | Card entry is accurate against the code and contract. | `tickets.yml:11225-11230`, `R/strategy-identity.R:45-47` |
| 8 Same-ID saved copy | Closed. My predicted conflict was wrong: the default saved ID plus the same sort repeats cleanly. Help describes the workflow. | `handoff.R:223-226`, `handoff.R:109-119`, `R/sweep.R:756-764` |
| 9–12 | C1 witness added; both help items corrected and the Rd files match the roxygen; Unicode presentation and direct-run DONE reuse correctly left out. | `handoff.R:57`, `handoff.R:135-136`, `R/sweep.R:717`, `R/strategy-extract.R:103-106` |

## For the ticket update

1. **The audited-repeat cost carry is not in `tickets.yml`.**
   - It lives only in `README.md:811-814` and `ws87_close_review_1.md:95`; the LDG-3385 scope at `tickets.yml:24740-24752` does not name repeated promotion.
   - Workflow: repeating an audited promotion with a large selection view.
   - Promise: M1 slowdown review. The work sits outside the frozen cells, so no gate will surface it unless the ticket says so. One sentence in LDG-3385 fixes it.
2. **Item 7 needs your disposition in the WS87 acceptance text.** Round 1 routed it to you rather than to delegated acceptance. The card entry discloses it; the acceptance should say you accepted it.

## Outside this scope, needs routing

- **`vignettes/reproducibility.md:186-196` is stale against the current print.** It shows a run inspection with no Kind, Providers or Direct packages lines and no stored source block, all of which `R/strategy-extract.R:313-347` now prints unconditionally.
- **Origin:** the original implementation, not the correction. I missed it in round 1.
- **Workflow and promise:** a reader of the reproducibility article sees output the product no longer produces (S11 display, LDG-3379).
- **Evidence gap:** WS86 recorded `tools/render-vignettes-gfm.R --check` on this article; WS87 records none, and I expect that check to fail now.
- **Options:** re-render now, or route it explicitly to LDG-3384.

## Optional observations

- No green all-topic debug run on the final code is recorded. `README.md:794-796` mentions one full run, on an intermediate install, with two failures later fixed. The verification field should claim a full suite only if you ran one.
- Fresh promotion also serialises nine summary records (`counts-87.csv:621`), so the per-row work is not specific to repeats. This matters for LDG-3385 attribution.
- The repeat process would not fail on an unexpected mismatch warning (`handoff.R:114`). The equal case is asserted warning-free in the read process (`handoff.R:172-179`).

## Verification limits

- Nothing was executed and nothing was diffed. The claim that the only executable change is two print lines is taken from the README.
- Recorded results are taken as stated: 312 expectations, the four handoff passes, the counts match and the WS86-arm identity control.
- I did not trace byte equality of the audit JSON between an in-memory and a reopened sweep; item 8 rests on the recorded handoff run.
- Areas round 1 marked as held were not re-reviewed beyond the lines cited here.

## Author verification and routing

I reread the brief and response and accept the focused PASS. The diff from
c1054692 to 121c1123 changes executable code only in the signal display
and print alignment. It includes the two assertions and the evidence.

- Added the cost of serializing the selection view for both first and
  repeat promotion, and the extra completion check on repeat, to LDG-3385.
  These remain separate from the frozen timing cells.
- Accepted the UTF-8 writer correction under intermediate delegation.
  The previous writer failed its own round trip. The original identity
  rule still applies. The card and WS87 acceptance disclose the affected
  pre-release fixtures and the need to rebuild them.
- Regenerated vignettes/reproducibility.md with the corrected install
  and passed the independent render check. No wait for LDG-3384.
- Reran the fresh repeat with warnings promoted to errors. Both equal
  selections passed. The closing verification in tickets.yml records
  the clean installed suite separately from the mixed-revision run.
