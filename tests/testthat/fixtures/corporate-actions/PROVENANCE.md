# Fold corporate-action reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-corporate-actions.R`. They are never regenerated from the code
under test. To regenerate them, run the extraction command against the pin's
frozen records:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=corporate-actions
```

The extractor (this topic's selection is
`tools/pin-reference/corporate-actions.R`) loads no ledgr. Before writing
anything, it checks every source file and every selected record against its
committed digest in `dev/lean_core/parity/evidence/ldg3282/oracle_records.csv`
(files) and `oracle_tables.csv` (records).

Canonical form: every cell is text, exactly as the pin's A0 record holds it.
Doubles are written `%.17g`, times ISO 8601 UTC, missing values an unquoted
`NA`; text escapes backslash, newline and carriage return. Each run file adds
the column `workload` in front of the recorded table's columns. Each test
compares cell for cell; there is no tolerance.

## Sources

Gate workloads of `dev/lean_core/parity/loop_workloads_slice4.R` (path
`run`), each from `gate/<workload>.rds` (sha256 of the file):

| Workload | sha256 |
| --- | --- |
| `s4_dividend_mixed` | `113173dd...b8d8` |
| `s4_dividend` | `0470dcf0...5d3a` |
| `s4_dividend_bought` | `e44a66dd...0421` |
| `s4_dividend_sessions` | `a7050706...e519` |
| `s4_dividend_skip` | `b91e86f4...cb35` |
| `s4_dividend_next_open` | `8cc5ee6f...1cd6` |
| `s4_dividend_late` | `ef9b25c7...51b7` |
| `s4_dividend_unheld` | `3aaa4d7e...751a` |
| `s4_bound_dispose` | `b6f83678...7e9d` |
| `s4_acq_held` | `f2912900...2800` |
| `s4_acq_unheld` | `3d5dbd5c...5130` |
| `s4_acq_fills` | `fe67ba87...bf64` |
| `s4_cash_refused` | `ecee1011...a94c` |
| `s4_quantity_refused` | `3bd847e4...1d2e` |
| `s4_cash_quantity_refused` | `eca50dbc...f0f5` |
| `s4_quantity_reported` | `40329f83...2f29` |
| `s4_carried` | `104de3af...257b` |
| `s4_clock_missing` | `70270c57...52b6` |
| `s4_entitlement_missing` | `16bea6e4...3799` |
| `s4_cash_overflow` | `0a5258df...8552` |

## Files

| File | Record table | Selection and projection |
| --- | --- | --- |
| `ledger.csv` | `ledger_events` | All rows and columns. |
| `equity.csv` | `equity_curve` | All rows and columns. |
| `completion.csv` | `run_completion` | All rows and columns. |
| `diagnostics.csv` | `run_diagnostics` | All columns; every row but the routine ones, whose content the ledger and equity carry: `affordability_reconciled` rows and clean decisions (`decision_recorded` on a `current_close` mark of age 0). A decision on a stale, frozen or expired mark is kept. The test drops the same rows from the current run. |
| `runs.csv` | `runs` | Columns `run_id`, `status`, `error_msg`. |
| `telemetry.csv` | `run_telemetry` | Columns `run_id`, `status`, `pulse_count`, `decision_pulse_count`, `scheduled_skip_count`. |
| `conditions.csv` | `run_conditions` | Columns `run_id`, `kind`, `class`, `message`: the conditions that ended `s4_clock_missing`, `s4_entitlement_missing` and `s4_cash_overflow`. |
| `refusals.csv` | `corporate-actions.rds` of the pin's refusal record (below) | Every case: its `id`, the condition's class chain joined by `/` and its message, as `ledgr_test_condition()` makes them. |

The test scenarios repeat the recorded inputs: each workload's bars, facts,
experiment, run ID and seed are written out in
`test-fold-corporate-actions.R` (`ca_workloads`, the carried opening among
them) from the workload definitions. Exact
agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

The compiled selector's event-kind refusal (`s5_compiled_event_kinds`) is
tested by fold-entry's LTB-0607, on its one extraction in
`fixtures/fold-entry/compiled-refusals.csv`.

## Recorded refusals

The carried opening's pending-instant refusal (LTB-0823) has a literal
message that neither contracts.md nor a gate record carries. Its cases are
`dev/test_cut/pin_refusals/corporate-actions.R`; each builds its own pending
rows and makes the test's call. `dev/test_cut/pin_refusals/capture.R` ran them
on the installed pin (`7f65733f`) into `corporate-actions.rds` under
`pin-outcomes-7f65733f-refusals`; the extractor checks that record and the
case file against `dev/test_cut/pin_refusals/corporate-actions.digest.csv`
before it writes `refusals.csv`. The pin refused every case (no `none` row);
the test compares class chain and message exactly
(`ledgr_test_expect_refusal()`).

## Accepted differences

The switch changed none of the selected outputs:

- `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record every selected `ledger_events`, `equity_curve`,
  `run_completion`, `run_diagnostics` and `run_conditions` table of these
  workloads as IDENTICAL.
- Their `runs` and `run_telemetry` tables are ACCEPTED under
  `o1_final/accepted.csv`, whose rows for these workloads only drop the
  `execution_mode` column (EXECUTION_MODE_REMOVED) and map `config_json`,
  `config_hash` and `schema_version` (IDENTITY_RULE_6, ENV_DB_PATH,
  STORE_SCHEMA_126). None of those columns is selected; the selected columns
  are unchanged.

No scoped transformation is therefore applied. An accepted change to a
selected cell needs its authority and its exact transformation named here
first. Any other changed cell fails its block.

## Additional retained module inputs

The refusal table also records duplicate cash source facts, forbidden disposition
columns, double credit of one source fact, and an invalid fidelity value.
The input builders are in `dev/test_cut/pin_refusals/corporate-actions.R`;
`capture.R` executed them on the installed pin library
`C:/Users/maxth/ledgr-wt/pin-lib-7f65733f` from outside the worktree.
The record is `pin-outcomes-7f65733f-refusals/corporate-actions.rds`, checked
against `corporate-actions.digest.csv` alongside the input builders.
Every added case refused. The class chains and literal messages have no
accepted transformation and are asserted with `ledgr_test_expect_refusal()`.
