# TTR and talib compatibility screen · 2026-12-22

**Which upstream functions warrant certification as ordinary ledgr bar
features?** First check that their outputs align with input rows and that
adding observations preserves earlier values. Stop treating a default as
a routine candidate if it revises history. The [roadmap](../../../inst/design/ledgr_roadmap.md#indicator-coverage)
owns scope and the [RFC](../../../inst/design/rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-screen)
sets the remaining tests.

## Reproduce

From the repository root with Git, R and both pinned packages installed, run

```sh
Rscript --vanilla dev/spikes/indicator_compatibility/check.R
```

[check.R](check.R) runs [probe.R](probe.R) in separate R sessions in a
temporary directory. It compares all measured fields by package and function
against [inventory.csv](inventory.csv) and checks for package tree changes.
Only `disposition` and `note` are human judgements. To inspect raw results,
run `Rscript --vanilla /path/to/probe.R TTR` and repeat with `talib` from an
empty directory. These write `TTR.csv` and `talib.csv`. The original
[workbook](ledgr_indicator_inventory.xlsx) calls the runner `ledgr_probe.R`.
Its Tests sheet explains the fields, input codes and fixtures.

Recorded on Linux x86-64, R 4.5.0, English messages, xts 0.14.3 and zoo 1.9-1.
Sources were [TTR 0.24.4](https://github.com/cran/TTR/tree/2ac1d5cd91e901e447905469cddf9a94de6b3f64)
and [talib 0.9-6](https://github.com/cran/talib/tree/159b9c19ed826b9d88a6e4840a9cac24803d1ab7)
with its bundled TA-Lib built locally using Makevars. Error text can vary by
locale. A combined trial hit an unresolved R garbage collection error.
The final runs isolate packages and skip boundary calls below three rows.

## Results and limits

Two synthetic 900-bar histories (seeds 17 and 234) were cut at 313, 457,
641 and 817 rows. All 155 non-pattern talib functions matched on the eight
default prefix comparisons. The 61 pattern functions are separate. On the
first 313-row comparison TTR DPO revised six rows starting at 308, SAR two
starting at 1 and ZigZag 66 starting at 248. Forcing the comparison to
report success in a scratch copy made the checker fail on all three.
No product code was removed or changed.

The 67 TTR exports include six skipped utilities and one alias. Recheck
flat-price and zero-volume failures in the selected output before drawing
conclusions about ledgr. The restart check uses an isolated suffix. It
does not exercise gap or carry policy. Results support candidate selection
only. Certification requires ledgr on its supported R version, including
short inputs, variants, segment restarts, provenance and sealed replay.
