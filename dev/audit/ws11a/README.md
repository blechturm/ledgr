# WS11a · What can a researcher see?

Role: evidence for the [inspection audit](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
Status: Round 1, 2026-12-22, release/v0.3.0 at `54fc8c27`
Authority: observations and questions for the maintainer. No API decision.

[Round 3 (2026-12-26)](round3/README.md) · [Round 2 reconciliation](round2.md) · [JSON representation audit](json/README.md) · [Browse the console gallery](gallery.md) · [Look up a method or export](inventory.md) · [Repeat the audit](#reproduction)

**The backtest print already distinguishes three easily confused outcomes.**
Following the clue to a particular decision is harder. Start with the three
runs below, then try finding the candidate that failed and the reason a
colleague promoted a strategy. Each link opens an actual console capture.

## Three books that finished at $100

Each started with $100 and no shares. AAA closed at $45, opened at $60
and stayed there. The first target was zero, one or two shares. Subsequent
decisions held the position. Fees were zero. All three printed 0% return
and zero closed trades. Their names describe the fixtures and are excluded
from the evidence for distinguishing them.

| Book | Exposure at end | Cash refusals | First decision and result |
| --- | ---: | ---: | --- |
| [Flat](gallery.md#flat) | 0% | 0 | [Target 0, no change](gallery.md#flat-focused) |
| [Open position](gallery.md#held) | 60% | 0 | [Target 1, bought one](gallery.md#held-focused) |
| [No fill](gallery.md#refused) | 0% | 1 | [Target 2, insufficient cash](gallery.md#refused-focused) |

The two-share order needed $120 at the open. The [run list](gallery.md#books)
shows identical performance. The [single book](gallery.md#refused) points
to diagnostics. At 80 columns, the [diagnostic table](gallery.md#refused-diagnostics)
abbreviates the reason. Even a [single decision](gallery.md#one-decision)
has 21 columns. Neither width shows its execution reason as a cell.
The following expressions expose both the reason and the two dates.

```r
why <- ledgr_run_explain(bt, "AAA")
why[, c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason")]
rows <- ledgr_results(bt, "diagnostics")
as.data.frame(rows)[rows$stage == "execution",
                    c("decision_ts_utc", "execution_ts_utc", "reason_code", "target_after_risk")]
```

[Execution row](gallery.md#refused-timing) · January 6 decision, January 7
attempt. A zero target establishes the request. A motive still needs
evidence from the author.

## Findings for the next round

Priorities below are provisional. A successful public recipe is the control
for any proposed alternative. The independent researchers should see only
their own assignment and inputs before saving a first account.

| Question | Observed on this build | What to investigate |
| --- | --- | --- |
| A. Can I reproduce the inputs? | A [three-bar development test](gallery.md#test-median) gives 14 on Jan 10. The missing Jan 9 session means Jan 10 is [not ready without carry](gallery.md#values-raw), but [14 with default carry](gallery.md#values-default). [History info](gallery.md#history-info-raw) reports the requested window ready with a zero-observation minimum. That does not make every cell valid. | Ask for the dates and inputs behind a value. Compare the [refusal on a snapshot-only pulse](gallery.md#unbound-history) with the experiment-bound recipe. Keep the two-band alignment and warm-up question for independent work. |
| B. Can I explain a missing trade? | The refusal count and exposure work. The [focused columns](gallery.md#refused-focused) and timing join above require knowledge of field names. [Sizing](gallery.md#sizing) separates unavailable intent from an actual zero. | Test whether a reader follows the hint and can identify the primary cause across rotations. Keep decision and execution dates distinct. |
| B. Can I trust the return? | The [incomplete book](gallery.md#incomplete) reports +6.67% through Jan 8. [Completion](gallery.md#incomplete-completion) gives the requested end of Jan 15. [Valuation](gallery.md#incomplete-valuation) identifies the first unpriceable holding on Jan 9. The [run list](gallery.md#incomplete-list) warns about prefix returns. | Preserve those caveats when compressing a display. The [ordinary valuation](gallery.md#valuation-summary) is inapplicable. Missing corporate actions remain visible on both paths. |
| C. Does a hidden failure disappear? | [Four visible rows](gallery.md#truncated) all succeeded. The footer still reports one failure in 16. The [failed](gallery.md#failed-only) and [successful](gallery.md#successful-only) subsets recount correctly. The [candidate](gallery.md#failure) shows status. The [error message](gallery.md#failure-reason) lives on the sweep. | Keep the footer. Test discovery of the failed row and its cause. The unfiltered two-candidate sweep also prints a 423-column line of hidden field names. |
| C. What was tested? | [Walk-forward](gallery.md#walk) shows two training evaluations, one test and a short-window warning. The winner appears at 120 columns and is hidden at 80. [Candidate two](gallery.md#winner) earned +1.2% training and −1.2% held out. The [test label is a run ID](gallery.md#fold-outcomes). One has no test result. | Check joins across multiple folds and feature parameters. Keep unevaluated, failed and zero separate. The manual promotion below is a different exercise. |
| D. Why did the author choose it? | For one manual promotion the [handle](gallery.md#promotion) and [by-ID](gallery.md#by-id) reads returned identical objects. Printing either generated 567 lines, one 1,782 columns wide. [The note](gallery.md#note) takes one line with `context$note`. | Test discovery of the note without assuming the ranking tells us the author's reason. Keep the ability to read by ID without building a handle. |
| D. What ran on the copy? | A verified [copy](gallery.md#reopened) opened with TTR absent. Its [equity](gallery.md#copied-equity) and [explanation](gallery.md#copied-explanation) matched exactly. [Untrusted source inspection](gallery.md#copied-source) showed the composed helper. [Run info](gallery.md#metadata) shows a feature-set hash. There is no public reader for the recorded preparation rows. | Prioritize the format 132 handoff below. Test an unaided recipient separately. |
| Across tasks. How much is useful at first glance? | The [backtest summary](gallery.md#refused-summary) takes 60 lines. [Corporate-action detail](gallery.md#corporate-actions) takes 98 at width 80 with no supplied events. A [ten-session matrix](gallery.md#matrix-raw) takes 111 and a [two-candidate panel](gallery.md#panel) 104. A [250-asset target](gallery.md#large-target) takes four. | Compare concise interpretation with access to full evidence. Line counts alone cannot establish that a workflow is broken. |

## Which readers overlap?

| Current path | What the caller gets and what a read entails |
| --- | --- |
| [Print](../../../R/backtest-results.R#L649), [summary](../../../R/backtest-results.R#L834) and [metrics](gallery.md#metrics) | Print and summary need the snapshot. Summary prints multiple sections and invisibly returns the backtest. The [numeric metrics](gallery.md#metric-values) are reusable fractions, with a separate [formatter](gallery.md#formatted). A request for metrics alone does not require the entire report. |
| [Fills](gallery.md#fills) and [result table](gallery.md#fills-result) | Both use the [fill extractor](../../../R/backtest-fills.R#L61) via direct access or [result dispatch](../../../R/backtest-results.R#L1221). Same columns, order, values and types here. The wrapper adds class and `ledgr_result_type`. Its [printer](../../../R/result-table.R#L69) displays a midnight UTC timestamp as a date, exposing price at width 80. The direct reader also matched after [reopening](gallery.md#reopened-fills). The [handoff guide](../../../vignettes/experiment-store.qmd#L475) calls it. |
| [Completion](../../../R/availability-results.R#L148), [valuation](../../../R/valuation-summary.R#L53), [actions](../../../R/corporate-action-results.R#L432) | Detailed completion checks the snapshot and counts refusals. Valuation can answer inapplicability from policy. Detailed valuation and actions use source evidence. Preserve focused reads and distinguish an absent event source from zero events. |
| [Results](../../../R/backtest-results.R#L1340) and [explanation](../../../R/availability-results.R#L687) | The seven result tables cover equity, returns, fills, trades, ledger, diagnostics and availability. Explanation verifies the snapshot and targets an instrument and optional UTC instant. A full table extraction performs different work. See the contract note below. |
| [Long](gallery.md#returns), [wide](gallery.md#wide), [panel](gallery.md#panel), [matrix](gallery.md#returns-matrix), [data frame](gallery.md#returns-frame), [xts](gallery.md#returns-xts) | Retained sweep data. Long and wide keep the structural first NA. The panel and its [projections](../../../R/sweep-retention.R#L494) begin Jan 7 with nine periods. Check time indices, attributes, classes and consumers before combining any of these. |
| [Promotion by handle](../../../R/promotion-context.R#L368) and [by ID](../../../R/promotion-context.R#L392) | One stored record, different entry requirements. The note is reusable directly. The [metric-context guide](../../../vignettes/metric-contexts-and-conventions.qmd#L253) also consumes the object. |
| [Pulse features](gallery.md#pulse-features) and [wide](gallery.md#pulse-wide) | Two shapes for the same interactive context. Compare their usefulness for single-date diagnosis and plotting. Historical requests need the correct experiment context. |

**Format 132.** [The store contract](../../../inst/design/contracts.md#L1854)
and [Cut 53 evidence](../../feature_parity/evidence/ldg3390/README.md#forms-decisions-and-stored-evidence)
distinguish the prepared kind, history, fields and carry from the configured
arguments, selected output, period, readiness and resolution version.
Registration versions come from provenance. [Feature contracts](../../../R/feature-inspection.R#L34)
describe supplied definitions. The [write](../../../R/run-resume.R#L47)
has no matching public read of `run_features`. In this example the strategy
used quantity alone although TTR SMA was prepared. Never infer usage or
motive from preparation, or attest a custom provider claim.

**Wording to reconcile.** [Contracts](../../../inst/design/contracts.md#L3386)
says explanation uses the same `as_tibble()` path. The current reader
uses [filtered diagnostics](../../../R/availability-results.R#L707)
and [filtered availability](../../../R/availability-results.R#L768).
Both diagnostic paths [share a decoder](../../../R/availability-results.R#L34),
consistent with the [filtered-read rule](../../../inst/design/contracts.md#L3368).
The copy check found no result divergence. Clarify the wording before
using it to justify any new full-table read. Also check the [schedule
help](../../../R/strategy-schedule.R#L40) against the [returned class](../../../R/strategy-schedule.R#L216).
[Snapshot summary](gallery.md#snapshot-summary) shows an open connection
during its query. It was [closed afterwards](gallery.md#after-summary),
as [the cleanup specifies](../../../R/snapshot.R#L332).

## Scope and next decision

The [earlier audit](../../../inst/design/ledgr_v0_2_3_spec_packet/ws11_surface_audit.md)
counted 182 exports at `cd056d51`. The two additions are
[adjustment basis](gallery.md#basis) and [saved sweep source](gallery.md#sweep-source).
All 184 have Rd aliases. The inventory maps them to source and counts
literal caller files. 39 have no match in the README or source vignettes.
That scan cannot establish external use. The prior private adapter evidence,
broker stub, real Sharadar rotation, crypto boundary, multiple folds and
full estimator recovery still need separate disposition. No private data
was needed for this pass.

All 61 registered print methods, both summaries, one formatter and the
pulse structure method have examples. The [fallback list](inventory.md#fallbacks)
covers observed classes, not every possible return variant. Of 156 cases,
46 emitted a line wider than 80 and 15 exceeded 120 at the respective
settings. These counts include repeated cases and local paths before
masking, exclude separately recorded conditions and measure logical lines.
They are diagnostic. Read costs above describe dependencies, without
benchmarking. Round 1 used no human sessions or independent assignments.

Use the unaided accounts to compare dedicated readers, selectable summaries,
structured reports and combinations. Preserve actual callers, optional
dependencies, read-only access and scoped reads. Record a disposition per
finding and examples of proposed changes after that comparison. Apply the
[scope freeze](../../../inst/design/ledgr_roadmap.md#scope-freeze) and
[inspection RFC trigger](../../../inst/design/rfc/README.md#inspection-reporting-api)
before WS11b. No reader removal, new syntax or follow-up cut is selected.

## Reproduction

Windows, R 4.6.1, installed ledgr 0.3.0, DuckDB 2.0.1, pillar 1.11.1,
tibble 3.3.1, TTR 0.24.4 and xts 0.14.3. The checked package sources
matched the release R files. Use three fresh processes. Supply absolute
paths for the repository, this directory and an empty scratch directory.
Keep the generated DuckDB and RDS files in scratch.

```text
Rscript --vanilla <audit>/capture.R <scratch> make
Rscript --vanilla <audit>/capture.R <scratch> read
Rscript --vanilla <audit>/render.R <scratch> <repository> <audit>
```

Use the installed package with TTR and xts for the first process.
For the second, expose the same installation and its imports with TTR
absent from all library paths. The author file is renamed before this
read. The script compares the original and copied equity and explanation
objects, checks that TTR stays unloaded, and compares file checksums.
Use the normal installation to render. [Capture](capture.R) evaluates
expressions at both widths and checks the economic contrasts, filtered
failure fixture and reader relationships. [Render](render.R) checks the
export set, help coverage and display examples, then regenerates the
gallery and inventory. Examples use synthetic inputs adapted from
[the earlier exercises](../../spikes/research_ux/design_inputs.md)
and [the incomplete valuation test](../../../tests/testthat/test-persistence-completion-evidence.R#L8).
