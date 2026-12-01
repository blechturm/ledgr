# F2 response to round 2

F2's fast blocks totalled 12.3 s on the integrator's quiet-host census, against
a target of 9.5 s. After this round they are estimated at about 11.0 s. That
figure is measured per file, one R process at a time, on a shared host; the
integrator re-times the suite.

## Speed changes

| Block | Before s | After s | How |
| --- | --- | --- | --- |
| LTB-1078 (`test-fold-accounting.R`) | 1.33 | 0 (review) | Moved the expensive part (see below) |
| LTB-0715 (`test-fold-publication.R`) | 0.61 | 0.50 | Shared setup (see below) |
| LTB-1072 (`test-execution-cost-model.R`) | 0.56 | 0.45 | Smallest input (see below) |

- **LTB-1078.** Its one probed durable run moved to review, with its claim
  LCL-1078. The reason line names LTB-0572: that fast block's exact
  comparison of the costed run's fills and equity detects this block's
  registered faults (resolved_price_ignored, resolved_fees_ignored; shown in
  the first-round preview) and a crossed instrument mapping. The block has no
  cheap part that runs without the probed run.
- **LTB-0715.** Its two durable halves share one in-memory store (one
  CREATED row per run ID) instead of building two. Its oracle is unchanged.
- **LTB-1072.** The test-run wrapper's unspecified-cost refusal reuses the
  block's own two-bar snapshot instead of building a second one from five
  bars. The oracle (the refusal class) is unchanged.

Per file, debug off / on, after this round:
- accounting 3.90 / 3.79 (4.96 in the census);
- publication 1.82 / 1.87 (1.84);
- cost model 0.56 / 0.56 (0.64).

All three files pass with debug 0 and 1. The preview reran the clean case
and cost_columns_short (debug 1) on publication and cost model; LTB-0715 and
LTB-1070 still detect the fault.

## Left as they are, and why

- **LTB-0572 (1.5 s) and LTB-0713 (1.1 s).** These are the first fast
  readers of the costed and tight-cash pin reference runs. The maintainer's
  decision 1a (2026-12-01) keeps one pin run per area in the fast lane, so
  their cost stays there.
- **LTB-0107 (1.4 s).** This is the only detector of LCL-0107 (the print of a
  real run). Its oracle has literal values from its own four-bar input, such
  as the period line, so the input can't change. No other fast block detects
  print(bt) replaying fills or growing past one screen.
- **LTB-0576 and LTB-0577 (0.8 s each).** Each is the pin's overflow workload
  with its own prices and positions; the two inputs differ in instrument
  order, which is the rule. No other fast block detects either refusal order.
- **Sharing one store across blocks** (publication's other in-memory stores,
  replay's test connections) would save about 0.1 s per block. It would also
  let one block's fault leave a transaction or rows that make later blocks
  fail, which would confuse run 2's attribution. I didn't do it.

## Round-1 items

- LCL-0543's narrowing is accepted by the maintainer; the ledger note records
  "Narrowing accepted by the maintainer, 2026-12-02".
- No round-1 item was left open for F2.

## For the integrator

- `test-availability-marks.R` still sits in N6's anchor family.
- F2's fast lane needs a measured exception: about 11.0 s against 9.5 s.
