# Preparation clock and evidence notes

Run `Rscript --vanilla cost.R columns ordinary <scratch>` from the
parent folder with LEDGR_INTERNAL_DEBUG=0. Use a fresh process for
each cell, replacing columns with external and ordinary with constant.
The order was columns then external for ordinary and reversed for
constant. data.table ran with one thread. All processes loaded both
libraries. The snapshot, experiment and two strategy parameter sets
were prepared before timing. One warmup, four retained observations.
The unchanged snapshot is reused only for that method and input.

| Public precompute, one instrument, 5,000 daily bars, six outputs | Median ms | Range ms | Largest R heap MB |
| --- | ---: | ---: | ---: |
| [Batched columns, ordinary](columns-ordinary.csv) | 353 | 324–394 | 170.83 |
| [External, ordinary](external-ordinary.csv) | 363 | 313–491 | 170.90 |
| [Batched columns, constant](columns-constant.csv) | 373 | 367–407 | 170.88 |
| [External, constant](external-constant.csv) | 333 | 316–379 | 170.91 |

These clocks cover only ledgr_precompute_features through return,
including its checks. No execution, fill retrieval, library startup,
cold or warm workflow claim. Heap sums separate R cell high-water
marks after reset, including live data and excluding native allocations.
No RSS, scaling or speed certification. No timing data enter the checker.

The [independent four-cell rerun](review/) used the same installation,
clock and fixture sizes. Ordinary median times were 391 ms for columns
and 340 ms for external. Constant medians were 355 and 374 ms. Both
orders reversed. No unchanged TTR baseline ran in this comparison.
The [earlier study](../../indicator_numerics/README.md) is a separate
sample. These clocks cannot isolate arithmetic cost or establish a
speed gain or regression. Peak R heap includes the live baseline.

## How to read the deterministic evidence

- windows.csv records first raw and first normalized positions. Compare
  every endpoint once a full window follows bar 23. Shift the first
  23 OHLC rows by 0.17 or remove them. Compare all but seven rows
  against a shorter prefix. ATR includes the prior close, MACD line
  and signal use percent, and histogram subtracts the signal. Compare
  strict signs against close for SMA/runMean and zero otherwise. The
  scalar reference uses R mean on each separate slice. The direct TTR
  reference uses each definition's original parameters on that slice.
- grids.csv compares both strict directions. The three seeds reuse
  the Spike 2 path (87), the nonconstant tie seed (2) and the earlier
  offset (37). They are exploratory, including a known discrepancy.
  For these prices in [64,128), every representable step is 2^-46.
  Subtract the endpoint from each close, scale to integer steps and
  check that the sum of absolute values fits exactly. Divide the sum
  by 20 and resolve halfway cases by parity of the **absolute** lower
  grid point. A preliminary check incorrectly used parity of the offset.
  The corrected check covers 1,127 halfway cases per reducer.
  stored_sign_diff compares the exact unrounded residual with the
  strict signal after rounding the mean to a double. rounded_diff
  compares the returned number with the nearest representable mean.
  The separate cent model recovers the generated ticks and checks a
  lossless round trip. Intersect cent equality with zero residual,
  nonzero residual rounded away and an observable strict difference.
  Counts by seed were 6/36/0, 5/34/0 and 3/30/1 respectively. All 100
  erased differences fall within the 115 ties. No strategy input was
  rounded to cents. The independent binary-grid check applies to these
  prices and width 20 only. It does not certify general R mean arithmetic.
- runs.csv uses the [earlier observation helper](../../indicator_numerics/probe.R)
  on sealed finite OHLCV rows, output carry off, one share at bar 60
  under the strict rule and flat otherwise. The boundary fixture uses
  bars 3257–3336 from seed 37. The raw and scalar columns here both
  use the fork. See windows.csv for independent reference comparisons.
