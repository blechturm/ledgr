# Copy for shared surfaces · preparation only

Route through the release lead. M1's README correctness changes take
precedence. Keep the existing installation block pending the coordinated
homepage check. Use the same introductory copy and the same executable
source for README and homepage.

## README opening

A strategy asked for ten shares. The account was worth more than
$17,000. Why didn't the purchase go through?

ledgr is an R package for testing rule-based portfolios against
historical data. Start with daily, long-only strategies that decide
at the close and try to trade at the next open. Keep the data and
the run together so you can return to a particular decision, check
the available cash and see what actually traded.

Bar data can't tell you where an order would have stood in a live
queue. If a study depends on changing membership or when a price
became available, bring that evidence with the prices.

**Example placement for the lead.** Follow the existing install
instructions with the closed-file recipe from [Experiment Store](experiment-store.qmd)
through `read-purchases`, then its explicit close calls. Keep the first
strategy visible. The following copy belongs immediately after the
reopened decision. Reconcile this with the M1 witnesses for short
targets and unaffordable purchases before knitting.

> The run finished. On 14 December the rule wanted ten shares of
> DEMO_01. At the next open the account lacked the cash to buy them.
> The holding stayed at zero. You can recover that explanation after
> closing the original run.
>
> Start with [Quickstart](quickstart.qmd), follow the money in
> [Reading a Run](metrics-and-accounting.qmd), or
> [open a colleague's copy](experiment-store.qmd#whats-in-the-file).

**After the overview.** Replace the positional wording in README.Rmd
169–176. The same issue in the current Quickstart is resolved in its
draft. Retain the link to Cash Distributions.

> This account started entirely in cash. Compare that balance with
> final equity. A purchase can leave an open position, so the
> closed-trade count needn't match the number of fills. The example
> assumes zero trading costs.
>
> Check **Data limitations** before interpreting the return. The
> example provides no economic events and leaves price adjustments
> undeclared. For real data, check which events the prices reflect.
> See [Cash Distributions](https://blechturm.github.io/ledgr/articles/corporate-action-cash.html)
> before using real data.

## Discovery in README and package help

> Start with `?ledgr`. Use `vignette(package = "ledgr")` to list the
> installed guides and `vignette("quickstart", package = "ledgr")` to
> open the first one. In Rscript, `system.file("doc", package = "ledgr")`
> gives the directory. To locate one guide without opening a browser,
> supply its HTML filename. For example, use
> `system.file("doc", "quickstart.html", package = "ledgr")`.
> If this returns an empty string, the guide isn't installed. You can
> still use `?ledgr_run_explain` and the examples in local help.

For package help retain the named paths for Strategy Basics, Reading
a Run and Experiment Store. Pair the vignette ID with the matching
HTML filename. Link signal and pulse help to Strategy Basics and
Indicators. Verify these paths against the certified archive before
removing any current guide.

Insert the certified archive name, acquisition link and tested install
command when WS13 confirms the artifact. Preserve the existing
[discovery contract](../../../inst/design/contracts.md#contract-documentation-discovery)
until both routes pass. The local authors' preview is separate from the
certified guide bundle.

## Proposed navigation

Keep the [R2 destinations](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed_v2.md#7-article-disposition)
and existing URLs. Put [When results surprise you](help-proposals.md#when-results-surprise-you)
on the article index.

| Section | Order or question |
| --- | --- |
| Get Started | Quickstart |
| Learn | Strategy Basics → Portfolio Targets → Reading a Run |
| How-to | Import and seal data, receive an experiment, prepare indicators. Follow with the existing task pages and the approved strategy patterns material. |
| Concepts | Why a target can differ from a fill, what a comparison establishes, leakage, selection integrity, metric conventions, research to production |
| Examples | Which portfolio minimizes estimated variance? What changes if I exclude instruments that disappeared? |
| Reference | Package help, then public operations by research task. Keep S3 methods with the objects they inspect. |
| News | Versioned changes and rebuild guidance |

Keep the three essays available. Retain the TTR redirect and preserve
the current guides until the offline tasks work. No path or test
change is implied by a title in this draft.

## Proposed NEWS wording

For the lead, against `c9ee62fb`. Add under **Sweeps and walk-forward
training**. Keep the integrated fold migration and gap refusal.

> - Choose explicitly from a sweep review with
>   `ledgr_candidate(review, 1L)` or supply a unique candidate ID.
>   Positions refer to the full ranking. A shorter preview doesn't
>   remove alternatives from the selection recorded on promotion.
>   Keep the original sweep to investigate failed candidates.
> - Keep the completion and error fields for every alternative when
>   selecting from a table. A missing score alone doesn't imply a
>   failed run. For `ledgr_objective_stable_region()`, removing the
>   middle of a grid doesn't make the remaining settings neighbours.
>   Trim only edges that leave a complete, contiguous grid with at
>   least two levels on every axis.

Under **Inspecting recorded decisions**, extend the existing
`ledgr_run_explain()` and reopening guidance.

> - Decision histories show the recorded reason codes together.
>   For example, a row with two reasons keeps both codes separated
>   by `|`. Beyond eight decisions, the tally covers the full result.
>   For a single decision `x`, use `names(x)` to find the fields and
>   `tibble::as_tibble(x)` to see the full row.
> - Reopening an incomplete run verifies the recorded snapshot and
>   checks the equity dates and stop against the original bar or
>   session calendar. A stop before the first valuation can leave no
>   equity rows. Opening the run never repairs its history.

Keep the existing Cut 67 refusal bullet and append this qualification.

> A `NULL` result for a known run means no promotion audit was stored.
> It cannot tell you whether the run was direct.

The integrated paragraphs on membership ties, DuckDB session settings,
varying parameters and history frames already cover Cuts 69, 70 and 66.
Avoid repeating them. Add this to the numbered rebuild guidance.

> `ledgr_facts_sessions_qlcal()` removed `provenance`. Use `source` for the
> feed and `source_text` for a note. In `ledgr_facts_sessions()`,
> `ledgr_facts_membership_intervals()`, `ledgr_facts_membership_snapshots()`,
> `ledgr_facts_trading_status()`, `ledgr_facts_lifetime()` and
> `ledgr_facts_equity_corporate_actions()`, replace row `provenance`
> list-columns with typed source fields. Link rows to the constructor's
> `source_metadata` table using `source_metadata_id`. Use
> `set_source_metadata_id` for a membership set. Rebuild the snapshot.

> Keep the original data, code and environment before changing versions.
> Rebuild incompatible snapshots and experiment stores with the matching
> software. Renaming a file does not convert it.

Retain the existing numbered release's required disclosure verbatim
while its upstream evidence condition applies.

> Halts and untraded sessions that a data source encodes as zero-volume bars carrying the previous close, as the reference Sharadar data does, are still read as observed prices: they can fill and they bypass valuation ageing and freezing.

Leave the format notice to Cut 64 and the export copy to Cut 65.
Reconcile the summary wording after WS136. The [standing release
wording proposal](https://github.com/blechturm/ledgr/blob/5649348a/dev/audit/ws12/README.md#p4-wording-for-the-lead)
remains with the lead.

## Saving runs and opening verified snapshots

These operations took longer in v0.3.0. Results and economics were
unchanged in the measured comparisons.

- In a series of 100 short saved runs, time per run was 0.64 s in v0.3.0
  versus 0.38 s in v0.2.2. Each saved run pays a fixed cost outside
  the simulation loop. To explore many candidates, use `ledgr_sweep()`
  and promote the ones you want to record as individual runs.
- A saved run in the handwritten Schur study took about 90 ms longer
  than in development build `19c05266`. The simulation loop itself
  showed no confirmed slowdown.
- For the first `ledgr_snapshot_open(verify = TRUE)` in a fresh session,
  median paired increases over development build `be7c1d87` were
  15.3 ms for tiny synthetic bars, 16.0 ms for tiny synthetic facts,
  476.0 ms for 800,000 synthetic facts, 7.1 ms for Sharadar with default
  threads and 10.9 ms for Sharadar with one thread.
