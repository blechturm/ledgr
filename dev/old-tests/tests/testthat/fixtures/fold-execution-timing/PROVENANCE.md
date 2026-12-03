# Fold execution-timing reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-execution-timing.R`. They are never regenerated from the code
under test. To regenerate them, run the extraction command against the pin's
frozen records:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=fold-execution-timing
```

The extractor (this topic's selection is
`tools/pin-reference/fold-execution-timing.R`) loads no ledgr. Before writing
anything it checks every source file and every selected record against its
committed digest in `dev/lean_core/parity/evidence/ldg3282/oracle_records.csv`
(files) and `oracle_tables.csv` (records).

Canonical form: as `fixtures/fold-accounting/PROVENANCE.md`. Every cell is
text, doubles `%.17g`, times ISO 8601 UTC, missing values an unquoted `NA`;
the gate tables are copied exactly as the pin's A0 record holds them. Each
test compares cell for cell; there is no tolerance.

| File | Source record | Selection and projection |
| --- | --- | --- |
| `sessions-fills.csv`, `sessions-ledger-events.csv`, `sessions-equity-curve.csv` | `gate/s4_opening_sessions.rds`, path `run` | Workload `s4_opening_sessions` (`dev/lean_core/parity/loop_workloads_slice4.R`), run `s4-s4_opening_sessions`, seed 21: ten declared open sessions, an opening of 6 A at 29. Fills: all columns except `run_id`, so with the derived `recording_pulse_ts_utc`. Ledger events: the ten accounting columns and `source`. Equity curve: the four columns the public equity reader shares with the store table. All rows. |
| `sessions-config.csv` | the same, table `runs`, column `config_json` | The member `execution_timing_version` of the configuration's `availability` object, as recorded. |
| `refusals.csv` | `<pin-outcomes-7f65733f-refusals>/fold-execution-timing.rds`, checked against `dev/test_cut/pin_refusals/fold-execution-timing.digest.csv` with the case file | `dev/test_cut/pin_refusals/capture.R` ran the cases of `dev/test_cut/pin_refusals/fold-execution-timing.R` on the installed pin engine: the configuration of the tested declared-session run (its bars, sessions, opening and plan strategy, built under `tempdir()`) with `availability.execution_timing_version` removed or set to 1, checked by `ledgr_execution_timing_require_current()`. Per case its ID, full class chain joined by `/` and message. Both are refusals, asserted exactly. |

The test scenario repeats the recorded inputs: the bars, sessions, opening
and strategy in `sessions_def`. Exact agreement on every selected cell is
the check that the inputs and the execution scenario match the recorded
workload.

**Accepted differences.** The switch changed none of the selected cells:

- `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record the workload's fills, ledger events and equity curve
  as IDENTICAL.
- Its two rows in `o1_final/accepted.csv` touch only `runs` and
  `run_telemetry`. In `runs` the authorities `EXECUTION_MODE_REMOVED`,
  `IDENTITY_RULE_6`, `ENV_DB_PATH` and `STORE_SCHEMA_126` drop the
  `execution_mode` column and the retired `engine` members, map
  `identity_rule_version` 5 to 6, tokenize the database paths, map
  `schema_version` 125 to 126 and follow the config hash. None of them
  touches `availability.execution_timing_version`, the only `runs` cell
  selected.

No scoped transformation is therefore applied.
