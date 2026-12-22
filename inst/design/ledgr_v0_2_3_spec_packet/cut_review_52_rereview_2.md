# Cut 52 focused re-review, round 3 (revision 3)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-22
Authority: review record accepted with the Codex-drafted
[brief and response together](../rfc_cycle.md#briefs). [Cut 52](tickets.yml)
records the disposition and implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-22.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Focused ticket-cut re-review, Type 1 then Type 2. Brief drafted by Codex at the maintainer's request for independent Claude CLI review and iteration.

In release/v0.3.0 at 19c05266 review Cut 52 revision 3, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (SHA-256 7debae2d, lines 10966-11323, 12759-12801, 23819-end), against sibling cut_review_52_rereview_1.md (6c7f8422) and the original review as needed. Read AGENTS.md, inst/design/rfc_cycle.md, the accepted helper bundles synthesis revision 2 and relevant source, tests, contracts, rules and timing methodology. The maintainer has now decided M1: "Gate every comparable operation against measured per-cell noise. Investigate every slowdown, and block any confirmed regression. Keep the 1.000 target."

Are the inputs independently right? Are round 2 findings addressed, and is there any remaining blocker to submitting the draft for acceptance? Respect NEEDS_TYPE_2. In Type 2 challenge the revised choices within scope, including the performance and locale dispositions. Distinguish actual blocking corrections from implementation evidence due later. Do not equate draft readiness with approval or implementation. Use read-only file and search tools inside this repository only. No shell, edits, delegation, implementation, commit or push. Return concise Markdown with one overall verdict, findings by severity and mode with file:line evidence if any, and verification limits. Do not write a file.

## Independent review

## Verdict: ready to submit after three small text patches (PASS_AFTER_PATCHES)

Revision 3 deals with every round-2 finding: M1-a to M1-e, F12-1 to F12-3, and T1 and T2. It also matches the maintainer's M1 decision. I found no design blocker and no `NEEDS_TYPE_2` item. The one Medium finding applies a rule the cut already states and needs no new design. Two Low findings and one Low wording point tidy up LDG-3373.

This is a judgement that the draft can be submitted. It is not approval, and it does not authorize implementation. Revision 3 was already the second correction round, so a fourth draft would be a third round, which goes to the maintainer under `rfc_cycle.md:333`. Because these patches are only wording, I recommend the maintainer applies or accepts them as part of acceptance rather than starting another review round.

## Are the inputs right? (Type 1)

I checked these against the source rather than taking the cut's word for them:
- **Locale defect:** deparse is the only text form (`R/determinism.R:48-50`), and the trusted read parses without `encoding=` (`R/strategy-extract.R:239`). So the locale defect is real, and refusing is a repair, not a waiver.
- **Timing harness:** the A/A, disposition and test-hook rules match the shared checker (`dev/bench/timing/check.R:16-19,68-76,104`) and the manual (`benchmark_methodology.qmd:341-356`). The 1.02 cap stays in `thresholds.csv` (`tickets.yml:11185`). The stricter limit is applied outside the four protocol files by `exchange.R` (`:11198-11204`), which fits the four-file rule (`benchmark_methodology.qmd:259`).
- **Noise statistic:** Cut 24's statistic (`dev/bench/v0_2_3_cut24_feature/exchange.R:40-52`, 256 swaps, R quantile type 7) carries over correctly to 12 pairs and 4,096 swaps.
  - Swapping every pair turns a ratio into its reciprocal, so the swap distribution is symmetric around 1. Any per-cell limit is therefore at least 1.000.
  - A quantile of 1 − 0.05/k can be resolved from 4,096 swaps for k up to about 200.
- **Version constants:** the three new rule-version names match the pattern in `contracts.md:3942-3947` (`tickets.yml:11136-11140`).
- **Condition classes:** the reused classes exist (`R/condition-reference.R:1011-1017`). The new class `ledgr_strategy_encoding_unsupported` goes beyond Section 8's four new classes (`synthesis_v2.md:485`). That is allowed because the cut records its reason (`tickets.yml:11053-11065,11122-11125`).

## Round-2 findings

| Finding | Status | Where |
|---|---|---|
| M1-a | Fixed. Each window's limit is the 1 − 0.05/k quantile, with windows frozen first and no regrouping after the fact | `:11190-11197` |
| M1-b | Fixed. The evidence that can close a slow cell is named in advance; insufficient resolution blocks; a clean profile cannot rescue a failed gate | `:11205-11219` |
| M1-c | Fixed for preflight, construction and trusted recovery, and the "no optimization outside the cut" wording is corrected. Not extended to the other paths that gain new work (see P1) | `:11172-11173`, `:23910-23915` |
| M1-d | Fixed. `exchange.R` has a named path and its hash is bound to every record | `:11198-11202` |
| M1-e | Fixed. The composed branch uses only the accepted spellings, and if it cannot run that goes to the maintainer | `:11262-11264` |
| F12-1 | Fixed. Non-ASCII content is detected in the code itself, not the deparsed text; checks run in fresh Windows and WSL sessions in both directions | `:11042-11065`, `:23894-23901` |
| F12-2 | Fixed. The refusal has its own condition class | `:11122-11125` |
| F12-3 | Fixed. The shared deparse in feature and indicator fingerprints is recorded and traced without widening scope | `:24183-24186` |
| T1 | Fixed. Malformed declarations use `ledgr_invalid_args` | `:11121-11122` |
| T2 | Fixed. The pattern check is stated in `identity` | `:11139-11140` |

## Findings

**P1 [Medium, Type 2] The rule that new checks must be paid for on their own path is only checked on three paths, and elsewhere only when noise happens to show a slowdown.**
- **The rule:** "Pay for new mandated checks through improvements on the affected path" (`:11169-11171`).
- **Where it is checked:** only LDG-3375's third acceptance item checks it, and only for preflight, construction and trusted recovery (`:23910-23915`).
- **Where new work is added without a check:** LDG-3377 adds version and binding checks once per execution entry and once per worker, plus a digest comparison per candidate. These land on run, sweep, promotion and walk-forward (`:23995-24002`).
- **Why that matters:** the slow-cell review only starts when a ratio is above 1.000 (`:11206`). So on those paths the outcome depends on noise:
  - If noise reads at or below 1.000, a real unpaid cost closes without anyone looking.
  - If noise reads above 1.000, the cell probably blocks at the 86 gate. Profile samples every 10 ms cannot resolve a cost of a few milliseconds per entry in a run of about 3 seconds, and "insufficient resolution" blocks (`:11215-11217`). No offset was named in advance to fall back on.
- **Patch:**
  - Extend LDG-3375's third item to every path where the cut adds work: execution entry, workers, the per-candidate comparison, save and select, promotion and walk-forward. For each, name an offset on the same path or escalate before activation.
  - At the close that activates each cost, require call counts and per-call costs showing it is paid, whichever way the measured ratio falls.

**L1 [Low, Type 1] LDG-3373 does not match `timing_decision`.**
- **Timing:** LDG-3373 says to record the limits "before the first gate" (`:23845-23846`). The timing decision says "before product edits" (`:11194`).
- **Freeze list:** LDG-3373 freezes only the four protocol files (`:23839`). It leaves out `exchange.R` and the window definitions, which must be frozen before calibration (`:11193-11199`).
- **No home named:** nothing says where the window definitions and the frozen limits live. `protocol.md` is the natural home for the windows, because it is frozen before the A/A run. The limits file can sit beside `exchange.R`.

**L2 [Low, Type 2] Membership of the 89 window cannot be decided after the fact.**
- The 89 window is "composed and affected core flows" (`:11230`), but there is to be "no post-hoc grouping" (`:11195`).
- **Patch:** either list the cells in LDG-3373 or use the full core set. Also state that if a change touches a cell outside the current close's window, the cell is either escalated or held for the full matrix at 90. It is never added to a window later.

**L3 [Low, Type 1] Wording.** LDG-3373 asks to "demonstrate rejection of … a confirmed slowdown within noise" (`:23844-23845`). Neither the shared checker nor `exchange.R` can reject a ratio inside its limit; only the slow-cell review can. Reword it as a check of that review: plant a known amount of extra work below the limit and show the call counts and samples find it. Run this outside any gate record, because the checker refuses test hooks (`check.R:76`).

## Type 2: the performance and locale choices

- **Performance:** I accept the revised design as a faithful implementation of M1.
  - A looser per-cell timing limit plus mandatory profile and call-count review of every ratio above 1.000 is consistent: the wall-clock gate catches large changes and the attribution catches small ones.
  - The cost is a real chance of noise-only failures. With about five windows at a nominal 5% each, I estimate about one in five that the cut hits at least one. Each such failure needs a recorded maintainer disposition (`check.R:68-75`). The cut says so (`:11195-11197`). I treat this as a cost the maintainer accepted with the 1.000 target, not a defect.
- **Locale:** the choice holds and needs no new decision.
  - On the supported R floor, Windows sessions are UTF-8, so the refusal mainly affects C/POSIX sessions.
  - The re-check shows content is lost there on both platforms (`:11047-11049`), so refusing is the only exact option.
  - Admitting ASCII in every locale with identical digests fits S5 and S6. There is no locale key and no second identity.

## Evidence due later (not blocking)

- The locale controls should include a provider set mixing upper and lower case, checked under C and UTF-8 collation. LDG-3375 only says "sorted" (`:23903`). The code base sorts in radix order (for example `R/strategy-preflight.R:372`), so this is a check rather than a gap.
- Tests that rebuild non-ASCII strategies must expect the refusal when the session is not UTF-8, for example on hosted CI.
- Results still to come: the A/A calibration record, the frozen limits, the per-path cost measurements and all workstream closes.

## Verification limits

- I worked read-only with no shell. I did not compute SHA-256 7debae2d or 6c7f8422, and I ran no test, probe, checker, A/A replay or locale check. The numbers the cut reports (2280 expectations, the A/A results, the swap replays, the WSL observations) are its own claims, not results I reproduced.
- The noise-failure estimate assumes independent windows and the k values the cut implies; `matrix.csv` does not exist yet.
- I read the cited parts of the synthesis, the contracts, the manual, `rfc_cycle.md` and `AGENTS.md`, not the whole of each. For tickets I read only the cut's line ranges.
