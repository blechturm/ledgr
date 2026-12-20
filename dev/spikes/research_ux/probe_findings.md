# Reading and investigating three ledgr strategies

On the Cut 39 development tree at `3e570a11`, three independently briefed agents used public R APIs, user-facing help and offline data. Each started with its own persona and tasks. Each then read a different author's strategy excerpt and a small scenario without running it, reading the other script, or seeing its outputs. The research question was whether a colleague could predict and verify a portfolio decision from the code. These are expert-agent observations from three small tasks. Human onboarding, frequency of problems and large-data latency remain open.

## Tasks and outcomes

| Persona | EDA and strategy task | Recorded outcome |
|---|---|---|
| [Tidy-data analyst](analyst.R) | Plot ten sessions of prices and an SMA from a sealed instrument. Change the slower crossover lookback and explain the first buy. | The plotted SMA used pre-window prices. Changing 8 to 15 moved the first decision from Jan 22 to Jan 24, 2019, and the fill from Jan 23 to Jan 25. [Plot](evidence/analyst-price.png) · [Fills and reconstructed averages](evidence/analyst.csv) |
| [Indicator author](indicator.R) | Check a custom three-session median across a missing bar, then trade two shares above a threshold and inspect the fills. | With price carry disabled, entry was 12 and exit was 9. Default price carry advanced the buy by a session to 17. Realized P&L was −6 and −16 respectively. [Session evidence](evidence/indicator.csv) |
| [Portfolio researcher](portfolio.R) | Check membership before and after a departure. Compare keeping and selling the holding, then reopen both runs to explain the rebalance. | Both books held 40 departing shares. Keep targeted 40 AAA and 48 BBB. Sell targeted 0 and 80. After AAA halved, Friday equity was 8,000 and 10,000 respectively. [Reopened results](evidence/portfolio.csv) |

## Grievance rubric

**Economic readability came first.** Could a second reader predict the target, its units, the next fill and the treatment of a missing or omitted name? We also asked about finding the right entry point, setup and repeated bookkeeping, feedback after changing one assumption, visibility of economically consequential defaults, tracing a surprising outcome, and reuse in ordinary R tables and plots. We recorded an attempted task, consequence and recovery for each grievance. Impact below describes these fixtures.

| Impact and task | Observed friction | How the researcher finished |
|---|---|---|
| High · checking a custom indicator | On day five the interactive tester returned 14 from the last three observed bars. The three-session experiment with carry disabled returned `NA`. The prototype produced a plausible answer under different input rules. | Checked the indicator on an experiment-derived pulse. The long history identified the missing input on day four and subsequent warm-up. |
| High · predicting a fill | The default policy can carry a close for five expected sessions. With the identical median and strategy code it changed entry and P&L. | Ran the same experiment with an explicit no-carry policy and compared actual fills. |
| Moderate · diagnosing missing values | An all-history feature read with the default admissibility filter produced zero rows despite five finite medians in the series. | Used `min_observations = 0` and long layout to keep all ten sessions visible. |
| Moderate · plotting a sealed instrument | The direct snapshot pulse showed one date. The ordinary route to the price and feature series required an experiment, cutoff, separate history reads and timestamp alignment. | Combined the two ordinary R columns and plotted them with ggplot2. History metadata confirmed the earlier warm-up. |
| Moderate · moving between dates and timestamps | A Date cutoff in the history example failed on the analyst's bar-native fixture. On the indicator author's declared calendar, a Date worked for pulse inspection but the same Date in the run explanation found no decision. | Used the exact bar timestamp or decision close appropriate to each fixture. |
| Moderate · explaining a fill | The fill timestamp and recording timestamp both identified the fill day. The explanation supplied the target and feature identity. The numeric averages required another read. | Linked the fill to its execution diagnostic by event sequence, used the diagnostic's decision time for the explanation, and reconstructed both averages at that pulse. |
| Moderate · explaining a whole rebalance | The availability table had membership and held flags. Passing both instruments to `ledgr_run_explain()` failed because it accepts one ID. | Bound per-instrument explanations and joined actual next-open fills for the fixture. The reopened rows distinguished a deliberate hold from an executed sale. |

## What survived a blind read

- **Crossover:** the reader predicted targets 0, 1, 1 on days four through six and the first buy of one share on day six at 13. A separate six-bar run confirmed it. The comparison and finite checks read directly as R. The reader needed ledgr's conventions for target units and execution time.
- **Median:** the reader predicted the first post-gap median of 18 on day seven, the buy on day eight at 12 and the sale on day ten at 9. Confidence was moderate because session adjacency and the consequences of exclusion had to be inferred.
- **Leaver:** the reader predicted both target vectors and both final equities. Their uncertainty was whether kept exposure reserved capital and whether sales funded the same rebalance.

**Interpretation.** The three readers could predict the decisions when given the inputs. The authors spent more effort establishing which inputs and clocks ledgr actually used. Prioritize a table for inspecting prices and indicator values under the experiment's gap policy, then a short path from a fill or a rebalance to the decision that produced it. The successful scripts and their intermediate columns are examples to preserve when comparing future designs.

## Reproduction

From the repository root with this ledgr build installed and dplyr, ggplot2 and TTR available, run `Rscript dev/spikes/research_ux/check.R`. [The runner](probe.R) also accepts an output directory to write fresh CSVs and plots. The first wave's three CSVs reproduced exactly. The [checker](check.R) with `--gut` forced both leaver policies to sell in a scratch copy. It failed on the keep rows, showing a sale of 40 AAA and Friday equity of 10,000. The shared runner now includes the [second wave and design inputs](design_inputs.md).
