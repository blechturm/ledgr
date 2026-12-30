# Codex task, campaign preparation 21: the protocol review's corrections to `ws3-integrated-1`

Role: task brief for one Codex run in this checkout. Preparation only:
nothing here is a formal timing, a calibration record or a registration.
Not to be started while a timing window holds the machine.

## Why

The maintainer accepted the eight-cell version comparison
`ws3-integrated-1` and its three-cell A/A subset subject to the
corrections of an independent protocol review. Read the review first,
verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/protocol_review_ws3_integrated_1.md`.
Its section "7–8. Required before registration" is the work. Where this
brief and the review differ, the review wins. The draft is
`dev/audit/ws3_ws9/protocol_draft/` (`ws3-integrated-1/`, `README.md`,
`aa_run_sheet.md`).

His reuse-first instruction also binds: use the shared timing harness
(`dev/bench/timing/`), its protocol layout, runner, checker and existing
exercise driver as they are. No new framework and no copy of harness
code. If a correction seems to need a harness change, stop and report it
instead of making it.

## The corrections

1. **Work checks** (`ws3-integrated-1/workloads.R`).
   - Pin the simulator's random-number kind on both arms and compare one
     digest of the canonical generated bars and universe, outside the
     clocks. The digest joins the work string, so the checker compares it
     across arms and slots.
   - Require the complete expected equity axis (every expected pulse, in
     order) and a finite final equity. A shortened history with the same
     final value must fail.
   - Hash the projected fill values without lossy numeric formatting
     (not `as.character()` on doubles).
   - Sweep cells: a missing status fails; each separate call returns
     exactly one row; the batch returns exactly the submitted parameter
     rows; the trade count equals the reference book's.
   - The grid cell: either qualify, untimed, that 100 candidates were
     executed, or label the result as one batch of 100 economically
     identical submissions. Say which, with the evidence.
2. **Environment** (`workloads.R`, `aa_run_sheet.md`). Freeze and record
   per slot, in the sidecar: the effective DuckDB and TTR versions, the
   thread settings, and that ledgr's debug mode is off. State the manual
   idle check in the run sheet.
3. **Clock descriptions** (`ws3-integrated-1/protocol.md`). Say what each
   clock contains: the timed API adapters, the backtest close with any
   checkpoint, a possible lazy dependency load on first use, and where
   "cold" begins (snapshot creation in an already running R process).
   Correct "holdings" to aggregate position value. Fix the DuckDB
   procedure link the review's advisory names.
4. **The A/A command** (`aa_run_sheet.md`). Make the three-cell command
   executable: `--cells=run_10x7200,book_12x90_cold,sweeps_12x90_n100` on
   the A/A only. State 48 A/A slots and 128 comparison slots. Leave the
   noise margin as an open decision, clearly marked: naming it is the
   maintainer's and is not part of this task. Record that both arm
   spreads are to be shown beside each ratio.
5. **Two-arm work-label verification** (`aa_run_sheet.md`, and
   `night/night.R` only if it already lists prerequisites). The
   maintainer asked on 2026-12-30: "Please incorporate the two-arm
   workload and label verification into future campaign preparation."
   Add it as a prerequisite before any window: both arms' inputs are
   exercised untimed and every cell's work string is compared between
   the arms, and with the calibration record's where one exists; a window
   does not start on a difference. See
   `dev/audit/ws3_ws9/cut43_gate/label_defect.md` for the defect this
   prevents and `cut43_gate/label_check.R` for the existing comparison.

## Qualification, untimed

After the corrections, run the existing exercise driver on both retained
builds (the installed libraries the draft README names, with the pinned
DuckDB 2.0.0 library) and show:

- every cell succeeds on both arms and the work strings are equal across
  the arms, digest included;
- each new check can fail: for each one, one planted defect (a dropped
  equity row, one fill value changed in the last digit, a missing
  status, a call returning two rows, a wrong trade count, another RNG
  kind) is refused. Keep the planted-defect runs as records.

One R process at a time. These are exercise runs: their seconds are not
evidence and are not reported as results.

## What to produce

1. The corrected draft files in place.
2. `dev/audit/ws3_ws9/protocol_draft/corrections_answer.md`, at most 50
   lines: one row per correction of the review's section 7–8: done with
   the witness, or not done and why; the planted-defect table; anything
   that needed a harness change and was therefore not made.
3. Exercise records as CSVs beside the existing ones, named
   `exercise_r3_*`. Scratch under `E:/ledgr-tmp/ws3-integrated-prep21/`.

## Rules that stay

- No power-plan or affinity change, no shared-runner window, no A/A
  record, no registration of the protocol in `dev/bench/timing/`.
- Thresholds stay as they are. Do not propose or set a margin.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration. Do not touch
  `dev/audit/ws3_ws9/parity/`, `dev/audit/ws3_ws9/cut43_gate/` or product
  files (`R/`, `src/`, `tests/`).
