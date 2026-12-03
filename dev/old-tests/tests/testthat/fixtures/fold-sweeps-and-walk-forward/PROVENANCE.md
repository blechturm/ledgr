# Fold sweep and walk-forward reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-sweeps-and-walk-forward.R`. They are never regenerated from the
code under test. To regenerate them, run the extraction command against the
pin's frozen records:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=fold-sweeps-and-walk-forward
```

The extractor (this topic's selection is
`tools/pin-reference/fold-sweeps-and-walk-forward.R`) loads no ledgr. Before
writing anything it checks every source file and every selected record
against its committed digest in
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` (files) and
`oracle_tables.csv` (records).

Canonical form: as `fixtures/fold-accounting/PROVENANCE.md`. Every cell is
text, doubles `%.17g`, times ISO 8601 UTC, missing values an unquoted `NA`;
the gate tables are copied exactly as the pin's A0 record holds them
(`dev/bench/v0_2_3_output_freeze/lib.R`: `a0_sweep_tables()` for sweeps,
`a0_memory_tables()` for the memory sink). Each test compares cell for
cell; there is no tolerance.

| File | Source record | Selection and projection |
| --- | --- | --- |
| `surface-sweep-candidates.csv`, `-returns.csv`, `-trades.csv` | `gate/witness_sweep.rds`, path `sweep`, tables `sweep`, `sweep_returns`, `sweep_trades` | Workload `witness_sweep` (`dev/lean_core/parity/loop_workloads.R`): the surface witness over `k = 1` and `k = 2`, master seed 17, completed returns and closed trades retained, after the caller's `set.seed(8)`. Candidates: the scalar columns (status, metrics, `execution_seed`, error fields), not the list columns or provenance. Returns: all columns. Trades: all columns except the harness's own `seq`. |
| `surface-sweep-memory-events.csv`, `-memory-diagnostics.csv` | the same, tables `memory_events`, `memory_diagnostics` | The memory sink's own buffers per candidate as the A0 harness observed them at `ledgr_output_handler()`. Events: run ID, sequence, time, type, instrument, side, quantity, price, fee, the carried cash and position effects, `source` and `position_before`. Diagnostics: run ID, sequence, time, instrument, stage, outcome, reason code. |
| `spot-fifo-candidates.csv`, `-returns.csv`, `-trades.csv` | `gate/s5_compiled_lots.rds`, path `sweep` | Workload `s5_compiled_lots` (`loop_workloads_slice5.R`): the selected `spot_fifo` sweep of a ten-day multi-lot plan, seed 5, `stop_on_error = TRUE`; the pin's compiled arm. The same projections as the surface sweep. |
| `walk-forward-folds.csv`, `-scores.csv`, `-ledger-events.csv`, `-equity-curve.csv` | `gate/witness_walk_forward.rds`, path `walk_forward` | Workload `witness_walk_forward` (`loop_workloads.R`): two carried folds on the 14-bar witness snapshot, argmax Sharpe, seed 24. Folds: windows, scheme, opening policy, selected candidate key, status, selection source. Scores: fold, window, candidate key, metric name and value, trade count, status, execution seed. Ledger events and equity curves of the two test runs, keyed by fold sequence (the run's position in `wf_folds`), without run or event IDs. |
| `refusals.csv` | `<pin-outcomes-7f65733f-refusals>/fold-sweeps-and-walk-forward.rds`, checked against `dev/test_cut/pin_refusals/fold-sweeps-and-walk-forward.digest.csv` with the case file | `dev/test_cut/pin_refusals/capture.R` ran the cases of `dev/test_cut/pin_refusals/fold-sweeps-and-walk-forward.R` on the installed pin engine: candidate `a` of the tested surface sweep (the surface witness over `k = 1` and `k = 2`, master seed 17, completed returns and closed trades retained, after the caller's `set.seed(8)`) on a witness snapshot built under `tempdir()`, its `seed_contract` set to `ledgr_seed_v1` or removed, promoted with `ledgr_promote()` under run ID `promoted-old` or `promoted-missing`. Per case its ID, full class chain joined by `/` and message. Both are refusals, asserted exactly. |

The test scenarios repeat the recorded inputs:

- `ledgr_test_fixtures$witness_daily` and
  `ledgr_test_references$surface_seeded` in `helper-shared-fixtures.R`;
- the grid, seeds and retention in `surface_sweep_execute()`;
- the slice-4 bars and plan in the spot_fifo block, the strategy, grid and
  folds in the walk-forward block.

Exact agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

**Accepted differences.**

- **Sweeps.** `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv`
  and `check_d1.csv` record the selected tables of `witness_sweep` and
  `s5_compiled_lots` as IDENTICAL. Their rows in `o1_final/accepted.csv`
  touch only `sweep_attrs`, which is not selected.
- **Walk-forward.** Every table of `witness_walk_forward` is ACCEPTED
  there under `IDENTITY_RULE_6` (and `ENV_WALL_CLOCK` for `wf_folds`). The
  rules touch only the session ID (`bijection`), the test run IDs and the
  event IDs that carry them (`wf_prefix`: the first 12 characters of the
  session ID), the candidate labels (`wf_prefix`), the summary hash and the
  selection's wall-clock time. None of these columns is selected; every
  selected cell is the record's own value.

No scoped transformation is therefore applied.
