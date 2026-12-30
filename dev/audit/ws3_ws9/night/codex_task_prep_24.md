# Codex task, campaign preparation 24: the Schur fold step of night 1

Role: task brief for one Codex run in its own checkout (a worktree branched
from `audit/ws3-ws9-campaign`). Preparation only: nothing you run is a
measurement result, and nothing is registered in `dev/bench/timing/`.
Other sessions work in sibling checkouts on other files; stay in yours.

## Why

Night 1 has a step `schur_fold` whose command is still "PENDING"
(`dev/audit/ws3_ws9/night/night1.csv`). It separates the cost of a build
from the cost of the composed helper: the handwritten rule on two builds,
and the composed rule on the retained build, for the isolated fold and for
the full run.

Read first, in this order:

1. `dev/audit/ws3_ws9/night/measurement_scope.md`, the row `schur_fold`.
2. `dev/audit/ws3_ws9/night/measurement_decisions.md`, section Q2.
3. The maintainer's decision on it, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md`,
   the part on the Schur comparison. Where this brief and that record
   differ, the record wins.
4. `dev/audit/ws3_ws9/night/reuse_inventory.md`, block 3, and the smoke log
   rows it cites: what exists and why it failed outside the runner.
5. `dev/bench/timing/protocols/cut52-helpers-1/` (workloads, matrix,
   protocol) and `dev/bench/v0_2_3_cut52_helpers/README.md`, "Schur fold
   exception". These are historical records: do not edit them.

His reuse-first instruction binds: the shared timing harness as it is, its
protocol layout, runner and checker. No new framework, no copy of harness
code. If something seems to need a harness change, stop and report it.

## What to write

1. A draft protocol folder `dev/audit/ws3_ws9/protocol_draft/ws9-schur-1/`
   with the four files the harness expects (`matrix.csv`, `thresholds.csv`,
   `workloads.R`, `protocol.md`).
   - Two cells, handwritten rule on both arms: the isolated fold and the
     full run. Eight pairs: 32 slots.
   - The workload forces the handwritten rule on both builds. The historical
     file switches the rule with the build; that switch must not survive.
   - Reuse the historical definitions (book, rules, construction, economic
     projection) by copying only what these cells need into the new
     `workloads.R`, unchanged, and say in `protocol.md` which lines came
     from where. The historical file is not sourced at run time.
   - The work string carries the economic projection, so the checker
     compares it across arms and slots.
   - Thresholds: validity sentinels as in the other descriptive drafts. No
     speed gate is set here; the historical allowance is not reused.
   - `protocol.md` says in plain words what each clock contains and what the
     three comparisons are.
2. `dev/audit/ws3_ws9/night/measure/schur.R`, 50 to 80 lines, usage line on
   top, with a worker mode (one composed-rule observation in a fresh
   process: fold clock and run clock) and a check mode (all expected
   observations present; the economic projection identical across the
   three cases: handwritten on the base, handwritten on the candidate,
   composed on the candidate). A parent mode may loop over fresh
   `Rscript` processes serially in a few lines; a shared dispatcher is being
   written by another session and will replace that loop later.

## The isolated fold clock

The historical workload obtained it by assigning a wrapper into the
installed package namespace. That is not allowed here: no assignment into a
namespace, on either build. Probe both builds by execution first and look
for a way through exported functions or through timing that needs no
change to the package (for example a clock around a public call that runs
exactly the fold, or separate profiling outside the timed process). If the
isolated fold clock cannot be had that way on both builds, stop that part,
keep the full-run cells, and report: the function at the seam, why no
public route reaches it, and the smallest instrumentation that would. That
question goes to the maintainer; do not answer it by building the
instrumentation.

## Builds

- Base `19c05266`. Candidate for the rehearsal: the integrated Cut 64 tree
  `5bec69a3e`, installed read-only at `../ws3-ws9-env/lib-5bec69a3`.
- Install `19c05266` with `dev/audit/ws3_ws9/tools/install_build.R` into a
  new folder under `E:/ledgr-tmp/night-prep/libs/`. One install at a time.
  If it does not build with the current toolchain, stop and report.

## Rehearsal, untimed

With `dev/audit/ws3_ws9/tools/run_workloads.R --one`, each cell on each arm
once, and the composed observations once per clock. Scratch under
`E:/ledgr-tmp/night-prep/schur/`. One R process at a time; these are small
fixtures (four instruments, 252 days): if a run takes more than two
minutes, stop and report instead of waiting. Balanced power plan as it is.
Then show the checks can fail: one changed fill in a copy of an
observation, one missing observation, the composed rule's projection
altered. Keep those outputs.

The work strings must be equal on both arms. Show it with the existing
label comparison (`dev/audit/ws3_ws9/cut43_gate/label_check.R` is the
precedent for comparing work strings per cell across arms).

## What to produce

1. The draft folder and `schur.R`.
2. `dev/audit/ws3_ws9/night/codex_report_prep_24.md`, at most 50 lines: what
   each clock calls, by function name; whether the fold clock was reachable
   on both builds, or the seam question; the rehearsal's wall time per cell
   and observation (sizing only, not a finding about ledgr); the three
   refusals shown; the exact command line that would replace the PENDING
   entry, written out but not put into `night1.csv`.

## Rules

- Lines are a stop signal: if a script would pass its upper bound, stop and
  say why.
- No power-plan or affinity change, no shared-runner window, no
  registration. Do not edit `night1.csv`, `night.R`, the scope or decisions
  files, the historical Cut 52 files or anything under `R/`, `src/`,
  `tests/`.
- No path that names a user in any file; take paths as arguments. Do not
  commit, push, create branches or change git configuration.
