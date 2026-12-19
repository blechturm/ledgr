# Fold-accounting reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-accounting.R`. They are never regenerated from the code under
test. To regenerate them, run the extraction command against the pin's
frozen records:

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=fold-accounting --out=<temporary directory>
```

The extractor (this topic's selection is `dev/pin_reference/pin-reference/fold-accounting.R`) loads no ledgr. Before writing anything, it checks every source
file and every selected record against its committed digest:

- `dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` (files) and
  `oracle_tables.csv` (records);
- for the lot streams, the file digest in
  `dev/lean_core/parity/evidence/ldg3292/README_o34.md`.

Canonical form: every cell is text. Doubles are written `%.17g`, which
round-trips every IEEE double. Times are ISO 8601 UTC. Missing values are an
unquoted `NA`. The gate tables are copied exactly as the pin's A0 record
holds them, in the same form. Each test compares cell for cell; there is no
tolerance.

| File | Source record (sha256 of the file) | Selection and projection |
| --- | --- | --- |
| `cost-resolution.csv` | `cut18/cut18_pin.rds` (`4a24acc9...c802`), records `R2\|<case>` | The nine value cases of `dev/lean_core/parity/cut18_witness.R` (R2): the run's resolver (`ledgr_cost_resolver_from_model`) called on one batch. Inputs (side, quantity, open price, model) as that script defines them; outputs: price and fee. |
| `costed-run-fills.csv`, `costed-run-ledger-events.csv`, `costed-run-equity-curve.csv` | `gate/s2_sizing_combo.rds` (`2f409dc4...4d2c`), path `run` | Gate workload `s2_sizing_combo` (`loop_workloads_slice2.R`), run `s2-s2_sizing_combo`, seed 11. Columns: fills, all except `recording_pulse_ts_utc` and `run_id`; ledger events, the ten accounting columns; equity curve, the four columns the public equity reader shares with the store table. All rows. |
| `lot-stream-rows.csv`, `lot-stream-steps.csv` | `fifo_pin_live.rds` (`0ed2253b...cf4b`), `$streams` | Steps 1-18 of `random_conflict_free_1` (the first 18 of 300; they reach fills, blocks, an opening and a refused disposition, and step 1 already carries the event-order cost-basis total) and all three steps of `reversal_fee_split` (`fifo_streams.R`), as `fifo_pin_capture.R` recorded them. Per row: the resolved arguments, the applied lot effects and, for fills, the leg fees. Per step: the book's totals, or the refusal's first class and message. |

The test scenarios repeat the recorded inputs:

- `ledgr_test_fixtures$three_daily` and `ledgr_test_references$costed_run`
  in `helper-shared-fixtures.R`;
- the model and input columns of `cost-resolution.csv`;
- the arguments in `lot-stream-rows.csv`.

Exact agreement on every selected cell is the check that the inputs and the
execution scenario match the recorded workload.

**Accepted differences.** The switch changed none of the selected outputs:

- **Costed run.** `dev/lean_core/parity/evidence/ldg3292/o1_final/check_d0.csv`
  and `check_d1.csv` record `s2_sizing_combo`'s fills, ledger_events and
  equity_curve as IDENTICAL. Its two rows in `o1_final/accepted.csv` touch
  only `runs` and `run_telemetry`, which are not selected.
- **Cost resolution.** `o4_final/oracle_check_cut18.csv` records the nine R2
  cases as IDENTICAL in both modes.
- **Lot streams.** `o3/fifo_streams_debug0.csv` and
  `o3/fifo_streams_debug1.csv` record both streams identical at every step.

No scoped transformation is therefore applied. An accepted change to a
selected cell needs its authority and its exact transformation named here
first. Any other changed cell fails its block
(`dev/test_cut/evidence/ldg3296/checker_validation.txt` changes one fee by
one ulp).

The lot-stream selection also takes all steps of
long_opening_negative_basis (5), short_opening_zero_basis (4),
repeated_instruments (3), dust_snaps (4), and refuse_overflow (3).
The same verified FIFO file and projection above supply every added cell;
each selected stream begins with an empty book, matching the replay's input.
These cover opening basis, cross-instrument ordering, fractional dust and
nonfinite lot refusals without another durable run. The O3 stream checks
record them identical in both modes; no transformation applies. The new
simple-boundary inputs/outputs live in ../accounting/ and use that directory's
separate extractor and provenance.

## Additional refusal capture

`refusals.csv` records the full class chain and literal message of
`earlier_cash_overflow`, run on the installed pin by
`dev/test_cut/pin_refusals/capture.R`. The self-contained public-API inputs
in `dev/test_cut/pin_refusals/fold-accounting.R` match overflow_run(): A's
cash delta overflows before B's lot P&L. Source and record SHA-256 values
are in `fold-accounting.digest.csv` beside the case file. Capture from
outside the worktree, then extract with `--refusals=<pin-refusals-dir>` in
addition to `--pin`, `--fifo` and `--topic=fold-accounting`. No message is
copied from product or pin source; no accepted difference is applied.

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

**Inputs and command.** The scenario is `costed_run()` (and, for `cost-resolution.csv`, the recorded input batches of that file resolved at the resolver seam) in
`tests/testthat/helper-workloads.R`, with the rows and columns its test
compares:

```sh
Rscript dev/bench/v0_2_3_cut44_precision/fixture_arm.R <base tree> <arm library> <out dir>
```

On the baseline arm the same command reproduces every file it handles byte
for byte, which shows that scenario, selection and text form are those of
the pin's cells. The arm's tables are committed under
`dev/bench/v0_2_3_cut44_precision/records/fixtures/both/fold-accounting/`; their
sha256 are in `records/digests.csv` there (set `fixtures_windows`; the
Ubuntu set is byte-equal).

**Changed cells.**

| File | Cells changed |
| --- | --- |
| `costed-run-fills.csv` | 156 of 405 |
| `costed-run-ledger-events.csv` | 209 of 450 |
| `costed-run-equity-curve.csv` | 81 of 120 |
| `cost-resolution.csv` | 12 of 272 |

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

## Lot net from live lots (Cut 44, LDG-3353)

`lot-stream-rows.csv`: 65 cells of stream `random_conflict_free_1` change,
on 40 rows, all in `position_before` and `position_after`; no other column
of either lot-stream file and no refusal changes. The lot kernel now takes
the net of a row that consumed lots and keeps live lots from the
left-to-right sum of those lots, where the pin updated it as
`(net - consumed lot) + remainder` and carried that rounding over the
instrument's history. `dev/bench/v0_2_3_cut44_precision/lot_attribution.R`
replays the pinned streams under the build before the change and under the
fixed build: the two builds' live lots are identical after every kernel
call, and each of the 36 changed positions after a kernel call equals the
left-to-right sum of the earlier build's live lots after the same row; the
changed `position_before` cells are the following rows' copies of those
positions. The new cells were written as `%.17g`, the file's format, by
replacing exactly those cells; every other byte is unchanged.

The change is the maintainer's: ordered on 2026-12-18 ("fix it") after the
private crypto replay of LDG-3351 stopped on it, and revised after
workstream 74's close review, round 3, to the whole-close rule now in
`contract-execution-fills-and-lots`; the revision changes no pinned cell.

- Pin before the amendment: the file at commit `95b8803e`, SHA-256
  `7aa963ad3615726e39982bd3ba660fd8ef4328d2cdbab12a1f4bfbbd89f77929`
  (43,302 bytes, as stored in git).
- Amended file: SHA-256
  `61b946887a82f6794c0ffb109933ea36722e2999a57c43b256bbec0f085f719e`
  (43,297 bytes, as stored in git). `lot-stream-steps.csv` is unchanged.
- Earlier build: the package at `eba9e92c`. Fixed build: the package at
  `e4f46c1d`, the whole-close revision; the close review's round-4
  correction after it (the position sum moved ahead of the overflow
  decision) changes no cell.
- Derivation, from the pin and a library holding the earlier build only:
  `Rscript dev/bench/v0_2_3_cut44_precision/lot_fixture_amend.R <earlier library> <package root> <pinned rows csv> <out csv>`,
  where `<pinned rows csv>` is
  `git show 95b8803e:tests/testthat/fixtures/fold-accounting/lot-stream-rows.csv`.
  The earlier build replays the pinned streams and must reproduce every
  pinned applied cell, step total and refusal; each replacement position
  after is the left-to-right sum of that build's live lots after its row,
  and each position before is the previous derived position after on the
  same instrument (the script checks both). Its output equals the amended
  file byte for byte (65 cells). No build with the fix supplies a cell.
- Attribution, across libraries holding the earlier and the fixed build:
  `Rscript dev/bench/v0_2_3_cut44_precision/lot_attribution.R <earlier library> <fixed library> <package root> <out csv>`:
  52 kernel calls, identical live lots, 36 changed positions after a call,
  all equal to the earlier build's live-lot sums, no other column changed.
