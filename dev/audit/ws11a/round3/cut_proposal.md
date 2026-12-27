# WS11a inspection delivery · Proposed cut

Status: revision 5, answering [cut review 1](review/cut_review_1.md) and its re-reviews
[1](review/cut_review_1_rereview_1.md), [2](review/cut_review_1_rereview_2.md) and
[3](review/cut_review_1_rereview_3.md); the maintainer disposed F1, F6 and F14 on 2026-12-27 and
authorized this revision and one focused re-review. Anything still open after it goes to the
maintainer. The maintainer settled M1 to M6 on
2026-12-26 (see [decisions](README.md#f--maintainer-decisions)). Drafted by
Claude Opus 5.5, 2026-12-26, against `release/v0.3.0` at `f7ec41ef`; revisions 4 and 5 against
`e2caaa78` (Cut 57 closed). No LDG, workstream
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

No execution identity change. Results are unchanged for strategies that do not read
`ctx$run_id`; in sweeps and walk-forward training that value is the candidate label and follows
M4 (maintainer, 2026-12-27). One experiment store schema bump covers two changed stored records
(M6 versions record, M4 generated labels). No new dependency. New exports:
`ledgr_walk_forward_list()` and `ledgr_run_preparation()` only (both accepted). Retired:
`ledgr_run_completion()`, `ledgr_valuation_summary()`, `ledgr_corporate_action_summary()`.

## Shape: one cut, five workstreams, three tracks

One cut keeps one NEWS entry, one contract amendment pass and one qualification. The work
splits into mostly disjoint file sets; the shared integration files are listed under
[Overlap](#overlap-with-native-cut-3-and-cut-56-both-closed), and each ticket adds only its own
entries there.

| Workstream | Content | Track | Starts | Review point |
| --- | --- | --- | --- | --- |
| W11A-A | Summary value, focused reads, retirements, point hint | 1 | after acceptance | Type 1 after T-A3 |
| W11A-D | Display and help repairs; M1; M4 (T-D4 after T-C2) | 1 | after W11A-A | Type 1 after T-D3 and after T-D4 |
| W11A-C | Preparation reader; provenance of used packages (M6) | 2 | after acceptance | Type 1 after T-C1 (with W11A-E) and after T-C2 |
| W11A-E | `time_in_market`, warm-up help | 2 | after acceptance | joint with the first W11A-C review |
| W11A-B | Comparison and session list | 3 | after acceptance (Cut 56 closed at `be7c1d87`) | Type 1 after T-B2 |
| W11A-F | Qualification and integration | — | after A to E | Type 1 cut close |

**Native cut 3 (Cut 57) closed at `e2caaa78`.** It removed `yyjsonr` from the package list
T-C2 replaces and moved the store schema to 135, so T-C2's bump goes to 136. No ticket waits on
another cut; T-D4 follows T-C2 and T-F1 needs every ticket.

Track 1 is serial because W11A-A and W11A-D both edit `R/backtest-results.R` and
`R/availability-results.R`. The maintainer chooses the order at acceptance: serial A, B, E,
T-C1, T-C2, T-D1 to T-D4, F; or the three tracks joining at F, with T-D4 after the T-C2 close
review. The tracks share `NAMESPACE`, the condition reference and index,
`test-api-exports.R`, `_pkgdown.yml`, contracts and NEWS. Each ticket adds only its own
entries there, with its code, and its workstream's close review checks them.

**Proposed governance variation.** Past cuts closed each workstream before the next started.
Parallel tracks need each workstream's Type 1 review before its own successor on the same
track only, with one cross-track edge: T-D4 waits for the T-C2 close review, so under three
tracks track 1 runs through T-D3 and resumes at T-D4 after that review. This is a sequencing
choice for the maintainer, not assumed here.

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
- **T-C1 Preparation reader (M).** New file. One row per prepared definition, joined to
  definitions read through checked hydration. Full status and row matrix: a complete set is
  returned on RUNNING, FAILED, DONE and INCOMPLETE; CREATED, and RUNNING or FAILED without rows,
  are `ledgr_run_preparation_unavailable` (M2), including a valid CREATED set; contradictory
  evidence refuses with `ledgr_invalid_run`; no definitions and no rows give typed zero rows.
  `provider_version` is the definition's recorded parameter; T-C2 adds `provider_attested`. Run info links to the reader and does not
  load it.
- **T-C2 Record the packages a run used (M, M6).** On Cut 57's record. The versions record
  keeps top-level R and ledgr and adds engine imports and the adapter packages the run's
  definitions attest at registration, with their direct imports. Unattested adapters are never
  recorded as providers. ledgr's adapter lookup, certification and provider record never load a provider that none of the run's definitions claim. A definition that claims provider parameters without attestation may load it during certification. A package the strategy itself requires is loaded by the strategy check and listed under strategy requirements. (Maintainer, 2026-12-27.) The record describes the registering session, lists the
  definition IDs each provider attested and is kept on retry; what prepared an attempt comes
  from `ledgr_run_preparation()`. Strategy requirements
  are shown from `strategy_record`, not stored again. One schema bump, shared with T-D4.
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
- **T-D3 Run IDs (S).** M1: `run_id` first on equity, fills, trades, availability and returns,
  at the shared boundary so `ledgr_results()` and `as_tibble()` agree.
- **T-D4 Stable short labels (S).** M4, after T-C2 and its close review. Base label `c` plus 7 hex of the pair
  hash, the same in every grid; only pairs colliding within one grid get longer labels.
  Author-named grids keep their names. All generated routes; grid binding verified.
- **T-E1 Direct repairs (S).** Check `metric %in% names(registry)` before indexing and list
  eligible metrics in the classed refusal. Correct
  [experiment.R:9-13](../../../../R/experiment.R#L9-L13),
  [walk-forward.R:86-87](../../../../R/walk-forward.R#L86-L87),
  [walk-forward.qmd:131-145](../../../../vignettes/walk-forward.qmd#L131-L145) and the
  calendar prerequisite at [experiment.R:184-188](../../../../R/experiment.R#L184-L188).
- **T-F1 Qualify (M).** On the integrated tree: matched base-versus-candidate
  public calls for identities, fills, equity and selections; query-boundary instrumentation
  with a positive control; handle release; copied answers without TTR; recorded costs;
  gallery replay at 80 and 120 columns; debug-on suite, debug comparison, build, check,
  pkgdown, guides, governance report, Linux before push.

## Revision 2 · response to cut review 1

| Finding | Change in [cut_draft.yml](cut_draft.yml) |
| --- | --- |
| F1 oracle and refusals | T-A1 pins base values (including metric attributes under default and non-default arguments) and one damaged copy per producer boundary; T-A2 compares against that base and checks the owning route's refusal, an intact route's success and the overview's refusal |
| F2 visible regressions | T-A2 owns both first screens: `print(bt)` status for every status, headline above sizing; exactly one cash count; executable point hint from the first counted row; multiple and secondary-only cases. T-A3 limits retirement to calls, exports and guidance, keeps value classes and topics, and keeps disclosure-witnessing print assertions |
| F3 comparison | T-B1 checks association against independently derived rows on a seeded multi-candidate session; failed invocation and post-scoring failure through persisted records on reopen; all score states; D4 refusal kept; filtered view with assumption-backed and absent-evidence rows; grouped projection |
| F4 session list | T-B2 scoped by snapshot hash; mixed-store witness, zero-fold session, damaged header beside readable neighbours |
| F5 preparation | T-C1 states the full status and row matrix, reads definitions through checked hydration, labels provider version as recorded definition evidence for verified adapters only, owns the run-info link and condition entry |
| F6 provenance | T-C2 keeps top-level R and ledgr; records engine and attested providers at registration; preparation evidence answers what prepared the exposed attempt; witnesses for each case; one schema bump with classed old-store refusal; after native cut 3 |
| F7 displays | T-D1 owns the walk-forward lead (many-fold case) and the issue cause at 80 columns; T-D2 projects parameters at print time only, with rules for overlaps, result-name clashes, missing and non-scalar values, and amends contracts.md:1012-1020 |
| F8 labels | T-D4: stable base label per pair, grid-local lengthening only for colliding pairs, all generated routes, grid binding verified; lands under T-C2's schema bump. T-D3 puts `run_id` at the shared boundary for `ledgr_results()` and `as_tibble()` |
| F9 qualification | T-F1 separates matched base-versus-candidate economics from the debug comparison, instruments the query boundary with a positive control, checks handle release and copied answers, records costs without gating the proof count, adds the pkgdown build |
| F10 dependencies | Native cut 3 is an explicit prerequisite; W11A-F depends on every workstream; maintainer chooses the order; shared integration points owned per ticket and checked at workstream reviews |

T-E1 now names `ledgr_walk_forward_metric_class_invalid` and the eligible names, as the review
asked.

## Revision 3 · response to the re-review

| Finding | Change |
| --- | --- |
| F1 | T-A1 saves structured values for schedule, warm-up, execution timing, quantity step and off-session bars; `ledgr_compute_metrics()` owns the metric-input fault; T-F1 gates no proof without a counted row and no connection for inapplicable valuation |
| F3 | Truncated view restored; every filtered or truncated row keeps scope and score states; print counts from all rows it receives |
| F5 | A valid CREATED set is unavailable (rows are written before RUNNING); contradictory rows refuse on any status; ordered `required_fields` must equal the definition's |
| F6 | `provider_version` is the definition's recorded parameter; T-C2 records attested definition IDs and adds `provider_attested`, covering TTR DEMA certified custom; version refusal source and timing stated; retry witness distinguishes attested, unverified and unavailable; NEWS aligned; T-C2 builds on native cut 3's dependency record |
| F7 | Cause by row kind: error fields, `stop_reason` or first warning; rendered print and `$issues` both asserted |
| F9 | Unused overview decoding routes to WS3 and WS9 whatever the proof count |
| F10 | One owner per condition (T-A3 `ledgr_invalid_summary_what`, T-C1 `ledgr_run_preparation_unavailable`); disjoint-tracks claim corrected |
| F11 | T-F1 adds a native-cut-3-only control; exact identity and economics parity against it; values and displays only against the pre-native base |
| F12 | Generated labels also lengthen when equal to an authored name in the grid; the grid keeps which labels are generated; witness through `ledgr_grid_add_baseline()` |

## Revision 4 · Cut 57 closed and the maintainer's dispositions

Cut 57 (native cut 3) closed at `e2caaa78` and is merged here. The prerequisite is met: no
ticket waits on another cut, T-C2 builds on Cut 57's package list (`yyjsonr` gone) and bumps
the store schema from 135 to 136, and T-F1 needs only one base, so F11's separate native-only
control is no longer needed. Shifted contract and `store-gate.R` line citations were updated.

| Finding | Change |
| --- | --- |
| F1 (maintainer, 2026-12-27: reword) | The no-proof gate applies when no `run_completion` row is stored; a stored row with zero refusals is proven, decoded and witnessed separately |
| F6 (maintainer, 2026-12-27: narrow the promise) | A provider no definition claims is never loaded or recorded by ledgr (wording qualified in revision 6); an unattested definition claiming provider parameters may load it during certification, unchanged, and is not recorded; the version check runs on fresh attempts only |
| F13 | Identities compared exactly and separately; economic tables on shared columns; selections matched by key, fingerprints and test run; the new `run_id`, labels in every stored and public field, and the versions record asserted on their own |

## Revision 5 · response to re-review 3

| Finding | Change |
| --- | --- |
| F6 | One wording of the narrowed promise everywhere, covering adapter collection, certification and the versions record; strategy-required packages are recorded as strategy requirements; a fresh attempt is one that enters preparation; witnesses for a mismatched version on a fresh attempt and for no check on return, recovery or INCOMPLETE return; declared-session admission check kept |
| F10 | T-D4 waits for the T-C2 close review in either order; under three tracks, track 1 pauses after T-D3 |
| F13 | Label inventory corrected: stored in grid members, `walk_forward_evaluations.candidate_label` and `sweep_candidates.candidate_id`; public in sweep rows, joined scores, live and reopened selections, degradation and comparison; test-role rows keep the test run ID |
| F14 (maintainer, 2026-12-27: accept and disclose) | In a sweep `ctx$run_id` becomes the new label; NEWS line and one contract sentence; witness strategy; compared separately in T-F1 |
| F15 | Revision 60 cited; units, fold visibility and four navigation checks mapped to owning tickets in T-F1; the fixed-neighbour sensitivity check ran ([param_space_fixed.txt](evidence/param_space_fixed.txt)) and is recorded in the README with the WS12 handoff |
| F16 | Header, retirement change list (stable rule-group links) and proof-path overlap row updated for Cut 57 |

## Revision 6 · patches from re-review 4

The maintainer chose to apply these and accept without a further review round (2026-12-27).

| Finding | Change |
| --- | --- |
| F6 | One qualified wording in the ticket, summaries, NEWS and README: ledgr's adapter lookup, certification and provider record never load an unclaimed provider; a strategy's own requirements are separate. The fresh-process no-load witness uses a strategy that requires no provider package |
| F10 | The governance paragraph and the serial order state the cross-track edge: T-D4 after the T-C2 close review |
| F13 | Label inventory adds `sweep_parameter_map.label`, the saved sweep membership digests, the promotion context and retained sweep tables, in the draft and here; saved-subset and reopened-promotion witnesses; labels compared apart from the economic columns |
| F14 | Equality is scoped to strategies that do not read `ctx$run_id`, in the summary, identity note, NEWS and qualification; label-dependent witnesses with an expected difference in a sweep and a checked walk-forward selection and test run |
| F15 | Unit, alignment and precision checks reach the backtest prints T-A2 changes; the first-screen checks add sweep settings, metrics and row order and the walk-forward criterion |
| F17 | The probe classifies cells by the displayed score: unavailable, failed or incomplete, observed zero, or value; a synthetic check covers a true zero and a nonzero score with no closed trade |

## Section 7 traceability

| Proof | Status today | Where in this cut |
| --- | --- | --- |
| 1 Component parity | Prototype parity 16/16, not product | T-A1 base values; T-A2 compares every component against them, live and reopened |
| 2 Selector refusals | Today accepted silently | T-A2 tests, by name and position |
| 3 Offline print | Prototype zero entries | T-A2 plain test: reprint after store rename; counts in T-F1 evidence, not tests |
| 4 Independent failure | Not exercised | T-A1 damaged copy per producer boundary; T-A2 owning refusal, intact success, overview refusal |
| 5 Explanation association | Cut 55 WS104 | T-F1 cites existing witnesses; no new test unless missing |
| 6 Comparison | Refusals covered (21 faults, [test-native-selection.R:115-150](../../../../tests/testthat/test-native-selection.R#L115-L150)) | T-B1 adds states, qualifiers, filtered and truncated counts, failed invocation, previous and none folds |
| 7 Readers on a copy | Agent probe on a copy without TTR | T-B2, T-C1 tests (empty, unavailable, present); T-F1 copied run with md5 and no TTR load |
| 8 Unchanged economics | n/a | T-F1 matched public calls on base and candidate for strategies that do not read `ctx$run_id`; label-dependent witnesses from T-D4; the debug comparison is separate |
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
| Calendar, price basis, availability disclosure, fold evidence, corporate actions | Retarget the retired names in [activation and calendar](../../../../inst/design/contracts.md#contract-availability-activation-and-calendar), [units and universe](../../../../inst/design/contracts.md#contract-availability-units-and-universe), [availability disclosure](../../../../inst/design/contracts.md#contract-availability-disclosure), [fold evidence](../../../../inst/design/contracts.md#contract-persistence-fold-evidence) and [corporate actions](../../../../inst/design/contracts.md#contract-result-corporate-actions). |
| [Walk-forward folds](../../../../inst/design/contracts.md#contract-execution-walk-forward-folds) | Comparison join rule and states. Refusals already present. |
| [Execution identity](../../../../inst/design/contracts.md#contract-execution-identity) | The `candidate_key` correction of synthesis Section 8. Still unapplied: [contracts.md:822-824](../../../../inst/design/contracts.md#L822) says the key includes fold and window-role inputs; Round 3 saw unseeded keys recur in all four folds ([naive_join](evidence/naive_join.txt)). Correct identity help with it. |
| [Current format](../../../../inst/design/contracts.md#contract-persistence-current-format) | `run_features` reader and its three answers, FAILED without rows is unavailable. Session list reads no linked run. |
| Sizing (quantity steps) | One sentence: whole-unit steps govern the sizing verbs; risk outputs stay literal. |
| M1 | `run_id` on every run result table. |
| [Run provenance](../../../../inst/design/contracts.md#L2973) (M6) | "dependency versions" becomes top-level R and ledgr plus engine and attested providers recorded at registration; preparation evidence answers what prepared an attempt; renv named for environment capture. Schema bump. |
| Sweep printing ([contracts.md:1012-1020](../../../../inst/design/contracts.md#L1012)) (M4) | Prints project parameters into columns at print time; returned values unchanged. |
| Condition index ([contracts.md:4387-4390](../../../../inst/design/contracts.md#L4387)) | `ledgr_invalid_summary_what`, `ledgr_run_preparation_unavailable`. |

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
  one column per parameter. Labels are names only. In sweeps and walk-forward training,
  `ctx$run_id` is the candidate label, so it changes with it; a strategy that acts on it can
  get different results there, including a different selected candidate.
- Run provenance records R, ledgr, the engine's imports and the feature providers the run's
  definitions attest at registration, with their direct imports, and shows the strategy's
  direct requirements beside them. `ledgr_run_preparation()` shows which prepared features
  each provider attested. ledgr does not load a provider package for a run whose definitions
  don't claim it; a package the strategy itself needs is listed with the strategy's
  requirements. Use renv
  or a similar tool to capture an environment.

## Overlap with native cut 3 and Cut 56 (both closed)

| Workstream | Files | Overlap | Class |
| --- | --- | --- | --- |
| A | `R/backtest-results.R`, `R/availability-results.R`, `R/valuation-summary.R`, `R/corporate-action-results.R`, `R/sizing-evidence.R`, `R/condition-reference.R`, `NAMESPACE`, `man/`, tests, 6 vignettes, `_pkgdown.yml` | Shared bind and prove entry ([snapshot-source.R:204-207](../../../../R/snapshot-source.R#L204-L207)) unchanged by Cut 57; the verified reads beneath it now reach rule 6 hashing and native fact metadata ([snapshots-hash.R:59-73](../../../../R/snapshots-hash.R#L59-L73), [availability-policy.R:144-157](../../../../R/availability-policy.R#L144-L157)) | Independent; T-A1 pins counts on the post-Cut-57 base |
| B | `R/walk-forward-inspection.R`, new `R/walk-forward-comparison.R`, new `R/walk-forward-list.R`, end of `ledgr_walk_forward()` in `R/walk-forward.R` | Cut 56 edited `R/walk-forward.R:628-685` and `R/sweep.R`; closed at `be7c1d87` | Independent |
| C | new `R/run-preparation.R`, `R/run-store.R` help, `R/strategy-provenance.R` (T-C2) | Cut 57 removed `yyjsonr` from the same list (closed) | Independent |
| D | `R/availability-results.R` print, `R/promotion-context.R`, `R/sweep-review.R`, `R/sweep.R` print section, `R/walk-forward-grid.R`, `R/backtest-results.R` help | `R/sweep.R` print section; Cut 56's region is closed | After A |
| E | `R/walk-forward-selection.R`, `R/experiment.R`, `R/walk-forward.R` roxygen, one vignette | `R/walk-forward.R` roxygen only | Independent; trivial rebase |
| F | all | final tree | After A to E |

Shared integration points: `NAMESPACE`, `R/condition-reference.R`, condition index help,
`tests/testthat/test-api-exports.R`, `_pkgdown.yml`, NEWS, contracts.

## Identity, storage, compatibility

Execution identity is unchanged: no execution key, seed, snapshot root, session ID, config,
params or grid hash changes, and run IDs and results are unchanged for strategies that do not
read `ctx$run_id`. Two stored records change for new writes, under one experiment store
schema bump owned by T-C2; older stores refuse with `ledgr_store_rebuild_required`
([store-gate.R:168-170](../../../../R/store-gate.R#L168-L170)). M6 changes the versions record
under its own binding; top-level R and ledgr keep their cross-check. M4 changes generated
labels. They are stored in walk-forward grid members and the grid binding
([walk-forward-grid.R:17-21](../../../../R/walk-forward-grid.R#L17-L21)),
`walk_forward_evaluations.candidate_label`, `sweep_candidates.candidate_id`,
`sweep_parameter_map.label` and the saved sweep's membership digests
([parameter-membership.R:39-48](../../../../R/parameter-membership.R#L39-L48)), the promotion
context's `candidate_id` and retained sweep tables
([sweep-retention.R:110](../../../../R/sweep-retention.R#L110)), but not in the session grid
hash ([walk-forward-identity.R:160-164](../../../../R/walk-forward-identity.R#L160-L164)). In
sweeps and walk-forward training the label is the strategy-visible `ctx$run_id`
([sweep.R:1230-1241](../../../../R/sweep.R#L1230-L1241)). Retired exports have no aliases
under the [pre-CRAN policy](../../../../inst/design/rfc_cycle.md#pre-cran-compatibility-policy).

## Not in this cut

`summary(sweep)`, plotting helpers, multi-series history, reverse-lookup arguments, caches,
the by-ID reader overlap (WS11b), the explanation's `sizing_unavailable` default (F16, WS11b),
risk-step policy (M5, execution-policy RFC), values in the comparison table (would reverse D3),
teaching including renv (WS12) and second-host handoff (WS13).
