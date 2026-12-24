# Bounded indicator study · executor inventory

**Green for the local calculation on the tested domain** under the
[charter](charter.md) stop condition. [Independent review](review.md)
reproduced the dated evidence and detected the injected error. The
recommendation below is historical. [Accepted revision 3](../../../inst/design/rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md)
retains provider arithmetic for the moved forms.
[Base probe](probe_findings.md) on 24299fa7, Windows R 4.6.1, TTR 0.24.4.

The [fork](kernel.R) replaces only the raw TTR call inside a disposable
R process. Each mean reduces a separate chronological column in batches,
copying an exactly constant input. ATR keeps TTR true ranges. MACD computes
both averages and the signal locally. No per-bar callback. Selective repair
keeps rolling TTR except on constant prices or zero ranges.

- [Windows](windows.csv) compare 21 ordinary endpoints and three threshold
  fixtures for six outputs. Every local value matched the isolated scalar
  formula, changing or deleting older prices and truncating future prices.
  Direct isolated TTR differed from local at 11 endpoints each for SMA
  and runMean, 0 for ATR, and 16/22/21 for MACD line/signal/histogram.
  Isolated upstream values remain diagnostics. Avoid global tolerances.
- [Sealed runs](runs.csv) gave 20 fills on the baseline, four after selective
  repair and none with local reduction. Reject this selective rule. It
  left both nonconstant ties wrong and even ATR changed from 1.8499999999999985
  to 1.8500000000000001 on prefix deletion. No production path deleted.
- Replacing the local mean with TTR SMA failed the diff at windows line
  290 (ordinary prefix changed) and runs line 38 (zero to two fills).
  The checker also compares the [original probe](probe.csv) on normal runs.

## Preparation only

For each method and input, a fresh process timed public explicit precompute
after one warmup, one sealed 5,000-bar instrument, six outputs, two grid
rows, no output carry. Elapsed seconds below, then maximum R heap bytes
across those three calls using the feature parity memory convention.
Excludes snapshot and experiment construction, native memory, execution
and retrieval. No workflow clock, ranking or speed certification.

| Method | Ordinary | Peak | Constant 100.10 | Peak |
| --- | --- | ---: | --- | ---: |
| Current | .34 .40 .33 | 167295592 | .36 .31 .31 | 167349616 |
| Selective | .34 .40 .33 | 167379864 | .31 .39 .28 | 167362072 |
| Local | .46 .39 .41 | 167521352 | .33 .36 .34 | 167526960 |

## Reproduce

Point R_LIBS to an installation of 24299fa7. With LEDGR_INTERNAL_DEBUG=1,
run `Rscript --vanilla check.R` here, then repeat with argument `gut`
(expect evidence differences). For phase measurements use debug 0 and
`Rscript --vanilla cost.R local ordinary`, substituting each table method
in lower case and ordinary or constant. Use a fresh process per cell.

Recommend local windows for all four forms. The prototype covers explicit
20 and 12/26/9 periods, finite close/HLC, percent MACD. It does not settle
other parameter forms, gaps, extreme magnitudes, identity or scalability.
Column reduction need not equal corrected R mean universally. Treat these
CSVs as runtime observations, never a portable golden pin. The independent
rerun, gut and diff are recorded above. Retain reviewer attribution in
any freeze commit.
