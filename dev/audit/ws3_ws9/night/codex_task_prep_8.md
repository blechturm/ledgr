# Codex task, campaign preparation 8: the three priority workloads on the pin

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparation 7
([task](codex_task_prep_7.md), [result](../parity/pin_capture.md)). Its
rules, paths and outputs apply unchanged except for the two points below.
Read it and its result first.

## Why

Preparation 7 did not capture the three priority workloads
(`fe_bar_native`, `fe_declared`, `s5_workers_sizing`: 1,227 unbounded sweep
rows) for two reasons that are not properties of the pin:

1. **The serial rule was read too strictly.** The recorded recipes of
   `s5_workers_sizing`, `s5_workers_missing` and `witness_sweep_workers` ask
   for two workers themselves. The rule is: one R session at a time started
   by you, and no worker beyond what a recorded recipe itself asks for. A
   recipe that launches two workers may launch its two workers. Other jobs
   share this machine, so run these three one after another, nothing else
   beside them.
2. **The feature recipes were looked for only in the pin's source tree.**
   Their recorded outcomes exist (`gate/fe_bar_native.rds`,
   `gate/fe_declared.rds`), so a runner recorded them against the pin
   library. The recipe (`loop_workloads_features.R` and what it sources,
   `dev/feature_parity/corpus.R` among them) is in **this repository's**
   history, added after the pin commit. Find the commit that recorded those
   outcomes: `git log` over `dev/lean_core/parity/` and
   `dev/feature_parity/`, and the provenance notes beside the recorded
   outcomes. Take the runner files from that commit into a scratch folder
   under `E:/ledgr-tmp/pin-port-all/` (with `git show <commit>:<path>`, never
   by checking the commit out here) and run their **pin arm** against the
   pin library.

## What to do

For each of the three priority workloads, then for `s5_workers_missing` and
`witness_sweep_workers`:

1. Feasibility, as in preparation 7, part 1: does the recorded runner start
   against the pin library; does the rerun reproduce every recorded outcome
   table by digest (list any that differ, and capture nothing from a rerun
   that differs); can the traces be taken without changing the pin's code.
   If the pin arm of the feature runner needs a helper that only the later
   commit has, say which, and whether it is a test helper, a fixture builder
   or product code. Product code from a later commit must not be loaded into
   the pin arm.
2. Where feasible, capture as in part 2 of preparation 7 and rerun the bound
   derivation for the workload's rows: every row gets a bound and a verdict
   by the same formulas and the same four-ULP allowance. Compare the
   discrete outcomes row by row.
3. For the identity fields preparation 7 left as "missing input" because the
   feature recipes were absent, try again with the recipes found.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_capture_priority.md`, at most 100 lines:
   feasibility per workload first; then the counts (rows bounded, inside,
   outside, still without a bound and why; discrete rows compared,
   differences); then the identity fields that changed status; then the
   three counts for the 50 kinds with every kind that changed class named.
2. `dev/audit/ws3_ws9/parity/pin_capture_priority_rows.csv`: every row
   outside its bound and every discrete difference (it may be empty).
3. The scripts, each with a usage line. R where practical.
4. Earlier result files are not edited.

## Rules that stay

- The pin library, the pin source tree and the recorded outcomes are
  read-only. Nothing is checked out or changed in this checkout except the
  files named above.
- The pin and the current build run in separate R sessions.
- Nothing is called equal that was not compared. Small magnitude settles
  nothing. Do not judge acceptability and do not write PASS.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
