# Codex task, campaign preparation 13: answer the independent check of the parity table

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 5 to 8 and 11; their
rules, paths, libraries and the digest condition apply unchanged.

## Why

The independent check of
[../parity/maintainer_table.md](../parity/maintainer_table.md) reads "does
not stand". Its counts and the pin reruns reproduce. The bounds are the
problem: in the workloads with risk and holding feedback the derived bound
grows until it tests nothing (K17 in `s2_sizing_combo` reaches 1,319.95 on
an equity; a one-dollar error in final equity passes). The maintainer:
"No relaxation of parity requirements."

## Read first

1. The check, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`.
   It is the list of findings; the summary below is a guide. Where they
   differ, the check wins. Open every file and row it cites.
2. `../parity/maintainer_table.md`, `pin_port_reconciliation.md`,
   `pin_port_attention.md`, `pin_capture_priority.md`,
   `pin_identity_replay.md` and the scripts they name
   (`pin_port_bounds.py` first).

## What to do

### 1. Replace bounds that admit real defects by exact replay

For every kind now classed "attributed by bound" (36), and row by row:

- Replay the owned rule to the recorded value, as the sizing chain already
  does for its 324 values: apply Cut 44's rule (the pin booked and marked
  at prices rounded to eight decimals) through the same arithmetic on the
  **current build's own** quantities and inputs, and compare with the
  pin's recorded cash, positions value, equity, realized and unrealized
  P&L and metrics by literal equality. No input of the replay may be taken
  from the pin output under test, other than the value being compared.
- Where literal equality is not reached, a bound is admissible only if it
  is fault-sensitive. State for it the smallest defect it rejects, and
  show by execution on that workload's rows that each of these is
  rejected: a one-unit quantity error, a next-bar mark or price, a
  one-dollar error in final equity, a swap of two FIFO lots.
- Check equity against reconstructed cash plus positions value on both
  sides, which the bound script never does.
- Give each kind one standing: **exact** (every row reproduced by literal
  equality), **fault-sensitive bound** (with the smallest defect
  rejected), or **not established**. Report kinds and row counts that
  move, per workload.

### 2. The two restart recipes

Preparation 11 declined the caller-scoped fault injection as "a different
injection". The release lead's direction: use it. Port
`s5_restart_opening` and `s5_restart_plain` with the fault injection in
`tests/testthat/helper-workloads.R` (lines 327 to 353 at this checkout;
read it): same strategy, parameters, run ID and seed across attempts;
first attempt FAILED, second DONE. Replace the parameter repair with that
port and bring both attempts into the comparison, including the fills,
trades and metrics of K59 to K61. State in the result that the injection
mechanism differs from the recorded option switch and why the option
switch cannot be admitted.

### 3. The kinds attributed "by reading only"

K78 and K116 are reconciled: relabel them. Still owed, by execution:
K54 (every old and new fact ID regenerated and joined to its economic
fact), K77 (both seed formulas on every effective candidate record), K85
(the six repaired `params` against the original closure captures), K93
(the two pin-side fingerprint lists).

### 4. Values the pin recorded and the port does not read

Twenty-one of the 26 projection kinds omit values the pin recorded (K1,
K2, K13 to K15, K59 to K61, K96 to K108). For each: compare the omitted
values by another public route, or state plainly "recorded by the pin, not
compared", with the count. The failed strategy row under `failures/run`
too. Say in one line what classes the 1,239 entries of the not-compared
file are.

### 5. Identity

Preparation 11 replayed 600 of 650 occurrences. The 50 withheld ones (the
five overflow recipes) fail the digest condition only on two locator
fields of `runs.config_json`. Do not credit them. State exactly which
fields differ, that every other table and field is equal, and what would
have to be recreated for a literal match; whether a canonical comparison
without the two locators is acceptable is the maintainer's question, not
decided here.

### 6. Scope statements to correct or close

- The five crossover equalities were made on `4bbd890d`, on shared
  columns, with ten raw tables omitted. Rerun them on the compared build
  (`lib-40343f75`) and report what is compared and what is not.
- "Without any change to the pin" means the on-disk library; the recipes
  rebind snapshot construction and worker dispatch in memory. State what
  is rebound.
- The priority analysis compares current serial runs and committed
  witnesses; it does not compare full current two-worker traces. Compare
  them, or say so.

### 7. The 63 engine-internal workloads

For all 63: the public behaviour the workload asserts, the ported workload
that covers it (by name), and what stays uncovered. The check's sample
found two public paths with no ported cover: recovery after a failure
following durable completion, and two-fold walk-forward selection. Port
those two through exported functions and compare them.

## What to produce

1. `dev/audit/ws3_ws9/parity/maintainer_table.md`, revised in the same
   shape: every class with its standing stated as found; a row is "equal"
   only where it was compared and equal. Last section: the questions that
   are the maintainer's (which uncovered internal assertions remain
   release obligations; how omitted stored values are to be verified; the
   locator question of point 5), each with the options and no
   recommendation that the evidence does not support.
2. `dev/audit/ws3_ws9/parity/parity_check_answer.md`, at most 120 lines:
   one row per finding of the check: done (with the result), not done (why),
   or disputed (with the row file and key).
3. `dev/audit/ws3_ws9/parity/pin_exact_replay.csv`: per kind and workload:
   rows, exact, inside a fault-sensitive bound, not established, and the
   smallest defect rejected.
4. The scripts, each with a usage line. R where practical; reuse the
   existing scripts instead of copying them.
5. Earlier result files other than the table are not edited.

## Rules that stay

- One R parent session at a time; a recorded recipe may launch the workers
  it itself asks for. Outputs under `E:/ledgr-tmp/pin-port-all/`.
- The pin library, the pin source tree and the recorded outcomes are
  read-only. The pin and the current build run in separate sessions.
- Nothing is called equal that was not compared. Small size settles
  nothing. Do not judge acceptability and do not write PASS.
- If this is more than one run can finish, do points 1 and 2 first and
  say exactly what remains.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
