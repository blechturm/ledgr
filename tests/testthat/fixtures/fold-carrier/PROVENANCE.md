# Fold-carrier reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-carrier.R`. They are never regenerated from the code under test.
To regenerate them, run the extraction command against the pin's frozen
records:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=fold-carrier
```

The extractor (this topic's selection is `tools/pin-reference/fold-carrier.R`)
loads no ledgr and checks every source file and selected record against its
committed digest before writing anything (`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv`
and `oracle_tables.csv`; for the FIFO capture, the digest in
`dev/lean_core/parity/evidence/ldg3292/README_o34.md`).

Canonical form: every cell is text. Doubles are `%.17g`, times ISO 8601 UTC,
a missing cell an unquoted `NA`. A vector cell joins its elements with `;`
(an empty vector is an empty string). An input written as R (`args`, `book`,
`start`) is `deparse()` with 17 significant digits, so it round-trips
through `str2lang()`. Gate tables are copied as the pin's A0 record holds
them; its `run_diagnostics` is the logical trace (the A0 collector reads it
through the decoder). Each test compares cell for cell; there is no
tolerance.

| File | Source record (sha256 of the file) | Selection and projection |
| --- | --- | --- |
| `opening-import.csv` | `fifo_pin_live.rds` (`0ed2253b...cf4b`), `$opening` | The opening-import cases of `dev/lean_core/parity/fifo_caller_streams.R` (`ledgr_lot_book_from_opening`), all but the three 60-instrument random axes: the arguments, and the book's eleven fields or the refusal's first class and message. |
| `single-fill.csv` | same, `$simple` | All 21 cases of `fifo_simple_cases.R`: the recorded book, the fill's arguments, the resulting book and applied row, or the refusal. |
| `kernel-stream-rows.csv`, `kernel-stream-steps.csv` | same, `$streams` | Every step of eleven streams of `fifo_streams.R` (kahan_carried_compensation, repeated_instruments, dust_snaps, long_opening_negative_basis, short_opening_zero_basis and the six refuse_* streams other than refuse_input), with each stream's recorded starting book: per row the resolved arguments and applied effects, per step the book's nets and totals or the refusal. |
| `affordability.csv` | `cut18/cut18_pin.rds` (`4a24acc9...c802`), records `W4\|<case>` | The ten W4 cases of `dev/lean_core/parity/cut18_witness.R` (`ledgr_plan_affordability` with the run's ID permutation): inputs as that script defines them; accepted, insufficient and final cash. |
| `tight-cash-*.csv` | `gate/tight_cash.rds` (`c810628a...f7f4`), path `run` | Gate workload `tight_cash` (`loop_workloads.R`), run `lw-lw_tight_cash`, seed 11: the ten accounting columns of `ledger_events`; the equity curve's four shared columns; the logical diagnostics' identity, stage, outcome, reason, target, quantity, price, event and detail columns; the implicit evidence's sequence, order, instrument, value and fill columns. All rows. |
| `dividend-mixed-ledger-events.csv` | `gate/s4_dividend_mixed.rds` (`113173dd...b8d8`), path `run` | Gate workload `s4_dividend_mixed` (`loop_workloads_slice4.R`): fourteen ledger columns, all 26 rows. |
| `s3-stop-refuse-*.csv` | `gate/s3_stop_refuse.rds` (`3ff22800...d063`), path `run` | Gate workload `s3_stop_refuse` (`loop_workloads_slice3.R`): telemetry status and pulse counts; the completion row's window, stop reason, affected exposure and clocks; the equity curve's four shared columns. |
| `s4-terminal-refuse-*.csv` | `gate/s4_terminal_refuse.rds` (`91815772...92ba5`), path `run` | Gate workload `s4_terminal_refuse` (`loop_workloads_slice4.R`): the same projection. |
| `refused-runs.csv` | `gate/s4_cash_overflow.rds` (`0a5258df...8552`), `gate/ovf_hold_1.9.rds` (`7302a32b...0f27`), `gate/ovf_sell_1.9.rds` (`a715d1b1...02f5`), `gate/ovf_sell_10.rds` (`e93e56c7...ba61`), path `run` | Per workload (`loop_workloads_slice4.R`, `loop_workloads_overflow.R`): the run's status, the recorded condition's kind, class vector and message, and the number of ledger rows the store kept. |
| `prefix-reads.csv` | `gate/witness_prefix_reads.rds` (`be591b1b...2df5d`), path `run` | `prefix_reads` of `lw_prefix_reads(memory = FALSE)` on `sell_buy_same_pulse` (`loop_workloads.R`): the committed event count at each strategy call and each reconciliation. |

The test scenarios repeat the recorded inputs: `ledgr_test_fixtures$tight_cash`
and `ledgr_test_references$tight_cash_run` (helper-shared-fixtures.R), and
the inputs built in each block from the named workload definitions. Exact
agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload. The bound-one blocks run the
recorded workloads at publication bound 1 through the fold probe; the pin
ran them at its whole-run expansion, and the contract makes the published
tables independent of the bound.

**Accepted differences.** The switch changed none of the selected outputs:

- **Runs.** `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv` and
  `check_d1.csv` record every selected table of tight_cash, s4_dividend_mixed,
  s3_stop_refuse, s4_terminal_refuse, s4_cash_overflow, the three ovf
  workloads and witness_prefix_reads as IDENTICAL, except `runs` and
  `run_telemetry`, which are ACCEPTED under `o1_final/accepted.csv`
  (EXECUTION_MODE_REMOVED: `execution_mode` drops from both; the `runs`
  rows' `config_json` and identity changes). The selected columns of those
  two tables (`status`, `pulse_count`, `decision_pulse_count`) are
  untouched by those transformations, so none is applied.
- **Affordability.** `o4_final/oracle_check_cut18.csv` records the W4 cases
  as IDENTICAL in both modes.
- **FIFO capture.** `o3/fifo_streams_debug0.csv`, `_debug1.csv`,
  `o3/fifo_caller_streams_debug*.csv` and `o3/fifo_simple_cases_debug*.csv`
  record every selected stream, opening case and single-fill case identical
  in both modes.

An accepted change to a selected cell needs its authority and its exact
transformation named here first. Any other changed cell fails its block.

**Recorded refusals.** `refusals.csv` holds, per case, the class chain and
message the installed pin engine (7f65733f, `pin-lib-7f65733f`) raised for
the cases of `dev/test_cut/pin_refusals/fold-carrier.R`: the opening book
AAA -1 at 5, CCC 2 at 10 imported at fold entry with a non-finite live lot
(`dead_live_slot`), a nonzero net on the flat BBB (`flat_net_nonzero`) or a
bought lot off the run axis (`held_off_axis`). `dev/test_cut/pin_refusals/capture.R`
recorded them to `pin-outcomes-7f65733f-refusals/fold-carrier.rds`; the
extractor checks the record and the case file against
`dev/test_cut/pin_refusals/fold-carrier.digest.csv` and copies them
unchanged. LTB-0701 builds the same books with the current internals and
compares the condition exactly (`ledgr_test_expect_refusal()`). No
accepted difference applies: the pin and the current product raise the
same class chain and message.
