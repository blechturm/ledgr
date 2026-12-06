# Fold-entry reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-entry.R`. They are never regenerated from the code under test.
To regenerate them, run the extraction command against the pin's frozen
records:

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=fold-entry --out=<temporary directory>
```

The extractor (this topic's selection is `dev/pin_reference/pin-reference/fold-entry.R`)
loads no ledgr. Before writing anything it checks every source file and
every selected record against its committed digest in
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` (files) and
`oracle_tables.csv` (records).

Canonical form: as `fixtures/fold-accounting/PROVENANCE.md`. Every cell is
text, doubles `%.17g`, times ISO 8601 UTC, missing values an unquoted `NA`;
the gate tables are copied exactly as the pin's A0 record holds them. Each
test compares cell for cell; there is no tolerance.

| File | Source record | Selection and projection |
| --- | --- | --- |
| `compiled-refusals.csv` | `gate/s5_compiled_missing_native.rds` and `gate/s5_compiled_event_kinds.rds` (paths `sweep_row`, table `sweep`, and `escaped_escape`, table `condition`); `gate/s5_compiled_durable.rds` (path `entry`, tables `condition` and `runs`) | Workloads of `dev/lean_core/parity/loop_workloads_slice5.R`. For the two sweeps: the candidate row's `status`, `error_class` and `error_msg` (`stop_on_error = FALSE`), and the escaping condition (`stop_on_error = TRUE`). For the durable run: the condition and the number of rows in `runs`. A condition's class is the workload's `s5_cond()` projection: its classes without `rlang_error`, `error` and `condition`, joined by `/`. |
| `zero-pulses-aligned.csv`, `zero-pulses-reordered.csv` | `gate/witness_zero_pulses.rds`, path `run` | Workload `witness_zero_pulses` (`loop_workloads.R`): the run's validated execution spec, its pulses removed, entered with a memory handler on the run's own strategy-state axis and on a reversed one. Per returned field (telemetry aside) its `rlang::hash()`, then the handler's diagnostic row count and whether its completion is NULL, exactly as recorded. |
| `opening-fills.csv`, `opening-ledger-events.csv`, `opening-equity-curve.csv` | `gate/s4_opening.rds`, path `run` | Workload `s4_opening` (`loop_workloads_slice4.R`), run `s4-s4_opening`, seed 21. Fills: all columns except `recording_pulse_ts_utc` and `run_id`. Ledger events: the ten accounting columns and `source`. Equity curve: the four columns the public equity reader shares with the store table. All rows. |
| `refusals.csv` | `<pin-outcomes-7f65733f-refusals>/fold-entry.rds`, checked against `dev/test_cut/pin_refusals/fold-entry.digest.csv` with the case file | The pin's refusals as `dev/test_cut/pin_refusals/capture.R` recorded them on the installed pin engine from the cases in `dev/test_cut/pin_refusals/fold-entry.R` (each builds its own witness snapshot under `tempdir()` and makes the test's call): per case its ID, its full class chain joined by `/` and its message (the temporary directory written `<tmp>`), or class `none` with message `NA` when the pin accepted the input. |

`refusals.csv` holds four recorded refusals (`unsupported_accounting_model`,
`run_id_empty`, `params_not_list`, `snapshot_tampered`), asserted exactly by
`ledgr_test_expect_refusal()`, and the fifty retired-control cases
`retired_<key>_<entry>_<value|null>`. The retired-control refusal is newer
than the pin: it accepted 31 of those cases (class `none`) and refused 19
with other conditions (an unused argument at `ledgr_experiment()`, the
reserved `...` of `ledgr_walk_forward()`, and `execution_mode = NULL` as an
invalid experiment). The test therefore asserts their contracted classes and
the key only, and the old block keeps its message; the differing records are
a question for the maintainer (`dev/test_cut/ws52/reviews/A-response-1.md`).

The test scenarios repeat the recorded inputs:

- `ledgr_test_fixtures$witness_daily` in `helper-shared-fixtures.R` (the
  workload's `lw_witness_db()`), for the zero-pulse source run;
- the slice-4 bars, strategies, openings and facts in the file
  (`slice4_bars()`, `slice4_shared()` for the two selector refusals that
  read no facts, `hold_buy()`, the event-kinds dividend, `opening_def`).

Exact agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

**Accepted differences.** The switch changed none of the selected cells:

- `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record the selected tables of all five workloads as
  IDENTICAL.
- Their rows in `o1_final/accepted.csv` touch only `sweep_attrs`, `runs`
  and `run_telemetry`. The one `runs` cell selected is the row count of
  `s5_compiled_durable`, zero on both sides.

No scoped transformation is therefore applied.
