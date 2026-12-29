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
> These prices come without distribution records or a declaration of
> how the prices were adjusted. Returns may omit dividends or count
> them twice. See [Cash Distributions](https://blechturm.github.io/ledgr/articles/corporate-action-cash.html)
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

Add the following to the numbered rebuild guidance, avoiding duplicate
entries already owned by a cut.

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

Check the schema number, result shapes and replacement steps against
the final changes, including Cuts 64 and 68. The [standing release
wording proposal](https://github.com/blechturm/ledgr/blob/5649348a/dev/audit/ws12/README.md#p4-wording-for-the-lead)
remains with the lead.
