# Codex task, campaign preparation 30: make the verified-opening steps of night 1 runnable

Role: task brief for one Codex run in its own checkout (a worktree branched
from `audit/ws3-ws9-campaign`). Preparation only: nothing you run is a
measurement result, nothing is registered, no night sheet is edited.

## Why

Night 1 has two steps on the shared harness, `verified_open_calibration`
and `verified_open_comparison` (`dev/audit/ws3_ws9/night/night1.csv`).
Their protocol exists as a draft,
`dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1/`, with a pair
checker beside it, `ws9-verified-open-1-check-pairs.R`. The maintainer
keeps these gates in full. Three things stand between the draft and a
window; this task does the parts that need no private input.

Read first: `dev/audit/ws3_ws9/campaign_minimum.md`, section 4, the row H
and the paragraph "H, the six-cell protocol";
`dev/audit/ws3_ws9/night/measurement_decisions.md`, section Q13 and the
first item of "To change once decided";
`dev/audit/ws3_ws9/night/reuse_inventory.md`, block 5;
`dev/bench/timing/protocols/cut57-snapshot/` and `dev/bench/cut57/`
(historical records: not edited, not sourced at run time).

## What to do

1. **The pair checker's attempt association.** As the decisions file
   describes: the checker takes the comparison directory's attempt ordinal
   once and requires the calibration to carry the same one, so a
   calibration attempt 1 cannot serve a separately approved comparison
   attempt 2. Correct it so each session is validated against its own
   directory's ordinal and the explicit calibration record, keeping every
   existing validity, identity, work and noise prerequisite. First
   reproduce the present refusal on synthetic records, then fix, then show
   with planted records that it still refuses: a calibration of another
   protocol, of another build, with other work strings, with a tiny noise
   value above 5 ms, and a missing calibration.
2. **The inputs that need no private data.** The six cells are: both tiny
   fixtures; the private workload at the default, one and four threads; and
   the 800,000-fact fixture. Build the two tiny fixtures and the
   800,000-fact fixture for both arms' store formats (base `be7c1d87`,
   installed read-only at `E:/ledgr-tmp/night-prep/libs/lib-be7c1d87`;
   candidate for rehearsal the integrated tree `5bec69a3e` at
   `../ws3-ws9-env/lib-5bec69a3`) with exported functions, into
   `E:/ledgr-tmp/night-prep/30/`, with an input registry in the shape the
   draft workload reads. The historical large-fixture builder is pinned to
   two old store formats (`dev/bench/cut57/build-public.R`); do not edit
   it: write the small companion the campaign needs,
   `dev/audit/ws3_ws9/night/measure/verified-open-inputs.R` (at most 90
   lines, usage line on top), reusing the historical recipe's definitions
   by copying only what is needed, unchanged, and saying which lines came
   from where. Record for each store its snapshot root, row counts and the
   build that wrote it. If the base build cannot build a fixture, report
   why; do not patch a library.
3. **Both arms, untimed.** With `dev/audit/ws3_ws9/tools/run_workloads.R
   --one`, run the three public cells once on each arm and compare every
   cell's work string between the arms
   (`dev/audit/ws3_ws9/cut43_gate/label_check.R` is the precedent). A
   difference blocks a window: report it, do not explain it away. The three
   private cells are not run by you; write the exact commands an operator
   would run for them and what each prints.
4. **What a window would take.** From your untimed runs, the seconds per
   cell and arm as sizing only, and the arithmetic for six cells, twelve
   pairs, calibration and comparison, with the private cells marked
   unknown.

## What to produce

1. The corrected pair checker, the inputs companion, the registry (local,
   under `E:/`, not committed) and its description.
2. `dev/audit/ws3_ws9/night/codex_report_prep_30.md`, at most 50 lines: per
   step done or not done and why; the refusals shown; the label comparison;
   the sizing; the operator commands for the private cells; anything in the
   draft protocol that would stop a registration.

## Rules

- Every clock you read uses `as.numeric(Sys.time())`. One R process of your
  own at a time; other sessions on this machine run their own R, which is
  expected and no reason to stop or wait. Stop instead of waiting if one
  run of yours exceeds five minutes.
- No private data: nothing under `E:/ledgr-data/`, no store you did not
  create. No power-plan or affinity change, no shared-runner window, no
  registration. Do not edit `night1.csv`, `night.R`, historical folders or
  anything under `R/`, `src/`, `tests/`.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration. Install nothing.
