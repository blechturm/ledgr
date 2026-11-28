# LDG-3292: O6, O7, O8 and item 5 on cut28-lib-final (aeeb87d7)

Candidate `C:/Users/maxth/ledgr-wt/cut28-lib-final` (read only). Records
`pin-outcomes-7f65733f` (read only). Every fault is applied in the run's own
processes (parent and sweep workers) by binding a mutated copy of the
installed function, checked first to be the installed binding's source at
aeeb87d7 (`o6_mutate.R`); nothing installed is edited.

## O6: the registered faults (`o6/`)

`o6/faults.csv` (`o6_summary.R`): one row per registered fault of
`ldg3285/examined.csv` (139) with its disposition, route and verdict:
106 CAUGHT, 12 RETIRED (harness-only), 12 item 6 (CW-3/4/5), 3 negative
controls behaving as required, 6 open (below).

- Gate faults (loop_parity.R): `o6_translate.R` sites every mutation in R/
  with the scripted move's renames; `o6_reanchor.R` gives the hand
  re-anchors and their reasons (`reanchor.csv`); `sites.csv` is the result.
  `o6_driver.R` runs each (mutation, debug, bound) group of the variant
  manifest and judges each workload by `oracle_check.R` on the subset under
  the frozen acceptances (`o1/accepted.csv`), the fault's own reach marker
  (parent or worker) and its own signal (new condition messages, failing
  tables). Unmutated controls at every debug setting and bound pass
  (`o6_gate_controls.csv`, `_extra`). Main run (`o6_gate_results.csv`,
  `o6_gate_mutations.csv`, from a snapshot of 71e818d1): 68 of 74 caught.
  Rows beyond the manifest: `o6_gate_results_extra.csv`.
- cut18 faults (21): `o6_cut18_sites.R`, `o6_cut18_driver.R` (cut18_witness.R
  `--pre`, o34_cut18_check.R with the frozen call-field acceptances): all
  caught in both modes; control passes (`o6_cut18_results.csv`).
- FIFO faults (8 and a control): O3's (`o3/fifo_mutations_debug<d>.csv`),
  reused, not redone.
- Planner faults (3, retargeted): fill_price_ulp, hold_target_changed
  (hold_position, implicit_row_old_rule) and reason_levels_swapped (CW-12:
  the package's reason levels swapped; tight_cash's run_diagnostics fail in
  both modes): caught.
- CW-3/CW-4/CW-5 (12: store, sink, hold, bound, rollback): item 6
  (`i6/`, i6_bound_controls.R), not duplicated.
- CW-6 worker faults (6): item 5's worker controls, caught in both modes.
- Negative controls: control_unrelated (an unrelated error) is WRONG_SIGNAL
  and control_unreached (CW-11, re-sited in a debug-only property check) is
  UNREACHED with debug off; neither counts.

Open, needing a decision:
- captured_row_duplicated, corporate_rows_after_fills,
  capture_validation_deferred: caught only with debug on. Their registered
  rows are debug off, where the generic accounting validator no longer runs
  (LR-15, amendment_ws48 (7)): corporate_rows_after_fills then changes no
  output, captured_row_duplicated fails the run with a DuckDB
  "transaction is aborted" message (the first failure is masked), and
  capture_validation_deferred is unreached.
- state_view_fast (retarget to CW-10): reached, no output changes.
- room_without_entry: caught on the plan workloads; on the two capacity
  workloads the point (a) probe and the fault edit the same statement.
- nonfill_commit_late: its site, the in-envelope committed-prefix reader, is
  now parity tooling (oracle_points.R).

## Item 5: the positive runner (`i5/`)

`oracle_block_driver.R` ran `oracle_o1_driver.R` in both modes: O1 PASS
(3,064 identical, 489 accepted), points 38/38, acceptance controls 11/11.
Every worker task reports its ledgr origin, debug mode, fold entries and
its DuckDB bridge and package-writer calls (none in 18 worker workloads).
`i5_fold_entry_check.R` (fail closed): 230 workloads entered the fold (220
in the parent, the worker ones in workers), the 3 refused at entry did not;
its two controls fail (`fold_entries_controls.csv`). Worker controls 9/9
per mode (`worker_controls_d<d>.csv`): tampered origin and debug, a worker
on another installed build, dropped, duplicated and unobserved records, a
worker store write (worker_terminal_write) and a debug-only assertion
(cost resolver shape) firing in a worker with debug on, not with debug off.

## O7 (`o7/`)

`o7_invariants.R`: cash, lots and fees over 226 runs and retained sweep
candidates of the positive run, both modes: all OK; three corruption
controls fail as required. `o7_lookahead.R`: later bars perturbed; run,
two-worker sweep and walk-forward unchanged at and before T in both modes;
two peeking controls detected. `block_summary.csv` (the O7-only rerun after
a control fix; positive = 0 there means skipped, see `i5/`).

## O8 (`o8/`)

`o8_rows.csv`. Real interrupts: six named suite tests pass in both modes
(`interrupts_d<d>.csv`, `o8_witness.R`) for interrupt conditions;
asynchronous OS interrupts, INCOMPLETE with a zero-valued equity row,
immutable captures and pre-commit leg visibility, and leg-level handler
exceptions need a disposition.
