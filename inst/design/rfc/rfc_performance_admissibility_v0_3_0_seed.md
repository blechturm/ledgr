# Performance admissibility and candidate eligibility · seed v1

Role: record
Status: proposed
Authority: Non-binding Stage 2 by Codex, 2026-12-28. The maintainer
commissioned the full cycle and accepted the classification A finding.
No design or implementation accepted. [Current rules](../contracts.md#contract-promotion-selection-status) apply.

## 1. What does an action claim?

A researcher may care most about the 17 early stops in a thousand trials.
Being interesting enough to run again is independent of being a winner.
What can ledgr help them reproduce without attributing a selection or an
investment result that never occurred?

The [research input](../../../dev/spikes/performance_admissibility/probe_findings.md)
and [executable case](../../../dev/spikes/performance_admissibility/probe.R)
show a real authorization error. Selecting documented columns allows a
rejected row to be promoted. Its apparent Sharpe advantage is 19.44 vs 0.55.
Withholding the number leaves row-position promotion possible. Requiring
status leaves partial rates in ordinary R tables. Treat these independently.

Cut 60 at 37ec38dd descends from d0534fba and local registration d22beb29.
[Published planning](https://github.com/blechturm/ledgr/blob/95d0b4f456896c84f5ff0c0a78543b33ed7fc998/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-64)
forks at e2caaa78. Its revisions 59–60 put teaching and inspection in the
existing reviews, 61–63 keep advisory checks and design reconciliation there,
64 assigns separate fixed-cost investigations. No new gate. Local Cut 58
integration 5fc88d0e is in flight, not the tested product. Keep its parity
baseline intact. Recovery design 52456ee4 shares d22beb29, not implementation.

## 2. Four decisions

1. The fold records the achieved path, valuation assumptions, completion and
   stop. The evaluation may then fail to score. Preserve both facts.
2. The standard metric reader decides what can describe the requested horizon.
   The analyst may measure an explicitly chosen prefix from retained observations.
3. Only completed, successfully scored evidence can enter a comparable
   population. Eligibility is necessary, never sufficient for a particular
   statistic. A finite score alone never qualifies. Only registered rule
   types select. A user's R ordering is not a package eligibility check.
4. Materialization creates another economic execution. A committed selection
   additionally asserts where the selected inputs came from. A rerun may
   instead diagnose a stop or ask what a different policy would have done.

**Proposal to challenge.** Keep ordinary promotion strict. Permit a separate
deliberate investigation of an incomplete configuration through the existing
run operation now. Prefer an explicit source-linked operation later if users
need durable investigative lineage. Consider whether a narrower opt-in at
materialization earns its cost now. Never interpret deletion as consent.

## 3. Operation matrix proposed for v0.3.0

Cells are proposals. Inventory includes diagnostic records. Inspect reads
existing evidence only. Calculate concerns raw observations. Disclose concerns
standard output. Pick means ordinary candidate extraction. Diagnose means
diagnostic input access, not an ordinary selection. Replay and vary mean
a new direct run with independently adequate inputs. Promote means ordinary
selection commit. Rank includes review and filtering. Panel means complete
performance. Export distinguishes qualified long and unqualified wide.

| Evidence | Inventory | Inspect | Calculate | Disclose | Pick | Diagnose | Replay | Promote | Vary | Rank | Auto select | Panel | Export | WF reuse |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| DONE complete | yes | yes | raw | full | yes | yes | inputs | yes | inputs | yes | finite | aligned | both | verify |
| DONE frozen or assumed | flags | flags | raw | full + flags | yes | yes | inputs | yes | inputs | flags | finite | aligned | both | verify |
| INCOMPLETE | stop | prefix | prefix | limited | no | row | inputs | no | inputs | no | no | no | long | verified stop |
| FAILED execution | error | recorded | none | error | no | explicit | attempt | no | inputs | no | no | no | none | failure rules |
| Scoring failed with completion | both | recorded | independent run only | error | no | record | inputs | no | inputs | no | no | no | none | verify run separately |
| Missing completion | unknown | recorded | raw if present | unknown | no | row | inputs | no | inputs | no | no | no | no | refuse if required |
| Missing status | unknown | recorded | raw if present | unknown | no | row | inputs | no | inputs | no | no | no | no | refuse |
| Contradiction | flag | diagnose | no | invalid | no | inspect | no | no | no | no | no | no | no | refuse |
| No evaluation | fold only | metadata | no | absent | no | no | no | no | new study | no | no | no | none | no synthetic result |

Use the most restrictive applicable row. FAILED scoring can retain DONE or
INCOMPLETE completion. If scoring fails over a stopped run, keep INCOMPLETE
and its error together. Missing data can be legal in an inventory, never
a substitute for required store evidence. Direct execution from independently
provided settings creates no source claim. Unknown evidence cannot authorize
replay *as that evaluation*. No new recovery path or export of failed rows.

## 4. Who can admit a selection?

[Candidate evidence](../contracts.md#contract-promotion-candidate-evidence)
and [commit](../contracts.md#contract-promotion-commit) require deliberate
selection. [Help](../../../R/sweep.R) at 479–505 permits thinner tables.
At 541–567 absent status becomes NA. At 833–846 promotion rejects two
specific values. [Selected-row equality](../../../R/promotion-members.R)
at 14–33 legitimately checks three copies, which can agree on missing status.
Neither row provenance nor a reproduction key authenticates a terminal result.

Propose an exact selected-row requirement on both entry points. In addition
to existing identity, parameter and seed checks, require unique named fields,
scalar known status DONE, completion_evidence_available true, completion_status
DONE and complete_performance true. Challenge whether this minimum survives
joins and partial projections. Validate supplied stop, bounds, errors and
other completion evidence for consistency. Reject ambiguous and contradictory
evidence. Preserve classed incomplete and failed refusals. Allow diagnostic
FAILED extraction only by explicit request with actual FAILED status. Never
promote that object. Validate again at promotion before performing work.
Protect direct calls even if a field was changed since extraction.

Accept reordered, filtered, joined and detached rows when sufficient.
Require evidence for the selected member. Existing alternative-row input
checks and ordered audit remain. No eligibility inference from row numbers,
class, parent attributes, warnings, finite metrics or a researcher note.
Do not require the reader to recover an absent parent store. Coherent
fabrication across fields cannot be detected from ordinary detached values.
Decide the boundary between validation and authentication explicitly.
Use the same predicate before a classed view loses evidence in supported
review, filtering or panel operations. Do not rerun candidates.

## 5. Statistical admissibility

[Completion disclosure](../contracts.md#contract-persistence-run-discovery)
and [portability](rfc_snapshot_portability_v0_2_3_synthesis.md) bind
committed metrics and tests. [LDG-2716](../ledgr_v0_2_0_0_spec_packet/v0_2_0_0_tickets.md#ldg-2716---completion-aware-run-summary)
and LDG-3003 explain them. Cut 11 in the [register](../ledgr_v0_2_3_spec_packet/tickets.yml)
deliberately limited sweep changes to annualized return. Extending that
rule needs a decision. A complete but short window is a separate H026 question.

Prefer the same three missing doubles when complete_performance is explicitly
false. Keep final equity, return, drawdown, closed trade statistics and fraction
of achieved valued rows invested, when defined. Preserve zero. At each existing
metric projection apply one shared policy after calculation. See
[committed](../../../R/backtest-results.R) 427–447 and [sweep](../../../R/sweep.R)
1812–1855. Keep [formulas](../contracts.md#contract-result-standard-metrics)
and raw histories. No fold change, extra reads, broad scans or per-pulse work.

Strong counterargument: the partial Sharpe and volatility may be exactly
what a failure analyst wants. Labelled estimates on all surfaces would
preserve them. Existing R projections can discard labels and the sample ends
because of the candidate's behavior. Adding two parallel metric families or
relying on a print warning buys little over explicit long-return analysis.
Check the cost to users who did not retain histories.

Wide output currently drops status on the default route, yet naming the
same incomplete candidate refuses. Prefer completed-only default using
[panel population](../../../R/sweep-retention.R) 1107–1123, preserving
explicit refusals and the long reader. A boolean opt-in still loses status,
attributes can disappear, per-candidate qualifiers complicate external tools
and a companion mapping duplicates long evidence. Keep ragged completed
exports distinct from the [diagnostic gate](rfc_validation_toolkit_v0_1_9_x_synthesis.md)
and retain exclusion disclosure. Decide the empty population explicitly.

## 6. Reproduction alternatives

[Manual evidence](../../../dev/spikes/performance_admissibility/investigate.R)
shows rerunning the supplied experiment with both row parameter records and
execution seed (NULL if unseeded) recovers the purchase, ledger and stop.
Changing only terminal policy can turn the same source into a DONE run.
A strategy error also reproduced at the same pulse seed. A direct run has
no automatic link. A parameter pair and seed are insufficient to recover
the experiment, provider, original calendar, original opening or code.
Strategies reading run ID may behave differently. Error before candidate
execution can leave no execution seed or run. Failed scoring can leave a
valid linked run. Do not infer either from FAILED alone.

| Alternative | Research and misuse | Provenance, cost and fit |
|---|---|---|
| A. Strict promotion plus direct run | Deliberate new execution possible. Manual row extraction can mix records or use the wrong experiment. | No new storage or API. Weak discovery and no linked investigation audit. |
| B. Two allow flags | Easy to find, awkward repeat consent and interaction with allow_failed. Accidental automated reuse possible. | Both boundaries need proof. Must distinguish investigative records on disk. |
| C. Purpose | Express once at action, never trust mutable candidate intent. Can distinguish a counterfactual. | One existing verb with two meanings. Needs source status, purpose and independent admission on every retry. |
| D. Separate reproduce | Clear interactive operation from intact evidence. Risk of promising exact replay without sufficient context. | Best long-term linked evidence. Reuse run and audit machinery but new API, disclosure, persistence and recovery obligations. |
| E. General promotion | One simple action and the existing mismatch warning. Easy to turn an accidental sort into a committed selection. | Changes meaning of selection history. Needs explicit evidence and intent to remain unambiguous. |

In B–E source status cannot be supplied by a switch. A linked operation
would need source and target evidence, separate intent, selected position,
effective pair, seed and scope, assumptions and actual mismatches. Keep cost,
risk and quantity replay and default snapshot guard. Use distinct run IDs.
Warn on permitted differences, distinguish unrecorded assumptions and call
changed policy a counterfactual. The target's own evidence governs later
performance. Never upgrade the source. Never promise durable audit on failure.
A requires no new linkage. Its strongest objection is forcing hand assembly
precisely during debugging, with no machine-checkable source relationship.

## 7. Persistence, inspection and delivery

Producer-only changes leave old finite rates visible. Read-only masking can
silently rewrite the apparent selection view, including repetitions of a
promotion selected from a mixed table. Preserving both with a versioned
reader would violate the compatibility policy. Prefer a single current
store boundary for changed durable meaning, coordinated with the integrated
inspection format. Rebuild development stores. No migration. Compare this
cost against leaving historical facts explicitly recorded and qualifying
only new presentation. Never rewrite a historical promotion or backfill
missing status. Detached old rows also require a decision. Avoid claiming
identity neutrality. Compare context, sweep membership, panel hashes,
session IDs, candidate keys, seed rules, ordered member records and promotion
repeats under changed metrics. No proposed economic input changes.

[Inspection](rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test)
and [D4](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics)
require one row per registered metric and scope. No test gives no_test,
absent criterion missing_criterion, missing required rows refuse. Preserve
observed zero, undefined, incomplete, failed, withheld and unknown.
Consult scoring errors before attributing missing rates to withholding.
Never convert a missing selection score into the current train score.
[Scoring fault](../../../dev/spikes/performance_admissibility/scoring.R)
shows why status alone cannot decide. Change the local Cut 58 comparison
expectations only after integration and acceptance. Keep WS119 parity today.

Keep [fold semantics](../contracts.md#contract-execution-walk-forward-folds).
Diagnose a training stop by scores and the grid with both fingerprints.
An independent run is not an exact training replay. Inspect a selected
incomplete test via the linked run subject to verified opening. No substitute
test, later carry or promotion. Previous reuses settings, none tests nothing.
Keep [safe retry and reopening](https://github.com/blechturm/ledgr/blob/52456ee419e33dd0a7c7c63fb78e1cf2432691fc/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md)
independent. No automatic retries during inspection.

After Cut 58 and integration of Cuts 59–60, prioritize admission separately.
Then settle metric policy, format and inspection together. Review wide export
independently. Teach existing reruns in WS12. Defer linked materialization
unless it meets the freeze exception. Coordinate the pending safe-retry then
reopening sequence without depending on either for admission. Require separate
independent implementation verification and integrated parity. No allocation.
