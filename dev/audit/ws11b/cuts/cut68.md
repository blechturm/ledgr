# Cut 68 proposal · fold-aligned walk-forward test runs

Role: record
Status: draft
Authority: Proposal for maintainer approval. Identifiers proposed in the
[reservation handoff](reservation_handoff.md) (WS130, LDG-3455); only
tickets.yml can register the cut. Accepted scope:
[maintainer acceptance](../maintainer_acceptance.md) §1 P5.

Prepared now; implementation follows integrated Cut 61 (WS122 safe retry
and WS123 verified reopening). WS122 owns the session writer in
`R/walk-forward.R`. Cut 62 also changes the
[verified single-test row](../../../../R/walk-forward-inspection.R#L286-L342).
Coordinate shared lifecycle tests, help and contract hunks with M1 through
its planning owner. The session writer, economic execution, recovery and
identity stay with M1. Independently reviewable from Cut 67.

## LDG-3455 · P5 · one slot per recorded fold

Exceptions: correctness and a material obstacle to task 5. Both
constructions are compact:
- live, at [walk-forward.R:256](../../../../R/walk-forward.R#L256) and [:340](../../../../R/walk-forward.R#L340);
- reopened, at [walk-forward-inspection.R:80](../../../../R/walk-forward-inspection.R#L80-L84).

After a fold with no test, `wf$test_runs[[2]]` silently returns fold 3's
run, live, reopened and copied ([challenge folds](../challenge/folds.csv)).

- `wf$test_runs` becomes a plain list with one slot per recorded fold,
  aligned with the validated recorded fold prefix:

  ```r
  length(wf$test_runs) == nrow(wf$folds)
  identical(names(wf$test_runs), as.character(wf$folds$fold_seq))
  ```

  Each non-`NULL` slot corresponds to that fold's recorded test run. Live
  results keep backtest handles and reopened results keep run ID strings.
  Unavailable slots are explicit `NULL`, assigned with `[<-`.
- One shared private constructor builds the view for both result
  constructors:
  - live results, from the compact acquired-handle list and each fold
    row's `fold_seq`;
  - reopened results, from the verified fold rows.

  The compact acquired-handle list stays unchanged for unwind. No run is
  opened to populate the collection. Existing exposure and scoring-status
  policies decide which folds expose a test.
- Add the missing check to
  [`ledgr_walk_forward_read_session()`](../../../../R/walk-forward-inspection.R#L422):
  recorded fold sequences must form a contiguous prefix starting at one,
  and a valid empty prefix stays valid. Refuse with the existing
  evidence-invalid condition. The baseline accepted a planted gap.
- Help, contract and vignettes state:
  - `NULL` means no test is exposed through this collection for that
    recorded fold.
  - A failed fold may still have a committed run; the fold row's status and
    `test_run_id` tell you.
  - An unknown character name also returns `NULL`, so check membership in
    `names()` first.
  - Numeric alignment applies to the originally returned object.
  - `length()` counts recorded folds.
  - Iterating only over available tests needs
    `Filter(Negate(is.null), wf$test_runs)`.
  - Cleanup must respect actual ownership, for example
    `if (inherits(run, "ledgr_backtest")) close(run)`.
- Migrate every maintained caller in the [challenge caller map](../challenge/evidence.md#test_runs-caller-impact):
  production cleanup paths, the lifecycle test that uses compact index 1,
  examples, vignettes and maintained dev scripts.
- No new export, public class, stored-format change, execution path or
  identity change.

Witnesses: extend [test-walk-forward-fold-lifecycle.R](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R).
- **Fold patterns:**
  - all complete;
  - a leading unavailable fold;
  - two skips;
  - no tests;
  - previous-selection carry.
- **Statuses and failures:**
  - DONE and PARTIAL;
  - a terminal execution failure;
  - a scoring failure after execution;
  - interruption;
  - publication rollback.
- **Access:**
  - live, reopened and copied stores;
  - numeric and character indexing;
  - handle cleanup on success and failure.
- **Positive controls:** a planted sequence gap refuses; reverting to
  compact accumulation fails the witnesses.
- **Replay:** [folds.R](../challenge/folds.R).

## Verification and release boundary

- **Contract:** amend [walk-forward folds](../../../../inst/design/contracts.md#contract-execution-walk-forward-folds)
  for the shape, the invariant and the meaning of `NULL`.
- **NEWS:** a documented result-shape break, with the migration (P4 rule).
- **Identity:** no change to snapshot, run configuration or store format.
- **Release impact:** a public result shape and the new reader refusal.
- **Close review:** one independent Type 1 close; a design concern returns
  NEEDS_TYPE_2.
- **Evidence:** installed red/green, targeted topics with debug on, and the
  full debug suite, debug comparison and package checks in the final round.
- **Revalidation:** repeat the P5 witnesses after Cut 64's format transition
  and final M1 integration ([m1_revalidation](../m1_revalidation.md)).
