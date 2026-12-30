<!-- Independent Type 1 close review of WS136 at 610130b4a. Fresh Codex session, 2026-12-30. Verbatim, with the local home-directory prefix replaced by <home>/. -->

# WS136 close review

**CHANGES_REQUIRED** at `610130b4a` for Cut 72, LDG-3467 and LDG-3468. Reviewed by an independent Codex session conducting the Type 1 close. I did not implement WS136.

## Findings

1. **Blocks close · Product patch.** Focused completion sends the entire affected-ID list through a prose wrapper (`R/availability-results.R:291–307`, `R/display-text.R:202–218,369–379`). On a real stopped run with one 64-character held ID, `print(completion)` produced a 64-column line at width 48. With many affected instruments, the same path adds an R loop over the list’s words and repeatedly grows the output vector. The smallest patch is to change only the focused affected-ID entry to emit width-bounded continuations from the ID vector in batches. Add a stopped-run witness that reconstructs the exact IDs and checks the line widths.
2. **Blocks close · Test-only patch.** The 39 existing failures and one follow-on error remain for maintainer disposition (`dev/audit/ws136/implementation.md:200–219`). Apply the layout replacements below while retaining the evidence assertions, then run the affected topics. The formal close also awaits the retained-tree qualification required by `cut72_proposal.md:572–587`.
3. **Advisory · Documentation-only patch.** `NEWS.md:109` and `man/print.ledgr_backtest.Rd:21` describe the overview as opening with status or run ID. In the assumption-backed capture, the warning and declaring arguments come first. Qualify the opening sentence in NEWS and the roxygen source at `R/backtest-results.R:610`, then regenerate that help page.

## Acceptance checks

- **LDG-3467 overview.** The captures at 48, 80 and 120 show the warning first when applicable, a lossless long-ID block, the exact status and stop code, and the callable completion route immediately after the complete non-DONE status. The header uses equity bounds, including `no valued pulse` for the first-pulse stop. Opening cash, final equity, return, drawdown and `Closed Trades` stay together with Cut 64’s achieved-prefix labels. The cash count appears once, and positive counts have both routes. The quoted first-refusal call evaluates to the independently selected diagnostic.
- **LDG-3467 disclosures and evidence.** The captures keep economic events, price basis, valuation, D1(a)’s joined `Point in time` entry, applicable history policy, execution clock, sizing, exact schedule lines when scheduled, metric calendar and the summary route. The STOPPED headline keeps its pulse and holdings. The action fixture shows one held refusal and two sealed refusals by the stored reason. The recorded base control misses both counts. The role-aware replay records 27 base and 30 candidate passes. I reran its five red controls and separately confirmed that missing or incorrect candidate summary return basis fails.
- **LDG-3468 lead and completion.** The captured leads reach at most six nonblank lines and 80 columns. The stopped long-ID case clips only the ID and restores it below the lead. F2 works for empty and nonempty intraday prefixes, with full endpoints in Completion Evidence and withheld reasons in the metric sections. The focused table uses the four correct endpoints and separates last valuation from execution. The evidence distinguishes complete, incomplete, unavailable, zero, unknown and inapplicable. The affected-ID exception is finding 1.
- **Scope, offline and D2(b).** The diff preserves the public interfaces, returned values, metric and comparison semantics, identity, persistence and stored format. It reuses WS135’s display helpers. Explanation, snapshot and pulse prints are untouched. The saved-summary and focused-completion prints made zero opener calls after close, rename and RDS round-trip. The `summary(bt)` control raised `forbidden_read` after one call. The overview keeps its existing read and cleanup scope. The full-summary Completion Evidence section and run-info output matched byte for byte across both pins on the same saved stopped run.
- **Performance and documentation.** R1 rendering is affected. The value producers and store reads are unchanged, and the other matrix cells have no identified path through the changed renderers. The affected-cell record should include the focused ID loop until it is removed. D1(a)’s contract sentence retains the summary clause and the no-assumption-label rule. The changed help page parses and describes the routes and refusal counts.

## Legacy expectations for maintainer disposition

Line numbers are from `1c07054f8`. Each replacement is test-only.

| Existing group | Classification and replacement |
|---|---|
| Completion `193,203–205` · 4 | Superseded by proposal lines 455–479 and F2. Check the combined run/status entry and compact window. Keep the exact stop code and the endpoint detail below the lead. |
| Completion `207–208,217–219` · 2 | Superseded by lines 340, 364–367 and 466–469. Check the count-first text and exact count once. Keep the separate valuation instant and holding assertion. |
| Completion `222–229` · 1 + error | Superseded by lines 325–339. Find the end of the status entry, check adjacency and evaluate the bare route. Keep equality with the completion value. |
| Completion `231–234,248–249,263–264` · after abort | Lines 327–353, 418–421 and 463–465 support the proposed replacements. Join the STOPPED entry and keep its pulse, holdings and once-only checks. Use the long stopped ID for clipping and restoration. Keep the DONE header and absence of the completion route. |
| Completion `288–292` · 4 | Superseded by lines 330–332, 340, 463–469 and 521–522. Check the recorded DONE status, explicit unavailable evidence and unavailable count in both views. Keep typed missing values and route absence. |
| Completion `346` · 24 | Superseded by lines 340–347 and 409–417. Assert a separate diagnostics route and parse the joined call. Keep live/reopened parity, exact counts, primary-reason selection, first instrument and decision time, and the explained outcome and reason. |
| Persistence `107` · 1 | Superseded by lines 484–485 and 531–533. Check `Performance: unavailable` and the unavailable count. Keep the typed missing and corruption-refusal assertions. |
| Plan `93–94,97` · 2 | Superseded by D1(a), lines 765–779. Compare each complete joined entry. Keep the exact fixed-basket and membership text, horizon and evidenced-run assumption check. |
| Result reads `503–504` · 1 | Superseded by lines 62–64 and 327–336. Check both endpoints to the second in the UTC header. Keep the independent `Closed Trades` count. |

I read the accepted proposal and review, maintainer decisions, register, repository rules, optimization guide, implementation record, diff, measurement matrix and all three capture widths. I ran serial, debug-on R 4.6.1 single cases from exported source with an existing native library and scratch storage. Reverting the cash wording failed 12 assertions. Restoring the nonempty-window bypass failed six and produced an 88-column lead line. I reproduced 31 legacy failures and the indexing error directly and classified the rest from the assertions and recorded results. The checkout stayed clean. The paired R1 rerun, Cut 65 reconciliation, full debug suite, debug comparison, build, check and renders remain outside this review.
---

<!-- Focused confirmation of the corrections at 552b0ccd0. Fresh Codex session, 2026-12-30. Verbatim, local home prefix redacted. CHANGES_REQUIRED: several replaced assertions still accept incorrect output. -->

# WS136: focused confirmation of the corrections

**CHANGES_REQUIRED** at `552b0ccd0`. The formatter correction and all six topic files passed. Several assertion groups still accepted incorrect output in isolated tests.

## 1. Finding 1

The focused print recovered the exact ordered IDs and stayed within 48, 80 and 120 columns for one 64-character ID and for 97 IDs. The witness passed 16/16 checks. Restoring the old print method in memory produced two failures at width 48, with lines of 64 and 60 columns.

The loop over words is gone. The formatter splits long IDs in vector batches. The `610130b4a..cbba88f49` R diff changes only the focused affected-ID entry at runtime. All prior capture lines are unchanged.

## 2. Finding 3

NEWS, the roxygen source and the help page now correctly put the assumption warning and its declaring arguments before the overview header. The help page’s existing list of valuation headlines still omits `STOPPED`.

## 3. The nine groups

The test diff stayed within the nine approved groups. No fixture or setup changed. Typed missing values, unavailable and zero counts, unknown execution and exposure, and inapplicable exposure basis remain distinct.

- **Completion 193, 203–205.** Exact ID, status, stop code and compact window. Both full UTC windows are compared in order below the lead. Lead width, line count and blank-line checks remain.
- **Completion 207–208, 217–219.** The exact count of two appears once. The STOPPED pulse, `AAA` holding and other once-only checks remain.
- **Completion 222–229.** The joined status and valued period match exactly. The unique bare completion call immediately follows and evaluates to the expected completion value.
- **Completion 231–234, 248–249, 263–264.** The joined STOPPED entry retains the pulse and holding count. Clipping and restoration are covered on the stopped fixture, but a second restored `Run ID:` line passes. The DONE check also accepts `Completion Evidence: summary(bt,what="completion")`.
- **Completion 288–292.** Persisted DONE, typed missing values, the exact unavailable count and absent refusal routes remain asserted. The test selects its header check by looking for `Performance Metrics:`. An overview that drops its valued period and adds that heading passes.
- **Completion 346.** Counts, live/reopened parity, primary reason, affected IDs, first refusal instrument and timestamp, and explained outcome and reason remain asserted. The joined command is compared exactly and evaluated. The check accepts a bare call without `First cash refusal:`, and the separate wrapped-call witness accepts a break immediately after `ledgr_run_explain(`.
- **Persistence 107.** The exact unavailable print replaces the substring check. Typed missing values, live/reopened evidence, persisted INCOMPLETE and every corruption refusal remain asserted.
- **Plan 93–94, 97.** The joined fixed-basket and membership entries match exactly, with ordering, indentation, uniqueness, horizon and evidenced-run assumption checks retained.
- **Result reads 503–504.** Both UTC endpoints and the independent closed-trades count of one remain exact. The new normalization accepts an unnecessary header split at 80 columns. The unchanged width sweep accepts `FAILED` at 48 columns when the timestamps are correct.

## 4. Topic results

| Topic | Passed |
|---|---:|
| Completion and valuation disclosure | 919 |
| Corporate actions and valuation | 190 |
| Persistence completion evidence | 183 |
| Plan and result disclosure | 113 |
| Result reads and explanations | 863 |
| Standard metrics | 90 |
| **Total** | **2,358** |

Zero failures, errors, warnings or skips across 80 cases. I ran the six topic files, the corrected and reverted witness, and the incorrect-output controls serially in debug-on R 4.6.1 from the `552b0ccd0` scratch export, reusing the existing native DLL. R finished at 14:06 local time. The checkout was untouched.

I read the close review, the full Fourteenth message, the implementation table, both diffs, the relevant Cut 72 layout requirements, and the NEWS, help and capture evidence.
---

<!-- Second focused confirmation, of correction round 2 at 0583a4a37. Fresh Codex session, 2026-12-30. Verbatim, local home prefix redacted. CHANGES_REQUIRED: seven of fifteen independent incorrect outputs still pass. A third correction round is the maintainer's to dispose. -->

CHANGES_REQUIRED

1. **Previous findings.** At `0583a4a37`, all eight unmodified control cases passed and all fourteen recorded incorrect outputs triggered assertion failures. This includes the six false accepts from the previous confirmation. The focused print passed 16 checks and rejected the old 64- and 60-column lines at width 48. The excluded `FAILED` weakness is described correctly. The unchanged sweep checks the timestamp suffix and the presence of one cash-count entry (`test-result-reads-and-explanations.R:506–509`).

2. **Independent controls.** Eight of fifteen were rejected. Seven still pass.

   In `test-completion-and-valuation-disclosure.R`

   - Line 242 accepts the stopped status and valued period merged into one 87-column line at width 80.
   - Line 294 accepts `summary(object = bt, what = "completion")` on a DONE overview.
   - Line 448 accepts a second full `Run ID:` entry when its label is indented.
   - Line 608 accepts a duplicate unavailable-evidence overview header appended after the body.
   - Lines 604–616 accept moving the unavailable cash count out of the summary lead to after the metrics.
   - Line 610 accepts a leading space on the first unavailable-evidence status line. The parent assertion rejected it.

   In `test-result-reads-and-explanations.R`

   - Line 513 accepts `7 cash refusals (insufficient_cash)` in place of `0` at width 80.

3. **Diff and coverage.** The three changed test files stay within the nine approved groups. Fixture data, run setup, and evidence-value checks were preserved. Two tests now pin the console width to 80. The unavailable-evidence overview’s first status-line anchor was weakened.

4. **Product documentation.** The product diff changes only roxygen and `man/print.ledgr_backtest.Rd`. The Rd parsed, and the real stopped overview printed `Valuation: STOPPED` with the holding count and UTC pulse.

5. **Topic counts.** One debug-on R 4.6.1 run recorded 987 completion, 190 corporate actions, 183 persistence, 119 plan, 864 result reads, and 90 standard metrics passes. It had zero failed expectations or skips and one error with an accompanying warning because my scratch copy omitted a CSV fixture. With the unchanged fixture in place, the isolated case passed both checks, accounting for the remaining expectation and bringing verified coverage to 2,434. The worktree stayed clean.
---

<!-- Third focused confirmation, of correction round 3 at 96bc95ba8. Fresh Codex session (Astra, high), 2026-12-30. Verbatim, local home prefix redacted. PASS: test-only, all 401 fewer expectations accounted for with no evidence weakening, the seven earlier false accepts and 37 further controls rejected, 2,033 expectations pass. -->

PASS

**1. Test-only scope**  
Confirmed branch `fix/ws136-run-presentation`, HEAD `96bc95ba8`. The full range from `0583a4a37` changes exactly five files.

- `tests/testthat/test-completion-and-valuation-disclosure.R` (C)
- `tests/testthat/test-plan-and-result-disclosure.R` (A)
- `tests/testthat/test-result-reads-and-explanations.R` (R)
- `dev/audit/ws136/implementation.md`
- `dev/audit/ws136/close_review.md` (intervening confirmation commit `7134d5b25`)

The three tests account for +1,245/−214. No product, fixture, helper or setup changes. Worktree untouched.

**2. Evidence preservation**  
All 401 fewer expectations are accounted for. Completion −375, plan −22, result reads −4. No substantive evidence weakening found.

- **G1 · C188.** Preserves `first-screen`, INCOMPLETE, `valuation_horizon_exhausted`, January 1–2 achieved and January 1–4 requested UTC windows, achieved-prefix return, three withheld metrics and NOT SUPPLIED economics. Exact block subsumes lead bounds, placement and window ordering.
- **G2 · C188.** Preserves two `insufficient_cash` refusals, BBB explanation, STOPPED valuation and AAA at `2020-01-03T16:00:00Z`. Exact block subsumes adjacency and uniqueness.
- **G3 · C275–307.** Preserves ID, incomplete status, stop code, valued UTC period, callable completion route, two refusals and one unmarked AAA holding at the stop pulse. Route evaluation remains direct. Exact block subsumes wrapping and ordering.
- **G4 · C321,451,899.** Preserves fixture-derived frozen and restored IDs, DONE, frozen and assumed-terminal warning, `freeze`, `frozen_terminal_position`, January 1–3 DONE period, clipped incomplete status, compact window, 0.00% prefix return and three withholding explanations. Independent window comparisons remain. Exact blocks subsume warning placement, route absence and ID uniqueness.
- **G5 · C1035–1047,1203–1207.** Preserves `unevidenced`, persisted DONE, unavailable evidence and cash count, January 1–4 UTC period and absent routes. Typed UTC and integer missing values and completion equality remain direct. Exact blocks subsume header indentation, width and count placement.
- **G6 · C496–753,1230–1235,1562–1597.** Preserves long run ID, $10,000 opening cash, stop code, valued period, AAA pulse, refusal count, quoted instrument and decision time. Live/reopened diagnostics parity, counts 1/0/4/2/2/0, primary and secondary reasons, affected IDs, statuses, typed missing values, first refusal and executable explanation outcome/reason remain asserted. Exact blocks subsume call placement, indentation and absent routes.
- **G7 · `test-persistence-completion-evidence.R:107`.** Unchanged exact print. INCOMPLETE, unavailable count, typed missing values, reopened evidence and corruption refusal classes remain direct. No layout assertion removed.
- **G8 · A98–215.** Preserves fixed-basket qualification, membership rule `U`, default five-session horizon, universe kind/ID, membership declaration and absence of assumptions. Exact blocks subsume continuation, ordering and width checks.
- **G9 · R503–560.** Preserves `intraday`, DONE, 09:30–12:30 UTC, zero cash refusals and independently asserted one closed trade. Exact blocks subsume header position, uniqueness and wrapping.

**Count provenance:** C334–335 previously formatted `nrow(refused)`. C525,605,697 now contain literal two, **independently enforced** by C496 requiring `nrow(refused) == 2L`. I tested row counts zero through four. Only two passed. All nine altered printed counts failed. This preserves the comparison's substantive guarantee.

**3. Expected blocks**  
Written inline. No snapshots, product-generated expectations or extraction of expected values from printed output. Dynamic inputs come from fixture IDs, expected instrument IDs, independently selected diagnostic rows and UTC times.

**4. Seven previous false accepts**  
All seven real-output baselines passed and all seven substitutions failed against the current assertions.

- C275 merged 87-column status, C451 named completion route on DONE, C899 indented duplicate ID.
- C1203 appended duplicate header and leading status space, C1207 cash count moved below metrics.
- R559 seven cash refusals instead of zero at 80 columns.

**5. Independent controls**  
All 27 new controls failed, three per group, covering adjacent-line swaps, earlier wrapping, extra blank lines, tabs and correct blocks at incorrect widths. Ten additional controls failed, including `FAILED` at 48 columns and nine altered long-witness counts. **44/44 rejected, 44/44 real baselines passed.** [Control ledger](E:/ledgr-tmp/ws136/confirm3/controls.csv)

**6. Width coverage**  
G1–3 80. G4 first screens 80 and long summary 48/80/120. G5 overview and summary 48/80/120, focused width-independent. G6 six live/reopened cases 80 and long witness 48/80/120. G7 width-independent. G8–9 48/80/120.  
G6 replaces ambient width with 80. G8 removes a redundant ambient print. No previously explicit contracted width was lost. Verified six-line summary leads of at most 80 columns.

**7. Six-topic run**  
One serial debug-on R 4.6.1 UTF-8 run using the committed scratch export and existing candidate DLL. Completion 612, corporate actions 190, persistence 183, plan 97, result reads 861, standard metrics 90.  
**80 cases, 2,033 passes, zero failures, errors, warnings or skips.**

No remaining substantive evidence weakening or demonstrated residual layout false accept. No patches applied.