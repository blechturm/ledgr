# LDG-3298 re-review, Type 1: bundles {BUNDLES}

You reviewed these bundles before (your review: `C:/Users/maxth/ledgr-wt/l98-out/review/{ID}-review.md`;
if you are a fresh reviewer, read it as the previous round's findings). The authors answered in two
rounds. Check that the answers hold. Read-only: do not edit, commit or delete anything in the
repository. Write only `C:/Users/maxth/ledgr-wt/l98-out/review/{ID}-rereview.md`.

Worktree: `C:/Users/maxth/ledgr-wt/l98-rev` at commit `{COMMIT}` (the integrated state after both
rounds). The pre-LDG-3298 base is `4024bbc0`; your first review read `3f9082e1`. Use absolute paths
and `git -C`; never `cd X && ...`; one R process at a time, from a directory outside the worktree,
against `C:/Users/maxth/ledgr-wt/cut29-lib` with `testthat::test_file(..., load_package = "installed")`;
never `pkgload::load_all` or the profile runner. Note: ten dead private functions are removed from
`R/` (maintainer decision) but still exist in that installed build.

## Read

- `dev/test_cut/ldg3298/FIX_BRIEF_1.md` and `FIX_BRIEF_2.md`: the integrator's and maintainer's
  decisions for the two rounds. They override your earlier findings where they conflict.
- Each bundle's `dev/test_cut/ldg3298/reviews/<B>-response-1.md` and `-response-2.md`, its ledger,
  report and preview.
- Maintainer decisions (2026-12-02): every narrowing recorded in round 1 is accepted, except LCL-0171,
  which F5 restored with a terminal-append witness; the article lint keeps its old population; eight
  named merge targets moved to review; nine plus one dead private functions removed.
- Integrator changes after round 2: history-named helpers renamed suite-wide (parse-token renames;
  string literals that feed frozen data kept), F3's duplicate history helpers dropped.

## Check

1. Each of your earlier findings addressed to these bundles: `fixed` (say where), `not fixed`, or
   `accepted by decision` (name it). A `stopped` or `disputed` answer: does the reason hold?
2. The round-1 and round-2 changes did not break what they touched: oracles unchanged, no case
   dropped, no new narrowing (round 2 forbade them), cheap assertions still fast (decision 4),
   review markers with true reasons, absorbed claims naming real assertions.
3. Round-2 speed changes: a block moved to review names another fast block that detects the same
   claim, and that block really does; shared setup does not let one block's failure leak into another.

## Output

`{ID}-rereview.md`: a verdict line (`PASS` or `CHANGES_REQUIRED`), then a table of your earlier
findings with their status, then numbered new findings `<ID>-Nn (major|minor)` with file:line, the
defect and the fix. Plain and short.
