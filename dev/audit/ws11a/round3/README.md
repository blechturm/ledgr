# WS11a · Round 3 · What remains between the researcher and the evidence

Role: Type 2 audit evidence and cut preparation for [WS11a](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting).
Status: provisional, 2026-12-26, Claude Opus 5.5. Not reviewed. No decision is made here.
Observed on: `release/v0.3.0` at `f7ec41ef` (Cut 55 closed, Cut 56 in progress, native cut 3 not cut). Cut 56 later closed at `be7c1d87` with design and benchmark files only; `R/` and `tests/` are unchanged from `f7ec41ef`, so every citation holds,
installed with `R CMD build --no-build-vignettes` into an isolated library. Windows, R 4.6.1, DuckDB 2.0.1,
tibble 3.3.1, pillar 1.11.1, TTR 0.24.4. Copied-store reads used a second library without TTR.

[Gallery](gallery.md) · [Inventory](inventory.md) · [Cut proposal](cut_proposal.md) · [Draft tickets](cut_draft.yml) ·
[Round 2](../round2.md) · [Round 1](../README.md) · [Evidence](evidence/) · [Probes](probes/)

**Short answer.** The evidence is now right and mostly reachable. Cuts 54 and 55 gave
typed results, a separate cash read, attempt times, feature identity, complete session
grids and strict link checks. What is left is mostly presentation and four missing
readers that the accepted design already names. The largest remaining weaknesses are
first-screen layout and navigation: the reason a purchase failed, a candidate's settings
and a sweep's failure cause all exist as values, but the default displays hide them at
80 columns or point to the wrong next call. No correctness defect in stored evidence
was found. One evidence-quality issue (dependency versions recorded for unused
adapters) and one disclosure issue (fractional fills under a "whole units" line) need
owners.

Evidence: agent exercises and executable probes on synthetic and packaged data. They
establish neither human usability nor speed at scale. Three probes were delegated to
fresh Claude agents with written briefs; their reports are kept verbatim in
[evidence/agents](evidence/agents/) and every claim used below was checked against
code or rerun output.

## A · What Cuts 54 and 55 delivered and what WS11a still owes

Classes: **done** (implemented and adequately verified), **done, UX owed** (implemented,
needs display or teaching evidence), **partial**, **WS11a** (pending here), **native 3**,
**downstream** (WS11b, WS12, WS13, WS3, WS9).

| Accepted obligation | State on `f7ec41ef` | Class | Evidence |
| --- | --- | --- | --- |
| Typed experiment evidence, native result fields ([3.3](../../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields)) | Typed tables, no JSON on result reads. Remaining codec calls are snapshot-side. | done | [Cut 55 census](../../../identity/native-boundary.md#hash-and-text-census) |
| Typed completion block (20 fields) | On scores, sweeps, run list. | done | `wf$scores` and sweep columns, [gallery](gallery.md#review) |
| Separate reconciliation (D3) | `ledgr_results(bt, "reconciliation")`, 6 amounts + basis. | done, UX owed | [run_id_tables](evidence/run_id_tables.csv); join help misleads, F11 |
| `execution_ts_utc`, `feature_identity(_source)`, explanation class | Delivered with the compact print. | done, UX owed | Reason hidden at 80 columns, F3 |
| Ambiguous attempt refusal | Delivered. | done | Cut 55 WS104 |
| Portable grid, `ledgr_walk_forward_grid()` | Delivered with bounded print. | done, UX owed | Print lines up to 89 wide; labels are hashes, F8 |
| Candidate and evaluation identity, seed markers | Delivered (`candidate_seed_contract`, `pulse_seed_contract`). | done | session attributes |
| Selection and linked-run integrity (3.5 refusals, D4) | Strict open, by-ID reads and extraction refuse 21 planted faults, including wrong key, second test key, missing link or run, failure after a recorded test. Training-only failed invocation stays legal. | done | [test-native-selection.R:115-150](../../../../tests/testthat/test-native-selection.R#L115-L150) |
| Saved sweep and promotion evidence | Delivered (WS106). | done, UX owed | Promotion prints 947 lines, F5 |
| Selective result reads | Each `ledgr_results()` table reads only its source; local tables prove nothing. | done | [overview_reads](evidence/overview_reads.csv) |
| `summary(bt)` value and four focused reads, three retirements (D1) | Not built. `summary()` prints 60 to 80 lines and returns the handle invisibly. | WS11a | [behaviour](evidence/behaviour.txt) |
| Point hint (first refusal instrument and time) | Not built. Print points to diagnostics. | WS11a | [gallery](gallery.md#quick) |
| `wf$candidate_comparison` | Not built. Prototype passes every exercised state. | WS11a | [states](evidence/comparison_states.csv) |
| `ledgr_walk_forward_list()` | Not built. No public field holds a full session ID. | WS11a | [discovery](evidence/discovery.txt) |
| `ledgr_run_preparation()` | Not built. Three answers separable except on FAILED runs. | WS11a | [preparation](evidence/agents/preparation.md) |
| Section 3.7 routes: fallback prints, `time_in_market`, warm-up help | All three still open. | WS11a (direct) | [callers](evidence/agents/callers.md#task-b-the-four-routed-direct-repairs) |
| Snapshot names, `source_metadata`, yyjsonr removal | Pending. | native 3 | macro plan revision 57 |
| By-ID reader overlap, `strategy_identity` naming | Pending. | WS11b | |
| Teaching, handoff on a second host | Pending. | WS12, WS13 | Section G below |
| Repeated validation, point-explanation terminal build | Measured here, unchanged. | WS3, WS9 | Section E below |

Historical statements to discount: synthesis Section 3.5 "Present behavior" and Section 12
say none of the link checks exist. Cut 55 built them. Round 2's 567-line promotion print
is now 947 lines because records became nested lists.

## B · Findings

Recommendation: **keep**, **simplify**, **consolidate**, **repair**, **teach**, **defer**.
"Cut" means the [proposal](cut_proposal.md) carries it.

| # | Reader question | Current public operation | Observed | Consequence | Recommendation · owner |
| --- | --- | --- | --- | --- | --- |
| F1 | What happened in this run, in a script? | `s <- summary(bt)` | Prints 60 lines on assignment, inside functions and loops; returns `bt` invisibly. `summary(bt, what = "x")` and misspelt arguments are silently ignored. | Values need five calls or console parsing. | Repair: accepted D1 value. Cut WA. |
| F2 | Is the result complete, and why not? | `summary(bt)` | Status at line 48 to 49 of 60 to 80. Incomplete run states "achieved prefix" at line 5 but its stop reason at line 56. | Fails the 15-20 line first-screen target. | Simplify: a lead block of at most 8 lines, all sections retained. Cut WA. |
| F3 | Why did this purchase not happen? | `ledgr_run_explain(bt, id)` | At 80 columns `execution_outcome` and `execution_reason` fall into "3 more variables". 1,260-row explanations show 10 rows of `no_action`. `ts_utc` beside `execution_ts_utc` is unlabelled as decision time. | The answer exists and is hidden. | Repair the compact print (prototype below). Cut WD. |
| F4 | Where do I look after a cash refusal? | `print(bt)` | `Cash refusals: 16  See ledgr_results(bt, "diagnostics")` (15,340 rows, 3.2 MB on the Quickstart). | Points to the widest table, not the answer. | Repair: accepted point hint naming `ledgr_run_explain(bt, "DEMO_08", ...)`. Cut WA. |
| F5 | Why was this promoted? | `ledgr_promotion_context()` | 947 lines (386 candidate summary, 219 source sweep, 191 selected candidate, 123 identity check). The note is line 12. | The reason is buried; Round 2 asked for a concise account. | Repair: bounded print, full value unchanged. Cut WD. |
| F6 | Which candidate failed and why? | `print(sweep)`, `ledgr_sweep_review()$issues` | Footer counts failures but names no next call. `$issues` exists and is taught once ([sweeps.qmd:673-688](../../../../vignettes/sweeps.qmd#L673-L688)); its print hides `error_class` and `error_msg` among "23 more variables". | Failure cause needs column knowledge. | Repair: footer pointer and issue print leading with status and cause. Cut WD. Teach in WS12. |
| F7 | Which settings produced this row? | `print(sweep)` | Compact settings already shown, but truncated to `buffer=0, fast…` at 80 columns; hidden-column footer is one 697-character line. | Readable at 120, not at 80. | Simplify: one shared renderer (R2 B), wrapped footer. Cut WD. |
| F8 | Which candidate is this? | labels in sweeps, scores, degradation, grid | Generated grids label candidates `feature_81865c745d54/strategy_2c20acba1fab`. Test rows carry the run ID as label. | Every table keyed by label shows no settings; the grid join is required for any reading. | Decision M4. Teach the grid join in WS12 either way. |
| F9 | Which candidates reached the test, with what result? | `wf$scores`, `wf$degradation` | Natural join on `candidate_key` returns 0 of 4 winners on a seeded session; unseeded keys recur in all 4 folds. Degradation hides `selected_candidate` at 80 columns. | The plausible recipe is silently wrong. | Repair: accepted comparison. Cut WB. |
| F10 | Which sessions are in this file? | none | `ledgr_run_list()` shows 12 of 64 session-ID characters in test run IDs; no public field holds the full ID. | Sessions without promotion are undiscoverable. | Repair: accepted list. Cut WB. |
| F11 | How much cash was there at this refusal? | `ledgr_results(bt, "reconciliation")` | Help says join by `run_id` + `diagnostic_seq`. That joins the reconciliation marker row only; 0 execution rows match. Decision time to reconciliation `ts_utc` works. A buy fee never appears in refusal evidence. | Help teaches a join that cannot answer the question. | Repair help text, teach the time join in WS12. Cut WD. |
| F12 | What prepared features did this run use? | `ledgr_run_info()$config$features$defs` | Definitions are public; `run_features` (kind, history class, carry) has no reader. FAILED runs with definitions and no rows cannot be told apart from damage. | Custom vs attested and bar-native carry are unreachable. | Repair: accepted reader, FAILED → unavailable. Cut WC. |
| F13 | Which feature-engine version did this run use? | `ledgr_run_info()$dependency_versions` | Every run records the TTR version and calls `requireNamespace()` on every adapter package ([strategy-provenance.R:35-50](../../../../R/strategy-provenance.R#L35-L50)), including runs with no features. | The field cannot show TTR was used. | Repair in WC: preparation reports `params$ttr_version` per definition, not provenance. Report provenance loading to the maintainer (M6). |
| F14 | Did the fill respect whole units? | `summary(bt)` "Quantity steps: whole units (default)" | `ledgr_risk_max_weight(0.5)` filled 5.041667 shares. Contract allows literal raw targets ([contracts.md:1738-1739](../../../../inst/design/contracts.md#L1738)). | Disclosure reads as a guarantee it is not. | Repair wording in WD. Policy question M5. |
| F15 | Why did BBB fail when cash was short only because AAA did not sell? | `ledgr_run_explain(bt, "BBB")` | Labelled `insufficient_cash`, counted as primary. Matches the count rule. The failed sale is visible only on AAA's row or diagnostics at the same attempt time. | Correct but needs the other leg. | Teach (synthesis 3.4 "Other leg"). WS12. |
| F16 | Why no target where sizing had no price? | `ledgr_run_explain()` | Reports `no_action/no_target_change`; diagnostics hold `sizing_unavailable`. | Explanation default hides a recorded reason. | Defer: contract allows it; record for WS11b. |
| F17 | Is metric selection on `time_in_market` possible? | `ledgr_walk_forward(..., ledgr_rule_argmax("time_in_market"))` | `subscript out of bounds` before the classed abort ([walk-forward-selection.R:117](../../../../R/walk-forward-selection.R#L117)). | Raw error. | Repair. Cut WE. |
| F18 | Do windows re-warm features? | help and article | Help and article say dense windows re-warm ([experiment.R:9-13](../../../../R/experiment.R#L9-L13), [walk-forward.R:86-87](../../../../R/walk-forward.R#L86-L87), [walk-forward.qmd:131-145](../../../../vignettes/walk-forward.qmd#L131-L145)); dense runs warm from earlier history, as the contract says. | Users plan wrong warm-up. | Repair text. Cut WE. |
| F19 | Can I bind results from several runs? | `ledgr_results()` | 3 of 8 tables carry `run_id`. A plain `list_rbind()` loses provenance and keeps the single-run class. | Cross-run joins on `event_seq` become unsafe. | Decision M1 (R2 A). |
| F20 | Can I read a displayed number without guessing units? | prints | `$10000.00` without separators; Sharpe differences labelled `metric_diff_abs`; percentages formatted per print; `total_return` shown as `<chr>` in the sweep. | Small reading costs across objects. | Simplify within touched prints only. Cut WD. |
| F21 | Is the reason a run was DONE with refusals clear? | `print(bt)` | DONE runs print no status line; only incomplete runs state theirs. | "DONE with 16 refusals" is not visible as such. | Repair: status in the lead line of print and summary. Cut WA. |

## Research questions

Each started from a working public recipe on the current build.

| Question | Current recipe and result | Decision |
| --- | --- | --- |
| A. Plot prices and several indicators together | [technical.R](../../../spikes/research_ux/technical.R) reproduces on this build. The CSV differs past the ninth digit only because demo bars now store more precision. One history read per series plus a dated join stays correct; narrowing for display keeps warm-up when the intact object is retained. | Teach (WS12), the three limits of synthesis 3.7. No API. |
| B. Test an indicator on the strategy's inputs | [indicator.R](../../../spikes/research_ux/indicator.R) reproduces exactly: 14 by development tool, `NA` without carry, carried close under defaults. | Teach the experiment-pulse recipe and `input_carried` scope (WS12). No API. |
| C. Which candidates were tested out of sample | Scores plus degradation answer it only with key knowledge; the natural join is wrong (F9). The prototype comparison answered every exercised fold state on live and reopened sessions. | Build the accepted comparison (WB). |
| D. Understand the parameter space beyond the best candidate | `as_tibble(sweep) |> unnest_wider(feature_params) |> unnest_wider(params)` gives one tidy row per candidate with all metrics, 48 candidates in [param_space.txt](evidence/param_space.txt). Distribution by status, neighbours of the best (best Sharpe 2.00, neighbour median 1.90, a plateau), marginal medians per parameter and a tile heatmap follow in ordinary dplyr and ggplot2. Failed candidates stay as rows with `NA` metrics. The same recipe on the reopened sweep is identical. Gaps: the sweep print truncates settings at 80 columns (F7); failure causes are hidden in `$issues` (F6); labels are hashes (F8). | Existing functionality suffices. Small presentation repairs in WD. Teach sensitivity and the limits of picking the top row in WS12. No `summary(sweep)`, no plotting helper. Revision 60's remaining check, varying one parameter with the others fixed at the best, ran on the post-Cut-57 build ([param_space_fixed.txt](evidence/param_space_fixed.txt), [probe](probes/param_space_fixed.R)): the best Sharpe 2.00 sits on a gentle slope in `fast_n` (1.80 to 2.00) and `slow_n` (1.82 to 2.00) but falls steeply with `buffer` (2.00, 1.65, 1.39), so the peak is a plateau in two parameters and a ridge in the third. A cell table tells untested combinations (`fast_n` 40), planted failures and observed values apart; no zero was observed on this grid. The earlier marginal medians pool across the other settings and are not this check. Hand both recipes and that distinction to WS12. ggsave failed on this host's ggplot2 build; the plot object itself was valid. |

## R2 candidates

**A · `run_id` on every result table (M1).** Equity, fills, trades, availability and returns lack it;
ledger, diagnostics and reconciliation have it ([run_id_tables](evidence/run_id_tables.csv)).
`purrr::list_rbind(names_to = "run")` preserves provenance today, but a plain bind does not and
keeps the single-run class. Fills join decisions by `event_seq`, which repeats across runs.
Cost is one pointer per row: +16% on equity (62.9 to 73.2 KB), +11% on availability at
12,600 rows. Zero-row tables bind. Candidate tables already carry `candidate_id`; run
identity stays distinct. **Recommended and adopted (M1)** as the first column of all five tables.
Alternatives: teach `names_to` only, or an attribute (lost on bind, rejected by D3's reasoning).
Impact: five readers, help, result contract, tests that compare column sets. Freeze: within the
accepted R2 candidate; no identity or storage change.

**B · Compact settings in the sweep print.** Already shipped. Two private renderers disagree
([settings](evidence/settings_renderers.csv)): the sweep shows up to five fields within 56 bytes and
quotes strings; the grid shows two fields in braces, unquoted, cut at 16 characters. Dates render
as `<Date[1]>` in one and `2020-01-01` in the other. **Recommend one renderer** for sweep,
review, grid and comparison prints, used for display only, with full values in `params` and
`feature_params`. Impact: two print methods, one helper. Freeze: presentation repair.

## C · Before and after

Actual output is from the installed package. "Prototype" means development code in
[probes](probes/) built from public values; it is not package output.

**Incomplete run, `summary(bt)`.** Actual: 80 lines, status at line 49
([gallery](gallery.md#incomplete-summary)). Prototype lead, followed by every existing section:

```text
ledgr backtest summary · interrupted
INCOMPLETE · 2025-01-06 to 2025-01-08 of 2025-01-15 requested · stop: valuation_horizon_exhausted
Return 6.67% (achieved prefix) · max drawdown 0.00% · 0 closed trades
Withheld: annualized_return, volatility, sharpe_ratio (achieved window is shorter than requested)
Cash refusals: 0
```

**Refused purchase, `ledgr_run_explain(bt, "AAA")` at 80 columns.** Actual
([gallery](gallery.md#refused-why)) shows instrument, `ts_utc`, target and `execution_ts_utc`,
and lists outcome and reason as hidden variables. Prototype ([explain_print.R](probes/explain_print.R)):

```text
Decisions for AAA · 3 of 3 shown · decision time -> attempt time
  2025-01-06 target 2      no_fill: insufficient_cash   2025-01-07 now 0
  2025-01-07 target 0      no_action                    -          now 0
  2025-01-08 target 0      no_action                    -          now 0
Columns: tibble::as_tibble(x) holds all 23, including intent, marks and features.
```

For long explanations add an outcome tally before the rows so a refusal among 1,260
decisions is not hidden behind ten `no_action` lines.

**Cash refusal in `print(bt)`.** Actual: `Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").`
Proposed: `Cash refusals: 16 · first DEMO_08 decided 2020-04-22 · ledgr_run_explain(bt, "DEMO_08", ledgr_utc("2020-04-22"))`.

**Walk-forward fold, prototype comparison** ([comparison_displays](evidence/comparison_displays.txt)):

```text
  fold_seq candidate_label            selected selection_state train_score train_score_state test_score test_score_state
1        3 feature_7e9e065d1ad8/stra… FALSE    not_selected         NA     undefined             NA     no_test
3        3 feature_81865c745d54/stra… FALSE    not_selected     -0.776     observed              NA     no_test
4        3 feature_7e9e065d1ad8/stra… TRUE     selected         -0.452     observed           0.860     observed
```

The specified print adds criterion, bounds, opening policy and counts above the rows,
and replaces labels with compact settings only if M4 is adopted; otherwise labels stay.

**Sweep with failures.** Actual footer: `# i 48 candidates attempted: 36 done, 0 incomplete, 12 failed.`
Proposed second line: `# i Causes: ledgr_sweep_review(x, rank_by = ...)$issues (status, error_class, error_msg first).`

**Promotion.** Actual 947 lines ([gallery](gallery.md#promotion)). Proposed bounded print, about 12 lines:
run, source and time, note, selected candidate label and compact settings, selection
rationale and scores by role, identity check result, and one line naming `unclass(x)` for
the full record.

## Eight disclosures

| Disclosure | Survives assignment | Survives extraction / filter | Gap |
| --- | --- | --- | --- |
| 1 Completeness and windows beside returns | Completion is a value; overview prototype carries it | Comparison and scores carry the block per row | Overview print buries it (F2) |
| 2 Withheld, missing, unavailable, zero | Metrics attributes `withheld`, `withheld_reason` | `m[1]` and `unlist(m)` drop them ([behaviour](evidence/behaviour.txt)) | Fields in the overview (accepted) |
| 3 Stop before pre-stop marks | Valuation value | n/a | Lead line must name the stop first |
| 4 Cash refusal count, zero vs unavailable | `insufficient_cash_count` `0L` vs `NA` | n/a | Point hint pending (F4) |
| 5 Economic-event fidelity | Actions value | n/a | Pointer text names a retiring export ([corporate-action-results.R:716](../../../../R/corporate-action-results.R#L716)) |
| 6 Valuation flags, assumed terminal outcomes | Per score row; five flags | Comparison carries them per role | none found |
| 7 Selection counts on the filtered object | Sweep subsets recount ([gallery](gallery.md#failed-only)) | Comparison must recount before truncation | Pending in WB |
| 8 Scope and applicability | Valuation inapplicable is a value | n/a | Quantity-step line overstates scope (F14) |

## E · Read cost and boundaries

Counted with self-tested hooks on connection opens, read entries, source binds, snapshot
proofs, rehashes, decoder entries, full trace validation and strategy calls
([overview_reads](evidence/overview_reads.csv)). Times are single observations on a shared
host; no timing gate applies.

- Today's `summary(bt)` already uses one connection and one proof (6 to 8 read entries).
  The focused producers stay in their boundaries: valuation opens nothing when inapplicable;
  completion proves only when a completion row exists and decodes only refusal rows (16 on
  the Quickstart); actions and sizing prove once and decode nothing; metrics never prove.
- The prototype overview costs the same as today (one proof). Reprinting a saved value made
  zero store entries, also with the store renamed away ([offline](evidence/overview_offline.csv)).
  Component values were identical to the focused producers on all 16 checks.
- `print(bt)` proves the snapshot and decodes refusals on every autoprint (0.16 to 0.22 s on
  the Quickstart). Unchanged by design.
- Full diagnostics decode 15,340 rows (3.2 MB) for the Quickstart; reconciliation is 99 KB.
- Comparison at 1,000 candidates: 2,000 rows built in under 20 ms from the opened result,
  1.07 MB against 6.6 MB of scores already in memory. Opening the session 0.38 s, the grid
  read 0.30 s. Eager stands ([cost](evidence/comparison_cost.csv)).
- Strategy calls: zero on every read.
- Routed to WS3/WS9: nothing new. The point-explanation terminal build and repeated linked-run
  checks remain as already routed.

## F · Maintainer decisions

Routine choices are in the cut proposal. These need you.

| # | Problem | Evidence | Options | Recommendation | Needed before implementation |
| --- | --- | --- | --- | --- | --- |
| M1 | Bound run results lose their run (R2 A) | F19 | (a) `run_id` first on the five tables; (b) teach `names_to` only | (a): cheap, consistent with the three tables that have it | Yes, for WD scope |
| M2 | Preparation on FAILED runs with definitions and no rows | [state matrix](evidence/agents/preparation.md) | (a) report unavailable, no marker; (b) add a stored preparation marker | (a). The accepted rule already says so; integrity refusal for DONE/INCOMPLETE exists. Confirm only. | No |
| M3 | First screen versus "never omit" | F2, first-screen table | (a) lead block plus all sections; (b) shorten sections | (a). Keeps every disclosure; meets the target for the first screen only | No (spec question 2 is WS11a's) |
| M4 | Generated labels are hashes | F8 | (a) keep, teach the grid join; (b) derive labels from compact settings when short and unique, hash otherwise | (b) if you accept a label change on new grids (labels carry no identity weight under D3); else (a). Scope freeze: obstacle to Task 5 reading | Yes, if (b) |
| M5 | Risk transforms produce fractional fills under whole-unit steps | F14 | (a) disclose literal raw and risk targets; (b) floor risk output to steps | (a) now in WD; (b) to the execution-policy RFC | No |
| M6 | Every run loads and records every adapter package | F13 | (a) record only used adapters; (b) leave | Route to the owner of strategy provenance after native cut 3 (yyjsonr is in the same list). WS11a only stops presenting it as feature evidence | No |

**Maintainer decisions, 2026-12-26.** These settle the cut's scope. Implementation still
needs independent cut review and acceptance.

- **M1 adopted.** `run_id` becomes the first column of equity, fills, trades, availability
  and returns.
- **M2 adopted.** A FAILED run with definitions and no preparation rows, CREATED, and
  RUNNING without rows report `ledgr_run_preparation_unavailable`. No stored marker.
- **M3 adopted.** The summary print is a lead block of at most 8 lines followed by every
  existing section.
- **M4 resolved as option E**, after comparing tidymodels, vectorbt, Backtesting.py, Optuna
  and Freqtrade. Each gives candidates a short name with no meaning and shows parameter
  values as columns. Value-encoded labels (option b above) were rejected because they become
  unreadable beyond two parameters. Generated grids label each candidate `c` plus the first
  7 hex characters of a hash of its parameter pair, the same in every grid; only pairs that
  collide within one grid get longer labels (revision 2, after cut review 1 F8). Labels enter
  the stored grid binding, so the change rides on T-C2's schema bump. Author-named grids keep
  their names. The sweep and review prints show one
  column per parameter instead of one compact string. Walk-forward tables keep fingerprints
  and labels; settings come from the grid join, so D3 stands. Values in the comparison table
  (reversing D3) remain a later option if the join proves a burden in teaching.
- **M5 adopted.** WD corrects the quantity-step disclosure. Whether risk output should
  respect quantity steps goes to the execution-policy RFC.
- **M6 resolved: record what the run used.** Provenance lists three labelled groups: the
  engine (R, ledgr and the imports that compute results), the feature providers the run's
  prepared definitions use with their direct imports, and the strategy's direct
  requirements already recorded under Cut 52. ledgr's adapter lookup, certification and provider record never
  load a provider no definition claims; a definition claiming provider parameters may load it
  while it is checked, and a package the strategy itself needs is listed with the strategy's
  requirements (maintainer, 2026-12-27). Full environment capture is renv's job, and ledgr teaches it rather than
  duplicating it. The ticket sits in W11A-C after native cut 3 removes `yyjsonr` from the
  same list. This stays consistent with the macro plan's "No wholesale environment capture".

## G · Parallel work and WS12 handoff

**Can start after cut acceptance, independent of native cut 3:** WA (summary), WC
(preparation, new file), WD (display repairs), WE (direct repairs). WA and WD share
`R/backtest-results.R`; run them in sequence or keep WD out of that file.

**Waits:** WB touches the live walk-forward result built in `R/walk-forward.R`, which Cut 56
edited (`R/walk-forward.R:628-685`). Cut 56 closed at `be7c1d87`, so this wait is met.

**Repeat on the final representation:** the gallery replay, Section 7 proofs and read counts,
after native cut 3 changes snapshot proof and hashing paths.

**Shared integration points:** `NAMESPACE`, `R/condition-reference.R`, `_pkgdown.yml`, NEWS,
`contracts.md` result-read sections, `tests/testthat/test-api-exports.R`.

**WS12 handoff.**
- Teach `s <- summary(bt)`, the four focused reads, the point hint and `print(summary(bt))` in loops.
- Teach decision time against attempt time, the guarded reverse lookup, the other leg of a
  rotation (F15), and the reconciliation time join (F11).
- Teach the comparison, why the natural key join is wrong, and the grid join by session and
  both fingerprints.
- Teach parameter sensitivity: the tidy recipe, a heatmap, neighbours of the best, and that
  the top row of a sweep is one draw from a noisy surface. Keep failed candidates visible.
- Teach `ledgr_walk_forward_list()` and `ledgr_run_preparation()` on a received file, with
  what preparation cannot show (use, motive, predictions).
- Rewrite the warm-up passages only after WE corrects the help.
- Teach runtime environment management (M6). A run records the packages it used, not the
  whole library. To rebuild an environment, keep a project lockfile with renv or a similar
  tool, and commit it next to the experiment store. Show the three provenance groups in
  `ledgr_run_info()` and what each group does not establish. The Experiment Store guide and
  the sharing workflow (WS13 handoff) are the natural places.
- Teach candidate labels as names only (M4). Settings come from parameter columns in sweeps
  and from the grid join in walk-forward sessions.

## Evidence limits

- No human participants. Agent exercises are not usability evidence.
- Withheld and incomplete score states, an `INTERRUPTED` fold and a scoring failure after
  commit were not built in the comparison prototype; the last is covered by the existing test.
- Timings are single, non-exclusive observations taken while Cut 56 work may run.
- The ggplot2 build on this host failed in `ggsave()` and `print()`; the heatmap data and
  plot object were valid. Base graphics were not tried.
- The 567-line Round 2 promotion figure was not rebuilt; growth is explained from code.
- No package suite, R CMD check or vignette render ran. Nothing in `R/`, `tests/`, `man/` or
  `vignettes/` changed.

## Reproduction

Fresh `Rscript --vanilla` processes with the built library first on `R_LIBS`. Outputs go to an
empty scratch directory; [evidence](evidence/) holds the copies used above.

```text
Rscript --vanilla round3/capture.R <scratch> make            # library with TTR
Rscript --vanilla round3/capture.R <scratch> read            # library without TTR
Rscript --vanilla round3/render.R <scratch> <repo> <repo>/dev/audit/ws11a/round3
Rscript --vanilla round3/probes/first_screen.R <scratch> <out.csv>
Rscript --vanilla round3/probes/overview.R <probes> <scratch>
Rscript --vanilla round3/probes/comparison.R <probes> <scratch> <repo>
Rscript --vanilla round3/probes/run_id.R <probes> <scratch>
Rscript --vanilla round3/probes/settings.R <scratch>
Rscript --vanilla round3/probes/param_space.R <probes> <scratch>
Rscript --vanilla round3/probes/explain_print.R <store> <run_id> <instrument>
```

The preparation and Task 4 agent scripts are in [probes/preparation](probes/preparation/) and
[probes/task4](probes/task4/) as the agents left them, with local paths masked as `<scratch>`.
