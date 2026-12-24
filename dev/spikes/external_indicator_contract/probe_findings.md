# External indicator contract · Stage 4 probes

Windows, R 4.6.1, installed ledgr 0.3.0 at 24299fa7 with its installation
marker, TTR 0.24.4, LEDGR_INTERNAL_DEBUG=1. In a disposable process run
`Rscript --vanilla probe.R <scratch>` from here. Compare the three CSVs
with this directory. The [probe](probe.R) diagnoses the Type 2 response.
These observations include defects and are unsuitable as acceptance pins.

**F3, one comparison across existing cases.** Reuse
[ttr_cases](../../../tests/testthat/test-context-ttr-adapter.R) and the
[compatibility fixture](../indicator_compatibility/probe.R) on 900 bars,
seed 17. Replace the first 41 bars with seed 234 or delete them. Compare
the constructor's series values exactly once the full declared window
fits in the unchanged suffix. [12 of 32 bounded output cases](bounded.csv)
moved under at least one operation. These were SMA, runMean, CCI, MFI,
CMF, four Bollinger outputs and three SMA MACD outputs. After deletion
all 840 compared values moved for each band output. No indicator formula
was duplicated. This tests a property of the supplied series on one
finite history. It measures neither prevalence nor trades. A clean row
proves little by itself. ATR needed [another input](../external_indicator_rolling/review.md).

**F7, same definition under different arithmetic.** On 80 constant
100.10 bars, buy one share only if close exceeds TTR SMA(20) on bar 60,
then flatten. With zero costs and no carry the original traded twice.
Substitute only [Spike 3's existing adapter](../external_indicator_rolling/core.R)
with batched columns in memory, rebuild the experiment, repeat the
completed ID, then run a fresh ID on the same sealed snapshot.
[The engine hash changed](identity.csv), while package version, indicator
fingerprint and stored config hash stayed the same. The repeat returned
two fills without reaching the callback. A fresh ID returned zero.
This demonstrates an identity risk if a correction changes only a helper.
The test did not simulate an upgrade or change production files.

**F10, sealed lookahead checks.** Compare separately sealed 313-row
and 900-row histories from seed 17. A flat strategy reports its observed
feature. With an explicit ID and no optional TTR arguments, DPO, SAR and
ZigZag each failed construction with “argument 1 is not a vector” from
sorting absent argument names (R/indicator-ttr.R:223-224). This is an
unrelated diagnostic defect. With explicit default parameters, widths
10, 1 and 1, all three [refused before strategy entry](sealed.csv) on
both histories with `ledgr_feature_lookahead_detected`. A preliminary
DPO width of four failed the provider's minimum length at a prefix,
so the retained run supplies its full period. WMA(10) as a control
reached every pulse and preserved the common prefix. This does not
establish that every non-causal call will be caught.
