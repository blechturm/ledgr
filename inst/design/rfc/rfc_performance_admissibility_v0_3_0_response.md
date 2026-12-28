# Performance admissibility and candidate eligibility · response

Role: record
Status: draft
Authority: Independent Stage 3, Type 2, Codex, 2026-12-28. Non-binding.
Reviewed [seed v1](rfc_performance_admissibility_v0_3_0_seed.md) at 50d82719.
[Selection status](../contracts.md#contract-promotion-selection-status) governs today.

## 1. Which population does the next reader think they have?

A researcher asking "which settings caused a stop?" needs **all attempts**.
One asking "what happened to the money before settlement failed?" needs
**observations through the last valuation**, including closed trades.
One asking "how did the strategies perform over this window?" needs
**comparable observations**, plus a count of the attempts left out.
A colleague asking "why did we commit this one?" needs **the selection as
made**, even if a later experiment makes that choice look foolish.

The seed separates actions usefully, then assigns too much to one eligibility
test. A completed run can lack a usable statistic. A stopped one can supply
every observed loss in a research project. Omitting failures from the
denominator can make a fragile grid look robust even after every partial
Sharpe disappears. Report, for example, 17 stops among 1,000 attempts beside
a comparison of the survivors. Never fill their missing tails with cash,
zero returns or a presumed liquidation. Comparing two paths up to an explicit
common date is legitimate descriptive work. Picking that date after observing
the stops changes the question and supplies no held-out validation.

**Recommend a revised seed.** Fix the documented promotion bypass independently.
Revisit the exports together, settle what evidence to sacrifice when rates
are withheld, and delimit what the audit actually proves. I would keep
ordinary selection strict and permit investigation through existing inputs.

## 2. A supported counterexample beyond wide returns

I ran a small variation of [investigate.R](../../../dev/spikes/performance_admissibility/investigate.R)
on the [same installed Cut 60 and environment](../../../dev/spikes/performance_admissibility/probe_findings.md)
(Windows, R 4.6.1, debug off, disposable DuckDB). To reproduce from the
worktree root, pipe the following into `Rscript --vanilla -` with that library first.

~~~r
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(A=rep(100,14),B=c(100,100,101,103,104,rep(NA_real_,9))),
  families=list(availability_terminal("B",6L,"delisted")))
strategy <- function(ctx, params) {
  if (ctx$ts_utc >= "2020-01-06") return(ctx$hold())
  if (params$b && (ctx$ts_utc < "2020-01-02" || ctx$ts_utc >= "2020-01-03"))
    c(A=0,B=1) else c(A=1,B=0)
}
ex <- ledgr_experiment(s,strategy,opening=ledgr_opening(1000),
  cost_model=ledgr_cost_zero(),corporate_action_policy=ledgr_corporate_actions(
    held_terminal_position=c(delisted="refuse",default="last_permissible")))
sw <- ledgr_sweep(ex, data.frame(b=c(FALSE,TRUE)), seed=8L,
                  retain=ledgr_sweep_retention("completed", trades="closed"))
print(as.data.frame(sw)[c("candidate_id","status","n_trades","stop_reason")])
print(as.data.frame(ledgr_sweep_review(sw,desc(sharpe_ratio))$top)[
  c("rank","candidate_row","sharpe_ratio")])
print(ledgr_sweep_trades(sw))
print(tryCatch(ledgr_sweep_trades(sw,sw$candidate_id[2]),
               error=function(e) class(e)[1]))
k <- ledgr_sweep_save(sw,s)
print(ledgr_sweep_trades(ledgr_sweep_open(s,k)))
p <- ledgr_promote(ex,ledgr_candidate(sw,1L),"a")
print(names(ledgr_promotion_context(p)$selected_candidate))
close(p)
thin <- sw[setdiff(names(sw),c("completion_status","complete_performance",
  "stop_reason","requested_start_utc","achieved_end_utc","valuation_state"))]
p <- ledgr_promote(ex,ledgr_candidate(thin,1L),"a")
close(p)
ledgr_snapshot_close(s)
~~~

Row 1 finished with zero trades. Row 2 stopped at unsupported terminal
settlement. **All** trades exported by default, live and reopened, came
from row 2. The January 3 and 4 P&Ls were +1 and 0. No status column.
Naming row 2 gave `ledgr_sweep_trades_candidate_not_completed`.
An external pooled win-rate calculation could thus describe only the
excluded strategy. The public help promises completed candidates.
[Capture](../../../R/sweep.R#L1899-L1917) keeps the trades correctly.
[Default retrieval](../../../R/sweep-retention.R#L1050-L1096) checks that
completed rows have evidence, then returns everyone's trades. The
[explicit path](../../../R/sweep-retention.R#L1289-L1337) checks status.

The same run produced two more distinctions.

- Review gave row 1 **rank 1 with missing Sharpe**. [Ordering](../../../R/sweep-review.R#L112-L144)
  puts missing values last and numbers them anyway. The [worked selection](https://github.com/blechturm/ledgr/blob/37ec38dd820c6370332116c05205b09d64ce16cf/vignettes/sweeps.qmd#L659-L718)
  takes row one. For a statistical decision teach filtering finite values
  and handling an empty result before taking the first row. Keep review as
  ordered inspection, label its ordinal as position, and keep deliberate
  selection of a flat benchmark possible. Only [automatic training](../../../R/walk-forward-selection.R#L141-L165)
  requires a finite selectable criterion here.
- Promotion of row 1 succeeded again with the reduced view. The selected
  summary contained status but none of the six dropped fields. This is
  consistent with today's [summary](../../../R/promotion-context.R#L226-L249)
  and [repeat check](../../../R/promotion-context.R#L74-L97). Stronger
  admission alone cannot let a recipient verify those source qualifiers.

## 3. Admission and the surviving audit

The [four-column promise](../../../R/sweep.R#L479-L505) and
[negative checks](../../../R/sweep.R#L541-L567) admit an ordinary projection.
[Agreement](../../../R/promotion-members.R#L14-L54) on missing status and
[a second negative check](../../../R/sweep.R#L827-L864) let it commit.
No fabrication is needed. A printed caveat, source class, reproduction key,
finite metric or explicit row number cannot supply the deleted fact.

I favor the **existing typed completion block** over a four-field minimum
plus a second set of rules for every possible partial projection. It is
already present on ordinary sweep, reopened and [extracted test](../../../R/walk-forward-inspection.R#L282-L336)
rows. Keep detached, filtered, joined and reordered views with these columns.
This deliberately costs narrow projections. Teach selecting the full row
from the original results after choosing its unambiguous ID in the small
table. Joining another study's status by parameter label is unsafe even
when both status fields say DONE.

- Require exact unique evidence names and native scalar types before
  coercion. Apply the [existing consistency rules](../../../R/evaluation-completion.R#L32-L82)
  in bulk to the supplied selection view. Require known status on alternatives
  too. An unlabelled metric in the ordered audit would otherwise reintroduce
  the problem. Keep failed and stopped alternatives, including legal absent
  completion on failure. A damaged alternative can be removed deliberately
  before selection. Keep the existing independent checks of every input pair.
- Require DONE evaluation, present DONE completion, complete performance
  and no supplied scoring error for the selected member. Valid frozen or
  assumed marks qualify. Unknown flags stay unknown. Keep classed refusals
  for stopped and failed selections and explicit diagnostic FAILED extraction.
  Recheck on promotion, even equal repeats, before work or writes. Preserve
  seed, snapshot, policy, selected-position and identity checks. Test
  projection, contradictory fields and changes after extraction with no
  run or audit created. A coherent substitution of an entire evidence block
  cannot be authenticated in an ordinary detached table. Say so.
- Apply the same terminal rules to populations offered for review ranking,
  objective evaluation and sweep panels before dropping columns. Preserve
  inventory and issue rows, including legal unknowns. Keep each consumer's
  own statistic and alignment checks. [Review](../../../R/sweep-review.R#L55-L82),
  [filter](../../../R/sweep-filter.R#L29-L47) and [panel membership](../../../R/sweep-retention.R#L1107-L1123)
  currently use status alone. No lookup of a vanished parent or scoring on read.
- [Commit](../contracts.md#contract-promotion-commit) records compact
  selection evidence. For this release I would keep that limited claim,
  clearly identifying members as source summaries. Save the sweep for stop
  details, windows and valuation evidence. A valid promotion can use another
  experiment, so its completion cannot qualify the source. If the maintainer
  requires independently rechecking admission from the promoted file alone,
  the summary must retain the qualifying fields and compare them on repeat.
  That is a separate versioned audit expansion. Do not promise it by implication.

## 4. Which numbers and histories should survive?

**Standard metrics.** I favor the same three typed missing metrics for
explicitly incomplete performance across sweep, train, run and test.
[Current sweep](../../../R/sweep.R#L1812-L1855) masks only annualized return.
[Committed metrics](../contracts.md#contract-persistence-run-discovery)
also withhold annualized volatility and Sharpe. The [19.44 example](../../../dev/spikes/performance_admissibility/probe_findings.md)
is a real calculation on four returns whose endpoint depends on holdings.
Calling it the standard train score invites comparison with a longer
survivor. Keep the [formulas](../contracts.md#contract-result-standard-metrics)
and achieved facts, including total return, final equity, drawdown,
closed trades and fraction of valued rows invested when defined. Keep zero distinct from
undefined. A prefix drawdown can understate risk just as badly. Its use is
to describe a loss already seen, with achieved bounds and stop attached.

This choice **destroys access to two summaries** for unretained sweeps and
training windows. Training exposes no retained path through the grid.
A new run cannot recover the original observations by assertion. Keeping
qualified prefix rates would better serve a volatility-at-failure study.
I would accept the loss only with an explicit maintainer decision and
guidance to retain exploratory returns before execution. Preserve each
required score row. Do not add a second metric family or train history store.

**Exports.** Preserve [long returns](../contracts.md#contract-result-return-panels)
with status and structural first missing return. Require recorded status
instead of the [implicit DONE fallback](../../../R/sweep-retention.R#L1035-L1045).
For [wide](../../../R/sweep-retention.R#L291-L312) returns and equity I
prefer refusing mixed default input with excluded IDs and guidance to pass
completed IDs or inspect long data. Silent filtering changes the analyst's
denominator, and a wide frame lacks the panel's exclusion report. Refuse an
empty eligible set and explicit stopped IDs. Keep column encoding, ordering
and ragged completed series. Panel alignment stays stricter.

Trades already have a candidate key per observation. Prefer adding status
from the owning candidate on read and allowing explicit stopped IDs as in
long returns. Check required retained rows for both populations. Update
help and consumers, keep the minimal stored trades, and exclude stopped
candidates from objectives. If the completed-only promise wins, restrict
default trades too and disclose exclusions. This loses the only public
per-trade detail for stopped sweep rows. Leaving the two routes inconsistent
is indefensible. Verify the mixed fixture live and reopened, with zero
trades distinguished from absent retention.

## 5. The same status can mean different things

[Inspection Section 3.5](rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test)
and [D4](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics)
require strict evidence and honest states. Keep all registered metric rows
per evaluation or refuse on strict reads. No evaluation yields no rows.
No test and no criterion stay distinct. Preserve role, bounds, flags,
actual observed zero and uncertainty.

- [Test scoring](../../../R/walk-forward.R#L960-L1007) can return INCOMPLETE
  with an error after a stop, or FAILED after DONE. Even unavailable final
  equity has its own error branch. [Local Cut 58](https://github.com/blechturm/ledgr/blob/5fc88d0e9b4eb14fd246b790e0b4420ebb41dede/R/walk-forward-comparison.R#L91-L110)
  can call a missing rate withheld without receiving the recorded error.
  Consult error evidence first for a recorded criterion. Show scoring failure
  alongside the stop, and unknown when the cause cannot be established.
  Reserve withheld for a known policy suppression on scored incomplete
  evidence. Preserve the current parity baseline until integration.
- [Sweep and training](../../../R/sweep.R#L1493-L1536) catch errors around
  the whole candidate. A failure during summary construction can discard
  completion and retention even after execution, since [failure rows](../../../R/sweep.R#L1978-L2014)
  always use absent completion. This is a source-level risk, distinct from
  the [injected test error](../../../dev/spikes/performance_admissibility/scoring.R).
  Say "preserve recorded facts" unless separately undertaking to capture
  partial worker results. Do not infer the failure phase from FAILED.
- Keep [fold rules](../contracts.md#contract-execution-walk-forward-folds).
  Previous may reuse settings even when current training cannot select.
  Keep current score and missing selection score separate. A completed
  selected test can qualify there. None means no test. A stopped test ends
  the carry chain. Retain required pair and run agreement even on failed folds.
  Never substitute another test or execute unseen candidates on read.

## 6. Reproduction and scope

The blanket ban costs the failure analyst the convenient parameter, draw,
cost, risk and quantity replay that [promotion](../../../R/sweep.R#L852-L898)
provides. A debugging run is especially valuable when a saved sweep has
no ledger or fills. Conversely the [selection contract](../contracts.md#contract-promotion-candidate-evidence)
makes extraction a promotion-ready action. A flag, rationale or warning
would let a scripted winner path double as investigation. A linked
investigation would need durable purpose, separate source and target facts,
mismatch handling, retry rules and a clear outcome when execution or audit
writing fails. The current audit can warn after commitment. It cannot
guarantee that link.

Use [direct execution](../../../dev/spikes/performance_admissibility/investigate.R)
with a fresh ID, the trusted original experiment, both row parameter records
and actual execution seed (NULL only for known unseeded execution). Verify
source, strategy, calendar, opening, policies, costs, risks and quantity
settings. Missing inputs or code sensitive to run ID limit reproduction.
Changing settlement policy is a counterfactual. Keep the original result.
Use session and both fingerprints with the grid to inspect training inputs.
Prefer the verified linked run for test evidence when available.
[Accepted recovery](https://github.com/blechturm/ledgr/blob/52456ee419e33dd0a7c7c63fb78e1cf2432691fc/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md)
is pending and independent. No automatic retry.

Under the [freeze](../ledgr_roadmap.md#scope-freeze), prioritize admission
and the demonstrated unqualified exports. Bring the statistical loss and
trade-reader choice to the maintainer before binding them. Keep linked
materialization, general promotion, audit expansion, short-window policy
and new retention tiers outside v0.3.0. Use the existing reviews in
[published planning](https://github.com/blechturm/ledgr/blob/95d0b4f456896c84f5ff0c0a78543b33ed7fc998/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-64).

Admission alone changes no economic inputs. If durable rates change, use
one coordinated current-format boundary after inspection integration.
[Saved rows](../../../R/sweep-persistence-schema.R#L105-L145),
[walk-forward metrics](../../../R/walk-forward.R#L1067-L1087) and
[ordered audit members](../../../R/promotion-members.R#L65-L88) carry the
values independently. Reject incompatible stores and inconsistent stale
rates at save and audit ingress, including on alternatives. No migration,
read-time rewriting or reconstruction of deleted fields. Verify unchanged
draws, keys, session and context identities, completed panel hashes,
selection and economic results. Verify changed member values, order,
equal repeats and conflicting repeats separately. No cut is authorized.
