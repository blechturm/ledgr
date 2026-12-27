PASS_WITH_PATCHES

# Close review: WS118 (LDG-3438) with WS116 first review (LDG-3432)

- Mode: Type 1. Reviewer: independent clean-context Claude (track `r2`). Implementer: Codex CLI.
- Tree: `C:/Users/maxth/ledgr-wt/c58-t2`, `cut58/track2` at `1cfc24c7` against base `d22beb29`
  (one commit, 28 files, +574/-82). Worktree clean; not modified by this review.
- Inputs read: `tickets.yml` LDG-3432, LDG-3438 and the `- id: 58` entry; `contracts.md`
  "Scoring And Feature Start", "Walk-Forward Fold Lifecycle", "Current Store Format",
  "Open, List And Trust Boundary", "Store And Codebase Gates"; `tests/README.md`; the seven shapes.
- Scratch probes: `E:/ledgr-tmp/c58/r2/scratch/probe1.R`, `probe2.R`, `probe3.R`.

## Findings

### F1 (Medium): the preparation reader refuses split-source runs that every sibling reader reads

- Rule: `contract-snapshot-open-and-trust` ("Split snapshot/run DB mode must ensure the source
  snapshot from the snapshot DB ... Any reusable entry is keyed by the snapshot store, never
  the run store"); LDG-3432 opening ("find ... prepared features on a received file").
- Evidence: `R/run-preparation.R:56-57` calls
  `ledgr_snapshot_ensure_verified(con, snapshot_id, expected_root = source$root)` on the
  run-store connection for every source kind. For an `external` run, the store's same-ID
  snapshot is not the run's source. If its root differs, `ledgr_snapshot_ensure_verified()`
  raises `ledgr_run_snapshot_mismatch` (`R/snapshot-verification.R:152-153`). If no snapshot of
  that ID is in the store, it raises the same class (`:128-129`).
- Failure scenario (reproduced, `probe2.R` A, using the fixture shape of
  `test-result-reads-and-explanations.R:396-414` with an `ledgr_ind_sma(2L)` feature):
  `ledgr_run_info(local, "traded")` and `ledgr_run_open(local, "traded")` succeed;
  `ledgr_run_preparation(local, "traded")` refuses with `ledgr_run_snapshot_mismatch`. All evidence
  the reader needs (`runs`, config record, parameter owners, `run_features`) is in the run store.
  The same reader with the check restricted to embedded sources returned
  `1 row, sma_2, DONE`.
- No test exercises the reader on an external-source run, so nothing turns red.
- Patch (keeps the existing verification for embedded runs, where the store's snapshot is the
  source):

  `R/run-preparation.R:57`
  ```r
  -    ledgr_snapshot_ensure_verified(con, snapshot_id, expected_root = source$root)
  +    if (identical(source$kind, "embedded")) {
  +      ledgr_snapshot_ensure_verified(con, snapshot_id, expected_root = source$root)
  +    }
  ```
  Witness, `tests/testthat/test-result-reads-and-explanations.R`, after line 436 (in the
  existing split-source case, which already has `local` and run `traded`):
  ```r
  +  expect_identical(nrow(ledgr::ledgr_run_preparation(local, "traded")), 0L)
  ```
  The shipped code turns this red with `ledgr_run_snapshot_mismatch`. The patch turns it green.
- Maintainer alternative: drop the check altogether, as `ledgr_run_info()` does
  (`R/run-store.R:970-1005` never verifies the snapshot). The reader reads no snapshot content.
  The embedded-only guard is the smaller change and matches `ledgr_walk_forward_grid()`
  (`R/walk-forward-grid.R:76`), the nearest sibling. Neither choice changes acceptance.

### F2 (Low): committed article Markdown hand-edited and out of step with its source

- Rule: LDG-3438 acceptance 2 (article). `vignettes/walk-forward.md` is the committed render of
  `vignettes/walk-forward.qmd` (re-rendered at 33003d38).
- Evidence: `vignettes/walk-forward.md:119` reads "anything yet. Each fold's `selection_source`".
  The source at `vignettes/walk-forward.qmd:139-140` reads "anything yet; each fold's". The
  edited paragraph uses a straight apostrophe where the render uses a typographic one
  elsewhere (for example "today’s" further down).
- Failure scenario: the next re-render produces a diff in text nobody changed. Readers of the
  GitHub copy see wording that differs from the built article. No behaviour impact.
- Patch: `vignettes/walk-forward.md:119`, replace `anything yet. Each fold's` with
  `anything yet; each fold’s`, or re-render the article. (Pre-existing, not introduced here and
  out of scope: the same file's prose "-4.47 to 3.64" disagrees with its own degradation
  output, 4.23 to -4.26.)

### F3 (Info): `provider_version` reads only `params$ttr_version`

- `R/run-preparation.R:98` names the field `ttr_version`. Only `R/indicator-ttr.R:264,626`
  records a version parameter today, so this meets "the version parameter the hydrated
  definition records (for example params$ttr_version)". A custom indicator that stores
  `ttr_version` shows it as its provider version. The help says a custom claim is unverified
  (`R/run-preparation.R:21`). A second provider adapter must extend this line. No patch.

### F4 (Info): metric refusal message no longer names the metric's class

- `R/walk-forward-selection.R:117-130` merges the two refusals. `n_trades` no longer reports
  class `count`. The acceptance only asks for the eligible names. No patch.

## Orchestrator points judged

1. `R/run-record.R` refactor: behaviour unchanged. Order kept (set hash check, query, field
   match). Classes and messages kept (`ledgr_invalid_run`, both texts verbatim). The only
   differences are that `def$fingerprint` became an exact `[[` and `allowed` moved out of the
   closure. Neither changes a result for a well-formed definition. `ledgr_run_check_fields()`
   still returns `invisible(TRUE)`. Its five callers (`R/derived-state.R:93`,
   `R/run-registration.R:80`, `R/run-store.R:998,1189`, `R/walk-forward-inspection.R:585`) ignore
   the value. The new `ledgr_run_match_feature_fields()` returns the match positions, and only
   the new reader uses them.
2. Matrix: every cell is implemented (`R/run-preparation.R:66-84`) and has a witness that a
   planted fault would turn red (table below). CREATED with a complete set raises
   `ledgr_run_preparation_unavailable`. RUNNING, FAILED, DONE and INCOMPLETE return the set with
   the status in the attribute and the print header.
3. `provider_version` comes from the hydrated definition's `params` (`:87-98`) after
   `ledgr_run_parameters()` (`:54`). No run provenance is read. Witness: a custom definition
   recording `ttr_version = "0.0.1"` returns `"0.0.1"`, and `sma_3` returns `NA`
   (`test-persistence-current-format.R`, new case). Provenance would report the installed TTR
   version or nothing. The TTR case returns the recorded `0.24.4` (`probe3.R`).
4. `print.ledgr_run_info` (`R/run-store.R:1081`) is a constant `cat()`. It reads nothing and
   calls nothing. This meets "link it from ... output without loading it". It prints for
   feature-free runs too, which is acceptable.
5. Suite: run by this reviewer through the wrapper with track `r2`. The commit was installed
   first into `E:/ledgr-tmp/c58/r2/lib` with `install_tree.R` (exit 0) for worker-process
   tests. No locale override was used. Results are below.

## Per-line witness table

| Ticket line | Implemented | Witness (would fail if broken) |
| --- | --- | --- |
| 3438-1 `time_in_market` refuses with class, lists eligible names, no subscript error | `R/walk-forward-selection.R:117-130,147` | `test-walk-forward-fold-lifecycle.R` "ineligible walk-forward selection metrics list the eligible metrics". It goes through public `ledgr_walk_forward()`, checks unclassified and classified-ineligible metrics, the class and the exact list. Restoring `registry[[metric]]` gives a subscript error and fails the class check. |
| 3438-2 help and article: warm from earlier eligible history; scoring bounds decisions, fills, equity, metrics; explicit valuation names declared sessions | `R/experiment.R:9-16,188-189`, `R/walk-forward.R:76-88`, `vignettes/walk-forward.qmd:131-143`, `.md`, `man/*.Rd` | Prose, with no executable witness. Checked against `contracts.md:445-451` and `:1427-1441`. The claim was checked on the dense path, which is the deleted exemption: `probe1.R` shows a bar-native run opening 2020-01-15 decides at its first pulse with SMA(5) ready (fill 2020-01-16), and the first dense walk-forward test window does the same. No other help or article still teaches a per-window restart (grep). See F2. |
| 3432 scope: new file, checked hydration, help and output link, condition reference | `R/run-preparation.R`, `R/run-store.R:955,1081`, `R/condition-reference.R:557-563,583`, `man/ledgr_condition_classes.Rd`, `NAMESPACE`, `_pkgdown.yml` | The alias and prose meet `contracts.md:4404-4407`. `test-persistence-run-discovery.R` checks the pointer line. |
| 3432-1 no definitions, no rows: typed zero rows on every status | `:67-68,86-97` | The new current-format case loops all five statuses: names, `typeof` per column, `status` attribute. |
| 3432-1 contradictory rows refuse `ledgr_invalid_run` on any status | `:69-77`, `R/run-record.R:117-131` | The same loop on every status. A required_fields value differing from the definition (`['close']`) refuses. Wrong order (`['low','high']`), a partial set, an invalid `kind`, and a ghost row on a run without definitions all refuse. |
| 3432-1 CREATED with no rows or complete set: unavailable | `:78-84` | The loop checks a CREATED complete set (class and `status` field) and CREATED after deleting all rows. |
| 3432-1 RUNNING or FAILED without rows: unavailable | `:78-84` | Loop, after deleting all rows. |
| 3432-1 RUNNING/FAILED/DONE/INCOMPLETE complete set returned with status | `:86-97`, print `:104-108` | Loop: every column value, the `status` attribute, and the first print line. |
| 3432-1 DONE or INCOMPLETE without rows: `ledgr_invalid_run` | `:69-70` | Loop, after deleting all rows. |
| 3432-2 columns, order, types; `kind` certification; `provider_version` from definition, typed NA; help wording | `:86-97`, roxygen `:9-22` | The empty and full cases check names in order. `kind` is `custom`/`native`, and `verified_adapter` is checked in the probes. `provider_version` is `"0.0.1"`/`NA`. The help says "does not prove provider use". |
| 3432-3 damaged owner or binding refuses with the parameter class | via `ledgr_run_parameters()` `:54` | `test-native-run-parameters.R` new case: altered binding and deleted owner, both `ledgr_parameter_evidence_invalid`. |
| 3432-3 bar-native, declared-session, parameterized map, promoted candidate, walk-forward test run | `:52-97` | Same case: four routes with distinct `n`. It checks `feature_id`, `params`, `requires_bars`, `stable_after`, `required_fields`, `kind`, and the fingerprint and params hash against `ledgr_run_info()`. |
| 3432-3 verified copy without TTR: three answers, TTR not loaded, md5 unchanged | `:36-41,101` | Not in the suite. Implementer evidence: `dev/audit/cut58/ws116/preparation-copy.R` and `.txt`, a no-TTR library in a fresh process. Reviewer `probe3.R` (TTR installed, fresh process): TTR still not loaded after the read and md5 unchanged. Accepted as evidence. |

Outside scope: no new dependency, cache, execution branch, alias, migration or compatibility
path. Identity unchanged (no execution, config or record writes). Cut 58 shared files
(`NAMESPACE`, condition reference, `_pkgdown.yml`, `contracts.md`, NEWS) carry only this
track's entries. Tests are in topic files with behaviour titles. No existing expectation was
weakened. The test-only addition to `test-export-and-family-name-shapes.R` is harmless.

## Seven shapes (result reader `R/run-preparation.R`; helpers `R/run-record.R:101-131`)

1. One-row frame per element: none. One query for each of `runs` and `run_features`, then one
   `tibble::new_tibble()` from columns.
2. Full-table subset in a loop over ids: none. One `match()` of definition IDs to rows
   (`R/run-record.R:118`), then indexed column extraction (`:86`).
3. Per-element parsing or formatting: none. The `vapply`s extract fields over definitions. The
   count of definitions is fixed by the feature set and does not grow with bars, facts, events or
   candidates.
4. Per-row JSON: none. Parameter records come from the existing typed parameter reader.
5. Work computed and discarded: the snapshot verification (`:57`) is a gate whose result is not
   read. Once verified in the process, the snapshot is cached; on a fresh unverified handle it
   rehashes the snapshot once. It is the same gate as `ledgr_walk_forward_grid()`. See F1 for
   scope. The `rows$run_id %in% run_id` check (`:71`) cannot fire after the `WHERE run_id = ?`
   query. It costs nothing and is noted only.
6. Quadratic validators: none. The per-definition field check is linear in definitions.
7. Scalar writes into an environment-held vector: none.

End-to-end timing (`probe2.R`, 41 definitions including one TTR adapter, 2x260 bars, debug on):
first read on a fresh handle 0.15 s, repeat 0.116 s, `ledgr_run_info()` 0.182 s.

## Test results

- Topic files (wrapper, track `r2`, filter covering the five changed topic files):
  `SUITE files=5 tests=1086 failed=0 errors=0 skipped=0 warnings=0`, log
  `E:/ledgr-tmp/c58/r2/logs/suite-20261227-165545-native_run_parameters_persistence_current_format_persistence_run_discovery_walk_forward_fold_lifecycle_export_and_family_name_shapes.log`.
- Whole suite (wrapper, track `r2`, debug on, commit installed in `E:/ledgr-tmp/c58/r2/lib`):
  `SUITE files=85 tests=15494 failed=0 errors=0 skipped=1 warnings=0`, log
  `E:/ledgr-tmp/c58/r2/logs/suite-20261227-164850.log`. The single skip is the existing
  installed-parent sweep regression (`test-event-staging-and-parallel-sweeps.R:188`), which runs
  only under R CMD check. The test count matches the implementer's run. The implementer reported
  86 files where this run counted 85; the test totals are identical. No locale override was needed.
