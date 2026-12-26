# WS11a inspection delivery · Proposed cut

Status: proposal for independent cut review. The maintainer settled M1 to M6 on
2026-12-26 (see [decisions](README.md#f--maintainer-decisions)); revision 1 applies them. Drafted by
Claude Opus 5.5, 2026-12-26, against `release/v0.3.0` at `f7ec41ef`. No LDG, workstream
or cut number is allocated; identifiers below are local (`W11A-*`, `T-*`). The draft
records follow [tickets.yml](../../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
conventions in [cut_draft.yml](cut_draft.yml). Evidence: [Round 3](README.md).

## What the cut delivers

The accepted WS11a remainder from [revision 57](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57)
as amended by [revision 58](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-58),
plus the Section 3.7 direct repairs and the display repairs Round 3 found, within existing
contracts:

1. `summary(bt)` as a visible `ledgr_backtest_summary` value, four focused reads through
   `what`, the point hint, and the three D1 retirements with all callers migrated.
2. `wf$candidate_comparison` on live and reopened results, and `ledgr_walk_forward_list(snapshot)`.
3. `ledgr_run_preparation(snapshot, run_id)` with three answers.
4. Bounded, first-screen displays for the explanation, promotion, sweep review, sweep and grid;
   one compact settings renderer; corrected help for reconciliation joins and quantity steps.
5. The `time_in_market` refusal and the warm-up help corrections.
6. `run_id` on five result tables (M1); short candidate labels with parameter columns in
   sweep prints (M4).
7. Run provenance that records the packages a run used, in three labelled groups (M6).

No storage, schema, identity, execution or economics change. No new dependency. New exports:
`ledgr_walk_forward_list()` and `ledgr_run_preparation()` only (both accepted). Retired:
`ledgr_run_completion()`, `ledgr_valuation_summary()`, `ledgr_corporate_action_summary()`.

## Shape: one cut, five workstreams, three tracks

One cut keeps one NEWS entry, one contract amendment pass and one qualification. The work
splits into disjoint file sets so independent tracks can run after acceptance.

| Workstream | Content | Track | Starts | Review point |
| --- | --- | --- | --- | --- |
| W11A-A | Summary value, focused reads, retirements, point hint | 1 | after acceptance | Type 1 after T-A3 |
| W11A-D | Display and help repairs; M1 and M4 | 1 | after W11A-A | Type 1 after T-D3 |
| W11A-C | Preparation reader; provenance of used packages (M6) | 2 | after acceptance; T-C2 after native cut 3 | Type 1 after T-C2, with W11A-E |
| W11A-E | `time_in_market`, warm-up help | 2 | after acceptance | joint with W11A-C |
| W11A-B | Comparison and session list | 3 | after acceptance (Cut 56 closed at `be7c1d87`) | Type 1 after T-B2 |
| W11A-F | Qualification and integration | — | after A to E | Type 1 cut close |

Track 1 is serial because W11A-A and W11A-D both edit `R/backtest-results.R` and
`R/availability-results.R`. If the maintainer prefers the established serial order, run
A, C, E, D, B, F; nothing in the tickets depends on parallel execution.

**Proposed governance variation.** Past cuts closed each workstream before the next started.
Parallel tracks need each workstream's Type 1 review before its own successor on the same
track only. This is a sequencing choice for the maintainer, not assumed here.

## Tickets in brief

Full scope and acceptance criteria are in [cut_draft.yml](cut_draft.yml).

- **T-A1 Pin inspection controls (S).** On the installed base, record per fixture
  (ordinary, refused, stopped, inapplicable valuation, Quickstart, reopened, copied) the
  four component values, the metric value and attributes, today's printed sections,
  and read counts with the Round 3 hooks. Freeze the caller inventory from
  [callers.md](evidence/agents/callers.md). Store under `dev/bench/` or `dev/audit/`, not tests.
- **T-A2 Summary value and dispatch (M).** Signature of synthesis 3.1. Refusals before I/O
  (`ledgr_invalid_summary_what` under `ledgr_invalid_args`, unused dots, non-standard
  metrics, non-NULL metric overrides on focused calls). Focused dispatch before the hold.
  Sizing gains class `ledgr_sizing_summary`. Completion gains
  `first_insufficient_cash_instrument_id` and `first_insufficient_cash_decision_ts_utc`
  from the rows already decoded for the count. Print from the value only: a lead block
  (at most 8 lines: run, status and windows, stop, return basis, withheld metrics,
  refusals with the explain call, event fidelity) followed by today's sections. The
  lead may reorder, never omit. Pointers name `summary(bt, what = ...)`.
- **T-A3 Retire and migrate (M).** Remove the three exports, their `con` arguments and
  aliases. Retarget `print.ledgr_backtest`, `summary`, the corporate-action pointer
  ([corporate-action-results.R:716](../../../../R/corporate-action-results.R#L716)), the
  refusal pointer, help, `_pkgdown.yml` (lines 167-170), 15 vignette lines and two
  passages that promise an invisible handle. Convert 70 test lines in 18 files; the 7
  output assertions become value assertions or explicit `print()`. Keep the supplied
  connection assertion on the internal producer
  ([test-result-reads-and-explanations.R:486](../../../../tests/testthat/test-result-reads-and-explanations.R#L486)).
  Update maintained dev scripts (shared timing workload, `dev/audit/ws11a/capture.R`
  copy for round 4, json probe) or mark them historical.
- **T-B1 Candidate comparison (M).** Eager `wf$candidate_comparison` on both result
  constructors, built from evaluation, metric and fold rows already loaded. No query.
  `ledgr_candidate_comparison` tibble subclass. Column order from
  [inspection_choices](../../../spikes/inspection_cost/inspection_choices.md#ws11a-follow-through)
  plus `fold_status` (needed to tell a failed test invocation from an unselected row).
  States as listed there. Print states criterion, bounds, opening policy, tie and return
  rules, recomputes counts on the filtered rows, and never compounds window returns.
- **T-B2 Session list (S).** `ledgr_walk_forward_list(snapshot)` newest first, one grouped
  fold count, `invalid_evidence` from header validation only. No scores, grid or runs.
  Opening stays strict.
- **T-C1 Preparation reader (M).** New file. One row per prepared definition, columns
  sourced as in the [column table](evidence/agents/preparation.md). DONE and INCOMPLETE:
  rows or existing `ledgr_invalid_run` refusal. CREATED, RUNNING without rows, and FAILED
  with definitions and no rows: `ledgr_run_preparation_unavailable`. No definitions: typed
  zero rows. Version evidence from each definition (`params$ttr_version`), never from run
  provenance. Run info links to the reader and does not load it.
- **T-C2 Record the packages a run used (S, M6).** Replace the fixed list in
  `ledgr_dependency_versions()` ([strategy-provenance.R:35-50](../../../../R/strategy-provenance.R#L35-L50))
  with three labelled groups: engine (R, ledgr and the imports that compute results),
  feature providers used by the run's prepared definitions with their direct imports,
  and a reference to the strategy's direct requirements already in
  `strategy_record$requirements`. Never load an unused adapter package to read its
  version. Help says full environment capture belongs to renv or a similar tool. Lands
  after native cut 3 removes `yyjsonr` from the same list. Changes what new runs store,
  not execution identity.
- **T-D1 Explanation, promotion and sweep displays (M).** Explanation print with the
  outcome and reason visible at 80 columns, labelled decision and attempt times and an
  outcome tally. Bounded promotion print. Review issue print leading with status,
  `stop_reason`, `error_class`, `error_msg`. Sweep footer names `$issues` when any row
  failed or warned; hidden columns wrapped. Grid print within 80 columns.
- **T-D2 One settings renderer and help corrections (S).** Sweep and review prints show
  one column per parameter (M4). One private renderer for the prints that cannot
  (grid, promotion). Quantity-step line says it governs the sizing
  verbs and that raw and risk targets stay literal. Reconciliation help explains the
  marker join and the decision-time join. Number formatting in touched prints only.
- **T-D3 Run IDs and short labels (S).** M1: `run_id` first on equity, fills, trades,
  availability and returns. M4: generated grids label each candidate `c` plus the first
  7 hex characters of a hash of its parameter pair, lengthened only on a collision
  within the grid. Author-named grids keep their names.
- **T-E1 Direct repairs (S).** Check `metric %in% names(registry)` before indexing and list
  eligible metrics in the classed refusal. Correct
  [experiment.R:9-13](../../../../R/experiment.R#L9-L13),
  [walk-forward.R:86-87](../../../../R/walk-forward.R#L86-L87),
  [walk-forward.qmd:131-145](../../../../vignettes/walk-forward.qmd#L131-L145) and the
  calendar prerequisite at [experiment.R:184-188](../../../../R/experiment.R#L184-L188).
- **T-F1 Qualify (M).** Replay the Round 3 gallery at 80 and 120 columns, live, reopened
  and copied, before and after. Complete the Section 7 proofs below. Read counts with
  the hooks in dev evidence. Debug-on suite, `tools/debug-comparison.R`, build, check,
  examples, affected guides, governance report, Linux before push. Contracts and NEWS.
  If native cut 3 lands first, rerun the replay and proofs on that tree.

## Section 7 traceability

| Proof | Status today | Where in this cut |
| --- | --- | --- |
| 1 Component parity | Prototype parity 16/16, not product | T-A2 tests, live and reopened, four run kinds |
| 2 Selector refusals | Today accepted silently | T-A2 tests, by name and position |
| 3 Offline print | Prototype zero entries | T-A2 plain test: reprint after store rename; counts in T-F1 evidence, not tests |
| 4 Independent failure | Not exercised | T-A2: damage one source, focused reads of intact sources succeed |
| 5 Explanation association | Cut 55 WS104 | T-F1 cites existing witnesses; no new test unless missing |
| 6 Comparison | Refusals covered (21 faults, [test-native-selection.R:115-150](../../../../tests/testthat/test-native-selection.R#L115-L150)) | T-B1 adds states, qualifiers, filtered and truncated counts, failed invocation, previous and none folds |
| 7 Readers on a copy | Agent probe on a copy without TTR | T-B2, T-C1 tests; T-F1 copied run with md5 and no TTR load |
| 8 Unchanged economics | n/a | T-F1 debug comparison and suite |
| 9 Displays | Round 3 gallery | T-F1 before and after |
| 10 Grid | Cut 55 WS107 | Cited |
| 11 D3 reconciliation | Cut 55 WS104 | Cited; help text in T-D2 |

Tests follow [tests/README.md](../../../../tests/README.md): extend the nearest topic file
(`test-completion-and-valuation-disclosure.R`, `test-result-reads-and-explanations.R`,
`test-native-selection.R`, `test-walk-forward-fold-lifecycle.R`,
`test-persistence-completion-evidence.R`); name the rule; no introspection or timing in tests.

## Contract amendments (change list, not applied)

| Rule group | Change |
| --- | --- |
| [Result reads](../../../../inst/design/contracts.md#contract-result-read-surfaces) | Synthesis Section 8 row 1. Add the focused reads to the snapshot-proven list. Correct the explanation sentence on filtered reads. Name the reconciliation join for markers and the decision-time join for cash at a decision. |
| [Completion and valuation](../../../../inst/design/contracts.md#contract-result-completion-and-valuation) | Name `summary(bt, what = "completion")$insufficient_cash_count` and the two first-refusal fields. |
| Calendar, price basis, availability disclosure, fold evidence, corporate actions | Retarget the retired names (lines 1367, 1405, 1468, 1961, 3470-3526). |
| [Walk-forward folds](../../../../inst/design/contracts.md#contract-execution-walk-forward-folds) | Comparison join rule and states. Refusals already present. |
| [Execution identity](../../../../inst/design/contracts.md#contract-execution-identity) | The `candidate_key` correction of synthesis Section 8. Still unapplied: [contracts.md:818-820](../../../../inst/design/contracts.md#L818) says the key includes fold and window-role inputs; Round 3 saw unseeded keys recur in all four folds ([naive_join](evidence/naive_join.txt)). Correct identity help with it. |
| [Current format](../../../../inst/design/contracts.md#contract-persistence-current-format) | `run_features` reader and its three answers, FAILED without rows is unavailable. Session list reads no linked run. |
| Sizing (quantity steps) | One sentence: whole-unit steps govern the sizing verbs; risk outputs stay literal. |
| M1 | `run_id` on every run result table. |
| [Run provenance](../../../../inst/design/contracts.md#L2963) (M6) | "dependency versions" becomes the packages the run used, in the three groups, with renv named for environment capture. |

## NEWS (change list)

Synthesis Section 11 bullets 1 to 4 and 6, plus:

- The explanation, promotion, sweep review and grid prints are shorter and show the
  reason first. Values are unchanged.
- Sweep prints name `ledgr_sweep_review()$issues` when candidates fail or warn.
- `ledgr_run_preparation()` reports FAILED runs without preparation rows as unavailable.
- Walk-forward selection on an ineligible metric such as `time_in_market` refuses with
  a classed error that lists eligible metrics.
- Corrected warm-up help: walk-forward windows and runs warm features from earlier history.
- `run_id` is the first column of every run result table.
- Generated grids name candidates with a short label such as `c81865c7`; sweep prints show
  one column per parameter. Labels are names only.
- Run provenance lists the packages the run used: engine, feature providers and the
  strategy's direct requirements. Use renv or a similar tool to capture an environment.

## Overlap with native cut 3 and Cut 56 (closed)

| Workstream | Files | Overlap | Class |
| --- | --- | --- | --- |
| A | `R/backtest-results.R`, `R/availability-results.R`, `R/valuation-summary.R`, `R/corporate-action-results.R`, `R/sizing-evidence.R`, `R/condition-reference.R`, `NAMESPACE`, `man/`, tests, 6 vignettes, `_pkgdown.yml` | Proof path via `R/snapshot-source.R`, unchanged here; native cut 3 may change it | Implement independently; revalidate after native 3 |
| B | `R/walk-forward-inspection.R`, new `R/walk-forward-comparison.R`, new `R/walk-forward-list.R`, end of `ledgr_walk_forward()` in `R/walk-forward.R` | Cut 56 edited `R/walk-forward.R:628-685` and `R/sweep.R`; closed at `be7c1d87` | Independent |
| C | new `R/run-preparation.R`, `R/run-store.R` help, `R/strategy-provenance.R` (T-C2) | Native cut 3 edits the same package list to drop `yyjsonr` | T-C1 independent; T-C2 after native 3 |
| D | `R/availability-results.R` print, `R/promotion-context.R`, `R/sweep-review.R`, `R/sweep.R` print section, `R/walk-forward-grid.R`, `R/backtest-results.R` help | `R/sweep.R` print section; Cut 56's region is closed | After A |
| E | `R/walk-forward-selection.R`, `R/experiment.R`, `R/walk-forward.R` roxygen, one vignette | `R/walk-forward.R` roxygen only | Independent; trivial rebase |
| F | all | final tree | After A to E; repeat on native 3 tree |

Shared integration points: `NAMESPACE`, `R/condition-reference.R`, condition index help,
`tests/testthat/test-api-exports.R`, `_pkgdown.yml`, NEWS, contracts.

## Identity, storage, compatibility

No stored format, schema, identity or hash changes. M4 changes labels of newly built
generated grids only; labels carry no identity weight (the grid hash uses the parameter
fingerprints alone, [walk-forward-identity.R:160-164](../../../../R/walk-forward-identity.R#L160-L164)).
M6 changes the content of the versions record new runs store, under its own binding,
not execution identity. Retired exports have no aliases
under the [pre-CRAN policy](../../../../inst/design/rfc_cycle.md#pre-cran-compatibility-policy).

## Not in this cut

`summary(sweep)`, plotting helpers, multi-series history, reverse-lookup arguments, caches,
the by-ID reader overlap (WS11b), the explanation's `sizing_unavailable` default (F16, WS11b),
risk-step policy (M5, execution-policy RFC), values in the comparison table (would reverse D3),
teaching including renv (WS12) and second-host handoff (WS13).
