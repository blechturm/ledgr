# Indicator correctness on 24299fa7

Windows, R 4.6.1, TTR 0.24.4, installed ledgr, debug on. [Probe](probe.R)
and [raw observations](probe.csv). Each row uses its own sealed 80-bar
history, no output carry, 10,000 cash and zero costs. A condition reports
the strategy input at bar 60. A true predicate targets one share then
returns to zero. Two fills mean a round trip. "flat" never buys.
"scalar" uses the declared window. "raw" calls the definition's series
function directly. The pulse is the actual prepared value.

- CMF(20) with twenty zero volumes gave +0.008291 and -0.020433
  depending on older volume. Only the former traded. Zero volume from
  inception aborted. Flat TTR RSI, CCI and %B aborted for both smoothings.
  After movement CCI reached +66.67 and EMA-centred %B about 8.90e12.
  Wilder RSI retained earlier state. Flat closes alone cannot decide
  validity for every variant.
- Native RSI(14) straddled 50 on changing bar 39. MFI on zero directional
  flows gave 0 and 85.71 instead of 50. Each pair traded only once across
  the two histories. Flat native RSI is 100. EMA(10) bought below 100
  on constant 100. Native SMA's raw drift disappeared on the actual pulse.
- Reversed SMA MACD(26,12,9) advertises 20 bars. Its scalar failed there.
  Bar 40 changed the signal and fills at 60, inside the real 34 bars.
- TTR SMA and runMean traded on a tie after only one prefix. Flat ATR
  and all three SMA MACD outputs changed sign. Even isolated TTR SMA
  and MACD were off on constant 100.10. Five decimal cases traded.
  Away from flat inputs the prefix moved SMA, runMean, CCI and %B.
  Removing the prefix also moved MACD, CMF and MFI. Returns were stable.
  A singularity mask alone cannot establish boundedness.

## Verification prerequisite

The untouched parity runner stopped on the history spy's captured promise
(corpus.R:324, runner.R:584), old-store reuse on a mutable counter
(identity.R:155). In scratch copies only, signal the history key and frame
and count invocations with outside calling handlers. This preserved every
pin observation (d5b3a151, 694 cases, 11,791 rows, no declarations).
Unchanged-engine reuse passed on base (30 calls). Census reached 328,
162 bound. The original pin vs base checker then flagged ten history,
two precompute and six refusal digests. The first sealed price changed
from 22.68294197 to 22.682941969615793. Lookahead still refused.
Rounding only the four input prices to eight places before the two
scratch fixture seals reproduced the historical price boundary
(contracts.md:1209-1215). The original checker then passed all 694 cases,
including 52 existing declarations. Keep the unmatched run and compare
current full precision separately. This diagnoses the tools, not a waiver
or an official parity result.
