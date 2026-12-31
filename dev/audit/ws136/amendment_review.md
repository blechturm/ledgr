# WS136 amendment: independent close review

Codex Astra, high effort, clean context, 2026-12-31. Subject: `90f60835e`.
Type 1. Verbatim.

## Round 1

CHANGES_REQUIRED

## Blocking findings

1. **`R/backtest-results.R:946–949` — incorrect capital with missing equity.** DuckDB `ARG_MIN` and `ARG_MAX` skip NULL values. With stored equity `NA,111,109,110,112`, summary reports initial equity $111.00 while overview correctly reports unavailable. A missing final value similarly substitutes $110.00. Use ordered `FIRST` and `LAST` that retain NULLs.

2. **`R/backtest-results.R:513–517,549` — incorrect drawdown across missing equity.** For `110,NA,109,110,112`, overview reports −0.91%, while `ledgr_compute_metrics()` and summary report 0.00%. SQL running maximum ignores the missing observation. Call the existing `compute_max_drawdown()` on the already ordered equity vector.

3. **`R/backtest-results.R:631–635` — lost corruption refusals.** With either negative scheduled-skip count or damaged schedule hash, the old overview refuses with `ledgr_schedule_identity_mismatch`. The candidate prints DONE. I reproduced both against the old and new methods. Restore the existing conditional schedule validation without printing its result.

4. **`R/backtest-results.R:631–635` — lost diagnostic refusal.** On a bar-native run without completion evidence and with a missing diagnostic summary, the old overview refuses with `ledgr_diagnostic_corrupt`. The candidate prints financial results. Retain the diagnostic-summary integrity read when no other retained reader performs it.

5. **`R/backtest-results.R:1005–1017,1059–1080` — recorded valuation stop disappears.** Removing only the completion row from a stopped run leaves the valuation diagnostics intact. Both old displays identified AAA, the stop pulse and reason. Both new displays omit them. Use the existing valuation stop evidence when completion is unavailable, preserving the coverage warning and existing metric eligibility.

6. **`R/backtest-results.R:1063` — false early-stop explanation.** I triggered `risk_mark_unavailable` on the final pulse. Requested and valued windows were identical and all four equity rows existed. Both displays nevertheless said the run stopped early. Say “Annualized metrics withheld because the run is incomplete.” Keep the existing withholding decision.

7. **`R/backtest-results.R:1026–1037` — finite returns displayed as infinity.** A genuine two-pulse run with equity $1.00 and $16.55 produced finite annualized return `1.371183e+307`. Both displays printed `Inf%`. Use an overflow-safe scientific percentage representation when fixed-point formatting cannot fit or multiplication would overflow.

8. **`R/valuation-summary.R:64–66`, `R/backtest-results.R:1061–1079` — assumed knowledge omitted.** A bar-native dividend with omitted knowledge time credited $2.00. Its sealed family recorded `knowledge_assume_effective`, but neither display disclosed it. This gap also existed before the amendment. Carry the applicable corporate-action assumption into the financial disclosures using the existing fact evidence.

9. **`R/backtest-results.R:1052` — misleading mixed economic outcome.** A held supported dividend posted $0.50 alongside one unsupported fact. Both displays said supplied effects were not represented. Change to “Some supplied effects were not represented.”

10. **`R/backtest-results.R:1145`, `R/corporate-action-results.R:585,614` — incomplete printed actions route.** The focused actions value has no registered print method. It prints a raw list and a truncated terminal-outcomes tibble. The old summary printed each outcome, proceeds and label. Connect the existing corporate-action renderer to the focused value and protect its output.

11. **`R/sizing-evidence.R:225–234` — displaced raw-target explanation.** The old compact print explained unavailable sizing intent from raw quantity targets. The focused print shows only unavailable-decision counts. Retain the existing conditional explanation in the focused sizing print.

12. **`tests/testthat/test-plan-and-result-disclosure.R:63–83,96–145`, `test-corporate-actions-and-valuation.R:367`, `test-persistence-completion-evidence.R:291–301` — weaker disclosure protection.** Wrong focused valuation state, history values, an invented assumption warning and a falsely labelled first-pulse window survived their affected tests. Pin the displaced evidence in the focused views and assert the actual no-valuation table labels at each width.

13. **`dev/audit/cut58/ws119/gallery_replay.R:254–283,337–339` — replay loses return-basis protection.** An incomplete summary with the prefix heading removed and both windows deleted passed the candidate gate. So did moving status below the return. Require the expected coverage basis and status precedence in the existing candidate check.

14. **`dev/audit/ws136/verify.R:70` — fault verification no longer runs.** Execution stopped copying nonexistent `fixtures/ws136-displays.txt`. Copy `fixtures/result-displays/displays.txt` with its directory structure and rerun the controls.

## Eight answers

**1. Numbers — fail on the exceptions above.**
- Normal run matched stored equity $100 → $99, return −1%, drawdown −2%, one closed trade.
- Opening positions with a three-period calendar and 3% risk-free rate matched $10 cash, $20 initial equity, $25 final equity, 25% total and annualized return, −13.64% drawdown and Sharpe 0.637513.
- Intraday run matched all figures and the same classed cadence warning and message.
- Stopped, first-pulse stop and single-valued-prefix runs matched admissibility. No valuation invented. A standalone one-pulse run is refused by the existing execution rules.
- Genuine write-off to zero and initial zero equity were exercised. All-zero equity makes the existing metric producer return infinite drawdown with a warning. Both renderers show unavailable, but overview suppresses that arithmetic warning.
- Missing completion alone retains annualization as required. Missing equity discrepancies are findings 1–2.

**2. Nothing lost — incomplete.** I read the old methods at `bc6e57f19`. Their three production files are unchanged at `76a44fc49`.
- Run ID, status, periods, return basis, capital, return, drawdown and trades remain in the financial displays. Opening positions remain in `ledgr_results(bt, "ledger")`.
- Risk-free rate and label, annualization, volatility, Sharpe, win rate, average trade, time in market and final exposure remain in summary. Full calendar arithmetic and annual-rate units remain in `ledgr_metric_context(bt)` and printed metrics.
- Requested/achieved bounds, last valuation/execution, reason, IDs, exposure and basis move to focused completion. Run info retains explicit performance classification and empty stop fields.
- Cash refusals retain the explanation call and diagnostics route. Known zero is intentionally silent.
- Current/stale/frozen/stopped state, universe, assumed families and reasons, horizon, exhaustion, mark counts, ages, frozen values/weights, worthless-return bound and history settings remain in focused valuation.
- Policy settings, identities, exercised choices, refusal quantities/counts, cash, exposure, dispositions, realized P&L, unsupported facts and omitted-value estimates remain in the actions list. The terminal-outcome print loses visible detail as described above.
- Decision clock, currency, aggregation, sizing counts, pooled/minimum/last coverage, exposure clock and rounding/value diagnostics remain in focused sizing. The raw-target reason is recoverable by selecting diagnostic `reason_code` and `reasons`, but absent from its advertised focused print.
- Fill convention/version, schedule and decision/skip counts print in run info. Clock, quantity steps, warmup and off-session findings remain in summary. The sizing-verbs scope sentence prints on the experiment and plan.

**3. Wording — partial.** All seven reason-specific sentences fit their fold and settlement branches, including mixed terminal batches and refused dividends. The generic withholding explanation fails on final-pulse risk stops. Recorded exposure times and diagnostic IDs supply stop details. Reconciliation correctly leaves time unrecorded in completion. Unknown exposure, zero, inapplicable exposure and withheld metrics remain distinguishable.

**4. Order and disclosure — partial.** Mandatory frozen/terminal warnings precede returns. Stale and frozen together, assumed session knowledge, undeclared basis, missing events, held and sealed refusal counts, and unavailable cash evidence were visible in both displays. Exceptions are findings 5, 8 and 9.

**5. Presentation — partial.** Ordinary outputs, negative amounts, long run IDs and many affected IDs worked at 48/80/120. Live, reopened and saved prints matched. Offline printing passed with the connection opener forbidden. Large amounts and percentages break alignment and width. A finite annualized percentage produced a 120-column overview line at width 48 and blank padding lines in summary.

**6. Tests — substantive gaps.** All nine topic files passed, **2,369 expectations**, debug on. The removed assertion text is accounted for in the two-stage expectation record. The fixture reader relocation is absent from its inline diff. New stop witnesses are described separately. Economic arithmetic, persisted-value and refusal-class assertions remain. Displaced printed evidence has weaker protection.

| Independent planted output | Result |
|---|---|
| $71 instead of $70 capital | Caught |
| 82.57% instead of 28.57% exposure | Caught |
| Zero volatility instead of withheld | Caught |
| Wrong frozen declaring argument | Caught |
| $50 instead of $20 affected exposure | Caught |
| Sizing route instead of completion | Caught |
| 4.28% instead of 427.73% annualized return | Caught |
| Opening Cash instead of Initial Equity | Caught |
| Nine-session default price carry | Missed |
| FROZEN instead of CURRENT in focused valuation | Missed |
| Missing price-carry label | Missed |
| Invented assumed-worthless warning | Missed |
| Valued instead of Requested at width 48 on first-pulse stop | Missed |
| Observed instead of Requested in summary | Missed |
| Held heading instead of sealed heading | Missed |
| Incorrect exposure-basis suffix at width 120 | Missed |

These are results of the affected witness tests. Exact whole-block comparisons demonstrably still fail. The separate gallery also missed missing prefix evidence, late status and displaced cash warnings.

**7. Contracts, help, NEWS — inconsistent.** Initial equity is correctly defined in both main help pages and contracts, including its denominator role and possible difference from pre-execution wealth. Update `contracts.md:1588–1589,1666–1668,2804–2806,4096,4279` for the actual disclosure routes, `man/ledgr_valuation_summary.Rd:44–60` for obsolete point-in-time and STOPPED promises, and `NEWS.md:340` for the removed `ledgr_run_completion()` accessor.

**8. Scope — otherwise clean.** No public export, argument, selector, dependency, storage-format, metric-kernel or fold change. Canonical accounting replay remains. The added summary capital and completion run ID are within scope. The dropped validation paths require restoration.

## Notes

- A single instrument named `A, B` appears as two apparent IDs in the financial stop sentence. Focused completion quotes it correctly. Reuse its quoting rule.
- The incomplete-run summary and focused completion trust stored achieved bounds. Deliberately corrupting those bounds made them disagree with the equity-derived overview. Existing reopen validation rejects that damage.
- The proposed C2 selector remains unimplemented as authorized.

## Not checked

Full suite, combined platform qualification, historical two-library gallery, production documentation render, independent timing campaign and maintainer visual acceptance. All execution used the review folder and the specified R version. The checkout was unchanged.

### Disposition by the release lead

Findings 1 to 7 and 9 to 14 and the quoting note are accepted for correction
round 1. Finding 8 (assumed announcement dates on a bar-native run) existed
before the amendment and adds a disclosure to runs that never had one: it goes to
the maintainer and is not part of this round.

## Confirmation of round 1

Subject: `3f523a70c`. Same reviewer. Verbatim.

CHANGES_REQUIRED

**Round 1 confirmation at `3f523a70c`**

1. CLOSED — Missing first and last equity remain unavailable in both displays.
2. CLOSED — Interior missing equity gives 0.00% drawdown, matching the metric producer.
3. CLOSED — Negative scheduled skips and damaged schedule hashes restore `ledgr_schedule_identity_mismatch` live and reopened.
4. CLOSED — Missing and damaged diagnostic summaries restore `ledgr_diagnostic_corrupt` across all 12 applicable combinations tested.
5. CLOSED — Removing completion retains the valuation stop, timestamp, instrument and coverage warning without changing metric eligibility.
6. CLOSED — Final-pulse risk refusal correctly describes incomplete performance despite identical windows.
7. CLOSED — The finite annualized return prints `1.37e+309%` in both displays at all three widths.
9. CLOSED for both financial displays on the mixed witness. The new focused print has a separate defect below.
10. CLOSED — Focused actions prints terminal outcome, proceeds and label, returns invisibly and prints offline.
11. CLOSED — Focused sizing restores the raw-quantity-target explanation.
12. **OPEN** — `tests/testthat/test-corporate-actions-and-valuation.R:110–114` accepts a false sealed-refusal heading. Assert each financial-summary heading with its corresponding counts.
13. CLOSED — The gallery rejects missing prefix evidence, wrong basis, wrong stop code, late status and displaced cash warnings. Clean control passes.
14. CLOSED — `verify.R` completes. Nine clean witnesses pass and all 16 supplied mutations fail.
Quoting note CLOSED — Both financial displays correctly quote the single instrument `"A, B"`.

**Original planted outputs — 7/8 caught**

Caught — Nine-session price carry, FROZEN for CURRENT, missing price-carry label, invented assumed-worthless warning.
Caught — Valued for Requested at width 48, Observed for Requested in summary, incorrect exposure-basis suffix at width 120.
Missed — Held for Sealed in financial summary, four substitutions and all 66 expectations passed. `verify.R:190` mutates focused actions instead.

**New blocking findings**

- `R/backtest-results.R:1037–1042` — $100,000,001 and $100,400,000 both print `$1.00e+08` despite a 0.40% gain. A synthetic 100,000,001 closed-trade count prints `1.00e+08`. Preserve fixed amounts when they fit and exclude counts from scientific rounding.
- `R/corporate-action-results.R:595` — Focused actions says supplied effects were unrepresented while also reporting $0.50 posted. Use the corrected qualified sentence here too.
- `R/backtest-results.R:1068` — A sole unsupported dividend with zero posted cash is called “partly unsupported.” Use wording valid for both wholly and partly unsupported effects.
- `tests/testthat/test-completion-and-valuation-disclosure.R:413–422` — Changing the overview declaration from freeze to refuse passed all 35 expectations. Restore the explicit declaration check on joined warning lines.
- `tests/testthat/test-corporate-actions-and-valuation.R:376` — An invented assumption-backed session notice passed all 19 expectations. Restore rejection of assumption notices while allowing the routine Warnings heading.

**Expectation table — incomplete as a description of changed protection**

All 33 changed existing tests have rows. The 4,148-line inline diff matches Git apart from trailing whitespace. Five wholly new witnesses appear only in the diff.
- Rows 7, 9–12 omit the timing-version absence becoming N/A, relaxed over-width argument check, removed combined status-header check, relaxed diagnostics-route exclusion and removed independent summary-window comparisons.
- Rows 12 and 14 omit removal of the eight-line, nonempty, 80-column lead limits. Row 14 also omits the lost freeze declaration check and ordering moving from before capital to before return.
- Row 17 omits the added strict quantity-refusal sentence assertion. Row 23 claims assumption-detail ordering that the test does not establish. Row 24 omits its narrowed warning exclusion.
- Row 27 omits removal of the overview endpoint exclusion. Substituting Observed for Requested in overview passed all 91 expectations.
- Rows 28–31 omit reduced per-width horizon coverage, movement of the no-assumption check to focused valuation, reversal of overview clock presence and removal of schedule ordering checks.
- Rows 32–33 omit removed intraday clock, sizing and calendar expectations, and describe route ordering where only the Further details heading is checked.
- Row 36 drops reopened overview calendar protection and changes the summary default marker. The table describes only the retained surfaces.
- No removed economic arithmetic, persisted-value or refusal-class assertion found. The maintainer retains disposition of the table.

**Not checked** — Finding 8, full suite, platform qualification and historical two-library gallery. No checkout changes.

### Disposition by the release lead

All open points are accepted for correction round 2. Finding 8 of round 1 joins it:
the maintainer included the disclosure in v0.3.0 (fortieth message, 2026-12-31).

## Confirmation of round 2

Subject: `60e9f0460`. Same reviewer. Verbatim.

CHANGES_REQUIRED

**1. Round 1 outstanding points**

- CLOSED — Held for Sealed in financial summary now causes four failures. All 66 clean expectations pass.
- CLOSED — Changing `exhausted = "freeze"` to `"refuse"` causes two failures.
- CLOSED — The invented assumption-backed session notice causes one failure.
- CLOSED — Observed for Requested in the overview causes three failures each on first-pulse and later stops.
- CLOSED — $100,000,001 and $100,400,000 retain their cents and remain distinct. The synthetic 100,000,001 trade count prints exactly.
- CLOSED — Mixed and wholly unsupported effects receive accurate qualified wording, including focused actions.

**2. Corporate-action knowledge times**

- PASS — Twelve cases across both clocks, all three widths, live and reopened, with saved summary and actions printed offline.
- The bar-native notice appears exactly once per applicable financial display. Declared-session displays name the family exactly once.
- Evidenced, unfillable and absent knowledge cases remain silent. Mixed provenance and unheld assumed actions disclose correctly.
- Changing only the family header in memory switched disclosure in both directions without changing metrics or completion.
- The wording establishes neither look-ahead nor economic impact. Help and contract agree. No ingestion, settlement, calculation, storage or admissibility change found.

**3. New findings**

- **BLOCK — `R/backtest-results.R:1037–1042`** — The precision problem moves to $1 trillion. A genuine $1,000,000,000,001 to $1,004,000,000,000 run prints identical `$1.00e+12` balances despite a 0.40% gain. Retain more significant digits in scientific currency output.
- **BLOCK — `test-plan-and-result-disclosure.R:100–102,157`** — The membership witness no longer reads financial summary, allowing an invented assumption notice there. Restoring the original summary exclusion caught both substitutions. Keep that exclusion alongside focused valuation.
- **BLOCK — `test-completion-and-valuation-disclosure.R:440–451`** — Moving both summary declarations below opening cash passed all 44 expectations. End the declaration search before opening cash, as the table claims.

**4. Expectation table**

- All 33 changed existing tests and six new tests have rows. The 4,241-line inline diff matches Git apart from trailing whitespace.
- Row 14 overstates summary declaration ordering. Row 29 obscures the removal of financial-summary assumption protection. Correct both before approval.
- Row 41 omits the two new missing-equity warning expectations.
- Row 44 overstates parity coverage. Reopening checks overview and summary, while offline checking covers financial summary alone.

**Notes**

- Crossing the scientific threshold produced a 51-column summary capital row at width 48. A negative synthetic pair reached 52.
- Duplicating the new bar-native notice passed all 25 witness expectations independently in overview and summary. Actual output is correct. Count occurrences as the declared-session branch does.
- `amendment.md` reports 16 planted faults despite 17 in the updated witness log.

**Not checked** — Full suite, platform qualification, historical gallery and independent timing. Checkout unchanged.

### Disposition

The maintainer approved a third round on 2026-12-31, limited to tests, the
expectation table and records. No package code changes.

- The precision of balances from $1 trillion is a known limit: they print
  rounded in scientific form, and may run a few characters over at width 48.
  The stored values are exact.
- The two test findings, the four table rows and the other two notes are
  accepted for the round.

## Confirmation of round 3

Subject: `cf1222058`. Same reviewer. Verbatim.

CHANGES_REQUIRED

**1. Scope** — Confirmed. No changes under `R/`, `man/`, `NAMESPACE`, `inst/` or the display fixture. Only three tests and four audit records changed.

**2. Original planted outputs** — All caught. The three clean witnesses passed 103 expectations.
- Invented assumption-backed notice in financial summary — two failures.
- Both declarations below opening cash at width 120 — two failures.
- Duplicate bar-native notice — one failure independently in each financial display.

**3. Expectation table** — All 39 rows accounted for. The 4,252-line inline diff matches Git apart from trailing whitespace.
- Rows 29, 41 and 44 accurately describe the corrections.
- Row 14 omits the newly lost ordering protection described below. No other materially misleading row found.

**4. New blocking defect**
- `tests/testthat/test-completion-and-valuation-disclosure.R:450` — Moving both declarations above the warning, leaving “see below” pointing to empty assumption details, passes all 44 expectations. Round 2 caught it.
- Smallest fix — Search `shown[seq.int(details + 1L, opening_cash - 1L)]`. Verified in scratch that all 44 clean expectations pass and both misplaced versions fail.

**Notes** — The recorded mutation count is corrected to 17.
**Not checked** — Anything outside the requested round. Checkout unchanged.

### Disposition

Closed. The maintainer approved the 39 rows of the expectation table and the
reviewer's one-line test correction together on 2026-12-31. The line is applied
as written. The release lead reran the topic file (645 checks pass) and planted
both wrong orders on copies: details below opening cash and details above the
warning each fail six checks.

## Confirmation of the six presentation refinements

Subject: `33881dbbf`, authority: forty-first and forty-second messages. Same reviewer. Verbatim.

CHANGES_REQUIRED

**1. Data limitations — one blocking wording issue.**
- `R/corporate-action-results.R:606,620`, `R/backtest-results.R:1078,1089` — A supplied bankruptcy fact stopped settlement of a held position, yet both displays said no economic events were supplied. With an unrelated unheld dividend they said no held instruments were affected. Reproduced both contradictions against the previous version too. Qualify these statements as referring to corporate-action facts.
- An unheld lifetime fact alone does not establish an omitted portfolio effect. The narrower wording also resolves that ambiguity.
- The other tested states retained their substantive disclosures. Declared, assumed-default and undeclared bases remained distinct. Knowledge assumptions appeared once in each applicable financial display.
- No hidden double-counting risk found from requiring positive credited cash. Zero postings, refusals and unheld facts add no cash. Mixed unsupported facts with a positive credit still trigger the warning.

**2. Labels — PASS.** All 258 missing-label occurrences across 20 cases and three widths ended at the percentage column. Qualifications remained visible. Numerical rows without missing values matched the base.

**3. Refusals — PASS.** Singular, plural, silent zero and explicit unavailable counts worked. Codes and diagnostic routes remain.

**4. Completion — PASS.** Last Execution matched the fill timestamp, showed `none recorded` without fills and disappeared without completion evidence. Both wording forms share one mapping. Seven known codes, unknown and missing codes passed, including width 48 and offline printing. Both valuation fields remain accessible and validated.

**5. Tests — four original plants caught.**
- Suppressed credited-cash warning, shifted N/A, plural for one refusal and substituted risk reason code all failed their witnesses. Clean controls passed 612 expectations.
- **BLOCK — `expectation_changes.md:16`** claims the assumed-family notice is checked inside Data limitations. Moving it above the heading passed all 33 expectations. Assert heading-before-notice ordering in `test-plan-and-result-disclosure.R:83–88`.
- `expectation_changes.md:7–8` attributes focused completion blocks to the first-screen test. They belong to the quoted-refusal test. Move that description and record its added endpoint assertions.
- All 14 affected test cases have table rows. No substantive economic or persistence assertion disappeared.

**6. Scope — PASS.** No calculation, accounting, storage, API, evidence, validation or additional-read change found. Updated help, contract and NEWS agree with the implementation.

**Notes** — Focused actions omits WS12 update 87’s final interpretation reminder. Both financial displays include it. The existing DONE reopen path skips terminal equality validation, whereas direct validation and incomplete reopen reject either damaged timestamp.

**Not checked** — Full suite, platform qualification and final visual acceptance. Checkout unchanged.

### Disposition by the release lead

Accepted, with a narrower fix for the wording. The maintainer chose `No economic
events were supplied.` because it is asset-neutral, so it stays wherever it is
true. Only a run that stopped at a recorded terminal event says `No other
economic events were supplied.` The `none` state had corporate actions, so it
names them. The two test points and the focused-actions reminder are accepted.
The skipped equality check on reopening a completed run existed before and is
outside this work.

## Confirmation of the terminal-stop correction

Subject: `0b1f758e5`. Same reviewer. Verbatim.

CHANGES_REQUIRED

1. **Partially closed.** Overview and summary correctly distinguish both bankruptcy cases at 48, 80 and 120 columns. The unrelated-dividend wording is accurate in all three views. The maintainer’s original sentence remains elsewhere.
- **BLOCK — `R/corporate-action-results.R:622`** — Focused actions still says “No economic events were supplied” after a recorded bankruptcy stop without corporate-action facts. Pass the already-read completion stop to the wording helper and assert the focused headline.

2. **Closed.** Moving the assumed-family notice above its heading caused six failures. All 33 clean expectations passed.

3. **BLOCK — `expectation_changes.md:21`** — “Every terminal stop” incorrectly includes the unheld-dividend case. Restrict that claim to stops without corporate-action facts and state the alternative wording. All 15 affected tests have rows. No other materially misleading row found.

4. No additional substantive defect or lost check found. The focused-actions interpretation reminder is restored.

**Not checked** — Full suite and unrelated behavior. Checkout unchanged.

### Disposition by the release lead

Both points accepted. The focused view covers corporate actions only and does
not carry the stop, so it says `No corporate-action facts were supplied.` This
is true for every run and needs no new returned field. The table row now names
the wording of each display.

## Final confirmation

Subject: `36e892cf4`. Same reviewer. Verbatim.

PASS
1. Both bankruptcy cases display truthful wording in overview, summary and focused actions at 48, 80 and 120 columns.
2. Both revised expectation-table rows accurately describe their tests. All 80 targeted expectations passed.
3. No new defect or lost substantive check found in `0b1f758e5..36e892cf4`.
Both open points are closed. Checkout unchanged.

### Disposition

Closed. The maintainer approved the 15 rows of "Changes since the approval" on
2026-12-31. The final visual acceptance is still open.
