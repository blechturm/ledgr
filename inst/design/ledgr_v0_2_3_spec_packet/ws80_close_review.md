# Workstream 80 close review, round 1

Role: record, independent Type 1 close review of Cut 49.
Status: under review
Authority: the Codex-drafted brief and response await maintainer acceptance
together. See [Cut 49](tickets.yml) for implementation and verification.
Reviewer: Claude CLI (Opus 5.5), fresh read-only session, 2026-12-21.
Range: 6850f603..bdf950b9 on release/v0.3.0 with verification 9759f90f.
Verdict: PASS_AFTER_PATCHES

## Review brief

Mode: Type 1 independent workstream 80 close review, Cut 49. Brief drafted by Codex for the maintainer, who specifically requested a fresh Claude CLI agent.

Did LDG-3362 and LDG-3363 faithfully implement accepted revision 2 with N1 and N2? Are the inputs right and how do you know independently? Review the actual code and supporting evidence. Challenge false passes, weakened oracles, candidate provenance, historical control, bounded update and refusal behavior. Verify original economics, freeze, sizing, rollback, restart and diagnostic equality. Verify scope, release-only isolation and the evidence per acceptance item. For a design concern stop with NEEDS_TYPE_2. Do not design new requirements.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0. Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts and playbook, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (Cut 49 lines 10084-10380, WS80 near 11347 and the last two tickets), cut_review_49.md and cut_review_49_rereview_1.md. Accepted plan 6850f603, implementation 6850f603..bdf950b9, evidence 9759f90f. Review D = dev/bench/v0_2_2_long_window_regression and relevant package code. %TEMP%/ledgr49-mxwft85z/review contains the diff, historical scripts and baseline, run logs, scratch controls, records and reused package check logs. Reuse of identical packaged product evidence is authorized. Supplemental R CMD check reruns are still running and their results will be recorded separately. Ignore unrelated work.

Read-only file and search tools only. Use absolute paths. No shell, edits, implementation, delegation, commit or push. Return a single verdict, concise Markdown with severity and actionable reasons for any findings, file:line evidence, independent verification and verification limits. Do not write a file.

## Independent review

LDG-3362 and LDG-3363 do implement accepted revision 2, including N1 and N2. The economics are the original ones. The record update stayed within the 16 authorized paths. The candidate is tied to a clean build, and the refusals work as specified. I found one Minor problem, and it is in the evidence record, not the code. I found no design concern, so this is not NEEDS_TYPE_2.

## Finding

**F1 (Minor): one LDG-3363 evidence pointer is wrong, and one figure it cites was not kept.** `tickets.yml:21734-21735` points to `D/terminal_release.R:314-318` and `inspect.log` for the cash replay: 166.4950 left after 23 fills, below T24's 656.0368.
- **Wrong lines.** Lines 314-318 are the T30, T10 and T25 freeze checks. The refusal check is at `terminal_release.R:318-320`, and it only checks counts: six `insufficient_cash` rows and T10 `execution_bar_missing` at session 253.
- **What I could confirm.**
  - `inspect.log:98-103` has the six refusals: T22, T23, T24, T27, T29 and T30 at 1998-12-23.
  - T24's refused buy is 839 − 822 = 17 units × 38.5904 = 656.0368.
  - I counted 23 fills on 1998-12-24 in the record's events.
- **What I could not confirm.** The 166.4950 cash replay is not in the review bundle or the script.
- **Action.** Correct the pointer to `:318-320`. Then either keep the replay output with the evidence or remove the figure. The verdict on the economics does not depend on it: the record keeps all 678 original events in order and every refusal count unchanged.

## Independent verification

- **Record update limited to measured_delta.**
  - `rebaseline.csv` (diff lines 331-347) has exactly the 13 replacements and 3 additions from measured_delta (a)-(d). The old values, new values and arm split all match: `9fcd…` for straight and reopened, `b928…` for interrupted and resumed.
  - The `expected.json` diff (diff lines 246-324) changes only those 16 lines. The events, equity, terminal outcomes and warning arrays are byte-identical.
  - The existing diagnostic counts and all 12 valuation fields in the old and new records are identical.
- **The update can only apply that list.**
  - `check_terminal_record.R:55-85` builds the target from blob d2f5c575 and checks H against hash 6155cb7e. It requires 16 unique rows, the exact old values, and new keys that did not exist before.
  - `:87-104` refuses on any failure before a temporary file is created. It reads the file back and checks it before the rename.
  - `rebaseline.csv` is read only when `accept` is set (`terminal_release.R:32,361-364`).
  - `negative.R:9-10` showed the historical observation equals that target exactly.
  - The 18 refusals in `negative.log` all left the record's SHA unchanged.
  - `second-update.log` and `refusal.log` show `--accept` refusing on bdf950b9.
- **Sizing.**
  - Session 127: (1007038.7465 − 819 × 38.6204) × 0.98 = 955900.466, then ÷ 29 ÷ 60.2348 = 547.23, so 547 units. This matches `inspect.log:278` (547.2266) and the log line.
  - The per-pulse counts in `inspect.log:40-43` add up to 688 over 24 rebalances.
  - Session 253 has 30 buyable IDs, 29 with a close. T10 gets a liquidation target of 0 and is refused for the missing bar, as in the original.
- **Interrupt and restart.**
  - `trace.log:9-17`: the fault is armed only on the first attempt, at 1998-07-17 (session 140) with T05 frozen at 819 units.
  - The retry runs disarmed from session 1 through sessions 141 and 253.
  - Before the retry, `terminal_release.R:164-179` checks for an `interrupt` condition, FAILED with the exact message, no completion evidence and zero rows in the four tables.
  - `:182,190`: both identity pairs match, and only the named ID columns are excluded from the restart comparison (`identical(raw, again)` compares every column).
- **Provenance.**
  - The commit, versions, checkout and loaded SHA in `one-out` and `two-out` match each clone's own `build.json`.
  - The two clean builds of the same commit produced different DLL bytes (67c6… and 8542…), so binding each run to its own build is correct.
  - The N1 checks are in `terminal_build.R:386-407,436-445` (no `--exclude-standard`, exact allowed outputs). `negative.log:10-18` shows the pre-build refusal, the ignored `.gcda`, dirty files and the library swap all being refused.
  - `cross.log`, `no-repo.log` and `no-release.log` show the expected refusals.
- **Scope and release-only isolation.**
  - The diff touches only files under D. `helpers.R`, `run_case.R` and `run_suite.R` are unchanged, and so is the non-terminal branch of `run_release.R` (`:22-26`).
  - Nothing in `tests/`, `.github/`, `tools/` or `R/` references the gate, and `.Rbuildignore:4,15` excludes `dev` and `inst/design`.
  - The Cut 48 package evidence I reused shows `Status: OK` on Windows and WSL (9008 and 9007 passes), the archive SHA matches (11f7dfdf), and the two topics pass 70 and 22.

## Observations (not findings)

- **Playbook vs README.** `release_ci_playbook.md:245-250` still names only the run command. The README (diff lines 21-68) adds the checker. The cut deliberately keeps the certification amendment separate, so operators of the final candidate need to follow the README.
- **Refusal proofs predate the final writer.** `negative.R` ran on 533de34e, before 6a54f88a changed the writer. Reading `:87-104`, every refusal still happens before a file is written, so the byte-identity proofs still hold in logic. They cannot be rerun now, because `--accept` refuses by design.

## Verification limits

- I had no shell or Git access. I could not confirm the blob IDs (d2f5c575, f2563a8c, 6155cb7e), the contents of each commit, or that `base/` matches the original blob. I did not recompute any SHA-256.
- I relied on `implementation.diff` and `history.txt` being faithful.
- I did not run a full recursive JSON comparison. I relied on the diff plus targeted greps.
- The gate was exercised only on Windows, which is its stated scope.
- The supplemental R CMD check reruns are still pending.

## Recorder's checks and disposition

F1 corrected on 2026-12-21. The refusal check is at
`D/terminal_release.R:318-320`. LDG-3363 evidence item 1 now retains
the replay totals below. The automated test counts refusals. The following
calculation is a separate check of the fixture.

### Cash replay at session 254

Codex independently read `outputs.events` from
`D/evidence/terminal_release/expected.json` at both fd2c2398 and bdf950b9.
Using decimal arithmetic, split each event at the pipe separators and sum
quantity times price separately for BUY and SELL through
`1998-12-24T14:30:00Z` inclusive. Opening cash is 1,000,000, costs are
zero and all 374 postings through that open are fills. Both records gave
identical rows and totals.

| Period | Fills | Sale proceeds | Purchase cost | Closing cash |
| --- | ---: | ---: | ---: | ---: |
| Through session 253 | 351 | 271413.9756 | 1250762.9680 | 20651.0076 |
| Session 254 open | 23 | 15740.9793 | 36225.4919 | 166.4950 |
| Cumulative | 374 | 287154.9549 | 1286988.4599 | 166.4950 |

The missing T10 execution left the position in place. The six refused buys
in `inspect.log` at the session 253 decision have the following additional
quantities and costs at the next open.

| Instrument | Units | Price | Cost |
| --- | ---: | ---: | ---: |
| T22 | 66 | 48.0240 | 3169.5840 |
| T23 | 53 | 50.0653 | 2653.4609 |
| T24 | 17 | 38.5904 | 656.0368 |
| T27 | 82 | 55.2095 | 4527.1790 |
| T29 | 26 | 41.0404 | 1067.0504 |
| T30 | 49 | 36.3929 | 1783.2521 |

The remaining 166.4950 could not cover any one of these orders.

### Verification notes

- The reviewer could read the supplied evidence folder. A search for the
  cash figures in its parent was outside the read grant and was denied.
  The original bundle lacked the calculation. The replay above resolves it.
- The N1 line numbers in the response refer to the implementation diff.
  See `D/terminal_build.R:13-34,64-72` for the file checks and build comparison.
  Rollback checks three physical tables and the decoded logical trace.
- Codex verified the Git blobs and SHA-256 digests, including the loaded
  libraries, and compared the full JSON recursively. After review, Codex
  also reran all 18 scratch refusals using the final writer with the
  original pin and build evidence from hist. All passed, including
  byte-identical preservation of the scratch pin. This was a targeted
  writer check. The committed candidate still refuses a second update.
- After the review, both supplemental package checks returned OK.
  The Windows and Ubuntu suite totals matched the reused archive evidence.
  See Cut 49 verification_results in [tickets.yml](tickets.yml) for the
  Ubuntu locale requirement and launcher issue.
