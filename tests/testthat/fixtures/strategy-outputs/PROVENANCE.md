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

## Fractional sizing cases (Cut 44)

`fractional-sizing-cases.csv` is not a pin record. It holds 615 cases of
the fractional sizing arithmetic of the precision synthesis, Section 3
(`inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md`),
with the results of an oracle that works in exact rational arithmetic and
uses no floating-point operation to decide a result.

**Source.** `dev/bench/v0_2_3_cut44_precision/sizing_oracle.py`, written
from Section 3 for Cut 44's LDG-3348 before any sizing code existed. It
generates the cases without any input (fixed seeds) and computes each
result by bisection on the exact predicate. Its grid and budget tables are
byte-equal to the tables the RFC's numeric spike recorded, and its three
tables are byte-equal on Windows and Ubuntu.

**Selection.** `dev/bench/v0_2_3_cut44_precision/sizing_freeze.R` picks
rows in file order with no random draw: the named witnesses and the
invalid rows; per planted fault, rule and digit count the first eight rows
the fault gets wrong; the first four zero-budget rows, range refusals and
underflow rows per rule and digit count; every 400th remaining row. The
planted faults only choose rows; every expected value is the oracle's.

```sh
python dev/bench/v0_2_3_cut44_precision/sizing_oracle.py <new out dir>
Rscript dev/bench/v0_2_3_cut44_precision/sizing_freeze.R <out dir> <out csv>
```

**Form.** One row per case: `rule` (`weighted` or `add_value`), the
oracle's case family, `decimals` (the digit count d, 1 to 7), `budget`,
`price`, `holding` (empty for the weighted rule), `status` and `target`.
Doubles are their sixteen hexadecimal digits, most significant byte first,
so a comparison is bit for bit. A status other than `ok` is a refusal and
has no target.

**What it catches.** The rule as specified equals it on every row. Each of
four planted faults differs on it: the quotient alone, the one-neighbour
shortcut, a search without the upper bound, and (for `add_value`) the
nominal increment in place of the represented delta
(`dev/bench/v0_2_3_cut44_precision/sizing_demo.R`).

## Exact prices (Cut 44)

The files named below no longer hold the pin's cells where a price, or a
value that follows from a price, differs. Everything above still describes
every other file and every unchanged cell.

**Authority.** Cut 44, decision (13), accepted by the maintainer on
2026-12-18 with the cut (`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`),
under the accepted precision synthesis, Section 1: imported prices are
stored as given and the booked fill price is not rounded. This is the state after LDG-3346 (exact import) and LDG-3347 (exact fill price).

**Transformation.** The cells are those of the same scenario, selection and
text form, produced by the base build `717a258e` (`R/` as at `3e416e78`)
with the eight-decimal round of imported open, high, low and close removed on both import lanes and the final round of the booked fill price removed (the `both` arm) of
`dev/bench/v0_2_3_cut44_precision/build_arm.R`. That arm is an exact text
substitution on a copy of the base, built before any product edit. The
cells are not recorded from the code under test: the product is compared
with them.

**Inputs and command.** The scenario is `sizing_notice_run()` in
`tests/testthat/helper-workloads.R`, with the rows and columns its test
compares:

```sh
Rscript dev/bench/v0_2_3_cut44_precision/fixture_arm.R <base tree> <arm library> <out dir>
```

On the baseline arm the same command reproduces every file it handles byte
for byte, which shows that scenario, selection and text form are those of
the pin's cells. The arm's tables are committed under
`dev/bench/v0_2_3_cut44_precision/records/fixtures/both/strategy-outputs/`; their
sha256 are in `records/digests.csv` there (set `fixtures_windows`; the
Ubuntu set is byte-equal).

**Changed cells.**

| File | Cells changed |
| --- | --- |
| `sizing-diagnostics.csv` | 22 of 288 |
| `sizing-fills.csv` | 4 of 27 |
| `sizing-ledger.csv` | 6 of 30 |
| `sizing-equity.csv` | 87 of 120 |

Every other cell of these files, and every other file of this folder, is
unchanged. Attribution (the evidence record's section on fixtures): with the
import round, every stored price of the scenario is the eight-decimal round
of its input, and without it every stored price equals its input; between
arms with equal stored prices, among fills with equal side and quantity, no
fee differs and every old price is the eight-decimal round of the new one.
The costed run's quantities follow cash through the weight cap; for that
run `dev/bench/v0_2_3_cut44_precision/quantity_trace.R` requires its four
tables (ledger events, fills, equity curve, risk decisions) to hold exactly
the scenario's rows, and recomputes every quantity, price, fee, realized
P&L, cash delta, position, cash and equity value in them from the arm's
stored opens and closes and the scenario's constants, bit for bit, in each
of the four arms. It rejects a planted value and a planted missing, added,
mistimed or mislabelled row. For the other scenarios no quantity differs
between arms with equal stored prices. A cell of these fixtures that
changes without that attribution fails its block; the attribution of the
arms themselves is the evidence record's, not this file's.
