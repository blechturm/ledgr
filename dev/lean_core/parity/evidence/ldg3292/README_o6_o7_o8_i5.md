# LDG-3292: O6, O7, O8 and item 5 on cut28-lib-final (aeeb87d7)

Candidate `C:/Users/maxth/ledgr-wt/cut28-lib-final` (read only). Records
`pin-outcomes-7f65733f` (read only). Every fault is applied in the run's own
processes (parent and sweep workers) by binding a mutated copy of the
installed function, checked first to be the installed binding's source at
aeeb87d7 (`o6_mutate.R`); nothing installed is edited.

## O6: the registered faults (`o6/`)

`o6/faults.csv` (`o6_summary.R`): one row per registered fault of
`ldg3285/examined.csv` (139) with its disposition, route and verdict:
111 CAUGHT, 13 RETIRED (harness-only), 12 item 6 (CW-3/4/5), 3 negative
controls behaving as required, none open: the six left open were settled
by the maintainer's amendment_ws49d (1)-(4) (below).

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

Settled by amendment_ws49d (1)-(4) (`o6/ws49d_decisions.csv`, applied
last by `o6_summary.R`):
- (1) captured_row_duplicated, corporate_rows_after_fills,
  capture_validation_deferred: caught only with debug on (with debug off the
  generic accounting validator does not run, LR-15, amendment_ws48 (7)), so
  each is registered as a debug-on case. `o8_proofs_driver.R` reran them
  through `o6_driver.R --extra` at LEDGR_INTERNAL_DEBUG=1
  (`o6/o6_debug_on_registered.csv`): all three CAUGHT and reached. The first
  two are caught by the debug accounting validator ("event_seq values must be
  integral and strictly increasing across blocks"). capture_validation_deferred
  removes the debug-only acceptance check itself (ledgr_validate_accounting_append
  in ledgr_facts_accept), whose refusal the pin records; with it gone the run
  fails later in canonical_json, and the oracle comparison catches the changed
  refusal (run_conditions).
- (2) state_view_fast: the suite test [R230] (test-strategy-state-ws17.R)
  catches it: it passes on the clean candidate and fails with the fault (5 of
  6 expectations), reached, in both modes (`o8/red_green_tests.csv`).
- (3) room_without_entry: CAUGHT on the plan workloads in both modes; its
  capacity rows (s4_life_capacity_p1_ok, _p5_ok) do not apply, because the
  point (a) probe replaces the statement the fault edits.
- (4) nonfill_commit_late: retired harness-only. Its site, the in-envelope
  committed-prefix reader, is now parity tooling (oracle_points.R).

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

`o8_rows.csv`: each D3 row with the amendment_ws49d (5)-(8) decision that
settles it. Red/green proofs: `o8_proofs_driver.R`, in both debug modes on
cut28-lib-final. `suite_fault_run.R` runs a suite test file against the
installed candidate, optionally with one fault bound first; the faults are in
`o8/sites_o8.csv` (`o8_sites.R`). Each proof passes on the clean build and
fails with its fault reached (`o8/red_green_tests.csv`,
`o8/red_green_leg_visibility.csv`):
- (5) [LTB-0568] `tests/testthat/test-incomplete-zero-valued-prefix.R`
  (LCL-0550): an INCOMPLETE run with no fully valued pulse, so the valued
  prefix is empty. Red with zv_valued_prefix_reported (the product's
  terminal-evidence check refuses it first) and zv_metrics_not_withheld (the
  test's withheld assertion). This reads "zero-valued equity row" as the D3
  synthesis words it. An equity row valued at exactly zero cannot be built.
- (6) The recorder half is retired. The pre-commit leg-visibility witness is in
  point (b) (`oracle_points.R`, mark b_handler). With debug on and off, all 29
  prefix workloads are OK with 0 handler rows or leg calls before the
  terminal transfer. witness_prefix_reads fails under write_in_loop (1 leg
  visible).
- (7) [LTB-0569] `tests/testthat/test-handler-leg-failure.R` (LCL-0551): a
  raising durable write_fill_events (after a flush inside the transaction)
  and a raising memory record_accounting_fact. The original condition reaches
  the caller, and nothing of the run is kept. Red with leg_error_replaced and
  leg_rollback_skipped.
- (8) Real interrupts: six named suite tests pass in both modes
  (`interrupts_d<d>.csv`, `o8_witness.R`). An asynchronous OS interrupt
  (Ctrl+C) at an arbitrary point is an untestable residual covered by those
  six tests.
