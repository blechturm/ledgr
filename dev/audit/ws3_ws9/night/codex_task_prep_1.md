# Release campaign preparation, task 1 for Codex

Role: task handoff from the WS3/WS9 agent, who owns the campaign's technical
side and accepts or rejects what you return. Not a review brief. 2026-12-29.

You work in the checkout `<home>/ledgr-wt/ws3-ws9` (branch
`audit/ws3-ws9-v0.3.0`). Nothing in this task measures anything, and nothing
changes the machine's state.

## Read first

1. `AGENTS.md`.
2. `dev/audit/ws3_ws9/campaign_minimum.md`, whole: the decided campaign.
   Sections 4 (H), 9 (the two nights and the stop rules) and 11 matter most.
3. `inst/design/manual/benchmark_methodology.qmd`, the section on paired
   regression gates (search "shared harness"), and the harness itself:
   `dev/bench/timing/runner.R`, `check.R`, `protocol.R`, `host.R`,
   `host.ps1`.
4. `dev/bench/timing/protocols/cut57-snapshot/` (four files) and
   `dev/bench/cut57/check-pairs.R` and `dev/bench/cut57/README.md`.
5. `dev/audit/ws3_ws9/tools/guarded_run.R`: the guard pattern.
6. `dev/audit/ws3_ws9/protocol_draft/` : how a draft protocol is kept here
   until the maintainer accepts it.

## T1. The six-cell verified-opening protocol folder

Create `dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1/` with the
four files a protocol folder holds. It is a draft: it moves unchanged to
`dev/bench/timing/protocols/` when accepted. Nothing runs.

- `matrix.csv`: exactly these six rows of `cut57-snapshot/matrix.csv`, with
  their workload, clock, args and 12 pairs unchanged: `tiny_bars`,
  `tiny_facts`, `sharadar_default`, `sharadar_one`, `sharadar_four`,
  `large_facts`.
- `thresholds.csv`: the same six cells, bound 1000 (validity only, as in
  Cut 57).
- `workloads.R`: Cut 57's workloads for these cells, unchanged. State in
  `protocol.md` whether the file is byte-identical to
  `cut57-snapshot/workloads.R` and, if not, exactly what differs and why.
- `protocol.md`: what is measured; the arms (base `be7c1d87`, candidate the
  retained v0.3.0 commit, named when it exists); the two labels, in order:
  **calibration** (one build on both arms, as Cut 57 ran it; say which
  build Cut 57 used and keep that), then **comparison**; the rule that the
  comparison counts only after a valid calibration with both tiny noise
  values at most 5 ms; the gates, quoted from
  `cut57-snapshot/protocol.md` lines 65 to 71, each marked gate, referral
  or report-only; what was dropped against Cut 57 (the dense cold cell and
  the four warm cells) and where their clocks are taken instead (the Cut 43
  gate window); the maintainer's acceptance of the six-cell shape
  (2026-12-29, `maintainer_decisions_2026-12-29.md` on
  `plan/release-v0.3.0`); that the growth companion and its 1.10 limit are
  separate and unchanged; inputs through the same local registry
  (`CUT33_INPUTS`) as Cut 57.
- **The pair check.** Read `dev/bench/cut57/check-pairs.R`. If it works on
  a six-cell record as it is, say so with the lines that show it. If it
  assumes the eleven cells, do not edit it: write
  `dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R` as
  the smallest adapted copy and list every difference.
- Report anything in the workload that you expect not to run on a build
  after Cut 58 (removed or renamed functions). Read only; do not run it.

## T2. The night driver

Create `dev/audit/ws3_ws9/night/`:

- `night.R`, one driver for any night. Usage:
  `Rscript dev/audit/ws3_ws9/night/night.R --plan=<plan csv> --report=<dir> [--dry-run] [--simulate=<spec>] [--now=<ISO time>]`.
- `night1.csv` and `night2.csv`: the steps of the two nights from
  `campaign_minimum.md` section 9, in that order. One row per step:
  `step`, `campaign`, `command` (the full command line, with placeholders
  such as `<candidate>` and `<duckdb-2.0.0-lib>` that the driver fills from
  `--set name=value` arguments), `library` (`host` or `duckdb-2.0.0`),
  `estimate_min`, `limit_min`, `limit_gib`, `kind` (`harness` for a shared
  runner window followed by its checker, `script` for anything else),
  `gate` (`yes` when a miss is a recorded gate result and not a failure).
  Where the campaign's measurement script does not exist yet, write
  `PENDING: <what is missing>` as the command. Do not invent scripts. List
  every PENDING row in your report: that list is one of the things I need.
- `restore_plan.R`: sets the Balanced plan and nothing else, for a human to
  run if a night died.

What the driver does, in order:

1. **Pre-flight.** All must hold or it refuses before changing anything:
   the active power plan is Balanced
   (`381b4222-f694-41f0-9685-ff5bb260df2e`); no R process is running other
   than the driver and its own children (Rscript, Rterm, R, ark; match by
   process tree, not by name alone); free memory and free disk on the
   report's drive above stated floors; mains power; every commit and every
   protocol folder the plan names exists; the plan has no PENDING row
   (in a real run); the time is before the cutoff.
2. **Window.** Sets the High performance plan
   (`8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c`) and its own processor affinity
   to `0xFFFF`, so every child inherits it.
3. **Steps.** Before each: plan, affinity, no foreign R process, memory,
   disk, clock. Each step is a fresh child process under a time and memory
   guard (reuse the logic of `tools/guarded_run.R`). A `duckdb-2.0.0` step
   gets that library first on its library path through `R_LIBS` for that
   child only.
4. **Stop rules** (`campaign_minimum.md` section 9), exactly:
   - a failed host check stops the night;
   - an invalid harness attempt or a failed workload check stops the
     remaining steps of that campaign only; nothing is retried;
   - a gate miss on a `gate = yes` step is recorded and the night goes on;
   - a step stopped by its guard is recorded and the night goes on with the
     next campaign;
   - at 07:00 local time the driver finishes the step it is in and stops.
   The shared checker's exit status and output decide between "invalid" and
   "gate missed": read `check.R` and say in the report exactly how the
   driver tells them apart.
5. **Always, in a `finally` block:** restore the Balanced plan and write
   the morning report: one row per step with start, end, exit status, guard
   line, verdict, and the list of steps not reached with the reason.

**Dry run.** With `--dry-run` the driver changes nothing and runs nothing:
no `powercfg /setactive`, no affinity change, no step command. It performs
the read-only pre-flight checks, walks every step, and writes the report it
would write. `--simulate` injects outcomes so the stop rules can be tested
without running anything, for example
`--simulate=cut43_gate:gate_miss,verified_open_calibration:invalid,host_check@3:fail,b_compare:guard`,
and `--now=` sets the clock the driver believes, to test the 07:00 rule.

**Self-test.** `night_selftest.R` calls the driver in dry-run mode for each
stop rule and for a clean night, and checks the resulting report: which
steps ran, which were skipped and why, and that the restore step is
recorded as the last action in every case, including a simulated failure
inside the pre-flight. It prints one line per case and exits non-zero if
any case differs from what section 9 requires.

## Rules

- **Nothing real runs.** You may run the driver and the self-test **only
  with `--dry-run`**. Never call `powercfg /setactive`, never change
  processor affinity, never run a harness window, a measurement, the test
  suite or a package check. If you are unsure whether a command changes the
  machine, do not run it.
- **Commands.** R only as
  `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <script file> <literal arguments>`,
  one process at a time, nothing before or after it on the line. Scripts
  write only under `dev/audit/ws3_ws9/` and `E:/ledgr-tmp/night-prep`.
- **Git.** No commit, no push, no branch or worktree change. Do not edit
  anything outside `dev/audit/ws3_ws9/night/` and
  `dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1*`. The harness, the
  Cut 57 files and every existing record are read-only.
- **Text.** UTF-8 or ASCII. No machine user names or home paths in any file;
  library and store locations are arguments.

## Return

Write `dev/audit/ws3_ws9/night/codex_report_prep_1.md`: what you produced;
the self-test's output; how the driver tells an invalid attempt from a gate
miss, with the lines of `check.R` it relies on; the PENDING list; whether
the pair check works on six cells; anything in the Cut 57 workload that may
not run on the retained build; and every assumption you made where
`campaign_minimum.md` did not decide something.
