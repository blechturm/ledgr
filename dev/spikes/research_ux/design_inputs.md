# Design inputs from six research workflows

The [first wave](probe_findings.md) studied a crossover author, a custom indicator author and a portfolio researcher. The second wave gave three fresh agents job descriptions, offline tasks and the public package. They could use public help and articles. They did not receive the earlier findings or proposed interfaces. The fixtures deliberately exercised a handoff, multi-output indicators and parameter selection. They establish what happens in those situations. They cannot establish how often researchers encounter them or which API names people would discover unaided.

## Where to start for WS11

The [WS11 audit](../../../inst/design/ledgr_v0_2_3_spec_packet/ws11_surface_audit.md)
owns the follow-up. Read the [grievance rubric and blind code reads](probe_findings.md#grievance-rubric)
alongside the [roadmap tasks](../../../inst/design/ledgr_roadmap.md#research-ux-completion).
The primary question was whether a colleague could read the R and predict
what would happen to the portfolio.

| WS11 task | Starting evidence | Question to revisit on the release branch |
| --- | --- | --- |
| 1. Inspect a first trade | [Crossover](analyst.R) | Can the reader trace the first fill back to the decision and the two averages that triggered it? |
| 2. Validate an indicator | [Median across a missing bar](indicator.R) and [two TTR bands](technical.R) | Can the reader align prices and outputs while retaining warm-up rows and identifying the gap policy? |
| 3. Explain a rebalance | [Index departure](portfolio.R) | Can the reader explain both holdings together? The WS11 portfolio case adds weights, rounding and spare cash. |
| 4. Explain a missing trade | [Two zero-fill runs](evidence/handoff.csv) | With Cut 48's refusal count visible, how does the reader find the target, attempted price and resulting position? |
| 5. Evaluate a selection | [Walk-forward comparison](selection.R) | Can the reader identify the winner and distinguish its held-out return from an unevaluated alternative? |
| 6. Reopen a colleague's run | [Store-path and run-ID recipe](handoff.R) | Which facts can a second researcher recover, and where does an explanation require a strategy author's stated intent? |

The [prototype](paired/prototype.R) explores two ideas. `study_series()`
aligns reconstructed close and feature history for an experiment, and
`study_decisions()` joins recorded run evidence for one instrument. Both
names were provisional. The discussion also raised
`experiment %>% ledgr_explain()`: can the system give a useful starting
point before the researcher knows which instrument to inspect? Compare
that idea with the existing `ledgr_run_explain()` on a completed run and
Cut 48's run summary. The multi-asset case tests whether a reader can
follow a failed sale through to a refused purchase.

## What the second wave added

| Research job | Observed outcome | Difficulty and recovery |
|---|---|---|
| [Review two closed runs](handoff.R) from a store path and IDs | Both had $100, zero return and zero fills. One always requested zero. The other requested two shares on Jan 9 at a $45 close. The next bar opened at $60, so the order required $120. The recorded reason was insufficient cash. The strategy supplied no motive for the target. [Decision and execution rows](evidence/handoff.csv) | Run comparison established the tie. The per-instrument explanation supplied the target and refusal, while the execution diagnostic supplied price and execution time. The reviewer joined them by decision time on this single-instrument fixture. During fixture creation a comparison against the raw context timestamp silently missed the intended pulse until the author normalized it with `ledgr_utc()`. |
| [Bring a TTR Bollinger-band rule into ledgr](technical.R) and check it against direct TTR | Both bands matched the direct calculation across 65 sealed closes, including 19 initial missing observations. The first breakout at the Feb 14 close bought one share at 53.84 the following day. [Overlay](evidence/technical.png) · [Values and fills](evidence/technical.csv) | A bundle declared both outputs and the strategy read the upper band by name. History accepted one field per call. Default full-history selection excluded the instrument because of warm-up. The author read both bands separately with a lower minimum observation count and aligned them with sealed closes. Rounding at sealing mattered for exact comparison with TTR. |
| [Audit a walk-forward selection](selection.R) with two quantity variants | Training returns were +0.6% and +1.2%. Maximizing annualized return selected two shares, which returned −1.2% held out. The one-share held-out return was uncomputed. [Candidate evidence](evidence/selection.csv) | The session print clearly reported two training evaluations and one test. Showing both candidates in an ordinary table required matching parameters across differently labelled training and test rows. A parameter hash worked for this single fold and strategy-only grid. The first attempts also encountered a fold-list requirement, an end-date boundary and a refusal of cumulative total return as a selection criterion. |

## What to try

1. **A dated table for inspection.** Three workflows needed aligned prices and features or needed to inspect missing values. Use the existing indicator and history semantics. Compare a worked recipe using current readers with a prototype that returns requested columns together. Ask a reader to plot both bands and explain a missing cell. Check that zooming preserves the earlier warm-up and that the reader can tell raw, treated and reconstructed values apart.
2. **A direct route to execution evidence.** The analyst started with a fill, the portfolio researcher with a rebalance, and the handoff reviewer with an absence of fills. For that last case, a fill-based entry point is unreachable. Compare a compact refusal count and a worked diagnostic lookup with a joined decision-and-execution view. Give the reader the two tied runs and ask which tried to buy, when, and how much cash it lacked. The explanation should preserve any missing strategy motive.
3. **A selection review table.** This new need came from one workflow. Try a short example or a table prototype showing candidates, criterion, selected row, train result and whether the candidate ran on the test window. Ask a reader which claims the evidence supports. The unselected test cell should read “not evaluated.” A second task with multiple folds and feature parameters would test whether the same need persists.

Keep the flat strategy context, indicator bundle, target verbs and walk-forward print as comparison points. In a follow-up with human R users, give each person the same research question on comparable fixtures and vary the order of the current recipe and prototype. Save the R they would send to a colleague. Ask that colleague to predict the trade or explain the missing result before seeing the output. A simpler recipe that produces a wrong explanation loses even if it takes fewer lines.

The six CSVs can be regenerated with the shared [runner](probe.R) and compared with the [checker](check.R). The package used was the local Cut 39 build at `3e570a11`. These findings are research inputs for a maintainer brief.

The [paired study materials](paired/README.md) include a worked public-API recipe, the prototype and two gap-and-execution fixtures. The technical checks reproduced both routes. The human trial stopped before a paired comparison or independent colleague read-back was completed. Human readability and naming preference remain open.
