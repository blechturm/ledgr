# ledgr Horizon

**Role:** living. Active parking lot.
**Status:** working
**Authority:** Non-binding design memory.

This file holds design observations that are not ready for the roadmap, an ADR,
or a versioned spec packet. It is not a backlog and does not imply commitment.
`Open` contains non-binding parked ideas. `Historical redirects` preserves old
heading links after bodies move to `horizon_archive.md`; those stubs are
navigation, not active work or authority.

Use lightweight entries only:

```text
### YYYY-MM-DD [area] Short title

Freeform note.
```

Area tags:

```text
execution, ux, data, risk, cost, research, infrastructure, adapters
```

Do not add owners, due dates, priorities, acceptance criteria, or ticket
statuses. If an item becomes planned work, promote it into the roadmap, an RFC,
an architecture note, or a spec packet.

The [2026-12-20 audit](ledgr_v0_2_3_spec_packet/horizon_open_classification.md)
checked the open questions against the v0.3.0 development tree. Read the
paragraph below each dated heading for the remaining question. Expand the
original note for its rationale and alternatives. Its version estimates,
API sketches and descriptions of earlier builds are historical.

The [roadmap](ledgr_roadmap.md#next-release) sets scope. Its
[2026-12-22 research sequence](ledgr_roadmap.md#later-direction) takes
precedence over version estimates in the original notes. The
[RFC pipeline](rfc/README.md#rfc-pipeline) records accepted obligations.
H numbers identify notes independently of the macro plan's inventory codes.
The original classification covers H001–H100. The
[supplement](ledgr_v0_2_3_spec_packet/horizon_open_classification.md#supplement-2026-12-21)
records H101–H109. The [next supplement](ledgr_v0_2_3_spec_packet/horizon_open_classification.md#supplement-2026-12-22)
records H110–H125. The [December 27 supplement](ledgr_v0_2_3_spec_packet/horizon_open_classification.md#supplement-2026-12-27) covers H144–H145.
H126–H143 and H146–H150 await [v0.3.1 reconciliation](ledgr_roadmap.md#governance-consolidation).
The dated ML4T links illustrate that engine’s approach.

## Open

<a id="h150"></a>
### 2027-01-02 [research] How much drift can regular deposits correct?

With [dated deposits](ledgr_roadmap.md#external-capital-flows), how often
can an investor restore target weights without selling? Compare investing
each deposit at target weights, directing it to underweight holdings and
allowing a full rebalance. Hold the deposits, prices, targets and execution
assumptions fixed. Vary the deposit relative to portfolio value and compare
drift, turnover, fees and ending wealth. Keep personal policy experiments
in `ledgr-research`. See the [earlier portfolio design questions](horizon_archive.md#open-093).

What additional rules would withdrawals require when cash is insufficient?
Keep forced sales, retirement spending, inflation-linked savings, tax-aware
policies and broader financial planning open until a concrete use case
justifies extending the deposit model.

<a id="h149"></a>
### 2026-12-31 [research] Which economic events matter for an instrument?

When may ledgr say that missing economic events matter for a result, or that
they do not? The warnings in v0.3.0 assumed an equity backtest: a bitcoin run
was told about missing dividends. The wording became asset-neutral, because
nothing recorded today settles the question (maintainer, 2026-12-31).

- **Three states.** Evidence was supplied; evidence was not supplied; evidence
  is explicitly established as inapplicable. Today only the first two can be
  recorded. Who may state the third, and on what evidence?
- **Relevance.** How do asset class, research objective and economic events
  relate? A price-return study and a total-return claim need different events
  for the same instrument.
- **Event families.** Equity distributions, ETF distributions, crypto events
  such as staking rewards, forks and token migrations, bond coupons, and
  other effects specific to an asset.
- **Mixed universes.** Applicability per instrument rather than per run. An
  asset class the researcher declared must stay distinct from a default:
  `asset_class` in the instrument table is `"EQUITY"` when nobody states it.
- **Consequences.** What enters run identity for reproducibility, what each
  display discloses, and which total-return claims remain allowed?

Do not infer applicability from ticker symbols, metric calendars or defaulted
asset classifications.

Related: [accounting-critical economic events](#h064) owns the event types and
their accounting, and the
[spot-crypto readiness probe](rfc/README.md#spot-crypto-readiness) is the
first user outside equities. This item belongs to future multi-asset support.
It carries no implementation commitment.

<a id="h148"></a>
### 2026-12-31 [ux] Result presentation and read efficiency

Where does the time of a routine `print(bt)` go, and which of it repeats
work already done? A first breakdown on the version before the Cut 72
amendment (shared machine, approximate, repeated calls):

| Part of `print(bt)` | Quickstart run | 5,000 pulses, 9,997 fills |
| --- | ---: | ---: |
| Total | about 130 ms | about 390 ms |
| Accounting replay for the closed-trade count | 2 ms | 252 ms |
| Opening the store and checking the run | 48 ms | 44 ms |
| Reading the run's metric settings | 25 ms | 23 ms |
| Headline equity query and ledger-event read | 7 ms | 26 ms |
| Diagnostics, completion, actions, sizing | 35 ms | 33 ms |
| Formatting | 6 ms | 6 ms |

The first call in a fresh R process took about 280 and 660 ms. Printing an
already computed summary took 1 to 3 ms.

- **Closed-trade count.** The replay rebuilds all accounting for one
  number. Could an authoritative result from execution be reused, with
  exact semantics for partial closures, reversals, opening positions and
  corporate actions?
- **Shared equity retrieval.** Can headline metrics, valuation evidence,
  sizing evidence and financial metrics share one read? One read of 5,000
  rows took about 2 ms, so the gain may be small.
- **Diagnostic retrieval.** What does it cost to establish diagnostic
  coverage and the refusal counts for a routine overview, and when can
  valid evidence be reused without weakening an integrity guarantee?
- **Lightweight presentation.** Could the overview follow the materialized
  summary, which computes once and prints offline? Settle invalidation,
  reopened stores, consistency and memory cost before any proposal.
- **Latency users feel.** Should the consolidated benchmark infrastructure
  include common interactive result operations?

**Fold-derived aggregate trade statistics: the preferred direction to
investigate first (maintainer, 2026-12-31).** A sweep candidate already
keeps what the fold computed for each fill: closing quantity, opening
quantity and realized closing P&L. An ordinary durable run stores its
ledger events without those aggregates, so every later reader replays the
accounting. Could the canonical fold retain a small authoritative set for
durable runs too?

- Number of closing fills.
- Number of profitable closing fills.
- Aggregate gross realized P&L of closing fills.

They could serve closed-trade counts, win rates and average trade values in
`print(bt)`, `summary(bt)`, `ledgr_compute_metrics(bt)` and
`ledgr_run_compare()`. Examine the existing `run_diagnostic_summary`
mechanism as a precedent, and whether an existing persistence or
finalization step can carry them. Consider numerical equivalence,
interrupted runs, recovery, reconstruction, reopened stores, transaction
consistency, evidence integrity, execution overhead and any storage-format
change. The ledger and the canonical accounting semantics stay
authoritative: no second accounting implementation and no independently
maintained economic authority. On the 9,997-fill run above the replay is
about 250 ms of a 390 ms print, and the summary and metrics repeat it.

This direction follows the compute-once principle and should stay valid if
the accounting is extended to short selling and other transaction types.

Evidence from the [v0.3.0 feasibility check](https://github.com/blechturm/ledgr/blob/1f6825de9/dev/audit/ws136/print_cost.md),
for the closed-trade count without replay:

- **Counting sell fills** was exact on the runs tried, but only because
  short positions are refused today. The maintainer does not want an
  economic rule that depends on that.
- **Fill direction against a position rebuilt by summing recorded position
  changes** fails: with fractional quantities, rounding leftovers look like
  open positions (260 counted instead of 213 in one run).
- **Fill direction against the recorded `position_before` values** in
  explicit and compact execution diagnostics was not tested. It remains an
  unverified alternative. Those are positions recorded by the planner; the
  authoritative quantities are the lots the accounting applied. Keep the
  two apart in any assessment.

Weigh these by measured cost, researcher impact and maintenance burden,
next to the [v0.3.1 review](ledgr_roadmap.md#safeguard-proportionality) of redundant
defensive programming and repeated work. Recorded at the maintainer's
request of 2026-12-31 as investigation candidates. No implementation
commitment and no v0.3.0 scope.

<a id="h147"></a>
### 2026-12-30 [optimization] Membership proof inside the hold-generating statement

A history explanation now proves every decision pulse's ordered members
against its committed header in R, once per pulse. On 25 years of daily
pulses with about 500 instruments that costs about 0.3 to 0.4 s of a 2.7 s
read (2.2 s before Cut 64). Reworking the R check cannot recover it: the
parts that repeat are already reused, and held flags and positions change
on most pulses ([sizing](https://github.com/blechturm/ledgr/blob/c305a6485/dev/audit/ws3_ws9/cut43_gate/correction_sizing.md),
[findings](https://github.com/blechturm/ledgr/blob/faf90ade5/dev/release/v0.3.0/ldg3458_correction_findings.md)).

Could the proof move into the database statement that already generates
and proves the holds, so that the view publishes what that statement
proved instead of proving it again per pulse? It would change where the
proof sits, so it is a design question for the membership correspondence
decisions, not an optimization inside them. What would the statement have
to return for the view's axis, member and held flags to need no second
check? Does one consistent read still hold?

Parked by the maintainer on 2026-12-30 as a future performance
investigation when he closed the bounded LDG-3458 correction without
implementation and accepted the cost for Cut 64
([record](https://github.com/blechturm/ledgr/blob/e4799e3e8/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md)).
No implementation commitment and no v0.3.0 scope.

<a id="h146"></a>
### 2026-12-29 [infrastructure] Sustainable agent-assisted development for one maintainer

How can a single maintainer sustainably govern an increasingly
sophisticated project developed with several AI agents? Does
implementation throughput accumulate maintenance obligations faster than
they are retired? How much project knowledge must a maintainer or a fresh
agent reconstruct before making a change safely, and what does returning
after a long absence actually cost? Do development records, coordination
and verification grow in proportion to product capability?

How can independent technical challenge be kept while redundant
administrative work shrinks? Do agent-written proposals, reviews and
implementation plans drift towards unnecessary complexity, and how would
one recognise it? Which decisions should stay with the maintainer as the
project grows?

This note is non-binding and separate from the scheduled
[development-process review](ledgr_roadmap.md#process-review). Read it
with [governance consolidation](ledgr_roadmap.md#governance-consolidation),
[complexity containment](ledgr_roadmap.md#complexity-containment),
[H144](#h144) and [H145](#h145).

**Added by the maintainer on 2026-12-30, for the v0.3.1 governance review.**
Detailed performance attribution should become a release requirement where
necessary to establish correctness, evaluate a binding gate, explain a
material regression or support a specific public performance claim. Further
optimization research should remain in Horizon until a concrete engineering
decision requires it. This does not change the current governance process.
([record](https://github.com/blechturm/ledgr/blob/582413fd9/dev/release/v0.3.0/maintainer_instruction_campaign_deferrals.md),
section 9.)

<a id="h145"></a>
### 2026-12-27 [infrastructure] When does a changed citation mislead a reviewer?

After [governance consolidation](ledgr_roadmap.md#governance-consolidation),
which cases still require a reader to distinguish historical evidence
from a live instruction? Can a review recognise a valid range that now
names an unrelated rule, or a quoted amendment copied from another file,
without hiding genuine misdirection? Would comparing corrections against
the [review sample](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62)
help estimate how often a warning changes a decision? Which conflicts
found during the [v0.3.0 reading pass](ledgr_v0_2_3_spec_packet/macro_plan.md#design-consistency)
did the report miss?

<a id="h144"></a>
### 2026-12-27 [infrastructure] Which changes predict maintenance work?

The [automated checks](ledgr_roadmap.md#complexity-checks) are scheduled.
Which warnings predict follow-up repairs or repeated changes across owners?
How often do apparent cycles disappear after assigning helpers to their
logical owners? Would comparing like-for-like feature changes separate
recurring costs from a one-off migration? When does a shared validator
preserve refusal order more clearly than several local checks?

Compare the [execution guide](#h079) and [ownership examples](#h111)
with observed change patterns. Could [verification reuse](#h110) reduce
work without weakening trust boundaries? Would a [public interface
snapshot](#h113) catch a different class of regressions?

<a id="h143"></a>
### 2026-12-26 [ux] Selecting and grouping metrics for analysis

When do ordinary R operations on public results become awkward for
researchers comparing selected metrics across settings or folds? Could
a focused summary help while keeping per-candidate results visible by
default? Any aggregation would need an explicit grouping, statistic,
units and count of contributing observations per metric. How should it
disclose incompatible windows, carried state, warnings and missing scores?
Compare a recipe using the existing tables with the needs of
[reports](#h137) and [external analysis packages](#h073).

After the [WS11b exercise](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11b-public-workflows),
where would a settings table improve on public columns and ordinary R?
How could it retain conflicting parameter names and structured values
without suggesting that a plotting table is sufficient for promotion?

<a id="h142"></a>
### 2026-12-26 [research] Parameter sensitivity around a sweep optimum

Beyond the [WS11a public-API exercise](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-research-questions),
would a reusable diagnostic help distinguish isolated peaks from regions
where nearby settings give similar results? How should a neighbourhood
be defined for irregular grids, categorical choices or conditional
parameters? Consider gaps in coverage, failed evaluations and sensitivity
to the chosen metric. Local stability alone cannot establish out-of-sample
performance. Compare with [clustering by return path](#h040) and the
[visualization question](#h034).

**Private study from v0.3.1, 2026-12-28.** Can a cluster of strong scores
reflect where an adaptive search concentrated its budget? Would fresh
perturbations distinguish a plateau from a narrow peak at the same cost?
How often should the method withhold a conclusion? Compare observed,
deliberately sampled and model-predicted support in the
[private study](ledgr_roadmap.md#sparse-robustness). Keep parameter
sensitivity separate from variation across training seeds, regimes,
data vintages and execution assumptions.

<a id="h141"></a>
### 2026-12-22 [ux] Follow-up reads for inspection

Revisit a multi-series history reader if combining series is a recurring
task, a reverse lookup from execution time if the guarded recipe proves
awkward, or keyed and filtered trace reads if measured costs justify them.
[Inspection Section 10](rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#10-future-obligations-and-horizon)
leaves these open as possibilities alongside [Quarto](#h137) and
[Shiny](#h067). No implementation is scheduled.

The [v0.3.1 review](ledgr_roadmap.md#research-read-followups) can use
the [portfolio](../../dev/spikes/research_ux/portfolio.R) and
[indicator](../../dev/spikes/research_ux/technical.R) examples. When
would a joint view of positions, orders and cash explain more than a
series of instrument reads? How could a dated table preserve gaps, carry,
warm-up and the different information available at each decision?
Which steps still require knowledge of object layout once the
[public recipes](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-public-workflows)
are taught?

**WS12 examples, 2026-12-29.** The [executed examples](https://github.com/blechturm/ledgr/tree/dd2465123d4226402b196e817015e23acfdbd1dc/dev/audit/ws12)
explain a purchase and a cash refusal, then repeat the refusal at a changed
open. The [v0.3.1 review](ledgr_roadmap.md#ws12-workflow-evidence) receives
them. Should one decision explanation show the fill quantity, execution
price and fees? How can a reader establish the economic reason for a
refusal without joining several result tables by hand? Is a decision or a
whole rebalance the better unit of explanation? Any answer must keep
execution order, proceeds from earlier sales, transaction costs and
incomplete evidence distinct. Do the documented recipes remain preferable
once taught well? Do conversions between classed results, tibbles and data
frames still add needless steps for [analysis](#h143)? No particular reader,
including `ledgr_run_explain()`, is implied.

<a id="h140"></a>
### 2026-12-22 [research] Verifying experiment identity outside R

The [native representation synthesis, Section 10](rfc/rfc_native_representation_v0_2_3_synthesis.md#10-future-obligations-and-horizon)
leaves two possibilities beyond v0.3.0. If a recipient needs to verify a
fingerprint independently of R, investigate what they can check with a
published format. If researchers comparing experiments need to locate
changes inside a component, investigate a difference report on typed values.
Revisit each with a concrete recipient or comparison. Neither expands the
accepted validation and mismatch reporting duties. The first-CRAN policy
decision stays in the [pipeline](rfc/README.md#native-representation).
See also [replicates](#h138) and [additional value classes](#h139).

<a id="h139"></a>
### 2026-12-22 [research] More R parameter types

Which real strategy inputs would benefit from matrices, arrays, data
frames or ordered factors beyond the [v0.3.0 value scope](rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md)?
Include matrices and data frames captured directly by custom indicators
when a concrete workflow warrants revisiting D10. Consider dimensions,
names and ordering, equality and faithful inspection
in a copied file without loading user code. Avoid general object restoration.

<a id="h138"></a>
### 2026-12-22 [research] Explicit Monte Carlo replicates

Would researchers benefit from repeated draws for one effective candidate
within a sweep? How would they declare a replicate index, reproduce each
attempt and distinguish variation across draws from variation across
parameters? Consider selection and aggregation. Compare separate seeded
sweeps and [common random numbers](#h122). Renaming a candidate must
remain independent of its draws under the [v0.3.0 decision](rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md).

<a id="h137"></a>
### 2026-12-22 [ux] Quarto reports for saved research

Could a researcher turn a saved experiment into a shareable Quarto report
with plots and formatted tables, or embed just one section in their own
analysis? Try an equity curve, a candidate comparison and an explanation
of a missed trade. Which assumptions, provenance, selection limits and
warnings need to travel with each figure or table? What might a researcher
need to omit before sharing?

Explore optional rendering over the same [public R evidence](ledgr_roadmap.md#inspection-reporting-ux)
as the [interactive explorer](#h067). Keep the report independent of console
layout and usable without executing the original strategy.

<a id="h136"></a>
### 2026-12-24 [adapters] Read-only research inspection over MCP

Could a client without local R execution use the Model Context Protocol
(MCP) to compare saved runs or explain a missed purchase? What would it
gain over direct use of the [inspection API](ledgr_roadmap.md#inspection-reporting-ux)
or a [research browser](#h067)? Can it distinguish missing evidence from
a decision the strategy actually made?

Keep any candidate [companion](ledgr_roadmap.md#companion-boundary) local,
with bounded results from explicitly configured stores via public readers.
Exclude writes, arbitrary SQL or R execution, strategy runs and broker
access. Keep economic interpretation in ledgr. The [roadmap](ledgr_roadmap.md#agent-research)
leaves implementation open.

<a id="h135"></a>
### 2026-12-24 [ux] Skills for researchers using ledgr

Which failures remain after improving public help and examples? Could a
short skill show when to use a workflow, a plausible mistake and how to
check the result against recorded evidence? For example, can an agent
explain why promoting a sweep winner leaves validation outstanding?

How should an agent discover version-matched instructions without needing
the source checkout or maintainer guidance? Could [auditr](#h134) detect
stale examples, missed skill activation and unnecessary context? Compare
research workflows with [adapter development](#h133).

<a id="h134"></a>
### 2026-12-24 [research] Measuring agent research errors with auditr

Can the [post-release evaluation](ledgr_roadmap.md#agent-research) detect
a script that runs cleanly but uses today's constituents or lets a late
filing amendment change an earlier decision? Which outcomes can independent
checks establish from withheld fixtures, and which claims need human review?

Repeat matched tasks in fresh sessions with the same model, runner, inputs
and budget. Compare installed docs alone, improved docs, then the same docs
with skills. Track first-attempt and eventual correctness, silent errors,
replay, human help, time and tokens. Would a from-scratch R comparison on
the same economic questions isolate what ledgr itself contributes? Could
a separate inspection comparison establish whether [MCP](#h136) helps?

<a id="h133"></a>
### 2026-12-23 [adapters] Agent-friendly extensibility

Could a provider or community contributor use a coding agent to build
and maintain an adapter without routine help from the ledgr maintainer?
A subscriber should be able to supply a key, create a sealed snapshot
and start research. Keep eligibility, sealing and replay in ledgr under
the [companion boundary](ledgr_roadmap.md#companion-boundary).

Use the [independent agent experiment](rfc/README.md#pit-agent-adapter)
to learn what an outsider needs. Would a public contract, a short guide
with agent instructions, contrasting examples and runnable conformance
checks on synthetic data suffice? Would a package template or explicit
capability declarations reduce repeated work?

Which changes can automated checks catch when the API still works but
a field changes meaning? Providers can explain source semantics and
human reviewers can assess the evidence behind each claim. Could
[partners](#h132) maintain their own mappings while ledgr maintains
the shared checks? Explore whether the same approach would help
[other integrations](#h120) such as portfolio optimisers, model
interfaces, indicators and brokers.

<a id="h132"></a>
### 2026-12-23 [adapters] Developer access for maintaining a provider integration

Would a commercial data provider offer renewable full-history access
in exchange for maintaining an open-source R adapter? The
[roadmap](ledgr_roadmap.md#provider-partnerships) places the discussion
with Andy at StockFit on the second business day after the post-v0.3.0
pkgdown refresh is live and verified, with Sharadar second. Could we
agree on scope and retention rights then, reserving the seven-day trial
for when the [comparative spike](rfc/README.md#pit-provider-spike) is
ready to run?

Use [StockFit’s GE example](https://developer.stockfit.io/blog/point-in-time-fundamentals-api)
to ask which fiscal 2022 revenue figure a researcher could have used
at each decision. Can the SEC accession number and acceptance
timestamp explain each change? Can we distinguish a later filing from
a vendor correction or a change in normalisation? Which derived metrics
need recalculation, and how do split adjustments affect per-share values?

Compare with [Sharadar SF1](ledgr_roadmap.md#pit-inputs) on a late
filing that changes a value rank. Could worked examples, documentation
and feedback on data quality help subscribers use their own accounts
and API keys?

What would written permission cover for local snapshots, private
integration tests and publishing examples or derived research? Under
[StockFit’s terms](https://developer.stockfit.io/terms), what separate
permission would allow retention and reuse of sealed inputs for
regression tests after a trial or subscription ends? Keep
credentials and licensed rows out of public tests. Use synthetic
fixtures there. What separate rights would [sample data](#h131) need for
redistribution, including rows in a shared experiment file?

Would a non-exclusive pilot justify the [maintenance cost](#h120)?
Consider supported versions, responses to schema changes and how to
wind down support if access ends. Preserve editorial independence and
avoid open-ended support commitments. What would justify maintaining
both integrations?

<a id="h131"></a>
### 2026-12-23 [data] Real equity prices for offline tutorials

Could a small, frozen sample of daily OHLCV bars support a portfolio
lesson that benefits from real market history? Keep the
[WS12 demo spike](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-demo-project)
synthetic and independent of data access. A teaching sample makes no
claim to [survivorship-complete coverage](#h002).

Does [Taiwan's daily release](https://data.gov.tw/dataset/11549) have
a historical archive under the same [open licence](https://data.gov.tw/en/license)?
Compare [Korean equities](https://www.data.go.kr/data/15094808/openapi.do)
and their third-party share-alike terms with [IEX historical trades](https://www.iex.io/legal/hist-data-terms).
How would venue-only opens and volumes affect the example?

Trace rights from the original provider through derived bars, perpetual
CRAN and mirror distribution, and readers sharing a whole experiment.
Free access alone gives no such assurance. Exclude Yahoo data absent
explicit permission. Compare a compact package dataset with a separately
licensed download. How much history fits after compression, with source,
attribution, retrieval date, transformations and checksums preserved?
Document selection bias, currency, sessions, price adjustments and
corporate-action coverage before interpreting returns.

<a id="h130"></a>
### 2026-12-23 [research] Which session features help a ranking model?

The [panel design](ledgr_roadmap.md#session-features) keeps financial time
in core. Which [session coordinates](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#session-features)
do researchers actually reuse? Compare an ordinary month-end date with
the last scheduled trading session, a short session and the gap before
a long weekend. How much advance schedule evidence do vendors preserve?

A shared month-end dummy adds the same amount to every stock's score in
an additive model. Would an interaction with momentum change the
[within-date ranking](#h028) out of sample? Compare that with a tree
that can condition splits on the calendar. Can a worked example show
why a fixed 21-session cycle drifts relative to civil months?

<a id="h129"></a>
### 2026-12-23 [ux] A shared visual style for blechturm.com and ledgr

The [roadmap](ledgr_roadmap.md#pkgdown-alignment) schedules the pkgdown
refresh after v0.3.0 and before active promotion. Which visual cues
should stay consistent as a reader moves from a research article to a
tutorial and then to function help?

Try Georgia for prose and headings, system sans for navigation and
metadata, and monospace for code. Compare the publication's 720px reading
column with a wider layout for examples and reference tables. Try the
publication's paper and link colours in light mode (`#f8f8f8`, `#336699`)
and dark mode (`#1b1b1b`, `#6097ce`). Compare code blocks, callouts and
figures side by side. Keep pkgdown's sidebar for finding a section quickly.

Would the same choices help readers move between the benchmark report
and [companion sites](#h120)? Start with a few local theme settings.
Revisit a shared template only if maintaining them separately becomes
a problem.

<a id="h128"></a>
### 2026-12-23 [execution] Accounting and result reconstruction

The [long, narrow profile](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-50)
showed FIFO lot processing during execution and accounting replay when
reading fills. Which facts must a reader reconstruct independently?
Could related inspection calls [reuse verified results](#h110) within
one operation while preserving independent integrity checks, exact
answers and refusals? How would retaining additional facts affect
publication time, store size and peak memory?

**2026-12-31.** Does reconstruction workspace stay bounded by the chunk
size as a ledger grows? v0.3.0 measures lifetime process peaks and output
sizes at two ledger sizes, which cannot separate workspace from retained
output. An answer needs native and R workspace observed on its own.

<a id="h127"></a>
### 2026-12-23 [execution] Pulse context and strategy calls

Context construction and `$` access together appeared in about 14% of
samples in the [exploratory `10x7200` profile](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-50).
How much time goes to allocation, S3 dispatch and repeated feature lookups
inside a strategy call? Which immutable market inputs could the existing
API expose more cheaply while preserving causal visibility, isolation
between books and reproducible callbacks?

<a id="h126"></a>
### 2026-12-23 [execution] Feature preparation across wide universes

In the [exploratory `1166x252` profile](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-50),
feature series computation accounted for about 40% of all samples,
with TTR calls alone accounting for 12% of all samples.
How much of the surrounding work comes from segmentation, indexing and
allocation? Could a single book prepare
expected-session and terminal masks across the panel, then reuse immutable
inputs by index without changing point-in-time availability, bounded
history or indicator values? See [H117](#h117) for reuse across books.

**2026-12-31.** Across overlapping windows, how many computed feature cells,
masks and segments are distinct, and how many are repeats?

<a id="h125"></a>
### 2026-12-22 [research] Explaining differences between fresh strategy runs

The [reproducibility synthesis](rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#11-open-questions-obligations-and-speculation)
separates recovering code from matching a result. When a rerun differs,
would selected process settings beside the R version help explain why
without changing identity? Other possibilities include detecting workspace
methods for called generics, supporting specific formula specials or data
masks, and checking helper freshness against declared dependencies.

For the [investigative reproduction question](ledgr_roadmap.md#research-read-followups),
what evidence could link a new attempt to a stopped evaluation when
the original opening state or scoring window cannot be recreated?
How should the researcher see which assumptions changed without
implying eligibility for promotion or claiming exact reproduction?

<a id="h124"></a>
### 2026-12-21 [infrastructure] Detect same-version research package changes

Could ledgr recognize a locally rebuilt package whose version did not
change, including an edit to a private callee? Compare what a researcher
can establish from a source revision, build metadata or a content check
across machines and workers. A single exported function misses private
dependencies. What would work without embedding package source or promising
environment parity? [D4](rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d4-require-exact-direct-research-package-versions)
requires direct versions and disclosure of this limit for v0.3.0.

<a id="h123"></a>
### 2026-12-21 [research] Repeated-seed studies

How could a researcher repeat a stochastic experiment over a declared set
of seeds and inspect the distribution of outcomes without losing the run
behind each observation? Distinguish variability across realizations from
selection across parameter candidates. How should failed repeats, pairing,
selection and promotion be reported so that picking a lucky seed is visible?
See [shared draws](#h122).

<a id="h122"></a>
### 2026-12-21 [research] Common random numbers across candidates

When would it help to give different parameter candidates the same random
inputs for paired comparisons? Equal seeds alone can misalign draws when
strategies branch, skip pulses or use different calendars. Consider how a
researcher would declare the pairing, tell when it holds and distinguish
paired results from independent replications. [D3](rfc/rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d3-separate-evidence-identity-from-random-draws)
keeps candidate-specific draws for v0.3.0. [Ambient RNG detection](#h086)
is a separate question.
<a id="h121"></a>
### 2026-12-22 [adapters] Which indicators need a different treatment?

The [inventory](../../dev/spikes/indicator_compatibility/inventory.csv)
leaves 14 TTR and 11 talib functions needing individual treatment beyond
the [planned batches](ledgr_roadmap.md#indicator-coverage). Which justify
bespoke support? Compare guarding short nested calls such as TTR
`williamsAD` with exposing distinct readiness rows for talib `VOLUME`.
Consider the three TTR and five talib calls requiring additional inputs
separately. How should paired histories align when only one market trades?
Who supplies causal returns and time-varying periods?

Could the 61 candle patterns and confirmed pivots support a useful research
workflow? Preserve code polarity and settings. For `FRACTAL`, distinguish
the earlier extreme from the later bar when it becomes knowable. A chart
may mark the extreme. A strategy may act only on information already known.
The [accepted indicator contract](rfc/rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#16-later-obligations-and-handoffs)
covers all adapter forms of TTR DPO, SAR and ZigZag. If an upstream
release changes a function, would reviewed evidence on that version
justify lifting a refusal or restoring a bounded claim? No ongoing
monitoring or upstream submission is scheduled.

The [native corrections and verified adapters](ledgr_roadmap.md#indicator-numerics)
and [shared checks](rfc/README.md#external-indicator-obligations) have
moved into release planning. How often do exact ties, flat prices
or zero-volume stretches change decisions in real research universes?
Which near-zero denominators warrant a higher-precision reference?
Would sampled isolated-window checks on production runs catch enough
additional failures to justify their cost on large sweeps?

<a id="h120"></a>
### 2026-12-22 [adapters] Finding and maintaining companion packages

**Working title, 2026-12-23.** `ledgrwerks` is a possible name for the
companion family. Public package names remain open.

**ML integration, 2026-12-26.** The [private ledgr.ml experiment](ledgr_roadmap.md#ml-companion)
starts with v0.3.4 in `ledgr-research`. Which parts of the forest and recurrent
policy examples are reused enough to justify maintaining a package?
Where does an adapter still need private state, and what is the smallest
public operation that would remove that need? How much does optional
framework support cost in compatibility testing? Compare one package
with worked examples before considering separate torch or Python packages.

After `ledgr.crypto2`, which integrations would users install and upgrade
independently? Compare a worked example with a separate solver, model
framework or visualisation package. Look for actual reuse, heavy optional
dependencies and distinct release cycles. Keep selection diagnostics close
to the evidence they need while the public interface is unsettled.

The [indicator decision](ledgr_roadmap.md#c10-indicators) keeps certification
and both adapters in core. Would independent demand justify a technical
analysis companion for visual comparison, signal recipes or ML feature
sets? Try a worked example using only public ledgr calls. Revisit external
backend registration only if a real integration needs it and can preserve
certification, provenance and replay across package versions.

Would a `ledgr.recipes` companion earn its upkeep? Try ordinary
`recipes` and `timetk` first on [session features](#h130). Look for
repeated work around historical populations, neutralisation or
session-aware lags that public ledgr calls and standard steps leave
unresolved. Keep calendar resolution in core even if an adapter emerges.

Could one ecosystem page link tasks to compatible package versions,
installation instructions and runnable examples across pkgdown sites?
Try consistent naming and navigation before adding a metapackage. The
[C10 decision](ledgr_roadmap.md#companion-boundary) owns the dependency
direction and graduation rules.

<a id="h119"></a>
### 2026-12-22 [ux] A Quarto book and reusable research examples

Once several stages of the [equity example](ledgr_roadmap.md#research-series)
are stable, would readers benefit from a separate Quarto book on reproducible
investment research in R? The factor workflow offers a useful point to
reassess. Explore a progression from point-in-time inputs to portfolio
construction, selection bias, held-out evaluation and model provenance.

Could a versioned examples repository serve articles, chapters and larger
experiments without duplicating package tutorials? Try one small standalone
case that runs with public data or a synthetic fixture. Link the explanation
to a pinned revision and distinguish package calls from project helpers,
as in the [ML4T book guide](https://www.ml4trading.io/docs/backtest/book-guide/).
Keep essential teaching available offline even if the book never appears.

Where would [Diátaxis within pkgdown](ledgr_roadmap.md#teaching-scope)
stop working for readers? Try the task links across [companion sites](#h120)
first. If people still lose the path between packages or follow examples
for incompatible versions, would a separate Quarto portal with versioned
guides help? Could interactive cases let readers vary an assumption and
inspect a changed fill or rank? Weigh the teaching benefit against keeping
examples in sync. Keep package reference with each release and preserve a
runnable offline path.

<a id="h118"></a>
### 2026-12-22 [execution] Economic maturity and selective native acceleration

Which operations stay stable as ledgr adds short selling, leverage,
outstanding orders, intraday execution, corporate actions or new asset
classes? Could lot arithmetic, valuation, ordered cash scans, affordability
checks or reconciliation be accelerated independently of the policies
that supply their inputs?

Would the time saved after data transfers justify ongoing verification?
Could a new capability narrow an accelerator's use, or make it worth
retiring, while the same fold continues to work in canonical R? The
[former spot-FIFO implementation](horizon_archive.md#open-036) required
changes across eleven R files and assertions across eight test files.

If a kernel took zero time, how much faster could the whole run be
on each [workload](ledgr_v0_2_3_spec_packet/macro_plan.md#workload-costs)?
How much of that gain would remain after moving data into and out of
native code?

See [H094](#h094) for generation from R, [H077](#h077) for combining
planning and application, [H117](#h117) for shared preparation and the
[compiled execution route](rfc/README.md#compiled-execution-envelope)
for any implementation proposal.

<a id="h117"></a>
### 2026-12-22 [execution] Shared preparation and partial batching across independent books

How much repeated work can independent books avoid while retaining
strategy-first execution, the existing strategy API and one economic fold?

Which preparation steps, causal market inputs, feature projections and
valuation facts can candidates share with only one portfolio live per
worker? If numerical operations still dominate, could the same stage
implementation serve one book and several while preserving callback order,
candidate-local state, RNG and exact evidence reconstruction?

[WS3 and WS9b](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-43) provide
the measurement route. The [parked sweep architecture seed](rfc/README.md#sweep-architecture)
covers any future design decision. See [H089](#h089) for repeated episodes
and [H104](#h104) for incremental stage results. Use a prepared grid to
assess batching. [H007](#h007) covers repeated independent calls and
the extra evidence a durable book retains. [H126](#h126) asks what one
book could prepare more cheaply before considering reuse across books.

**2026-12-31.** What do worker start-up, staging of inputs, dispatch, and
the first against later jobs each cost? v0.3.0 measures workers end to end
only, so the dispatch cost is unresolved rather than small. Would jobs of
4 or 16 candidates recover it without losing memory or idle time?
Which exact shares of sweep and fold time belong to context, strategy
calls ([H127](#h127)) and diagnostics, and which could books share?

<a id="h116"></a>
### 2026-12-22 [ux] Additional teaching plots

Which illustrations would replace a table or paragraph and help a reader
predict a result? Revisit close-to-open timing, smooth and noisy paths
for the K-Ratio, in-sample rank by segment for PBO, SMA warmup, a session
timeline and targets before and after risk steps. Check what the
[retained examples](ledgr_roadmap.md#teaching-scope) already explain
before adding figures.

<a id="h114"></a>
### 2026-12-22 [execution] Extract terminal publication after the fold

Which local aliases, callbacks, counters or fill offsets still complicate
ownership after the [M1 review](ledgr_v0_2_3_spec_packet/macro_plan.md#fold-state-audit)?
Could simplifying stop handling preserve each stage's evidence and
counting rules without extra work on successful pulses?

**Partly promoted, 2026-12-22.** [Revision 42](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-42)
returns the [terminal publication spike](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike)
to v0.3.0. The experiment asks whether a publisher can consume completed
records once without copying whole buffers or retaining the hashed frame.
Shipping the extraction remains optional. [H104](#h104) concerns work
on each pulse. Can [H007](#h007) use the publication measurements to
separate diagnostic construction, durable writes and verification from
work repeated earlier in the run?

<a id="h113"></a>
### 2026-12-22 [infrastructure] Detecting changes to the public R interface

Once particular interfaces are declared stable, would a small reviewed
[compatibility snapshot](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/compatibility/test_stable_boundary.py)
of exports, formal arguments, defaults and promised result columns and
types make accidental changes visible? Which observable conditions
deserve the same treatment? Could a deliberate change show its rationale
beside the diff while leaving internal helpers and incidental print
formatting free to change? Preserve the [pre-CRAN policy](rfc_cycle.md#pre-cran-compatibility-policy)
and keep file migration promises separate.

<a id="h112"></a>
### 2026-12-22 [execution] Positions and pending trades across corporate actions

[Recipient settlement](ledgr_roadmap.md#equity-continuity) covers
entitlements and holdings. How should those rules extend to outstanding
orders once an [order lifecycle](rfc/README.md#oms-order-lifecycle) exists?

For a future share-changing action between the decision close and the
next open, which quantities, pending instructions, lot bases and marks
change together? Could a small table of [action sequences](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/test_corporate_actions.py)
cover a split, a distribution and a merger, including entitlement dates,
cash in lieu and a stale mark whose age must survive a unit change?
Compare continuous execution, carried state and replay while preserving
what was known at each decision.

If the second of two simultaneous actions fails, could a retry reveal a
partial update or double credit? [H076](#h076) asks how prices are stored.
This question concerns transitions in the account.

<a id="h111"></a>
### 2026-12-22 [infrastructure] Generated tests for accounting and causality

Which [accounting properties](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/property/test_pnl_invariants.py)
could small, seeded trade sequences check independently of the fold?
Try opening lots, partial FIFO closes, fractional quantities and fees.
Compare cash, remaining basis and realised P&L with simple arithmetic.
Could failures be reduced to a small replayable example with the seed
and inputs preserved?

Where should reordering instruments or scaling capital and quantities
preserve results? Exclude order-dependent cash allocation, rounding and
fixed costs where they break the premise. Could changing only later
bars reveal a change to an earlier decision? Compare a committed run,
reopened evidence and a matching sweep on shared outputs, including
cases with actual fills.

<a id="h110"></a>
### 2026-12-22 [research] Reuse verified evidence within one operation

The [v0.3.0 checks](ledgr_v0_2_3_spec_packet/macro_plan.md#research-validation)
cover candidate order and panel provenance. Unless integrated measurements
show material cost from repeated validation, the
[filter experiment](https://github.com/blechturm/ledgr/blob/899403b8873e5a9bdb84a1ec25aa4fce482cde46/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#research-validation)
stays here. Could one preparation per `ledgr_sweep_filter()` call reduce
hashes, serializations and candidate scans while preserving ordered
results, refusals and provenance? Where else would reuse save work?
Could retained equity and trades share candidate row boundaries?
Could DSR pass its verified panel directly to clustering while preserving
each diagnostic's own sample limits, numerical checks and errors?

For walk-forward research, could fold payloads use already checked fields,
task construction consume normalized seeds and candidate extraction reuse
the selected run verified in the same consistent database read? Keep
checks on new windows, scores, worker inputs and every linked run. A new
public call or store read needs fresh verification. Avoid shared caches
and public switches that bypass validation.

During [run preparation](#h007), which verified store metadata can a
helper receive directly while the same consistent read remains valid?
Where must a change of connection, transaction or source invalidate it?
Keep this question separate from the filter experiment above.

**2026-12-31.** How often do readers hit the proof cache, call the decoder
and use the rows they decode, and what do seed derivation and linked proofs
cost in promotion? v0.3.0 keeps user-facing timings and statement counts.

<a id="h109"></a>
### 2026-12-21 [research] External feedback and university teaching

When there is access to interested researchers, could a university exercise
use a redistributable file to teach selection bias, costs and missed trades?
Ask people what they last struggled to explain. Watch them inspect a result
without running a strategy, bring their own R functions and describe what
the file lets them share. Does that experience change how they would choose
a tool? Compare the appeal of reviewing a colleague's work with reopening
one's own. The [product review](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36)
suggests hypotheses. External recruitment, timed tests and adoption targets
are outside v0.3.0.

<a id="h108"></a>
### 2026-12-21 [infrastructure] Shared inputs and incremental snapshots

When would separate experiment stores, a local catalogue or shared,
read-only data justify the extra setup? Could each logical snapshot name
a complete set of immutable parts, reuse unchanged history and still travel
as one independent file? Compare whole files with partition reuse across
several qualified vintages, including corrections and removals. Measure
physical bytes, index costs, verification, concurrency and recovery before
choosing a layout. How would retention protect every referenced version?
Keep provider acquisition and canonical-build retention separate from the
choice of when to publish a research snapshot. See [H103](#h103) for
long-lived archives and [H107](#h107) for using a new vintage.

<a id="h107"></a>
### 2026-12-21 [research] Re-evaluate old experiments on a new data vintage

[Comparing vintages](ledgr_roadmap.md#research-consolidation) remains
conditional. Could a researcher select a collection, resolve the latest
eligible data once and create linked runs without changing old results? First reproduce
the original. Then hold code, parameters, warm-up, scoring interval and
execution boundaries fixed against revised history. Show incompatible inputs
and the first changed decision, fill or mark. Measure an extended window
separately. Selecting a new winner asks another question. A correction and
an extra session can cancel in final equity. How would the comparison
distinguish what the vendor supplied at the time from what a strategy
could know at each pulse?

The [v0.3.1 design](rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-default)
preserves the sealed input vintage. If a vendor silently edits or removes
a row between downloads, can we bound when the change first appeared?
When would retaining a history of captures justify the additional storage?

<a id="h106"></a>
### 2026-12-21 [ux] Selective research export, import and consolidation

Could a researcher send one run, several studies or a collection in a
clean, self-contained file with the full verified snapshot? Preview which
data, helpers, notes, linked sweeps and promotion evidence would travel.
What can be omitted without misleading the recipient or leaving recoverable
unrelated records? A reduced dataset raises a separate identity question.
Instruments never traded and earlier warm-up rows can affect decisions.

For matching verified inputs, how could a colleague's results be brought
back without losing provenance or overwriting colliding IDs? For different
data, see [H107](#h107). Copying the [current file](ledgr_roadmap.md#portable-experiments)
includes everything in it.

<a id="h105"></a>
### 2026-12-21 [ux] Organising and comparing a research workspace

When labels, tags, archive and run comparison become awkward, would
collections and a queryable R catalogue help? One benchmark could belong
to several collections without duplication. Renaming a folder should leave
execution identity alone. Which questions need lineage across a sweep,
a promotion and subsequent studies? Could users compare settings and find
the first different decision while recognising incomparable windows and
incomplete outcomes? See [H067](#h067) for an optional browser and
[H106](#h106) for sharing a selection.

<a id="h104"></a>
<a id="2026-12-21-execution-incremental-stage-results"></a>
### 2026-12-21 [execution] Incremental stage results in the fold

Could a stage return only the value it computed for this pulse while
the envelope keeps sole ownership of the run-long buffers? For example,
P5 could return one reconciliation row for the envelope to write by
index. Would that make ownership clearer without adding per-pulse copies
or moving economic decisions into the driver?

The [Cut 27 experiments](../../dev/spikes/explicit_state/README.md)
found repeated copies when passing the entire record through P5 or
writing through grouped environments. The row-only alternative remains
untested. It concerns work on every pulse. The
[terminal publication spike](ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike)
examines publication once after the loop.

<a id="h101"></a>
<a id="2026-12-20-execution-deferred-portfolio-weight-execution"></a>
### 2026-12-20 [execution] Deferred portfolio-weight execution

Could a strategy freeze weights at the close and leave quantities to a
later execution step, as in [ML4T’s opening intent tests](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/test_preopen_intents.py)?
Which venue or broker could accept that instruction before the auction
cutoff if the opening price is known only afterwards? What happens to the
basket when one open is missing or an order arrives late or goes unfilled?
[H043](#h043) asks how to author weights. This question concerns when
they become executable quantities.

<a id="h102"></a>
<a id="2026-12-20-research-portfolio-wide-discrete-allocation"></a>
### 2026-12-20 [research] Portfolio-wide discrete allocation

When would choosing lots jointly reduce allocation error enough to justify
a solver over rounding down or distributing spare cash by largest remainder?
Compare mixed quantity steps, fees and a shared budget using the same
decision prices. [ML4T’s rounding example](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/rebalancing.md)
illustrates the difference between a weight limit and realised exposure.
Even a feasible allocation at the close can be unaffordable at the open.
See [H032](#h032) for where a solver might live.

<a id="h103"></a>
<a id="2026-12-20-infrastructure-portable-experiment-archives"></a>
### 2026-12-20 [infrastructure] Portable experiment archives

**Scope clarified, 2026-12-21.** [Current-format portability](ledgr_roadmap.md#portable-experiments)
belongs to WS11. This question concerns what survives a schema change or
the deliberate omission of inputs. Would a plain-format record remain
useful without a compatible reader? See [H106](#h106) for selecting
research from a current store.

What could a colleague inspect read-only after the working store schema
changes? Could a verified, versioned manifest like
[ML4T’s result manifest](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/results.md)
distinguish a licensed input deliberately omitted from an empty table or
a damaged export? Which additional inputs and environment details would
make a rerun possible? Inspection alone need not imply store migration.

<a id="h087"></a>
<a id="2026-12-19-execution-fixed-point-quantities"></a>
### 2026-12-19 [execution] Fixed-point quantities per instrument

Would venue reconciliation require fixed-point quantity units? Sizing steps and
exact whole closes still operate on doubles.

<details>
<summary>Original note (H087)</summary>

Parked by the maintainer on 2026-12-19, during Cut 44's lot fix (LDG-3353).
Positions and lots are doubles, so a fractional history rounds, and the lot
kernel needs a dust cleanup and a whole-close rule to leave a sold-out
instrument flat. Holding each quantity as an exact count of the
instrument's smallest unit would make lot arithmetic exact and remove the
cleanup. Frameworks built for crypto or live trading do this, with integer
or decimal quantities and a per-instrument size precision; float-based
research backtesters mostly do not track lots closely enough to meet the
problem.

Open questions: R has no native 64-bit integer, so counts held in doubles
are exact only to 2^53 (about 9e15), which at 8 decimals caps a position
near 90 million units and so needs a precision per instrument; raw targets
are executed exactly today and would then round to that precision; the
stored ledger, lot book and run identity change format. Cut 44's quantity
steps are a first per-instrument precision. The natural home is the paper
and live trading arc, where quantities must match venue lot sizes exactly.
An RFC, not a cut. This entry authorizes no implementation.

</details>

<a id="h088"></a>
<a id="2026-11-27-research-learned-portfolio-transitions"></a>
### 2026-11-27 [research] Learned portfolio transition policies

Can a learned transition from current holdings to a reference portfolio improve
on a fixed policy after costs and out-of-sample testing?

**2026-12-26.** The [second ML reference workflow](ledgr_roadmap.md#recurrent-policy)
learns a target and adjustment speed. When does learning the speed add
anything beyond a fixed fraction or a no-trade band? How sensitive is
the result to starting holdings, the length of the gradient history and
the difference between simulated costs and realised fills? See
[H028](#h028) for fitting across windows.

<details>
<summary>Original note (H088)</summary>

The maintainer discussion of 2026-11-27 separates learning about the market
from learning how to act given a forecast or reference allocation. A
classical estimator (e.g. minimum variance on causal return history)
produces reference weights; an ordinary strategy-side function maps current
weights, reference weights and causal inputs to intended weights. A simple
example is `w_intent = w_current + alpha * (w_ref - w_current)`, with
`alpha` in [0, 1], on a consistent full portfolio axis including cash.
At zero the intended action is to hold, not to reconstruct rounded holdings.
A fitted policy might choose alpha from allocation drift, expected utility
improvement, estimated costs, signal stability and risk. Joint allocation
and transition optimization is an equally legitimate approach.

The ordinary composition scenario belongs to the existing U2 portfolio
construction and U3 helper-bundle RFCs (macro plan WS10/WS11a); no separate
controller API is needed merely for a future learning method. What remains
parked is the research: compare full rebalance, fixed partial adjustment,
no-trade bands, turnover/cost-aware optimization and a small fitted
state-dependent policy using identical execution assumptions. Direct
optimization of policy parameters against complete runs and walk-forward
evaluation may already suffice; establish its value before investigating
policy gradients. The fitting method is external to the strategy contract.

Prior art: [Moody and Saffell, Learning to Trade via Direct Reinforcement
(2001)](https://pubmed.ncbi.nlm.nih.gov/18249919/);
[Gârleanu and Pedersen, Dynamic Trading with Predictable Returns and
Transaction Costs (2013)](https://www.nber.org/papers/w15205). The latter
trades partially toward a forward-looking aim portfolio, not necessarily
today's static optimizer. These are research inputs, not evidence that a
learned policy improves ledgr's out-of-sample results.

This entry authorizes no implementation.

</details>

<a id="h089"></a>
<a id="2026-11-27-execution-incremental-simulation-sessions"></a>
### 2026-11-27 [execution] Incrementally controlled simulation sessions

Would externally stepped sessions justify a lifecycle for isolated mutable
books over shared causal inputs? The current run drives the fold to completion.

<details>
<summary>Original note (H089)</summary>

A possible future consumer of the common fold is a simulation session that
prepares immutable causal market inputs once, owns isolated mutable portfolio
state and advances to the next decision boundary when supplied an external
target. Reset, observe, step and finalization are illustrative lifecycle
operations, not accepted API names. This could support interactive strategy
debugging, repeated learning episodes and counterfactual action evaluation.
A conventional complete run with its strategy callback remains a valid
rollout; external step control is not a mathematical prerequisite for RL.

Any future design must use the same financial transition semantics, preserve
the P1/P2 causal boundary (never expose the private execution packet),
distinguish requested from executed actions, and account for scheduled skips,
next-open timing, corporate actions, risk, costs, affordability, terminal
outcomes and the final pulse. A decision-boundary observation must be frozen
against later mutations. Resets and any future branch/checkpoint operation
must isolate all mutable state, including RNG and output buffers; this is
not the retired durable pulse-resume feature. Retention and provenance must
remain consistent with the one-fold and exact-reconstruction contracts.
No new execution mode, alternative accounting engine or arbitrary
execution-policy callback is implied.

Evidence: [Cut 26 timing protocol](../../dev/bench/timing/protocols/cut26-loop-1/protocol.md)
and [WS46 timing record](../../dev/lean_core/parity/evidence/ldg3274/README.md)
(2026-11-27), eight paired measurements per cell. The development overlay
fold envelope runs 7,200 pulses on ten instruments in 2.46 s for crossover
and 4.93 s for the cost/risk/sizing workload (about 2,926 and 1,461
pulses/s); the separate pulse-loop medians are 1.82 and 3.81 s. This
supports investigating feasibility, not a measured RL throughput claim.
Observation materialization, frequent resets, dense rebalancing, model
inference and communication have not been timed in an interactive session.

The existing post-switch sweep-architecture seed can consider shared
preparation, isolated state, batching, worker reuse and retention without
implementing this lifecycle. A later evidence-led probe in ledgr-research
could compare a complete-run callback rollout with an externally stepped
session, exact economic parity, reset overhead and memory isolation.
[Gymnasium's environment API](https://gymnasium.farama.org/main/api/env/)
is interoperability prior art. No session API is authorized by this entry.

</details>

<a id="h090"></a>
<a id="2026-11-27-research-financial-rl-methodology"></a>
### 2026-11-27 [research] Financial RL methodology and R-native training

How could repeated episodes be evaluated without treating reused market paths
as independent observations? Training libraries and an R-native interface
remain exploratory.

<details>
<summary>Original note (H090)</summary>

Repeated historical episodes generate new portfolio states and action
outcomes, not new independent observations of the market. A small
price-taking investor does not change the historical price path. The
research question is whether a learned sequential controller adds value
over direct policy optimization and classical stochastic control given the
same predictive inputs, costs and constraints, rather than whether a large
network can memorize OHLCV history.

Possible investigations: first recover a known analytical trading policy
in a controlled synthetic environment, then vary signal persistence,
costs and nonlinear constraints; compare simple and learned transition
policies on strictly chronological historical holdouts. Cross-sectional
parameter sharing, synchronized multivariate block bootstrapping,
econometric simulations and counterfactual actions can expand the
experience available to a learner but do not erase dependence or model
misspecification. Counterfactual rewards are training-only; branch state
and next observations must reflect each action. Preserve untouched test
periods, selection history and model complexity comparisons. Connect to
the parked general ML-strategy preparedness and snapshot-scoped trial
accounting ideas rather than inventing parallel provenance.

Prior art: [Huang (2018), Financial Trading as a Game](https://arxiv.org/abs/1807.02787)
(action augmentation); [Jiang et al. (2017)](https://arxiv.org/abs/1706.10059)
(shared asset evaluator); [Giorgi, Herzel and Pigato (2024)](https://doi.org/10.1002/asmb.2825)
(analytical comparison and nonlinear simulation);
[Karzanov et al. (2025)](https://arxiv.org/abs/2502.02619)
(block bootstrap); [FinRL-Meta](https://github.com/AI4Finance-Foundation/FinRL-Meta)
and [TensorTrade](https://github.com/tensortrade-org/tensortrade) (environment
prior art). Published results are not independently replicated.

R-native training is a possibility using [torch for R](https://torch.mlverse.org/)
and [CleanRL](https://github.com/vwxyzjn/cleanrl) as a reference for a small
PPO implementation, validated first on a non-financial control problem.
Python remains an alternative through a compatible environment adapter.
Compare total training throughput and sample efficiency; avoiding
cross-language calls does not guarantee faster learning. A fitted-policy
adapter must identify the stored model, preprocessing, data cutoff and
training recipe; deterministic financial replay is distinct from
bit-identical stochastic model refitting. Training, reward and episode
policy belong outside the financial core; a separate experimental adapter
in ledgr-research is a possibility, not a package commitment.

This entry authorizes no implementation or dependency.

</details>

<a id="h091"></a>
<a id="2026-11-17-ux-instrument-inspection-charts"></a>
### 2026-11-17 [ux] Instrument inspection: price, indicators and fills on one chart

Should one instrument chart combine prices, indicators and fills? Distinguish
recorded values from indicators reconstructed later and specify warm-up and
fill placement.

**ML4T follow-up, 2026-12-20.**
Could an instrument view align a [recorded prediction, observed holding and fill](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/results.md)
at their respective decision, observation and execution times? How should
it show gaps without plotting zero, and distinguish supplied observations
from later reconstructions?

<details>
<summary>Original note (H091)</summary>

A maintainer discussion (2026-11-17) asked how a user plots one
instrument from a run: NVDA's bars, the strategy's own `sma_20`, its fills,
and a `sma_50` thought of after the run. It extends the
2026-06-13 visualization entry below.

What the package already offers:

- `ledgr_pulse_snapshot()` accepts an availability-aware experiment
  (R/pulse-snapshot.R).
- `ledgr_history_frame()` returns causal feature history in long layout,
  with missing and carried reasons (R/history-frame.R).
- Fills carry `recording_pulse_ts_utc` (R/backtest-fills.R), so a fill
  belongs on its execution session's candle.
- `plot(bt)` is ggplot2, with gridExtra when installed. ggplot2, gridExtra,
  quantmod and xts are already in Suggests.

Current bias:

- The interface is three plain tables, kept apart and joined only in the
  chart: bars, feature values and fills, each filtered by instrument and
  window. Indicatively `ledgr_bars()`, `ledgr_features()` and
  `ledgr_fills()`, taking a run or a snapshot plus `instrument_id`, `from`
  and `to`.
- No handle objects (an `inspect` or `window` object) unless a probe shows
  users keep repeating the instrument and the window.
- No backend registry and no chart specification.
- A run's own features (an alias the run declared) are distinct from an
  overlay the user defines now (a feature definition). A chart may show
  both, labelled as such.
- A display window must not change values on overlapping dates: a
  window's first value still uses its warm-up history before the window.
- Rebuild a run's features exactly from its configuration rather than
  store an indicator panel per run, as the per-pulse records decision
  does for traces.

Charting packages:

- ggplot2 is the default static chart: an ordinary ggplot users can extend.
- plotly and ggiraph are possible optional interactive layers.
- tidyquant and quantmod are worth an article example.
- lightweightchartR (TradingView Lightweight Charts as an htmlwidget,
  quantmod-friendly) looks like what users expect a market chart to look
  like. It is GitHub-only (arkraieski/lightweightchartR), not on CRAN. It
  therefore cannot be in ledgr's Suggests once ledgr is on CRAN. Its home
  would be a pkgdown article not built on CRAN, or a small sister package
  incubated in ledgr-research. Unverified: drawing several fills at their
  exact prices in one session, and widget size on a multi-year run.

First step (a probe per the spike protocol, no package change): in
ledgr-research, follow one NVDA trade end to end using only today's public
calls (`ledgr_pulse_snapshot()`, `ledgr_history_frame()`,
`ledgr_results()`). Draw it with lightweightchartR and with ggplot2. Include
two fills in one session and an SMA whose warm-up starts before the visible
window. Every bookkeeping step the user writes by hand becomes input for
the RFC. The interesting interactive test: click a Tuesday fill and see the
Monday decision behind it.

New user-facing semantics (run feature retrieval, retained versus rebuilt
values, window warm-up, fill placement on a candle) need an RFC first. This
is not v0.2.3 work, and it waits behind the fold-core cleanup and CRAN.

</details>

<a id="h092"></a>
<a id="2026-11-05-adapters-mizu-python-bridge"></a>
### 2026-11-05 [adapters] mizu: shared-memory sweep staging and a Python model bridge

Do measured worker copies justify shared memory for sweeps?

**Inference question promoted, 2026-12-23.** The maintainer scheduled a
[separate spike](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#inference-spike)
before v0.4.0 architecture acceptance. If a score depends on the portfolio
we actually hold, what does one synchronous cross-section cost through
`mizu` and `pymizu`? Would isolation or sharing a fitted model across
workers justify a companion adapter? Keep transport out of the strategy
definition. The sweep comparison cannot answer this question.

**2026-12-31.** How many bytes does a sweep really send to its workers, and
which action columns do they read? v0.3.0 records staged object sizes only.

<details>
<summary>Original note (H092)</summary>

mizu 0.1.0 (Posit, 2026-11-05) is a same-machine process pool for R and
Python over lock-free shared memory, by the author of mirai. It is
experimental, on CRAN under MIT, and runs on Windows through Win32 file
mappings. Its headline claims are about 0.8 us per task against about 100 us
for mirai, and zero-copy views for vectors and frames above 32 KB. Neither
claim was checked here. It suggests two uses for ledgr.

Sweep staging. Per-task overhead does not matter, because one sweep task is a
whole candidate run. Memory does: `ledgr_parallel_mirai_stage_history()`
serializes the history projection into every worker, so summed private
memory grows with the worker count. This is the earlier "mori as transport,
not hot lookup" entry. SPIKE-7 found that `mori::share()` crosses the mirai
boundary on Windows, but fold-like lookup was slower than with plain
matrices. mizu adds nothing here over mori with mirai. Revisit only with a
measurement of today's prepared-accessor fold reading shared vectors: the H1
sweep shape at 2 and 4 workers, bit-identical results, judged on summed
private commit.

Python model inference in a strategy. A `function(ctx, params)` that calls a
Python pool on every pulse works, but it has the wrong shape:

- the pool handle is environment state that preflight cannot fingerprint;
- the model weights are outside `strategy_hash`, so a retrained model reruns
  under the same identity;
- a model trained past the scoring start is lookahead that ledgr cannot see.

The ledgr shape treats a fixed model's output as a causal feature:

- it is computed in one batched call over the history;
- the model's identity goes into the feature fingerprint;
- a declared training cutoff is checked against the scoring range.

That is the feature-adapter shape planned for `ledgr_ind_ttr()`, or the
prediction-table route in item 3 of "General ML-strategy preparedness".
Multithreaded BLAS and GPU inference may not be bit-reproducible, and the
replay checks require that they are. For one batched call, reticulate is
simpler. mizu earns its place through process isolation, or when several
workers share one model. Either way this belongs in a sister package after
CRAN, not in the core.

This entry authorizes no implementation.

</details>

<a id="h093"></a>
<a id="2026-11-04-research-snapshot-trial-accounting"></a>
### 2026-11-04 [research] Snapshot-scoped trial accounting and snapshot-chain holdout

The [conditional validation work](ledgr_roadmap.md#research-consolidation)
raises a counting question. Should trials span snapshots, data revisions
or a whole search? [H038](#h038) asks what constitutes one selection session.

For [adaptive search](#h142), which proposals, repeat evaluations and
local probes affected the choice across sweeps? How should related trials
enter bias diagnostics without counting every probe as independent?

**Checkpoint selection, 2026-12-26.** If one [training path](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#fit-checkpoints)
produces four checkpoints and the researcher compares them all, how
should the dependence between those alternatives enter the trial count?
How could we tell which checkpoints influenced selection and which were
saved only for diagnostics?

**2026-12-21 follow-up. PBO across experiments.** Suppose a researcher
tries three ranking rules in separate sweeps, tests a hand-written variant
and chooses the best of all the alternatives by Sharpe ratio. A PBO
calculation on the final sweep alone misses part of that search. Could
ledgr use the snapshot's history to reconstruct the alternatives that
actually competed for that decision, including discarded candidates?

[Bailey, Borwein, López de Prado and Zhu, sections 2 and 5.2](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf)
describe a selection process over comparable trials. A shared file helps
find trials but cannot establish which competed. How would we distinguish
genuine alternatives from unrelated studies, repeat executions, promotions
of the same candidate and intermediate steps of a guided search?

Could the researcher inspect the proposed set, its selection criterion and
any omissions before forming a common, time-aligned return panel for
[`ledgr_pbo()`](contracts.md#contract-result-validation-diagnostics)?
What should remain unestimated when discarded trials, unsaved work or
missing returns leave gaps? A [selective export](#h106) of finalists alone
could conceal the search. Keep the broader history of data reuse visible
even when it cannot support one PBO estimate.

<details>
<summary>Original note (H093)</summary>

Maintainer direction (2026-11-04): extend selection-integrity evidence from one
sweep or walk-forward family to all experiments on a snapshot, and later across
a chain of snapshots. This extends the parked
[selection-session archive](#2026-06-09-research-selection-session-archive--evaluation-registry-is-parked-not-committed)
entry; its warnings still apply.

- The diagnostics scale differently. `ledgr_pbo()` (CSCV) needs one candidate
  family on a common return grid, so it stays family-scoped; experiments across
  a snapshot differ in window, universe and frequency and do not form one
  panel. Trial counting and `ledgr_dsr()` pool naturally: "how many things were
  tried on this data" is the honest deflation input, and
  `ledgr_effective_trials()` already collapses correlated near-copies, which
  answers most of the archive entry's overcounting concern.
- A snapshot chain adds holdout accounting. If snapshot B extends snapshot A
  with later data, the chain shows which periods any experiment had seen
  before a promotion, so a result can state that a stretch of data was never
  touched by selection. Comparing the overlap of A and B also exposes vendor
  restatements.
- Needs, none of which exist today: (1) snapshot lineage, a declared parent
  plus a checked description of how the overlap differs, since identity is
  content hash only; (2) every evaluation leaving a trace, including unsaved
  interactive runs, which changes the side-effect model (the archive entry's
  main cost); (3) counts keyed on `snapshot_hash`, not `snapshot_id`, so a
  reseal in one store does not reset them.
- It is evidence, not a lock: a fresh store with copied data starts from zero.
  The trail makes the honest path easy; it cannot enforce it.

Entry point is an RFC after the lean core and CRAN, starting from the archive
entry's session-identity framing.

</details>

<a id="h094"></a>
<a id="2026-11-03-execution-quickr-kernel-generator"></a>
### 2026-11-03 [execution] quickr as a build-time generator for numerical kernels

Could one readable R function serve as the independently executable oracle
and the source for a generated native kernel? When a [measured need](#h118)
arises, how would ahead-of-time generation during package development or
build, runtime compilation and improvements in GNU R compare?

Consider language restrictions, missing values, numerical equivalence,
state ownership, debugging and reproducible builds across platforms.
Would reduced source duplication justify compilation latency, generated
code review and dependence on the toolchain? Compare whole calls. In the
[quickr FIFO experiment](../../dev/spikes/lean_fifo/README.md#compiled-with-quickr)
the larger workload took 7.5 microseconds per block for arithmetic alone,
81 with the wrapper and 190 in lean R.

Keep ordinary R independently runnable and avoid adopting a compiler's
subset in advance. The [compiler experiments](../../dev/spikes/compiler-native-functions/REPORT.md)
supply evidence only. The fold uses R FIFO and the existing decision
against a new compiler dependency stands.

<details>
<summary>Original note (H094)</summary>

The lean-FIFO spike (`dev/spikes/lean_fifo/`) compiled the lot kernel's
arithmetic core with quickr 0.3.0: bit-identical to `ledgr_lot_fill()` on
every recorded and random stream, 5 to 6 times faster per call, and the
compiled core alone about 0.1 us per fill. The same quickr source, run as
plain R with a no-op `declare()`, also matched, so one R source could serve
as both the readable oracle and the compiled path. With
`quickr::compile_package()` the generated Fortran is committed and quickr is
a build-time tool only.

The maintainer decided on 2026-11-03 against a new dependency for compiled
kernels (macro plan WS14, "FIFO kernel and dependencies"): Fortran next to
C++, a young single-maintainer generator, committed generated code to
review, and bit-identity unproven under LLVM flang and Apple arm64, where
multiply-adds may be fused. Revisit only if a cross-platform check shows
quickr's generated code stays bit-identical and "one R source" outweighs
those costs. The compiler spike's own conclusion was the same: handwritten
C++ remains the production default.

This entry authorizes no implementation.

</details>

<a id="h096"></a>
<a id="2026-11-02-execution-intraday-speed-and-memory-readiness"></a>
### 2026-11-02 [execution] Intraday speed and memory readiness

How many instruments and minute bars fit in memory at a useful speed? An
intraday measurement cell informs this question without certifying general
intraday support. How much of the cost per minute bar comes from
[building and reading the strategy context](#h127) as pulse counts rise?

<details>
<summary>Original note (H096)</summary>

A maintainer stretch goal: the engine should be fast and lean enough for
minute-bar research. This is the performance side of the
[intraday support arc](#2026-05-27-execution-intraday-support-arc-and-pre-v02x-architectural-footguns);
that entry owns the semantics (sessions, fill timing, OMS, metric
cadence). Minute bars stay inside the whole-second timestamp contract;
sub-second and HFT remain non-goals.

The peer benchmark of 2026-10-31
(<https://blechturm.com/benchmarks/backtesting/2026-10-31/report.html>,
ledgr build `891c23c8`) already contains an intraday-shaped workload:
20 instruments x 23,400 bars is 60 trading days of one-minute bars. It is
ledgr's weakest cell: 45.8 s durable, about 2 ms per pulse, against
backtrader 34 s, PyBroker 10.7 s and PMwR 0.57 s (about 24 us per pulse).
Intraday multiplies the pulse count about 400-fold over daily bars, so the
fixed per-pulse cost dominates: at 2 ms one year of minute bars (about
98,000 pulses) on a narrow book takes three to four minutes; at about
150 us, the v0.2.3 WS14 stretch level, it takes about 15 s and the
20 x 23,400 cell about 3.5 s.

A rough budget for the 500 x 1,260 headline cell (2026-11-02) puts a durable
run near 0.9 s in plain R and DuckDB: about 0.2 s fixed pulse cost, 0.2 s
vector work, 0.15 s fills, 0.1 s writes, 0.1 s replay, 0.05 s features and
0.05 s setup, against 22.5 s measured. The same per-component discipline is
what makes intraday feasible.

Memory, not speed, is the next limit for wide intraday books: 500
instruments over one year of minute bars is about 49 million bar rows,
roughly 2 GB of OHLCV doubles before features. That needs bounded,
chunked or streaming feature preparation and writes rather than
whole-history materialization. The v0.2.3 work that bears on this is the
WS14a/WS14 per-component budget and WS9's memory budgets. The 20 x 23,400
cell is the natural scoreboard for the speed half.

This entry authorizes no implementation.

</details>

<a id="h098"></a>
<a id="2026-10-30-execution-imported-positions-versus-lot-net"></a>
### 2026-10-30 [execution] Imported positions versus the lot-derived net

Supplied public lots must match positions exactly. The fold still imports
positions independently. Should lots ever become the sole internal authority,
including openings without supplied lots? H10 concerns unsettled entitlements.

<details>
<summary>Original note (H098)</summary>

LDG-3164 (v0.2.3 cut 5) found that the fold admits positions that differ
from the lot-derived net at import: an execution spec may hold positions
without lots, and a carried walk-forward window's positions come from the
predecessor's net while its carried lots are re-summed, so the two can
differ in the last bits. Enforcing the typed-carrier invariant "positions
equal lot-derived net" at E would add a refusal or change carried results.
By maintainer decision (2026-10-30, cut 5 amendment) WS4a keeps imported
positions as given and checks only types and lengths at import; positions
of instruments a fill or disposition touches come from the book. Whether
lots should be the sole position authority from import onward belongs with
the typed-accounting work (WS7/WS8). This entry authorizes no
implementation.

</details>

<a id="h099"></a>
<a id="2026-10-30-data-per-row-json-loops-on-the-seal-path"></a>
### 2026-10-30 [data] Per-row JSON loops on the snapshot seal path

Some checks deduplicate JSON, but quarantine and provenance still do row-wise
work. Measure ingest and seal cost before choosing a replacement.

<details>
<summary>Original note (H099)</summary>

The 2026-10-30 JSON hot-path audit (`dev/spikes/json-hot-path-audit/`, "Cold
/ once-per-run") found R loops on the ingest and seal path that run once per
fact row and parse, re-encode or hash JSON. Examples:
`availability-facts.R:1783-1836` (provenance parse and re-encode, fact IDs),
`availability-persistence.R:530/570/691-709` and
`availability-ingest.R:226-237`. Identity hashing is allowed under macro
plan rule 14, and these are not fold paths, so they do not block v0.2.3.
They still break the optimization style's per-row loop rule on a path it
covers. Code comments route them to v0.2.2 LDG-3080/F05, which no v0.2.3
workstream owns. Revisit when seal time matters at Sharadar scale. This
entry authorizes no implementation.

</details>

<a id="h100"></a>
<a id="2026-10-29-execution-typed-accounting-companion-layout"></a>
### 2026-10-29 [execution] Companion layout for typed accounting evidence

Would a corporate-action-heavy book justify physical companion tables after
join and ordering costs? Preserve one typed logical ledger and replay
authority.

<details>
<summary>Original note (H100)</summary>

The accepted typed-accounting synthesis binds one wide typed logical event
carrier and one wide DuckDB table because the executed fill-heavy comparison
found the companion-table layout larger and no faster. A physical companion
layout may be reconsidered only if a real corporate-action-heavy workload
shows a material storage, memory or reader benefit after accounting for joins
and ordering. Such evidence may change physical storage but not create a
second logical carrier, event vocabulary or replay authority. This entry does
not authorize another layout or add work to v0.2.3.

</details>

<a id="h086"></a>
<a id="2026-10-29-execution-ambient-rng-detection-for-strategies"></a>
### 2026-10-29 [execution] Ambient RNG detection for strategies

How can detection cover more draws than runif, rnorm and sample without
rejecting properly seeded scopes? Check restart and worker behavior. H060
supplies extra examples.

<details>
<summary>Original note (H086)</summary>

The v0.2.3 RNG cut (cut 4, accepted as cut 3 and renumbered) dropped ambient-RNG detection on the maintainer's
decision of 2026-10-29, after its cut review (`ledgr_v0_2_3_spec_packet/cut_review_3.md`
F2 and F3). Today preflight lists only `runif`, `rnorm` and `sample`, so
`sample.int`, `rbinom`, `stats::rexp`, `jitter` and package-internal draws such
as `stats::kmeans` pass as Tier 1 and are allowed with several workers
(`dev/bench/v0_2_3_rng_baseline/`, table `detection_gap`).

Two obstacles a future design must solve:
- Widening the static list refuses the taught recipe
  `withr::with_seed(ctx$pulse_seed, ...)`, because static analysis does not
  recognize a seeded scope. Detection needs to tell a scoped draw from an
  unscoped one without exempting a whole strategy because `with_seed` appears.
- Comparing the RNG state before and after each strategy call catches every
  probed gap, but it cannot certify determinism (`with_preserve_seed` hides a
  draw), and resume can miss a draw made before an interruption unless the
  observation is durable and checked before recovery; workers must propagate
  a refusal.

The contract's position stays: ambient RNG is not certified for resume or
parallel equivalence. This entry authorizes no implementation.

</details>

<a id="h085"></a>
### 2026-10-25 [ux] Advanced portfolio-construction teaching arc

The turnover example uses a selective budget and current weights. Is a separate
advanced article needed for data screens, excluded holdings, allocation
constraints and resulting intent?

**ML4T follow-up, 2026-12-20.**
Would a worked comparison of [rebalancing policies](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/rebalancing.md)
help separate a deliberate no-trade band or minimum trade value from
quantity rounding? Hold the reference weights fixed and compare residual
cash, turnover and realised allocation error.

<details>
<summary>Original note (H085)</summary>

The minimum-variance article now keeps one primary job: causal returns to a
ready sample, an ordinary R estimator, identified weights and rebalance
targets. Its October 2026 teaching review deliberately removed carried-price
screening, retained estimation exclusions and a large decision-outcome
taxonomy from that introductory path. Those topics remain useful, but they
should not return as local article plumbing merely because the underlying
diagnostic surfaces exist.

After the portfolio-construction RFC settles omitted holdings, current
weights, turnover-aware allocation and universe exits, add one advanced
portfolio-construction article that distinguishes:

1. data admitted to estimation;
2. the optimizer's allocation over that sample; and
3. the strategy's resulting execution intent.

That article may demonstrate an explicit data-quality screen, retaining or
liquidating an omitted holding, index-leaver policy, turnover constraints,
no-trade bands and allocation diagnostics. It must consume the settled product
semantics rather than decide them through example code.

Keep the neighboring subjects in their existing homes. Carried observations
and missing-return semantics stay in Reading Causal History. Liquidity and
capacity mean whether an intended quantity can realistically trade and remain
with the execution-policy RFC. Durable factors, ranks, selections and weights
remain LFB-028. Numerical covariance repair is ordinary estimator practice and
needs no ledgr abstraction unless repeated methods expose a product boundary.
This entry authorizes no API, RFC, article or release scope.

</details>

<a id="h079"></a>
### 2026-10-21 [infrastructure] Execution extension guide after consolidation

After the switch and subsequent changes, which extension practices are stable
enough for a maintainer guide? Could the [M1 ownership table](ledgr_v0_2_3_spec_packet/macro_plan.md#fold-state-audit)
explain where an extension may write and what survives a stop? Compare
[ML4T’s ownership tests](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/contracts/test_broker_state_ownership.py).
Which handoffs warrant behavioural examples as the fold evolves?

<details>
<summary>Original note (H079)</summary>

Once execution-core consolidation, output-handler unification, context cleanup
and the typed P3-P5 representation have landed, survived profiling and carried
at least one real extension, capture the resulting practice in an internal
execution-extension manual beside the optimization coding guide. The manual
should explain phase ownership, the stable typed fields and invariants,
optional companion blocks, fill versus non-fill economic events, validation
boundaries, and the parity, mutation, performance and memory evidence expected
from a new execution or accounting extension. It should also name prohibited
shapes such as parallel execution paths, per-fill data frames, growing nested
lists, repeated identity resolution and duplicated delta calculations.

The same pass should refresh the maintainer-facing documentation into a concise
navigation layer linking contracts, accepted RFC decisions, manuals, tests and
implementation entry points, and remove or archive descriptions of the retired
execution paths. Contracts remain the authority and the implementation remains
the executable truth; the manual records proven extension practice rather than
freezing the transitional architecture. Do not begin this documentation pass
until the unification work and its first extension demonstrate that the
boundary is stable.

</details>

<a id="h078"></a>
### 2026-10-21 [execution] Cutoff-bound context internals or a strategy sandbox

What isolation is needed if untrusted callbacks become a requirement? Static
checks and causal public accessors cannot sandbox arbitrary R.

<details>
<summary>Original note (H078)</summary>

Strategy preflight is a best-effort static check, not a sandbox (Cut 16
decision 30). The private context carriers, the closures behind public
context functions and ledgr's namespace hold prepared data beyond the pulse,
so a strategy that deliberately subverts R evaluation can read it. Two
options were deferred: make the context internals cutoff-bound (each carrier
and closure holds only data known at the pulse), or run strategies in a
separate process that receives only the pulse's public context. Trigger:
ledgr needs to run untrusted strategies. Raised by the WS44 phase A close
review and its re-review (2026-10-20/21). This entry authorizes no RFC, API
or release scope.

</details>

<a id="h076"></a>
### 2026-10-20 [data] Raw bars with point-in-time adjustment

[Fundamental ratios](ledgr_roadmap.md#pit-inputs) need compatible price
and share units. [Recipient settlement](ledgr_roadmap.md#equity-continuity)
also needs a consistent basis. When would either require as-traded bars
and splits acting directly on positions? Exact stored prices alone do
not undo retrospective adjustment.

<details>
<summary>Original note (H076)</summary>

ledgr accounts in split-adjusted share units (contracts, Units, Price Basis
And Universe): back-adjusted price levels encode later splits, so price
thresholds, lot sizes and integer sizing before a split are in post-split
units. Returns are unaffected and the limitation is documented. A fully
point-in-time price model would store as-traded bars and apply split and
distribution adjustments as known at the decision time, with splits acting
on positions as events. Raised by an external review of the WS44 API demo
(2026-10-20). This entry authorizes no RFC, API or release scope.

</details>

<a id="h077"></a>
### 2026-10-15 [execution] Fused plan-plus-apply compiled kernel and a unified stop-or-abort type

Would measured costs justify a fused planner and lot kernel? Separately, would
a common stop/abort type preserve reconciliation failures and their evidence?

<details>
<summary>Original note (H077)</summary>

Parked at acceptance of the fold-phase RFC synthesis
(rfc/rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md, Section 11). Two
speculative deferrals, neither authorized: a compiled kernel fusing P3 plan
execution with P4 apply, which the compiled-execution-envelope RFC may weigh
against keeping P4 alone as the seam; and one typed stop-or-abort result that
also covers the P5 reconciliation mismatch, today a fold exception rather than
a stop. Both wait for the measured stage profile LDG-3054 records.

</details>

<a id="h001"></a>
### 2026-10-14 [ux] Compress the conceptual surface without erasing semantics

Which distinctions still confuse researchers after the two target verbs and the
single results reader? Use the six workflows to find examples. A broader API
redesign remains open.

**WS12 examples, 2026-12-29.** The [executed examples](https://github.com/blechturm/ledgr/tree/dd2465123d4226402b196e817015e23acfdbd1dc/dev/audit/ws12)
meet neighbouring public names for related quantities. Decision time is
`ts_utc` in an explanation and in reconciliation but `decision_ts_utc` in
diagnostics, while `ts_utc` in fills is the execution time. The starting
holding is `quantity` in an explanation and `position_before` in
diagnostics. Fills report `qty`, explanations `resulting_position`, and an
`outcome` such as `no_fill` sits beside a separate `reason_code`. Which
distinctions carry necessary economic meaning, and which only add
object-specific knowledge? Can a reader find what a shared file contains,
and what it discloses, with the existing list and open operations without
visiting each snapshot, run, sweep and session in turn? A store inventory
operation is one possible alternative. It is neither an accepted feature
nor a scheduled investigation. The caution below against a universal facade
stands. Names feed the eventual [public API review](ledgr_roadmap.md#export-tiering).

<details>
<summary>Original note (H001)</summary>

Ledgr's concepts are individually defensible, but the ordinary research path
still exposes too many neighboring distinctions at once. The future design
question is not whether backtesting can be made simple; it is whether ledgr can
teach a small progressive model while keeping the deeper state explicit for
researchers who need it.

The likely compression points are:

- indicators and features: present identity, validity and gap behavior as the
  primary model instead of making users assemble IDs, aliases, maps, bundles,
  warmup and implementation form in their heads;
- historical data: put causal cutoff, time axis, missingness, hydration and
  identity-preserving frame/matrix conversion behind one coherent history
  surface;
- universe state: provide an intuitive default for estimation eligibility
  while preserving the real distinctions among membership, lifetime activity,
  tradability, observability, admissibility and already-held instruments;
- strategy decisions: teach signal -> selection -> weights -> target ->
  execution as one ladder, with an explicit opt-in path for retaining upstream
  research evidence;
- identity and persistence: let users experience one promise -- the same
  declared data and experiment produce the same identified result -- while
  hashes, fingerprints and format versions remain explainable internals;
- scheduling: express when a strategy acts in experiment setup rather than as
  repeated timestamp control flow inside callbacks; and
- maintenance: use fold-core consolidation to collapse duplicate semantic
  tests and review concepts without weakening their oracles.

Do not create a universal facade merely to reduce vocabulary. Test this after
the accepted history surface, scheduling direction and fold-core consolidation
exist, using real strategy articles and research methods. A useful compression
removes repeated explanation or boilerplate across several workflows while
retaining the underlying contract boundaries and an escape hatch for advanced
inspection. This entry authorizes no API, deprecation, RFC or release scope.

</details>

<a id="h002"></a>
### 2026-10-13 [adapters] Exchange archives as a free, survivorship-complete real-data source

Can a free venue archive establish coverage and venue-specific delistings? The
private top-100 proof used another source and cannot establish completeness for
an exchange.

<details>
<summary>Original note (H002)</summary>

ledgr has no users (maintainer, 2026-10-13), and a newcomer cannot reproduce a
point-in-time result without paid survivorship-free data: free US equity
sources drop delisted companies or forbid redistribution. Crypto exchange bulk
archives (for example Binance's public data portal) appear to keep the full
history of pairs the venue later delisted, which would make them the one free,
survivorship-complete real universe. Unverified: archive coverage, delisting
dates, and the terms on fetching versus redistributing. A Deep Research prompt
drafted on 2026-10-13 is meant to check them.

Shape if it holds: a fetch-at-runtime adapter (the user downloads under the
exchange's terms; ledgr ships no data) that seals a snapshot with lifetime
facts from the venue's listing history, plus one article: a point-in-time
study of how much of crypto cross-sectional momentum is survivorship bias,
against a naive universe of today's surviving pairs. The audience framing
decides who arrives. Crypto factor and portfolio research (daily, long-only,
research-minded) fits ledgr; trading bots, intraday, leverage and perpetuals
do not. The article is written for the first group and says what ledgr does
not do.

Semantics to settle first: a pair delisted on one venue is untradeable there,
not a dead asset, so the adapter labels that terminal outcome as
venue-specific and maps it honestly onto the existing terminal policies.
Prerequisite: the spot-crypto readiness probe (the 2026-09-14 entry below:
fractional accounting, 24/7 sessions, one venue, one quote currency); the
one-execution-mode probe's implied calendar may already cover the session
side. This entry authorizes no adapter, API, data commitment or release scope.

</details>

<a id="h007"></a>
### 2026-10-12 [execution] Close the gap between the committed run and the ephemeral sweep

What sets the minimum cost of a short, inspectable run? Use the
[matched short runs](ledgr_v0_2_3_spec_packet/macro_plan.md#short-run-costs)
to separate costs per public call and per book from work that grows with
pulses, instruments, retained records or earlier books in the store.
Which operations support explanations, recovery and verification?
Which could we remove while preserving those guarantees?

Could [reuse within an operation](#h110) reduce metadata queries or
schema discovery? Would one connection per composite call still help
once opens belonging to separate public calls are counted separately?
What would a longer connection lifetime cost in isolation, safe store
replacement and prompt closure? Leave changes to connection lifetime
and storage design here. See [H114](#h114) for publication and
[H117](#h117) for shared preparation across candidates. Within one book,
how much time goes to [feature preparation](#h126) and how much to
[reconstructing accounting results](#h128)?

**2027-01-02.** Which of the writes around a saved run can be combined or
dropped without losing evidence? The [saved-run assessment](https://github.com/blechturm/ledgr/blob/7d3877540/dev/audit/ws3_ws9/short_run_assessment.md)
answers what was added and leaves open what each part costs. One question
covers short runs and Schur. The [roadmap](ledgr_roadmap.md#saved-run-cost)
holds the sequence.

- **Measured.** A short saved book takes 0.642 s against 0.387 s on v0.2.2.
  A saved Schur run takes about 0.09 s more than on `19c05266`. Neither
  comparison shows a slower fold.
- **Counted.** One short book went from 72 to 178 statements and from 4 to
  19 append calls. Source reading gives 11 append calls on `19c05266`. Six of
  the eight added later store typed parameters (Cuts 54 and 55).
- **Shared in part.** Both comparisons pay for the later additions. The
  diagnostic records of Cut 43 belong to the short-run difference only.
- **Not known.** No record times any part on the candidate. The number of
  append calls is the strongest lead, from counts and an exploratory probe.

Candidates, none with a measured saving: one parameter batch in place of
three; a cheaper route inside the append helper; the second empty summary
write on a fresh attempt; one engine fingerprint per session; repeated
marker, settings and axis reads within one operation ([H110](#h110)). Each
must keep the owner's transaction, recovery and the stored evidence. History
access at 500 instruments has no record.

The [campaign](https://github.com/blechturm/ledgr/blob/24760e41e/dev/release/v0.3.0/messages.md)
(update 120) measured the first verified open against `be7c1d873`: 476.0 ms
more with 800,000 synthetic facts, 7.1 ms more on the Sharadar input. The
maintainer accepted the verified-opening and Schur costs for v0.3.0 only.
The first 2026-12-30 note below keeps the options for verified opening and
what is known about real data.

**2026-12-31.** What do registration, diagnostic setup and validation,
certification, transactions, checkpoints and saving features each cost,
and how do they grow with the store? How does a run behave when stopped on
either side of every internal commit? v0.3.0 keeps representative profiles
and its recovery checks, which show neither that an operation is removable
nor what removing it would save.

**2026-12-30.** Could numbering narrow keys and establishing block membership
before retrieving wide payloads reduce verified-open cost for sparse native
evidence while preserving exact rule-6 verification?

Cut 57's switch to snapshot rule 6 widened the hashed
evidence rows (lifetime 9 to 24 fields, membership 10 to 25, trading
status 12 to 26). In a one-thread synthetic section control with
800,000 sparse lifetime rows in key order, the section
rose from 0.675 s and 475 MiB to 1.103 s and 707 MiB; with equivalently
populated evidence it was almost equal in time (1.306 against 1.311 s)
and lower in peak memory (920 against 755 MiB). Sparse and equivalently
populated evidence are two different comparisons, not one regression
(`dev/bench/cut57/README.md` lines 637 to 670).

A separate synthetic block-query profile at default threads places
the added time in
DuckDB's ordered block construction and encoding of the wide rows, not in
boundary planning; which operator inside it is not established
(`dev/audit/ws3_ws9/night/verified_open_attribution.md` lines 38 to 39 and 49 to 59, on
`origin/prep/ws9-verified-open` at `7d5d6514ea1b`).

Candidate, for investigation only: number the narrow keys and establish
block membership first, then retrieve the wide payload
(`dev/bench/cut57/README.md` lines 674 to 677; `ws113_optimization.md`
lines 51 to 62). Other approaches stay open if profiling supports them.
In the one-thread matched native key-order control, smaller physical batches
of 400,000, 200,000 and 100,000
rows gave 755, 556 and 447 MiB at 1.311, 1.536 and 1.873 s
(`dev/bench/cut57/README.md` lines 672 to 677).

Real data so far (WS3/WS9, 2026-12-30, one rule-6 long-window
Sharadar-backed store, counts only): 829 lifetime rows, 290,811
membership rows, no trading-status rows; sparse in civil time, with
partly populated provenance.

Separately, on Cut 57's historical W1 fixture at default
threads, installed verified open went from 3.465 s on `be7c1d87` to 3.527 s on
`e9b46a70`, a paired loss of 54.0 ms with 15.6 ms same-build noise; no
part of that is verified as belonging to a section, and the corrected
build has no full installed comparison in that record. Real-store section shares,
current-build materiality and generalizability remain open
(`dev/audit/ws3_ws9/night/verified_open_representativeness.md`).

> Prioritization should follow demonstrated researcher impact and the characteristics of real datasets. No commitment to v0.3.1 or any subsequent release is made.

Maintainer request, section 3, `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`.

Any optimization must preserve: exact rule-6 hash bytes and snapshot
identity; complete verification coverage, including missing-value
semantics; deterministic ordering and block boundaries; all existing
corruption refusals and trust guarantees; bounded memory behaviour and
qualification on representative real data.

**2026-12-30.** Could `ledgr_sweep_open()` allocate less in R when validating
retained child records, while preserving every fail-closed check?

Cut 65 compared base `1c07054f8` with candidate `da41a0869` on a format-137
control with 128 owners, 1,024 daily marks, 131,072 history rows and 34,048
trades. Medians of batch averages, in ms/call, rose from 187.98 to 209.32
for warm reopen (candidate/base ratio of medians 1.114) and from 2.59 to
3.57 for all trades (1.382). Both were slower in 8/8 pairs. Reopen's median
paired ratio was 1.090. Single-call Rprofmem counts rose from 5,007 to 5,314
and recorded volume from 16.9 to 47.8 MiB (+30.9 MiB), excluding native
allocations and page markers. Process working-set high-water before/after
was 207.5/217.1 MiB on base and 225.5/253.0 MiB on candidate, including
setup and opening. Memory was sampled once per arm and cell, outside paired
timing.

One attempt of eight pairs per cell was descriptive, with no release gate.
Reopen pair 6 (204.34 to 423.24 ms/call) stayed in the sample. The host
recorded non-R activity, including 170.859 CPU-seconds for `python.exe`
between those arms' pre-slot snapshots. The outlier's cause, individual
check costs and scaling remain unknown. `661c93258` was unmeasured.

Any optimization must preserve the fail-closed checks: reopen validates the
returned owners, endpoints, sequences and counts; the trades path checks
admission, associations, counts and sequence and appends owner status.
No release, ticket or commitment.

<details>
<summary>Original note (H007)</summary>

On the v0.2.1.0 peer record (500 instruments, 1,260 sessions, 630,000 bars)
the committed `ledgr_run()` row took 57.9 s cold with a 45.5 s engine phase,
while the public compiled sweep took 20.1 s with an 11.3 s engine phase and
the canonical sweep 37.9 s with 28.8 s, on identical bars and strategy. The
durable run is the audited product path: ledger, resume, provenance and
reopen live there. When it is three times slower than the throwaway path,
research drifts to the throwaway path.

Three levers were visible on 2026-10-12, in order of least semantic risk:

1. The per-run snapshot rehash, about 5 s of the engine phase at this shape
   and about 55 s per Sharadar run. The WS5-A verification cycle (rule 3 and
   the process-local verified set) owns it in v0.2.2; whatever lands there is
   subtracted first.
2. Per-pulse persistence inside the fold. The durable engine phase was about
   17 s slower than the canonical sweep's on the record; most of that is
   DuckDB writes of events, equity and strategy state per pulse. The
   Workstream 6 fill-event flush
   (`ledgr_v0_2_2_spec_packet/writer_scaling_closeout.md`) shipped after the
   record, so the remaining gap must be re-measured on the v0.2.2 record
   before any lever is sized. [Macro-plan Section 5](ledgr_v0_2_2_spec_packet/macro_plan.md#5-explicit-non-goals)
   retains one store connection per composite public call as non-gating work
   on the same boundary.
3. The compiled accounting model for committed runs. `ledgr_run()` refuses
   `compiled_accounting_model = "spot_fifo"`, so the 4x engine result exists
   only on the ephemeral sweep. Widening it is owned by the compiled-execution
   envelope row in the RFC pipeline
   (`rfc/README.md#compiled-execution-envelope`) and the older entry below,
   "Decide whether compiled spot-FIFO should become the default"; parity
   through the existing canonical oracle is the gate, and the LDG-2992
   closeout is the carrier evidence.

Measure the gap on the v0.2.2 peer and Sharadar records first, then decide
which lever is worth a cycle. The maintainer parked this on 2026-10-12 for
the release after v0.2.2 because v0.2.2 is full. This entry authorizes no
API, schema, ticket or release commitment.

</details>

<a id="h008"></a>
### 2026-10-11 [data] Derive off-session bar evidence live instead of storing it

Off-session rows are still stored. Would deriving them on read save enough
space to justify losing original fields or reconstructing them separately?

<details>
<summary>Original note (H008)</summary>

Cut 12 LDG-3011 records each sealed bar that falls on no declared open-session
close as a row in `snapshot_observation_quarantine` (reason `off_session_bar`).
The row is derived from hashed bars and sessions, so it stays outside the
snapshot hash, the quarantine acknowledgement and the seal checks; deleting or
injecting such a row therefore goes unnoticed (WS24 close review F8, accepted
for v0.2.2 by the maintainer on 2026-10-11).

A reader-side derivation would be tamper-evident by construction: the
off-session set is an anti-join of `snapshot_bars` against the open-session
closes in `snapshot_sessions`, both hashed. `ledgr_snapshot_quarantine()`,
`ledgr_snapshot_info()$off_session_bar_count` and the run summary could read
that query instead of stored rows, which would also remove the stored rows'
special cases in the hash payload, the acknowledgement check and the seal JSON
checks. The open question is cost on large snapshots (the anti-join runs at
read time) and whether the supplied row's extra columns, which only the stored
record keeps, matter to anyone. This entry authorizes no API, schema, ticket
or release commitment.

</details>

<a id="h010"></a>
### 2026-10-10 [research] Durable factor and decision evidence

The [factor](ledgr_roadmap.md#factor-research) and [external prediction](ledgr_roadmap.md#external-predictions)
workflows need bounded evidence of values used in a decision. Which
intermediate allocations or transformations beyond those records would
justify a general provenance RFC under LFB-028?

**ML4T follow-up, 2026-12-20.**
Could [recorded strategy values](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/results.md)
show which supplied prediction the strategy actually used, how it
transformed and ranked it, and why an instrument was selected? Where do
reference and intended weights diverge? Can a reader distinguish a
missing value from a value that was never recorded?

**strand follow-up, 2026-12-22.**
How much of a sector exposure change came from selection, sizing,
execution or a later change in prices or classifications? Compare
[strand's optimisation summary](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/PortOpt.R#L441-L526)
with its [end-of-day exposures](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/Simulation.R#L1056-L1110).
When would those comparisons require intermediate values beyond the
[reference allocation](rfc/rfc_portfolio_construction_v0_2_3_synthesis.md#factor-allocation)?

<details>
<summary>Original note (H010)</summary>

External practitioner feedback from an integrated research, paper and live
platform identified a traceability gap. ledgr durably records target intent,
risk and execution diagnostics, fills, costs, ledger events and accounting,
and can persist declared feature rows. It does not preserve the factor or
prediction actually used to rank an instrument, its rank or selection, and
the weights handed to target construction as one queryable decision chain.

That chain matters for ex-post information-coefficient and rank-decay work,
prediction calibration and drift, attribution between factor, construction,
cost and execution, and eventual backtest/paper/live comparison. The stages
must remain distinct:

```text
factor or prediction -> rank or selection -> weights -> target
  -> costs and fills -> accounting outcome
```

Do not infer an artifact store or retain arbitrary callback objects from this
observation. After the WS3/WS4 history amendment has bound causal cutoff,
instrument and feature identity, first inventory the existing feature,
diagnostic, target and result evidence. Then run one bounded public-API spike
that follows a single factor through run, sweep, walk-forward and reopen and
measures storage and read cost. If the gap survives, a dedicated RFC decides
the smallest opt-in decision-evidence contract and its retention policy.

WS3 owns downstream-compatible point-in-time identity, not factor capture.
The later ML RFC owns model artifacts, fitting provenance and prediction
lifecycle. A future paper/live handoff may consume the same evidence shape.
The existing prediction-store and ML horizon notes are related but narrower:
this question also applies to ordinary non-ML factors. Research-side evidence
is `LFB-028` in `ledgr-research/docs/governance/ledgr-feedback.md`. This entry
authorizes no API, schema, ticket or release commitment.

</details>

<a id="h011"></a>
### 2026-10-05 [ux] Non-fungible portfolio sleeves and mandate attribution

A local budget cannot assign parts of one position to different mandates.
Revisit ownership and attribution on a second real use case or a
separate-capital accounting claim.

**strand follow-up, 2026-12-22.**
If several mandates hold the same security, how would joint optimisation
respect each budget and allocate financing, costs and partial fills?
In [strand's internal crossing](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/Simulation.R#L802-L891),
opposing orders can transfer between sleeves. With orders of +1,000,
−700 and +200 shares, only +500 reach the market. What transfer price
and allocation rules reconcile gross and net exposures, cash and P&L
to the account? Sweep candidates remain independent experiments.

<details>
<summary>Original note (H011)</summary>

The Momento application case distinguishes an active stock book, a benchmark
sleeve and a risk-free sleeve. Ordinary ledgr positions are sufficient when
the latter two are simply tradable instruments excluded from active selection.
No new representation is needed for that case.

The unresolved case is one instrument owned by more than one mandate, for
example SPY held both as an active selection and as harvested-profit benchmark
exposure. ledgr correctly nets both into one instrument position, but the
target, fill and result contracts cannot preserve which mandate owns which
shares after costs, failed fills, resume or later rebalancing. Strategy state
can remember intended attribution but is not authoritative accounting evidence.

Do not introduce subaccounts, sleeve IDs or tagged fills from this single
application. Reopen in the portfolio-construction RFC only when a second real
workflow requires non-fungible ownership or when a product claim requires
mandate-level accounting rather than ordinary instrument-level positions. The
RFC must first decide whether this is allocation diagnostics, subportfolio
accounting or an external reporting concern. This entry authorizes no code,
schema or ticket.

Evidence and routing:
`ledgr_v0_2_2_spec_packet/portfolio_method_ux_exercises.md`, application case
"Momento cross-sectional momentum", inspected at upstream commit
`b7264cd290d717b7bb3fe4f7f8a861c09529a4f4`.

</details>

<a id="h013"></a>
### 2026-10-04 [research] Sweeping experiment assumptions, not only strategy parameters

Can one comparison vary experiment assumptions such as costs or terminal
treatment while keeping distinct identities? Today an experiment supplies the
policy for its grid.

**ML4T follow-up, 2026-12-20.**
With inputs held fixed as in a [retained strategy comparison](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/validation/REAL_STRATEGY_RESULTS.json),
how much of a result changes when frozen decisions are replayed under
different execution assumptions? How much more changes when the strategy
responds to different fills? Neither comparison establishes peer parity.

<details>
<summary>Original note (H013)</summary>

Parked by the maintainer while scoping the terminal-outcome RFC. Sweeps and
walk-forward vary strategy and feature parameters. They cannot vary the
assumptions an experiment is run under: the untradable-holding policy, the
valuation horizon, the cost model, the corporate-action policy or the risk
chain. A researcher who wants to see a result under write-off, a 50% haircut
and the last permissible mark has to run the experiment once per assumption
and compare by hand.

The question is broader than adding a grid axis. Every assumption enters
experiment and run identity, so a grid over assumptions changes what a
candidate is. It also interacts with:
- the business objective and selection, which should not pick the most
  favorable assumption;
- trial counting, where an assumption scenario is a sensitivity case, not a
  separate trial;
- saved-sweep compatibility.

Design work is needed before any API. The terminal-outcome seed
(`rfc/rfc_terminal_outcomes_v0_2_2_seed.md`) compares scenarios by separate
runs and does not depend on this. This entry authorizes no implementation.

</details>

<a id="h014"></a>
### 2026-10-04 [ux] Experiment templates that carry opinionated defaults

Would named experiment presets help beyond individual policies and the plan
display? Keep the effective settings visible and reproducible.

<details>
<summary>Original note (H014)</summary>

Raised by the maintainer while deciding the terminal-outcome defaults. ledgr
must stay usable with opinionated defaults, while every default used is
recorded, shown and changeable. Experiment templates could bundle such
defaults into named starting points, for example a research template and a
strict audit template, instead of each policy constructor carrying its own
preset. The existing `ledgr_corporate_actions_research()` and
`ledgr_corporate_actions_strict()` pair is the nearest precedent.

Open questions:
- how a template enters identity;
- how a run discloses which template and which overrides applied;
- how templates relate to the 2026-09-29 "Sensible defaults versus required
  configuration" entry.

The terminal-outcome seed must not block templates but does not design them.
This entry authorizes no implementation.

</details>

<a id="h017"></a>
### 2026-09-29 [execution] Design homework: where intent meets the universe and the market

Leaver choices and exposure checks exist. Which remaining mandate rules should
be configurable, visible to a strategy or user-defined? A deferred order would
require lifecycle semantics.

**ML4T follow-up, 2026-12-20.**
If a sale fails or fills only in part, should the next target cancel any
outstanding order or net its remaining quantity against the new intent?
Compare [cancellation before rebalancing](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/rebalancing.md).
A refused fill in ledgr today creates no automatic retry.

<details>
<summary>Original note (H017)</summary>

The maintainer wants this done soon. It is RFC work, a continuation of
`rfc/rfc_execution_policy_pipeline_audit_signal_north_star.md` (a 2026-05-16
maintainer RFC that predates point-in-time universes), not a new seam.

The principle is already stated in `vignettes/risk-and-cost.qmd`: the strategy
answers what it wants to hold, and downstream layers answer what it is allowed
to hold, when it executes and what it cost. Order management comes later as
another composable step
(`rfc/rfc_chainable_risk_oms_policy_boundary_synthesis.md`). The point-in-time
work added cases that the layer table does not yet place. Cut 22 decisions 3
and 4 (`ledgr_v0_2_0_2_spec_packet/tickets.yml`, 2026-09-29) are the inputs:

- **Mandate.** A departed holding that can still trade is sold by default,
  with a declared setting that keeps it instead. That is a constraint step
  after the strategy, not constructor behaviour. Increasing a holding outside
  the declared universe stays an error.
- **Market restriction.** A halt is an execution outcome, recorded rather than
  raised. Only intent formed while the instrument was tradable is acted on,
  so a halt cannot cause a sale at the reopening followed by a buy back.
- **Order management.** Selling at the reopening, grace periods, buffers and
  queued exits are order policies. The 2026-06-11 protective-exit gap and the
  2026-09-29 untradable-holdings entry belong to the same arc.

Questions for the homework:

- Where does each layer sit in the pipeline?
- What does each layer record, and which of its outcomes are errors?
- How is each setting declared, shown in the print and entered into
  experiment, sweep and walk-forward identity?
- What happens today to intent the engine could not act on?

The companion entry on sensible defaults (2026-09-29) supplies the rule for
which of these settings get a default.

Requirements from a product review of the same day, weighing the users in
`vignettes/articles/who-ledgr-is-for.qmd`. The intent model suits ledgr's core
users and matches how professional systems separate alpha from execution.
Whether demanding users accept it depends mostly on the first requirement.

1. **Pluggable, not just configurable.** A user can write their own
   step against a typed contract: its input, its output and what it
   records. Built-in steps are defaults, not the only options. Without
   this, a quant who needs their own impact model, turnover or buffer
   constraint, or order policy will put execution logic back into the
   strategy, which is what the model exists to prevent.
2. **Observable.** Every step records what it changed, per pulse and per
   instrument; the north-star RFC calls these audit signals. Professionals
   need the records to trust a step, and learners need them to answer "why
   do I still hold this?".
3. **Identity-bearing and counted.** Every setting is part of run identity,
   and a sweep over execution settings counts as trials in selection
   integrity. Otherwise running the same strategy under different settings
   becomes a new way to overfit.
4. **Visible to the strategy, read-only (open question).** Some strategies
   react to what happened, for example reducing exposure elsewhere when a
   sale did not execute. A read-only view of the last pulse's execution
   outcomes in `ctx` would allow that without the strategy owning the books.
   The homework decides whether it is needed.
5. **The escape hatch stays.** Strategies remain free-form R (design
   philosophy section 2.7). The model removes the need to handle execution
   in the strategy, not the ability to.

Some strategies stay out of reach until the timing and order-management
layers exist: stops and bracket exits (the 2026-06-11 gap), limit and close
orders, partial fills and market impact. The articles should say so, as the
Research To Production shared fact does for live trading.

Until the homework lands, ledgr keeps today's behaviour, and Cut 22 makes it
predictable and documented. `ctx$flat()` is literal: it sells departed
holdings at the next open. A zero target for a halted holding is recorded as
not executed and discarded, not queued, so the holding is sold only when the
strategy states zero again after the halt ends; `ctx$flat()` does that on
every pulse. The helpers keep departed holdings. Increases outside the
universe or on a restricted holding fail with an error.

This entry authorizes no implementation.

</details>

<a id="h018"></a>
### 2026-09-29 [ux] Sensible defaults versus required configuration

Which identity-bearing choices warrant required arguments? Revisit when a
concrete default changes, including how users see and override it.

<details>
<summary>Original note (H018)</summary>

Parked on purpose: a full pass could grow into a large change, and nothing
changes before the tag.

The principle stands (maintainer, 2026-09-29): users should not have to
configure dozens of things before they can run an experiment, and every choice
must remain configurable. `ledgr_ux_decisions.md` asks for defaults that are
"informative and opinionated"; `ledgr_design_philosophy.md` section 2.6 asks
that important choices be visible. Visible does not mean required.

The trigger is `valuation_policy = ledgr_valuation_stale(max_sessions = ...)`.
Every availability-aware experiment must supply it, and the contract says the
package supplies no default stale horizon. The same day, Cut 22 decision 3
chose the opposite pattern for departed holdings: a default that users expect,
shown in the print, with the other setting taught.

`ledgr_experiment()` today:

- always required: `snapshot`, `strategy`, `cost_model`;
- required when the run is availability-aware: `valuation_policy`;
- defaulted: `opening` (100,000 cash), `timing_model` (next open),
  `risk_chain` (none), `corporate_action_policy` (research), `features`
  and `execution_mode`; `metric_context` and
  `risk_free_rate` resolve when omitted.

The chore is a rule for deciding which choices get a default and which must be
declared, and then applying it across these arguments and the new
departed-holding setting. Questions the rule has to answer:

- does a default silently move the conclusions a researcher draws, or only
  the numbers they would pick anyway?
- can the default be shown where users look, in the experiment and run print
  and in `ledgr_experiment_plan()`?
- how does a default enter experiment, sweep and walk-forward identity?
- could a currently required choice become a default with a visible note
  instead?

Schema 120 deleted `persist_features`; it is not part of this current default
inventory. Route the surviving defaults rule through the next RFC that proposes
changing an identity-bearing required argument or default. This entry
authorizes no implementation and no argument change.

</details>

<a id="h019"></a>
### 2026-09-28 [ux] Pilot runtime estimates for large experiments

Would a measured pilot predict a large grid well enough to help? A pilot needs
sampling, state and side-effect rules beyond reporting elapsed work.

<details>
<summary>Original note (H019)</summary>

Large sweeps, walk-forward studies, portfolio optimizers and ML-adjacent
strategies may eventually justify a public runtime-estimation command. The
useful product is an execution-backed pilot, not a static promise: run one or
a few representative candidates through the real public path in scratch,
separate reusable preparation from warm orchestration, engine and results
costs, then report a range with its sample, assumptions and largest source of
uncertainty. Prior timings from a matching snapshot, configuration and runtime
environment may reduce the pilot cost.

Sampling disconnected pulses is not generally sound. Stateful strategies need
their preceding pulses, later windows can cost more than early windows, and
rebalance or model-refit pulses may dominate ordinary pulses. The default pilot
should therefore preserve the complete state transition for each sampled
candidate; independent pulse sampling is admissible only under an explicit
strategy contract that makes it valid. The pilot needs a hard time budget,
scratch-only outputs and a clear statement that it executes user code and does
not create completed experiment evidence.

This is low urgency and is not on the v0.2.2 critical path. Promote it only
when real large experiments show that an up-front pilot would save material
time or compute. Because it defines execution, state and side-effect semantics,
promotion requires an RFC rather than a small convenience ticket.

</details>

<a id="h020"></a>
### 2026-09-27 [data] Interval facts cannot express per-endpoint knowledge

An interval assertion has one knowledge clock. What evidence should represent a
start learned before its end without leaking the later endpoint?

<details>
<summary>Original note (H020)</summary>

An interval fact carries one `knowledge_time` for the whole assertion, so it
cannot express that a start was known earlier while the end was learned later.
Keeping the earlier knowledge time declares an end that was not yet known;
moving it to the later one hides the start information that genuinely was known.
There is no third encoding, because opposing overlapping assertions are rejected
before execution.

**Corrected 2026-09-27 after peer review.** This entry first claimed the engine
applies `effective_to` without a knowledge gate, reading
`R/availability-provider.R:55` in isolation. That stopped one line early:
`ledgr_availability_applicable()` returns `effective & knowable & before_end` at
`:56`, so the end test is conjoined with knowability and never applied on its
own. The prepared builders implement the same joint condition, with `start` as
`pmax(seconds(effective_from), seconds(knowledge_time))` and eligibility as
`start <= cutoff & cutoff < end` (`:85` for membership intervals, `:119` for the
status and lifetime segment builder). A row whose end precedes its knowledge
time is never applicable at all. `contracts.md:354` requires both clocks and
these sites implement that rule faithfully, so there is no runtime causality
defect here. The limitation is the row-level rule itself: one timestamp cannot
carry two separately learned boundaries.

ledgr-research found this independently against real data and ratified a
workaround on 2026-09-14 (SHR-D033): for membership, the interval shape "drops a
member one session before its removal is knowable under the declared lag,
reporting `unknown_no_usable_evidence` for an instrument the source asserts as a
member", and `ledgr_fact_validate_membership_conflicts()` rejects the open-ended
encoding that would have preserved the removal's knowledge time. They prohibited
`ledgr_facts_membership_intervals()` for that universe and moved to
`ledgr_facts_membership_snapshots(complete = TRUE)`, calling it "a correctness
requirement, not a preference between equally faithful encodings."

Successive open-ended assertions are **not** an escape, which the same review
established and which makes the gap worse rather than better.
`ledgr_fact_validate_lifetime_conflicts()` (`R/availability-facts.R:1813`) calls
`ledgr_fact_opposing_state_overlap()`, which compares `effective_from` and
`effective_to` with no knowledge term (`:1693-1695`), so a `known_active`
interval open from January and a `known_inactive` interval open from June are
rejected as an incompatible overlap whatever their knowledge times. Validation
runs at the public constructor (`:343`) and again at sealing
(`R/availability-persistence.R:594`), so the encoding never reaches the resolver
and last-wins ordering cannot rescue it. Membership has the one genuine route, a
later knowable complete set that removes an instrument by omission, and that
needs real complete-set evidence. `lifetime` and `trading_status` have no route
at all.

Practical exposure today is low and not zero. The Sharadar adapter emits
open-ended terminal inactivity and bounded *active* intervals, so it never
produces a bounded inactive interval; a bounded active interval's end only means
"evidence stops here". The reachable cases are hand-supplied facts and any
future adapter modelling a suspension with a known end date.

A second finding belongs with this one, because it explains why nobody hit the
first. Vendor history cannot supply a knowledge clock at all. Research into the
Sharadar documentation established no first-availability or announcement column
in ACTIONS or TICKERS, no archive of dated snapshots or prior row versions, and
`lastupdated` as a last-modified date rather than a first publication - so
filtering `lastupdated <= D` excludes a corrected row instead of restoring its
earlier version. SF1's ARQ/ARY/ART are genuinely as-reported against filing
dates, and DAILY is documented point-in-time, but ledgr's snapshot holds bars
and availability facts with no fundamentals table, so the one place the vendor
does supply two distinct clocks is the one ledgr cannot currently store.

Two consequences worth keeping. The research adapter's `assume_effective`
translation policy is forced rather than chosen, and it is already declared and
surfaced as `assumption_backed / knowledge_assume_effective` with the source
clocks kept in lineage. And ledgr's point-in-time machinery is forward-looking:
a knowledge clock can be accumulated from the operator's own timestamped
captures from now on, but not recovered retrospectively. Every fact family any
current adapter produces has the two clocks coincident.

**Corrected 2026-09-27.** This entry first added that the two-clock paths have
therefore never been exercised against genuinely two-clock data. That is false.
`ledgr_sim_pit_inputs(cases = "halt")` emits a bounded `trading_status` interval
that is effective on one session and knowable two sessions later, and
`tests/testthat/test-sim-pit-inputs.R` asserts `knowledge_time >
effective_from` outright, then runs a fold and reads `ledgr_run_explain()` at
the effective instant, at the knowledge instant and at the interval end to
confirm the halt appears only once knowable. Workstream 18's `LDG-2842`
correction introduced that late-known case on purpose. So the two-clock
resolution path, including the `pmax` start, is exercised end to end by
synthetic fixtures.

Two narrower statements survive. No *adapter* produces distinct clocks, so the
paths are tested against constructed cases rather than against a real vendor's
clock structure, and the first genuinely two-clock vendor family remains an
integration risk. And the `pmax` collapse is lossy only for an off-diagonal
query - column `s` under a cutoff `t > s` - which nothing performs today, so
that loss is latent rather than unexercised for want of data.

Route: its own cycle, once a capture-based or fundamentals-bearing snapshot
exists to exercise it. Until then the release should state the limitation among
its non-claims rather than imply a retrospective point-in-time guarantee.

</details>

<a id="h021"></a>
### 2026-09-26 [research] Fitted imputers after the simple missingness policy

[Fitted preprocessing](ledgr_roadmap.md#ml-research) needs a training
boundary. When may an imputer be reused across windows or candidates?
How can a reader detect leakage from revised inputs or a later fit?
For the [ML design](rfc/README.md#ml-architecture), compare a rolling
z-score with one frozen on a training fold. Can an R recipe and a Python
pipeline both show which rows determined the frozen parameters?

<details>
<summary>Original note (H021)</summary>

The maintainer's
[historical-projection missingness amendment](rfc/rfc_point_in_time_historical_projection_v0_2_x_missingness_amendment.md)
sets the ML-release direction: simple carry-forward plus missingness
information for prices and indicators. Fitted imputers need a separate design
pass; they must not delay that simple capability. This entry extends the
2026-06-14 "General ML-strategy preparedness" direction and the availability
synthesis's deferred preprocessing obligation. It does not select a fitted
method or assign the ML work a numbered release.

**Fitting regime and information bounds.** Distinguish deterministic causal
treatment, rolling/expanding re-estimation and transformations frozen on a
training set. Define the fit population and cutoff at each outer evaluation and
inner candidate-selection boundary. Fitted preprocessing cannot learn from the
scored test period. A rolling refit has its own admissible history and use
interval; it is not a whole-snapshot fit. Cross-sectional inputs need a declared
point-in-time population, and historical requests retain their simulated
decision-time knowledge cutoff. Missing labels and immature outcomes remain
separate from imputable predictors.

**Composition and delivery.** Support source-domain transformations before
indicators and feature-domain transformations afterward without conflating
their effects. Preserve original missingness, transformed-input provenance,
direct output filling and readiness separately. Models that accept native `NA`
must be able to bypass filling. Review recipe adapters, cross-instrument
dependencies, stable feature schemas and all-missing columns rather than
assuming every transformation fits a per-instrument finite rolling window.
Training export and prediction must share the same declared transformation
semantics at the same information bounds. Generic recipe steps are not proof of
temporal safety; verify their fit and application behavior.

**Artifacts, preparation and replay.** Keep frozen fitted state in the
model/adapter layer and compose its recipe/state identity with ledgr's source,
feature and policy lineage. Reuse the existing ML artifact direction rather
than introducing an imputation registry. Distinguish replay of a stored fitted
artifact from refitting it, including RNG, package versions and declared use
intervals. Prepare work at the declared fit/refit boundaries and cache outputs
where appropriate; ordinary pulse access must not fit a model, query historical
storage or reconstruct a full panel. Inspect memory and worker replication for
multivariate methods before claiming a scalable representation.

**Methods and research usability.** Consider simple training-statistic fills,
nearest neighbours, regression/tree imputers and models with native missingness
through existing R tools such as recipes. More complex reconstruction is not
automatically a better predictor. Compare against the shipped strict and carry
policies, retain missingness information, and examine sample retention and
downstream research results as well as reconstruction error. Keep fitted
algorithm selection explicit and outside the execution fold.

Route: a focused fitted-preprocessing/imputation RFC in the v0.2.x ML design
window, coordinated with the existing ML-architecture and historical-projection
cycles. Its requirements should inform the simple preparation boundary before
that boundary is frozen; its implementation may follow the simple release.
The immediate no-lock-in constraints belong to the amendment's section 4, so
they are not deferred here. Any probe or comparative work follows
`spike_protocol.md`; this entry records direction and authorizes neither a
spike nor implementation.

</details>

<a id="h023"></a>
### 2026-09-18 [ux] Public single-evaluation memory surface

Would a single in-memory evaluation need richer results than a one-row sweep?
Decide what users could inspect and reproduce without creating a durable run.

<details>
<summary>Original note (H023)</summary>

The benchmark-boundary review exposed a product-level gap rather than a missing
engine. `ledgr_sweep()` already runs candidates through the shared fold with the
memory output handler, but its public result is intentionally compact and
candidate-oriented. `ledgr_run()` supplies rich result views only by creating a
durable, reopenable run. There is no public surface for evaluating one strategy
once in memory and receiving rich equity, fills, trades, metrics, diagnostics,
and completion evidence without creating a durable run.

A future RFC should decide whether that workflow merits an explicit ephemeral
evaluation surface, provisionally described as `ledgr_evaluate()` rather than a
memory mode on `ledgr_run()`. The distinction matters: a durable run is an
immutable, reopenable and resumable evidence artifact; an ephemeral evaluation
would be an interactive research object. It may carry snapshot, configuration,
strategy, seed and engine-version identity, but it must not claim durable
archive, resume or reopen semantics. Promotion should reproduce it through
`ledgr_run()` rather than blessing mutable memory state after the fact.

Any such surface must reuse the existing sweep/fold implementation and must not
create a second execution engine. Its case depends on real research ergonomics,
debugging and rich single-evaluation inspection, not on making a benchmark row
faster. Until it exists, peer-comparable memory timing uses the public
one-candidate `ledgr_sweep()` workflow; private fold timings remain internal
diagnostics. This entry is non-binding and is not part of v0.2.0.1.

</details>

<a id="h024"></a>
### 2026-09-15 [infrastructure] Containerized reproducible benchmark laboratory

Would a separately provisioned container improve reproducibility across hosts?
The shared timing protocol and deferred peer study leave that packaging choice
open.

**Partly promoted, 2026-12-21:** [macro plan revision 35](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35)
promotes the separate repository: the peer study lives in the public
repository `blechturm/ledgr-bench`. Container packaging stays parked here.

**ML4T follow-up, 2026-12-20.**
For a post-release study, could a machine-readable manifest freeze the
workload and mark each capability native, reconstructed or unavailable?
Could [published claims](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/validation/generate_parity_claims.py)
come only from accepted [comparison records](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/validation/REAL_STRATEGY_RESULTS.json)?
Would deliberately corrupting a fill price, timestamp or holding break
the corresponding check even if final equity still matched? ML4T could
be an optional peer alongside the six already named.

In `ledgr-bench`, would [negative controls](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/contracts/test_exact_validation_comparator.py)
catch changed intent, a missing trade, a valuation gap or mismatched
execution settings even when end values agree? Could publication refuse
stale versions, changed input hashes and incomplete time coverage?
Keep this separate from [WS3’s PMwR record](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35)
and ledgr’s exact internal comparisons.

<details>
<summary>Original note (H024)</summary>

After the v0.2.0.1 benchmark closeout stabilizes the workload definitions and
phase clocks, consider moving repeatable performance testing into a separate
Docker-based benchmark repository. Its purpose would be twofold: detect ledgr
performance regressions across pinned releases, and run honest peer comparisons
over standardized public or synthetic workflows and data. It would be a
measurement laboratory, not a ledgr package dependency or a public leaderboard.

The ledgr suite should cover representative cold and warm tasks: snapshot build
and seal, durable and in-memory experiments, sweeps, point-in-time availability,
fill- and event-heavy runs, and result materialization. Each image should pin its
base image by digest, language and toolchain versions, package release or commit,
dependency lock, and fixture generator, seed, and content hash. Measured phases
should not require network access. Results should retain the phase clock, host
and container metadata, repeated-run medians and spread, peak working set, and a
compact machine-readable comparison with an accepted baseline release.

Peer images may include quantstrat, Backtrader, Zipline, and a local LEAN engine
where their licenses and installation paths permit reproducible execution. They
should consume the same public or generated market inputs and the closest honest
statement of one strategy and accounting workflow, emit canonical outputs for
parity or documented-difference checks, and use the same cold-versus-warm phase
boundaries. Comparisons must disclose semantic work that is not shared rather
than treating unlike provenance, persistence, or accounting guarantees as equal.

One first-party investigation belongs in that laboratory. The v0.2.0.1 Batch
10 record measured the durable TTR-backed SMA row at 78.21 seconds cold and
49.33 seconds in the engine, while the otherwise matched built-in SMA row took
70.59 and 43.19 seconds. Their 1,260 equity rows, 68,201 fills, and trade record
are exactly identical after normalizing the engine label. This is an
interesting observation, not yet an optimization claim: the peer rows ran once
in a fixed order, and an isolated 1,000-call comparison of the two SMA series
primitives explained only about 0.04 seconds rather than the 6.14-second engine
gap.

The future laboratory should therefore include an order-controlled indicator
path experiment over one reused sealed snapshot. It should compare the native
`ledgr_ind_sma()` path, the benchmark's TTR wrapper, and public
`ledgr_ind_ttr("SMA")`; clear feature caches between arms; alternate or randomize
arm order; repeat in fresh child processes; and separate feature hydration and
preflight from the fold clock. No package optimization, default change, or
performance claim follows unless the difference reproduces and the responsible
mechanism is identified.

Docker can reproduce software environments but cannot make unlike hardware or
contended hosts comparable. Regression interpretation should therefore prefer
same-host release series, quiet-host repetitions, warm-ups, and predeclared
noise thresholds. Licensed Sharadar data, credentials, and paid hosted services
stay outside the repository. Keeping the laboratory separate also keeps peer
dependencies, image weight, and license constraints out of ledgr itself. This
entry records a direction only; it does not authorize creating the repository or
publishing cross-engine rankings before the current benchmark methodology and
v0.2.0.1 closeout have been reviewed.

</details>

<a id="h025"></a>
### 2026-09-14 [research] Spot-crypto readiness and Austrian tax handoff

The private daily spot exercise ran. Which additional event, lot, currency and
reporting evidence would a tax design need? Austrian tax treatment remains
parked.

<details>
<summary>Original note (H025)</summary>

The old v0.1.9.x crypto-readiness plan was never executed and predates the
v0.2.0.0 point-in-time availability surface. The
[RFC pipeline route](rfc/README.md#spot-crypto-readiness) retains a refreshed
spot-only readiness probe. It asks whether the released
engine can support deterministic, unlevered, long-only spot-crypto research on
one venue and in one quote currency. `inst/design/spike_protocol.md` requires
an executable package probe and one-page findings record before any charter or
RFC prose is written.

The readiness work should exercise fractional accounting, complete 24/7
sessions, availability and valuation gaps, the existing metric and cost
surfaces, and durable research workflows. It must not infer maker/taker state
from coarse bars or claim sub-second execution support. Derivatives, funding,
margin, staking, token events, exchange adapters, multi-currency accounting,
and tax remain outside that spike. The accounting-critical-events RFC remains
the named dependency for support claims involving non-trade crypto economics;
the event-free spot probe may run before that RFC, with a correspondingly
narrow claim boundary.

A separate Austrian private-investor tax-accounting RFC is worth opening only
after the readiness probe and the accounting-critical-events research can
identify the evidence boundary. That RFC should cover crypto and non-crypto
investments together, distinguish tax-law interpretation from ledger facts,
and decide taxable-event classification, lot selection, fee treatment,
withholding, foreign-currency conversion, loss offsetting, and after-tax return
reporting. The crypto spike may report missing inputs for that work, but it must
not implement Austrian KESt or define tax policy. This entry authorizes neither
cycle.

</details>

<a id="h026"></a>
### 2026-09-13 [research] Minimum evidence for annualized summary metrics

Which minimum sample should a completed short window need for annualized
metrics? Completion and arithmetic validity alone do not set a statistical
threshold.

<details>
<summary>Original note (H026)</summary>

Batch 15 of v0.2.0.0 withholds annualized return, annualized volatility, and
Sharpe when recorded completion evidence says a run covers only an achieved
prefix. A separate question remains for complete but very short runs: complete
status establishes that the requested window finished, not that annualization
is statistically meaningful.

A future metrics-policy review should define the minimum evidence required to
print annualized summary statistics, including whether the surface should
withhold, warn, or disclose the observed period count and annualization factor.
That decision must remain separate from completion status and metric-context
cadence. It is not part of the v0.2.0.0 print-honesty correction.

</details>

<a id="h027"></a>
### 2026-06-26 [evaluation] Business-objective completion and robustness arc (deferred from v0.1.9.7)

Eligibility filtering exists. Broader robustness tests, third-party criteria
and weighted composition remain open. Using objectives for walk-forward
selection first requires a session identity decision.

Use [H142](#h142) and [H093](#h093) at the
[conditional v0.3.5 review](ledgr_roadmap.md#research-consolidation).
Would sparse evidence justify a separate diagnostic, or would a recipe
or companion suffice? Keep the strict lattice intact. Any use in
[nested selection](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#nested-robustness)
depends on the [identity decision](rfc/README.md#objective-filtered-walk-forward-identity)
when a business objective drives selection.

<details>
<summary>Original note (H027)</summary>

v0.1.9.7 ships the business-objective eligibility layer (`ledgr_business_objective()`
plus the evidence-only, all-candidates `ledgr_sweep_filter()`) with the seven Pardo
criteria, the diagnostic-threshold criteria, and a strict-lattice `stable_region`
detector. Four threads were held back; they cluster into one future
"business-objective completion / robustness" RFC candidate:

- Objective-filtered walk-forward identity (synthesis D4): letting the objective drive
  walk-forward selection and enter `session_id`. In v0.1.9.7 the objective is
  evidence-only and `business_objective_hash` stays provenance, not identity. Refreshes
  the v0.1.9.6-era objective-filtered deferral notes recorded further below.
- Broader robustness-criterion family: the v0.1.9.7 `stable_region` detector is a strict
  lattice over ordered, full-factorial grids (level-index adjacency, `is.ordered()`
  gate) and fails closed otherwise. Hold-fixed handling of nominal axes, and non-factorial /
  sparse / unordered-categorical grids, would need separate criteria (kNN, normalized-radius,
  Gower, or density / dbscan modes), never a silent broadening of `stable_region()`.
- Public third-party criterion-extension contract: v0.1.9.7 criteria implement an
  internal classed / serializable / hashable step contract; exposing it so users can
  define their own criteria needs a deterministic-hash rule for user logic (stable
  criterion id plus serializable params plus a pure evaluate function), function / S3
  based, not R6.
- Scored / weighted objective composition: v1 is all-pass (AND); a scored composite is
  the synthesis's named future additive.

The trade-distribution criteria (`even_trades`, `even_profit`, `stable_runs`) and their
closed-trade retention extension were pulled into v0.1.9.7, so they are no longer
deferred. Routing: a dedicated RFC when this arc opens, after the v0.1.9.8 talib
adapter; it extends the accepted D2 / D4 contracts in the validation-toolkit synthesis.
This entry authorizes nothing.

Related v0.1.9.7 closeout deferrals remain separate from that four-part RFC:
Triple Penance stays gated on original-paper verification; cadence-aware
walk-forward short-window warnings and the bounded intraday example stay with
the later intraday RFC; purging/embargo/CPCV, portfolio optimization,
point-in-time data, and benchmark-relative metrics need their own substrate;
and OMS, broker reconciliation, paper/live trading, and liquidity/capacity
remain later execution-policy work. The talib adapter, crypto-readiness spike,
target-helper Pass 2, and strategy schedule decorator retain their separately
planned homes rather than entering this release.

</details>

<a id="h028"></a>
### 2026-06-14 [architecture] General ML-strategy preparedness (QRF ranking as the motivating spike)

Can a long-only ranking model reproduce selections from both
[imported predictions](ledgr_roadmap.md#external-predictions) and a
[reconstructed fit](ledgr_roadmap.md#ml-research)? Which additional
assumptions would the original long-short example need under the
[shorting contract](rfc/README.md#shorting-leverage-contract)?

**2026-12-26.** Can one [fitting plan](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-plan)
serve both the forest and [H088](#h088)? Where do unequal histories,
changing membership, padding and device transfers erase the benefit of
[batched GPU training](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#policy-fitting)?
Would warm starts justify losing parallelism across refits?

**Package boundary, 2026-12-26.** Can a researcher [inspect a model-driven
decision](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#ml-package-boundary)
on a machine without the training framework? Which inputs must travel
with the store, and which operations require the original runtime?
See [H120](#h120) for the private companion experiment.

**ML4T follow-up, 2026-12-26.** When does [preparing one fold at a time](rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-recovery)
beat batching independent folds? How much can a model family share
before different preprocessing or eligibility rules force separate
preparation? After interruption, how does the cost of verifying a fit
compare with rebuilding it? Can we regenerate missing [predictions](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#prediction-identity)
without fitting again? See the [case-study sources](rfc/README.md#ml4t-fit-lessons).

**Panel handoff, 2026-12-23.** The [R reference exercise](ledgr_roadmap.md#external-predictions)
pairs a quantile forest with a Python ranking model. Can a researcher
switch from a plain R model to tidymodels, mlr3 or scikit-learn without
reconstructing historical splits? Where could a changing universe turn a
session gap into a row gap? See the [interchange questions](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#training-interchange).

**ML4T follow-up, 2026-12-20.**
Can a [prepared score panel](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/test_prepared_features.py)
and in-process inference produce the same eligible ranks and selections
for the same fitted model, input vintage and decision cutoff? What would
a second researcher need to reproduce inference? See [H052](#h052) for
when an input becomes available.

<details>
<summary>Original note (H028)</summary>

Goal: a general architectural substrate for supervised-ML trading strategies,
not a single model. The motivating case is a cross-sectional
quantile-regression-forest (QRF) ranking strategy -- target is the within-date
percentile rank of forward N-day return, the model is a QRF over today-known
features, the score is predicted median rank or `P(rank >= 0.8)`, and the
portfolio is long-top / short-bottom -- but this entry scopes the capability,
with QRF as the first spike that stress-tests it.

The part that makes ML ledgr-shaped is not the model (ranger / glmnet / xgboost
do that, and Python does it better) but the discipline around it: leakage-safe
training data and reproducible model artifacts. "ML without fooling yourself" is
the brand applied to ML, and it is exactly what most ML-backtesting tutorials
get wrong. That framing also fixes the boundary: ledgr owns the substrate and
the temporal discipline; the model library stays in the user / adapter layer.

Architectural requirements (the RFC surface):

- Leakage-safe training-panel export: materialize the historical
  `(instrument x ts) x features [+ label]` panel as a training matrix with
  strict as-of cutoffs. Today features are per-instrument series accessed at
  pulse time; training needs the flat labeled panel.
- Forward-looking label construction with horizon embargo: supervised targets
  are built from future data (forward return, future rank, future volatility,
  class labels) and are training-only. The label-availability lag is
  load-bearing: a model deployed at t may train only on labels whose realized
  outcome is fully earlier than t. An N-day horizon means the most recent usable
  label is from t-N; training to t leaks N days of future. This embargo must be
  enforced structurally, not left to user discipline. A cross-sectional rank
  label is additionally relative to the date-t ELIGIBLE UNIVERSE as it existed at
  t (not today's survivors): point-in-time universe / eligibility membership is
  part of the label/panel contract, because anachronistic universe construction
  is the biggest rank-target leakage in practice.
- Sample uniqueness / overlap weighting: overlapping forward labels make training
  rows non-independent. The engine can export optional overlap / concurrency
  weights derived from the label intervals, but whether to export them or leave
  weighting policy entirely to the adapter is an open RFC decision; default to
  adapter-side policy until a concrete use case justifies engine standardization.
- Model-as-artifact identity: fitted models become version-addressed, hashed,
  auditable artifacts -- hash the training recipe (data window + feature set +
  hyperparameters + seed + environment lock), store the blob, and replay from the
  stored artifact (recipe rebuild is exact only in a frozen environment; see the
  determinism note). Extends the snapshot / cost-plan / risk-plan identity
  pattern to models.
- In-loop / walk-forward refit semantics: refit at intervals on pulse-known
  history and deploy forward until the next refit. This is distinct from the
  v0.1.9.4 walk-forward, which selects candidates by metric; model retraining
  inside the loop is a different mechanism and the RFC must keep the line clean.
- External-model adapter boundary plus a prediction hook: ledgr hands the model
  leakage-safe pulse features and consumes predictions to form targets; it never
  reimplements a model library. Same posture as the PerformanceAnalytics / pbo
  adapters.
- Cross-sectional feature support: ranking / normalization across the universe
  at a pulse. Mostly expressible today via the pulse context; confirm rather
  than build.

Tooling for the artifact / serving contract -- vetiver + pins. Do not
reimplement an MLOps registry. The Posit stack (`pins` for versioned artifact
storage; `vetiver` for model packaging, plumber serving, and drift monitoring on
top of pins) is the R-native storage / versioning / serving layer for the model
artifact. It is not a full experiment/dataset-lineage registry by itself -- it
does not own the training-panel manifest, label recipe, or experiment lineage;
that lineage is ledgr's job. Boundary: ledgr's content-addressed recipe hash is
the identity of record (it captures the snapshot hash, feature manifest, label
recipe, purge/embargo policy, hyperparameters, seed, and environment lock);
`pins` is the versioned storage backend. A refit is recorded as an event in a
new typed model-artifact stream -- NOT in the accounting `ledger_events` table,
which stays scoped to FILL / FEE / CASHFLOW execution evidence -- and that event
references the pin version and carries the recipe hash. Write the recipe hash
into the vetiver/pins metadata so the artifact carries ledgr identity -- do not
let the pin version become the model identity, since it does not see the
training-panel / label / snapshot lineage. Two same-contract payoffs: the model
pinned during backtest is the same artifact vetiver serves in paper / live (no
reimplementation on the deployment side), and vetiver's input prototype
(`ptype`) doubles as the pulse-feature schema contract (requirement 5). Posture:
`Suggests`, not `Imports`; keep the core artifact contract storage-agnostic (a
pin board is one backend, a plain file another); verify maintenance / license at
packet-open (vetiver MIT, pins Apache-2, both permissive and actively
maintained).

Determinism -- replay from the stored artifact, not reconstruction from the
recipe. Event-sourced replay implies determinism, but learners are stochastic
(seeds, thread counts, platform, CPU vs GPU), so re-running a recipe does not
guarantee the same fitted model. Separate three guarantees: (1) replay is exact
from the stored, version-addressed model artifact -- the bytes are kept, so the
deployed model is always recoverable; (2) the recipe hash + lineage is always
auditable -- you know exactly how the model was made; (3) reconstruction from
the recipe to byte-identical weights is best-effort, achievable only under a
frozen environment (pinned `renv` lockfile, fixed adapter code, seed, thread
count, deterministic algorithm/backend). ledgr's strong ML guarantee is
therefore stored-artifact replay plus recipe-level audit; bitwise rebuild is
reserved for pinned environments. This is the one place the same-contract /
deterministic-replay premise must explicitly weaken for ML: "same model" means
the same stored artifact, not a guaranteed identical retrain.

Open design question -- the feature-engineering boundary. Where each feature
transform lives (ledgr indicators, tidymodels recipe steps, or user code) is
open and the RFC must resolve it. Organizing principle: train/predict parity --
a feature must have the same value in the training panel and at the live pulse,
or you get training-serving skew. The boundary is the FITTING REGIME, not the
transform type:

- Causally re-estimated: parameters recomputed from a trailing or expanding
  window at every point, never frozen across a train/test split (rolling
  z-score, rolling volatility, causal expanding-window PCA). These produce the
  same value in training and at the pulse by construction. -> ledgr indicators /
  the engine, computed once and shared between the training-panel export and the
  pulse payload. Leakage-safe and parity-correct for free.
- Frozen-on-train: parameters estimated once on the training set and applied
  unchanged to all future rows (`step_normalize` mean/sd, a PCA basis fit once,
  target encoding). The frozen state is part of the model recipe, and the
  prep-on-admissible-history / bake-on-pulse split is the leakage control. ->
  tidymodels recipe in the adapter. ledgr supplies admissible history for
  `prep()` and the pulse payload for `bake()`; it does not own the fitted state.
- Forward-looking targets belong to the label-availability export, never the
  feature path.

The same math can live in either place: a z-score frozen on the training window
is a recipe step (and a leakage risk if mis-windowed); the same z-score over a
causal rolling window is an indicator. So a user does not declare a feature
"type" -- the user declares its fitting regime, and that declaration both routes
the feature and determines which identity hash it flows through. The model
recipe hash composes ledgr's feature-manifest hash (causally-re-estimated
indicators) with the adapter's fitted-recipe hash (frozen-on-train steps).

Two sub-questions stay genuinely open. First, cross-sectional support is the
real gap: ledgr indicators are per-instrument time series today, but a
within-date rank or cross-sectional z-score is computed across the universe at a
date. Parity says it should be engine-computed (so train and pulse agree), but
it does not fit the per-instrument `series_fn` shape -- so does the indicator
system grow a first-class cross-sectional feature kind, or do within-date
transforms live in the adapter as stateless-per-date steps. The QRF ranking
spike presses on exactly this. Second, out-of-band enforcement: how ledgr keeps
users from computing leaky features in raw code outside both systems (the "give
me a tibble and trust the user" anti-pattern the research flags) by making the
leakage-safe path the path of least resistance -- a UX/contract problem more
than a data-model one.

Dependency gates (why this is not a v0.1.9.x item):

- The temporal-CV / embargo / purging machinery is the prerequisite. It is
  explicitly deferred out of v0.1.9.6 (non-scope) and is a later
  validation-toolkit increment. ML leakage discipline reuses it directly; ledgr
  must not ship ML training that cannot express it.
- Feature-store maturity: the training-panel export depends on the DuckDB
  feature store, which is not yet feature-complete.
- Model-artifact identity design: extends the existing identity surface and
  needs its own contract.

Sequencing:

- Now: this seed.
- Spike first, no architecture change: prototype the QRF ranking strategy as
  user-layer code on current ledgr -- train ranger outside, inject the frozen
  model as a `param`, predict per pulse on pulse-known features, enforce the
  train/test split by hand. Like the PBO spike, it surfaces the real ergonomic
  and leakage pain and feeds the RFC concrete requirements instead of
  speculation. It doubles as a dogfood of feature-access ergonomics.
- RFC after the embargo machinery lands; v0.2.x earliest; likely its own design
  arc given the size.

Scope guard: this entry authorizes no implementation. ledgr stays
model-agnostic -- no bundled model library, no reimplemented learners. The
capability's value is the leakage-safe substrate and reproducible artifacts, and
it is gated on prerequisites that do not yet exist.

Related: the validation-toolkit temporal-CV / embargo increment (deferred from
v0.1.9.6); feature-store / DuckDB maturity; the snapshot / cost-plan / risk-plan
identity pattern; the walk-forward machinery (v0.1.9.4, candidate selection --
not model refit); the standing leakage discipline and the "research-loop
leakage" non-guarantee in the leakage vignette.

</details>

<a id="h029"></a>
### 2026-06-13 [architecture] Async I/O belongs at the live edge, not the kernel

How should a paper or live adapter handle streams, backpressure and recovery
while preserving deterministic event order? Worker dispatch solves a different
problem.

<details>
<summary>Original note (H029)</summary>

Live and paper execution introduce concurrent external I/O for the first time:
market data, order acknowledgements, fills, rejects, and heartbeats all arrive
asynchronously and interleaved. The backtest kernel must stay synchronous,
deterministic, and replayable. The live adapter's job is to serialize the async
event stream back into the same ordered, whole-second-stamped event log the
backtest already consumes. If async ordering reaches the kernel, replay and
backtest/live parity are lost. This is a boundary commitment, not a feature.

Dependency posture: `mirai` is already a direct Import for parallel sweeps, and
`nanonext` (the NNG socket binding) is already transitive underneath it.
Promoting `nanonext` to a direct edge dependency when live arrives is not a new
dependency family. Candidate edge stack to evaluate at adoption time, all
non-binding: `nanonext` for persistent broker/data sockets, `promises`/`later`
for the event loop, `websocket` for live feeds, `httr2` async for REST broker
APIs.

Scope: this is I/O concurrency at the adapter edge, a distinct axis from
backtest compute parallelism, which remains single-core-first. No engine async
is authorized before the v0.2.x OMS and v0.3.0 paper packets. The prep work that
is in scope now is free: keep the kernel synchronous and serializable so the
live adapter can bolt onto the event log without reaching into the loop.

Related: the roadmap OMS prerequisite (v0.2.x) and paper adapter (v0.3.0); the
targets-not-orders boundary and OMS-at-the-edge discipline; the standing
single-core-before-parallel stance, which this entry does not revisit.

Non-commitments: no package selection is fixed; no live or paper work is
authorized; the candidate stack is an evaluation list for the v0.2.x/v0.3.0
window, not a dependency decision.

</details>

<a id="h031"></a>
### 2026-06-13 [risk] User-defined cost and risk steps: extensibility against the identity and bounded-stance constraints

Built-in chains compose today. What identity, dependency and safety constraints
would permit user-defined steps?

<details>
<summary>Original note (H031)</summary>

Raised during the v0.1.9.5 risk-and-cost vignette work: should ledgr give
users tooling to build their own cost and risk steps, beyond composing the
built-in allowlist?

First, a distinction the "More steps are planned" vignette callout blurs.
Shipping more **built-in** steps (the closed allowlist grows, ledgr owns and
serializes each step) is different from **user-defined** steps (the user
supplies the function). The callout promises the former; this entry is about
the latter.

The precedent exists. Indicators are already user-extensible via
`ledgr_indicator()` + the `series_fn` contract + `ledgr_indicator_register()`
/ `ledgr_indicator_dev()` + the custom-indicators vignette, with feature
fingerprints preserving identity. Custom cost/risk steps would reuse that
machinery, not invent it.

The crux is identity. Cost and risk are hash-bearing: `cost_plan_json`,
`cost_model_hash`, and `risk_chain_hash` are consumed downstream by sweep
persistence and walk-forward candidate/session identity. A built-in step
serializes to canonical `{type_id, args}`; a user closure needs
source-capture plus fingerprinting (as strategy source already does) and its
tunables forced through `ledgr_param()` so they land in the plan JSON. This is
the hard 80 percent of the work. Cost is heavier than risk because its
identity surface fans out across more consumers.

The bounded-stance tension is the deeper issue. The v0.1.9.5 risk-and-cost
vignette now teaches a sharp boundary -- risk is not portfolio optimization,
cost is not liquidity or capacity. An open function interface is the backdoor
through which a "risk step" becomes a solver and a "cost step" becomes a
market-impact model, making the deliberately bounded layers unbounded.
Indicators do not have this problem (any feature is fair game); cost and risk
are narrow on purpose. Any extensibility RFC must answer this with a
constrained contract (pure `targets -> targets` for risk; pure
`(proposal, fill_context) -> price/fee` for cost) plus preflight-style tiering
to fail closed on non-deterministic or lookahead-violating steps.

Recommended sequencing (a recommendation, not a decision):

- **Risk-step extensibility is the more natural first member.** A custom risk
  step is a strategy-shaped pure transform with `ctx` access, and the real
  long tail (sector caps, turnover, vol-targeting, gross/net exposure) is
  legitimately target transforms.
- **Cost-step extensibility is heavier; expand the built-in vocabulary
  first.** Tiered/maker-taker fees, borrow cost on shorts, and simple slippage
  are a finite set that may cover most demand without source-capture. A
  user-defined-cost API only if built-ins prove insufficient.

Related horizon entries: 2026-06-09 [risk] Palomar risk-chain constraint
expansion (the built-in convex-constraint track); 2026-06-07 portfolio
optimization scaffolding (solver dispatch); 2026-06-09 [ux] weight-strategy
wrapper (authoring surface).

Non-commitments:

- not a roadmap commitment; no public API is bound;
- the constrained-contract and preflight-tiering sketches are illustrative;
- the risk-first / cost-built-ins-first sequencing is a recommendation, not a
  resolved fork.

</details>

<a id="h032"></a>
### 2026-06-13 [risk] Portfolio optimization placement: optimizers emit intent, but optimization is risk-flavored

Ordinary R can optimize in a strategy with a selective budget. How should
shared helpers, solver adapters and risk steps divide that work?

**strand follow-up, 2026-12-22.**
Which parts of a [constrained factor allocation](rfc/rfc_portfolio_construction_v0_2_3_synthesis.md#factor-allocation)
would a second strategy reuse? Could two solvers consume the same
[budget and current weights](rfc/README.md#portfolio-construction) while
reporting their own feasibility and tolerance evidence? Compare
[strand's linear objective](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/PortOpt.R#L583-L597)
and the [constraint question](#h042).

<details>
<summary>Original note (H032)</summary>

Maintainer note (2026-06-13) while reviewing the risk-and-cost vignette.
Portfolio optimization is planned as a first-class capability (see the
2026-06-09 Palomar adapter family and 2026-06-07 portfolio optimization
scaffolding entries). The maintainer leans toward placing a full optimizer in
the **strategy** layer rather than the risk step, because an optimizer outputs
an intent -- target weights or holdings -- which is the strategy's job. But
many portfolio-optimization algorithms (mean-variance, minimum-variance,
risk-parity) are inherently about risk, which muddies the sharp
strategy-is-intent / risk-is-constraint distinction the vignette now teaches.

The resolution is to notice that the word "risk" is doing double duty:
risk-as-constraint-layer versus risk-as-optimization-objective. Those are
different things. A coherent architecture keeps them separate:

- the risk **chain** stays a post-intent constraint transform (what am I
  allowed to hold?), and the "risk is not portfolio optimization" boundary in
  the vignette holds verbatim;
- an **optimizer is a strategy** that produces intent, even when its objective
  is risk-derived. Its natural authoring home is the weight-strategy surface
  (2026-06-09 [ux] entry), which already outputs weights as strategy intent.

That preserves the four-layer model instead of breaking it: optimization is
intent generation that happens to use risk math, not a new optimization layer
bolted onto the risk chain.

What still needs design before the v0.2.x optimization arc:

- **Where do convex constraints live when an optimizer is the strategy?**
  Inside the optimizer's objective (the strategy), still as a post-hoc risk
  chain, or both. This interacts directly with the Palomar entry's
  convex-as-risk-step versus solver-dispatch fork.
- **Doc reconciliation.** The vignette's "risk is not portfolio optimization"
  line likely needs a companion sentence clarifying that an optimizer is a
  strategy whose intent is risk-derived, so readers do not conclude
  optimization is unsupported.
- **Vocabulary.** Avoid letting "risk step" and "risk objective" collide in
  the public API surface.

Recommendation: do not flip the risk chain into an optimization layer; place
optimizers as intent-producing strategies via the weight-strategy authoring
surface; reserve the risk chain for post-intent constraints; reconcile the
vignette framing when the optimization capability is scoped. This is the key
placement/vocabulary fork for the v0.2.x portfolio-optimization arc, named here
but not resolved.

Related horizon entries: 2026-06-09 [risk] Palomar risk-chain constraint
expansion; 2026-06-07 portfolio optimization scaffolding; 2026-06-09 [ux]
weight-strategy wrapper; and the v0.1.9.5 risk-and-cost vignette as the
bounded-layer framing to reconcile.

Non-commitments:

- not a roadmap commitment; no public API is bound;
- the optimizer-is-a-strategy placement is a recommendation, not a resolved
  decision;
- the constraint-placement and doc-reconciliation items are open design forks.

**Status update 2026-10-05: history-first research UX.** The v0.2.2 research
strategy UX discussion sharpened this later RFC's inputs without advancing its
trigger. The public history object should retain instrument identity through
the estimator boundary. A turnover-aware optimizer needs an authoritative
current-weight helper whose denominator, cash, reserved exposure, held
nonmembers, stale and frozen marks and rounding semantics are not yet bound.
Those questions belong here after causal history ships; they must not be
smuggled into the v0.2.2 representative minimum-variance proof.

The placement conclusion is now clearer: constraints that define an optimum
belong inside the allocation model, while the target-risk chain independently
enforces post-intent limits. A constrained solution followed by the same hard
risk guard is not duplication; solving unconstrained and clipping later is not
equivalent. The Tidy Finance 120-period constrained-backtest workflow is a
useful future acceptance scenario. The active non-binding narrative is
`ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md`.

**Status update 2026-10-05: Schur frontier-method exercise.** Schur
complementary allocation fits the intended boundary without a Schur-specific
engine surface: causal return history, an identity-preserving matrix adapter,
an ordinary batch estimator, identified weights, then ledgr-owned targets,
execution and accounting. Its damping parameter and lookback are ordinary
candidate parameters; selecting them and reporting them on the same interval
would still be selection leakage.

The exercise exposed one general allocation question. Dropping an instrument
from an estimation matrix because its history is incomplete is not the same as
assigning it a zero target. The later portfolio-construction RFC must bind an
explicit keep, liquidate or refuse policy for omitted held instruments and
decide whether bare `ledgr_weights` remain sufficient or a small allocation
result must also carry exclusions and deterministic model diagnostics. The
history implementation owns included IDs, excluded IDs and exclusion reasons;
it does not choose the execution consequence.

Park the method integration itself behind that RFC trigger. Compare a native R
implementation with a locked adapter to the maintained external implementation,
require parity evidence, and preserve requested versus effective damping when
the implementation can cap it. External runtime provenance belongs to the
research adapter. None of this makes Schur, a Python bridge or a generic method
catalogue a v0.2.2 commitment.

</details>

<a id="h034"></a>
### 2026-06-13 [ux] Walk-forward fold visualization helper and plotting dependency posture

Does the article timeline justify a reusable fold plot or another plotting
dependency? A general chart API is outside the release article pass.

<details>
<summary>Original note (H034)</summary>

The v0.1.9.5 walk-forward article added an article-local ggplot timeline that
made the train/test window contract much easier to inspect: blue train sweep
window, green selected-candidate test run, and a thin selection-boundary line.
That is a real UX signal, not just decoration. Users need a fast way to see
whether fold windows, step sizes, anchored/rolling behavior, gaps, and overlap
match what they intended before they trust walk-forward output.

Potential future surface:

```r
ledgr_plot_folds(folds)
ledgr_plot_folds(walk_forward_result)
```

This should stay non-binding until a visualization / reporting surface is
scoped. Open design choices:

- whether ledgr exports plotting helpers at all, or keeps returning plain data
  frames and teaches plots in articles;
- whether `ggplot2` stays in `Suggests` with `rlang::check_installed()` at
  plotting entry points, or becomes a core dependency because plotting and
  tables are part of the expected research workflow;
- whether interactive output such as `plotly` belongs only in optional adapter
  surfaces rather than core;
- whether the first plotting family is folds only, or includes equity curves,
  drawdowns, sweep heatmaps, degradation tables, retained-return panels, and
  run-inspection tear sheets;
- whether plotting helpers return ordinary `ggplot` objects so users can add
  themes, scales, and labels without ledgr owning a closed charting system.

Current bias: native ggplot helpers are likely the right R-native default once
visualization is scoped, with optional adapters for richer or interactive
surfaces. That does not imply promoting `ggplot2` to `Imports` yet. Treat the
dependency posture as part of the future visualization/reporting RFC, alongside
table output and the existing external-package adapter plan.

Continued 2026-11-17: instrument inspection charts (price, indicators and
fills), see the 2026-11-17 [ux] entry above.

</details>

<a id="h035"></a>
### 2026-06-12 [evaluation] Per-fold train-sweep PBO column in the walk-forward degradation table

How should each training fold retain candidate returns and report the
probability of backtest overfitting? Scores and a standalone panel calculation
alone are insufficient.

<details>
<summary>Original note (H035)</summary>

Parked at maintainer request during the validation-toolkit D1 resolution
(2026-06-12): "honestly pretty interesting in its own right."

Every walk-forward fold runs a sweep internally -- the train-window
sweep IS the selection event. Once two predecessors land, CSCV/PBO can
run per fold on each train window's candidate return panel, yielding a
per-fold selection-fragility score surfaced as a degradation-table
column (indicatively `train_pbo`):

```text
fold_seq  selected     train_metric  test_metric  train_pbo
1         fast_10_40   1.31          0.94         0.18
2         fast_10_40   1.42          1.10         0.22
3         fast_5_20    1.55          1.21         0.81   <- distrust:
                                                            winner came
                                                            from a noisy
                                                            selection
```

The degradation table then carries not just IS -> OOS metric drift but
the trustworthiness of each fold's selection event. Diagnoses two
things nothing else surfaces: folds whose good test results came from
fragile selections (lucky picks from noise), and regime windows where
the candidate space loses structure (train_pbo rising across
consecutive folds is a regime-shift signal on the SELECTION layer, not
the returns).

Dependencies, in order:

1. **Validation toolkit ships** (in-flight cycle): the CSCV/PBO
   machinery over retained panels, per the D1 A-prime resolution --
   sweep-level PBO is the per-fold building block.
2. **Walk-forward `fold_seq` return retention** (the deferred half of
   the original Option A; recorded fast-follow of the toolkit cycle):
   per-candidate per-period returns per train window.
3. **Degradation-table extension**: Amendment 2 Section 16.5 binds the
   operational table fields; adding `train_pbo` is additive but the
   print contract should be extended deliberately (small amendment or
   an additive-columns allowance), not silently.

Indicative slot: a small evaluation tick after the validation toolkit
ships, bundled with the `fold_seq` retention fast-follow it depends on.

Non-commitments: not a roadmap commitment; no public API or column name
bound; the sketch is illustrative; per-fold PBO interpretation caveats
(few folds, short train windows -> wide PBO uncertainty) are a design
question for the eventual cycle, not assumed away here.

</details>

<a id="h036"></a>
### 2026-06-11 [strategy] Unscheduled strategy-family gaps: intra-bar exits, lot-selection policies, time-accrual costs, and the unscoped shorting contract

Next-open execution and FIFO leave intrabar exits, alternative lot selection
and accruals open. Protective orders, financing and short exposure have
separate prerequisites.

**ML4T follow-up, 2026-12-20.**
A bar spans both a stop and a profit target. Which prices could have
occurred after entry and in what order? When the bar cannot tell us,
should the engine refuse, use a declared path or report the worst
feasible outcome? Compare [stop and take-profit rules](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/execution-semantics.md).

<details>
<summary>Original note (H036)</summary>

A 2026-06-11 sweep of the horizon, roadmap, and RFC corpus against a
strategy-family taxonomy asked: which strategy classes are neither
architecturally supported nor scheduled for an RFC? Most families are
covered, deliberately excluded, or already parked (weight strategies,
ML-first, portfolio optimization, multi-strategy allocation, PIT
regressors, derivatives/futures/FX under the non-spot umbrella, ragged
universes, crypto spike; intraday/HFT is a permanent non-goal). Four
genuine gaps remain. This entry parks them with routing so the relevant
future cycles inherit them instead of rediscovering them.

### Gap 1 -- Intra-bar protective-exit semantics (the stop-loss family)

The largest unscheduled family. Strategies whose definition includes hard
intra-bar exits -- trend-following with stops, breakout strategies with
bracket exits, take-profit and trailing-stop families -- cannot be
expressed honestly today. Pulse-granularity approximation (observe breach
at close, exit at next open) is a materially different strategy when the
economics live in the stop discipline. The pieces exist around the gap:
OHLC bars support the standard conservative intra-bar trigger simulation
(worst-case fill within the bar range); the execution-policy north star
(`rfc/rfc_execution_policy_pipeline_audit_signal_north_star.md`) has an
"order policy / sizing" pipeline stage where this belongs; and the
2026-06-07 MAE/MFE excursion entry plans stop *calibration* analytics
with no stop *execution* semantics to calibrate for. The OMS synthesis
correctly keeps strategies as target-vector functions, which means
protective exits must be an execution-policy declaration, not strategy
code -- and that declaration surface is undesigned.

**Routing:** scope inside the execution-policy pipeline arc (order-policy
stage), not as a fresh seam. Conservative intra-bar fill bounds and their
determinism contract are the core design questions.

### Gap 2 -- Lot-selection and tax-aware accounting policies

FIFO is hardcoded into both accounting paths (it is in the kernel's
name). Strategies and workflows that depend on which lots close -- HIFO,
specific-lot identification, tax-loss harvesting -- are unsupported and
appear nowhere in the corpus. The closed accounting enum's error message
says future accounting models require a separate RFC, but no entry
records lot-selection policy as a candidate family. For the retail / PM
audience, tax-aware rebalancing is a strategy class, not an accounting
nicety.

**Routing:** the accounting-model RFC family (the same seam the closed
`compiled_accounting_model` enum reserves). Lot-selection policy is an
accounting-policy axis orthogonal to the compiled-vs-canonical axis; an
RFC must decide whether policy is per-run identity (hash-bearing) and
how R/C++ parity extends to non-FIFO policies.

### Gap 3 -- Time-accrual cost events (interest, borrow, funding)

The cost API is fill-event-based by design: costs resolve on accepted
fill proposals. An entire cost family accrues on balances over time
instead: interest on idle cash, borrow fees on short positions,
perpetual-futures funding payments, margin interest. No entry names the
accrual family, and two scheduled items collide with it head-on: the
crypto-readiness spike (perps are economically defined by funding
payments) and the shorting gate (short backtests without borrow costs
systematically flatter every market-neutral result). This is an
event-grammar question -- a ledger event type driven by time rather than
fills.

**Routing:** the v0.2.x "explicit accounting-critical event types" RFC
is the natural home; the crypto-readiness spike and the shorting
contract RFC (Gap 4) must both name it as a dependency when they open.

### Gap 4 -- The shorting/leverage contract RFC is a gate without a seed

Referenced three times as a predecessor gate (long-short authoring
helpers; Palomar dollar-neutral / market-neutral / leverage
constraints), but it has no entry of its own scoping what it must bind.
The engine mechanically tolerates negative targets and the FIFO kernel
already handles short lots correctly, so the temptation will be to
"just allow it" -- when the actual contract questions are: short
proceeds cash treatment, borrow availability and cost (Gap 3), margin /
maintenance semantics for equities distinct from the derivatives arc,
and what `ledgr_risk_long_only()` defaulting means once shorting is
legal. Risk if left unscoped: v0.2.x Palomar constraint scoping arrives
and finds its named predecessor is an empty pointer. Pairs / statistical
arbitrage -- a headline strategy family -- sits entirely behind this
gap plus Gap 3.

**Routing:** give the shorting/leverage contract RFC its own seed-shape
entry (or seed) before v0.2.x Palomar constraint scoping begins; bind
the Gap 3 dependency explicitly in that seed.

### Non-commitments

- this entry authorizes nothing; it records gaps and routing;
- no public API, event schema, or accounting semantics are bound here;
- gap priority ordering is left to the cycles that consume them
  (execution-policy arc, accounting-model RFC family, accounting-event
  RFC, v0.2.x Palomar scoping);
- "not scheduled" claims are as of 2026-06-11; sweep this entry against
  the corpus before citing it in a future packet.

</details>

<a id="h038"></a>
### 2026-06-09 [research] Selection-session archive / evaluation registry is parked, not committed

Saved sweeps and promotion lineage exist. What defines a selection session
across discarded experiments, and would recording it require automatic writes?
See [H093](#h093) for a selection spanning several sweeps and individual runs.

<details>
<summary>Original note (H038)</summary>

Discussion around a snapshot-scoped "candidate graveyard" surfaced a real
future substrate idea but not a current product commitment. The strong version
is not a generic auto-persisted table of every evaluation keyed only by
`snapshot_hash`; it is a selection-session archive that records which
candidates were considered together, under which scoring / validation protocol,
on which snapshot, slice, fold, metric context, cost model, risk chain, and
seed surface.

Possible future use:

- reopen the research decision that produced a promoted run;
- support selection-integrity diagnostics that need the candidate family and
  validation protocol, not just the winning candidate;
- connect walk-forward sessions, retained sweep evidence, and promotion
  lineage into one inspectable audit trail;
- preserve enough trial-count evidence for later PBO / CSCV / DSR style
  diagnostics without pretending provenance itself proves statistical validity.

Reasons not to promote now:

- user demand for an explicit evaluation registry is speculative;
- v0.1.9.2 already provides explicit sweep persistence for saved exploratory
  evidence;
- v0.1.9.4 walk-forward should first establish the operational session shape;
- auto-persisting scalar evaluation rows by default would change ledgr's
  side-effect model and create cleanup, schema, privacy, migration, and
  parallel-write obligations;
- snapshot-level row accumulation can overstate selection families by mixing
  unrelated research sessions against the same data.

If this comes back, the entry point should be a dedicated RFC after the
walk-forward MVP and first selection-diagnostics scoping work. The RFC should
start from session identity rather than snapshot identity, make persistence
defaults explicit, and decide whether the feature is an index over existing
sweep / walk-forward artifacts or a new always-on write path. Until then,
existing packets should only preserve identities and promotion lineage that keep
such an archive possible later.

</details>

<a id="h039"></a>
### 2026-06-09 [research] ML-first capability shape for v0.2.x

[Imported predictions](ledgr_roadmap.md#external-predictions) bind
external model identity. [Managed fits](ledgr_roadmap.md#ml-research)
add persistence and refitting. What artifacts and environment evidence
must travel with a run to reproduce inference across machines? Which
failures should invalidate a fit or prevent its reuse? See [H028](#h028).

Can two strategies share predictions when only the allocation rule
changes? Which inputs, fitted transforms and cutoffs would make reuse
unsafe? A score that depends on a candidate's own positions raises the
[sequential inference question](#h092).

<details>
<summary>Original note (H039)</summary>

A 2026-06-09 review of whether ledgr is usable with ML models concluded the
existing strategy contract, walk-forward windowing, sweep candidate identity,
and feature path are sufficient for a useful class of ML strategies today:
pre-trained model loaded into closure, `predict()` called per pulse,
hyperparameter sweeps under future PBO / CSCV / DSR correction. That is enough
to honestly describe ledgr as ML-compatible. It is not enough to describe ledgr
as ML-first.

Closing the gap needs four pieces named explicitly so a v0.2.x packet can scope
them as one coherent cycle rather than discovering the need ad hoc:

1. **Model artifact identity (`model_artifact_hash`).** `strategy_hash`
   captures source bytes, not the bytes of a pre-trained model loaded from
   disk. Two runs with the same strategy code but different trained models
   currently produce the same `strategy_hash`. Honest ML reproducibility wants
   a first-class `model_artifact_hash` that threads into `config_hash` the
   way `cost_model_hash` does. Constructor sketch:
   `ledgr_strategy_artifact(model)` wraps a model with its serialized-bytes
   hash; the hash flows into identity composition as a sibling of cost / risk
   / metric-context hashes.

2. **Train hook distinct from inference loop.** ML workflows fit on a train
   window and predict on a test window. Today training has to happen inside
   the strategy callback on the first pulse, which misattributes telemetry
   and conflates contracts. A `ledgr_strategy_ml(train = , predict = )`
   constructor would let walk-forward call `train()` once per fold's test
   window and cache the trained model under the fold's `candidate_key`. Fold
   core unchanged; only the strategy-contract wrapper.

3. **Prediction-table provenance with PIT semantics.** A common ML pattern is
   generating predictions ahead of time and storing them as a table; the
   strategy then queries `predictions_at(ts_utc, instrument_id)` rather than
   running inference per pulse. Requires the v0.2.x PIT data tables RFC plus
   a prediction-store with hash-bound provenance back to (model artifact +
   feature set + training window). Also unlocks heavy-compute / Python-GPU
   models via precompute-and-query rather than per-pulse roundtrips.

4. **Label-leakage instrumentation.** ML backtests systematically have labels
   accidentally derived from future data. The feature-level no-lookahead
   checks do not catch this because labels are a different surface from
   features. A label-PIT contract would bind that labels are visible during
   training only, not during the pulse loop, and would name a classed
   condition for the runtime-visible-label case.

Sequencing dependencies:

- Selection-integrity diagnostics (PBO / CSCV / DSR / CPCV) should ship before
  ML-first capability. The hyperparameter-sweep selection-bias problem is the
  hardest part of honest ML backtesting; solving it first makes ledgr's ML
  story differentiating rather than "another backtester with `predict()`."
- v0.2.x PIT data tables are a hard predecessor for items 3 and 4.
- Item 2's `ledgr_strategy_ml()` constructor sits cleanly on top of the
  existing strategy helper layer; it does not require its own helper-layer
  cycle.

Indicative minimum-viable v0.2.x cycle:

```text
v0.2.x PIT data tables RFC
  -> model_artifact_hash + ledgr_strategy_artifact() helper
  -> ledgr_strategy_ml(train, predict) constructor
  -> prediction-store with PIT-bound provenance
  -> label-PIT contract + classed leakage condition
```

Total scope is roughly comparable to the v0.1.9.1 cost-API arc if the four
pieces are scoped together.

The earlier inline note in this file ("ML strategy artifact management
depends on stable walk-forward windows, point-in-time feature tables, model
artifact identity, prediction-table provenance, and selection diagnostics.
Do not bolt it on as 'call `predict()` inside a strategy.'") stands; this
entry names the concrete pieces that would operationalize it. The current
[ML-architecture pipeline row](rfc/README.md#ml-architecture) owns the accepted
causality and model-lifecycle obligations. This entry remains non-binding
parking until that row's causal-history and concrete-workflow trigger fires.

Non-commitments:

- this is not a roadmap commitment;
- no public API is bound by this entry;
- naming sketches are illustrative, not contractual;
- if v0.2.x sequencing pulls PIT data tables later than expected, the ML-first
  capability cycle slides with it.

</details>

<a id="h040"></a>
### 2026-06-09 [research] Post-sweep candidate clustering as selection-integrity input

Would clustering retained return paths reveal redundant candidates? Method,
stability and implications for multiple testing remain speculative.

<details>
<summary>Original note (H040)</summary>

A 2026-06-09 conversation about cross-sectional features surfaced a low-risk
immediate-value capability worth naming separately from the harder
cross-sectional indicator design: clustering sweep candidates by return-stream
similarity AFTER a sweep completes, as a diagnostic over the candidate space.

The proposition is simple. Sweep candidates carry retained return series
under the v0.1.9.2 retention contract. Clustering those return streams
identifies which candidates are effectively running the same bet wearing
different parameter clothes. A 240-candidate sweep that clusters into 12
groups has 12 effective independent trials, not 240, which directly informs
PBO / CSCV / DSR multiplicity-correction methodology when the
validation-toolkit cycle opens.

This capability is risk-free because it lives entirely on the analysis side:

- does not affect trading decisions, so no leakage path back into the
  backtest;
- consumes already-stored sweep artifacts, no new precomputation surface
  needed;
- does not enter the fold core, the strategy callback, the risk chain, the
  cost model, or the persistence schema;
- composes with selection-integrity diagnostics as the natural
  effective-trial-count input, but does not pre-empt their design.

Indicative public shape (illustrative, not contractual):

```r
clusters <- ledgr_sweep_cluster(
  sweep_results,
  method = "kmeans",
  k = 12L,
  signal = "period_return"
)
# returns a tibble mapping candidate_id to cluster_id with cluster centroids
# and effective-independent-trial-count summary
```

Sequencing dependencies:

- v0.1.9.2 sweep retention infrastructure must be present (it is);
- selection-integrity diagnostics RFC scoping should reference this capability
  as the effective-trial-count input rather than redefining it;
- this is independent of the cross-sectional indicators question (see paired
  entry below); it is a pure post-hoc analyzer over sweep return matrices and
  reuses no fit machinery.

Indicative slot: v0.1.9.x post-walk-forward, or rolled into the
selection-integrity diagnostics packet when that lands. Could ship earlier
if a focused doc-and-helper packet has bandwidth.

Route: open a focused evaluation RFC only when a real selection workflow needs
an effective-trial-count method and can supply retained-return evidence.

Non-commitments:

- this is not a roadmap commitment;
- no public API is bound by this entry;
- the constructor sketch is illustrative;
- clustering method selection (kmeans vs hierarchical vs Gaussian mixture)
  is a v0.2.x design choice, not a horizon commitment.

</details>

<a id="h041"></a>
### 2026-06-09 [research] Cross-sectional indicators are a v0.2.x capability cluster

The [factor workflow](ledgr_roadmap.md#factor-research) covers ranks,
eligibility and reusable panels. What dependency, seed and artifact
semantics would a learned cross-sectional transform require beyond
these deterministic operations?

**strand follow-up, 2026-12-22.**
How sensitive are selections to near ties after
[residualisation and rank normalisation](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/utilities.R#L324-L467)?
Would [input statistics](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/CrossSection.R#L199-L235)
help distinguish signal decay from a mapping change or a batch of revised
filings? Compare rank persistence on common names with changes in coverage
and quantile membership.

<details>
<summary>Original note (H041)</summary>

A 2026-06-09 conversation about clustering as a strategy feature surfaced
that ledgr's feature engine is instrument-local: one instrument's series in,
one series out. Cross-sectional features (clustering by trailing
characteristics, factor exposures, ranks within universe, beta against
universe mean, cross-sectional residuals) need whole-universe-at-t in, one
value per instrument out. ledgr has no native surface for this. This is a
real architectural gap.

But cross-sectional indicators are not a standalone feature-engine
extension. They sit at the intersection of four pieces, three of which are
already on the roadmap or in horizon:

- feature engine architecture (current instrument-local shape);
- PIT data tables (v0.2.x roadmap: `known_at`, `available_at`,
  `effective_at`, alignment policy);
- ML strategy artifact management (the 2026-06-09 ML-first capability shape
  entry above);
- walk-forward (v0.1.9.4) with its `hydration_start` / `scoring_start` /
  `execution_start` / `opening_state_policy` window semantics.

Cross-sectional fitted indicators are functionally "ML strategy artifact
management applied to a model that produces per-instrument output." Same
machinery, same identity discipline.

Hard design problems this surface raises that need RFC-level attention before
any public API is bound:

- **Fit schedule semantics.** "Refit monthly" is gestural. Precise binding
  needs: does the refit fire at the start of the test window or mid-window?
  Does it trigger warmup hydration? Does the fit at time t use data through
  t-1 (strict) or through t (inclusive)? How does the schedule interact with
  walk-forward fold boundaries?
- **Identity composition.** The feature value at time t depends on (fit window
  + fit method + fit params + input feature set + universe + fit schedule).
  Needs a `fit_artifact_hash` analogous to the `model_artifact_hash` in the
  ML-first entry. Without it, two runs with identical strategy / features /
  params / risk / cost can produce different feature values if the underlying
  fits drift, and `config_hash` will not catch it.
- **Dependency graph among features.** Cross-sectional indicators commonly
  consume per-instrument scalar indicators (k-means on rolling volatility,
  ranks within universe by momentum, PCA on returns correlation matrix).
  This is a layered feature engine, not the current flat shape. Needs:
  declared input dependencies on cross-sectional constructors; topological
  sort for precompute order; identity composition where cross-sectional hash
  includes input indicator hashes; cache invalidation across layers when an
  upstream indicator changes.
- **Seed management for stochastic fits.** k-means initialization, SGD
  embeddings, random projections, RANSAC-like procedures all introduce
  non-determinism. Needs: per-fit seed derivation from `master_seed`; seed
  isolation across candidates (a `k = 4` fit must not leak entropy into a
  `k = 8` fit); possible multi-seed averaging for robust fits; integration
  with the existing `execution_seed` machinery.
- **Precomputation and fit-artifact storage.** Pulse-time refitting is
  prohibitive. Realistic workflows refit sparsely (monthly / quarterly) and
  look up cached fitted artifacts per pulse. Needs a fit-artifact store with
  PIT lookup semantics, same shape as the prediction-store named in the
  ML-first entry.

Related but worth noting separately: cross-sectional features could be
consumed by the risk chain, not just the strategy callback. A
`ledgr_risk_one_per_cluster(cluster_feature_id, n_per_cluster)` step that
reads cluster_id and zeros targets exceeding a per-cluster cap fits the
chainable risk architecture naturally. Cluster-id-as-portfolio-constraint is
structurally cleaner than cluster-id-as-alpha and avoids the methodology
question of whether clusters predict returns. Same observation applies to
factor exposures, sector caps, and beta-neutrality.

Sequencing dependencies:

- PIT data tables (v0.2.x) are a hard predecessor;
- ML-first capability shape (v0.2.x, see 2026-06-09 ML-first entry) shares
  most of the load-bearing machinery; cross-sectional indicators should be a
  named workstream inside that packet, not a separate cycle;
- walk-forward (v0.1.9.4) must be stable so fold-boundary semantics for refit
  scheduling are bound;
- a layered feature engine architecture is a predecessor for any
  cross-sectional surface that consumes other indicators.

Indicative slot: v0.2.x ML-first capability packet as a named workstream.
Not earlier, not standalone.

Route: the first concrete cross-sectional or ML workflow opens that packet
after the history surface exists; this entry does not authorize an engine.

Non-commitments:

- this is not a roadmap commitment;
- no public API is bound by this entry;
- the `ledgr_xs_indicator()` and `ledgr_ind_cluster()` constructor sketches
  discussed are illustrative, not contractual;
- the cluster-as-risk-step note is a downstream application, not a separate
  cycle.

</details>

<a id="h042"></a>
### 2026-06-09 [risk] Risk-chain constraint expansion RFC family (Palomar-anchored)

Which additional portfolio constraints belong in a risk chain or solver?
Long-only and maximum-weight steps exist. Short or leveraged helpers require
their own contract.

**strand follow-up, 2026-12-22.**
A sector starts at 24% against a 20% cap and the maximum sale today
reduces exposure by one percentage point. Should the strategy refuse,
preserve the book, require improvement or permit a declared relaxation?
Compare [strand's relaxation rule](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/PortOpt.R#L1242-L1281).
Which constraints must remain hard? Could a reader recover the original
and relaxed bounds, starting exposure, proposed weights, solver outcome
and realised exposure, including [liquidity effects](#h058)?

<details>
<summary>Original note (H042)</summary>

A 2026-06-09 review of Palomar (2024) Chapter 6 against ledgr's current
risk-chain step set found that ledgr ships 1.5 of 10 canonical portfolio
constraints: long-only fully via `ledgr_risk_long_only()`, and the upper
half of a symmetric box via `ledgr_risk_max_weight()`. The remaining 8 are
intentionally deferred per the v0.1.9.3 chainable-risk synthesis Section 2
minimum-adapter-set scope. See `inst/design/methodology_references.md`
Palomar entry for the full coverage table and citation anchors.

The gap is strategic, not accidental. But it will define ledgr's positioning
ceiling as the package moves toward CRAN and beyond: serious quantitative
portfolio research expects at minimum long-only, capital budget, asymmetric
box, turnover, and some form of risk constraint (sector cap, beta, or
tracking error). That is 5 of 10. Until ledgr covers most of those, the
honest framing is "research framework for simple strategies," not "research
framework for portfolio research."

Closing the gap is not one RFC. Different constraints need different
machinery and predecessors:

- **Long-only / asymmetric box / max-weight refinements.** In-place
  additions to the current risk-step model, no new context fields, no
  solver dispatch. Could open as a focused v0.1.9.x or v0.2.x cycle once
  v0.1.9.5 docs land.
- **Cardinality `||w||_0 <= K`.** Non-convex constraint. Either
  select-top-k-style heuristic (cheap, in the risk chain) or solver
  dispatch (out-of-fold, in portfolio optimization scaffolding). First
  design fork future RFCs will hit.
- **Turnover `||w - w_0||_1 <= u`.** Needs current-position state exposed
  to the risk context. The v0.1.9.3 spec §14 standing future-context
  obligation must land first.
- **Market-neutral / beta / tracking error.** Needs v0.2.x benchmark
  context plus the beta substrate (see the 2026-05-24 beta-as-three-uses
  horizon entry). Far downstream.
- **Dollar-neutral / leverage `||w||_1 <= u`.** Needs long-short authoring
  support (gated on the shorting / leverage contract RFC per the
  2026-06-01 horizon entry).
- **Margin.** v0.2.x derivatives arc territory; permanently out of scope
  for v0.1.x per the whole-second / spot-only contract bindings.

This implies the constraint expansion is a multi-cycle family of RFCs at
different points in the roadmap, not a single packet. Trying to scope them
all together would mix near-term (asymmetric box, cardinality heuristic)
with far-future (margin, dollar-neutral) and produce a packet that cannot
ship.

Cross-cutting decisions any expansion RFC in this family must bind:

- **Quantity-space vs weight-space translation.** Palomar writes
  constraints in weight-space (`w` summing to 1 or zero). ledgr's risk
  chain operates in quantity-space. The translation
  `quantity = weight * decision_equity / decision_price` is mechanical for
  long-only fractional workflows and is what `ledgr_risk_max_weight()`
  already does internally. Any expansion RFC must bind the translation
  explicitly so "max weight 0.20" interpreted on `|w|` versus on
  `|w * P / E|` does not silently drift.
- **Convex vs non-convex partition.** Most Palomar constraints are convex
  (long-only, box, turnover via L1, market-neutral, dollar-neutral,
  leverage via L1) and can live as chainable risk-step adapters.
  Cardinality is non-convex; future risk-step extensions must decide
  between heuristic in-chain implementation and solver dispatch out-of-
  fold. This decision also tells future portfolio-optimization-scaffolding
  work which Palomar constraints become risk-step adapters versus
  PortfolioAnalytics / CVXR adapter targets.
- **Vocabulary stability.** Future risk-step names should follow Palomar's
  labels where they fit naturally. `ledgr_risk_box_weight()`,
  `ledgr_risk_cardinality()`, `ledgr_risk_turnover()`,
  `ledgr_risk_market_neutral()` are the anchored names. Do not coin
  alternatives.

Sequencing dependencies:

- the asymmetric box and minimum-weight cycle has no hard predecessor
  beyond the v0.1.9.3 risk-chain architecture (shipped);
- turnover needs the v0.1.9.3 spec §14 future-context obligation bound;
- cardinality needs an explicit heuristic-vs-solver decision; if heuristic
  is chosen, it can ship near-term, if solver is chosen, it sits in
  portfolio optimization scaffolding;
- market-neutral / tracking error sit behind the v0.2.x benchmark
  substrate; not earlier;
- dollar-neutral / leverage sit behind the long-short contract RFC; not
  earlier;
- margin / leverage with derivatives sits in the v0.2.x derivatives arc.

Indicative slot for the first member of the family: an
asymmetric-box-plus-cardinality-heuristic cycle could open as a focused
v0.2.x packet once the v0.1.9.x arc closes and v0.1.9.5 docs land. Later
members slot in as their predecessors come online.

Related horizon entries that share the same v0.2.x cluster and should
coordinate at scoping time:

- 2026-06-07 portfolio optimization scaffolding (four-level decomposition
  and architectural footguns);
- 2026-05-24 beta as three distinct uses;
- 2026-06-01 strategy callback contract + authoring helpers
  (long-short / hedged / levered authoring helpers gating);
- 2026-06-09 ML-first capability shape (model artifact identity + PIT
  data tables that this family shares predecessors with);
- 2026-06-09 cross-sectional indicators are a v0.2.x capability cluster
  (cluster-as-risk-step is a downstream application of this family).

Route: a real portfolio constraint selects one bounded member of this family
for a portfolio/risk RFC; the family itself is not an implementation owner.

Non-commitments:

- this is not a roadmap commitment;
- no public API is bound by this entry;
- the `ledgr_risk_box_weight()` / `ledgr_risk_cardinality()` /
  `ledgr_risk_turnover()` / `ledgr_risk_market_neutral()` constructor
  sketches are illustrative, not contractual;
- the cardinality heuristic-vs-solver decision is named here as the first
  design fork; it is not resolved here;
- which constraint cycle opens first is a v0.2.x scoping decision, not a
  horizon commitment.

</details>

<a id="h043"></a>
### 2026-06-09 [ux] Weight-strategy wrapper as alternative authoring surface

Schedules and explicit weight-to-target helpers exist. Is a weight-returning
callback useful enough to define cash, omissions and price handling separately?

<details>
<summary>Original note (H043)</summary>

**Status update 2026-06-12: rebalancing schedule policy -- generalized
to ALL strategies, not wrapper-only.** A 2026-06-12 design conversation
added rebalancing intervals to this surface's design space, then
generalized them on a maintainer observation: "in general all
strategies could use that -- hold until the next date." The eventual
RFC inherits the following considerations instead of rediscovering
them.

- **General schedule decorator, weight wrapper as consumer.** The
  calendar policy is a strategy-level concept applicable to any
  `function(ctx, params)` strategy: a decorator (indicative shape
  `ledgr_strategy_schedule(strategy, rebalance = "monthly")`) that on
  non-scheduled pulses emits hold-shaped targets WITHOUT calling the
  inner strategy. `ledgr_weight_strategy()` consumes the same schedule
  machinery rather than owning it; one schedule concept, two authoring
  surfaces.
- **Skip-callback semantics must be bound.** "Hold until next date"
  means the inner strategy is not called on non-scheduled pulses: its
  `state_prev` does not advance and its features are not read. That is
  the honest semantics and the cheap one (a monthly EOD strategy skips
  ~95% of strategy callbacks), but stateful strategies that expect
  per-pulse state updates behave differently under a schedule --
  document, do not paper over. MVP shape is a pure strategy-layer
  decorator (zero fold-core touch; ctx is still constructed).
  Skipping ctx construction entirely on held pulses is a later
  fold-core optimization lever with its own gate.
- **Separate `optimize` from `rebalance` (weight wrapper only).**
  portfolioBacktest's most useful knob split: re-running the optimizer
  (re-estimates mu/Sigma from a lookback window; expensive) is a
  different decision from re-trading back to existing target weights
  (drift correction). Monthly-rebalance, quarterly-reoptimize is a
  standard institutional pattern; conflating the knobs forecloses it.
  Re-estimation is a weights concept and stays wrapper-level.
- **Drift bands compose with the calendar and are already parked.**
  Band-triggered rebalancing ("trade only when a weight drifts more
  than x% from target") is computable at pulse time from ctx
  (positions, prices, equity -> current weights) and is already named
  in the Pass 2 target-construction helper extensions ("rebalance
  bands"). Calendar and bands AND-compose: check on schedule, trade
  only outside bands. Bands are weight-shaped and stay at the
  weight/helper layer; the calendar schedule is general.
- **Identity and sweepability come free at this layer.** Schedule
  parameters are strategy/wrapper params, so they flow into
  params_hash and candidate identity with zero new machinery -- and
  rebalance frequency becomes a sweepable grid axis for free.
  Frequency-vs-cost is one of the most legitimate sweeps a cost-aware
  backtester offers.
- **Calendar semantics need one bound deterministic rule.** "monthly"
  must mean something exact against the pulse calendar (e.g. first
  pulse of each calendar month), defined without market-calendar
  dependencies, EOD/whole-second clean. One paragraph in the RFC, but
  a bound paragraph: it is result-affecting.
- **Boundary: turnover constraints are not schedules.** The Palomar
  turnover constraint (`||w - w0||_1 <= u`) limits how much is traded
  WHEN a rebalance happens and belongs to the risk-chain constraint
  family; the schedule decides WHEN. The RFC names the distinction so
  users do not reach for the wrong knob.

Non-commitments unchanged; the decorator shape is illustrative, not
contractual. The general schedule decorator now has a staged seed
(`rfc/rfc_strategy_schedule_decorator_v0_1_9_x_seed.md`, written
2026-06-12 as design preservation; cycle deliberately not opened --
see the rfc/README.md pipeline). The wrapper-level knobs (`optimize`,
`bands`) remain with this entry.

A 2026-06-09 conversation about strategy contract space (weights vs
quantities) concluded ledgr should not flip its quantity-space strategy
contract, but should add a `ledgr_weight_strategy()` wrapper constructor as
an alternative authoring surface for users who prefer to think in weights.

Route: repeated authoring boilerplate opens the staged strategy-schedule seed;
weight-specific optimization and bands then belong in its portfolio follow-up.

### The question

Today's strategy contract is `function(ctx, params) -> named numeric target
quantities`. Textbook portfolio construction (Palomar, Markowitz, Lopez de
Prado) operates in weight-space (`w` summing to 1 or zero). The chainable
risk layer (v0.1.9.3) operates in quantity-space with internal weight
translation -- `ledgr_risk_max_weight()` does
`abs(qty * decision_price) <= max_weight * decision_equity`. The question
raised was whether to flip the strategy contract to weight-space to align
with the literature.

### Decision: do not flip the contract

Keep quantity-space as the canonical execution contract:

- **Substrate uniformity.** Fills, ledger events, opening positions,
  snapshots, and the fold core are in quantity-space. The strategy contract
  matching them 1:1 means no translation lives in the middle of the
  execution path.
- **Internal translation already works.** Every Palomar weight-space
  constraint can be expressed in the existing quantity-space chainable
  risk-step pattern (see the 2026-06-09 Palomar constraint expansion family
  entry above for the convention). The math IS in weight-space at the
  constraint level; only the user-facing contract is quantity-space. The
  pattern is established and scales to the rest of the Palomar taxonomy
  without contract changes.
- **Quantity-space is execution-honest.** Crypto fractional quantities,
  equity round-lot semantics, opening positions, and multi-currency
  accounting are all natural in quantity-space and would need a translation
  boundary if the strategy contract were weight-space.
- **Migration cost would be substantial.** Vignettes, examples, tests,
  helpers, demo strategies, and the v0.1.9.3 chainable risk layer all assume
  quantity-space. Pre-CRAN posture authorizes the break but the
  artifact-rewriting cost is real and would set up a second migration
  immediately after the v0.1.9.3 target-risk migration.

### Add a wrapper constructor instead

The cleaner answer is a `ledgr_weight_strategy()` constructor that wraps a
weight-space strategy and translates to quantities at the boundary:

```r
my_strategy <- ledgr_weight_strategy(function(ctx, params) {
  weights <- c(AAA = 0.30, BBB = 0.20, CCC = 0.10, CASH = 0.40)
  weights
})
```

The wrapper handles `quantity = weight * decision_equity / decision_price`
and emits a normal quantity-space target vector. The fold core never sees
weights. Strategy preflight, identity hashing, and the chainable risk layer
all see a normal quantity-space strategy.

Users who want weight-space write weight-space; users who want quantity-
space (especially crypto fractional or explicit-share workflows) write
quantities. Strategy helpers like `target_rebalance(equity_fraction = ...)`
already do something like this implicitly; making the pattern a first-class
wrapper constructor surfaces it.

### Why this is better than flipping

- **Substrate identity preserved.** Quantity-space stays the canonical
  contract; nothing else needs to know about the wrapper.
- **Palomar risk-chain expansion stays clean.** Each new constraint
  (`ledgr_risk_box_weight`, `ledgr_risk_turnover`, etc.) does its own
  weight-to-quantity translation at constructor time. That is already the
  established pattern from `max_weight`. The Palomar entry from 2026-06-09
  explicitly bound this translation as a load-bearing convention; this
  approach honors it.
- **Multi-strategy meta-allocation gets a natural home later.** When the
  portfolio optimization scaffolding lands (2026-06-07 horizon entry), it
  consumes weight-strategy artifacts. The wrapper makes that surface
  composable from day one without retrofitting the strategy contract.
- **Existing artifacts unaffected.** Vignettes, examples, and demo
  strategies all continue to work. The wrapper is additive.

### Indicative constructor sketch (illustrative, not contractual)

```r
ledgr_weight_strategy(
  fn,
  cash_target_id = "CASH",
  normalize = c("none", "to_one", "to_one_with_cash"),
  ...
)
```

Design questions an eventual RFC must bind:

- whether the wrapper validates that weights sum to a constant or trusts
  the user;
- how a cash weight is represented (reserved name, attribute, return-value
  contract);
- whether negative weights are accepted (gated on long-short authoring per
  the 2026-06-01 horizon entry);
- whether the wrapper produces a fully-named target vector or only the
  non-zero weights with the engine completing the rest;
- how decision-time price normalization handles instruments with NA or
  zero prices, consistent with the risk-chain context discipline from
  v0.1.9.3 Batch 5.

### Sequencing dependencies

- v0.1.9.3 chainable risk layer (shipped) -- the established
  weight-to-quantity translation convention this wrapper extends;
- v0.1.9.x decision-time `ctx$equity` and `ctx$vec$close` surfaces
  (shipped) -- the context the wrapper consumes;
- portfolio optimization scaffolding (v0.2.x, 2026-06-07 horizon entry) --
  the future surface that benefits most from this wrapper;
- strategy callback + authoring helpers (2026-06-01 horizon entry) -- this
  wrapper is naturally a member of that helper family;
- Palomar constraint expansion family (2026-06-09 horizon entry above) --
  every constraint added there benefits from a weight-space strategy
  authoring surface that does not require contract changes.

### Indicative slot

A focused v0.2.x cycle, plausibly bundled with either the portfolio
optimization scaffolding or the strategy authoring helpers Pass 2 work.
Small surface (one constructor + tests + docs), no fold-core touch, no
identity-bytes change.

### Non-commitments

- this is not a roadmap commitment;
- no public API is bound by this entry;
- the `ledgr_weight_strategy()` constructor name and signature are
  illustrative, not contractual;
- whether the wrapper validates weight-sum semantics is left to the RFC;
- the cash-weight representation question is left to the RFC;
- which packet this lands in (helpers, scaffolding, or its own cycle) is a
  v0.2.x scoping decision.

</details>

<a id="h046"></a>
### 2026-06-07 [research] MAE / MFE per-trade excursion analytics

How should adverse and favorable excursions be attributed to partial lots and
timed against bar extremes? Trade rows alone do not define the price path.

<details>
<summary>Original note (H046)</summary>

Peterson (2017) treats Maximum Adverse Excursion and Maximum Favorable
Excursion as core per-trade analytics: empirical-risk-stop calibration,
trailing-take-profit identification, and per-trade-quantile diagnostics.
The substrate already exists on ledgr promoted runs (lots + fills
retained, durable equity curve recorded); no public helper computes the
excursions today.

A future `ledgr_run_excursions()` helper would consume the existing fills
and per-pulse OHLC (or higher-frequency data when available) and emit a
per-trade tibble with MAE / MFE / time-to-MAE / time-to-MFE columns. The
flat-to-flat trade definition is the natural groupwork; multi-asset and
non-spot accounting would extend the helper once the trade-definition RFC
(flat-to-reduced vs increased-to-reduced) opens.

This is a small future helper, not a major architectural addition. It
fits naturally inside the v0.2.x diagnostic-retention surface or as a
standalone parallel release between named ticks. The promotion-context
surface (v0.1.8.x) already exposes the trade-extraction interface
`ledgr_closed_trade_rows()`; MAE / MFE would compose on top of it.

Defer until the spot-FIFO multi-asset accounting question is settled --
otherwise the trade-definition contract is in flux and the excursion
semantics would shift.

This entry is non-authorizing.

</details>

<a id="h047"></a>
### 2026-05-29 [research] Snapshot administration and research-loop helpers deferred

Ranked review and promotion context exist. Which recovery summaries or snapshot
administration tools still add value? H070 covers metadata ownership.

<details>
<summary>Original note (H047)</summary>

The v0.1.8.6 `LDG-2451` gate for snapshot administration, ETL provenance,
sweep-review helpers, and promotion-recovery-summary helpers was deferred by
maintainer decision during release closeout. The work remains useful, but it is
not required for the v0.1.8.6 materialization, benchmark, and attribution cycle,
and it should not distract from the v0.1.8.7 Optimization Round 2 hot-path
lanes.

When revived, likely in a v0.2.0-class RFC/spec cycle, keep the original shape:
separate engine-computed metadata, user-supplied descriptive metadata, and
administrative lifecycle state; preserve `snapshot_hash` independence from
mutable user metadata; keep sweep-review helpers explicit about ranking rules;
and keep promotion-recovery summaries factual rather than automated candidate
selection or validation.

This entry records direction, not committed work.

</details>

<a id="h048"></a>
### 2026-05-13 [ux] Future tune-wrapper naming

Does an explicit review and promotion workflow leave a repeated task for a
tuning wrapper? Settle its purpose before its name.

<details>
<summary>Original note (H048)</summary>

After `ledgr_sweep()` exists and the fold core is stable, revisit whether a
convenience wrapper such as `ledgr_tune()` is useful. This should remain parked
until sweep result shape, objective/ranking ownership, and candidate promotion
are stable.

</details>

<a id="h050"></a>
### 2026-05-13 [ux] Research workflow scaffolds and companion templates

Which repeated research workflows deserve reusable project templates beyond the
existing walkthrough and grids? Keep strategy examples distinct from experiment
presets.

<details>
<summary>Original note (H050)</summary>

ledgr may eventually benefit from templates, but the first core-owned template
surface should be research workflow scaffolding rather than alpha/strategy
cookbooks. The useful core template is a complete reproducible study scaffold:
snapshot creation, feature registration, strategy file, feature and strategy
parameter grids, sweep script, held-out validation, report skeleton,
assumptions log, and candidate-promotion checklist.

Possible future core helper:

```r
ledgr_new_research_project(
  path = "research/sma-crossover",
  template = "active-alias-sweep"
)
```

Possible first core scaffold:

```text
my-ledgr-study/
  README.md
  data-raw/
  snapshots/
  R/
    strategy.R
    features.R
    params.R
  scripts/
    01_make_snapshot.R
    02_single_run.R
    03_sweep_train.R
    04_validate_test.R
    05_promote_candidate.R
  reports/
    sweep_review.qmd
    validation_report.qmd
  ledgr.yml
```

The point would be to encode the boring correct workflow: sealed data,
registered features, explicit feature and strategy params, train/sweep/evaluate
discipline, review artifacts, and promotion decisions. Tiny example strategies
such as flat baseline or SMA crossover can appear in core only as contract
demonstrations, not as profitable-strategy templates.

A companion repository can own richer strategy templates after the v0.1.8.4
active-alias and grid-helper UX stabilizes. That repository should be framed as
educational templates or recipes, not official strategies. It can contain
copyable examples such as SMA crossover, RSI threshold, breakout,
mean-reversion, and volatility-filter studies, each with its feature map,
feature grid, strategy grid, sweep script, and explanation. Keeping these
outside the core package lets examples be richer without turning ledgr into a
strategy library.

Suggested split:

- core `ledgr`: `ledgr_new_research_project()` or equivalent scaffold command,
  plus one or two minimal built-in workflow templates;
- companion repo: opinionated educational strategy templates and longer
  walkthroughs;
- core docs: link to the companion repo once it exists, but continue to teach
  the canonical workflow through package-owned examples.

This fits the agentic-research thesis because agents can work more safely in a
known structure with explicit files such as `hypothesis.md`, `strategy.R`,
`params.R`, `sweep_results.rds`, `validation_report.qmd`, and
`promotion_decision.md`.

Do not pull this into v0.1.8.4. Active aliases, grid helpers, pulse-debug
inspection, and the single demo strategy should land first; scaffolding should
encode that stabilized workflow rather than shape it.

The accepted research workflow synthesis places canonical workflow
documentation in v0.1.8.5. Treat that as the prerequisite for any scaffold
helper: first teach the workflow, then generate it only if review evidence
shows project setup remains too costly.

When the v0.1.8.5 spec packet is cut, carry these synthesis-review notes into
acceptance criteria:

- the workflow article should be runnable end to end and should produce or
  walk through a review/report shape matching the synthesis outline:
  hypothesis and data window, snapshot hash and source assumptions, feature and
  strategy declarations, candidate-grid summary, top-N candidate table,
  warning/failure review, equity/drawdown plots, promotion note, and rejection
  rationale for alternatives;
- any small helper admitted by the spec must be documentation-supporting
  inspection or summary ergonomics only. It must not add storage layers,
  dispatch paths, identity surfaces, scaffold generation, or execution
  semantics;
- the spec should name the auditr tasks that exercise the canonical workflow
  and route findings against those surfaces;
- the spec should make visible that point-in-time regressor design is a
  prerequisite for broad ML/factor strategy workflows.

</details>

<a id="h051"></a>
### 2026-05-26 [storage] Snapshot lineage and live data logs

How should corrections and descendant snapshots link to prior seals, and how
could an append-only live observation log produce a replayable snapshot?

<details>
<summary>Original note (H051)</summary>

Long-running research and production use different data lifecycle contracts.
Research snapshots are immutable replay inputs. New historical data, vendor
corrections, universe changes, and multi-vendor comparisons should create new
sealed snapshots rather than mutating old snapshots in place.

Future research-facing snapshot lineage should likely be lightweight metadata,
not a full versioning subsystem:

- `family`: logical group for related snapshots;
- `family_version`: monotonic or date-stamped version inside the family;
- `extends`: previous snapshot when the new snapshot adds later data;
- `supersedes`: previous snapshot when the new snapshot replaces corrected
  history;
- `lineage_note`: human-readable reason for the reseal.

A helper such as `ledgr_snapshot_family()` could make quarterly reseals,
vendor-correction reseals, universe expansion, and walk-forward snapshot
families inspectable without introducing split stores yet.

Production live data is a separate future surface. A promoted algorithm runs
against append-only ticks or bars that arrive after the backtest snapshot. That
surface needs feed identity, session/calendar policy, gap detection, repair or
backfill policy, correction policy, and linkage back to the promotion evidence.
Live ticks or bars should not be appended to the sealed snapshot that justified
the promotion. If live history becomes research evidence, the future workflow
should seal a historical range from the live log into a new immutable snapshot.

Do not implement this in v0.1.8.4. Keep it as production/paper-trading and
long-horizon storage design input. The important near-term rule is the
boundary: immutable snapshots for replay, append-only logs for live observation.

</details>

<a id="h052"></a>
### 2026-05-26 [data] External point-in-time regressor snapshots

[PIT correctness by default](ledgr_roadmap.md#pit-inputs) for numeric
observations now belongs to the [External Data RFC](rfc/README.md#instrument-master-data),
independently of CRAN. Which market-level series fit the same rules?
Would survey forecasts, coded categories or sparse events need different
observation axes, revision rules or missing-value evidence?

**ML4T follow-up, 2026-12-22.**
[Auxiliary data tests](https://github.com/ml4t/backtest/blob/7c9b04fe1b256042b4fa04f1c791d088cc563609/tests/test_runtime_auxiliary.py)
separate publication from eligibility. If an analyst withdraws coverage
and another later resumes it, what evidence links the two series? For a
macro release with several estimates, should a researcher be able to ask
for the initial estimate even after revisions? How much archived
[acquisition history](#h107) would support that claim?

**ML4T follow-up, 2026-12-20.**
For each instrument and observation, which vintage was published by the
decision cutoff? Could [feature eligibility checks](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/test_prepared_features.py)
exclude a later correction and preserve the original producer, model
version and eligibility mask even when a score is supplied externally?

<details>
<summary>Original note (H052)</summary>

Serious quant research eventually needs point-in-time external data beyond
OHLCV bars: fundamentals, macro releases, analyst estimates, vendor factors,
and alternative data. These inputs have vintage semantics. A replay must use
what was known at the historical decision time, not later-revised values.

**Overlaps the 2026-05-25 "Point-in-time data tables" entry** — same v0.2.x
PIT external-data substrate from two angles (this one is the regressor/feature
use case; the other is the table/storage model). The eventual "External Data
And Point-In-Time Regressors" RFC should unify both, and also covers the
late/revised-tick axis of the 2026-05-28 live bad-data resilience entry.

DuckDB is the right default backbone for this in ledgr's foreseeable roadmap.
It is local-first, R-friendly, columnar, and supports ASOF-style lookup patterns
that fit point-in-time joins. That should cover daily, moderate intraday,
fundamental, macro, and many research-scale alternative-data workflows. The
breakpoints are large single-file stores, tick-scale data, and multi-writer
team platforms; those remain split-store or external-backend questions.

Future design should likely introduce sealed regressor snapshots with their
own lineage and hashes, then expose PIT-correct lookup/projection into the
existing pulse context:

```text
regressor source data
  -> sealed regressor snapshot with vintage metadata
  -> PIT-correct projection at pulse timestamps
  -> ctx feature/regressor values
```

Do not implement this opportunistically inside active aliases, ML, or adapter
work. It deserves a dedicated "External Data And Point-In-Time Regressors" RFC
covering schema, vintage fields, ASOF lookup semantics, leakage prevention,
lineage, feature-map integration, and storage scale breakpoints.

This should precede broad ML/factor strategy workflows. Those workflows depend
on vintage-correct external inputs, so model artifact provenance alone is not
enough.

</details>

<a id="h053"></a>
### 2026-05-25 [education] Strategy family field guides

Which strategy families merit field guides with economic motivation, validation
and failure modes beyond the agreed strategy-pattern teaching?

<details>
<summary>Original note (H053)</summary>

Future documentation should include literature-informed field guides for major
EOD trading strategy families. These are broader than reference strategy
templates: the goal is to teach the economic rationale, data requirements,
implementation shape, leakage risks, validation protocol, metrics, and
cost/capacity caveats for each family.

Possible families:

- time-series momentum;
- cross-sectional momentum;
- mean reversion;
- trend following and moving-average systems;
- carry or yield;
- value;
- quality;
- low volatility or defensive equity;
- sector or asset rotation;
- pairs or spread trading;
- event or earnings drift;
- volatility targeting;
- benchmark-aware active equity.

Each field guide should be literature-informed, with recognizable sources for
the economic rationale and known critiques. User-facing articles should stay
readable and practical, but they should not be winged. They should include a
short further-reading section and make clear that ledgr examples are
educational implementations, not trading advice or profitability claims.

Suggested article shape:

```text
1. Economic idea
2. Literature anchor
3. Data requirements
4. Causality/leakage traps
5. Minimal ledgr implementation
6. Variants
7. Metrics that matter
8. Validation protocol
9. Costs, capacity, and failure modes
10. Further reading
```

This depends on several future roadmap layers: target construction helper
extensions, benchmark context and active metrics, walk-forward and selection
integrity diagnostics, liquidity/capacity policy, point-in-time data tables,
corporate actions/instrument master, and reference strategy templates. It is
therefore a v0.2.x+ documentation/education arc, not near-term v0.1.8 work.

</details>

<a id="h054"></a>
### 2026-05-13 [research] Deferred strategy and integration families

Scheduling and indicator adapters cover parts of the old list. Pairs, event
strategies, additional backends and model-serving integrations still need
individual use cases. Under the [2026-12-23 ML direction](rfc/README.md#ml-prior-art),
could pins and vetiver recover a particular fit and its input schema?
Which [research records](#h039) must still travel separately for someone
to inspect a score without loading the model?

<details>
<summary>Original note (H054)</summary>

The shortened roadmap no longer carries detailed scope for portfolio
optimization support, calendar/event-driven strategies, pairs and spread
trading, reporting adapters, additional indicator backends, ML strategy
artifact management, or expanded asset-class support. Keep these families
parked until the research-to-paper arc is stable enough for focused RFCs.

Do not confuse full portfolio optimization with the existing helper pipeline
(`signal_*()` -> `select_*()` -> `weight_*()` -> `target_*()`). The
`Target construction helper extensions` horizon entry owns small additions to
that helper surface. Full solver-style portfolio optimization remains deferred.

ML strategy artifact management depends on stable walk-forward windows,
point-in-time feature tables, model artifact identity, prediction-table
provenance, and selection diagnostics. Do not bolt it on as "call `predict()`
inside a strategy."

The likely long-term abstraction is still pulse-based. An ML strategy should
make decisions at the same no-lookahead pulse boundary as every other ledgr
strategy:

```text
current pulse context -> model prediction or prediction lookup -> target vector
```

Naively calling `predict()` inside every pulse will be expensive, especially
for cross-sectional models, wide universes, and large sweeps. That cost should
be handled with implementation choices rather than by changing the abstraction:
load models once per run/candidate, precompute prediction matrices when the
model and feature set are fixed, cache prediction artifacts by snapshot hash,
feature-set hash, alias-map hash, and model artifact hash, and let strategies
read prediction values from the pulse context when that is the chosen mode.

Future ML design should distinguish:

- live pulse prediction: clearest semantics, highest cost;
- precomputed prediction artifacts: faster for sweeps and replay, still causal
  if generated from point-in-time features and immutable model artifacts.

Do not lock this API now. The insight to preserve is that ML decisions remain
pulse decisions; optimization should move model loading and prediction
materialization out of the hot path when possible.

When ledgr reaches ML strategy workflows, `pins` and `vetiver` are likely the
right boundary tools for model artifacts. `pins` can version and share R
objects or files on local, Posit Connect, S3, and related boards with metadata,
versions, and hashes. `vetiver` builds on that model-artifact layer for trained
models, input prototypes, deployment, model cards, environment checks, and
monitoring.

Future policy should likely be:

- ledgr DuckDB store remains the source of truth for sealed snapshots, runs,
  sweeps, fills, metrics, promotion notes, and references to external model
  artifacts;
- `pins` / `vetiver` own trained model objects, model metadata, input
  prototypes, renv lockfiles, model cards, and monitoring artifacts;
- ledgr provenance records exact model artifact references such as board,
  name, version, pin hash, training snapshot hash, feature-set hash, alias-map
  hash, and strategy hash;
- ledgr must not depend on "latest model" lookup for deterministic replay. A
  backtest or promotion record should identify an immutable model version or
  hash;
- live vetiver endpoints are production-serving surfaces, not replay evidence,
  unless they resolve back to a specific pinned model artifact.

Do not turn this into a near-term dependency decision. The relevant ledgr API
surfaces are not stable yet, and pins/vetiver integration deserves its own RFC
when ML workflows become active scope. For now, workflow/artifact-topology RFCs
may mention pins/vetiver as future-compatible tools, but should not lock a
production API around them.

</details>

<a id="h055"></a>
### 2026-05-16 [research] Randomized and blocked slice diagnostics

Which additional blocked or randomized protocols preserve temporal order and
address a demonstrated evaluation gap?

<details>
<summary>Original note (H055)</summary>

Walk-forward should ship before randomized slice protocols. For time series,
"random slices" must not mean arbitrary row-level train/test splits that violate
causality. Future designs should build on the walk-forward window model and
make slice semantics explicit.

Possible future protocols:

- random contiguous train/test windows;
- random anchored train/test windows;
- blocked or bootstrapped windows with no-lookahead constraints;
- combinatorial symmetric cross-validation;
- PBO/CSCV-style selection-bias diagnostics.

These should remain separate from the first `ledgr_walk_forward()` release.
They require stable sweep result shapes, metric context, grid ergonomics,
parallel dispatch, slice-aware feature validation, and a clear explanation that
provenance records what happened but does not prove selection integrity.

The accepted first walk-forward design is
`inst/design/rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md`
(with Amendment 1 dated 2026-06-04 in Section 14, Amendment 2 dated 2026-06-04
in Section 16, and Section 17 ticket-cut gates; final-review artifact and
closure update at
`inst/design/rfc/rfc_walk_forward_evaluation_v0_1_9_x_final_review.md`).
Amendment 2 strengthens four Amendment 1 routings from procedural constraints
on open spec-cut questions to substantive defaults: opening-state policy
defaults to `carry_test_state` with a warned `flat_test_state` opt-in;
selection rules fail closed for level metrics with metric-registry
classification; extraction has no implicit fold default and requires a
`selection_rationale` when `"latest"` is used; and default print method's data
contract is an operational per-fold degradation table with named fields and a
render-order contract. Section 17 binds a two-gate ticket-cut matrix
(packet-open and release-gate enforcement) over Amendments 1 and 2. Future
diagnostic work should consume its fold/session/score artifacts rather than
reopening the v1 wrapper-over-run/sweep architecture, and must not assume
per-fold independence under the `carry_test_state` default (see synthesis
Section 16.6 path-dependency obligation).

Route: a study that needs randomized or blocked windows opens an evaluation
RFC over the shipped walk-forward and PBO artifacts; no generic protocol is
scheduled now.

</details>

<a id="h056"></a>
### 2026-05-13 [infrastructure] Parallel interrupt and partial-result semantics

Should an interrupted sweep retain partial results? This would require explicit
completion, identity, persistence and promotion rules.

<details>
<summary>Original note (H056)</summary>

The v0.1.8 architecture currently recommends discard-all interrupt semantics
for the first sweep implementation. Returning partial sweep results later would
need a polling collector, checkpoint semantics, cancellation rules, and clear
atomicity guarantees. Do not add partial-result behavior casually as a UX patch;
it is a parallel output contract.

Evidence:

- `inst/design/spikes/ledgr_parallelism_spike/architecture_synthesis.md`
- `inst/design/manual/sweep.qmd`

Route: any retained partial result requires a sweep output/identity RFC before
the parallel collector changes.

</details>

<a id="h057"></a>
### 2026-05-13 [cost] Broker and exchange cost templates

Can adapters express real venue fee schedules using the built-in cost
primitives? A concrete schedule should expose missing assignment, tier or
maker/taker semantics.

<details>
<summary>Original note (H057)</summary>

Core ledgr should own stable cost primitives before any broker/exchange-like
templates are considered. Real fee schedules are account-specific,
jurisdiction-specific, and change over time. If templates are added later, they
should likely live in adapter packages or be clearly labelled approximations.

Route: the first real fee schedule is owned by its vendor adapter and opens a
cost/adapter RFC if core primitives prove insufficient.

</details>

<a id="h058"></a>
### 2026-05-25 [execution] Liquidity and capacity are not transaction cost

Execution policy owns clipping and participation decisions. Which liquidity
screens, capacity estimates or turnover diagnostics are useful still depends on
a concrete strategy.

**ML4T follow-up, 2026-12-20.**
Would buy and sell orders share one [participation limit](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/src/ml4t/backtest/execution/fill_executor.py)
per instrument and bar? If available volume cuts the quantity, how should
[quantity-dependent impact and fees](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/tests/test_final_execution_affordability.py)
be recomputed before checking cash? Can the evidence separate a liquidity
constraint from an affordability refusal?

**strand follow-up, 2026-12-22.**
How should a strategy limit positions and orders using
[average daily volume known at the decision](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/PortOpt.R#L875-L935)?
How much can actually fill under an execution interval's
[participation cap](https://github.com/strand-tech/strand/blob/5a3459e47c953d22d63d47ce9e829951f9ca3c96/R/Simulation.R#L802-L825)?
Can a reader separate forecast error, shared volume consumption, price
movement and the effect of a [relaxed constraint](#h042) without exposing
future volume to the strategy?

<details>
<summary>Original note (H058)</summary>

Future liquidity and capacity policy should be named separately from
transaction-cost modeling. Cost models answer "what price and fee did this
proposed fill receive?" Liquidity/capacity policy answers "is this proposed
quantity feasible, should it be clipped, or should it be refused?"

Possible future concepts:

- participation limits;
- ADV/volume filters;
- minimum price and minimum volume constraints;
- turnover and capacity diagnostics;
- liquidity refusal or quantity clipping.

These policies require execution-bar data such as next-bar volume and may
change quantities. They therefore belong in execution/liquidity policy, not in
cost application. Route the first strategy needing those bounds through a
focused execution/liquidity RFC.

</details>

<a id="h059"></a>
### 2026-05-14 [execution] Structured RNG preflight metadata

Preflight exposes ambient symbols and analyzes mutation symbols internally.
Should public or persisted evidence also expose the latter as structured data?

<details>
<summary>Original note (H059)</summary>

LDG-2104 added human-readable strategy preflight notes for RNG state mutation
and ambient RNG use. Future sweep audit/provenance work may want structured
fields such as `ambient_rng_symbols` and `rng_mutation_symbols` instead of
parsing notes or reasons.

Source: LDG-2104 code review.

</details>

<a id="h061"></a>
### 2026-05-25 [strategy] Target construction helper extensions

Selection, equal weights, selective adjustment and sizing reasons exist. Rank
weighting, inverse volatility, normalization and no-trade bands remain separate
helper ideas.

<details>
<summary>Original note (H061)</summary>

The public helper pipeline already includes `signal_return()`,
`select_top_n()`, `weight_equal()`, and `target_rebalance()`. Future work should
extend that pipeline conservatively instead of introducing a separate portfolio
construction engine.

Potential additions:

- rank-weight helpers;
- inverse-volatility weighting;
- explicit normalization helpers;
- rebalance bands or no-trade zones where semantics are target-construction
  rather than execution policy;
- small diagnostics that explain how weights became full target quantities.

Keep this separate from target risk, liquidity/capacity, transaction cost, and
full portfolio optimization. Cut 16 Workstream 23 shipped the context-first
signal and selection entrances, kept-position sizing and strict missing/
partial-selection policy recorded in the
[strategy-helper closeout](ledgr_v0_2_0_2_spec_packet/strategy_authoring_helpers_closeout.md).
The additions above did not all ship. They remain parked here and route through
the [portfolio-construction pipeline row](rfc/README.md#portfolio-construction)
after the public historical surface ships; there is no surviving roadmap row.

</details>

<a id="h062"></a>
### 2026-05-24 [research] Beta as three distinct uses

Beta as a report, a causal feature and a risk constraint require different
alignment and timing rules. Benchmark and factor providers are still reserved.

<details>
<summary>Original note (H062)</summary>

Beta is semantically important and architecturally complex partly because the
"same" beta means three different things at different layers:

```text
1. beta as post-run diagnostic
   Did the strategy just load on the market?
2. beta as strategy feature
   Did this instrument have high/low rolling beta at the decision time?
3. beta as target-risk constraint
   Should the target portfolio be scaled/hedged to a beta exposure?
```

Each use has a different complexity profile and different upstream
dependencies. Diagnostic beta needs benchmark returns only. Feature beta also
needs point-in-time alignment with the strategy's decision time and would
interact with feature fingerprinting (the determinism module extracted in
LDG-2212). Constraint beta needs both of the above plus the v0.1.8.9
target-risk chain.

When beta work eventually opens, keep these three uses as separately scoped
sub-questions rather than collapsing them into one design pass. Each use
unblocks on different upstream work:

```text
diagnostic beta : after benchmark/reference-return substrate
                  (`ledgr_metric_context$benchmark` per the accepted
                  v0.1.8.2 synthesis).
feature beta    : after benchmark substrate plus a point-in-time
                  feature/reference alignment design that defines whether
                  rolling beta at pulse t may use returns ending at t or
                  must use returns strictly before t.
constraint beta : after benchmark substrate, feature-alignment design, and
                  the v0.1.9 target-risk chain.
```

Do not gate diagnostic beta on the risk chain; the dependency is
benchmark-only.

Route: a concrete diagnostic, feature, or constraint use starts from the
benchmark substrate and opens only the RFC for that one use.

</details>

<a id="h063"></a>
### 2026-05-24 [data] External benchmark first, universe-derived later

How should external benchmark returns be aligned before considering a
universe-derived series? The performance comparison project concerns engine
timing.

<details>
<summary>Original note (H063)</summary>

Future benchmark reference-return support should start with explicit external
series (for example SPY total returns, Fama-French market return, or a CRSP
value-weighted market series) rather than benchmarks derived from the ledgr
trading universe.

Universe-derived benchmarks require point-in-time membership semantics,
introduce survivorship-bias risk depending on snapshot construction, and
depend on market-cap or other reference data that ledgr does not own.
External benchmarks are cleaner and let benchmark work proceed without
resolving universe-membership semantics first.

This aligns with the accepted v0.1.8.2 metric-context synthesis, which
reserves `benchmark` as a NULL field with an "aligned return provider"
contract and prohibits ticker-symbol hidden lookup.

A future `ledgr_benchmark_from_universe()` may still be useful but should be
designed after external benchmarks ship and after point-in-time universe
semantics are explicit.

Current route: no packet or RFC-pipeline row owns an aligned external
benchmark provider. The accepted metric-context contract above remains the
design input, and provider work is parked here until a concrete diagnostic or
comparison workflow opens its focused RFC. The pipeline's
[benchmark-methodology row](rfc/README.md#benchmark-methodology) governs public
performance claims, not this provider implementation.

</details>

<a id="h064"></a>
### 2026-06-28 [data] Cross-asset accounting-critical economic events

Equity cash dividends now have an explicit path. Which other events and sources
should each asset family support? New economics require the corresponding
accounting design.

<details>
<summary>Original note (H064)</summary>

Vendor-ingestion work in the separate `ledgr-research` monorepo surfaced a
specific upstream feedback item:

```text
C:\Users\maxth\ledgr-research\docs\governance\ledgr-feedback.md
LFB-001 No dividend cashflow event in ledger accounting
```

Completed deep-research input:
`inst/design/research/Cross-Asset-Accounting-Critical-Events.md`.
Treat it as non-binding RFC source material: it records the prior-art and
cross-asset design-space pass, but any load-bearing claim still needs
primary-source verification when the RFC opens.

The concrete gap is equities: ledgr can execute fills, fees, cash deltas, and
mark-to-market positions, but it has no first-class dividend/distribution event.
That means ledgr must not claim accounting-faithful dividend-inclusive total
return for dividend-paying instruments. Split-adjusted bars are
accounting-like but dividend-incomplete; total-return-adjusted prices are
return-complete but accounting-fictional because fills, fees, and notional
exposure occur on counterfactual prices.

Do not scope this as just `DIVIDEND`. The broader planning object is
cross-asset accounting-critical economic events: non-trade events that change
cash, quantity, cost basis, margin, collateral, instrument identity, or
eligibility.

Examples to audit before the RFC:

- equities / funds: dividends, special dividends, return of capital, capital
  gains distributions, splits, spin-offs, mergers, delistings, withholding tax;
- crypto spot: airdrops, forks, staking rewards, token migrations, burns,
  rebates or fees paid in asset units;
- crypto perps: funding payments, margin, liquidation, collateral-currency
  effects;
- futures: variation margin, expiry, rolls, multipliers, delivery or cash
  settlement;
- options: exercise, assignment, expiry, adjusted deliverables after corporate
  actions;
- FX: rollover / swap interest, multi-currency cash balances and conversion;
- fixed income: coupons, accrued interest, amortization, calls, maturity
  repayment.

Architecture split to preserve:

1. source event records from vendors with PIT/provenance metadata;
2. explicit interpretation policy (raw prices plus economic events versus
   adjusted-price shortcuts);
3. ledger economic events emitted into ledgr's event stream;
4. replay/accounting semantics over cash, positions, cost basis, realized /
   unrealized PnL, and equity;
5. research-claim boundary: until an event family is implemented and tested,
   ledgr reports are price-return or method-validation evidence only for
   strategies where that event matters.

The completed research pass covers QuantConnect LEAN, Zipline /
zipline-reloaded, quantstrat / blotter, Backtrader, vectorbt, PMwR,
Freqtrade, and Norgate. The eventual RFC should re-check the load-bearing
primary sources and compare adjustment policy, dividend/distribution
treatment, corporate actions, instrument identity, multi-currency cash,
margin/funding, expiry/exercise/assignment, and replay semantics.

Routing: v0.2.x corporate-actions / instrument-master plus explicit
accounting-critical event-types RFC. An accepted RFC synthesis should precede
implementation. Likely implementation starts with equities (cash distributions
+ splits) after the interpretation contract is accepted;
crypto/futures/options/FX/fixed-income families follow only after their
accounting assumptions are separately scoped. This entry authorizes nothing.

</details>

<a id="h065"></a>
### 2026-05-24 [adapters] External reference-data adapter provenance pattern

Which acquisition, version and interpretation fields should an external
reference adapter preserve beyond the aligned values?

<details>
<summary>Original note (H065)</summary>

Any future external reference-data adapter (tidyfinance, FRED, central-bank
providers, broker APIs) should record provenance fields beyond the
data-identity hash:

```text
source            = "<provider name>"
function          = "<provider function called>"
provider_version  = packageVersion(...)
download_args     = <serialized args>
retrieved_at      = <ISO8601 UTC>
upstream_domain   = <provider-specific>
upstream_dataset  = <provider-specific>
date_range        = <ISO8601 UTC>
symbols           = <if applicable>
```

These fields let a future audit reproduce or at least verify what was
downloaded when. They should not enter the reference object's identity hash
unless they change the data interpretation; they are reproducibility
metadata, not execution identity.

Adapter shape conventions to preserve when adapter work eventually opens:

- `Suggests:` not `Imports:` for the upstream package;
- `rlang::check_installed(...)` at adapter entry;
- empirical verification of upstream unit/format semantics before the
  adapter ships (see `spikes/ledgr_tidyfinance_unit_probe/`);
- no hidden downloads inside metric, strategy, indicator, or fold-core paths.

Per the accepted v0.1.8.2 metric-context synthesis, external adapters are
deferred until the substrate they produce (`ledgr_metric_context` fields
with aligned-provider contracts) is stable.

Route: the first external provider owns acquisition and interpretation in an
adapter RFC; ledgr records only the stable aligned-provider contract.

</details>

<a id="h066"></a>
### 2026-05-25 [infrastructure] DuckDB-backed feature storage and out-of-core projection

Would an out-of-core feature projection help under measured pressure? The
placement decision precedes a new store. The retired features table stays
retired.

<details>
<summary>Original note (H066)</summary>

The v0.1.8.3 grid-level feature artifacts synthesis intentionally starts with
an R-memory runtime projection because the measured hot path is per-pulse R
object churn, not persistent feature storage. DuckDB is still the natural future
backing for precomputed feature libraries once parameterized indicator grids,
parallel sweep workers, and ML/export workflows need persistence and shared
feature storage.

Future direction:

- `ledgr_precompute_features()` computes feature values through the existing R
  indicator engine (`series_fn()`, TTR adapters, custom indicators) and writes
  concrete feature values to DuckDB-backed feature tables;
- the fold consumes the same projection interface introduced in v0.1.8.3, with
  a DuckDB-backed implementation that loads pulse blocks into memory;
- DBI access happens at block boundaries, not per pulse;
- layer 4 research/export artifacts and out-of-core runtime projection share
  the same DuckDB storage rather than introducing separate schemas;
- parallel workers can read shared DuckDB-backed feature storage instead of
  each materializing the same feature library.

Do not turn this into a DuckDB indicator-computation engine by default. The
authoritative indicator extension surface remains the R `series_fn()` contract
and the planned TTR/custom-indicator path. SQL-native built-in indicators may
be explored later as an opt-in fast path, but only with a separate RFC covering
feature identity, determinism, DuckDB-version sensitivity, mixed R/SQL feature
maps, and parity against the R implementation.

Dependencies before promotion:

- v0.1.8.3 runtime projection interface and R-memory backend have landed;
- v0.1.8.4 active aliases have fixed the alias-map identity and grid-level
  concrete-feature-union contract;
- the post-v0.1.8.3 residual report shows memory scaling, repeated precompute,
  ML/export, or parallel-worker sharing as the next load-bearing bottleneck.

Schema 120 deleted the `features` table and `persist_features`; this entry does
not preserve either surface. Route any new feature store through the
[persisted-data execution-placement RFC](rfc/README.md#persisted-data-execution-placement),
with explicit new schema and identity decisions.

</details>

<a id="h067"></a>
### 2026-05-26 [ui] Shiny research-store exploration UI (opt-in companion package)

Promotion notes and read APIs now exist. Would a read-only research-store UI
justify a companion package, and what decision history is still missing?
Could it expose [collections and comparisons](#h105) while keeping writes
in explicit R workflows?

Could a researcher open a portable copy, switch runs, zoom a chart and
follow one decision back to its evidence through public R readers alone?
What can be reused between selections, and how much unrelated data would a
click load on a large store? Preserve the verified, read-only boundary
without running stored code. Share the interpretation and disclosures of
[Quarto reports](#h137) while keeping Shiny optional.

<details>
<summary>Original note (H067)</summary>

ledgr's store is a DuckDB file containing snapshots, sweeps, runs, promotion
context, and metrics. A read-only Shiny UI over that store is the obvious
shape for visual exploration when the API surface alone is not enough.

Likely shape:

- A companion package such as `ledgr.ui` rather than a core dependency. Shiny
  pulls in a meaningful dep tree that core should not require for headless
  research, scripted execution, or auditr probes.
- Local-first: `ledgr_ui()` reads a project's `artifacts/ledgr_store.duckdb`
  with no hosted server, no auth surface, no tracking infrastructure.
- Read-only: the UI never writes to the store. Concurrency and locking stay
  the responsibility of the writing scripts.
- Pure inspection scope. No strategy authoring, no run launch, no promotion
  decision recording from the UI in the first pass; those remain script-driven
  and audit-traceable.

Plausible first-version views:

- project view: list snapshots, sweep results, promoted runs;
- snapshot inspector: bars summary, instruments, time range, hash, sealed_at;
- sweep results browser: candidate ranking by metric, sort/filter;
- candidate detail: feature params, strategy params, alias map, metrics;
- run inspector: equity curve, fills table, events stream, warnings,
  telemetry;
- run comparison: side-by-side equity, key metrics, ranking deltas;
- promotion timeline with decision notes (depends on the future promotion
  notes API);
- cross-snapshot view of the same strategy or feature map across data
  windows.

This is correctly deferred. Reasons not to start now:

- v0.1.x speed and workflow work has higher leverage per engineering hour;
- the API surface is still moving (active aliases, alias-map storage, future
  promotion notes, future walk-forward); a UI built against a moving target
  requires constant rework;
- the most valuable screen (promotion decision timeline with rationale)
  cannot exist before the promotion notes API does;
- the gap versus MLflow's web UI is not a real disadvantage for ledgr's
  current target user, who is comfortable with R REPL inspection.

Realistic timing: not before v0.2.x. A short personal-tool prototype during
v0.1.x is fine and may be useful for the author; a release-quality companion
package belongs after the workflow has stabilized and after promotion notes
have an API home.

</details>

<a id="h068"></a>
### 2026-05-26 [ui] Shiny operations dashboard for production deployments

Reopening and labeling research runs provide no broker operations surface.
Revisit an operations dashboard with actual paper or live telemetry.

<details>
<summary>Original note (H068)</summary>

Much further out than the research-store UI. Once ledgr has live trading or
paper trading via OMS adapters, a separate Shiny operations dashboard becomes
useful for monitoring deployed strategies:

- promotion record browser linking each deployed algorithm to its training and
  validation snapshots, strategy hash, alias map, and approval record;
- live position and equity monitoring against the broker or paper account;
- drift indicators comparing live execution to the promoted backtest;
- alert surface for cost, slippage, or risk breaches;
- retraining trigger view linking each new promotion record to the prior one.

This is a v0.2.x or later product. It depends on:

- production promotion record schema landing in its own RFC;
- OMS/paper-trading adapters existing as a public API;
- a live execution layer with deterministic linkage back to the backtest
  identity surfaces;
- a stable view of what "deployed" and "approved" mean in ledgr terms.

Until those pieces exist, the operations dashboard is a sketch, not a design.
Record it here so the eventual UI work has a target shape rather than being
invented under deployment pressure.

</details>

<a id="h069"></a>
### 2026-05-27 [evaluation] Baseline strategies and opinionated comparison

A demonstration strategy, baseline grid rows and run comparison exist. Which
reference strategies and opinionated comparisons should be maintained?

<details>
<summary>Original note (H069)</summary>

The current roadmap retains reference strategies only as a later direction.
This horizon entry is the non-binding detailed owner so an eventual RFC author
starts from a known shape.

Two things already exist in v0.1.8.4: `ledgr_demo_sma_crossover_strategy()` as
a single teaching fixture, and `ledgr_compare_runs(snapshot, run_ids = ...)`
as a multi-run comparison surface that returns side-by-side metrics. What is
missing is the opinionated layer that connects them: a small library of
baseline strategies the user can run against the same sealed snapshot, plus a
comparison wrapper that produces a structured "does this beat the baseline"
report instead of two unannotated equity curves.

Three categories that must stay distinct in the design

The v0.2.x RFC must keep these three surfaces separately named. Conflating
them is the most likely failure mode:

- **Baseline strategy.** Runs *inside the engine on the same snapshot* as the
  user's strategy. Same data path, same fill semantics, same accounting.
  Produces an in-sample comparison. This horizon entry is about this
  category.
- **Benchmark return series.** An *external* time series (e.g., SPY total
  return, 60/40 model portfolio NAV) compared post-hoc to the strategy's
  equity curve. Different data path. This is what `PerformanceAnalytics`
  users expect and is a separate future RFC.
- **Reference / teaching strategy.** Same mechanical shape as a baseline,
  but the intent is education, not measurement.
  `ledgr_demo_sma_crossover_strategy()` is one of these. Useful for
  vignettes; not a measurement surface.

Sketch of the v2.x API (not bound)

```r
# Baseline constructors -- same engine, same snapshot, in-sample
ledgr_baseline_flat()                          # always flat (zero positions)
ledgr_baseline_buy_and_hold()                  # equal-weight long at t=0, hold
ledgr_baseline_equal_weight_monthly()          # rebalance to equal weights monthly
ledgr_baseline_random_walk(seed)               # random target per pulse -- sanity check

# Comparison wrapper -- opinionated about which stats matter
ledgr_compare_against_baseline(
  bt,                                          # your committed run
  baseline = ledgr_baseline_buy_and_hold()     # the baseline strategy to run
)
```

The wrapper runs the baseline on the same snapshot with the same opening
state and reports a fixed structured comparison.

The opinionated metric set

The wrapper reports a small fixed set of statistics, chosen because they
answer "does this add value over the baseline" rather than "what are this
strategy's performance attributes":

- difference in total return;
- Sharpe difference;
- max drawdown difference;
- tracking error (stdev of return difference);
- information ratio (return difference / tracking error);
- percent of pulses where the strategy outperformed.

The bounded metric set is itself a design decision. ledgr should refuse to be
a generic stats library here; the comparison surface should teach the
specific question "does my strategy add value relative to a known baseline,"
not enumerate every possible benchmark-adjusted metric.

Scope risks

- **Template library creep.** Ship "buy and hold," users will ask for
  "rebalanced 60/40," "equal-weight momentum," "minimum-variance," etc. Cap
  the core library at ~4-6 templates that genuinely teach the comparison
  discipline. Anything fancier belongs in a companion package or user code.
- **Baseline vs benchmark conflation.** Users will read "baseline" as
  "benchmark" and expect SPY-relative attribution. The API name and the
  documentation must make the distinction obvious — `ledgr_baseline_*`
  constructors run a real strategy inside the engine; a future
  `ledgr_benchmark_*` family (if added) would consume external return
  series.
- **Opinionated metrics still bind a research-method choice.** Picking five
  comparison stats teaches the user to optimize against those five stats.
  The metric selection should be informed by the same Bailey / Lopez de
  Prado / Harvey-Liu-Zhu literature that informed the walk-forward and
  selection-integrity work.
- **In-sample comparison is still in-sample.** If the user's strategy was
  selected from a sweep on the same snapshot the baseline runs against,
  "beats baseline by 3 bps" is in-sample evidence. The walk-forward
  synthesis already warns that single-snapshot evidence is exploratory; the
  baseline comparison surface inherits that caveat and must say so in
  user-facing docs.

Dependencies on prior cycles

This RFC lands well after the prerequisite work:

- walk-forward (v0.1.9.x) so comparisons can be made over OOS fold windows,
  not just full snapshots;
- target risk (v0.1.9) so baselines can be risk-adjusted comparable to
  risk-aware strategies;
- public cost API (v0.1.9.x/v0.2.0) so cost-aware comparisons are honest
  (baselines have different turnover; comparing without cost can mislead);
- selection-integrity diagnostics (v0.1.9.x) so the comparison can be paired
  with multiplicity-aware significance reporting if the user wants it.

The v0.2.x slot is the right window — after the prerequisites stabilize and
before paper/live shifts the question from "does this beat the baseline" to
"is this still working in production."

Current parked routes

- baseline strategy library RFC, parked here until a concrete comparison
  workflow needs it after walk-forward and the cost API
  stabilize);
- baseline-comparison API RFC, coordinated with the baseline library;
- benchmark-return-series adapter RFC (later, if external-time-series
  comparison surfaces user demand — distinct from baseline strategies);
- companion-package reference strategy library (out of core, when the
  in-core library hits maintenance-burden limit);
- statistical-significance layer for baseline comparisons (coordinated with
  selection-integrity diagnostics RFC).

Cross-cycle note

The v0.1.8.5 canonical workflow article (Batch 1, just shipped) intentionally
does not teach baseline comparison. A reader of that article is likely to
ask "but how do I know if my strategy is any good?" — and the honest answer
today is "you run a baseline yourself and compare manually." The v0.2.x
baseline-comparison API is what that answer should point to once it lands.

Until then, the strategy-development vignette's existing note that the demo
SMA crossover and the `single_instrument_strategy()` helper can be used as
ad-hoc comparison baselines is the user-facing guidance.

This horizon entry does not authorize any of the above. It records the
direction so that when each follow-up cycle opens, the seed author starts
from a known shape rather than re-deriving the boundary.

</details>

<a id="h070"></a>
### 2026-05-27 [infrastructure] Snapshot administration surface and ETL provenance metadata

Snapshot inspection exists. Which ETL provenance, mutable labels and lifecycle
operations belong on snapshots while leaving sealed identity intact?

<details>
<summary>Original note (H070)</summary>

ledgr today stores a small set of snapshot fields plus a free-form
`meta_json` envelope on the `snapshots` DuckDB table
(`R/db-schema-create.R:233-242`). The engine writes `n_bars`,
`n_instruments`, `start_date`, and `end_date` into `meta_json` at seal time
(`R/snapshots-seal.R:199-253`), but the user-facing constructor
`ledgr_snapshot_from_df()` does not even expose the `meta = list(...)`
argument that `ledgr_snapshot_create()` accepts. There is no documented
place for ETL provenance, no notes field, no labels or tags, and no
listing or filtering surface beyond `ledgr_snapshot_info()` on a known ID.

This gap surfaced in v0.1.8.5: the canonical research-workflow article
teaches users to seal data into a project store but cannot teach the
companion discipline of recording *how* the data was prepared. A user can
reopen the exact sealed bytes, but cannot reopen the human reasoning that
produced them.

Three categories that must stay distinct in the design

The eventual RFC must keep these three surfaces separately named so the
schema and API do not collapse into a single freeform blob:

- **Engine-computed metadata.** Derived deterministically at seal time
  from the sealed contents: `n_bars`, `n_instruments`, `start_date`,
  `end_date`, `snapshot_hash`, instrument list, calendar. Reproducible
  from the snapshot and not user-editable.
- **User-supplied descriptive metadata.** Free-text notes, ETL provenance
  (source URL or vendor, retrieval timestamp, ETL script path and
  version, transformations applied), tags or labels, author. Human-
  authored documentation that ledgr stores faithfully but does not
  interpret.
- **Lifecycle and administrative state.** Existing `status`
  (`CREATED`/`SEALED`/`FAILED`) plus potential additions like
  `deprecated_at`, `superseded_by`, `archived_at`. State transitions
  managed through dedicated API rather than freeform edits.

Conflating any two is the most likely failure mode. ETL provenance is
not lifecycle state; engine-computed fields are not user metadata.

Sketch of the API (not bound)

```r
# Constructor surface -- both expose the same metadata fields
ledgr_snapshot_from_df(
  bars,
  db_path     = ...,
  snapshot_id = ...,
  notes       = NULL,    # free-text human notes
  source      = NULL,    # list: vendor, url, retrieved_at, etl_script, etl_version
  tags        = NULL,    # character vector of labels
  author      = NULL     # character scalar
)

ledgr_snapshot_create(con, snapshot_id, notes = NULL, source = NULL, ...)

# Inspection and listing
ledgr_snapshot_info(con, snapshot_id)          # returns all three categories
ledgr_snapshot_list(                           # navigates the store
  con,
  tags          = NULL,                        # filter by label
  author        = NULL,                        # filter by author
  status        = NULL,                        # filter by lifecycle state
  created_after = NULL
)

# Lifecycle administration
ledgr_snapshot_deprecate(con, snapshot_id, reason)
ledgr_snapshot_supersede(con, snapshot_id, by = new_snapshot_id, reason)

# Note administration (audit-logged, not silent overwrite)
ledgr_snapshot_note(con, snapshot_id, append = "...")
```

Schema direction

The cleanest shape is a dedicated set of `snapshot_meta` columns on the
`snapshots` table (or a sibling `snapshot_provenance` table for the
structured ETL fields), with engine-computed values remaining in
`meta_json` until the spike confirms which fields are stable enough to
promote to typed columns. A `snapshot_audit` append-only table can record
administrative edits to notes, tags, or lifecycle state.

Scope risks

- **Metadata creep.** Once the API exposes notes, users will ask for
  arbitrary key/value extension. Cap structured fields at a small
  defensible set and route everything else into one explicit
  `extra = list(...)` slot stored as JSON, not into ad-hoc top-level
  columns.
- **Lifecycle confusion.** "Deprecated" and "superseded" sound similar
  but mean different things; the RFC must define semantics precisely
  before exposing them. Avoid soft-delete unless audit and recovery
  semantics are clear.
- **Mutable metadata vs immutable provenance.** Notes are mutable by
  design (users learn things later). The `snapshot_hash` must not depend
  on mutable metadata, or the audit trail breaks. ETL provenance
  recorded at create-time should be append-only after seal, with later
  edits routed through a dedicated audit-logged path.
- **Listing API as a sweep substitute.** `ledgr_snapshot_list()` is a
  research-management tool, not a query engine. Resist filters that pull
  bar data ("snapshots containing instrument X") into the list surface;
  those belong in `ledgr_snapshot_info()` or a separate query API.
- **Migration burden.** A schema change to the `snapshots` table is a
  breaking change to existing project stores. The pre-CRAN window
  authorizes it, but the cycle must ship a migration script or an
  explicit "rerun your experiments" gate.
- **Intraday-readiness regression.** Schema additions must stay
  cadence-neutral. The snapshots table is timestamp-resolution-agnostic
  today: a user can seal 1-minute or 1-hour bars. Do not introduce
  columns, types, or `meta_json` conventions that imply one row per
  instrument per day, one snapshot per market session, or EOD-only
  frequency. The intraday support arc (2026-05-27 horizon entry) names
  this as a pre-v0.2.x footgun; the RFC author should confirm the
  proposed schema preserves the existing cadence-neutral posture.

Dependencies on prior cycles

- v0.1.8.5 canonical workflow article (Batch 3 / LDG-2437) surfaced the
  user-facing need and started teaching the convention on the existing
  `meta` argument as a documentation-only patch — shipped;
- pre-CRAN compatibility policy (2026-05-25 horizon) authorizes the
  breaking schema change without a deprecation cycle;
- the v0.1.8.6 DuckDB feature-storage spike shipped independently; its
  outcome does not gate the snapshot administration schema.

Status: the v0.1.8.6 cycle deferred the snapshot administration planning
(LDG-2451) per the 2026-05-29 "Snapshot administration and research-loop
helpers deferred" entry. The work is now a v0.2.0-class RFC/spec cycle
candidate, not a near-term v0.1.x slot. This entry stays the binding
seed-shape input for whenever that cycle opens.

Current route and parked follow-ups

- snapshot administration and ETL provenance metadata RFC: the current
  [instrument-master-data pipeline row](rfc/README.md#instrument-master-data)
  owns the accepted provider and PIT boundaries when its trigger fires; this
  entry is its seed-shape input.
- `ledgr_snapshot_list()` filtering and listing API (coordinated with
  the metadata schema RFC).
- `ledgr_snapshot_deprecate()` and `ledgr_snapshot_supersede()`
  lifecycle API (coordinated with the metadata schema RFC; final scope
  decided in RFC synthesis).
- audit-log table for administrative edits (coordinated with the
  metadata schema RFC; final scope decided in RFC synthesis).

Cross-cycle note

Until the RFC lands and ships, the v0.1.8.5 workflow article's teaching
path remains "your store path is explicit, but the discipline of
recording ETL provenance belongs in your project README or
workflow_review.md report next to the store." That documentation-only
guidance was landed inside the v0.1.8.5 Batch 3 (LDG-2437) scope.

This horizon entry is the seed-shape input for the snapshot
administration RFC. It does not replace the RFC cycle, and the RFC
synthesis (not this entry) is what authorizes any future spec scope.

This horizon entry does not authorize any of the above. It records the
direction so that when the snapshot administration RFC cycle opens, the
seed author starts from a known shape rather than re-deriving the
boundary.

</details>

<a id="h071"></a>
### 2026-05-27 [execution] Intraday support arc and pre-v0.2.x architectural footguns

Sessions and schedules exist. Intraday execution claims still need evidence for
timing, gaps, liquidity and scale. Separate order-lifecycle design from the
performance question in H096.

**ML4T follow-up, 2026-12-20.**
Across venues with different hours, when can a pre-open or closing
decision use a complete cross-section? How would a caller distinguish
one venue’s close from [the last close of the group](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/data-feed.md)
without interpreting a missing instrument as an instruction to sell?

<details>
<summary>Original note (H071)</summary>

ledgr's roadmap permanently excludes high-frequency, sub-millisecond, and
tick-by-tick execution. It does not exclude minute-to-hour bar resolution.
User feedback during the v0.1.8.5 cycle indicates intraday is real future
demand: many users who would use ledgr for EOD research also want to use it
for intraday research, and "the same backtester for both" is a defensible
USP. This entry captures the multi-cycle arc to support intraday as a
first-class workflow, plus the architectural footguns the in-progress
v0.1.x cycles must avoid so the eventual flip is not a rewrite.

This entry supersedes the earlier 2026-05-13 "Intraday architecture
feasibility" stub. The parallelism-spike evidence it cited remains at
`inst/design/spikes/ledgr_parallelism_spike/summary_report.md` and
`.../architecture_synthesis.md`; that spike used intraday-like payloads only to
stress data movement and did not test intraday snapshot schema, pulse
calendars, sub-day fill timing, or metrics at intraday scale.

The user will initiate a design audit before committing to the intraday
arc. This entry is the audit's input shape.

#### Today's posture: EOD-first, intraday-tolerant

The snapshot schema is timestamp-resolution-agnostic. A user can seal
1-minute or 1-hour bars today, declare a feature map, and run a strategy
against them. The fold core, pulse model, ledger events, and accounting
mechanics are calendar-agnostic at the storage layer.

Every layer above storage assumes EOD shape, however:

- **Session calendars do not exist.** Warmup, annualization, and metric
  context all assume one bar equals one day. A 50-period SMA on 1-minute
  bars is 50 minutes, but annualization treats it as 50 days.
- **Fill timing is EOD-shaped.** The v0.1.8 internal cost boundary
  (`validated_targets -> next_open_timing -> fill_proposal -> cost ->
  fill_intent`) is swappable by design but ships with only `next_open`
  semantics. Intraday wants next-pulse-touch, mid-point, VWAP, or
  session-close policies that do not exist.
- **No OMS.** Strategies return target vectors. Intraday usually wants
  order lifecycle (place / modify / cancel, partial fills). That work is
  v0.2.x with an accepted synthesis at
  `inst/design/rfc/rfc_ledgr_oms_seed_synthesis.md`.
- **Cost / liquidity policy is not intraday-aware.** The v0.1.9.x/v0.2.0
  cost API works for intraday in principle, but participation, capacity,
  and minimum-ADV policy (also v0.2.x) is what intraday actually needs.
- **Storage scale changes.** The v0.1.8.6 feature-storage spike measures
  EOD workloads. Intraday changes the answer.

Users who run intraday today get coherent reproducibility on the data and
strategy axes and broken semantics on the metric and fill-timing axes. The
honest framing for v0.1.8.5 docs is "intraday bars seal fine but metric
annualization assumes EOD; treat results as exploratory until v0.2.x."

#### The required arc

First-class intraday is a multi-cycle endeavor:

1. **OMS semantics** (v0.2.x, accepted synthesis) — load-bearing for
   order lifecycle, partial fills, and the two-stream `order_events` /
   `ledger_events` separation.
2. **Session calendar infrastructure** (new RFC, post-OMS) — exchange
   sessions, holidays, half-days, lunch breaks, pre/post-market handling.
3. **Intraday fill-timing policy** (extends v0.1.9.x cost API arc) —
   next-pulse-touch, mid-point, VWAP, session-open / session-close, with
   the same swappable boundary the EOD `next_open_timing` already uses.
4. **Intraday-aware metric context** (extends v0.1.8.2 metric context
   work) — annualization factor parameterized by cadence and sessions,
   not hardcoded.
5. **Liquidity / capacity policy** (current
   [execution-policy route](rfc/README.md#execution-policy)) — execution
   feasibility separate from cost, with participation limits that mean
   something different intraday vs EOD.
6. **Storage scale evidence** (extends v0.1.8.6 spike) — the spike's
   exit-decision changes once intraday workloads enter the comparison.

The arc is parked across the RFC pipeline's
[OMS lifecycle](rfc/README.md#oms-order-lifecycle),
[execution-policy](rfc/README.md#execution-policy), and
[instrument-specific session-axis](rfc/README.md#instrument-specific-session-axis)
routes. The accepted OMS synthesis is the entry point; calendar infrastructure
still needs its focused RFC.

#### Architectural footguns the v0.1.x cycles must avoid

This is the operative section. The completed v0.1.8.10 cycle, the active
v0.1.8.11 documentation/cleanup cycle, and the planned v0.1.9/v0.1.9.x cycles
must not paint the framework into corners that the intraday flip will have to
rip out. The list below is the audit checklist.

- **Pulse cadence is a snapshot-derived property, not a global constant.**
  Any code path that hardcodes "trading day" semantics in the fold core,
  metric annualization, or warmup teaching is a footgun. Cadence must be
  read from the snapshot.
- **Warmup is bar-count, never time-implied.** `passed_warmup()` and the
  active-alias warmup pipeline are bar-count today. Correct for both EOD
  and intraday. Preserve. The trap lives in metrics, not warmup itself.
- **Metric context must expose a cadence/annualization slot.** The v0.1.8.2
  metric-context templates (US equity, crypto) reserved this surface.
  Audit them to confirm `annualization_factor` is a parameter, not a
  constant. Intraday metric context shares the calendar; the cadence
  changes.
- **Fill timing stays a swappable internal boundary.** The v0.1.8 cost
  boundary already reserved this. Preserve. No v0.1.x ergonomics work
  should bake `next_open` into a code path that should be policy-pluggable.
- **Strategy contract preserves intraday signatures.** Strategies return
  full named numeric target vectors. That signature works for both EOD
  and intraday. Do not add EOD-flavored methods to the canonical strategy
  context (`ctx$today()`, `ctx$is_market_open()`) in v0.1.x — those
  belong on a future intraday-aware context, not on the existing one.
- **Risk-layer affordability check must be net across one pulse's
  proposed fills, not per-instrument sequential.** The fold core's fill
  loop iterates per instrument and updates cash sequentially
  (`R/fold-core.R:233-287`). When the v0.1.9 target-risk layer adds
  affordability adapters, they must check feasibility against the net
  cash delta from all proposed fills at one pulse, not per-instrument:
  a per-instrument check would reject rebalancing strategies depending
  on instrument iteration order (BUYs checking cash before paired SELLs
  free it up), even though both fill at the same `t+1` open in reality.
  Intraday rebalancing makes this acute because rebalances fire more
  often; an equity-EOD test won't surface it. This also threads into
  the v0.2.x OMS two-stream design — `order_events` recorded as a
  batch atomic at the fill bar makes "shared cash pool at one fill
  timestamp" structural rather than implicit.
- **Storage schema stays timestamp-resolution-agnostic.** Today it is.
  The snapshot-administration RFC (v0.1.8.6) must explicitly preserve
  this and must not introduce fields that imply one row per instrument
  per day.
- **Sweep result and run identity stay frequency-agnostic.** `run_id`,
  `snapshot_hash`, `config_hash`, and sweep candidate identity must not
  encode "EOD" anywhere. They do not today — preserve.
- **OMS-shaped target-decision storage from the start.** The accepted
  OMS synthesis explicitly warns that intraday-compatible target storage
  needs retention-dependent, batchable, potentially sparse / columnar /
  payload-reference shapes. v0.1.x EOD work can implement the simple
  per-decision shape but must not commit to a schema the OMS work will
  have to rip out destructively.
- **Cost API spread / participation assumptions stay EOD-neutral.** The
  accepted v0.1.9.x cost API synthesis keeps `cost_spread_bps()` as a
  quoted-spread function over a fill context. Intraday extends the
  context, not the cost API. Preserve that boundary.
- **Demo data and demo strategies stay EOD-shaped.** That is fine. The
  footgun is letting demo-data assumptions leak into runtime invariants.
  Already correct today — preserve.
- **Walk-forward window semantics generalize from EOD-day folds to
  intraday-session folds.** The accepted walk-forward synthesis represents
  scoring windows explicitly. Audit to confirm the window model does not
  hardcode day semantics.
- **Dense-panel fail-fast is a backtest seal-time gate, not a universal
  invariant.** `ledgr_missing_bars` aborts the run if any instrument lacks a
  bar at any pulse (verified: cross-join completeness check
  `backtest-runner.R:1541-1564`; per-instrument alignment
  `backtest-runner.R:1154-1159`). That is correct for sealed backtest data and
  wrong for live streaming, where missing/garbled ticks are routine. The
  v0.2.x data-model and live-data work must not treat the dense panel as
  permanent — see the 2026-05-28 live bad-data resilience entry.

#### Migration efficiency requirements

A clean migration to first-class intraday means:

- existing EOD users' runs remain reopenable after the intraday flip
  lands;
- the public strategy contract `function(ctx, params) -> target vector`
  survives intact; the context object gains intraday-aware methods but
  loses none;
- cost API stays additive — new timing/cost policies are opt-in
  constructors, not breaking changes;
- run identity hashes stay stable for unchanged EOD inputs after the
  intraday code lands;
- the snapshot administration schema accommodates intraday bars without
  schema migration on EOD stores.

The pre-CRAN compatibility policy authorizes breaking changes within
v0.1.x to clean up footguns before they become permanent. Use that
window deliberately. After CRAN, the migration becomes much more
expensive.

#### Design audit scope

The user will initiate a design audit. The audit's input is this entry
plus the affected code paths. Suggested audit scope:

- every code path that assumes "day" semantics: metric annualization,
  calendar inference, warmup teaching prose, demo data shape;
- every API boundary that could plausibly be cadence-aware but isn't:
  `metric_context`, fill timing, `ledgr_run_info()` cadence reporting,
  sweep candidate metadata;
- every place where session boundaries (open/close, lunch breaks,
  holidays, half-days) would matter once intraday lands: pulse calendar
  construction, opening/closing fill behavior, warmup hydration across
  sessions;
- the OMS synthesis target-decision-storage section, to confirm v0.1.x
  EOD storage decisions do not preclude the intraday-compatible shape;
- the cost API synthesis fill-context section, to confirm the context
  shape supports intraday extensions without API rewrite;
- the walk-forward synthesis window model, to confirm window semantics
  generalize from EOD folds to intraday session folds;
- the snapshot-administration RFC seed-shape (this horizon), to confirm
  the metadata model is cadence-neutral;
- demo data, vignette code, and contract tests for any place that
  conflates "one bar = one day" with "one pulse = one decision".

Audit output: a list of footguns that exist today, a list of footguns
the in-progress cycles must not introduce, and a list of decisions that
are already correct and worth pinning with contract tests so they do
not regress.

#### RFCs to revisit after the audit

The audit will read existing synthesis documents to check whether their
accepted designs survive an intraday flip. The list below is grouped by
how directly each RFC touches cadence, fill timing, target lifecycle,
or storage shape. A "revisit" outcome can be one of three: confirm the
design is already cadence-neutral and pin it; identify a specific clause
that needs to be amended before the corresponding implementation cycle
opens; or open a follow-up RFC to extend the existing synthesis.

**Tier A — load-bearing for intraday, must revisit:**

- `rfc/rfc_ledgr_oms_seed_synthesis.md` — the target-decision-storage
  section already mentions intraday-compatible storage shape (retention-
  dependent, batchable, potentially sparse/columnar/payload-reference).
  Confirm that any v0.1.x EOD per-decision storage work does not preclude
  the future shape destructively.
- `rfc/rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md` —
  confirm the `fill_context` shape supports intraday extension (next-
  pulse-touch, mid-point, VWAP, session-close timing) without breaking
  the public cost-model factory API.
- `rfc/rfc_risk_free_rate_metric_context_v0_1_8_1_synthesis.md` —
  confirm `metric_context` exposes `annualization_factor` (or
  equivalent) as a parameter, not a hardcoded 252 anywhere downstream.
  Audit the US-equity and crypto templates for hidden EOD constants.
- `rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md` — confirm the
  training/test-window model represents windows in calendar terms that
  generalize to intraday session folds, not just EOD-day folds. The
  synthesis says windows are explicit; verify "explicit" includes the
  cadence axis.
- `rfc/rfc_chainable_risk_oms_policy_boundary_synthesis.md` — confirm
  the risk-step interface is cadence-neutral. Risk decisions intraday
  fire much more often; the boundary must not embed EOD-pulse-rate
  assumptions in the step semantics.

**Tier B — architectural foundations intraday inherits, recommend revisit:**

- `rfc/rfc_research_workflow_artifact_topology_v0_1_8_x_synthesis.md` —
  confirm sealed-snapshot lineage and one-store topology decisions stay
  cadence-neutral. Intraday lineage (e.g., yesterday's session bars
  rolled forward into today's snapshot) is a v0.2.x roll-forward concern;
  the v0.1.8.5 topology should not preclude it.
- `rfc/rfc_sweep_single_core_optimization_routes_v0_1_8_synthesis.md` —
  confirm the runtime projection interface and R-memory backend make no
  "one row per instrument per day" assumption. Intraday volume changes
  the memory profile; the projection contract should already handle this
  but worth pinning.
- `rfc/rfc_pulse_context_data_model_consolidation_v0_1_8_3_synthesis.md` —
  confirm the consolidated pulse-context model does not embed EOD-flavored
  methods or shape assumptions. The strategy contract is the long-term
  intraday boundary.
- `rfc/rfc_sweep_candidate_promotion_contract_v0_1_8_synthesis.md` and
  `rfc/rfc_sweep_promotion_context_v0_1_8_synthesis.md` — confirm
  candidate and promotion-context identity (seeds, hashes, params) is
  frequency-agnostic. Already believed to be true; pin with contract
  tests if so.

**Tier C — feature and storage shape, scan for footguns:**

- `rfc/rfc_active_parameterized_feature_aliases_v0_1_8_x_synthesis.md` —
  confirm feature-parameter semantics do not imply EOD frequency.
  `ledgr_param("fast_n")` is a count, not a calendar duration; preserve.
- `rfc/rfc_grid_level_feature_artifacts_wide_runtime_views_v0_1_8_x_synthesis.md` —
  scan for memory and volume assumptions tied to EOD bar counts. Wide
  runtime views at intraday scale are a v0.1.8.6 spike concern.
- `rfc/rfc_multi_output_indicator_ux_synthesis.md` — confirm bundle
  output shape is frequency-neutral.
- `rfc/rfc_indicator_codebase_simplification_v0_1_8_x_synthesis.md` —
  confirm indicator surface (series_fn contract, adapters) treats bar
  cadence as snapshot-derived, not global.

**Tier D — performance and measurement:**

- `inst/design/spikes/ledgr_parallelism_spike/architecture_synthesis.md` —
  worker assumptions and serialization costs change at intraday volume;
  re-evaluate if intraday lands.
- `rfc/rfc_collapse_primitive_internals_v0_1_9_synthesis.md` — the
  primitive-internals decisions assume EOD-scale workloads. Intraday
  changes the cost/benefit math; the synthesis already conditions
  implementation on measurement, so this is mostly "rerun the
  measurement at intraday scale before promoting Phase B/C.1."

**Horizon entries (seed-shape inputs) that should also be re-read:**

- the snapshot administration entry (2026-05-27, this file) — already
  amended with an intraday-readiness scope risk;
- the research-loop ergonomics helpers entry (2026-05-27, this file) —
  helper output shape must be cadence-neutral;
- the walk-forward post-v0.1.9.x direction entry (2026-05-27, this file)
  — confirm follow-up directions extend cleanly to intraday folds;
- the cost-model post-v0.1.9.x direction entry (2026-05-27, this file)
  — confirm timing/cost extensions accommodate intraday fill policies.

The audit should record, for each RFC above, whether it is **pinned**
(design is cadence-neutral, add contract tests), **amend** (one or more
specific clauses need updating in the existing synthesis), or **extend**
(open a new RFC that extends the existing synthesis for intraday). The
audit output is itself an input for the v0.2.x intraday-arc cycle
planning.

#### Current routes and parked follow-ups

- intraday support arc (multi-cycle, not committed) — depends
  on OMS, session calendars, intraday fill timing, liquidity/capacity,
  intraday-aware metric context, and intraday storage scale evidence;
- session calendar infrastructure RFC — parked new work routed through the
  instrument-specific session-axis row after OMS lands;
- intraday metric context extension — extends v0.1.8.2 metric context
  work; same calendar surface, parameterized cadence;
- intraday fill timing policy — extends v0.1.9.x/v0.2.0 cost API arc;
- intraday storage scale evidence — extends v0.1.8.6 feature-storage
  spike with intraday workload comparisons if the spike is rerun;
- design audit for intraday-readiness footguns — user-initiated, no
  committed cycle, but this entry provides the input shape.

#### Cross-cycle note

This entry does not authorize new cycles. Its operative effect is on the
completed v0.1.8.10 cycle, the active v0.1.8.11 documentation/cleanup cycle,
and the planned v0.1.9 and v0.1.9.x cycles: each must avoid the footguns named
above.
The user-initiated design audit will produce a sharper list of "preserve
this" and "fix this before it becomes permanent" findings. Until the
audit lands, treat this entry as a soft constraint on architectural
decisions in cycles that touch metric context, fill timing, target
storage, pulse cadence, or sweep candidate identity.

The "EOD-first, intraday-tolerant" posture remains the right user-facing
framing for v0.1.8.5 documentation. Do not pre-document intraday
support; do not pre-commit to it in user-facing prose; do not let
intraday assumptions sneak into v0.1.x code that should be cadence-
neutral.

This horizon entry does not authorize the intraday arc itself. It
records direction so that when the arc opens, the seed authors start
from a known shape rather than re-deriving the boundary, and it
constrains the in-progress v0.1.x cycles to avoid footguns that would
make the eventual flip a rewrite.

</details>

<a id="h072"></a>
### 2026-05-28 [data] Live bad-data resilience and sim-to-real backtest fidelity

Quarantine and missing-session policies cover historical inputs. Which live
gaps, duplicates, delays and revisions should be represented and replayed?

<details>
<summary>Original note (H072)</summary>

The overall arc is backtest -> paper -> live. Live data is structurally
different from backtest data, and the difference is a fault line the
backtest-first design has not had to confront. Surfaced while reviewing the
fold core; the maintainer has flagged it as RFC-worthy.

The fault line

ledgr's backtest correctness rests on a **sealed dense panel**, enforced
fail-fast: every instrument must have a bar at every pulse or the run aborts
with `ledgr_missing_bars` (verified: cross-join completeness check
`backtest-runner.R:1541-1564`; per-instrument alignment
`backtest-runner.R:1154-1159`). Live data is the opposite posture — a
streaming partial feed where missing, garbled, late, duplicated, or revised
ticks are routine. You cannot abort a live session because one symbol's tick
did not arrive. "Validate everything upfront, fail fast" and "tolerate and
degrade per-tick" are structurally opposed.

Second fault line — offline ragged universes (not just live)

The dense-panel gate also blocks a purely *offline* case: a realistic surviving
universe is inherently ragged. IPOs / late listings, delistings, halts, and
exchange holidays mean a security legitimately has no bar at some pulses — yet
the coverage check (`backtest-runner.R:815-822`, `LEDGR_SNAPSHOT_COVERAGE_ERROR`,
plus the `ledgr_missing_bars` cross-join check) requires every instrument to
have a bar at every pulse, so survivorship-realistic research is impossible
without external pre-cleaning. This is independent of the live/streaming arc.

Peer evidence (2026-05-29 research): among multi-asset / panel backtesters,
hard-failing on any per-instrument gap is an **outlier**. The mainstream
tolerates ragged panels — Zipline and LEAN forward-fill and model **asset
lifetimes** (start/end/delist, masking outside the active window with NaN/zero;
`zipline data_portal.py:1018-1030`, LEAN fill-forward-until-delisted); `bt`
(Python) and VectorBT carry not-yet-listed / delisted assets as NaN columns and
object only on a *held* NaN position. The only hard-failers are *single-asset*
frameworks (backtesting.py) or per-symbol loops (quantstrat), where there is no
cross-sectional alignment to solve. So strict single-series rejection is
mainstream; strict *multi-asset-panel* rejection is not.

Design target: **per-instrument active windows** (asset lifetimes) — an
instrument is active over `[first_bar, last_bar]` and the fold tolerates its
absence outside that window — plus an **explicit, sealed** absence/imputation
policy. The ledgr-specific constraint vs peers: their ffill is *silent*; ledgr's
"evidence you can defend" USP requires the active-window and any
fill / NaN / staleness policy to be **declared and sealed into the snapshot**
(and visible in provenance), not silently imputed in the fold — otherwise the
backtest runs on a quietly different data world than the inputs claim. The
*where* matters: active windows + the ingest policy live at the seal boundary;
the fold then consumes a panel marked "present / absent-by-lifetime / imputed",
and never hard-fails on legitimate absence.

Failure taxonomy (each needs a different policy)

- **Missing tick** — skip the symbol, carry forward last value with a
  staleness flag, halt the symbol, or halt the session.
- **Garbled tick** — zero/negative/NaN price, OHLC violation, absurd spike.
  Backtest catches this at seal time; live must catch it at ingest time and
  quarantine/reject before it reaches a decision.
- **Late / out-of-order tick** — needs a watermark/lateness policy.
- **Duplicate tick** — idempotent ingest.
- **Revised tick** — vendor corrects a past bar after the decision was made;
  you cannot un-decide. Hardest case.

What carries over vs what breaks

Carries over: the event-sourced ledger (a live session is a longer append-only
event stream), the pulse model (a live pulse is information available at
decision time t; no-lookahead is trivially satisfied), and the v0.2.x OMS
two-stream design. Breaks: the dense-panel fail-fast, and snapshot
immutability (live appends as data arrives — an append-only data log, not a
sealed snapshot).

Chosen direction: B — the backtest must model degraded data

Two ways to close the sim-to-real gap:

- **(A)** force live into the dense-panel model — buffer/wait/skip. Simple,
  preserves the backtest model, adds latency, not always viable.
- **(B)** give the backtest the ability to model degraded data — gap
  injection, staleness, halts, bad-tick spikes — so strategies are validated
  against realistic data conditions before live.

**Decision: direction B.** The "evidence you can defend" USP collapses if the
evidence was gathered on a cleaner data world than the strategy will face live.
When paper trading is designed, the maintainer wants to simulate data streams
with all kinds of deficiencies, at a much higher frequency than EOD, to test
the seams — and the backtest engine must be able to swallow that bad data on
the same execution path. So the backtest data model has to grow a "this bar is
missing / stale / suspect" representation it does not have today.

Design principles

- **Strategy contract does not change.** A strategy sees "current pulse-known
  information" in both backtest and live. What changes is what the *data layer*
  decides "current" means when a tick is missing or suspect. Degradation
  policy must not leak into every strategy.
- **Late/revised ticks intersect Point-In-Time Data Tables** (v0.2.x:
  `known_at`, `available_at`, `revision_time`, source version). A PIT model
  keeps "the decision at t used the data available at t" true even after a
  later revision — the revision is a new vintage, not a rewrite of history.
- **Missing/garbled at ingest needs a live data-quality layer** with an
  explicit degradation policy (quarantine / reject / carry-forward-with-
  staleness / halt-symbol / halt-session), distinct from the backtest
  seal-time gate.

RFC scope (when it opens)

A unified data-quality model spanning sealed backtest and streaming live; the
degradation-policy surface; **per-instrument active windows (asset lifetimes) for
ragged offline universes, with an explicit sealed absence/imputation policy
(vs peers' silent ffill)**; the bad-data simulation harness for backtest
(deficient high-frequency streams); and the PIT-tables intersection.

Sequencing

Behind PIT tables and the live data log (v0.2.x) and the OMS work; lands around
v0.2.x -> v0.3.0 paper trading. The high-frequency deficient-stream simulation
is a v0.3.0 paper-trading design input. Near-term footgun is already recorded
in the intraday-readiness entry: the dense panel is a backtest gate, not a
universal invariant.

This horizon entry does not authorize the work. It records the direction and
the chosen approach (B) so the eventual RFC starts from a known shape.

</details>

<a id="h073"></a>
### 2026-05-28 [adapters] External-package output adapters (PerformanceAnalytics first)

Run and sweep returns now supply the input. Which reporting consumer merits an
adapter, and where should it live under the core-boundary decision?

<details>
<summary>Original note (H073)</summary>

ledgr's stable public result tables (equity, fills, trades, ledger) plus the
stored metric context are the right substrate for thin, optional, output-only
adapters into the established R quant ecosystem. No current packet, roadmap
row or RFC-pipeline row commits this work; it remains parked here until a
concrete output-consumer workflow triggers a focused RFC. An accepted RFC
synthesis — not this entry — would authorize any public API.

The first adapter is **PerformanceAnalytics**, scoped to its real strength — the
drawdown/return tables and long-tail risk/return stats, not its charts. It is a
pure output projection (equity -> return stream -> PA), so it touches no
causality, strategy-contract, determinism, or engine-mutation surface, and is
the cleanest public proof of the hexagonal pattern: ledgr owns the canonical
evidence, adapters enrich the analysis.

Charting is a separate, swappable renderer over the same return stream — not a
PA lock-in. PA's base-R graphics are a familiar/legacy option; the modern faces
are tidyquant (ggplot2 over the same PA metrics — distinct from the academic
tidyfinance) or a native ledgr ggplot tear-sheet (`R/plot.R` already exists).
The reusable port is the equity -> return conversion; many renderers consume it.

Why high-value: one stable result-table contract unlocks the whole
PerformanceAnalytics / PortfolioAnalytics / tidyfinance reporting and research
surface — a large host of additional capabilities (tear sheets, risk/return
tables, factor research, portfolio optimization) — without ledgr reimplementing
any of it.

Adapter ranking (later ones gated on their own readiness):

- PerformanceAnalytics — reporting / tear-sheet; first, output projection only.
- PortfolioAnalytics — portfolio construction / post-ledger optimization; after
  the v0.1.9 target-risk chain stabilizes.
- tidyfinance — factor / data research; with the v0.2.x PIT / vintage semantics.
- quantmod — data ingestion; useful but less differentiating.
- PMwR / quantstrat / blotter / fPortfolio — low priority or skip (accounting /
  engine overlap that would blur which engine is the source of truth).

Boundary the RFC must bind:

- output projection only — no second canonical metrics path;
- consume ledgr's OWN canonical return series (whatever `ledgr_compute_metrics`
  derives); never reinvent the return formula inside the adapter, or the base
  series silently diverges;
- PerformanceAnalytics metrics use PA conventions and can differ from ledgr's;
  scope PA to what ledgr does NOT already compute and label any overlap rather
  than presenting two conflicting Sharpe numbers as both authoritative;
- optional dependency (`Suggests` + `check_installed`), never `Imports`;
- adapters inspect, they do not select winners (no sweep ranking / promotion
  automation) — selection stays human, per the promotion-is-not-validation
  stance;
- benchmark-relative metrics coordinate with the v0.2.x benchmark-context layer
  so PA does not become the de-facto benchmark-metrics surface ahead of ledgr's
  own contract;
- one shared adapter namespace pattern (e.g. `ledgr_<pkg>_*`) decided up front;
- live `findInterval`+`cumsum` reconstruction and the reopened DB-replay path
  must yield identical adapter output.

Inside ledgr under `Suggests` for the first adapter (it proves the pattern
publicly); split into `ledgr.adapters` or per-package packages only if the
surface grows. Source: the 2026-05-28 maintainer review of an adapter-ecosystem
proposal.

This entry records direction, not committed work.

</details>

## Historical redirects

These exact headings preserve links into bodies moved to
`horizon_archive.md`. Redirects are navigation, not active parking or
authority. Earlier redirects record the destination at the time of the
move. Consult the [classification](ledgr_v0_2_3_spec_packet/horizon_open_classification.md#classification-table)
for present routes, including the later peer study and CRAN tiering decision.

<a id="h115"></a>
### 2026-12-22 [ux] Inspection and reporting beyond the six workflows

Promoted to [WS11a](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting).
[Revision 41](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-41) restores
the package-wide audit for v0.3.0. The [inspection API RFC](rfc/README.md#inspection-reporting-api)
closed with delivery pending under [revision 57](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57).
[Original note](horizon_archive.md#v030-h115).

<a id="h095"></a>
<a id="2026-11-03-ux-showcase-exact-decision-explanations"></a>
### 2026-11-03 [ux] Showcase exact decision explanations with a worked example

A worked example explains a missed trim, a hold and a later fill, then compares
an explanation after reopen. WS11 can test discoverability without
commissioning another showcase.
[Worked example](../../vignettes/survivorship-bias.qmd). [Original note](horizon_archive.md#v030-h095).

<a id="h097"></a>
<a id="2026-10-31-infrastructure-coverage-collection-fails-on-windows"></a>
### 2026-10-31 [infrastructure] Coverage collection fails on the Windows host

Later local and hosted coverage succeeded at 82.70% and 82.83% on different
builds. The earlier failure no longer blocks collection. Its cause is unproven
and candidate evidence is still required.
[Certification](rfc/README.md#release-candidate-ci-evidence). [Original note](horizon_archive.md#v030-h097).

<a id="h084"></a>
<a id="2026-10-25-adapters-public-ledgrcrypto2-after-the-promotion-ready-core"></a>
### 2026-10-25 [adapters] Public `ledgr.crypto2` after the promotion-ready core

The roadmap assigns the public adapter and top-100 study to a separate
ledgr.crypto2 packet after v0.3.0. Keep the current proof private and provider
rows unpublished.
[Public adapter](rfc/README.md#spot-crypto-readiness). [Original note](horizon_archive.md#v030-h084).

<a id="h030"></a>
### 2026-06-13 [execution] Decide whether compiled spot-FIFO should become the default

The old B2 accounting arm no longer executes. The admitted sweep selector uses
the same R lot kernel. A future native default requires fresh measurements and
an envelope decision.
[Compiled execution](rfc/README.md#compiled-execution-envelope). [Original note](horizon_archive.md#v030-h030).

<a id="h037"></a>
### 2026-06-11 [adapters] Canonical run return stream before reporting adapters

The returns view supplies time, equity and adjacent period returns with an
initial missing value. Reporting adapters can consume it directly.
[Result reads](contracts.md#contract-result-read-surfaces). [Original note](horizon_archive.md#v030-h037).

<a id="h045"></a>
### 2026-06-02 [verification] macOS parity gate for B2 spot-FIFO opt-in

A selector run on macOS cannot prove parity of the removed B2 arithmetic.
Preserve platform and unavailable-symbol checks for any future native proposal.
Keep ordinary release checks.
[Compiled execution](rfc/README.md#compiled-execution-envelope). [Original note](horizon_archive.md#v030-h045).

<a id="h060"></a>
### 2026-05-14 [execution] Broader ambient RNG detection

H086 covers this wider draw list together with seeded scopes, hidden draws and
worker behavior. The detection gap survives there.
[Wider detection](horizon.md#h086). [Original note](horizon_archive.md#v030-h060).

<a id="2026-11-01-execution-split-progress-and-typed-strategy-state"></a>
### 2026-11-01 [execution] Split run progress from typed strategy state

Closed: the accepted [per-pulse durable records synthesis](rfc/rfc_per_pulse_durable_records_v0_2_3_synthesis.md) (2026-11-03) removes pulse-level resume and the `strategy_state` cursor; sealed research runs restart from pulse 1, so no durable progress carrier or checkpoint split is built. The strategy-authoring state-storage obligation stays conditional. [Historical body](horizon_archive.md#v023-h084).

### 2026-10-12 [research] Prove or retire the thinly used product surfaces with real data

Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) owns the real-data use audit and the per-block decisions (inventory H4) and the core-boundary coupling map that answers the companion-package question (inventory C10). [Historical body](horizon_archive.md#v023-h003).

### 2026-10-12 [infrastructure] Structural gates deferred to the release after v0.2.2

Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) supersedes the export-census gate with export tiering (inventory H5a, C9), and [v0.2.3 macro plan WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-documentation-and-debt-r2-m1-m5-m7-h5b-u1-m6) owns the roxygen collation pin (inventory H5b); the test-oracle rule stays with the accepted testing-architecture lane. [Historical body](horizon_archive.md#v023-h004).

### 2026-10-12 [architecture] Where the package's weight is, and the four levers that reduce it

Promoted: The v0.2.3 macro plan owns every lever: [v0.2.3 macro plan WS4](ledgr_v0_2_3_spec_packet/macro_plan.md#ws4-minimal-execution-core-consolidation-c1-m8b) (lever 1), [v0.2.3 macro plan WS1](ledgr_v0_2_3_spec_packet/macro_plan.md#ws1-one-output-handler-c6-r3-h6-measured-after) (lever 2), [WS6](ledgr_v0_2_3_spec_packet/macro_plan.md#ws6-context-frame-retirement-c2) (lever 3), [WS7](ledgr_v0_2_3_spec_packet/macro_plan.md#ws7-one-result-reader-and-print-c8) (lever 4) and [v0.2.3 macro plan WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-documentation-and-debt-r2-m1-m5-m7-h5b-u1-m6) (the defensive-code and complexity audit, inventory M1). [Historical body](horizon_archive.md#v023-h005).

### 2026-10-04 [infrastructure] Long-window memory and parallel workers

Promoted: [v0.2.3 macro plan WS9](ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) owns the phase-level memory profile, structural reduction and the worker-budget decision (inventory C5, H11). [Historical body](horizon_archive.md#v023-h012).

### 2026-10-01 [benchmark] A suite of peer workloads, not one

Promoted: [v0.2.3 macro plan WS3](ledgr_v0_2_3_spec_packet/macro_plan.md#ws3-peer-benchmark-suite-x4-full-scope) owns the suite seed and its lanes (inventory X4), routed through [benchmark methodology](rfc/README.md#benchmark-methodology). [Historical body](horizon_archive.md#v023-h016).

**Promoted, 2026-10-28:** [accepted peer-suite synthesis](rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md); remaining implementation obligations are tracked in the [RFC pipeline](rfc/README.md#benchmark-methodology). The archived notes and addenda are historical inputs; the synthesis governs accepted scope.

**Amended, 2026-12-21:** [macro plan revision 35](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35) places peer work in the public repository `blechturm/ledgr-bench`; WS3 keeps the internal evidence and owns one recorded PMwR slice in v0.3.0.

### 2026-10-05 [strategy] Declared source bundles for reusable user strategy helpers

Promoted. [WS11 U3 and R4](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-helpers)
owns the [v0.3.0 commitment](ledgr_roadmap.md#reusable-r-functions) through
the [helper-bundles RFC](rfc/README.md#strategy-helper-bundles). The
[historical body](horizon_archive.md#v023-h033) retains the original proposal.

### 2026-10-21 [execution] Cheap, versioned pulse-seed derivation

Promoted: The v0.2.3 macro plan gives the pulse-seed rule its own cut ([v0.2.3 macro plan WS4](ledgr_v0_2_3_spec_packet/macro_plan.md#ws4-minimal-execution-core-consolidation-c1-m8b), inventory C4). [Historical body](horizon_archive.md#v023-h074).

### 2026-10-21 [execution] Typed P3-P5 execution batch

Promoted: [v0.2.3 macro plan WS8](ledgr_v0_2_3_spec_packet/macro_plan.md#ws8-typed-p3-p5-execution-batch-c7) owns the bounded comparison and the typed batch (inventory C7). [Historical body](horizon_archive.md#v023-h075).

### 2026-10-26 [architecture] Core boundary and incubated sister packages

Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) owns the four core-boundary measurements and the ADR (inventory C10). [Historical body](horizon_archive.md#v023-h080).

### 2026-10-26 [ux] Export shape audit findings and their routes

Promoted: Every finding has a v0.2.3 owner: F1 to F4 and F6 in [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) (inventory H1), F5 in [v0.2.3 macro plan WS4](ledgr_v0_2_3_spec_packet/macro_plan.md#ws4-minimal-execution-core-consolidation-c1-m8b) (inventory C1), F7 and F9 in [v0.2.3 macro plan WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-documentation-and-debt-r2-m1-m5-m7-h5b-u1-m6) (inventory M5), and F8 in the strategy-authoring cut (inventory H3). [Historical body](horizon_archive.md#v023-h081).

### 2026-10-26 [ux] Explicit export tiering before CRAN

Promoted: [v0.2.3 macro plan WS11](ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3) owns the tiering mechanism decision and the tiering itself (inventory C9). [Historical body](horizon_archive.md#v023-h082).

### 2026-10-25 [data] Cross-asset price precision and tradability

Promoted: [v0.2.3 macro plan WS10](ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation) owns the focused RFC and its implementation (inventory C11) through [asset precision](rfc/README.md#asset-precision-tradability). [Historical body](horizon_archive.md#v023-h083).

### 2026-10-12 [adapters] Sharadar dividend-fact mapping before the WS7 lake rebuild

Promoted: [post-gate live routes](ledgr_v0_2_2_spec_packet/macro_plan.md#post-gate-live-routes) name the current adapter, lake-rebuild, WS7, WS8 and headline owners. [Historical body](horizon_archive.md#ws34-open-006).

### 2026-10-11 [execution] One execution mode: dense as a special case of availability

Promoted: [execution-core consolidation](ledgr_v0_2_2_spec_packet/macro_plan.md#execution-core-consolidation) records the later accepted owner and supersession. [Historical body](horizon_archive.md#ws34-open-009).

### 2026-10-02 [research] Research-side findings index and the EXP-0003 handoff

Promoted: [research findings index](research/ledgr-research-findings-index.md) is the one current owner. [Historical body](horizon_archive.md#ws34-open-015).

### 2026-09-25 [ux] Availability evidence has no convenient reader

Shipped: [Cut 9 closeout](ledgr_v0_2_0_2_spec_packet/availability_accessors_closeout.md#what-shipped) records LDG-2826 through LDG-2830 and the public readers/selectors. [Historical body](horizon_archive.md#ws34-open-022).

### 2026-06-04 [infrastructure] Installed design-tree footprint review

Shipped: Cut 14 excludes `inst/design` from built packages and Cut 15 keeps its source path. [Historical body](horizon_archive.md#ws34-open-044).

### 2026-05-26 [ux] Tidy/vectorized strategy authoring layer

Superseded by the accepted strategy-context and strategy-authoring designs named in the [historical body](horizon_archive.md#ws34-open-049).

### 2026-06-05 [planning] v0.1.9.4 walk-forward Section 17 gate-row obligations from the v0.1.9.x arc -- resolved by v0.1.9.4

Promoted and archived: [historical body](horizon_archive.md#resolved-001). Durable authority: [v0.1.9.4 packet](ledgr_v0_1_9_4_spec_packet/README.md).

### 2026-06-05 [planning] v0.1.9.1 cost-API spec-cut decisions on synthesis Section 13 open questions -- resolved by v0.1.9.1

Promoted and archived: [historical body](horizon_archive.md#resolved-002). Durable authority: [v0.1.9.1 packet](ledgr_v0_1_9_1_spec_packet/v0_1_9_1_spec.md).

### 2026-06-04 [documentation] Documentation, structure, and cleanup release shipped v0.1.8.11

Promoted and archived: [historical body](horizon_archive.md#resolved-003). Durable authority: [v0.1.8.11 release record](ledgr_v0_1_8_11_spec_packet/v0_1_8_11_release_closeout.md).

### 2026-05-15 [adapters] Multi-output indicator authoring bundles — shipped v0.1.8.1

Promoted and archived: [historical body](horizon_archive.md#resolved-004). Durable authority: [v0.1.8.1 packet](ledgr_v0_1_8_1_spec_packet/v0_1_8_1_spec.md).

### 2026-05-15 [ux] Parameter-grid construction helpers — shipped (core) v0.1.8.4

Promoted and archived: [historical body](horizon_archive.md#resolved-005). Durable authority: [v0.1.8.4 packet](ledgr_v0_1_8_4_spec_packet/v0_1_8_4_spec.md).

### 2026-05-25 [optimization] Grid-union shared pulse views — shipped v0.1.8.4

Promoted and archived: [historical body](horizon_archive.md#resolved-006). Durable authority: [v0.1.8.4 packet](ledgr_v0_1_8_4_spec_packet/v0_1_8_4_spec.md).

### 2026-05-15 [execution] Single-core sweep hot-path optimization — shipped v0.1.8.3

Promoted and archived: [historical body](horizon_archive.md#resolved-007). Durable authority: [v0.1.8.3 packet](ledgr_v0_1_8_3_spec_packet/v0_1_8_3_spec.md).

### 2026-05-13 [execution] Compact execution semantics article — shipped v0.1.8.5

Promoted and archived: [historical body](horizon_archive.md#resolved-008). Durable authority: [v0.1.8.5 packet](ledgr_v0_1_8_5_spec_packet/v0_1_8_5_spec.md).

### 2026-05-13 [data] Data input and snapshot creation article — resolved v0.1.8.5

Promoted and archived: [historical body](horizon_archive.md#resolved-009). Durable authority: [v0.1.8.5 packet](ledgr_v0_1_8_5_spec_packet/v0_1_8_5_spec.md).

### 2026-06-01 [optimization] Feature projection materialization + storage spike + benchmark closeout — shipped v0.1.8.6

Promoted and archived: [historical body](horizon_archive.md#resolved-010). Durable authority: [v0.1.8.6 packet](ledgr_v0_1_8_6_spec_packet/v0_1_8_6_spec.md).

### 2026-06-01 [optimization] v0.1.8.7 Optimization Round 2 — shipped v0.1.8.7

Promoted and archived: [historical body](horizon_archive.md#resolved-011). Durable authority: [v0.1.8.7 packet](ledgr_v0_1_8_7_spec_packet/v0_1_8_7_spec.md).

### 2026-06-01 [infrastructure] Parallel sweep dispatch + typed execution spec — shipped v0.1.8.8

Promoted and archived: [historical body](horizon_archive.md#resolved-012). Durable authority: [v0.1.8.8 release record](ledgr_v0_1_8_8_spec_packet/release_closeout.md).

### 2026-06-01 [optimization] v0.1.8.9 single-core optimization round — shipped v0.1.8.9

Promoted and archived: [historical body](horizon_archive.md#resolved-013). Durable authority: [v0.1.8.9 release record](ledgr_v0_1_8_9_spec_packet/v0_1_8_9_release_closeout.md).

### 2026-06-03 [optimization] v0.1.8.10 single-core substrate and B2 closeout - shipped v0.1.8.10

Promoted and archived: [historical body](horizon_archive.md#resolved-014). Durable authority: [v0.1.8.10 release record](ledgr_v0_1_8_10_spec_packet/v0_1_8_10_release_closeout.md).

### 2026-09-29 [execution] Untradable holdings end the run instead of booking the loss

Promoted and archived: [historical body](horizon_archive.md#open-004). Durable destination: [terminal-outcomes synthesis](rfc/rfc_terminal_outcomes_v0_2_2_synthesis.md).

### 2026-09-28 [planning] Dependency order for the next version

Promoted and archived: [historical body](horizon_archive.md#open-005). Durable destination: [v0.2.2 macro plan](ledgr_v0_2_2_spec_packet/macro_plan.md).

### 2026-09-28 [infrastructure] Binding decisions must be discoverable

Promoted and archived: [historical body](horizon_archive.md#open-007). Durable destination: [design-memory plan](ledgr_v0_2_2_spec_packet/design_memory_overhaul_plan.md).

### 2026-09-28 [data] Historical revision optimization, deferred

Promoted and archived: [historical body](horizon_archive.md#open-008). Durable destination: [historical-projection v11](rfc/rfc_point_in_time_historical_projection_v0_2_x_synthesis_v11.md).

### 2026-09-28 [ux] Feature-map read surface RFC seeded

Promoted and archived: [historical body](horizon_archive.md#open-009). Durable destination: [feature-map decision](decisions.md#feature-map-read-surface).

### 2026-09-27 [ux] Strategy callback inspection boundary

Promoted and archived: [historical body](horizon_archive.md#open-010). Durable destination: [strategy-context pipeline row](rfc/README.md#strategy-context-preflight).

### 2026-09-27 [data] Instrument-narrowed expected sessions, deferred

Promoted and archived: [historical body](horizon_archive.md#open-012). Durable destination: [historical-projection v11](rfc/rfc_point_in_time_historical_projection_v0_2_x_synthesis_v11.md).

### 2026-09-27 [execution] Writer and accessor levers measured

Promoted and archived: [historical body](horizon_archive.md#open-013). Durable destination: [v0.2.2 macro plan](ledgr_v0_2_2_spec_packet/macro_plan.md).

### 2026-09-26 [data] Latent behaviours surfaced by the preparation spike

Measured evidence archived: [historical body](horizon_archive.md#open-015). No current authority is claimed.

### 2026-09-24 [data] Equity corporate actions post-v0.2.0.2 direction

Promoted and archived: [historical body](horizon_archive.md#open-017). Durable destination: [equity-settlement synthesis](rfc/rfc_equity_settlement_post_v0_2_0_2_synthesis.md).

### 2026-09-24 [data] Exact equity quantity settlement remains a product gap

Promoted and archived: [historical body](horizon_archive.md#open-018). Durable destination: [equity-settlement synthesis](rfc/rfc_equity_settlement_post_v0_2_0_2_synthesis.md).

### 2026-09-22 [product] A quarantined row's copy is a diagnostic, not identity

Promoted and archived: [historical body](horizon_archive.md#open-019). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-09-22 [process] Sequential A/B timing invented a regression

Measured evidence archived: [historical body](horizon_archive.md#open-020). No current authority is claimed.

### 2026-09-22 [product] DuckDB reads the ingestion CSV

Promoted and archived: [historical body](horizon_archive.md#open-021). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-09-22 [product] One CSV ingestion surface

Promoted and archived: [historical body](horizon_archive.md#open-022). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-09-22 [architecture] Accounting core accepted; what it deferred

Promoted and archived: [historical body](horizon_archive.md#open-023). Durable destination: [accounting-core synthesis](rfc/rfc_accounting_core_consolidation_v0_2_0_2_synthesis.md).

### 2026-09-21 [infrastructure] Testing architecture accepted; what it deferred

Promoted and archived: [historical body](horizon_archive.md#open-024). Durable destination: [testing-architecture synthesis](rfc/rfc_testing_architecture_v0_2_0_2_synthesis.md).

### 2026-09-21 [infrastructure] Governance loop accepted; what it deferred

Promoted and archived: [historical body](horizon_archive.md#open-025). Durable destinations: [governance synthesis](rfc/rfc_governance_review_post_v0_2_0_1_synthesis_v2.md) and [benchmark-methodology pipeline row](rfc/README.md#benchmark-methodology).

### 2026-09-20 [ux] Real-data workflow costs beyond accounting

Measured evidence archived: [historical body](horizon_archive.md#open-026). No current authority is claimed.

### 2026-09-20 [data] Equity accounting events now block real portfolio research

Measured evidence archived: [historical body](horizon_archive.md#open-027). No current authority is claimed.

### 2026-09-20 [data] Point-in-time universe inspection before execution

Measured evidence archived: [historical body](horizon_archive.md#open-028). No current authority is claimed.

### 2026-09-19 [execution] Availability result reconstruction is quadratic

Measured evidence archived: [historical body](horizon_archive.md#open-029). No current authority is claimed.

### 2026-09-18 [execution] Per-pulse context and feature accessor costs

Measured evidence archived: [historical body](horizon_archive.md#open-030). No current authority is claimed.

### 2026-09-18 [infrastructure] Peer benchmark session alignment defect

Measured evidence archived: [historical body](horizon_archive.md#open-031). No current authority is claimed.

### 2026-09-18 [execution] Duplicated FIFO accounting replays

Measured evidence archived: [historical body](horizon_archive.md#open-032). No current authority is claimed.

### 2026-09-18 [infrastructure] Duplicated helper families

Measured evidence archived: [historical body](horizon_archive.md#open-033). No current authority is claimed.

### 2026-09-17 [infrastructure] Durable-path ingestion and serialization observations

Measured evidence archived: [historical body](horizon_archive.md#open-034). No current authority is claimed.

### 2026-09-18 [execution] Compiled execution RFC and proof architecture

Promoted and archived: [historical body](horizon_archive.md#open-036). Durable destination: [compiled-envelope pipeline row](rfc/README.md#compiled-execution-envelope).

### 2026-09-15 [infrastructure] Evidence-gated removal of scale-growing R work

Promoted and archived: [historical body](horizon_archive.md#open-038). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-09-09 [infrastructure] API hardening post-v0.2.0 direction

Promoted and archived: [historical body](horizon_archive.md#open-041). Durable destination: [API-hardening synthesis](rfc/rfc_api_representation_hardening_v0_2_0_synthesis.md).

### 2026-09-08 [data] Asset availability post-v0.1.9.8 direction

Promoted and archived: [historical body](horizon_archive.md#open-042). Durable destination: [availability synthesis](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md).

### 2026-09-06 [infrastructure] CI critical-path and release-gate runtime hardening

Promoted and archived: [historical body](horizon_archive.md#open-043). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-09-06 [data] Ragged-universe prior art and RFC evidence handoff

Promoted and archived: [historical body](horizon_archive.md#open-044). Durable destination: [availability synthesis](rfc/rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md).

### 2026-09-04 [infrastructure] Post-v0.1.9.6 review findings and invariant-hardening RFC candidate

Measured evidence archived: [historical body](horizon_archive.md#open-045). No current authority is claimed.

### 2026-09-04 [docs] Post-v0.1.9.6 all-vignette review findings

Measured evidence archived: [historical body](horizon_archive.md#open-046). No current authority is claimed.

### 2026-06-13 [docs] Deferred v0.1.9.5 vignette-audit items

Measured evidence archived: [historical body](horizon_archive.md#open-049). No current authority is claimed.

### 2026-06-13 [infrastructure] Peer benchmark redo with the cost and risk chains (v0.1.9.6)

Promoted and archived: [historical body](horizon_archive.md#open-050). Durable destination: [cost-API synthesis](rfc/rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md).

### 2026-06-13 [execution] v0.1.9.6 intraday-readiness code audit

Measured evidence archived: [historical body](horizon_archive.md#open-052). No current authority is claimed.

### 2026-06-13 [ux] Walk-forward degradation table curated print (shipped v0.1.9.5)

Promoted and archived: [historical body](horizon_archive.md#open-056). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-06-11 [audit] Vignette screening for the v0.1.9.5 teaching cycle

Measured evidence archived: [historical body](horizon_archive.md#open-059). No current authority is claimed.

### 2026-06-11 [audit] Deep code review findings for the next release cycle

Measured evidence archived: [historical body](horizon_archive.md#open-060). No current authority is claimed.

### 2026-06-09 [research] Business-objective constructor RFC (Pardo-anchored)

Promoted and archived: [historical body](horizon_archive.md#open-068). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-06-09 [adapters] Palomar adapter family for portfolio optimization scaffolding

Promoted and archived: [historical body](horizon_archive.md#open-070). Durable destination: [v0.2.2 macro plan](ledgr_v0_2_2_spec_packet/macro_plan.md).

### 2026-06-05 [infrastructure] Release-gate harness around playbook checks

Promoted and archived: [historical body](horizon_archive.md#open-071). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-06-05 [infrastructure] Release-gate tickets must not absorb executable doc/example migration

Promoted and archived: [historical body](horizon_archive.md#open-072). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-29 [execution] v0.1.8.7 optimization-round post-synthesis direction

Promoted and archived: [historical body](horizon_archive.md#open-074). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-30 [optimization] Post-v0.1.8.7 remaining fold-loop levers

Measured evidence archived: [historical body](horizon_archive.md#open-075). No current authority is claimed.

### 2026-05-31 [optimization] LDG-2476 peer-benchmark turnover cost decomposition

Measured evidence archived: [historical body](horizon_archive.md#open-076). No current authority is claimed.

### 2026-05-30 [architecture] Compiled fold core as `ledgrcore` sister package

Dropped as the current route and archived: [historical body](horizon_archive.md#open-077). Current route: [compiled-envelope pipeline row](rfc/README.md#compiled-execution-envelope).

### 2026-06-01 [architecture] R-side data structures as shared substrate for compiled-core path

Measured evidence archived: [historical body](horizon_archive.md#open-078). No current authority is claimed.

### 2026-06-01 [architecture] Architecture B: in-place hot-frame compilation as alternative to ledgrcore

Measured evidence archived: [historical body](horizon_archive.md#open-079). No current authority is claimed.

### 2026-06-02 [architecture] B2 spot-FIFO accelerator is not a derivatives accounting model

Promoted and archived: [historical body](horizon_archive.md#open-080). Durable destination: [accounting-core synthesis](rfc/rfc_accounting_core_consolidation_v0_2_0_2_synthesis.md).

### 2026-06-02 [documentation] Documentation, structure, and cleanup release before v0.1.9 features

Promoted and archived: [historical body](horizon_archive.md#open-082). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-06-01 [optimization] Ephemeral-mode xlarge wall attribution as gate for ledgrcore / Architecture B2 commit

Measured evidence archived: [historical body](horizon_archive.md#open-083). No current authority is claimed.

### 2026-06-01 [architecture] K1 measurement-spike verdict: compiled fold core authorized for inline-output design only

Measured evidence archived: [historical body](horizon_archive.md#open-084). No current authority is claimed.

### 2026-06-05 [optimization] Post-LDG-2522 ephemeral wall picture and Architecture A status

Measured evidence archived: [historical body](horizon_archive.md#open-085). No current authority is claimed.

### 2026-06-05 [execution] Spot-FIFO as default for ephemeral spot workloads (v0.1.9.x candidate)

Dropped as the current route and archived: [historical body](horizon_archive.md#open-086). Current route: [compiled-envelope pipeline row](rfc/README.md#compiled-execution-envelope).

### 2026-06-05 [planning] v0.1.9.x line sequencing -- four-tick arc culminating in walk-forward

Promoted and archived: [historical body](horizon_archive.md#open-087). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-06-05 [research] v0.1.9.2 sweep artifact persistence RFC cycle accepted

Promoted and archived: [historical body](horizon_archive.md#open-088). Durable destination: [sweep-persistence synthesis](rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md).

### 2026-06-07 [research] Post-synthesis sweep persistence future obligations

Promoted and archived: [historical body](horizon_archive.md#open-089). Durable destination: [sweep-persistence synthesis](rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md).

### 2026-06-07 [research] Peterson (2017) methodology reference added

Measured evidence archived: [historical body](horizon_archive.md#open-090). No current authority is claimed.

### 2026-06-07 [research] Hypothesis recording as a first-class identity artifact

Promoted and archived: [historical body](horizon_archive.md#open-091). Durable destination: [sweep-persistence pipeline row](rfc/README.md#sweep-persistence-follow-ups).

### 2026-06-07 [planning] Portfolio optimization scaffolding -- four-level decomposition and architectural footguns

Promoted and archived: [historical body](horizon_archive.md#open-093). Durable destination: [v0.2.2 macro plan](ledgr_v0_2_2_spec_packet/macro_plan.md).

### 2026-06-07 [planning] Validation toolkit -- bundling selection-integrity diagnostics with the business-objective constructor under an adapter-first posture

Promoted and archived: [historical body](horizon_archive.md#open-094). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-06-07 [planning] Walk-forward fold output -- preserve per-period candidate return vectors for validation-toolkit PBO adapter optionality

Promoted and archived: [historical body](horizon_archive.md#open-095). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-06-05 [planning] v0.1.9.5 documentation, teaching, and contracts release after v0.1.9.x arc

Promoted and archived: [historical body](horizon_archive.md#open-096). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-06-01 [strategy] Strategy callback contract + authoring helpers post-v0.1.8.x direction

Promoted and archived: [historical body](horizon_archive.md#open-097). Durable destination: [strategy-context synthesis](rfc/rfc_strategy_context_surface_v0_2_x_synthesis.md).

### 2026-05-26 [execution] Accepted OMS direction and intraday-safe target-decision storage

Promoted and archived: [historical body](horizon_archive.md#open-099). Durable destination: [OMS synthesis](rfc/rfc_ledgr_oms_seed_synthesis.md).

### 2026-05-25 [infrastructure] Pre-CRAN compatibility policy

Promoted and archived: [historical body](horizon_archive.md#open-100). Durable destination: [RFC-cycle policy](rfc_cycle.md#pre-cran-compatibility-policy).

### 2026-05-13 [infrastructure] Public parallel sweep backend

Promoted and archived: [historical body](horizon_archive.md#open-109). Durable destination: [sweep-persistence synthesis](rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md).

### 2026-05-13 [infrastructure] Parallel worker setup and Tier 2 packages

Promoted and archived: [historical body](horizon_archive.md#open-110). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-13 [infrastructure] mori as transport, not hot lookup

Measured evidence archived: [historical body](horizon_archive.md#open-111). No current authority is claimed.

### 2026-05-13 [infrastructure] Worker-local read-only DuckDB transport

Promoted and archived: [historical body](horizon_archive.md#open-112). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-13 [data] Feature payload scale and indicator-width stress

Measured evidence archived: [historical body](horizon_archive.md#open-114). No current authority is claimed.

### 2026-05-14 [sweep] Promotion-grade sweep artifacts

Promoted and archived: [historical body](horizon_archive.md#open-117). Durable destination: [sweep-persistence synthesis](rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md).

### 2026-05-27 [risk] Affordability belongs in target risk

Promoted and archived: [historical body](horizon_archive.md#open-121). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-25 [data] Point-in-time data tables

Promoted and archived: [historical body](horizon_archive.md#open-124). Durable destination: [feature-projection synthesis](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md).

### 2026-05-25 [data] Corporate actions and instrument master

Promoted and archived: [historical body](horizon_archive.md#open-125). Durable destination: [equity-settlement synthesis](rfc/rfc_equity_settlement_post_v0_2_0_2_synthesis.md).

### 2026-05-24 [data] Provider risk-free source divergence

Measured evidence archived: [historical body](horizon_archive.md#open-128). No current authority is claimed.

### 2026-05-28 [optimization] Feature projection shape post-v0.1.8.x direction

Promoted and archived: [historical body](horizon_archive.md#open-130). Durable destination: [feature-projection synthesis](rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md).

### 2026-05-28 [optimization] Persistent DB-replay reconstruction via DuckDB SQL

Measured evidence archived: [historical body](horizon_archive.md#open-131). No current authority is claimed.

### 2026-05-25 [architecture] Primitive internals and collapse acceleration

Promoted and archived: [historical body](horizon_archive.md#open-132). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-25 [api] Future ctx$feature_table deprecation review

Promoted and archived: [historical body](horizon_archive.md#open-133). Durable destination: [strategy-context synthesis](rfc/rfc_strategy_context_surface_v0_2_x_synthesis.md).

### 2026-05-25 [infrastructure] Compiled fold core after pipeline stabilization

Promoted and archived: [historical body](horizon_archive.md#open-134). Durable destination: [compiled-envelope pipeline row](rfc/README.md#compiled-execution-envelope).

### 2026-05-27 [evaluation] Walk-forward post-v0.1.9.x direction

Promoted and archived: [historical body](horizon_archive.md#open-137). Durable destination: [validation pipeline row](rfc/README.md#validation-toolkit-follow-ups).

### 2026-05-27 [execution] Cost-model post-v0.1.9.x direction

Promoted and archived: [historical body](horizon_archive.md#open-138). Durable destination: [cost-API synthesis](rfc/rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md).

### 2026-05-27 [ux] Research-loop ergonomics helpers surfaced by the v0.1.8.5 workflow vignette

Promoted and archived: [historical body](horizon_archive.md#open-141). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-28 [execution] RNG resume is non-deterministic for stochastic strategies

Promoted and archived: [historical body](horizon_archive.md#open-144). Durable destination: [roadmap or owning released packet](ledgr_roadmap.md).

### 2026-05-28 [architecture] Fold-core structural debt surfaced by adversarial review

Measured evidence archived: [historical body](horizon_archive.md#open-145). No current authority is claimed.

### 2026-10-08 [execution] Carried state over overlapping walk-forward test windows

Resolved and archived: [historical body](horizon_archive.md#resolved-015). Durable authority: contracts.md, Walk-forward, Contiguous carry (maintainer Type 2 decision 2026-10-09, Cut 11 Workstream 21).
