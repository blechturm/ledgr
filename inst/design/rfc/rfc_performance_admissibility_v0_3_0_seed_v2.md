# Performance admissibility and candidate eligibility · revised seed

Role: record
Status: draft
Authority: Non-binding Stage 5, Codex, 2026-12-28. Pending Stage 6.
[Research](../../../dev/spikes/performance_admissibility/probe_findings.md) ·
[Seed v1](rfc_performance_admissibility_v0_3_0_seed.md) ·
[Independent Type 2](rfc_performance_admissibility_v0_3_0_response.md) ·
[Disposition](rfc_performance_admissibility_v0_3_0_response_review.md).
This proposal replaces v1 for discussion only. Current contracts remain binding.

## 1. Which question is the researcher asking?

In the illustrative study, show all 1,000 attempted evaluations and 17 stops
when reporting reliability.
Report the actual count of usable scores separately. Subject to other failures
and undefined statistics, at most 983 candidates qualify for a comparable
ranking. The failed settlement can be the most informative observation in the
study. Explain losses and exposure through the last valuation. Do not invent
a subsequent cash return, close, execution or liquidation. A common shorter
interval is a different estimand. Choosing it after seeing the stops does not
supply held-out validation.

Distinguish four assertions. Execution says what happened. Metric policy
says which summaries describe the requested period. A selector says which
results entered a decision. A new execution says what the supplied experiment
did with particular inputs. The fourth assertion need not depend on the third.

## 2. Recommended operation matrix

Recommendations Q1–Q5 below require maintainer choice. Read the tables together.
Full means eligible to compute, subject to formula, sample and evidence.
Prefix means raw observed history where retained. Limited means achieved
facts with the three rates withheld. Diagnosis means inspecting the row or
record. Attempt means a newly admitted direct run from independently known
inputs. It never authenticates the source, needs no extracted selection and
cannot update it. Invalid or missing evaluation evidence cannot grant any
operation that claims a valid source. Independently authored experiments
remain possible without any source. A valid FAILED row may lack completion.

| Evidence | Inventory | Inspection | Raw calculation | Standard disclosure | Diagnostic extraction | Deliberate rerun | Counterfactual |
|---|---|---|---|---|---|---|---|
| DONE complete | yes | full | available | full | ordinary | attempt | attempt |
| DONE frozen or assumed | flagged | model | available | full with flags | ordinary | attempt | attempt |
| INCOMPLETE | stop | prefix | prefix | limited | inspect row | attempt | attempt |
| FAILED execution | error | recorded only | no implied path | error | allow_failed | attempt if inputs | attempt if inputs |
| Failed scoring with completion | both | recorded run | separate valid run only | error | inspect, explicit FAILED when applicable | prefer read | attempt |
| Missing completion where required | unknown | diagnose | observed only | unknown | inspect only | no source claim | independent |
| Missing status | unknown | diagnose | observed only | unknown | inspect only | no source claim | independent |
| Contradiction | flag | diagnose | no supported inference | invalid | no | no | independent |
| Unrecorded evaluation | metadata | grid only | none | absent | no | no | independent |

| Evidence | Ordinary extraction | Promotion | Review and filter | Automated selection | Complete panels | Retained exports | Walk-forward reuse |
|---|---|---|---|---|---|---|---|
| DONE complete | yes | yes | yes | finite criterion | aligned | qualified or wide | verify |
| DONE frozen or assumed | yes | yes | flags | finite criterion | aligned | same | verify |
| INCOMPLETE | no | no | issue only | no | no | long, explicit trades | verify stop |
| FAILED execution | no | no | issue only | no | no | none | existing failure rules |
| Scoring failed with completion | no | no | issue only | no | no | no scored export | verify run separately |
| Missing required completion | no | no | no | no | no | no | refuse |
| Missing status | no | no | no | no | no | no | refuse |
| Contradiction | no | no | no | no | no | no | refuse |
| Unrecorded evaluation | no | no | no | no | no | none | no synthetic run |

Inventory means record the absence or failure where supported. Do not relax
strict store reads to display a damaged row. A valid committed reader with
absent historical completeness keeps its existing evidence rule. Never infer
completion from a finite score, target outcome or label. Reuse always refers
to the independently verified test run, not to replaying a score.

## 3. Q1 · How much proof must survive a projection?

Prefer the existing typed completion block (20 fields) plus evaluation status
on every selection-view member. This overtly narrows the [documented minimum](../../../man/ledgr_candidate.Rd).
The four-field variant in v1 is easier for detached tables but fails to bind
stops, bounds and model qualifiers. Making those optional lets dropping a
contradiction improve eligibility. Reuse [evaluation consistency](../../../R/evaluation-completion.R)
with exact unique names, native types and aligned lengths before coercion.
Require coherent bounds, availability, IDs and flags, including defined
legal unknowns. Keep existing parameter and draw checks. Require absence
of scoring failure on the selected row. For sweep sources require the existing
error fields too, including typed missing on successful rows. For a selected
walk-forward test require the verified DONE fold and error-free linked DONE
evaluation before [constructing its row](../../../R/walk-forward-inspection.R).
Carry typed error fields through that construction if needed for uniform
revalidation. Never infer an unavailable error from an empty metric.

At extraction and independently at commit, even on repeat, require the
selected status and completion_status both DONE, available completion and
true complete_performance. Validate the candidate, its row and the selected
position in the same ordered view. Preserve existing incomplete and failed
classes, explicit FAILED diagnosis and error evidence. No run registration,
strategy execution or audit write on refusal. A diagnostic object cannot
gain access by setting a field. No switch authorizes evidence repair.

Preserve valid full detached, reordered and filtered views. An analyst
may choose an ID in a thin display and select it from the original within
the same sweep. Joins must retain an unambiguous owner and exact fields.
Reject suffix-only, duplicate, malformed and contradictory authority fields.
A projected ID or class is no substitute for proof. Consistent fabrication
of an entire detached record is beyond validation. No new store dependency.

Require the same population evidence at review, objective and sweep-panel
entry before dropping columns. Reuse the current grouped validator and
status masks. Combine checks with existing operations, not a second R
loop over candidates. Do not copy a full candidate view per check. Preserve
selection-view member order, existing alternative checks, independent
panel/sweep matching and Cut 59–60 guards. Never treat missing retained
status as DONE. Keep stable-region analysis on eligible observations and the original grid
as context. Preserve [completed-only diagnostics](../contracts.md#contract-result-return-panels).
A separately supplied return panel asserts its own observations and cannot
prove their original source. User expressions and external sorting are
uncontrolled. Review order can number an undefined last value first when
alone. Teach explicit finite filtering and the empty case, keep manual
selection of a completed benchmark and finite-only WF selection with its
existing fallback rules. A custom ordering on returned rows may pick a
stopped ID. Recheck that choice at every package boundary claiming eligibility.

## 4. Q2 · What should intentional investigation buy?

Keep [selection commit](../contracts.md#contract-promotion-commit) strict
and use [direct execution](../../../dev/spikes/performance_admissibility/investigate.R)
for v0.3.0. Select a unique original row, take params and feature_params
together, use the actual execution_seed (NULL only if known unseeded), a
fresh run ID and the trusted experiment. A seed is not the master seed.
Preserve snapshot verification, original strategy and dependencies, effective
features, opening, universe, clock, window, schedule, history, timing, costs,
risk, sizing, valuation and actions for a like-for-like attempt. Match the
metric context for reported statistics. Code reading run IDs can differ.
A saved definition is inspectable via [strategy extraction](../../../man/ledgr_run_strategy.Rd)
without trusting or executing it. No implied recovery of the original experiment.

Inspect fills, ledger, last valued equity, event and stop disclosures together.
Reconcile positions from opening and economic events. Later accepted actions
may survive a stop beyond the last mark. Do not imply a synthetic terminal
valuation. A strategy error repeated at pulse seed 160217730. A duplicate
grid refused before a run. Keep rollback, failure records and no new promise
of a partial ledger. A failed scorer may leave a valid run to read directly.

Changing policy deliberately produced DONE with cash 1004 from a source
stopped with 900 cash and exposure 104. Direct execution has no promotion
audit. Keep a research note with the original sweep, row, both settings,
seed, policy difference and new run ID. Compare the new run by its own
evidence and model. Never relabel the source. Existing ordinary promotion
still reuses candidate cost, risk and quantity, checks the effective pair,
defaults to same snapshot, honors the explicit override and records known
identity mismatches. Neither a changed assumption nor a warning proves
investigative intent.

| Alternative | Benefit and strongest cost |
|---|---|
| Strict plus direct run | No new API or stored claim. Manual assembly and missing automatic lineage are serious disadvantages in the failure workflow. |
| Two flags | Discoverable refusals but repeated consent, ambiguous combinations with allow_failed and two ways to get a selection wrong. |
| Purpose | If chosen, declare intent at execution and independently verify the source. A mutable extraction tag cannot authorize a write. Same verb would describe two kinds of audit. |
| Separate linked reproduction | Best later fit if lineage is essential. Take source plus selector directly, verify inputs and scope, permit explicit counterfactual differences. Requires durable intent, source and target evidence, identity comparison, failure and retry rules. |
| General promotion | Convenient replay of settings but makes accidental sorting a selection commit, changes historical meaning and risks a warning only after economic work. |

Do not reinterpret historical promotions as investigations. Any linked
variant must specify what happens when audit writing fails after successful
execution, preserve prior evidence on conflict and never promise exact
window replay without its clock and starting state. Reuse ledgr_run only.
No new execution path or general policy framework. Direct attempts pay for
one requested run. Flags or purpose still need the same independent checks.
A linked verb adds cold-path source resolution, evidence and retry work, with
no need to carry more state through the fold. None should change a selector.

## 5. Q3 · Which statistics and which inspection states?

Prefer withholding annualized return, volatility and Sharpe on explicit
false performance completeness across the two existing projection sites.
[Current contracts](../contracts.md#contract-persistence-run-discovery)
bind committed and test. Cut 11 preserved the other two sweep numbers.
Change that promise explicitly. Keep final equity, return, drawdown, closed
trade count, win rate, average trade and fraction of achieved valued closes
invested, when defined. Explain prefix and denominator. Share only the policy,
not formula changes. Keep genuine zero, missing and empty prefix distinct.
No added store read or per-pulse work. A scorer error prevents a usable score
even when the execution completed. Never assume every worker recorded a stop.

**Information lost** — The four-return 19.44 describes a real experienced path.
Without retention, neither that figure nor the full training path may be
recoverable. Retain qualified long histories where requested, allow deliberate
analysis and disclose that cost before the study. A labelled finite standard
score preserves information but travels without qualification in ordinary R.
Do not add parallel metrics, retain-all training paths or short-DONE rules.

At [Cut 58 comparison](https://github.com/blechturm/ledgr/blob/5fc88d0e9b4eb14fd246b790e0b4420ebb41dede/R/walk-forward-comparison.R#L91-L110)
after integration, preserve D4 full metric rows, refusal on broken links
or missing mandatory scores, and the criterion and fold context. Distinguish
no_test from missing_criterion, including views with both absences. For
recorded criteria consult existing scoring errors before assigning withheld.
Show failed scoring beside actual completion and stop. Unknown when evidence
cannot discriminate. Otherwise distinguish observed including zero, undefined
on a complete sample, incomplete observed prefix and policy-withheld rates.
No extra query. Update help, comparison, state witnesses and both live and
reopened summaries together. Keep WS119 base parity until that later change.

[Walk-forward controls](../../../dev/spikes/performance_admissibility/windows.R)
join settings by session and both fingerprints and use actual evaluation seed.
Direct replay requested 14 days versus 7. Prefer opening a linked incomplete
test where verified. Previous reuses settings, never its current partial
training score. A DONE selected previous test can qualify. None has no test.
A stopped test ends carry. No test replay on inspection or inference from grid
admission. Preserve [recovery](https://github.com/blechturm/ledgr/blob/52456ee419e33dd0a7c7c63fb78e1cf2432691fc/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md)
including original refusal, snapshot ID, prior session and fresh failure rules.

## 6. Q4 · What can travel without qualification?

For both returns and equity, prefer refusing a mixed default wide request
with excluded IDs and guidance
to pass completed IDs or inspect long returns. Refuse an empty eligible
population and explicit partial requests. A completed-only default with
exclusion disclosure is simpler but can silently change a denominator once
attributes disappear. Explicit opt-in alone still exports ambiguous partial
columns. Companion mappings or extra qualification rows complicate external
metrics and are easily detached. Preserve ragged completed output and stricter
panel alignment. Keep structural first missing return and status on long rows.

[Trade counterexample](../../../dev/spikes/performance_admissibility/trades.R):
the only win exported belonged to the stopped strategy. Prefer completed-only
default as documented, with exclusion disclosure. If retaining investigative
access, allow explicitly named stopped trades with status on every returned
trade, derived from the validated owner. Check completeness against actual
closed counts without rebuilding fills. Preserve unretained refusal and
typed zero trades. All mixed trades with status by default preserve information
but existing pooled analyses may ignore the added column. Strict completed-only
even by name is the smallest alternative, losing useful per-trade inspection.
No change to completed-only objective evidence or physical trade capture.

## 7. Q5 · What does persistence prove?

[Equal repeat](../../../dev/spikes/performance_admissibility/repeat.R)
conflicted when only a losing member's two rates changed. Identical selected
reproduction key and panel hash did not establish audit equality. A thin
view can also discard model qualifiers without changing today's audit.
Treat the audit as a compact source summary. Reopening it cannot prove all
admission inputs. Preserve unknown status as unknown in historical evidence.
Independent retrospective admission proof would require a separately
versioned audit expansion. Never backfill missing facts from a target.

Prefer a single coordinated current-store format transition for changed
durable rate meaning after Cut 58. Old stores refuse. Rebuild under the
[pre-CRAN rule](../rfc_cycle.md#pre-cran-compatibility-policy), no migrations.
Producer-only withholding leaves two meanings in current stores. Read-time
masking alters the apparent historical selection and can break retries.
A new metric-context hash alone would also change unrelated identities
without solving source audit provenance. Reject contradictory stale rates
at ingress including detached alternatives and persisted reads. Keep every
candidate and metric key. Preserve typed missingness and prior conflict
protections. No rewriting stored history or silent policy version inference.

Coordinate the concrete version map against integrated bindings before
implementation. Verify snapshot roots, configs, economic results, candidate
and session keys, metric context, draws, panel hashes, membership, ordered
members, unseeded and seeded cases separately. No promise of identity
neutrality. Explicitly document intended stored deltas and recreation cost.

## 8. Proposed sequence, unnumbered

1. After Cut 58 and Cuts 59–60 integrate, reproduce the documented bypass.
   Repair admission first, independent of rates, retention, recovery and
   any new investigative API. No historical qualification claim or new
   durable metric policy in that change. Verify no mutation on refusal.
2. Coordinate one format decision for producer, readers, persistence,
   inspection states, copied stores, equality and conflict controls. Keep
   stale-rate checks out of the first admission change. Verify affected
   public, by-ID, serial and parallel paths and legitimate zero and errors.
3. Review exports separately with objective and diagnostic controls.
   Retain WS12 teaching and WS13 integrated revalidation. Avoid a dependency
   on future linked reproduction. Keep the existing safe-retry then verified
   reopening sequence separate and able to proceed while policy is settled.
4. Each eventual implementation needs its own accepted packet sequence,
   independent close review, installed and full qualification. No allocation,
   contract edit, release gate, linked API or production change here.
