# WS11b C1, C2, C4 · walk-forward navigation, resource ownership, promotion provenance

Agent-drafted (Claude) under the orchestrator's brief `C1_navigation.md`,
from the maintainer's WS11b brief (2026-12-28). Installed ledgr 0.3.0 from
baseline `4bbd890d` (= Cut 58 `e062efe0`), audit library, Windows x64,
R 4.6.1, DuckDB 2.0.1 ([environment](../environment.md)). Public calls only,
except one block marked INTERNAL and one planted scoring fault
(`testthat::with_mocked_bindings`, as in
`tests/testthat/test-walk-forward-fold-lifecycle.R`). No test helper sourced.
Disposable synthetic stores under the scratch area. No vendor data.

M1 tags: `baseline` current installed behaviour; `pending-M1` accepted M1
behaviour not yet integrated; `new` WS11b finding; `revalidate-after-M1`.

## Findings

| ID | Researcher task | Observed | Consequence | Evidence | Remedy · owner | Class | M1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **C4-1** | Was run X promoted, and from what? (Task 6) | `ledgr_run_promotion_context(exp, id)` returns `NULL` for a run ID that does not exist and for an experiment on another store. `ledgr_run_info()` and `ledgr_run_open()` refuse the same ID with `ledgr_run_not_found`. Help says `NULL` means a direct run. The accepted native-fields RFC (`rfc_inspection_reporting_api_v0_2_3_native_fields.md` §2) says a missing audit cannot establish that a run was direct. | A typo or wrong store reads as "direct run, no selection". That misstates the selection history (in-sample selection). | `promo_checks.csv` by-id `unknown-id`, `wrong-store`, `direct`; independently reproduced by `../surfaces/synthetic_notes.csv` rows 19-22 | **ESCALATED.** Smallest repair: refuse an unknown `run_id` with `ledgr_run_not_found` before the fetch, and change the help to "`NULL` when no audit is stored". Alternative: retire the reader under H1 (see C4-6). Owner: maintainer, then the H1 disposition | Confirmed correctness defect (reader refusal gap), low severity | new |
| C1-1 | Open fold *k*'s held-out run | `wf$test_runs` is an unnamed list compacted to folds that produced a test. Live it omits folds without a candidate. Reopened it also omits FAILED folds whose test ran. In fixture S (folds none, train, previous) `wf$test_runs[[2]]` is fold 3's run, live and reopened. No warning. | Positional indexing silently returns another fold's valid run. Positional alignment with `wf$folds` breaks the same way. | `nav_checks.csv` S `*-position-*`; F, X `reopened-listed` | WS12: teach the ID route (R2). Do not teach position. v0.3.1/Horizon: consider naming elements by `fold_seq`. Not escalated because no help page or article teaches positional access. The macro plan predicted the trap. | Discoverability or teaching | baseline |
| C1-2 | Follow a fold to its test and inspect it | `wf$folds$test_run_id` (also `wf$selected`, `candidate_comparison`) plus `ledgr_run_open(snapshot, id)` works the same live and reopened. It gives fills, completion, metrics, diagnostics and `ledgr_run_explain()`. Its fills and equity are identical to the live handle's. The run's metric equals the degradation and comparison value. | No missing function: the recipe has one filter and one open. | `nav_checks.csv` `*-fold*-open`, `*-handle`; `recipes_output.txt` R1-R3 | Keep the route. WS12 teaches it. **A fold-to-run export is not justified** (see assessment) | No demonstrated problem; teaching | baseline |
| C1-3 | Inspect a PARTIAL fold's stopped test on the bar clock | `ledgr_run_open()` refuses the INCOMPLETE test run live and reopened with `ledgr_run_terminal_evidence_invalid`. The session reopens and lists the run in `test_runs`. Only the live handle reads it (completion `INCOMPLETE corporate_action_cash_refused`, 1 equity row). On declared sessions, fixture P opens fine. | After reopening, nobody can inspect the held-out stop. | `nav_checks.csv` PB `*-fold2-open`, `live-fold2-handle-only` | Accepted repair: `rfc_incomplete_reopen_v0_3_0_synthesis.md` §1 (branch `fix/m1-incomplete-reopen`). Owner M1 | Existing accepted obligation | pending-M1, revalidate-after-M1 |
| C1-4 | A fold whose test ran DONE but scoring failed | `ledgr_walk_forward()` raises the scoring error and returns no live result. After reopening, the fold is FAILED. The comparison test state is `failed` and the run is omitted from `test_runs`. Its DONE run opens by `folds$test_run_id` and gives its own metric. `ledgr_candidate()` refuses. | Matches the contract ("A failed scoring step can still have a DONE terminal record"). A reader who trusts `test_runs` to list every executed test misses it. | `nav_checks.csv` F | WS12: `test_runs` lists only DONE and PARTIAL folds. Use `folds$test_run_id` for every executed test | Teaching | baseline |
| C1-5 | A fold whose test execution failed | No live result. The FAILED run refuses `ledgr_run_open()` with `ledgr_run_not_complete`, and the message points to `ledgr_run_info()`. The comparison shows `test_score_state = "no_test"` with `fold_status = "FAILED"` and the run ID. | Read without `fold_status`, "no_test" hides an executed and failed test. This is the contracted state (no test evaluation recorded) and the Cut 58 test pins it. | `nav_checks.csv` X | WS12: read `fold_status` together with the test state | Teaching | baseline |
| C1-6 | Distinguish `ledgr_candidate(wf, k)` from the test run | The candidate gives settings and `provenance$walk_forward` (session, fold, keys, `test_run_id`, scores, source fold). It refuses none, PARTIAL and FAILED folds, which are the folds most worth inspecting. It is a promotion input, not held-out evidence. | Researchers may treat extraction as "opening the fold". | `nav_checks.csv` `*-candidate` | WS12 | Teaching | revalidate-after-M1 (Q1 admission) |
| C1-7 | Join training and held-out scores yourself | In unseeded sessions the selected training key equals the test key. In seeded sessions (B) they differ. A join of `wf$scores` train and test rows on `candidate_key` then returns no rows. The comparison joins correctly by fold. | An empty join, not wrong numbers | `nav_checks.csv` `*-trainkey` | WS12: use `candidate_comparison`, or join by `fold_seq` | Teaching | baseline |
| C1-8 | From a run, find its session and fold | `ledgr_run_info()` and `ledgr_run_list()` carry no session or fold field. Only the run ID's internal pattern `wf_<session>_fold_<k>_<key>` encodes the link. The documented join is `folds$test_run_id`. | One join over listed sessions. Not a gap. | `nav_checks.csv` S `runlist`, `runinfo` | Retain; mention in WS12 | No demonstrated problem | baseline |
| C1-9 | Discover the route at all | The walk-forward article never shows `test_runs`, the comparison or opening a held-out run. The result print names `x$degradation`, `x$folds` and `x$candidate_comparison` but not the test runs. `?ledgr_walk_forward` says only "selected test-run handles". | Correct navigation is undiscoverable | `vignettes/walk-forward.qmd`, `R/walk-forward.R:459`, `man/ledgr_walk_forward.Rd` | WS12 | Discoverability | baseline |
| C2-1 | Release resources, live and reopened | `invisible(lapply(wf$test_runs, close))` works live and twice in a row. On a reopened result it errors: `no applicable method for 'close' applied to an object of class "character"`. Both articles hide the idiom in `include: false` cleanup chunks, and the help examples never close test runs. `close(wf)` errors (no method). | The taught idiom needs knowledge of the live and reopened representations | `nav_checks.csv` B `c2-close-*` | WS12: close only a live result's handles; a reopened result holds IDs; close the snapshot | Discoverability or teaching | baseline |
| C2-2 | Is anything actually held open? | Live test-run handles hold no DuckDB connection between calls (INTERNAL check: all FALSE). The store file can be moved with handles never closed. A closed handle still reads. Handles from `ledgr_run_open()` survive closing the walk-forward handles. An unclosed handle's only symptom was a one-time console line at the end of the process: `ledgr auto-checkpointed durable run '…'. Prefer close(bt) for deterministic cleanup.` (`nav_stderr.txt` stays empty because it fires after the last statement) | No resource leak to manage | `nav_checks.csv` B `c2-*`; probe console | **`close(wf)` not justified** (see assessment) | No demonstrated problem | baseline |
| C2-3 | A session that fails partway | FAILED sessions (F, X) leave no handle: the store moves after closing the snapshot. This is covered by the existing cleanup test. | No ownership burden on failure | `nav_checks.csv` F, X `leak` | Retain | No demonstrated problem | baseline |
| C4-2 | See the comparison population as a table | `pc$candidate_summary` is an unnamed list of 23-field member records with nested `provenance` and `risk_plan`. `dplyr::bind_rows()` refuses (`vctrs_error_incompatible_size`). A per-member `lapply` works. | Population analysis needs list traversal | `promo_checks.csv` `population-table`; `recipes_output.txt` R6 | WS12 recipe now. Projection reader v0.3.1 (with Q6 integration) | Useful convenience | revalidate-after-M1 (Q5 format) |
| C4-3 | What population was compared? | The audit stores the view passed to `ledgr_candidate()`. From `review$ranked` that is the completed rows only (4 of 8 attempted; failures absent and no attempted count). A walk-forward promotion stores a one-member view, but the fold's full training population is reachable through `provenance$walk_forward$session_id`, `ledgr_walk_forward_open()$candidate_comparison` and `fold_seq`. | Limits must be taught, not repaired | `promo_checks.csv` `population`, `fold-population`; R6 | WS12. Q6 keeps the full ranked population | Teaching; accepted obligation | pending-M1 (Q6) |
| C4-4 | Which ranking rule chose it? | Sweeps record no ranking expression. They record only view order, member metrics and the note. Walk-forward records the criterion, scores, source and source fold. | The rationale lives in the note | `promo_checks.csv` `ranking` | Accepted: Q6 adds no persistent representation. WS12 | Retain and explain | pending-M1 (Q6) |
| C4-5 | Reopen the source experiment | A never-saved sweep's recorded ID refuses `ledgr_sweep_open()` with `ledgr_sweep_not_found`. A later `ledgr_sweep_save()` under the default ID makes it reopenable. A walk-forward source is a session ID stored in `source_sweep$sweep_id` (`evaluation_scope = "walk_forward"`). `ledgr_sweep_open()` refuses it and `ledgr_walk_forward_open()` works. The print says "walk-forward session". | Field name misleads anyone navigating the record | `promo_checks.csv` `source-unsaved`, `source` | WS12. The naming question goes to the H1 owner | Teaching | baseline |
| C4-6 | Handle vs by-ID reader | Three readers return identical records live and after reopening: `ledgr_promotion_context(bt)`, `ledgr_run_promotion_context(exp, id)` and `ledgr_run_info(snapshot, id)$promotion_context`. The by-ID twin uses `exp` only to locate the store: an unrelated experiment returns the same record. It is the only one that does not refuse unknown IDs. | The by-ID twin earns no unique capability here. Timings: see `../surfaces/` | `promo_checks.csv` `twins`, `reopened`, `locator`, `run-info` | Input to H1: Consolidate onto `ledgr_run_info()$promotion_context` and the handle reader, or Keep with the C4-1 refusal | Simplification candidate (H1) | baseline |

## Verified shortest public recipes (WS12 handoff)

Executed live and reopened by [recipes.R](recipes.R) on fixture S, with
folds none, train and previous. Every check passes ([output](evidence/recipes_output.txt)).

```r
# Fold k: what was selected, from where, and its held-out score and run.
wf$candidate_comparison |> filter(fold_seq == k, selected)
ledgr_candidate(wf, k)$params        # settings; refuses folds without a completed test

# The actual held-out run of fold k (live or reopened alike).
id <- wf$folds$test_run_id[wf$folds$fold_seq == k]
bt <- ledgr_run_open(snapshot, id)   # FAILED test: ledgr_run_info(snapshot, id)
ledgr_results(bt, "fills"); summary(bt, what = "completion"); ledgr_run_explain(bt, instrument)
close(bt)

# A colleague without the session ID.
ledgr_walk_forward_list(snapshot)
wf <- ledgr_walk_forward_open(snapshot, session_id)

# Cleanup: only a live result holds handles; a reopened one holds run IDs.
invisible(lapply(wf$test_runs, close))   # live result only
ledgr_snapshot_close(snapshot)

# Promotion provenance.
audit <- ledgr_promotion_context(bt)     # or ledgr_run_info(snapshot, id)$promotion_context
audit                                    # selected, settings, scores, source, note, identity
bind_rows(lapply(audit$candidate_summary, \(m) tibble(candidate_id = m$candidate_id,
  status = m$status, sharpe_ratio = m$sharpe_ratio)))
walk <- audit$selected_candidate$provenance$walk_forward      # fold promotions only
ledgr_walk_forward_open(snapshot, walk$session_id)$candidate_comparison |>
  filter(fold_seq == walk$fold_seq)
```

Do not teach `wf$test_runs[[k]]` (C1-1). Do not join train and test
score rows on `candidate_key` (C1-7). Do not call `close()` on a reopened
`test_runs` (C2-1).

## C1 · fold-to-run assessment

The relationships hold on every fixture. `wf$folds$test_run_id`,
`wf$selected$test_run_id` and the selected `candidate_comparison` row name the
same run. That run is `ledgr_run_open()`-able wherever the run reader admits
its status, and its evidence equals the live handle's. `fold_seq` is the key and
`test_runs` is a compacted convenience list without names. Recipe R2 is one
filter and one open, the same live and reopened. A `ledgr_walk_forward_run(wf,
fold_seq)` would save one line, add an export and duplicate `ledgr_run_open()`'s
refusals. **Not justified for v0.3.0.** The real gaps are discoverability (C1-9),
the positional trap (C1-1) and the bar-clock INCOMPLETE reopen, which M1
already owns (C1-3). Naming `test_runs` by `fold_seq` is a small v0.3.1 shape
change worth considering. It would not stop `[[2]]` from being read as a
position.

Strongest evidence against this: a researcher will reach for `wf$test_runs`
first, because it is the only field named "test runs", and it misleads silently
in exactly the multi-fold cases that matter (C1-1, C1-4). If WS12 teaching
proves insufficient, the minimal product change is names. A new function is not.

## C2 · ownership assessment

Ownership is clear in code: the walk-forward frame owns test handles until
hand-off and closes them on failure. The caller owns them afterwards.
Separately opened handles are independent. Repeated `close()` is idempotent.
In practice the live handles hold no connection between calls, and closing
only marks them closed and checkpoints. Not closing costs one deferred
console line. The only demonstrated problem is representational: the
taught `lapply` idiom fails on reopened results, and articles and help never
show cleanup. `close(wf)` would fix the idiom error and nothing else. **Not
justified for v0.3.0.** Teach instead (WS12). Horizon at most. Also observed:
a read-only store file cannot be opened at all (`duckdb` IO error, Access is
denied). This is already raised in `cut_review_51.md` (read-only locations),
belongs to Task 6 handoff and is not an ownership issue.

## C4 · comparison

| Question | `ledgr_promotion_context(bt)` | `ledgr_run_promotion_context(exp, run_id)` |
| --- | --- | --- |
| Needs | a handle (`ledgr_run_open(snapshot, id)` or live) | any `ledgr_experiment` on the store; strategy irrelevant |
| Unknown run or wrong store | open refuses `ledgr_run_not_found` | **`NULL`, same as an existing run with no audit** (C4-1) |
| Value | identical to the twin and to `ledgr_run_info()$promotion_context`, live and reopened | same |
| Selected candidate | `$selected_candidate$candidate_id`; print "Selected" | same |
| Comparison population | `$candidate_summary`: list of member records, the view given to `ledgr_candidate()` (C4-2, C4-3) | same |
| Selected position | `$selected_position` and print "member i of n" | same |
| Effective parameters | `$selected_candidate$params` and `$feature_params`; print "Strategy" and "Features"; equals `ledgr_run_info()$params` | same |
| Ranking or selection recorded | sweep: view order, member metrics, note; walk-forward: criterion, train and test scores, source, source fold (C4-4) | same |
| Source experiment | `$source_sweep` (19 fields; `sweep_id` is a session ID for walk-forward) | same |
| Limits | an unsaved sweep is not reopenable; the population is the view only, not the attempted grid (C4-3, C4-5) | same |
| Traversal | the print answers selection, settings, scores, source, note and identity in 11-13 lines; the full record has 408 leaves at depth 6 and the population needs `lapply` | same |

Compact audit and saved sweep stay distinct. The audit never substitutes the
grid, and only a saved sweep or the walk-forward session holds the attempted population.

## M1 revalidation inventory

- C1-3 after the D1 reader: rerun `nav_probe.R` fixture PB. Expect `ledgr_run_open()` to admit the bar-clock INCOMPLETE test, live and reopened.
- After D1 admission (safe retry): retry fixtures P and PB on the same store. Check that `folds$test_run_id`, comparison rows and scores survive. This audit did not exercise retry; M1 owns it.
- After Q1 and Q6: rerun `promo_probe.R` with `ledgr_candidate(review, k)`. Check that the audit population is the full ranked population, that `selected_position` is correct and that extraction is equivalent to `ledgr_candidate(review$ranked, k)`. Also recheck C1-6 refusals.
- After Q3: rerun fixture S, whose comparison score states include INCOMPLETE training (DDD), and P, which already withholds test Sharpe.
- After the Q5 format transition: rerun `promo_probe.R` (`promo_paths.txt` shape, C4-2) and the three-reader equality.

## Evidence index

| File | What |
| --- | --- |
| [nav_probe.R](nav_probe.R) | C1/C2 probe. Fixtures: S (declared sessions; none, train and previous folds; failing and incomplete training), P (declared-session PARTIAL), PSF (P with a planted test scoring failure on the INCOMPLETE run), PB (bar-clock PARTIAL, after M1's reopen recipe), F (bar clock; DONE test, planted scoring failure), X (bar clock; test execution failure), B (help-page shape; C2 checks). Run: `Rscript nav_probe.R <out> <work>` |
| [promo_probe.R](promo_probe.R) | C4 probe: promotions from a never-saved review ranking, a filtered view, a saved sweep and a walk-forward fold; three readers; unknown ID and wrong store |
| [recipes.R](recipes.R) | WS12 recipes, executed live and reopened, with checks |
| [evidence/nav_checks.csv](evidence/nav_checks.csv), [nav_log.txt](evidence/nav_log.txt), [nav_stderr.txt](evidence/nav_stderr.txt) | C1/C2 results (YES/NO answer the question as asked; NO is not always a defect) and prints |
| [evidence/promo_checks.csv](evidence/promo_checks.csv), [promo_log.txt](evidence/promo_log.txt), [promo_paths.txt](evidence/promo_paths.txt) | C4 results, audit prints, full record shape |
| [evidence/recipes_output.txt](evidence/recipes_output.txt) | Recipe outputs and checks |

Credits: Cut 58 lifecycle tests and fixtures (`terminal_settlement_book`,
`comparison_states_book`), `dev/audit/cut58/ws119/score_states.R`, the M1
reopen probe (`6512a01c:dev/audit/m1/reopen/`), the macro plan WS11b audit
question (which predicted C1-1 and C1-7), and the inspection-reporting native
fields RFC (C4-1 context).
