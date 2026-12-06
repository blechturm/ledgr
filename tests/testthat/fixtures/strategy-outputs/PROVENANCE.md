# Strategy-output reference values

Frozen outcomes of the pin at `7f65733f`. The extractor loads no ledgr and
verifies files/records against `ldg3282/oracle_records.csv` and
`oracle_tables.csv` before writing anything. Regenerate:

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=strategy-outputs --out=<temporary directory>
```

Selection: `dev/pin_reference/pin-reference/strategy-outputs.R`.

| File | Source record | Selection |
| --- | --- | --- |
| boundary-cases.csv | cut18/cut18_pin.rds (`4a24acc9...c802`) | Eighteen R3 target cases, fifteen R4 sizing cases and thirty-one R5 cases (24 field values and seven patches) explicitly named in the extractor. Complete successful values (including names, type, class, origin and sizing attributes), or first refusal class and literal message. |
| sizing-diagnostics.csv | gate/s2_sizing_notice.rds, run/run_diagnostics | First four pulses (through 2021-01-07): sequence, time, instrument, stage, reason code, reasons, target, quantity, price, pre/post-risk target and position before. Includes the first nonempty reason, absent reason, empty adjust and raw notice. |
| sizing-fills.csv, sizing-ledger.csv, sizing-equity.csv | same workload, run/fills, run/ledger_events, run/equity_curve | All three fills and accounting rows and the 30 equity rows; projections are the economic columns used by fold-accounting. |
| refusals.csv | `strategy-outputs.rds` of the pin's refusal record (below) | Every case: its `id`, the condition's class chain joined by `/` and its message, as `ledgr_test_condition()` makes them. |

Each source file and selected record's full digest is in the two committed
manifests above. `strategy_boundary_inputs()` repeats cut18_witness.R's
inputs, including its subset-dispatch method. The self-contained
`sizing_notice` experiment repeats loop_workloads_slice2.R's plan, opening
cash 5000, zero costs, seed 11 and run ID. The shared three_daily fixture
has the exact bars; its snapshot label differs and is not selected.

Module values use lossless base-R text (`deparse`, `digits17`, `keepNA`,
`keepInteger`, `showAttributes`); tests reconstruct those frozen typed
objects and compare with `identical()`. Tables use A0 text (doubles `%.17g`,
ISO UTC timestamps, missing `NA`); comparisons are cell-exact.

Accepted differences: none in selected values. R3/R4/R5 cases are IDENTICAL
in `ldg3292/o4_final/oracle_check_cut18.csv`, both modes. For s2_sizing_notice,
`o1_final/accepted.csv` authorizes changes only in runs and run_telemetry,
which are not selected. No transformation is applied. In particular the pin
accepts a plain classed price column, preserves the empty helper's origin,
and refuses the subset-dispatch column: these outcomes are preserved.

## Recorded refusals

Seven refusals of this topic have a literal message that contracts.md does
not carry: a target vector with both a missing and an extra instrument, an
infinite target and a selection returned as targets (LTB-1365), and four
malformed intent reasons (LTB-0492). The cases are in
`dev/test_cut/pin_refusals/strategy-outputs.R`; each builds its own input and
makes the test's call. `dev/test_cut/pin_refusals/capture.R` ran them on the
installed pin engine and saved `strategy-outputs.rds` in
`pin-outcomes-7f65733f-refusals`; the extractor checks that record and the
case file against `dev/test_cut/pin_refusals/strategy-outputs.digest.csv`
before it writes `refusals.csv`. The pin refused every case (no `none` row);
each recorded class chain and message equals the current product's.
