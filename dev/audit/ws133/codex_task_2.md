# Cut 70 (WS133): second execution task for Codex

Role: task handoff from the WS3/WS9 agent, who owns Cut 70 and accepts or
rejects what you return. Not a review brief. 2026-12-29.

You work in the checkout `<home>/ledgr-wt/ws133-shared-settings` (branch
`fix/ws133-shared-settings`). Read `dev/audit/ws133/handoff.md` (both
parts), `dev/audit/ws133/codex_task.md` (its Rules section applies here
unchanged) and your own earlier report `dev/audit/ws133/codex_report.md`.

## What changed since your report

- The owner merged WS123 (`origin/fix/m1-ws123`) into this branch and added
  the check before the recovery commit: `ledgr_recover_run()` in
  `R/derived-state.R` now calls `ledgr_store_settings_check(con)` after
  `ledgr_rebuild_derived_state()` and before the transaction commits.
- The pin sends its three statements in one driver call.
- The scripts under `dev/audit/ws133/` take the DuckDB 2.0.0 library as
  `--duckdb-lib=<library>` (the library is
  `<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0`; pass it on the command
  line, never write the path into a file) and set the working directory to
  the checkout root themselves.
- A standing test for the recovery check exists in
  `tests/testthat/test-persistence-connections.R` ("a setting left changed
  inside recovery is refused before the commit and the recovery rolls
  back"). It changes the setting through a mock of
  `ledgr_publish_status()`, an existing internal boundary, because
  `ledgr_state_reconstruct()` has no lazy argument after its gate.

## Tasks

### T6. Close the two unreachable control arms

In `dev/audit/ws133/controls.R`, the arms `f_lazy_check_present` and
`f_lazy_check_removed` of the controls "case-distinct identity" and
"cross-snapshot marks" are recorded `UNREACHABLE_ARM`. Make them real:

- The setting must change **after** recovery's gates and **inside** its
  transaction. Use a replacement of an existing internal function at the
  point that makes the control's defect possible, as the standing test does:
  for identity, the collation changes before the publication writes
  (`ledgr_publish_status()`), so the status update and the telemetry upsert
  would reach the other book; for marks, the collation changes after the
  source is proved and before the marks are read, so the sibling snapshot's
  marks would be read. Call the public `ledgr_state_reconstruct()` on a
  supplied connection.
- Arm "check present": record the refusal class and that nothing was
  published (run status, equity rows, telemetry and the other books' rows
  as before the call).
- Arm "check removed": remove only the recovery check
  (`without_call("ledgr_recover_run", "ledgr_store_settings_check", 1L)`)
  and record what the public call then returns and commits. If another
  refusal stops it before any wrong value is committed, record that refusal
  honestly and say which statement raised it; do not force a defect.
- Keep the arm names. Regenerate `controls_2.0.1.csv` and
  `controls_2.0.0.csv`.

### T7. Inventory

In `dev/audit/ws133/inventory.md`, give the four OPEN rows their
disposition now that the check before the recovery commit exists, with the
code reason and the current line of the check. Re-verify the line numbers
of every row that names `R/derived-state.R`, `R/run-store.R`,
`R/snapshot-source.R`, `R/public-api.R` or `R/promotion-context.R`: the
WS123 merge moved code in those files. Do not change a disposition without
a code reason; mark a row OPEN again if the merge invalidated its reason.

### T8. Insertion-order witness with a worker process

`dev/audit/ws133/insertion_order.R` ran the staged-worker consumers inside
one process. Add one run that starts a real worker process: a two-worker
`ledgr_sweep()` (or the smallest public call that stages work to worker
processes) on the same store, with the peer's
`preserve_insertion_order = false` and `threads = 2` in force, compared with
the same call under the default setting: candidate results equal. Keep the
sensitivity control. This starts two worker processes once; keep the run
under 3 minutes and 4 GB, and say in the record that it was a single
two-worker run. If no public call reads the store from a worker process,
do not build one: state that with the code path that shows it.

## Return

Append a section "Second task" to `dev/audit/ws133/codex_report.md`: what
you produced, the exact commands with results, every row that changed in
the inventory, any arm where another refusal fires first, and any product
finding with its reproducer. No production change: if a control exposes a
defect, stop that task and report it.
