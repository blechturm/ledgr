# Codex task, preparation 37: resolve the merge of the operator-held-input drivers

Role: task brief for one session in the checkout `ws3-ws9-campaign`. The
checkout is in the middle of a merge. Resolve the conflicts in the working
tree. Run no git command that changes the index or the history (no add,
commit, merge, checkout, restore, stash, reset); I stage and commit.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands and must not be built into any tool. Scratch:
`E:/ledgr-tmp/night-prep/37`.

**Host rule:** shared machine. Serial, smallest shapes, synthetic inputs
only, no power-plan or affinity change, all runs together under 20 minutes.

**Frozen:** nothing under `dev/bench/timing/` changes.

## State

`git merge prep/ws3-external-input` (tip `6e6f9ed68`) into
`audit/ws3-ws9-campaign` (`74a1c04b2`) stopped with conflicts in five files
under `dev/audit/ws3_ws9/night/measure/`: `grid-phases.R` (1 hunk),
`read-counts.R` (3), `reads.R` (4), `reconstruction-peak.R` (3),
`walk-forward.R` (3). `common.R` and `grids.R` merged as text without a
conflict; a clean text merge proves nothing, so read those two as well.

Both sides are independently confirmed code:

- Ours carries the reads family through its fifth round (`0a28bd0df`:
  result digest at publication and at checks, a warning while reading is a
  refusal, and the earlier rounds), the grid step through its third round
  (`dbb6430aa`), the dispatcher (`5ab286e6b`), and three edits of mine
  (`487901819`: short-book, grid and start-up inventories call
  `measure_complete(..., verify_digest = FALSE)`).
- Theirs carries the operator-held-input drivers through their fourth
  round (`fbcc1917e`, wording `6e6f9ed68`): one input descriptor, the
  universe check against the reference run before any clock
  (`measure_universe`, `grid_qualify_universe`), logs inside the designated
  output location, the refusals listed in `night/codex_report_prep_33.md`.
  That branch copied the reads and grid drivers at an earlier state and
  does not have all of ours.

## Task

Resolve so that the result has every behaviour of both tips. Nothing
either side refuses may be accepted afterwards; nothing either side checks
may be dropped; no clock may move relative to the work it timed on its own
branch. Where both sides changed the same lines for different reasons,
keep both effects. Where the two cannot both hold, do not choose: leave
that hunk, and report it with the two readings.

Add nothing that neither side has. No refactoring, no renaming, no new
helper unless both effects cannot be kept without one.

Then show it:

1. Parse every file under `night/measure/`.
2. Rerun the reads family's own negative and fault cases and one smallest
   public rehearsal each for reads, read counts, reconstruction and
   walk-forward (as in the first wiring pass, `night/wiring_report.md`).
3. Rerun the operator-held-input witnesses of `codex_report_prep_33.md` on
   their synthetic stand-ins: intended definition passes; rule removed,
   other scope, different list, missing and unknown `run_id` refused, for
   walk-forward, grid, start-up and profile; refusal before the first
   observation clock.
4. Rerun the three inventory checks of `487901819` (short-book companion,
   grids final inventory, start-up reference) on the saved outputs under
   `E:/ledgr-tmp/night-prep/36` if they are still readable, else at the
   smallest shape.
5. `night/night_selftest.R`.

## Report

`night/merge_report_37.md`, at most 60 lines, plain ASCII, no home path
(write `<home>/`): one line per conflict hunk (file, what each side had,
what the result keeps); anything in the two text-merged files you would
have merged differently; every behaviour of either tip you could not
keep; the results of steps 1 to 5 with counts; what you did not run. If
something in this brief cannot be done as written, stop and say so
instead of working around it.
