# Cut 44: exact prices and quantity steps, evidence record

Role: evidence for Cut 44 (macro WS10, precision). The cut, its decisions
and its tickets are in
[tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml);
this folder holds the tools and the records they produced. Nothing here is
a speed claim.

## State

Workstream 73 (exact prices): LDG-3345, LDG-3346 and LDG-3347 are recorded
below. Its close review returned CHANGES_REQUIRED twice, with no product
defect either time: round 1 on the attribution of the costed run's
quantities, a lost identity fault and a count; round 2 on gaps in the
trace that round 1's correction added. Round 3 returned PASS_AFTER_PATCHES
with two low wording findings; the maintainer accepted the review on
2026-12-18 and had them applied, and workstream 73 is complete. The three
rounds are the three sections before workstream 74's. Workstream 74
(quantity steps): LDG-3348 to LDG-3353 are recorded below, with the
private Sharadar count (decision (16)), the private crypto replay, the
timing record and the six rounds of its close review (round 6 PASS). The
maintainer accepted workstream 74, the installed contract text and the
close of Cut 44 on 2026-12-19.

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
| `identity_probe.R`, `identity_compare.R` | The identities of one fixed scenario under one build, and two builds side by side. |
| `suite_counts_compare.R` | The number of expectations per test block in two suite runs. |
| `store_refusal_probe.R` | A store written by one build, opened by another. |
| `quantity_trace.R`, `quantity_trace_arms.R` | The costed run of one arm recomputed link by link from its stored prices; the four arms and the planted faults. |
| `plant_identity_coercion.R` | Plants a coerced identity rule in memory and runs one test file against it. |
| `sizing_oracle.py` | Workstream 74: the fractional sizing rules in exact rational arithmetic, with their case tables. |
| `sizing_candidates.R`, `sizing_check.R`, `sizing_demo.R`, `sizing_freeze.R` | The rule and four planted faults in plain R; the comparison with the oracle; the demonstration; the selection of the frozen table. |
| `control_cases.R` | The same-snapshot control: whole-unit runs through both sizing verbs, recorded in full. |
| `dir_equal.R` | Two directories hold the same files. |
| `files_equal.R` | Files equal a reference file, byte for byte. |
| `step_policy_probe.R` | The quantity-step declaration, its stored form, its identities, carriers, strict reader, refusals and disclosure, as named checks. |
| `lifecycle_probe.R` | Fractional sizing through runs, inspection, sweeps with workers, save/open, promotion, reopen, walk-forward and the compiled path, as named checks. |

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
`fx-win-3`, `fx-ubuntu-3`, `qtrace-win-2`, `qtrace-ubuntu-2`; the fixture
sets were written again after the close review's round 1 to add each arm's
stored costed-run prices, and their twelve fixture files are byte-equal to
the first sets). Their sha256 and sizes are in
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
Rscript quantity_trace_arms.R <out root> <new out dir>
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
  cash. Their attribution is the quantity trace below (added after the
  close review's round 1, which found that the first version of this
  record only showed that cash differed before the first quantity did;
  that chronology is kept in
  [records/fixtures/cash_trace.csv](records/fixtures/cash_trace.csv) as
  context and explains nothing by itself). In the other two scenarios no
  quantity differs, and `fixture_report.R` now fails if one does.
- **Unaffected.** Every cell not listed is equal, and the suite's
  identity tests pass on every arm.

### The quantity trace of the costed run

`quantity_trace.R` takes one arm's costed-run fixture tables (ledger
events, fills, equity curve, risk decisions) and that arm's stored opens
and closes. It first requires that the tables hold exactly the scenario's
rows, and then recomputes the run link by link in the product's own
operation order, written out at the top of the script with the product
function behind each line. Every column of the four tables is covered.

| Rows | What must be there, and nothing else |
| --- | --- |
| equity curve | one row per pulse of the scenario's 30-pulse clock, in order |
| risk decisions | one row per pulse and instrument, stage `decision`, diagnostic sequence strictly rising with the pulses |
| ledger events | event sequence 1, 2, ... without a gap, every event a `FILL` on the clock, every event asked for by a decision and every asked-for fill present |
| fills | per ledger event its legs and no other row (a buy one `OPEN` leg, a sale one `CLOSE` leg), no event and action twice, each leg with its event's time, instrument, side and price |

| Link | What must hold, bit for bit |
| --- | --- |
| positions value, equity | sum of held position times stored close; equity is cash plus positions value |
| sized target | on a rebalance pulse `floor(((w * 0.9) * equity) * 1 / close)`, otherwise the position held |
| capped target | `sign * pmin(abs(target), (0.25 * equity) / close)` |
| fill presence and quantity | a fill exists exactly where the capped target differs from the position by more than `sqrt(.Machine$double.eps)`; its quantity is that difference, its side its sign, its time the next pulse; no ledger event is left unexplained |
| price | the next stored open times `1 + 10/20000` (buy) or `1 - 10/20000` (sell); booked rounded to eight decimals in the baseline and import arms, as it is in the fill and both arms |
| fee | `(0 + 1) + abs(quantity * price) * 5 / 10000`, on the price before any rounding |
| cash and position deltas | the publication formula on the booked price |
| position before, cash path | the position each decision records is the running sum of position deltas; cash is the pulse's cash deltas added one after the other in event order |
| lots, realized P&L, leg fee | a buy appends a lot at its booked price; a sale consumes lots first in, first out; realized P&L is `((booked - lot price) * 1) * take` added lot after lot, with the product's dust rule; the leg's quantity is the quantity closed or opened and its fee the product's leg split |

958 checks per arm (45 ledger events, 45 fill rows, 90 decisions, 30 equity
rows). All hold in each of the four arms, on Windows and on Ubuntu
([Windows](records/quantity_trace/summary_windows.csv),
[Ubuntu](records/quantity_trace/summary_ubuntu.csv)), on the committed
`import` and `both` tables, and on the installed fixtures as the candidate
produces them ([trace](records/quantity_trace/trace_candidate.csv)).

Every economic value in the costed run's four fixture tables is this
fixed arithmetic applied to the arm's stored prices, with one switch:
whether the booked price is rounded. Row metadata is checked against
the scenario's structure; unaffected metadata, including the diagnostic
sequence, is also compared exactly across arms by `quantity_trace_arms.R`.
(The first version of this section
said "every published number" while the trace left realized P&L, the
fills' times and actions, the event type, the stage and the row sets
unchecked; round 2 of the close review found that, and the trace now
covers them.) The stored prices are the inputs or their eight-decimal
rounds (shown above). A quantity, fee, cash or realized P&L value that
differs between two arms therefore differs because a stored price or that
switch does, through sizing, the cap, the cost steps, the publication
formula and the lot book, all unchanged. That is the attribution of all 70
differing quantities, of every fee and cash value that follows them, and
of the realized P&L that changes in 29 of 45 fill rows. The fields no
price can move (which rows exist, their times, instruments, sides, stages
and actions) are equal in the four arms. The run has no affordability
rejection: every wanted fill is present, which the presence link checks
(the reviewer of round 2 applied the planner's cash scan to the explained
deltas and found every candidate affordable, with a lowest virtual cash of
about 1,353); a rejected fill would fail the presence link and would need
the affordability scan added to the trace.

The trace can fail (`quantity_trace_arms.R`, 23 runs, each ending as
required): the baseline arm read as unrounded and the both arm read as
rounded each fail 90 checks. Planted in copies of the both arm and each
rejected: 1000 added to the last ledger quantity (round 1's fault); one
fee, one post-risk target, one cash value, one stored close and one
realized P&L each moved by one unit in the last place; 1000 added to the
last fill's realized P&L; the last fill row removed; a second last fill
row with the same event and quantity 1000; the last fill's time moved to
2040; the last fill's action turned; a second last decision with target
1000; the last ledger event's type turned to `CASHFLOW`; the last
decision's stage turned to `sizing` (round 2's faults); one equity row
removed; one diagnostic sequence repeated.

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

**Expectation counts.** Block by block against the base run
(`suite_counts_compare.R`): 631 blocks on both sides; only the two
rewritten blocks differ (13 to 12 and 3 to 8 expectations), 8,310 to 8,314
in all. No other block lost or gained a check.

## LDG-3347: exact fill price and identity rule 7

**Product.** `R/cost-model.R`: the final round of the resolved price is
gone, and with it the `price_round_digits` argument of
`ledgr_cost_resolver_from_model()`, `ledgr_cost_resolver_from_plan_json()`
and `ledgr_cost_model_resolve()`; the two callers (`R/backtest-runner.R`,
`R/sweep.R`) never passed it. `R/config-hash.R`: identity rule 7. The rule
is one constant; config validation, run registration, saved sweeps,
walk-forward sessions and the store fingerprint read it. Its help text
(`R/identity-reference.R`, `man/ledgr_identity_fields.Rd`) says what rule 7
means.

**No price round is left.** Every `round(` under `R/` after the change,
read in place: volume on the two import lanes (kept by decision (6)); the
instrument-field number encoder of the snapshot hash (kept, out of scope);
two simulators that round generated volume; a timestamp check; display
values in `metric-context.R` and `valuation-summary.R`. None touches an
open, high, low, close, fill price or cash amount. `price_round_digits`
does not occur under `R/`, `tests/`, `tools/`, `vignettes/`, `man/` or
`src/`; `src/` contains no rounding.

**The candidate is the combined arm.** The candidate's records equal the
scratch `both` arm of LDG-3345 cell for cell, on Windows and on Ubuntu
(26,228 cells, none differing). So, against the base: a sealed next open
of 4e-9 fills at 4e-9 and one of 1.4e-8 at 1.4e-8; at zero cost the booked
price is the stored open bit for bit; under spread it is the transformed
price; and the fill-round relation of LDG-3345 (no fee differs among fills
with equal stored open, side and quantity; every old price is the
eight-decimal round of the new one) is the candidate's relation to the
exact-import build. Price validity and its reasons, affordability and its
tolerance, event order and lot ownership: every case and every suite test
that states them is unchanged and passes.

**Identity** ([records/identity/compare.csv](records/identity/compare.csv)).
One fixed scenario with whole-number prices and zero cost, so that both
builds execute the same economics (final equity 1004 on both), on the base
build and on the candidate; the base twice gives equal values throughout.

| Identity | Base against candidate |
| --- | --- |
| `identity_rule_version`, in the constant and in a run's config | 6, then 7 |
| store fingerprint | differs |
| a run's `config_hash` | differs |
| walk-forward `session_id` and its test run's `config_hash` | differ |
| walk-forward `candidate_key` | equal |
| a saved sweep candidate's reproduction key, and each of its thirteen parts | equal |
| a walk-forward candidate's reproduction key | differs, in its `source_sweep` part only (the session's ID); the other twelve parts are equal |
| snapshot hash | equal (rule 5 untouched) |

That is decision (5)'s disposition, shown on the code. Store schema 129 and
saved-sweep schema 7 are unchanged. A rule-6 run config, saved sweep and
walk-forward session each refuse with their existing classed condition
(`ledgr_invalid_config` under `ledgr_invalid_run`,
`ledgr_sweep_schema_incompatible`, `ledgr_walk_forward_invalid_session`),
stated in `test-execution-and-feature-identity.R`; a store whose
fingerprint names another identity rule refuses through the store gate
(`test-persistence-current-format.R`). And directly
(`store_refusal_probe.R`): a store with one sealed snapshot and one run,
written by the base build, is refused by the candidate at the snapshot
opener with `ledgr_store_rebuild_required` (under `ledgr_invalid_store`);
the base build opens the same store and its run.

**Tests.** Rewritten in place, each in its existing topic file:

- `test-fold-accounting.R`: the fee is charged on the spread-adjusted
  price and that price is booked as it is, on a buy and on a sell; the
  booked price keeps its decimals past the eighth; without a price step the
  open itself is booked (4e-9, 1.4e-8). The next-open block expects the
  unrounded product.
- `test-cost-model-identity-and-arithmetic.R`: the literal 10.01 becomes
  the open times one plus half the spread.
- `test-affordability-and-reason-codes.R`: the three resolver calls drop
  `price_round_digits = 16`; their inputs and expectations are unchanged.
- `test-execution-and-feature-identity.R`,
  `test-persistence-current-format.R`, `test-json-durable-bytes.R`: the
  current rule's literals and messages move from 6 to 7, and the older rule
  planted as a fault moves from 5 to 6, so the tests state that a rule-6
  record refuses. Every planted fault, every refusal class and every
  message check is kept.

Against the build before this ticket the four economic and identity files
have 32 failures and 2 errors; against the candidate none.

**Fixtures.** All twelve files take the `both` arm's cells, copied from
[records/fixtures/both/](records/fixtures/both/), after each folder's
`PROVENANCE.md` section was rewritten for that arm. `fixture_arm.R` on the
candidate reproduces the installed fixtures byte for byte. No test or
fixture outside the inventory changed. One identity message literal
(`"identity rule 5"` in the saved-sweep refusal) was missed by the first
edit and found by the first topic run; it is inside the inventoried file.

**A mistake corrected before the commit.** The first rewrite of the fee
block added a chain with the fee step before the spread, to show that step
order matters. ledgr refuses that chain (`ledgr_invalid_cost_chain_order`:
a price transform may not follow a fee), so the case is not a valid input;
it was replaced by the sell side of the same chain, and the contract
sentence keeps its existing wording that price transforms come first.

**Final verification**, on the commit of this ticket's code (`aa2b7902`),
Windows R 4.6.1, duckdb 2.0.1, a library installed from a copy of the tree:

- whole suite with debug on: 77 files, 8,318 expectations, none failed;
- whole suite with debug off: 77 files, 8,318 expectations, none failed;
- expectation counts against the LDG-3346 run: 631 blocks on both sides;
  only the rewritten fee block differs (2 to 6 expectations) and one block
  is renamed;
- `tools/debug-comparison.R`: identical on 12 workloads and 57 outputs;
- blocking lint: 229 files, no finding;
- package build status 0 and `R CMD check --no-manual --no-build-vignettes`
  Status: OK.

On Ubuntu (R 4.6.0, duckdb 2.0.1) the eleven affected test files: 1,711
expectations, 4 failures, all in two blocks that need a second collation
locale (`test-json-durable-bytes.R`, three expectations, and
`test-verification-store-and-codebase-gates.R`, one). The same four fail on
the unchanged base build in that environment, which has only the C locale;
they do not come from this change.

**Contract and NEWS.** `contract-execution-cost-model`: the booked price is
the stored next open when no step transforms it and the final transformed
price otherwise; nothing rounds a price or a cash amount.
`contract-execution-identity`: rule 7, what it means, which identities
change with it and which do not. `NEWS.md`: exact prices on import and at
the fill, rule 7 and the rebuild of older stores; no speed claim.

**Not run.** The private count on the full production Sharadar projection
(decision (16)). It needs the private lake and the maintainer's word; it
stays owed before the format and data freeze.

## Close review of workstream 73, round 1

[ws73_close_review.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws73_close_review.md)
(independent clean-context Codex session, Type 1, at `af9bb9a9`):
CHANGES_REQUIRED, three findings, no product defect and no Type 2 concern.
No file under `R/` or `src/` changes with the corrections.

**F1 (high): later quantity differences were counted, not attributed.**
True. `fixture_report.R` only showed that cash differed before the first
quantity did, and the reviewer added 1000 to a ledger quantity without the
report failing. Corrected with `quantity_trace.R` (section "The quantity
trace of the costed run" above): the whole costed run recomputed link by
link from the stored prices in each arm, at that point 719 links, all
holding bit for bit in the four arms on both platforms and on the
installed fixtures; the reviewer's planted quantity and four other planted
faults were rejected. Round 2 found this trace incomplete (next section).
`fixture_report.R` no longer names a check it did not have, calls its
chronology context, and fails on a differing quantity outside the costed
run. The fixture `PROVENANCE.md` sections and this record say what the
attribution now is.

**F2 (medium): the identity tests lost the "current number, wrong type"
fault.** True. After the rule moved to 7, the planted double `6` and
string `"6"` were wrong in value as well as in type, so a coercing
comparison would still have been refused for the wrong reason. The two
loops now also plant the double `7` and the string `"7"`
(`test-execution-and-feature-identity.R`) and the string `"7"`
(`test-persistence-current-format.R`), keeping every earlier value.
`plant_identity_coercion.R` replaces the exact comparison in
`config_hash_payload()` with a coercing one, in memory: against the tests
as reviewed all 148 expectations still pass (the fault is not detected);
against the corrected tests 2 of 150 fail. On the unfaulted candidate the
two files pass (150 and 191 expectations).

**F3 (low): the ticket said eleven fixture files change under the import
arm.** It is eight; LDG-3345's evidence is corrected.

**The reviewer's note on workstream 74.** The frozen cases record fills,
ledger, equity and selected execution diagnostics, not the config hash,
the targets and all diagnostics that LDG-3349 and LDG-3350 compare on the
same exact-price snapshot. Those are to be recorded from this workstream's
installed build (`cand-3347-b`, kept) in current-format stores before any
sizing code changes. That record is to be taken at the start of
workstream 74, with LDG-3348, which edits no product file; it is not done
here.

**Verification after the corrections of round 1**, on the tree of `4ca1710e` against
the same installed candidate (no file under `R/` or `src/` changed, so the
library, the package check and the debug comparison above stand): the
whole suite with debug on and with debug off, 77 files and 8,322
expectations each, none failed; block by block against the run before the
corrections only the two corrected identity blocks differ (9 to 11 and 7
to 9 expectations); the blocking lint on 229 files without a finding.

## Close review of workstream 73, round 2

[ws73_close_review_round2.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws73_close_review_round2.md)
(independent clean-context Codex session, not round 1's author, focused
Type 1, at `cf625d2f`): CHANGES_REQUIRED. F2 and F3 resolved; F1 partly
resolved; three new findings, all in the trace added after round 1, no
product defect and no Type 2 concern. No product source, test R file or
fixture CSV changes with these corrections; the four fixture
`PROVENANCE.md` files are updated.

**R2-1 (high): changed realized P&L was outside the attribution.** True.
The trace compared quantity, price, fee, side and instrument of the fills
table and never its `realized_pnl`, which changes in 29 of 45 rows between
arms with equal stored prices; the reviewer added 1000 to one value and
the trace passed, so "every published number" did not follow. The trace
now keeps the lot book the product keeps (a buy appends a lot at its
booked price, a sale consumes lots first in, first out, with the product's
dust rule) and requires every leg's quantity, fee and realized P&L bit for
bit.

**R2-2 (medium): a passing trace did not establish that the tables
correspond.** True. The trace took its clock from the table it checked,
used the first decision per instrument, dropped repeated fill events and
matched fills to the ledger in one direction; a removed fill row, an added
fill row, a mistimed fill, an added decision, a wrong event type and a
wrong stage each passed. The trace now requires the scenario's own clock,
exactly one decision per pulse and instrument with stage `decision` and a
rising sequence, a gapless ledger of `FILL` events on the clock, and the
fills table to be exactly the legs of the ledger events with their times,
instruments, sides, prices and actions; and `quantity_trace_arms.R`
requires the fields no price can move to be equal in the four arms.

**R2-3 (low): the ticket said each arm read in the wrong rounding mode
fails.** Two arms were run that way; the ticket now says so.

**Result.** 958 checks per arm, all holding in the four arms on Windows
and Ubuntu, on the committed `import` and `both` tables and on the
installed fixtures. `quantity_trace_arms.R`: 23 runs, each ending as
required, among them every fault the two reviews planted. The records
under `records/quantity_trace/` and the digests are replaced.

This was the second correction round on this workstream. A third goes to
the maintainer.

## Close review of workstream 73, round 3

[ws73_close_review_round3.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws73_close_review_round3.md)
(independent clean-context Codex session, not the author of rounds 1 or 2,
focused Type 1, at `b323da2b`): PASS_AFTER_PATCHES. F1, R2-1, R2-2 and
R2-3 are resolved; no product defect, no remaining executable attribution
gap and no Type 2 concern.

What it did: reran the trace on both fixture sets (958 checks per arm,
every demonstration run ending as required); replanted round 2's six
faults and six of its own (nonzero realized P&L on an OPEN leg, a fill's
instrument changed, a gap in the ledger sequence, a removed decision, a
changed positions value, a changed fills-table fee), each rejected; and
ran the installed candidate's own lot kernel and leg-fee split over every
explained ledger event in the four arms and the candidate, where all 225
published legs agree in action, quantity, fee and realized P&L.

Two low findings, with exact replacement text, neither blocking the
close. A third correction round on one workstream is the maintainer's to
dispose, so they were put to him unapplied. On 2026-12-18 he accepted the
review and had them applied; both are applied above as the report writes
them.

- **R3-1.** The round 2 section above and two ticket entries say nothing
  under `tests/` changed with those corrections. The four fixture
  `PROVENANCE.md` files did change (prose only; no test R file and no
  fixture CSV).
- **R3-2.** The trace section above says every cell of the four tables is
  the fixed arithmetic on stored prices. That holds for the economic
  values. The diagnostic sequence is checked for a strict rise within an
  arm and for exact equality across the four arms by
  `quantity_trace_arms.R`; it is not recomputed. The reviewer moved one
  sequence value: the single-arm trace passed and the four-arm run
  rejected it.

The reviews were run on briefs Claude drafted. The maintainer accepted the
close review on 2026-12-18 ("accepted, please tackle the next workstream
in the same way, codex reviews in the end"), and workstream 73 is
complete.

# Workstream 74: quantity steps

## LDG-3348: the arithmetic oracle, the frozen table and the control

No file under `R/` or `src/` changed with this ticket.

**The oracle.** `sizing_oracle.py` states the two fractional rules of
synthesis Section 3 in exact rational arithmetic: a double is its exact
rational value, and `fl()` rounds an exact rational to the nearest
binary64, ties to even, by integer arithmetic. Each division, addition,
subtraction and multiplication of Section 3 is one exact operation and one
`fl()`; the largest affordable step count is found by bisection on that
exact predicate. It was written from Section 3 before any sizing code
existed and is not a copy of an implementation.

| Table | Cases | What |
| --- | ---: | --- |
| `grid_cases.csv` | 39,022 | the largest grid value no higher than a quantity |
| `budget_cases.csv` | 20,980 | the weighted rule for digits 1 to 7 (20,942 cases, 682 of them range refusals), 35 whole-unit controls and 3 rows with an invalid digit count |
| `add_cases.csv` | 48,386 | the `add_value` rule on a held position, new with this ticket: zero and off-grid holdings up to 2^53 and 1e300, budgets at and beside the cost of the represented delta and of the nominal increment, underflow, the range bound, and the synthesis's witness (holding 1, price 1, budget 0.1, step 0.1: no add) |

The grid and budget generators are the numeric spike's, draw for draw,
and both tables are byte-equal to the tables that spike recorded: the
spike's counts are reproduced, by an oracle that states the cost
predicate differently (the spike compared exact costs with a midpoint;
this one rounds the exact cost and compares). The three tables are
byte-equal on Windows and Ubuntu (`dir_equal.R`).

**The rule in R and the planted faults.** `sizing_candidates.R` holds the
rule as the product is to compute it (a quotient guess, one repair step
each way, and a bounded bisection only for the elements that step does not
bracket) and four planted faults. `sizing_demo.R`, on both platforms
([Windows](records/sizing/demo_windows.csv),
[Ubuntu](records/sizing/demo_ubuntu.csv)):

| Rule | Full tables: weighted (20,942) | Full tables: add_value (48,384) | Frozen table (237 + 378) |
| --- | ---: | ---: | --- |
| exact | 0 differ | 0 differ | 0 differ |
| the quotient alone | 965 | 11,642 | 108 and 192 differ |
| the one-neighbour shortcut | 72 | 2,040 | 52 and 84 differ |
| no upper bound | 682 (refusals) | 227 (refusals) | 48 and 57 differ |
| nominal increment (add only) | 0 | 10,646 | 0 and 136 differ |

The 35 whole-unit rows equal `floor(A / P)` under every rule.

The spike reported other counts for its own planted faults (632 targets
over budget and 654 undersized for the quotient alone; 82 cases needing
the search). Those are properties of its prototype: its quotient-only
rule rebuilt the step count by multiplying the rounded quantity back,
which adds mismatches of its own near 2^52. Here the quotient alone is
over budget in 501 cases and undersized in 464, and the one-neighbour
shortcut fails 72, all with subnormal budgets. The case tables are the
same; only the planted rules differ.

**The frozen table.** `tests/testthat/fixtures/strategy-outputs/fractional-sizing-cases.csv`,
615 rows chosen by `sizing_freeze.R` without a random draw (see that
folder's `PROVENANCE.md`). The exact rule equals it; each of the four
planted faults differs on it. It adds no test file; LDG-3350's tests read
it.

**The same-snapshot control.** Round 1 of workstream 73's review asked
for it before any sizing code changes. `control_cases.R` runs both sizing
verbs in whole units (a weighted rebalance; `add_value`, weights and an
exit through `ledgr_target_adjust()`) on a six-instrument book with long
decimals, without and with facts, at zero cost and under the cost chain,
and records the config hash, the snapshot root, every diagnostic row with
its targets, fills, ledger and equity: 72,522 cells. Recorded from
workstream 73's installed build (`cand-3347-b`, the code of `aa2b7902`):
twice on Windows and once on Ubuntu, all three equal cell for cell. The
table stays outside the repository with its digest (`control_ws73` in
[records/digests.csv](records/digests.csv)). LDG-3349 and LDG-3350 run the
same script on their builds with the three whole-unit spellings.

## LDG-3349: the declaration, its stored form and its carriers

**What changed.** `ledgr_experiment(..., quantity_step = NULL)` takes a
numeric vector named by instrument ID, each value exactly one of the eight
admitted doubles (`R/quantity-step.R`). Steps of 1 and steps named for
snapshot instruments outside the experiment's universe have no effect and
are dropped, so equal effective steps give one experiment and a whole-unit
experiment carries no field. Any other value, type, name, repetition or
non-snapshot instrument refuses with `ledgr_invalid_quantity_step` (under
`ledgr_invalid_experiment`), naming the entry. A fractional policy is
stored at `config$sizing$quantity_step` as `rule_version`,
`instrument_ids` (ID byte order) and `digits`; the strict reader
`ledgr_quantity_step_policy()` refuses any other form with
`ledgr_invalid_quantity_step_policy` and repairs nothing. The binding
`ledgr_quantity_step_rule_version <- 1L` joins the store fingerprint; the
identity rule stays 7, and no table DDL changed (store schema 129, saved
sweep schema 7).

The policy travels through the run config, the sweep worker payload, the
sweep's `execution_assumptions` and every candidate's provenance (the two
existing JSON columns of a saved sweep, read strictly and required to
agree on open), retained-attribute copying, promotion (the candidate's
recorded policy replaces the experiment's before `ledgr_run()`, as its
cost model does), the walk-forward base config, the train and test
candidate identity payloads, and the linked-run candidate reconstruction.
It is bound by name in the walk-forward candidate payload and the
candidate reproduction key, and absent from both for whole units. The run
digit vector is prepared once per run on the run axis and reaches the
pulse context as the private field `.quantity_digits`, present only for a
fractional run and refused by strategy preflight like the other private
fields. Plans, experiment, sweep and candidate prints and the run summary
state "Quantity steps: whole units (default)." or the fractional IDs and
decimal steps with "Unlisted instruments: whole units.". Until LDG-3350,
a fractional policy refuses before anything executes with
`ledgr_quantity_step_not_executable` at `ledgr_run()`, `ledgr_sweep()`,
`ledgr_walk_forward()`, promotion and experiment-derived
`ledgr_pulse_snapshot()`; it is never sized in whole units.

The one new per-candidate step is inside the existing loop of
`ledgr_sweep_validate_reconstructed_identity()` over saved candidates
(one strict read and one comparison per candidate, on open only). No loop
was added on a fold, ingest or hydration path.

**Checks.** `step_policy_probe.R` on the final build, 212 named checks,
0 failed on Windows and on Ubuntu: 25 refused declarations by entry; the
whole-unit spellings (omitted, `NULL`, all ones, a listed 1, integer
ones) give byte-equal config JSON and one `config_hash`; the stored
member is the cut's canonical JSON; `config_hash`, the walk-forward
experiment hash, `session_id`, the train and test `candidate_key` and
execution seed, and the reproduction key differ for each effective
policy, computed from constructed payloads without execution, and a
whole-unit key equals the key without the argument; 21 malformed
policies refuse at the policy reader, config validation, the candidate
reader, promotion (before any run) and the walk-forward payload; a saved
sweep with a malformed, disagreeing or one-sided policy in either JSON
column refuses on open; the four execution entries refuse a fractional
and a malformed policy before writing anything; the disclosure lines;
the whole-unit pulse context has no step field.

**Whole-unit control.** `control_cases.R` with the argument omitted,
`NULL` and a step of 1 for every instrument, in a fresh current-format
store: each table is byte-equal to workstream 73's record on the same
platform (Windows sha256 `603ac2e2...`, Ubuntu `657b5a5e...`; 72,522
cells each).

**Identity and stores.** `identity_probe.R`: 36 of 37 identities equal
to workstream 73's candidate; only the store fingerprint differs
([records/identity/compare_3349.csv](records/identity/compare_3349.csv)).
`store_refusal_probe.R`: a store written by workstream 73's build refuses
on this build with `ledgr_store_rebuild_required`, and the reverse; each
build opens its own.

**Tests.** Extended, no new file: the declaration and its refusals in
`test-config-construction.R`; identity, canonical bytes and the strict
reader in `test-execution-and-feature-identity.R`; the disclosure lines
in `test-plan-and-result-disclosure.R`. The exact store-format binding
list in `test-verification-store-and-codebase-gates.R` gains the new
binding; it was the only failure of the whole suite on this build before
that (8,382 expectations, debug on and off alike). The temporary execution
refusal has no lasting test; LDG-3350 removes it.

## LDG-3350: fractional sizing

**What changed.** `ledgr_step_size()` (`R/quantity-step.R`) is the rule
of synthesis Section 3 as LDG-3348's prototype states it, line for line:
a quotient guess, one exact repair step each way, and a bisection over
[0, K + 1) only for the elements those steps do not bracket.
`ledgr_target_size()` reads the run's digits from the context once per
call; in each sizing branch the whole-unit arithmetic is unchanged, and the
instruments with a fractional step are re-sized by the kernel from the same
budget (the scaled weighted value, or `add_value`), with the scale computed
once as before. A request beyond 2^52 - 2 steps refuses the whole call with
`ledgr_quantity_step_out_of_range` (under `ledgr_invalid_strategy_result`),
naming the instrument; nothing is clamped and no note is written. A
step-one instrument gets no range check. Diagnostics keep their fields and
reasons: a collapsed held add keeps the holding as `sizing_rounded`, a
positive fractional add from zero that collapses is
`sizing_rounded_to_zero_addition` (as corrected in close review round 1:
the first build gave an add lost to quotient underflow `sizing_rounded`),
and a zero budget keeps `sizing_rounded`. Raw
targets are not touched. The temporary refusal of LDG-3349 and its class
`ledgr_quantity_step_not_executable` are removed.

**Shapes.** No loop over a growing collection was added on the fold path.
The bisection runs over the searched elements of one sizing call, at most 53
times; that is the cut's stated exception. Searched elements on the oracle
tables: 72 of 20,942 weighted and 7,741 of 48,384 add cases (52 and 99 of
the frozen table's 237 and 378). The tables are built around the hard
cases, so these counts say nothing about ordinary runs. Aligning the digits to a context's axis is one `match()` per call,
and only when that axis is not the run axis (marked runs).

**The rule against the oracle.** `sizing_check.R <oracle> product <library>`
on the installed build: 0 differences on 20,942 weighted and 48,384 add
cases and on the 35 whole-unit rows, and 0 on the frozen table, on Windows
and on Ubuntu against each platform's oracle tables.

**Lifecycle.** `lifecycle_probe.R`, 22 checks, 0 failed on Windows; 20, 0
failed on Ubuntu, where the two worker checks are reported as not run
(the optional package mirai is not installed there). A declared-session book with
BTC on 1e-5 steps, ETH on 0.001 and AAA whole, through both verbs under a
cost chain: targets on each grid; inspection gives the run's first-pulse
targets; one and two workers give equal sweeps whose candidates record the
policy; the sweep candidate equals the committed run; save and open keep
metrics and the key binds the policy; promotion of the reopened candidate
into experiments with the same declaration, with whole units and with
another declaration replays the candidate's steps and fills; a reopened
run keeps policy and fills; walk-forward test runs record the policy and
fill BTC on its grid, the candidate key binds it, session and candidate
keys differ from whole units, and a second call on the same session
reproduces its runs; on the bar-native copy the compiled spot-FIFO sweep
equals the R path on five summary columns (final equity, total return,
maximum drawdown, trade count, execution seed; the complete retained
comparison is close review round 1's), and declared sessions refuse it; a raw off-grid target
fills as given. The run's fills (36) are byte-equal on Windows and Ubuntu
(sha256 `35f26835...`).

`step_policy_probe.R ... installed`: 211 checks, 0 failed on both
platforms; the execution section now requires that run, sweep and
walk-forward execute a fractional policy, that a request beyond the range
refuses, and that promotion carries the candidate's policy either way.
Whole-unit control on this build, the three spellings: byte-equal to
workstream 73's record on each platform.

**Tests.** In `test-strategy-outputs.R`, no new file: the kernel against
the frozen table bit for bit; both verbs on a hand-built context with
hand arithmetic (mixed steps from one budget, adds from a holding and from
zero, the range refusal and the whole-unit instrument without one); and one
declared-session experiment through a run, a sweep, promotion and
inspection, with a raw off-grid target. On LDG-3349's build these fail
(5 failures and 2 errors in the three blocks).

**Verification.** Whole suite on the installed build: 8,407 expectations,
0 failed, with debug on and with debug off. `tools/debug-comparison.R`:
identical, 12 workloads and 57 outputs. Advisory lint: 230 files, 0
findings. Package build and `R CMD check --no-manual --no-build-vignettes`
of commit `93faefae` (with the LDG-3352 text): status OK.

## Workstream 74 close review, round 1

Codex, clean context, on `93faefae`
([report](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review.md)):
CHANGES_REQUIRED, with two product defects, an evidence gap and one small
shape finding; no design change. The timing record and the private replay
were outside the round. The corrections:

- **F1 (product defect).** A recorded `quantity_step` member that was
  present but null (`sizing = list(quantity_step = NULL)` in a config, or a
  JSON null in a candidate's provenance or a sweep's assumptions) passed the
  reader as whole units while changing the hash or key. Every reader of a
  recorded object now goes through `ledgr_quantity_step_recorded()`, which
  refuses a present null with `ledgr_invalid_quantity_step_policy` and reads
  with `[[` (no partial matching); the config validator refuses a `sizing`
  member without a policy.
- **F2 (product defect).** A positive fractional add from zero whose
  quotient underflows to zero (holding 0, price 1e300, add 1e-300) was
  reported `sizing_rounded`; it is now `sizing_rounded_to_zero_addition`, as
  decision (10) states, and counts in the summary's rounded-to-zero
  instructions. A zero budget keeps `sizing_rounded`. The contract sentence
  and this record's LDG-3350 sentence are corrected to say exactly that.
- **F3 (evidence).** New witnesses, each with an independent expectation:
  - `test-execution-and-target-semantics.R`: a kept and reserved off-grid
    holding, a sold leaver, a collapsed add keeping an off-grid holding, an
    add onto it, a zero weight selling it, an unpriced member capping the
    allocation, each on the step grid by hand arithmetic; a fractional
    holding bought on its step and written off at its terminal outcome.
  - `test-strategy-outputs.R`: the stored sizing rows field by field for an
    add lost to underflow, a collapsed held add and the summary count; a
    zero budget's reason; inspection's sizing evidence equal to the run's
    first-pulse rows, with no run written.
  - `test-compiled-accounting.R`: both verbs on fractional steps with a
    partial reduction, a full sale and re-entry, compiled spot-FIFO against
    the R path on the complete retained returns and closed trades.
  - `test-execution-and-feature-identity.R`: the present-null cases of F1.
  - `lifecycle_probe.R` (28 checks): the compiled comparison on complete
    retained returns and closed trades; two workers on retained values; a
    walk-forward candidate extracted and promoted; an interrupted run
    recovered under its run id equal to an uninterrupted one; one changed
    step changing the executed `config_hash`, the reopened reproduction
    key and the promoted `config_hash`, with the three whole-unit spellings
    giving one executed `config_hash`.
  - `step_policy_probe.R` (217 checks installed): present nulls in either
    or both saved JSON columns, a config and a candidate.
- **F4.** The scaled weighted budget is computed once and used for both the
  pre-floor evidence and the fractional budget.

On LDG-3350's build the F1 and F2 witnesses fail (5 failures); the other new
witnesses pass there and here, as they cover behaviour that was already
right. On the corrected build (`cand-r1-a`): the six affected topic files
814 expectations, 0 failed; `step_policy_probe.R` 217, 0 failed;
`lifecycle_probe.R` 28, 0 failed; `sizing_check.R` 0 differences; the
three whole-unit controls byte-equal to workstream 73's record; the whole
suite 8,457 expectations, 0 failed, with debug on and with debug off;
`tools/debug-comparison.R` identical (12 workloads, 57 outputs); advisory
lint 230 files, 0 findings.

## Workstream 74 close review, round 2

Codex, clean context, on `95b8803e`
([report](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review_round2.md)):
CHANGES_REQUIRED. F1, F2 and F4 closed; the timing record recomputed from
the raw files and valid. No product defect. Two findings, corrected:

- **R2-1 (evidence).** `test-strategy-outputs.R` gains a stored run of
  fractional weighted sizing checked field by field on two pulses (a
  rounded buy, a positive weight rounded to zero, a zero weight selling the
  holding, an unavailable row, a held position kept), with the summary's
  rounded-to-zero count and pooled coverage by hand arithmetic; the held
  add's row is checked in every field; the inspection case compares all
  seven evidence fields with the run's first pulse and the complete
  contents of the run, ledger, equity and diagnostic tables before and
  after inspection. The file: 303 expectations, 0 failed, on the final
  build.
- **R2-2 (record).** LDG-3352's evidence takes the reviewer's two
  replacement sentences: the timing record is recorded; the private replay
  and the final verification remain owed.

## LDG-3352: the timing record (decision (15))

Protocol `cut44-precision-1` of the shared harness
([protocol.md](../timing/protocols/cut44-precision-1/protocol.md)),
registered at `a524b541` before the first slot: four whole-unit cells (a
weighted rebalance and an `add_value` adjust on bars, a rebalance on
declared sessions, a three-candidate sweep) and one fractional cell, each
slot sealing its own synthetic snapshot outside the clock; eight
alternating fresh-process pairs per cell; High performance plan,
affinity 0xFFFF, debug off; the gate rule in
[timing/gates.R](timing/gates.R). The maintainer released the machine on
2026-12-18 ("machine is free after codex, run the timing window").

1. **A/A**, base `717a258e` against itself, attempt 1, complete, valid
   under the shared checker and with no foreign R process in any row or
   snapshot. Its noise put every whole-unit bound at the floor:
   `1 + max(0.03, 3 |r_AA - 1|)` = 1.03
   ([timing/bounds.csv](timing/bounds.csv), committed at `ebc2276e`
   before the gate window; the gate session's harness commit is
   `ebc2276e`).
2. **Gate**, base `717a258e` against the final candidate `eba9e92c`,
   attempt 1, 2026-12-18 20:30 to 20:44 UTC, complete and valid on the same
   terms. Every whole-unit cell passes:

| Cell | Base median (s) | Candidate median (s) | Ratio | Bound |
| --- | ---: | ---: | ---: | ---: |
| `run_rebalance_bars` | 2.598 | 2.594 | 0.999 | 1.03 |
| `run_adjust_bars` | 2.254 | 2.297 | 1.019 | 1.03 |
| `run_rebalance_sessions` | 2.038 | 2.052 | 1.007 | 1.03 |
| `sweep_rebalance_bars` | 3.297 | 3.280 | 0.995 | 1.03 |

The fractional cell, reported apart with no verdict and no claim: the base
sizes it in whole units and the candidate on its steps, so the two arms do
different work; medians 2.596 s and 2.720 s (ratio 1.048). Every cell and
both windows are in [timing/record.csv](timing/record.csv); the raw
attempt directories stay outside the repository (they name local library
paths). No retry was made. If a later review changes a file under `R/` or
`src/`, whether this record stands returns to the maintainer.

## Decision (16): exact import on the production Sharadar projection

Private run on the maintainer's word (2026-12-18, "sharadar is on"),
aggregates only; the script and outputs stay in the private research
checkout and data root. The full production projection of the private
adapter (the long window, 1994-08-11 to 2026-09-04): 5,502,835 bars over
1,174 instruments, 22,011,340 open, high, low and close values. Values
that `round(x, 8)` changes: **0** in each field. The projection sealed once
with the base build and once with the final candidate gives the **same
root**: exact import changes nothing stored on this lake, and its rebuild
after the freeze is not caused by this cut. (The private adoption record
names 5,503,853 bars for the same window; the 1,018-bar difference is the
build's, not this rule's.)

## LDG-3351: the private crypto replay

Private run on the maintainer's word (2026-12-18, "crypto replay is on"),
counts and a verdict only; the adapter, the cached CoinMarketCap records
and every output stay private. The adapter reads the readiness spike's
cached stage-1 and stage-2 records with no network call, keeps prices as
given (no re-quoting), and builds the snapshot through public constructors
only: 24/7 sessions, a top-100 membership lagged one day, lifetime facts.
The experiment declares one account of 10,000 USD, a 5 percent cash
cushion (`invest_fraction = 0.95`), a 10 bps notional fee and one quantity
step per coin (the largest admitted step worth at most one US cent at the
coin's first close in the window); it sizes only through
`ledgr_target_rebalance()` (equal weight on each month's first session,
leavers sold) and `ledgr_target_adjust()` (25 USD added to each held member
on the 15th).

| Count | Value |
| --- | ---: |
| Coins ever in the top 100 | 484 |
| Coins with bars | 455 |
| Ranked coins without any bar (left out of membership) | 29 |
| Bar rows / rows failing the OHLC checks | 748,494 / 0 |
| Coins whose series ends inside the window | 56 |
| Coins by step digits 0 to 6 | 82, 89, 121, 120, 28, 7, 8 |

**Verdict: NOT PASSED; the first failure returns to the maintainer.** On
the final candidate the run stops with `ledgr_lot_state_invariant`
("Disposition left live lots after reaching zero position") at a terminal
disposition: the disposition consumes exactly the held 614.8 units, and one
lot of 7.39e-13 units stays live. Earlier fractional fills had left the lot
book's running position and the sum of its lots about 64 ulps apart, more
than the lot book's dust tolerance (`.Machine$double.eps` times
`max(1, |quantity|, lot)`, about 1.4e-13 here). It is a lot-accounting
defect that fractional positions reach and whole units below 2^53 do not
(their sums are exact; see round 4 below); it matches defect D1 of the readiness
spike. The quantity-step arithmetic is not involved, and no range refusal
occurred. The same replay with every step set to 1 completes as a
comparison (not the cut's replay): 2,192 pulses, 12,090 fills (none
fractional), 32 cash rejections, 439 rows rounded to zero, pooled coverage
0.952, one terminal disposition, rereads equal after reopen. Nothing was
loosened to get past the failure.

Public functions the adapter needed: `ledgr_facts_sessions`,
`ledgr_facts_membership_snapshots`, `ledgr_facts_lifetime`, `ledgr_facts`,
`ledgr_snapshot_from_df`, `ledgr_snapshot_info`, `ledgr_snapshot_close`,
`ledgr_snapshot_open`, `ledgr_experiment`, `ledgr_opening`,
`ledgr_cost_notional_bps_fee`, `ledgr_universe_members`,
`ledgr_metric_crypto`, `ledgr_weight_equal`, `ledgr_target_rebalance`,
`ledgr_target_adjust`, `ledgr_strategy_result`, `ledgr_run`,
`ledgr_run_open`, `ledgr_results`, `ledgr_run_completion`,
`ledgr_corporate_action_summary`.

What the replay does not show: ranked coins without bars are missing
inputs, so its coverage is survivorship-bias-aware, not
survivorship-bias-free; one account and one cushion are not a capacity
result.

**After LDG-3353 (below), on the fixed candidate `5a091cae`: PASS.** The
same replay completes and rereads equal after reopen: 2,192 pulses, 14,493
sizing rows, 12,618 fills of which 10,827 fractional, no row rounded to
zero, 1 collapsed add, 7 unavailable rows, pooled coverage 0.9999, one
terminal disposition, no range refusal. The 1,865 cash rejections are the
strategy's: it adds 25 USD to each of about a hundred held members every
month on a 10,000 USD account, more than its cash; affordability stays
with its own decision.

## LDG-3353: the lot book's position from its live lots

Added at the maintainer's instruction (2026-12-18, "fix it") after the
replay's failure. The lot kernel updated a consuming row's net as
`(net - consumed lot) + remainder`, so the position drifted from the sum of
its lots over the instrument's history, and the dust snap was one machine
epsilon of the row's scale. A random search over short fractional histories
(three to eight fills, two to six decimals) found that in 473 of 3,000 a
disposition of the whole position refused and a sale of the whole position
left a dust lot or a dust net.

The fix, in the one R lot kernel (`R/lot-accounting.R`; the compiled batch
has no caller): a row that consumed lots and keeps live lots takes its net
from the left-to-right sum of those lots, the reduction openings already
maintain; a close's remainder snaps within
`(k + 1) * eps * max(1, |quantity|, |lot|)`, `k` its FIFO steps, the bound
the applied-row check already states. A position's live lots share one
sign, so a close of the whole position leaves at most that residue. Rows
that consume nothing, openings, the simple path and every refusal are
unchanged; a partial or oversized disposition still refuses. The new loop
runs over the live lots of the rows that sold in a block, as the
consumption loop does.

- The same search: 0 of 3,000 fail, on Windows and on Ubuntu.
- `test-fold-accounting.R`: the search's first failing history; a whole
  disposition and a whole sale both leave the instrument exactly flat, a
  partial and an oversized disposition still refuse. On the build before
  the fix it fails (2 failures with the fixture block, 1 error).
- Pinned fixture: 65 cells of stream `random_conflict_free_1` in
  `lot-stream-rows.csv` change, positions only.
  [lot_attribution.R](lot_attribution.R) replays the pinned streams under
  both builds: identical live lots after all 52 kernel calls, and each of
  the 36 changed positions is the earlier build's live-lot sum; nothing
  else changes. Recorded in the fixture's `PROVENANCE.md`.
- The whole-unit control equals workstream 73's record byte for byte on
  Windows and Ubuntu; `lifecycle_probe.R` 28 checks on Windows, 25 on
  Ubuntu (worker checks not run), 0 failed, and the fractional run's 36
  fills keep their digest on both; `step_policy_probe.R` 217, 0 failed.
- Whole suite 8,484 expectations, 0 failed, debug on and off;
  `tools/debug-comparison.R` identical; advisory lint 0 findings.
- The contract's dust bullet in `contract-execution-fills-and-lots` gains the
  net-from-lots rule and the step-scaled snap.
- Timing: the change touches the fold's lot kernel, so the gate window ran
  again on the fixed candidate under a new label (`gate-lot`, attempt 1,
  2026-12-18 22:21 to 22:34 UTC; base `717a258e` against `5a091cae`), on the
  machine the maintainer had released, judged by the bounds frozen before
  the first gate. Valid under the shared checker and the foreign-R rule;
  every whole-unit cell passes: 0.996, 0.989, 1.007 and 0.999 against 1.03.
  The fractional cell, apart, 1.041. All three windows are in
  [timing/record.csv](timing/record.csv).

### Revision after the close review, round 3: the whole-close rule

Round 3 ([ws74_close_review_round3.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review_round3.md))
showed the step-scaled snap above wrong: it grows with the quantity, so it
erased exact remainders (selling 2^51 of 2^51 + 1 whole units left
nothing; 1 less 1 - 3 * 2^-53 left nothing) and admitted a disposition one
unit short or over (R3-1); and a lot below the position's last bit
(1 + 2^-53 holds as 1) was never reached by a whole close (R3-2). The
claim above that a position's live lots share one sign is also false:
openings may leave lots of both signs (the pinned stream
`repeated_instruments` holds +5 and -2). The maintainer chose the
replacement on 2026-12-19.

The snap is back to one epsilon, as before LDG-3353. In its place, a whole
close, a fill or disposition whose quantity equals the position and whose
live lots all oppose it, takes every live lot entire, closes exactly its
quantity, opens nothing, and leaves the instrument flat. Every other close
keeps its exact arithmetic. The net from live lots stays. The scan that
confirms every lot opposes runs only over the lots of rows whose quantity
equals their position. Not changed: a lot of 2^-53 sold by 2^-54 still
loses its unsold half to the one-epsilon floor (`max(1, ...)`), as before
LDG-3353 (round 3 calls it pre-existing); quantities that small are far
below the smallest step (1e-7).

Checks on the revised build (`cand-lot-c`, this commit's `R/`):

- `test-fold-accounting.R` extends its witness with round 3's cases: the
  integer and dyadic remainders are kept, the short and over dispositions
  refuse, the tiny lot is consumed by a whole sale and a whole disposition,
  and a run holding 2^51 + 1 whole units that targets one sells 2^51 and
  keeps equity 2^51 + 1. On the first LDG-3353 build it fails (7 failures,
  1 error).
- Random search: 0 of 3,000 fail, Windows and Ubuntu.
- Pinned fixtures: unchanged from the LDG-3353 amendment;
  [lot_fixture_amend.R](lot_fixture_amend.R) rebuilds the amended rows file
  byte for byte from the pin, and `lot_attribution.R` against the
  earlier build again finds 52 calls, identical lots and 36 changed
  positions all equal to the earlier lot sums. `PROVENANCE.md` now names
  the commits, digests and commands (R3-3).
- Whole-unit control byte-equal to workstream 73's record on Windows and
  Ubuntu; lifecycle 28/0 Windows, 25/0 Ubuntu (worker checks not run), the
  fractional run's fills digest unchanged; policy probe 217/0.
- Whole suite 8,495 expectations, 0 failed, debug on and off;
  `tools/debug-comparison.R` identical; advisory lint 0 findings.
- Private replay: PASS with the counts recorded under LDG-3351 above,
  unchanged.
- `timing/record.csv`'s fractional `gate-lot` row now carries the raw
  medians at six decimals (R3-4). The `gate-lot` window timed the first
  LDG-3353 build; whether it stands for the revision, or a new window
  runs, is the maintainer's.
- The contract's dust bullet states the whole-close rule and the
  one-epsilon cleanup in place of the step-scaled snap.

### Correction after the close review, round 4

Round 4 ([ws74_close_review_round4.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review_round4.md))
found the whole-close rule implemented as chosen and returned three
findings; the maintainer directed all three corrected on 2026-12-19.

- **R4-1, overflow.** The position sum from live lots ran after the
  kernel's overflow decision. A valid opening with lots of both signs
  (`-5e307, 1e308, 1e308, -1.5e308`) bought by `5e307` leaves lots whose
  sum overflows: with debug off the fill published an infinite position;
  with debug on it refused. The sum now runs before the decision, so such a
  fill refuses as invalid fill input at its own row in both modes. Finite
  results are unchanged: the sum reads the same lots in the same order, an
  appended lot last, and the basis cleanup still reads the net before it.
  The overflow topic case in `test-fold-accounting.R` gains the case in a
  two-row batch whose valid first row precedes it; on `cand-lot-c` it fails
  with debug off (1 failure, 1 error).
- **R4-2, the whole-unit claim.** "Whole-unit results are unchanged" holds
  for the sampled control, not in general. Integer inputs do not make the
  old update `(net - lot) + remainder` exact: near 2^53 units it rounds.
  The review's public run (opening cash `2^53 + 2`, one unit held at price
  1, targets `2^53, 2^53 + 2, 2^53`, zero costs) ends with lots
  `2^53 - 2` and `2`; the earlier build reports position `2^53 - 1` and
  equity 9007199254740994, the fixed build their sum `2^53` and equity
  9007199254740996. An opening with lots `2^53, 1, 1` sold by its position
  `2^53` now consumes the two tail lots the earlier build left orphaned.
  Both are corrections, not regressions. The ticket's acceptance now says
  so; no cap and no return to the old net.
- **R4-3, fixture derivation.** [lot_fixture_amend.R](lot_fixture_amend.R)
  now takes its replacement cells from the earlier build (`eba9e92c`)
  alone: that build must reproduce every pinned applied cell, step total
  and refusal, and each new position after is the sum of its live lots
  after the row, each position before the previous derived position after
  (checked). Its output is the committed file, SHA-256 `61b94688...`, 65
  cells. The fixed build (`e4f46c1d`) serves only `lot_attribution.R`.

Checks on the corrected build (`cand-lot-d`, this commit's `R/`):

- `test-fold-accounting.R` 335 expectations, 0 failed, debug on and off.
- The review's public whole-unit run, rerun: fills `2^53 - 1, 2, 2` on
  both builds; final equity 9007199254740994 on `cand-r1-a`,
  9007199254740996 on `cand-lot-d`.
- `lot_fixture_amend.R` on `cand-r1-a`: 65 cells, output byte-equal to the
  committed file; `lot_attribution.R` against `cand-lot-d`: 52 calls,
  identical lots, 36 changed positions all equal to the earlier lot sums.
- Random search 0 of 3,000 (Windows). Whole-unit control byte-equal to
  workstream 73's record (Windows; Ubuntu not rerun, as the change alters
  no finite result); lifecycle 28/0, fractional fills digest unchanged;
  policy probe 217/0.
- Whole suite 8,499 expectations, 0 failed, debug on and off;
  `tools/debug-comparison.R` identical (12 workloads, 57 outputs);
  advisory lint 0 findings.
- Private replay: PASS, counts unchanged.
- Timing: not rerun here; see round 5's correction below.

### Correction after the close review, round 5

Round 5 ([ws74_close_review_round5.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review_round5.md))
closed R4-2 and R4-3 and found one defect in the R4-1 correction, R5-1:
moving the sum ahead of the overflow decision let it overwrite a net that
had overflowed when a fill's remainder was appended, although the sum of
the surviving lots was finite (`.Machine$double.xmax`). Such a fill, which
refused before, succeeded, and a batch's earliest failing row could move
to a later row. On the maintainer's direction of 2026-12-19 a net that
already overflowed, at closing or at the append, is kept, so the overflow
decision sees it as before; finite rows take the sum as in round 5. The
overflow topic case gains the review's case in a two-row batch whose later
row also overflows: the batch refuses at A's row 1. On `cand-lot-d` it
fails (the earliest row comes out as 2).

Checks on the corrected build (`cand-lot-e`, this commit's `R/`):

- `test-fold-accounting.R` 339 expectations, 0 failed, debug on and off.
- Random search 0 of 3,000. Whole-unit control byte-equal to workstream
  73's record (Windows); lifecycle 28/0, fractional fills digest
  unchanged; policy probe 217/0.
- Whole suite 8,503 expectations, 0 failed, debug on and off;
  `tools/debug-comparison.R` identical (12 workloads, 57 outputs);
  advisory lint 0 findings.
- Private replay: PASS, counts unchanged.

Round 6 ([ws74_close_review_round6.md](../../../inst/design/ledgr_v0_2_3_spec_packet/ws74_close_review_round6.md))
passed this correction.

Timing of the final kernel: on the maintainer's word (2026-12-19) the gate
window ran again under a new label (`gate-final`, attempt 1, 2026-12-19
11:17 to 11:32 UTC; base `717a258e` against `8af4c52c`), pinned to the
P-cores under High performance, judged by the bounds frozen before the
first gate. Both records valid under the shared checker and the foreign-R
rule; every whole-unit cell passes: 1.004, 1.007, 1.019 and 0.994 against
1.03. The fractional cell, apart, 1.050 (the base sizes it in whole units,
so it compares unlike work). Rows in [timing/record.csv](timing/record.csv);
`gate-final` supersedes `gate-lot` for the final kernel.
