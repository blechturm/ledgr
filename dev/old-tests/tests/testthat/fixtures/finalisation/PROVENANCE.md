# Fold-finalisation reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-finalisation.R`. They are never regenerated from the code under
test. To regenerate them, run the extraction command against the pin's
frozen records:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=finalisation
```

The extractor (this topic's selection is `tools/pin-reference/finalisation.R`)
loads no ledgr. Before writing anything, it checks every source file and
every selected record against its committed digest in
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` (files) and
`oracle_tables.csv` (records).

Canonical form: every cell is text, exactly as the pin's A0 record holds it.
Doubles are written `%.17g`, times ISO 8601 UTC, missing values an unquoted
`NA`; text escapes backslash, newline and carriage return (`\n` is two
characters). Each file adds the columns `workload` and `path` in front of the
recorded table's columns. Each test compares cell for cell; there is no
tolerance.

## Sources

Gate workloads of `dev/lean_core/parity/loop_workloads_slice3.R`, `_slice4.R`
and `_slice5.R`, each from `gate/<workload>.rds` (sha256 of the file):

| Workload | sha256 | Paths |
| --- | --- | --- |
| `s4_terminal_choices` | `fa36e84b...08a2` | run |
| `s4_terminal` | `97183876...0382` | run |
| `s4_blocked_group` | `e1f19968...2305` | run |
| `s4_terminal_unlabeled` | `5615f494...41a7` | run |
| `s4_terminal_no_mark` | `712584df...2364` | run |
| `s4_terminal_refuse` | `91815772...2ba5` | run |
| `s4_cash_acquisition` | `d0940468...cfc4` | run |
| `s4_blocked_scheduled` | `2e2ea556...7142` | run |
| `s4_frozen_writeoff` | `532432c3...c7d1` | run |
| `s4_frozen_lastmark` | `01b30e56...02d1` | run |
| `s4_frozen_refuse` | `c3215bf7...ebfc` | run |
| `s3_freeze_exit` | `bfd0aeab...2dcf` | run |
| `s3_frozen_liquidate` | `73a9bd51...eced` | run |
| `s3_sizing_liquidate_frozen` | `efa2f679...cf32` | run |
| `s3_sizing_unpriced` | `d973186a...cf9d` | run |
| `s3_frozen_increase` | `7d9f7f09...87c7` | run |
| `s3_stop_refuse` | `3ff22800...d063` | run |
| `s3_mixed_transition` | `28418008...8e2b` | run |
| `s5_restart_opening` | `aea7ab20...31f1` | attempt1 (the failed first invocation), run (the rerun) |
| `s5_reopen_incomplete` | `8f00729f...4726` | attempt1 (the INCOMPLETE run), run (its repeat) |
| `witness_zero_pulses` | `7057faec...88c6` | run |
| `s4_life_capacity_p1_run` | `6ae2726e...3283` | sweep (budget 2) |
| `s4_life_capacity_p1_ok_run` | `d785dfcf...f3f6` | sweep (budget 3, the control) |

## Files

| File | Record table | Selection and projection |
| --- | --- | --- |
| `ledger.csv` | `ledger_events` | All rows and columns. |
| `equity.csv` | `equity_curve` | All rows and columns. |
| `completion.csv` | `run_completion` | All rows and columns. |
| `diagnostics.csv` | `run_diagnostics` | All columns; every row of `s4_terminal_choices` (its decision rows show each pulse's position before the strategy decision), and for the other workloads every row but the routine ones, whose content the ledger and equity carry: `affordability_reconciled` rows and clean decisions (`decision_recorded` on a `current_close` mark of age 0). A decision on a stale, frozen or expired mark is kept. The test drops the same rows from the current run. |
| `runs.csv` | `runs` | Columns `run_id`, `status`, `error_msg`. |
| `telemetry.csv` | `run_telemetry` | Columns `run_id`, `status`, `pulse_count`, `decision_pulse_count`, `scheduled_skip_count`. |
| `conditions.csv` | `run_conditions` | Columns `run_id`, `kind`, `class`, `message`: the condition that ended `s3_frozen_increase` and the first invocation of `s5_restart_opening`. |
| `zero-pulses.csv` | `zero_pulses_aligned`, `zero_pulses_reordered` of `witness_zero_pulses` | Both tables, with a `case` column: the fold called on its own validated execution spec with no pulses, on the fold's state axis and on a reordered one; each returned field's `rlang::hash()`, the handler's diagnostic count and whether it holds completion evidence. |
| `refusals.csv` | `finalisation.rds` of the pin's refusal record (below) | Every case: its `id`, the condition's class chain joined by `/` and its message, as `ledgr_test_condition()` makes them. |
| `life-capacity.csv` | `sweep` of `s4_life_capacity_p1_run` and `s4_life_capacity_p1_ok_run` (path `sweep`) | Columns `candidate_id`, `status`, `error_class`, `error_msg` of the one candidate row, with a `workload` column: the capacity refusal at budget 2 and the strategy reached at budget 3. The test lowers the capture budget (`ledgr_facts_run_state()`'s `max_events`) and the handler's room to the same k, as the pin lowered its room; `o1_final/check_d0.csv` and `check_d1.csv` record both `sweep` tables IDENTICAL (only the unselected `sweep_attrs` are ACCEPTED). |

The test scenarios repeat the recorded inputs:

- each workload's bars, facts, experiment, run ID and seed, written out in
  `test-fold-finalisation.R` (`fin_workloads`, the restart and reopen blocks)
  from the workload definitions;
- `ledgr_test_fixtures$witness_daily` in `helper-shared-fixtures.R`, the
  witness snapshot (`lw_witness_db()`) of `witness_zero_pulses`.

Exact agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

## Recorded refusals

Four groups of refusals of this topic have a literal message that neither
contracts.md nor a gate record carries: the repeat of an INCOMPLETE run with
no completion row (LTB-0810), the equity-prefix merge refusals (LTB-0812) and
the refused prefix commit (LTB-0813); likewise the carry-window refusals
of walk-forward fold lists (the `carry_*` cases, LTB-0481). Their cases are
`dev/test_cut/pin_refusals/finalisation.R`; each builds its own input and
makes the test's call. `dev/test_cut/pin_refusals/capture.R` ran them on the
installed pin (`7f65733f`) into `finalisation.rds` under
`pin-outcomes-7f65733f-refusals`; the extractor checks that record and the
case file against `dev/test_cut/pin_refusals/finalisation.digest.csv` before
it writes `refusals.csv`. The pin refused every case (no `none` row); each
test compares class chain and message exactly (`ledgr_test_expect_refusal()`).

## Accepted differences

The switch changed none of the selected outputs:

- `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record every selected `ledger_events`, `equity_curve`,
  `run_completion`, `run_diagnostics`, `run_conditions` and zero-pulse table
  of these workloads as IDENTICAL.
- Their `runs` and `run_telemetry` tables are ACCEPTED under
  `o1_final/accepted.csv`, whose rows for these workloads only drop the
  `execution_mode` column (EXECUTION_MODE_REMOVED) and map `config_json`,
  `config_hash` and `schema_version` (IDENTITY_RULE_6, ENV_DB_PATH,
  STORE_SCHEMA_126). None of those columns is selected; the selected columns
  are unchanged.

No scoped transformation is therefore applied. An accepted change to a
selected cell needs its authority and its exact transformation named here
first. Any other changed cell fails its block.
