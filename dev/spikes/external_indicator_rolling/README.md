# Spike 3 · One rolling mean under four bounded forms

**Green on the [charter](charter.md) fixtures.** The maintainer accepted
the [review framing](review.md) and dismissed F1 after verification.
Both reducers kept the admitted rows aligned, matched the
isolated scalar decisions and survived older-data changes, deletion
and future extension. A source-price tie can still trade.

**What ran.** The [probe](probe_findings.md) exercised real custom
scalar/series parity. The [fork](core.R) then changed only the raw
adapter call in disposable R processes. Both the earlier batched
column mean and data.table's exact-mode mean ran once per series
or smoothing step. TTR still calculated ATR and percent MACD through
maType. For SMA and non-cumulative runMean the substitute performed
the entire calculation. No external package was added to ledgr.

- [Five histories, six outputs](evidence/windows.csv). Each reducer
  matched all 3,757 scalar comparisons. The raw MACD line started
  at 26 and ledgr admitted it at 34. Isolated unmodified TTR differed
  on 503 of 662 SMA values and 564 of 592 signal values. Isolated ATR
  matched all 657. The full-series fault did change ATR (F1 below).
- [Three tick paths](evidence/grids.csv). Each reducer matched scalar
  R and the independently rounded mean of the stored doubles on all
  21,543 windows. Of the same 115 cent ties, 14 had zero residual on
  stored inputs, 100 rounded back to equality and one produced a buy.
  Seed 37 includes a known discrepancy. This gives no frequency estimate (F3).
- [Sealed runs](evidence/runs.csv). Both methods stayed flat on the
  integer tie and constant 100.10. On seed 37 at bar 3316, close and
  average both equal 100.04 in cents. The exact mean of the doubles
  lies 0.55 representable steps below close. Rounding places it one
  step below. SMA and runMean each bought and sold. The same issue
  survives removing older prices. No tolerance or rounding rule follows.
- [Preparation](measurements/README.md). Median times for columns and
  external were 353 and 363 ms on ordinary prices, 373 and 333 ms on
  constant prices. Both orders reversed on review. R heap peaks were
  near 171 MB. No unchanged baseline, workflow estimate or ranking (F2).

**Disposition.** Retain the single mean seam for design review. Demote
the earlier hand-written MACD composition and the assumption that exact
parity protects every price tie. Delete no production path. The
[RFC](../../../inst/design/rfc/README.md#external-indicator-contract)
must address naming, references and domain conventions. This evidence
covers finite inputs and explicit periods on one Windows runtime.
Column means may differ from R mean elsewhere (R/features-engine.R:278-281).
The CSVs are local observations (F4). MFI, gaps, other parameters,
broader certification and dependency choices remain outside this study.

**Reproduce.** Use the [probe versions](probe_findings.md), English
messages and the installed ledgr arm with its commit marker. From this
folder run `Rscript --vanilla check.R` and repeat with argument `gut`.
All five CSVs reproduced with package scope unchanged. Substituting
TTR SMA for the external reducer exited 1. In windows.csv:32 all 210
ordinary SMA comparisons changed on prefix deletion. In grids.csv:5
seed 87 gave 11 buys and 30 sells at cent ties. In runs.csv:12 the
integer tie changed from zero fills to two. The reviewer reproduced both runs.
Only the external reducer was faulted. Only the probe requires the commit
marker. The standalone runner and cost script check versions (F5).

**F1 verification.** Compare every line of `runner.R <scratch> gut`
against [windows.csv](evidence/windows.csv). On line 40, changing or
removing older observations moved all 37 ATR values and two signs
differed from the scalar reference. Four ATR rows and the constant
MACD histogram row were unchanged. This resolves the discrimination
question. Only constant ATR reached a sealed run here. No ATR fill
reversal or production certification follows. The [seed](../../../inst/design/rfc/rfc_external_indicator_contract_v0_2_3_seed.md)
addresses F6–F8.
