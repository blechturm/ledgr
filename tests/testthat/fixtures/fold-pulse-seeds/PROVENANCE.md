# Fold pulse-seed reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-pulse-seeds.R`. They are never regenerated from the code under
test. To regenerate them, run the extraction command against the pin's
frozen records:

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=fold-pulse-seeds --out=<temporary directory>
```

The extractor (this topic's selection is `dev/pin_reference/pin-reference/fold-pulse-seeds.R`)
loads no ledgr. Before writing anything it checks every source file and
every selected record against its committed digest in
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` (files) and
`oracle_tables.csv` (records).

Canonical form: as `fixtures/fold-accounting/PROVENANCE.md`. Every cell is
text, doubles `%.17g`, times ISO 8601 UTC, missing values an unquoted `NA`;
the gate tables are copied exactly as the pin's A0 record holds them. Each
test compares cell for cell; there is no tolerance.

| File | Source record (sha256 of the file) | Selection and projection |
| --- | --- | --- |
| `surface-seeded-intents.csv`, `-fills.csv`, `-equity.csv` | `gate/witness_surface_seeded.rds`, path `run` | Workload `witness_surface_seeded` (`dev/lean_core/parity/loop_workloads.R`): the surface strategy on the 14-bar witness snapshot, run `lw-surface-seeded`, seed 5, after the caller's `set.seed(20261110)`. Intents: the `run_diagnostics` rows whose `reason_code` is `strategy_intent` (7 rows), columns `ts_utc` and `reasons`; the reason holds every value the strategy read, its first draw (`draw=`) and `ctx$pulse_seed` (`seed=`). Fills: all columns except `recording_pulse_ts_utc` and `run_id`. Equity: the four columns the public equity reader shares with the store table. All rows. |
| `surface-seeded-rng-after.csv` | the same, table `rng_after` | The caller's RNG kind and `.Random.seed` right after `ledgr_run()` returned, as the workload recorded them. |
| `surface-seeded-config.csv` | the same, table `runs`, column `config_json` | The members `pulse_seed_rule` and `seed` of the configuration's `engine` object, as recorded (`<absent>` when the member is missing). |
| `surface-unseeded-*.csv` | `gate/witness_surface_unseeded.rds`, path `run` | Workload `witness_surface_unseeded`: the same run unseeded, run `lw-surface-unseeded`, after `set.seed(20261111)`. The same selections. |
| `restart-status.csv`, `restart-fills.csv`, `restart-equity-curve.csv` | `gate/s5_restart_plain.rds`, paths `attempt1` and `run` | Workload `s5_restart_plain` (`loop_workloads_slice5.R`): seed 21; the first attempt fails on day 5, the second invocation of run `s5-s5_restart_plain` completes. Status: the `runs.status` of each attempt. Fills and equity of the completed run, projected as above. |

`refusals.csv` comes from `<pin-outcomes-7f65733f-refusals>/fold-pulse-seeds.rds`,
checked against `dev/test_cut/pin_refusals/fold-pulse-seeds.digest.csv` with
its case file: `dev/test_cut/pin_refusals/capture.R` ran the cases of
`dev/test_cut/pin_refusals/fold-pulse-seeds.R` on the installed pin engine
(the configuration of the tested seeded surface run: the surface witness with its SMA features and declared state on a witness snapshot built under
`tempdir()`, run lw-surface-seeded with seed 5 after the caller's `set.seed(20261110)`, its `engine.pulse_seed_rule` set to 1 or to NULL, checked by
`validate_ledgr_config()`) and recorded per case its ID, full class chain
joined by `/` and message. Both cases are refusals; the test asserts them
exactly with `ledgr_test_expect_refusal()`.

The file digests are in `oracle_records.csv`: `gate/witness_surface_seeded.rds`,
`gate/witness_surface_unseeded.rds`, `gate/s5_restart_plain.rds`.

The test scenarios repeat the recorded inputs:

- `ledgr_test_fixtures$witness_daily` (the workload's `lw_witness_db()`) and
  `ledgr_test_references$surface_seeded` (its `lw_surface_exp()`) in
  `helper-shared-fixtures.R`;
- the caller's seeds (under the default kinds), run IDs and seeds in
  `surface_execute()`;
- the slice-4 bars and the failing strategy in `restart_def`.

Exact agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

**Accepted differences.** The switch changed none of the selected cells:

- `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record the fills, equity curve, run diagnostics and
  `rng_after` of both surface workloads, and the fills and equity curve of
  both `s5_restart_plain` paths, as IDENTICAL.
- Their rows in `o1_final/accepted.csv` touch only `runs` and
  `run_telemetry`. In `runs` the authorities `EXECUTION_MODE_REMOVED`,
  `IDENTITY_RULE_6`, `ENV_DB_PATH` and `STORE_SCHEMA_126` drop the
  `execution_mode` column, drop `engine.checkpoint_every` and
  `engine.execution_mode` from `config_json`, map `identity_rule_version`
  5 to 6, tokenize the database paths, map `schema_version` 125 to 126 and
  follow the config hash. None of them touches `engine.pulse_seed_rule`,
  `engine.seed` or `status`, the only `runs` cells selected.

No scoped transformation is therefore applied.
