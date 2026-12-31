# Codex task, preparation 40: wire the three private rows to the private driver set

Role: task brief for one session in the checkout `ws3-ws9-campaign`
(`24d30044e`). Do not commit.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands and must not be built into any tool. Scratch:
`E:/ledgr-tmp/night-prep/40`. Synthetic stand-ins only.

**Host rule:** shared machine; serial; smallest shapes; no power-plan or
affinity change; all runs together under 15 minutes; finish before 20:30.

**Frozen:** nothing under `dev/bench/timing/`, `night/measure/` or
`night/measure_private/` (the private set is confirmed exactly as it is at
`2ff9c5a20`; any change to it needs the maintainer). If a row cannot be
wired without changing a driver, leave it PENDING and report why.

## Task

In `night/night2.csv`, replace the `PENDING:` commands of `sharadar_grids`,
`reads_private` and `walk_forward_private` by command chains that call the
drivers under `night/measure_private/`, the way `night.R` runs a row
(` && ` between R invocations, the fixed Rscript path, placeholders in
angle brackets resolved by `--set`).

Scope of each row, from `dev/audit/ws3_ws9/campaign_minimum.md` section 4
and `night/scope_table.md`; wire exactly this, nothing more:

- `sharadar_grids` (E): 10 candidates on 1, 2 and 4 workers, five times
  each; the same 10-candidate cell on the five-year window at four workers,
  five times; 100 candidates on 1, 2 and 4 workers, once each; 1,000
  candidates on the five-year window at four workers, once; the checks
  the driver provides (worker parity, evidence). Large slots as the
  private driver's own guard requires.
- `reads_private` (G): the clocks on real data (cold preparation, feature
  preparation, the durable run through its results, reopening), five
  times; the R1 reads on the operator-held largest run if section 4 gives
  them to this row (say which line).
- `walk_forward_private` (F): the operator-held 26-fold study, twice.

Every operator-held input enters through one descriptor per row or per
window, named by a placeholder (for example `<grid-descriptor>`,
`<grid-descriptor-5y>`, `<reads-descriptor>`, `<walk-descriptor>`), plus
the library placeholders the public rows already use. No path, identifier
or value of an input is written into the sheet.

Keep the estimates and limits as they are. Put each row's inventory or
check where the private driver expects it; keep the manifest-before-
inventory-before-consumer order of the public reads row where the private
drivers have the same structure. State in the row comment that the result
tree of these rows is private and that only the aggregate file and the
fixed console labels are read.

Then show it on synthetic stand-ins: prepare stand-in descriptors with
`night/prepare_private.R` (and what else the private set documents), and
run each of the three rows once, whole, with `night/night_row_trial.R`,
at the smallest shape the row's own commands allow. If the row's frozen
shape is too large for a stand-in run inside the host rule (for example
1,000 candidates), run the row with that one command left out and say so.
`night_selftest.R --dry-run` and a dry-run of `night2.csv` must pass.

## Report

Update `night/wiring_report.md`: a short section "Private rows" with, per
row, the command count by driver and mode, the placeholders and what each
must name, what ran on stand-ins with exit codes and wall time, and what
did not run; and update the three lines in `night/scope_table.md`. Plain
ASCII, no home path (write `<home>/`). If something in this brief cannot
be done as written, stop and say so instead of working around it.
