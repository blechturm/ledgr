# LDG-3292 part 1: O1, public parity on the recorded oracle

Brief: `cut28-scratch/ldg3292_o1_brief.md`. Authority: LDG-3292 acceptance
items 1 (O1) and 2 (scoped acceptances); Cut 28 decision 11; seam seed v3
Sections 4.3 and 4.4.

Candidate: `C:/Users/maxth/ledgr-wt/cut28-lib-o1`, installed from the
worktree at 6ea0f21c (R/ as of 89900748; no R/ change through dd277892).
Records: `pin-outcomes-7f65733f` (read only), manifest `ldg3282`,
dispositions `ldg3285/dispositions.csv`.

## Scripts (`dev/lean_core/parity/`)

- `oracle_candidate.R`: the runner; sources `oracle_points.R`; skips the
  workloads `--dispositions` retargets or retires (the two checkpoint
  workloads); writes `points_debug<d>.csv`.
- `oracle_points.R`: seed 4.4 points (a) and (b), test-side on the installed
  package through `tests/testthat/helper-fold-probe.R` (sourced): (a) the
  envelope replacement of `capacity <- as.integer(max_events)` and the
  `ledgr_facts_run_state` replacement of `hmax`, both to the workload's
  declared k, with marks recording the effective values; (b) marks after
  `pulse_notes$sizing_skipped <- character()` (p2_decide) and after the
  complete `recon <- c(...)` (p5_commit), whose callback is the deleted
  in-envelope reader (count and scratch-memory materialization rules). 38
  workloads: 29 prefix-reading, 19 capacity (10 both).
- `oracle_points_controls.R`: k mismatch, points (a) absent, reader count off,
  refusal between commitment and reconciliation (no reconciliation read).
- `oracle_check.R`: scoped acceptances (`rules` column; header documents
  the ops and the authority registry) and `--gate-only=1` (cut18 is O4's).
- `oracle_accept_build.R`: builds `o1/accepted.csv` from a fixed catalog of
  field transformations; the run only decides where an entry applies.
- `oracle_accept_controls.R`: unrelated cell (table and key/value), unknown
  authority, authority mismatch, wrong digest, unused acceptance, unused
  item, unscoped row, inconsistent identity, wrong transformation.
- `oracle_o1_driver.R`: the frozen final run, both modes, all checks.

## The acceptances (`o1/accepted.csv`, frozen at b46735db before the final run)

489 rows over 232 workloads, all gate tables: runs 175, run_telemetry 174,
sweep_attrs 94, and 46 walk-forward tables (4 workloads). Items by
authority:
- IDENTITY_RULE_6: config_json drops `checkpoint_every` and `execution_mode`
  and maps `identity_rule_version` 5 to 6; config_hash, session_id and
  summary_hash as injective per-workload mappings; walk-forward run ids,
  event ids, candidate labels, test run ids and the run id inside a config
  carry the session id's first 12 characters (checked against the session
  mapping); sweep attribute identity_rule_version 5 to 6.
- STORE_SCHEMA_126: runs schema_version 125 to 126.
- EXECUTION_MODE_REMOVED: the runs and run_telemetry column; the sweep's
  execution assumptions lose their execution_mode element.
- FEATURE_ENGINE_VERSION: the sweep attribute, pin 100eff97... to
  09e7379d..., both computed with ledgr_feature_engine_version() on the
  installed pin and candidate builds.
- ENV_DB_PATH: db_path and data.snapshot_db_path (session temp directory and
  runner directory name). ENV_WALL_CLOCK: wf_folds selected_at_utc.
FEE_SPLIT and Q3 are registered but no gate table differs under them.

## Results

`o1/`: `check_d<0|1>.csv`, `points_debug<d>.csv`, `point_controls_d<d>.csv`,
`accept_controls.csv`, `driver_summary.csv`, candidate and check logs.

Final run (`oracle_o1_driver.R`, candidate outputs in
`cut28-scratch/o1_final`), 233 surviving workloads per mode, cut18 left to
O4 (`--gate-only=1`; O4's own check is `o4/oracle_check_cut18.csv`):
- debug off (observed FALSE): 3,062 identical, 488 accepted, 2 retired,
  3 FAIL, all s4_cash_overflow (below). Points 38 of 38 OK.
- debug on (observed TRUE): 3,064 identical, 489 accepted, 2 retired,
  ORACLE CHECK PASS (gate only). Points 38 of 38 OK.
- Point controls: 5 of 5 in each mode.
- Acceptance controls: run on the debug-on outputs (`accept_controls.csv`).
  The driver's first pass ran them on the debug-off outputs, where the
  positive scenario fails on s4_cash_overflow and confounds the others
  (`accept_controls_on_d0.csv`, `driver_summary_first.csv`); the driver now
  uses the debug-on outputs.
Every accepted table reproduced its frozen digest in a new R session in
both modes.

Not done: seed 4.4 points (c) (batch bound) and (d) (pulse window); they
serve the batch-one/normal-bound and "while pulses run" proofs, not the
O1 tables.

### Unattributed: s4_cash_overflow with debug off

A finite gross dividend whose cash delta overflows. The pin and the
candidate with debug on refuse it in P1 (`ledgr_invalid_accounting_event`,
stage valuation, "Accounting event metadata must provide finite cash_delta
and position_delta values."). With debug off the P1 accounting validator
does not run (R/fold-facts.R ledgr_facts_accept, amendment_ws48 (7)) and the
infinite cash reaches P5, where ledgr_fold_reconciliation_check refuses it
(`ledgr_config_non_finite`, stage accounting, "canonical_json() does not
allow non-finite numeric values in config (Inf/-Inf/NaN)."). Tables:
runs error_msg, run_conditions class and message, run_diagnostics stage and
detail_json. amendment_ws48 (7) foresees the P5 stop but is not among the
brief's authorities and the difference is debug-mode dependent, so no
acceptance was added; it needs a maintainer disposition. (The acceptance
rows for this workload's runs and run_telemetry were built from its
debug-on run.)

## Rerun after amendment_ws49b (`o1_final/`, `o4_final/`)

Candidate `C:/Users/maxth/ledgr-wt/cut28-lib-final` (installed from aeeb87d7;
read only). One driver, `oracle_rerun_driver.R`; outputs in
`cut28-scratch/rerun_final`; `rerun_summary.csv` all 0.

- O1, same frozen `accepted.csv` (489 rows; copied to `o1_final/`):
  debug off and debug on each 3,064 identical, 489 accepted, 2 retired,
  ORACLE CHECK PASS (gate only). s4_cash_overflow is now identical to the
  pin in debug off (amendment_ws49b (1), 7b0fe10a). Points 38 of 38 OK,
  point controls 5 of 5, acceptance controls 11 of 11, per mode.
- Worker origin (new, `oracle_workers.R`; interface 19.14 switch obligation
  1): 18 workloads ran sweep workers in each mode; every evaluated candidate
  reported its worker's ledgr origin (cut28-lib-final) and debug mode, all
  equal to the parent's (`workers_debug<d>.csv`). Worker controls 4 of 4 per
  mode (`worker_controls_d<d>.csv`): tampered origin, tampered debug mode
  and workers started on another installed ledgr (cut28-lib-o1) are caught.
- O4: cut18_witness.R in each mode (136 cases; the nine retired or
  retargeted cases, now including R1|steps_unsupported_type, not produced),
  o34_cut18_check.R with `o4_final/accepted_cut18.csv` (8 rows: the call
  field of the four R1 risk refusals per mode, RISK_MERGE_CALL):
  264 identical, 8 accepted, 18 retired, ORACLE CHECK PASS. Controls 6 of 6
  (`accept_controls_cut18.csv`): an extra changed field, a wrong call, an
  unaccepted case, an unknown authority and an unused acceptance fail.

## Final build rerun (`o1_final2/`, `o4_final2/`, `switch_check_final2/`, `probes_final2/`)

Candidate `C:/Users/maxth/ledgr-wt/cut28-lib-final2`, installed from
bc3791bd. That build includes the close review's C1 fix (b2949cae, the
ctx$hold() fast path in ledgr_pulse_context_current_targets()). Read only.
Every R process ran from the neutral directory `cut28-scratch/final2_wd`,
never from a source tree.

- O1 and O4: `oracle_rerun_driver.R --suffix=final2 --wd=...`. The driver
  now takes a suffix and a working directory; the default is unchanged. It
  used the frozen acceptances of `o1_final/` (489) and `o4_final/` (8).
  Outputs are in `cut28-scratch/rerun_final2`, and
  `rerun_summary_final2.csv` is all 0.
  - O1, per mode: 3,064 identical, 489 accepted, 2 retired, ORACLE CHECK
    PASS (gate only). Every check row equals `o1_final/` in both modes.
    Points 38 of 38, point controls 5 of 5, workers 18 of 18 with origin
    cut28-lib-final2, worker controls 7 of 7. Acceptance controls 11 of 11.
  - O4: cut18_witness.R in each mode (136 cases). o34_cut18_check.R gives
    264 identical, 8 accepted, 18 retired, ORACLE CHECK PASS. Controls 6 of 6.
- switch_check.R (pin 7f65733f, candidate cut28-lib-final2, tree at
  bc3791bd, run as in `ldg3287/switch_check_final/README.md`): 33 problems.
  They are exactly the 33 rows of `ldg3287/switch_check_final/explained_differences.csv`,
  with none new and none missing (`switch_check_final2/comparison.csv`).
- Probes (`probes_final2/probes_final2.R`, `probes_d<d>.csv`): 113 rows per
  mode, all OK, with no fold entry in any refused case.
  - Retired controls: each of the five keys, with a value and with NULL, is
    refused with ledgr_retired_control (and ledgr_invalid_args, the key
    named) in four places: ledgr_experiment(...), ledgr_config(...),
    ledgr_config(control =), and the experiment control of ledgr_run() and
    ledgr_sweep(). That is 50 rows. ledgr_run() and ledgr_sweep() take no
    `...`, so a key passed to them as an argument gets R's unused-argument
    error before any work (10 INFO rows).
  - Stored configs: identity rule 5, engine.execution_mode or
    engine.checkpoint_every refuse at ledgr_run_open() with
    ledgr_invalid_run, whose parent is ledgr_invalid_config with the field's
    message. validate_ledgr_config() on the stored config refuses with
    ledgr_invalid_config. The unedited config passes both (control).
  - Store markers: schema 125 (older), 127 (newer), a missing or malformed
    version marker, and a missing or mismatched (identity rule 5)
    fingerprint. Each refuses at ledgr_snapshot_open(), ledgr_db_init(),
    ledgr_run() (new run and rerun), ledgr_sweep(), ledgr_run_info() and
    ledgr_run_open(), with ledgr_store_rebuild_required and
    ledgr_invalid_store and the matching cause. The store file is unchanged
    in both bytes and table contents, and the content digest is checked to
    see the tamper itself.
  - Controls: an unmodified copy opens and reads, and the fold counter sees
    a clean run and a clean sweep.
