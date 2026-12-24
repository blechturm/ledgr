# Spike 3 · Can a shared mean work with existing indicators?

On Windows R 4.6.1, installed ledgr 24299fa7 with debug on, [probe.R](probe.R)
used the sealed [Spike 2 setup](../external_indicator_execution/probe_findings.md).
This time each custom bounded SMA declared both functions and zero
tolerance. Stored closes matched exactly. Each successful strategy
attempted one share only when close exceeded the prepared value on
the selected bar, then returned to zero.

- [TTR 0.24.4](evidence/TTR-probe.csv) and [talib 0.9-6](evidence/talib-probe.csv)
  both failed sampled scalar/series parity on the 380-bar path before
  the decision at 377. TTR also failed on constant 100.10. talib agreed
  with itself there and traded twice. A refusal has no fill count.
- Using R mean for each scalar and data.table 1.18.6.1 frollmean
  (exact algorithm, one thread) for the series passed both fixtures
  and stayed flat. Each process repeats this same control.
- TTR accepted that function as maType. ATR(20) first returned an
  average at row 21. MACD(12,26,9) returned its line at 26 and signal
  at 34. SMA, runMean and MFI expose no named maType parameter.
  A direct mean replacement for the first two changes whose code
  calculates the indicator. This experiment cannot repair MFI that way.

An exploratory run of the [core](core.R) also reproduced a strict
buy at a cent tie on seed 37, bar 3316, even with scalar R mean.
The last 20 stored closes sum to eleven floating-point steps below
twenty copies of the close when compared as centered differences.
Check the stored-number reference and cent model independently.
No rounding, tolerance adjustment or provider preference follows.
