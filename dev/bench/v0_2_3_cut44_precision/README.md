# Cut 44: exact prices and quantity steps, evidence record

Role: evidence for Cut 44 (macro WS10, precision). The cut, its decisions
and its tickets are in
[tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml);
this folder holds the tools and the records they produced. Nothing here is
a speed claim.

## State

Workstream 73 (exact prices). LDG-3345 and LDG-3346 are recorded below.
LDG-3347 adds its section as it lands.

## Tools

All are plain R scripts, run as `Rscript <script> <arguments>`; each states
its arguments at its top.

| Script | What it does |
| --- | --- |
| `build_arm.R` | Installs one comparison arm of a source tree into a new library: `baseline`, `import` (exact import only), `fill` (exact fill price only), `both`. The arms are exact text substitutions on a copy of the tree; a text that is not found exactly once stops the build. |
| `run_cases.R`, `run_arms.R` | The registered price cases against one build, and against several builds, one fresh process each. One row per recorded cell, doubles with their eight bytes. |
| `compare_lib.R`, `check_cases.R`, `compare_arms.R` | Cell-by-cell comparison, the fill-round relation of decision (13), and what each arm stored against its raw input doubles. |
| `check_selftest.R` | Plants one fault at a time in a record table and requires the comparison to report it. |
| `platform_equal.R` | The records of two platforms, arm by arm. |
| `run_suite.R`, `suite_inventory.R` | The test suite against one build with every failing expectation, and the three changed arms combined into one inventory. |
| `fixture_arm.R`, `fixture_arms.R`, `fixture_report.R` | The suite's frozen economic tables as one arm produces them, in the fixture's own text form; the attribution of what changes. |
| `digest_records.R` | sha256 and size of the record files kept outside the repository. |

## LDG-3345: base records, four arms and the inventory

No file under `R/`, `src/` or `tests/` changed with this ticket.

**Base.** Commit `717a258e` (`R/` and `src/` as at `3e416e78`, the closed
Cut 43), checked out as its own worktree and installed from a copy into
four libraries on each platform: Windows R 4.6.1 and Ubuntu 24.04 (WSL)
R 4.6.0, both with duckdb 2.0.1. Ubuntu's system library held duckdb 1.5.2,
which ledgr refuses; duckdb 2.0.1 was installed into a separate scratch
library and the system library was left as it was.

**Where the records are.** The full record tables are about 2 MB per arm
and platform and are kept outside the repository, in the shared scratch
folder of this work under `cut44/` (`cases-win-3`, `cases-ubuntu-3`,
`fx-win-2`, `fx-ubuntu-2`). Their sha256 and sizes are in
[records/digests.csv](records/digests.csv); `baseline.csv` in each cases
folder is the frozen base record, with the raw input doubles of every case
in its `input` table. Committed here: the comparison texts, the inventory,
the fixture reports, and the fixture tables of the `import` and `both`
arms. To regenerate everything:

```sh
Rscript build_arm.R <base tree> <new library> <arm>          # four times
Rscript run_arms.R <out dir> baseline=<lib> baseline_again=<lib> import=<lib> fill=<lib> both=<lib>
Rscript compare_arms.R <out dir>
Rscript check_selftest.R <out dir>/baseline.csv
Rscript run_suite.R <base tree> <lib> 1 all <out csv>         # per arm
Rscript suite_inventory.R <import csv> <fill csv> <both csv> <out csv>
Rscript fixture_arms.R <base tree> <out root> baseline=<lib> import=<lib> fill=<lib> both=<lib>
Rscript fixture_report.R <out root> <out csv>
Rscript platform_equal.R cases <windows dir> <ubuntu dir>
Rscript platform_equal.R fixtures <windows root> <ubuntu root>
```

### The registered cases

Sixteen cases, built from doubles written in `run_cases.R`, on three lanes
where a lane applies: `df` (`ledgr_snapshot_from_df()` without facts),
`facts` (with declared sessions) and `direct` (rows appended to
`snapshot_bars` and sealed). The sine and cosine in the book's prices gave
the same doubles on both platforms; the equality below is the check.

| Case | What it is |
| --- | --- |
| `book`, `book_zero_cost`, `book_costed` | Six instruments on 36 sessions with long decimals; a weighted rebalance every third pulse; at zero cost, and under a 10 bps spread, a fixed fee of 1 and 5 bps of notional. |
| `fixed_quantity`, `fixed_quantity_costed` | Raw targets, so quantities do not depend on cash: the spread and fee witness. |
| `tiny_4e-09`, `tiny_1.4e-08` and their `_buy` runs | A positive price below and above the old rounding step, as import input, as a sealed next open and as a mark. |
| `long_decimal` | 1.000000001, 1.000000009, 1.000000001, 1.000000005. |
| `hidden_bounds_violation` (and under quarantine) | high below close by 3e-9: a raw bounds violation that the round to eight decimals turns into 1 == 1. |
| `zero_volume`, `non_positive` | Positive prices with zero volume; a zero low. |
| `csv_text` | The same long decimals and tiny prices as CSV text, with the parser's own doubles recorded beside what was stored. |

### Results

The same numbers on Windows and on Ubuntu
([Windows](records/cases/comparison_windows.txt),
[Ubuntu](records/cases/comparison_ubuntu.txt)); `platform_equal.R` finds
the four arms' records equal cell for cell across the platforms (25,971,
26,126, 26,005 and 26,228 cells) and all 48 fixture files byte-equal.

| Pair | Cells | Differing | On one side only | Stored bars or roots changed |
| --- | ---: | ---: | ---: | ---: |
| baseline, twice | 25,971 | 0 | 0 | 0 |
| baseline against fill | 26,007 | 1,725 | 38 | 0 |
| import against both | 26,234 | 2,547 | 114 | 0 |
| baseline against import | 26,138 | 3,308 | 179 | 2,301 |
| baseline against both | 26,242 | 5,123 | 285 | 2,301 |

**The fill-round relation** (decision (13)), on the two pairs with equal
stored prices: 408 ledger events each, every one with equal side and
quantity. The booked price changes on 276 (baseline against fill) and on
all 408 (import against both). No fee differs. Every old price is the
eight-decimal round of the new one. No quantity differs.

**What each arm stored against its raw input doubles.** With the import
round (baseline, fill): every stored open, high, low and close on the two
import lanes is the eight-decimal round of its input (1,112 and 1,120
cells; the round changes the value on 1,084 and 1,080 of them). Without it
(import, both): every stored price equals its input bit for bit (1,136 and
1,168 cells; more cells because more rows are admitted). Direct seal stores
its input in every arm. Volume keeps its eight-decimal round on the import
lanes in every arm. No stored cell is neither.

**Outcomes that change.**

| Case | Lane | Baseline | Exact import | Exact fill |
| --- | --- | --- | --- | --- |
| `tiny_4e-09` | df | refused, `ledgr_ohlc_non_positive` | admitted | as baseline |
| `tiny_4e-09` | facts | refused, `ledgr_availability_validation_failed`; under quarantine 4 rows quarantined | admitted; none quarantined | as baseline |
| `tiny_4e-09_buy` | direct (next open 4e-9) | run completes, `no_fill` | as baseline | filled at 4e-9 |
| `tiny_1.4e-08` | df, facts | stored 1e-8 | stored 1.4e-8 | as baseline |
| `tiny_1.4e-08_buy` | direct | filled at 1e-8 | as baseline | filled at 1.4e-8 |
| `hidden_bounds_violation` | df | admitted | refused, `ledgr_invalid_args` | as baseline |
| `hidden_bounds_violation` | facts | refused (its bounds check already reads the raw values) | unchanged | unchanged |
| `csv_text` | csv | refused, `ledgr_ohlc_non_positive` | admitted; stored doubles equal the parser's | as baseline |
| `zero_volume`, `non_positive` | all | valid; refused | unchanged | unchanged |

Fees on `book_costed` do change between baseline and import: the imported
opens differ, so the notional differs. That is the import effect of
decision (13), not a change of the fee arithmetic; with equal stored opens
(the two pairs above) no fee moves.

### The comparison can fail

`check_selftest.R` on the base record: one flipped price bit in a ledger
event, one quantity in a fill, one key of a ledger event and one stored bar
bit are each reported by the cell comparison; one flipped fee bit and one
price that is not the round are each reported by the fill-round relation;
an unchanged copy reports nothing.

### Inventory: what will change, and who owns it

The whole suite (77 files) was run with the internal debug checks on
against each arm on Windows: baseline 8,310 expectations and no failure;
import 24 failures and 2 errors; fill 24 failures; both 41 failures and 2
errors. [records/suite/inventory.csv](records/suite/inventory.csv) lists
them by test block. They fall in ten blocks of six files and nowhere else.

| File | Test block (lines) | import | fill | both | Kind | Owner |
| --- | --- | ---: | ---: | ---: | --- | --- |
| `test-snapshot-bar-validation.R` | no non-positive price becomes a mark (86, 87) | 2 | 0 | 2 | states the round: a 4e-9 low is refused | LDG-3346 |
| `test-snapshot-bar-validation.R` | the adapters store prices rounded to eight decimals (177, 184) | 2 | 0 | 2 | states the round | LDG-3346 |
| `test-fold-accounting.R` | a costed run publishes the fills, ledger and equity the pin recorded (152, 154, 156) | 12 | 12 | 12 | fixtures `fold-accounting/costed-run-*.csv` | LDG-3346, then LDG-3347 |
| `test-fold-core.R` | the tight-cash run publishes the ledger, equity and diagnostics (57, 61, 68) | 4 | 0 | 7 | fixtures `fold-carrier/tight-cash-*.csv` | LDG-3346, then LDG-3347 |
| `test-strategy-outputs.R` | the sizing-notice run publishes the sizing rows, fills, ledger and equity (565, 574, 583, 588) | 3 | 0 | 8 | fixtures `strategy-outputs/sizing-*.csv` | LDG-3346, then LDG-3347 |
| `test-target-risk-transformation.R` | a public run records the pin's pre-risk and post-risk decisions (12) | 3 | 3 | 3 | fixture `risk/risk-decisions.csv` | LDG-3346, then LDG-3347 |
| `test-fold-accounting.R` | a cost chain resolves each fill's price and fee (223) | 0 | 5 | 5 | fixture `fold-accounting/cost-resolution.csv` | LDG-3347 |
| `test-fold-accounting.R` | a notional fee is charged ... before the price is rounded (236) | 0 | 1 | 1 | states the round; passes `price_round_digits` | LDG-3347 |
| `test-fold-accounting.R` | a next-open fill takes its own instrument's next open (267, 269) | 0 | 2 | 2 | states the round | LDG-3347 |
| `test-cost-model-identity-and-arithmetic.R` | saved candidates, promotion and direct runs preserve cost identity and arithmetic (47) | 0 | 1 | 1 | a literal rounded price, 10.01 | LDG-3347 |

Also owned by LDG-3347, because the change is in its scope and no arm
shows it: `test-affordability-and-reason-codes.R` (lines 10, 27, 41 pass
`price_round_digits = 16`; they pass on every arm and change only with the
argument's removal), and the identity and format pins of identity rule 6:
`test-execution-and-feature-identity.R`, `test-persistence-current-format.R`,
`test-json-durable-bytes.R`, `test-verification-store-and-codebase-gates.R`,
`R/identity-reference.R` with its help page, and `R/config-hash.R` and
`R/config-validate.R` where the rule is named. Listing a consumer does not
claim that its values change.

Inspected and unchanged on every arm, so outside the change: the restart
records of `test-strategy-reproducibility.R`, the lot streams, every
refusal record, and every test that states an accounting or sizing
identity (cash is opening cash plus booked deltas; a buy pays notional
plus fee; the weight cap is cap times equity over mark). Only comparisons
with frozen values and tests that state the eight-decimal round fail.

A test or record outside this inventory that later changes stops its
ticket.

### The fixtures and their attribution

`fixture_arm.R` runs the scenario each test runs
(`tests/testthat/helper-workloads.R`), takes the rows and columns the test
compares and writes them in the fixture's text form. On the baseline arm
it reproduces all twelve affected fixture files byte for byte, which is
the proof that scenario, projection and text form are the fixtures' own;
the script stops otherwise. The `import` and `both` arms' tables are in
[records/fixtures/](records/fixtures/); they are produced from the base
commit by the scratch substitutions, before any product edit, and are the
source of the replacement values. The final candidate is compared with
them and is not recorded as its own expectation.

Cells that differ from the existing fixture
([records/fixtures/report.csv](records/fixtures/report.csv)):

| Fixture | Cells | import | fill | both |
| --- | ---: | ---: | ---: | ---: |
| `fold-accounting/costed-run-fills.csv` | 405 | 120 | 144 | 156 |
| `fold-accounting/costed-run-ledger-events.csv` | 450 | 177 | 195 | 209 |
| `fold-accounting/costed-run-equity-curve.csv` | 120 | 81 | 80 | 81 |
| `fold-accounting/cost-resolution.csv` | 272 | 0 | 12 | 12 |
| `fold-carrier/tight-cash-ledger-events.csv` | 50 | 0 | 0 | 10 |
| `fold-carrier/tight-cash-equity-curve.csv` | 40 | 16 | 0 | 24 |
| `fold-carrier/tight-cash-diagnostics.csv` | 550 | 39 | 0 | 48 |
| `strategy-outputs/sizing-diagnostics.csv` | 288 | 19 | 0 | 22 |
| `strategy-outputs/sizing-fills.csv` | 27 | 0 | 0 | 4 |
| `strategy-outputs/sizing-ledger.csv` | 30 | 0 | 0 | 6 |
| `strategy-outputs/sizing-equity.csv` | 120 | 58 | 0 | 87 |
| `risk/risk-decisions.csv` | 630 | 146 | 140 | 146 |

Attribution, as decision (13) prescribes:

- **Import.** For the three scenarios the importer's raw input doubles
  were kept by a tracer: with the import round every stored price (360,
  120 and 360) is the eight-decimal round of its input and none equals
  it; without the round every stored price equals its input. The two
  zero-cost scenarios (tight cash, sizing notice) do not change at all
  under the fill arm alone, because their stored opens were already
  rounded; they change under `both` only because the opens now carry
  their long decimals.
- **Fill round, equal stored prices.** On every fixture that carries
  fills, between baseline and fill and between import and both: among
  fills with equal side and quantity (20 of 90 in the costed run, all 68
  resolver rows, all 10 tight-cash and all 6 sizing-notice rows) no fee
  differs and every old price is the eight-decimal round of the new one.
- **Later quantities.** In the costed run 70 of 90 compared fills differ
  in quantity. Its quantities are fractional because the 25 percent
  weight cap sizes them as cap times equity over mark, so they follow
  cash. [The cash trace](records/fixtures/cash_trace.csv): the first
  differing quantity is the fill of 2021-01-08 in both pairs, and booked
  cash already differs on 2021-01-07, after the first three fills, whose
  quantities are equal and whose prices follow the relation. In the other
  two scenarios no quantity differs.
- **Unaffected.** Every cell not listed is equal, and the suite's
  identity tests pass on every arm.

No private row, value or path is in a committed file: every case is
synthetic and every path in the committed records is relative.

## LDG-3346: exact import

**Product.** `R/snapshot_adapters.R`: the four price rounds are gone, the
volume round stays, and the bounds check now reads the values as given.
`R/availability-ingest.R`: positivity is tested on the values as given and
the accepted prices are stored as given; the volume round stays. Nothing
else on either lane changed.

**The candidate is the exact-import arm.** The candidate, installed from
the tree, run through `run_cases.R` and compared with the scratch `import`
arm of LDG-3345 (`check_cases.R ... equal`): 26,126 cells, none differing,
on Windows and on Ubuntu. Its differences from the base are therefore that
arm's, listed above, and no other. Short-decimal prices keep their bits
and root: the `zero_volume` case (2.5) has the same root on both lanes in
every arm.

**Tests.** `tests/testthat/test-snapshot-bar-validation.R`, the two blocks
of the inventory, rewritten to the exact rule in place:

- a positive 4e-9 low is admitted and stored as given on both lanes; zero
  and negative prices are refused or quarantined as before;
- prices are stored as given and only volume is rounded; prices differing
  past the eighth decimal give different roots; both lanes and a direct
  append store equal prices for equal doubles; a high below its close by
  3e-9 is refused on both lanes.

On the base build the rewritten file has 5 failures and 1 error; on the
candidate none (354 expectations on both platforms).

**Fixtures.** Eight files take the exact-import arm's cells, copied from
[records/fixtures/import/](records/fixtures/import/), after each folder's
`PROVENANCE.md` was given its section (authority, transformation, inputs,
command, digests, changed-cell counts): the costed run's fills, ledger
events and equity curve; the tight-cash equity curve and diagnostics; the
sizing-notice diagnostics and equity; the risk decisions. The other four
inventoried files do not change under this arm. `fixture_arm.R` on the
candidate, labelled as a baseline, reproduces the installed fixtures byte
for byte.

**Suite.** The whole suite with debug on against the candidate on
Windows: 77 files, 8,314 expectations, no failure. No test or fixture
outside the inventory changed.

**Contract.** `contract-snapshot-bar-validation`: positivity and bounds are
tested on the values as given, which are the values stored; prices are
stored as given with or without facts; volume is rounded to eight
decimals; both lanes agree with a direct append.
