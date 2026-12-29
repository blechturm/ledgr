# WS12 · Installed example evidence

**Build.** ledgr 0.3.0, integration
`3c64111e1ed28cc1d0fe291542dce17d7b2e272a` (includes Cut 66).
The subsequent merge of `b5f06b03` changes planning only. No differences
in the following installation inputs. Extracted these with `git archive`
and ran a fresh serial `R CMD INSTALL --no-multiarch --no-test-load`
into a new private library on E:.

```text
DESCRIPTION NAMESPACE R src inst/testdata inst/DISCLAIMER.md data man LICENSE
```

Windows 11 x64, R 4.6.1 UCRT, GCC 14.2.0, DBI 1.3.0, duckdb 2.0.1,
dplyr 1.2.1, tibble 3.3.1, TTR 0.24.4 and ggplot2 4.0.4. Used
`LC_ALL=C`, Europe/Vienna and UTC observations. In separate
`Rscript --vanilla` sessions, checked the installation path and ran
the previous drafts' fenced R bodies verbatim in source order, including folded
code, from a temporary directory outside the checkout. The code creates
the inputs and closes owned handles. No package check or site build.

## Console checkpoint

[Gallery and sources](presentation/gallery.md) at **bad8a4e8**.
All twelve revised guides ran individually with the installed package
through targeted Quarto/pkgdown renders. The earlier vanilla checks
below cover the previous versions. The current gallery additionally
runs the introductory and control recipes in Rscript and interactive
Rterm, including after-close checks. Forty-nine displays per width in
each mode. The comparison excludes only trailing spaces, a masked
temporary path and the differing sweep ID. No missing or extra
columns added to returned objects.

Read the proposed layouts as editorial examples. The three scratch
copies route designated print positions to captured-row layouts and
fixture-specific text via knitr. The comparison pages use ordinary
package prints. The actual twelve sources have no substitution code.
The unchanged no-execution receipt control and financial comparisons
from the earlier checkpoint still apply. The new walk-forward lookup
links the first test fill (five DEMO_01 on 4 March 2019) to the
1 March decision. The rotation table values both portfolios at the
same Monday marks and makes no Tuesday quote claim.

**Rendered checks.** Same toolchain as below. Verified the private
namespace on load and matched the parsed visible code to all 91
chunks in the twelve articles and to the corresponding code in the
three proposals. Local files, fragment links, folds, sender recipe,
composition caption and alt text checked. Static Edge views included
the refusal at desktop and 390 CSS pixels, plus narrow gallery,
portfolio, held-out example, chart and cash table. The decision block
fits. Long code, wide tables and existing print detail can scroll.
Checked all 155 files against the review ZIP. No external publication.
No frozen qualification, full-site render or new receipt campaign.

**Discovery follow-up at 91634f20.** Replayed the Reading a Run setup,
refusal filter, selection and closure in a fresh vanilla session on
the same installation. After closing both handles,
`tibble::as_tibble(refusals)` preserved all 23 fields and both rows
from the 1,260 DEMO_01 decisions. Filtering after conversion gave the
same result. Converting the four-column selection retained exactly
those names in order. This checks the guidance for the current reader.
The proposed console changes still await an installed candidate.

## Returned values and selected checks

| Source | Chunks | Observations on this installation |
| --- | ---: | --- |
| [Quickstart](quickstart.qmd) | 7 | DEMO_02, 26 Jan 2018 → 29 Jan, BUY 10 at 65.52536585. DEMO_01, 14 Dec 2021 → 15 Dec, no fill, insufficient cash. Both starting holdings zero and targets ten. |
| [Strategy Basics](strategy-development.qmd) | 9 | Pulse targets 0 and 10. First DEMO_01 purchase moved from 1 to 15 February. Both rules recorded seven buys and five sales. |
| [Portfolio Targets](strategy-authoring-tools.qmd) | 8 | DEMO_02 targets 15, 11, 8 and 15. Two held, nine bought. Overlapping keep and zero weight raised the expected strategy-result condition. |
| [Reading a Run](metrics-and-accounting.qmd) | 16 | Two instrument refusals, 16 overall. January ledger +10 and −655.25 rounded. Recomputed 87.65% return, −7.08% drawdown and 728 closed trades matched the summary within 1e-10 before rounding. |
| [Experiment Store](experiment-store.qmd) | 12 | Reopened renamed copy with original removed. Identical decisions and fill. Only the working copy acquired revised prices. Same ten-share target and cash, revised cost 700, filled. Both files could be renamed after closure. |
| [Indicators](indicators.qmd) | 6 | No SMA on 25 January, both ready on 26 January. Verified adapter ttr_sma_20, 20 bars, provider attested. |
| [Import](data-input-and-snapshots.qmd) | 5 | CSV with trailing Z, 130 bars on two instruments. Reopened and verified. Both split representations worth 1,000, only the as-traded price passed the screen. |
| [Execution](execution-semantics.qmd) | 6 | AAA missing execution bar, BBB unfunded, nine requested, zero held, one cash refusal on a complete run. Reopened diagnostics recovered both outcomes. |
| [Comparison](research-workflow.qmd) | 4 | 12 fills each. Instrument counts 3/9 became 9/3. Account changes +14.32 and −0.49. |
| [Reproduction](reproducibility.qmd) | 5 | Fresh ID, 12 fills. Fills and equity paths identical after excluding IDs. Qualified call identified dplyr as a direct dependency. |
| [Sweep](sweeps.qmd) | 4 | Three completed settings, one preview row. By window, Sharpe ratios 0.94, 0.55 and 0.85 rounded. Promoted the pre-specified five-day case from the complete sweep. |
| [Walk-forward](walk-forward.qmd) | 9 | Eight rows over two folds, four intentional training failures, two observed tests. Fold 1 selected six days at quantity five. Training 3.77, test −1.14. Reopened test ID matched. |

**Cash and receipt controls.** 14 December close equity 17,733.21,
positions 16,978.65 (95.7%), cash 4.3%. No sale on 15 December.
10 × 110.68635021 − 754.55539518 = 352.30810692 (rounded inputs
shown here). The guide computes before rounding. Reused the
[receipt control](https://github.com/blechturm/ledgr/blob/ee01b6e8/dev/audit/ws12/evidence.md).
Counted 1,260 calls in creation, zero without the sender rule at
receipt and 1,260 on the explicit alternative. The received file
remained byte-identical throughout. Four focused summaries matched
the stored overview.

**Other probes.** Applied [six repairs](visible-setup.patch) only to a
scratch archive. Parsed the R chunks, ran and verified the two snapshot
recipes, the private-script path through its pulse check, four-candidate
objective through 16 criterion rows, and both corporate-action examples
including cleanup. These are targeted checks. The rest of the long
articles remain for the final run. All four [help examples](help-proposals.md)
ran separately with only ledgr attached. A history cutoff returned
11 and 12, promotion bought two shares, the selected February run
bought two, and trusted recovery reproduced the original fill.

## Earlier private preview

One article per process using pkgdown 2.2.1, Bootstrap 5.3.8, Quarto
1.6.42 (R package 1.5.1), knitr 1.52, rmarkdown 2.32 and Pandoc 3.4.
Used the package DESCRIPTION and extra CSS in scratch, a six-page
navbar, local source links and a Pandoc index. Verified the private
namespace on load. Compared rendered R expressions to source, including
folds. Checked local links, anchors, assets and chart caption/alt text.
Static Edge checks covered the chart at desktop and 390 CSS pixels
and the three new article openings at 390. Wide code and console
blocks scroll. External links, interactive navigation, installed routes
and full-site freshness remain for the integrated pass.

**Figure provenance.** Inspected the light and dark palette, theme and
manual scales in [plot-theme.R](https://github.com/blechturm/blechturm.com/blob/main/R/plot-theme.R)
(blob `62f0d1fc5aaa0876136ea3752ee28f2f567ec7ac`). No root LICENSE,
LICENSE.md or LICENSE.txt was available. Used the maintainer-specified
colours and publication conventions in an independently written inline
ggplot2 chart. No helper copied or sourced and no runtime website access.
The local ggplot2 binary targets R 4.6.2. The final namespace-qualified
calls rendered on R 4.6.1 without the attachment warning.
