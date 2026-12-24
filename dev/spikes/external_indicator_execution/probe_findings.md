# Spike 2 probe · Two paths already exist

On Windows R 4.6.1, installed ledgr 24299fa7 with debug on, TTR
0.24.4 and talib 0.9-6, [probe.R](probe.R) supplied the same external
SMA to two custom definitions. One has a history-dependent series
function. The other passes a scalar function on the last 20 rows
(R/history-features.R:243-263). Both use the same sealed snapshot,
zero costs, no carry, 10,000 cash and a one-share target only on bar
60 if close exceeds SMA. The provider receives actual stored closes.
After the main experiment, the probe also replayed its first isolated
tick tie error on bar 377 through the same interface.

- [TTR](evidence/TTR-probe.csv) and [talib](evidence/talib-probe.csv)
  both exposed their own full segment and isolated result respectively.
  The nonconstant tie produced two fills per segment run, none per
  window run. On constant 100.10 all four runs bought and sold.
- A two-column matrix of independent windows did not return both means.
  [TTR](evidence/TTR-batch.csv) refused and [talib](evidence/talib-batch.csv)
  selected only close. The individual vectors gave 10.5 and 210.5.
  This rules out that shortcut, not every possible batching scheme.

The dependency declaration differs intentionally. Neither definition is
a certified adapter. The comparison can proceed without a new engine,
a backend rewrite or a rounding rule. This probe cannot pick which
answer a user should expect.
