# LDG-3298 cross-review, Type 1: bundles F1 and F2

You review author bundles of ledgr's test-suite rework (an R backtesting package). Type 1:
verify the work against the accepted direction, and independently ask whether its inputs are
right. If you think the accepted direction itself is wrong, say `NEEDS_TYPE_2` with the reason;
do not redesign. You did not write these bundles. Wrong answers only: report defects, not praise.

Read-only review. Do not edit, commit or delete anything in the repository. Write your findings
only to `C:/Users/maxth/ledgr-wt/l98-out/review/R1-review.md`. Worktree (the integrated state of
all eleven bundles): `C:/Users/maxth/ledgr-wt/l98-rev` at commit `3f9082e1`. The base before
LDG-3298 is commit `4024bbc0`; read an old block with
`git -C C:/Users/maxth/ledgr-wt/l98-rev show 4024bbc0:tests/testthat/<file>`. Use absolute paths and
`git -C`; never `cd X && ...`. If you run R, use
`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"` with
`.libPaths(c("C:/Users/maxth/ledgr-wt/cut29-lib", .libPaths()))` and
`testthat::test_file(<file>, package = "ledgr", load_package = "installed")`, one R process at a
time, from a directory outside the worktree; never `pkgload::load_all`, never the profile runner.

## Accepted direction (read first)

- `dev/test_cut/ldg3298/BRIEF.md`: the authoring brief the bundles followed (the maintainer's
  decisions, the form, claims, fixtures, budgets and rules). It is the acceptance criterion.
- `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`: the Cut 29 entry's decisions (4) to (11) and
  LDG-3298's acceptance; `inst/design/ledgr_v0_2_3_spec_packet/suite_disposition_29.md`.
- `dev/test_cut/evidence/ldg3295/disposition.csv` (each old block's accepted decision and reason)
  and `claims_disposition.csv`.
- `tests/test-control-plane.R` (the declaration form) and `inst/design/contracts.md` (the anchors).

## The bundles

- F1: fold entry, execution timing, pulse seeds, sweeps and walk-forward (rewrites retained fold-core blocks into test-fold-<topic>.R).
- F2: fold carrier, publication, accounting replay, accounting (rewrites retained fold-core blocks into test-fold-<topic>.R).

For each: its work table `dev/test_cut/ldg3298/work/<B>.csv` (every old block it handled, line
numbers at `4024bbc0`), its ledger `dev/test_cut/ldg3298/ledger/<B>.csv`, its fault preview
`dev/test_cut/ldg3298/preview/<B>.csv`, its report `dev/test_cut/ldg3298/reports/<B>.md`, and the
files it owns (`dev/test_cut/ldg3298/owners.csv`; renamed and combined files are named in the
ledger's `new_file`). Retained fold blocks also update `dev/test_cut/ws52/mapping/<topic>.csv`.

Integration changes (the integrator's, not the authors'): `tests/claims.yml` composed from the
bundles' copies; ten duplicate transfer blocks dropped from N1's files; claim end states in
`dev/test_cut/ldg3298/ledger/integrator.csv`.

## What to check

1. **Disposition applied as written.** Sample at least 25 rows per bundle (all deviations named
   in the report, plus random others). Each `delete` is gone; each `merge` put the source's
   distinguishing assertions into its target (read both); each `review` move carries the marker.
   A deviation must be named in the report with a reason that holds. Flag silent deviations.
2. **No oracle changed to pass.** For converted keeps, compare old and new: setup, fixture and
   expected values unchanged except title, declaration, comments, history words and an
   allowed shared fixture with the same input. Flag any changed expected value or weakened
   expectation (tolerance, `expect_true(length(x) > 0)` in place of a literal, a dropped case).
3. **Rewrites of retained fold blocks.** Each keeps its old independent oracle (the same expected
   values compared with the same thing) or takes pin form with provenance. Flag a rewrite that
   now compares two current-code runs where the old block had an independent value, or that
   drops a case its claim's scope names.
4. **Claims.** Each block declares one claim whose scope matches what it asserts, with the right
   contracts.md anchor and profile. Every `absorbed` end names an absorbing claim whose scope
   covers the old claim and an assertion that detects the old claim's smallest violating
   behaviour; check each. Flag narrowing that the report does not name. List every narrowing
   (named or not) in one table; the maintainer decides those.
5. **Profiles and speed.** Moves to review follow the pre-approved rule (workers, real data,
   several durable runs) or are named as needing a decision. Flag expensive fast blocks.
6. **Form and slop.** Titles state a claim as a sentence; headers name anchors, oracle kinds and a
   true "Not tested here" list (check two of its pointers); no ticket, cut, workstream, bundle or
   version words in file names, titles or comments; comments say a rule, a reason or an input's
   shape, never narration; no dead helpers, no verbatim duplicate blocks, no copied product text
   as an oracle. Generic profile-move comments that state no actual reason count.
7. **Fault preview plausibility.** The detections fit the assertions; a fault an old block
   detected and the bundle no longer detects is named.

## Output

`R1-review.md`: a verdict line (`PASS` or `CHANGES_REQUIRED`), then numbered findings
`<ID>-n (major|minor|note)`, each with file:line, what is wrong, the consequence, and the fix.
Then the narrowing table (claim, clause lost, block, named in report yes/no). Keep it plain and
short; no praise, no restating the brief.
