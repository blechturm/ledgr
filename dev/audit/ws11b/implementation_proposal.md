# WS11b v0.3.0 implementation proposal (P1–P5), unnumbered

**Status:** proposal after independent Type 2 challenge
([review](challenge_review.md), [disposition](challenge_disposition.md));
supersedes [scope_proposal.md](scope_proposal.md). Agent-drafted by Claude.
Nothing is registered or implemented. M1 holds Cuts 61–65, WS122–127 and
LDG-3443–3451; numbers wait for the next allocation. Deferrals:
[deferrals.md](deferrals.md).

Each change states its scope-freeze exception: (1) correctness or
data-integrity defect, (2) material obstacle to a supported research task,
(3) reliable certification or publication.

## The five changes

### P1 · Promotion-context reader scoped to the experiment's run

- **Exception (1).** Unknown run IDs return `NULL` and foreign-snapshot IDs
  return another run's audit ([evidence](promotion_context/README.md),
  [challenge control](challenge/promotion-scope.csv)).
- **Change:** in `ledgr_run_promotion_context()`, resolve the run in the
  experiment's snapshot with the existing run-store row lookup and refuse
  `ledgr_run_not_found` before reading the audit; keep the selective audit
  read (not full run verification). Help for all three readers: `NULL`
  means no promotion audit is stored; it cannot establish a direct run.
- **Preserve:** valid direct and promoted behaviour; committed run survives
  a failed audit write; no backfill or marker; existing malformed and
  incompatible refusals; compact audit encoding and retry equality.
- **Witnesses** (topic `test-promotion-commit-and-audit.R`): direct;
  promoted; audit-write-failed; unknown; foreign snapshot; malformed,
  incompatible and orphaned audits. Planted fault: remove the scoped lookup.
- **Contract:** one sentence in `contract-promotion-commit`. NEWS. Type 1.
- **Files:** `R/promotion-context.R` (overlaps Cut 62 LDG-3445 promotion
  validation).

### P2 · Varying settings first in bounded sweep and review prints

- **Exception (2), task 5.** At 80 columns a constant setting can occupy a
  column while a varying one is hidden, so rows with different returns look
  identical ([workflows W8](workflows/README.md), [challenge](challenge/display.csv)).
- **Change:** among the three preferred setting columns, prefer settings
  that vary across the **printed preview rows** of the already-projected
  columns; stable declaration (projection) order within the varying and
  constant groups; visible missingness counts as variation; do not promote
  settings that render identically after clipping. One printed row, or
  variation only below the preview, keeps today's order. No second
  full-population scan.
- **Preserve:** IDs, status, lead metrics, ranking, values, returned objects,
  width and row budgets, determinism.
- **Witnesses** (topics `test-candidate-evidence.R`,
  `test-selection-status-and-eligibility.R`): 80 and 120 columns; sweep and
  review; constant-only; several varying; missing values; ties; truncated
  preview; different declared orders; numeric, character, date and
  structured settings. Planted fault: revert to declaration order.
- **Contract:** narrow amendment of the Cut 58 printing sentence. NEWS.
  Type 1. Measure print cost on a large sweep at implementation.
- **Files:** `R/display-text.R` (`ledgr_sweep_print_prefer()`), print call
  sites in `R/sweep.R` and `R/sweep-review.R` (same files as Cut 62
  LDG-3445/3446, different functions).

### P3 · History frames after ordinary transformations

- **Exceptions (2) tasks 1–2, and (1) for stale headers.** Autoprint fails
  after `select()`/`mutate()`; the header misdescribes rows after
  `filter()`/`head()`/`bind_rows()`; `ledgr_history_matrix()` raises a raw
  `simpleError` after a long `rename(value)`
  ([prototype](history_print/README.md), [challenge](challenge/history.csv)).
- **Change (`R/history-frame.R` only):**
  1. Print: rich header only when the frame passes the consistency check
     (cheap shape prechecks first, then the existing axis and key checks);
     otherwise an ordinary bounded table with a note. The rich header says
     it describes the **originating read**.
  2. Consistency: exact column-name and type checks (no `$` partial
     matching); long layout requires a numeric `value` and checks `source`
     when present; refusal stays `ledgr_invalid_history_result`.
- **Promise and limit:** structural validity only. A same-shape
  `bind_rows()` of two bar fields can pass; the wide layout has no row
  source column; in-place cell edits keep the rich header (metadata is
  provenance, not authentication).
- **Witnesses** (history topic file): the four failing verbs, one stale
  verb per layout, intact frames, valid long reorder and appended column,
  partial-match rename, non-numeric replacement, long `rename(value)`
  refusal. Planted faults: presence-only print check; remove the value and
  exact-name checks.
- **No** dplyr methods, reconstruction, dependency or S3 redesign. NEWS.
  Type 1. If the axis scan is costly on large frames, ship the shape
  prechecks, fallback and origin label with strict helper validation.

### P4 · NEWS accuracy and the standing removal rule

- **Exception (3).** Both private adapters broke on public removals; the
  fact constructors' `provenance` removal (Cut 57) is not in NEWS.
- **Change:** WS12 adds the NEWS line (affected fact constructors,
  `source_metadata_id` and the snapshot's `source_metadata` input). The
  standing rule (name removed or renamed public functions, arguments,
  classes and conditions, and documented result-shape breaks such as P5,
  with the replacement or migration) goes into the release-notes guidance
  of `inst/design/release_ci_playbook.md`, cross-referenced from C10. No
  gate, deprecation period or compatibility guarantee. Documentation only.

### P5 · Fold-aligned `wf$test_runs`

- **Exceptions (1) and (2), task 5.** `wf$test_runs` is compact; after a
  leading no-selection fold, `wf$test_runs[[2]]` silently returns fold 3's
  run, live, reopened and copied; a named compact list still does
  ([challenge folds](challenge/folds.csv), [navigation C1-1](navigation/README.md)).
- **Change:** `wf$test_runs` becomes a plain list with one slot per recorded
  fold in `fold_seq` order, named by `fold_seq`; available live tests keep
  their handles and reopened tests their run IDs; unavailable slots hold an
  explicit `NULL` (assigned with `[<-`, not `[[<- NULL`). One private helper
  builds the view for both result constructors: live from the existing
  compact acquired-handle list (kept for unwind), reopened from the verified
  fold rows. The stored reader gains a check that recorded fold sequences
  form a contiguous prefix from one, refusing with the existing
  evidence-invalid condition (the baseline reader accepted a planted gap).
- **Invariant:** `length(wf$test_runs) == nrow(wf$folds)`, names equal
  `fold_seq`, each non-`NULL` slot matches that fold's `test_run_id`.
- **`NULL` meaning:** this recorded fold has no test exposed in this
  collection; consult the fold record for execution status and any
  recorded run ID (a FAILED or failed-scoring fold may still have a run).
- **Caller migration:** cleanup guarded by `inherits(run, "ledgr_backtest")`;
  available-only iteration and counts via `Filter(Negate(is.null),
  wf$test_runs)`; check name membership before `[["k"]]`. Update production
  cleanup paths, the lifecycle test that uses compact index 1, help,
  vignettes and maintained dev scripts ([caller map](challenge/evidence.md#test_runs-caller-impact)).
- **Witnesses** (topic `test-walk-forward-fold-lifecycle.R`): all-complete,
  leading skip, two skips, no tests, previous selection, DONE and PARTIAL,
  failed execution, scoring failure after execution, interrupted and
  rolled-back publication, live/reopened/copied, numeric and character
  indexing, handle cleanup on success and failure, planted gap refusal.
  Planted fault: revert to compact accumulation.
- **Contract:** amend `contract-execution-walk-forward-folds` (shape,
  invariant, `NULL` meaning). NEWS as a documented result-shape break.
  No export, class, execution path, stored-format or identity change; no
  run opened to build the view. Type 1 at implementation; the Type 2
  challenge already covered the design.
- **Files:** `R/walk-forward.R`, `R/walk-forward-inspection.R`, lifecycle
  tests (overlap with Cut 61 WS122/WS123 retry and reopen).

## Grouping and sequencing against M1

| Order | Group | Contents | Why here |
| --- | --- | --- | --- |
| 1 | WS11b repairs, part A (can start now) | P3; P2 | P3 touches only `R/history-frame.R`, which no M1 cut changes. P2's functions are distinct from Cut 62's, but it shares `R/sweep.R` and `R/sweep-review.R`: land it before LDG-3445/3446 merge or rebase onto them, coordinating with M1 first. |
| 2 | WS12 (in flight) | P4 | Documentation and release-notes guidance only. |
| 3 | WS11b repairs, part B, after Cut 62 integration | P1 | Maintainer direction; shares `R/promotion-context.R` with LDG-3445. Revalidate audit equality after Cut 63. |
| 4 | WS11b repairs, part C, after Cut 61 WS122 (and WS123) integration | P5 | Shares `R/walk-forward.R`, `R/walk-forward-inspection.R` and lifecycle tests with retry and reopen; builds on their accepted integration; the publication and identity path stays with M1. |

Part B and part C can be one cut if Cuts 61 and 62 close together. Each
part takes one independent Type 1 close review. Repeat the shared P1/P5
witnesses after Cut 64's format transition and before WS12 teaches the
final shapes ([m1_revalidation.md](m1_revalidation.md)).
