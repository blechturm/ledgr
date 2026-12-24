# Spike 2 · Calling the provider once or on every window

**Green for the [charter](charter.md) comparison.** Both arms consumed the
same aligned inputs, so the stop condition did not fire. Neither approach
met all three goals of matching the native series, remaining independent
of older data and preserving mathematical ties. [Independent review](review.md)
passed with caveats. The maintainer accepted the framing.

**The trade can go either way.** The [TTR](evidence/TTR-probe.csv) and
[talib](evidence/talib-probe.csv) sealed runs bought and sold at a
nonconstant integer tie only in segment mode. All four traded at constant
100.10. On tick bar 377 the close and average were exactly 99.61 in
cents. TTR stayed flat on the segment but traded on the isolated window.
Both talib runs traded. See the [initial probe](probe_findings.md).

| Question | Observed result |
| --- | --- |
| Do ordinary tests hide threshold failures? | On one synthetic 7,200-bar path, 42 of 7,181 ready SMA windows were ties in integer cents. Each provider gave 11 buys at ties on segments and 18 on isolated calls. These are predicates, not fill counts or population estimates. [TTR](evidence/TTR-ticks.csv) and [talib](evidence/talib-ticks.csv). |
| Does isolation remove earlier influences? | Yes for these bounded samples. Deleting 37 older bars moved 112 of 196 ordinary talib CCI segment values. Deleting 41 moved 66 of 192. Neither changed any isolated result. EMA and RSI kept their recursive state in both arms. No future extensions changed prior cells here. [TTR](evidence/TTR-history.csv) and [talib](evidence/talib-history.csv). |
| What reached a strategy? | [TTR](evidence/TTR-sealed.csv) MFI 168.42 traded, isolated 50 stayed flat. With zero deviation CCI changed from +66.67 to −66.67 and only the former traded. Non-finite CMF and percent B runs refused before any callback. [talib](evidence/talib-sealed.csv) MFI zero traded under the low threshold in both modes. Both providers and modes first returned finite MFI at row 15 after missing volume. |
| What did isolation cost? | On 252 bars, median SMA calculation rose from 0.34 to 48.82 ms in TTR and 0.12 to 12.21 ms in talib. The reviewer reproduced the calculation overhead. Warm workflow results were directional for TTR and reversed for talib. Neither gives a reliable cost estimate. See [both samples](measurements/README.md). |

**Review dispositions.** F1–F2 separate the direct calculation from
ledgr's additional checks. F3–F4 narrow the tick claim to one strict
SMA predicate, one seed and one direction. The 11 and 18 do not rank
methods. Deleting 41 older bars changed 3 TTR and 8 talib decisions
on the segment, perturbing them changed 5 each, and neither changed
an isolated decision (history CSVs above, final two rows). These are
predicate flips. Symmetric CMF, equal original tick MFI, the gap endpoint
and shared recursive calls are controls with limited discrimination.

F5–F6 concern custom definitions. The class changes between arms.
These results do not certify the TTR catalogue, different masks or
the bounded combination of scalar and series functions. The latter
has its own sampled parity check (R/history-features.R:652-686).
Keep finite undefined values and parity in the [RFC](../../../inst/design/rfc/README.md#external-indicator-contract).

**Disposition.** Keep isolated calls as a differential reference. Demote
them as a general numerical repair. A provider call per window adds slicing
and dispatch work even when its result misses a tie. A segment call alone
cannot substantiate a bounded promise. No provider or production path was
removed. Keep [F7](../../../inst/design/rfc/README.md#external-indicator-contract)
open, including when to refuse undefined results and how to label provider
semantics. No new adapter, certification, tolerance or release gate.

**Review.** On the [probe environment](probe_findings.md) with both
packages on the library path and English messages, run
`Rscript --vanilla check.R` here. All 12 deterministic CSVs reproduced.
Repeat with argument `gut`. Substituting segment SMA for the isolated
arm changed six files. At bar 59 both [TTR](evidence/TTR-endpoints.csv)
and [talib](evidence/talib-endpoints.csv) lost direct-window agreement.
The reviewer reproduced both outcomes. F7 limits the gut to direct
SMA and the display to the first diff per file. The probe checks the
installed commit only when its marker exists. These historical failures
are observations, never requirements for a repaired build.
