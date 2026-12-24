# Spike 1 · What external indicator series actually guarantee

**Green for the [charter](charter.md) question.** Both providers aligned
to the supplied bars and named outputs, so the stop condition did not
fire. [Independent review](review.md) passed with caveats. The maintainer
accepted the framing. These are historical observations, including
failing behaviour. Never require a repaired build to reproduce the trades.

Windows R 4.6.1, ledgr 24299fa7, TTR 0.24.4 and CRAN talib 0.9-6
(Windows binary built under R 4.6.2). Ten families, 14 outputs per
provider. The [probe](probe_findings.md) exercised sealed SMA and
follow-up MFI trades. Other rows are direct backend observations.

| What ran | What the evidence supports |
| --- | --- |
| [TTR](evidence/TTR-history.csv) and [talib](evidence/talib-history.csv) on 10,000 bars | Identical calls repeated exactly. Altering or removing 800 old bars moved bounded values by at most 3.52e-11 across the tested outputs. No tested bounded predicate flipped over the 9,160 ordinary rows compared. EMA, RSI, ATR and MACD can retain state. Their changes are not boundedness failures. |
| Isolated windows, [TTR](evidence/TTR-windows.csv) and [talib](evidence/talib-windows.csv) | Each tested SMA, MFI, CMF, CCI and Bollinger output differed at least once from its own fresh window. Even talib CCI, unchanged in both long prefix tests, differed at bar 313. |
| Sealed decisions, [SMA](probe_findings.md) and [TTR](evidence/TTR-flow.csv) / [talib](evidence/talib-flow.csv) MFI | Both bought on constant 100.10 under close > SMA. With identical last 15 bars and no directional flow, TTR MFI was 26.67 or 168.42. Only the latter traded under MFI > 80. Isolated TTR gave 50, talib gave 0 throughout. A convention difference and an out-of-range value need distinct treatment. |
| Domain cases, [TTR](evidence/TTR-stress.csv) and [talib](evidence/talib-stress.csv) | Constant decimal MACD was positive on both sides. TTR gave finite CCI and percent B at zero dispersion. Zero volume from inception gave CMF NaN versus 0. A finite answer alone cannot establish validity. |
| Appended future bars, [TTR](evidence/TTR-future.csv) and [talib](evidence/talib-future.csv) | Only TTR SAR changed previous values, starting at bar 1 at each cutoff. Exclude it from causal use. No revision observed elsewhere is not a proof of causality. |
| Ten missing rows, [TTR](evidence/TTR-gaps.csv) and [talib](evidence/talib-gaps.csv) | TTR refused the raw gapped inputs. Several talib outputs never recovered. RSI and CMF returned finite values immediately and ended at 50 and 0, versus 33.65 and −0.048 on a fresh segment. Keep [segment restarts](../../../inst/design/contracts.md#contract-context-strict-features) under ledgr control. |

**Implications.** Demote repeatability and successful wrapper calls as
evidence of boundedness. Delete no implementation. Test segment execution
against isolated calls next, retaining the decimal tie, invalid-domain
and restart controls. Isolation alone fails the decimal tie. This study
sets no tolerance, backend ranking, timing target or certification policy.

## Reproduction and review

Use the installed versions above in R's library path, English messages
and the repository fixtures. From this folder run `Rscript --vanilla
check.R` and repeat with argument `gut`. The latter replaces independently
calculated prefixes with slices of the full series. It failed at
TTR-future.csv line 41, losing four SAR revisions at cutoff 313.
Normal rerun reproduced all 14 files and unchanged package scope.
That intervention exercises TTR SAR only. The reviewer reproduced it.
The standalone probe checks the two package versions it uses and
the installed arm commit when the install marker is present.

[Provider calls](provider.R) use SMA/CCI/CMF/Bands 20, EMA/MFI/RSI/ATR
14, default SAR, MACD 12/26/9 in price units. [Runner](runner.R)
uses the earlier screen's seed 17 OHLCV generator. Prefix changes scale
prices and add fractional volume on rows 1–800. Gaps replace rows 101–110
with NA. First finite offsets after the gap are one-based. Stress rows
observe bar 60. Predicates compare close above the level, percent B above
one, RSI above 50, MFI below 20 and other outputs above zero. Only finite
pairs count as flips. The separately sealed MFI probe tests above 80.
Exact comparisons distinguish NA, NaN and signed infinities. These are
runtime observations on synthetic data. No prevalence estimate, gap
policy test through ledgr, cross-platform result or native talib adapter
is implied.

## Review dispositions

- **F1.** The TTR SMA and MFI fills violate the current bounded
  contract. [Revision 46](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
  owns these defects, including MFI 168.42. Keep these records as
  counterexamples alongside the earlier fixture.
- **F2–F3.** Continuous draws rarely meet the threshold. Neither the
  maximum nor the zero flips estimate risk or justify a tolerance.
  Removing 800 bars aligns with width 20. Only the off-cycle endpoint
  313 exposed talib CCI here. [Spike 2](../external_indicator_execution/README.md)
  varies offsets and tick prices.
- **F4–F5.** talib MFI < 20 was true in all six no-flow rows. The
  sealed comparison used > 80 and custom history-dependent definitions.
  TTR percent B reached opposite infinities at bar 80 on the tie pair,
  CMF returned negative infinity or NaN and CCI changed sign on isolation
  (TTR-stress.csv:49,53,25–26,34–35). Non-finite rows have no predicate
  in this screen. Spike 2 separates backend values from pulse admission.
- **F6–F7.** Corrected the contract address and probe version checks.
  [Provider fidelity and mathematical identity](../../../inst/design/rfc/README.md#external-indicator-contract)
  remain an open Type 2 decision.
