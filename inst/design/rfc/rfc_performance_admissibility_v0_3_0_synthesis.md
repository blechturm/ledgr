# Performance admissibility and candidate eligibility

Role: record
Status: accepted
Authority: Binding for the stated pending scope. Current contracts govern shipped behavior.

**Accepted 2026-12-28, implementation pending.** The maintainer accepted
the [synthesis at abe45d0d](https://github.com/blechturm/ledgr/blob/abe45d0d098f888815552aa607f3ed551e0ae87a/inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md)
and [independent Type 1 verification](rfc_performance_admissibility_v0_3_0_final_review.md)
including all three resolved findings. The [RFC pipeline](README.md#performance-admissibility)
routes the pending obligations. The investigation in Section 10 is a
v0.3.1 design spike only.

Stage 7, independent decision synthesis, 2026-12-28. [Q1-Q6](rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
settle the product choices. This synthesis specifies pending work only. The
[contracts](../contracts.md#contract-promotion-selection-status) govern shipped behavior.
Acceptance authorizes no cut or implementation.

**Stage 8 revision 1, 2026-12-28.** Clarified join evidence, eligibility
across the full ranking, warned candidates and scoring faults in Sections
2-4 and their verification in Section 8.

**Planning refresh, 2026-12-28.** Section 8 incorporates Revision 65 and
the WS11b and WS12 amendments. Q1-Q6 and the v0.3.1 referral stand.

## 1. What can the researcher claim?

Count every attempt when asking how often a strategy stops. Use the actual
valued observations when measuring a loss. Restrict a comparison over the
requested window to qualified completions. Preserve the exact comparison
population when committing a choice. A new experiment answers its own question.

The [Cut 60 investigation](../../../dev/spikes/performance_admissibility/probe_findings.md)
at `37ec38dd` separates two defects. B gained 0.4% over five closes before a
delisting refusal. Its four returns gave Sharpe 19.44 against A's full 0.55.
The intact review and training rules excluded B. A projection
meeting the documented minimum dropped status. Extraction and promotion
then succeeded, even from a reopened sweep. Withholding that
ratio still leaves a positional bypass. Repair admission independently.

The [first seed](rfc_performance_admissibility_v0_3_0_seed.md),
[challenge](rfc_performance_admissibility_v0_3_0_response.md) and
[disposition](rfc_performance_admissibility_v0_3_0_response_review.md) lead
to the [revised seed](rfc_performance_admissibility_v0_3_0_seed_v2.md)
with the following boundaries. Apply them to evidence actually recorded.

| Evidence | Inspection and research | Authorized choice |
|---|---|---|
| Error-free DONE evaluation, available DONE completion, complete performance | Standard metrics where defined. Show frozen or assumed marks under the declared model. | Rank, evaluate objectives, explicitly extract and promote. Automatic training also requires a finite criterion. Complete panels have additional gates. |
| Scored INCOMPLETE | Keep stop, affected IDs, achieved facts and retained prefix. Inspect the row directly. | Issue only. No ordinary or diagnostic candidate, ranking, objective, complete comparison or promotion. |
| FAILED without completion | Preserve the error and legal unknowns. No implied path or failure phase. | Only explicit failed sweep diagnosis. |
| Scoring error with completion | Keep execution and error together. Read a valid linked run independently. | No scored choice. Only an actual FAILED sweep row admits failed diagnosis. |
| Missing required, ambiguous or contradictory evidence | Diagnose where inventory permits. Strict reads refuse damage. | None. |
| No evaluation | Grid or fold metadata only. | No synthetic score, test or candidate. |

Disclose attempted, done, incomplete and failed counts alongside usable
sample sizes. A shorter common interval can describe observed paths. Choosing
it after seeing stops supplies no held-out validation. Never fill an
unobserved tail with cash, zero returns or an assumed liquidation.

## 2. Positive admission at both boundaries (Q1)

Narrow the [documented minimum](../../../man/ledgr_candidate.Rd). Require
every member of the supplied ordered view, including alternatives, to carry
known evaluation `status`, the existing [20 completion fields](../../../R/evaluation-completion.R#L32-L82)
and applicable error evidence. Require exact unique field names, native
types and aligned lengths before coercion. Validate availability, terminal
agreement, requested and achieved bounds, valuation and execution times,
stops, affected IDs and exposure, assumptions and flags together. Allow
absent completion on failure and unknown versus known-empty evidence.
Require sweep `error_class` and `error_msg`, typed missing on success and
carrying the recorded error on failure. Carry
the verified test error fields through [walk-forward extraction](../../../R/walk-forward-inspection.R#L282-L336)
for the same check. A missing statistic alone proves no error.

At ordinary [extraction](../../../R/sweep.R#L518-L597) and independently at
[promotion](../../../R/sweep.R#L827-L898), including repeats, require the
chosen member to show DONE status, available DONE completion,
`complete_performance = TRUE` and no scoring error. Check agreement of the
candidate, its row and the member at `selected_position`. Refuse before
registration, economic execution or audit mutation. Preserve classed
incomplete and failed refusals. Only `allow_failed = TRUE` on a valid FAILED
sweep row permits diagnostic extraction. It cannot authorize promotion.

Preserve [all member checks](../../../R/promotion-members.R#L14-L54) on
parameter pairs, fingerprints, provenance, strategy identity and draw
coordinates, including both seed rules. Omit feature records only with proof
of emptiness for every member. Keep sufficient detached, filtered, joined
and reordered tables. Refuse joins that lose or obscure required evidence.
The [join probe](../../../dev/spikes/performance_admissibility/views.R)
lost exact `status` through suffixing. Suffixes on unrelated annotations
such as `note.x` and `note.y` leave eligibility and failed diagnosis intact.
The first seed's four checks would let removal of a
conflicting stop or bound improve eligibility. A class, label, parent attribute or
reproduction key proves no outcome. Validation cannot authenticate a
coherently substituted detached record.

Apply the same terminal checks before projecting sweep populations for
review, [objectives](../contracts.md#contract-result-business-objectives) and
[panels](../contracts.md#contract-result-return-panels). Keep valid issues
visible, including warnings on DONE. Stable regions use the original grid
for context and eligible observations for evidence. Preserve independent
panel matching and diagnostic rules. A separately supplied return matrix
establishes only its own observations. Fuse grouped checks with existing
validation and masks. No extra full traversal, per-candidate loop, full-view
copy for checking, parent lookup or execution on read.

## 3. Choose within the review (Q6)

The [focused challenge](rfc_performance_admissibility_v0_3_0_q6_response.md)
and [disposition](rfc_performance_admissibility_v0_3_0_q6_response_review.md)
establish why this clears the [scope freeze](../ledgr_roadmap.md#scope-freeze).
Explicit ranked-table extraction already works. But transferring an ID to
the original sweep [changed position 2 to 1](../../../dev/spikes/performance_admissibility/review.R)
with the same reproduction key and correctly caused `ledgr_selection_conflict`.
Preserving the reviewed population justifies one S3 method.

- Require `ledgr_candidate(review, which)` with one positive whole position
  in the full ranked order or one exact nonempty ID matching exactly once
  there. Require it even for a singleton. Refuse empty rankings, invalid or
  ambiguous choices, unused arguments, selection through `$issues` and IDs
  found only there. No `allow_failed` route through a review. A warned DONE
  candidate can appear in [both tables](../../../R/sweep-review.R#L146-L155)
  and remains selectable through `$ranked`. The limit `n` affects display
  alone. With one shown and three ranked, `ledgr_candidate(review, 2L)`
  selects the second ranked member.
- Validate the unique review components, shapes, counts, positive preview
  limit and sequential integer ranks. Every ranked member must qualify as
  eligible DONE under Q1, including those beyond the preview. Only an
  ordinary selection view may retain valid stopped or failed alternatives.
  Require the preview to cover the first `min(n, nrow(ranked))` rows in order.
  Refuse stale keys, inconsistent fields or disagreement on shared native
  evidence including status, flags and scores. Compare like fields only.
  Transformed settings text and counts cannot prove inputs. Preview checks
  scale with rows shown. Rebuild stale reviews from the intended population.
- Use the ordinary extraction path once on the intact `ranked` table.
  Require exact candidate and promotion-audit equivalence to explicit
  `ledgr_candidate(review$ranked, which)`, including ordered alternatives,
  position, original row where present, parameters, draw, and [lineage or
  its absence](../contracts.md#contract-result-fills-and-sweep-restoration).
  Preserve caller RNG. Keep `top` presentation-only, ordinary table defaults,
  original-table diagnosis, filter refusal and explicit fold semantics.
- Keep ties and missing-last ordering. A completed cash benchmark with
  undefined Sharpe can be chosen explicitly. Position certifies no winner.
  An all-missing key and a finite tie produced identical reviews. Never
  parse or rerun `rank_by`, infer its values or add ranking evidence.
  For optimization, screen a chosen numeric criterion for finite values,
  handle an empty result and review that population deliberately.

## 4. Standard performance and inspection (Q3)

Share one policy at the existing [committed](../../../R/backtest-results.R#L427-L447)
and [sweep](../../../R/sweep.R#L1812-L1855) projections after calculation.
When `complete_performance` is explicitly false, withhold
`annualized_return`, `volatility` and `sharpe_ratio` as `NA_real_` across
run, sweep, training and held-out results, even for an empty or short prefix.
Keep the committed withholding metadata. Unknown completeness cannot trigger
suppression or authorize selection. Preserve existing reader rules for
legitimately absent evidence. No extra reads or fold work.

This extends [Cut 12 LDG-3003](../ledgr_v0_2_2_spec_packet/tickets.yml#L1780-L1789)
and the [run and test rule](../contracts.md#contract-persistence-run-discovery).
Supersede [Cut 11 LDG-3202 parity](../ledgr_v0_2_3_spec_packet/tickets.yml#L16397-L16427)
only where sweep and training retained partial volatility and Sharpe. Keep
the annualized return correction. Preserve [formulas](../contracts.md#contract-result-standard-metrics)
and achieved final equity, total return, maximum drawdown, closed trade count,
win rate, average trade and `time_in_market` where defined. The latter counts
invested equity timestamps over achieved valued timestamps (4/5 for B).
Preserve zero, bounds, stop, valuation flags, retained equity and returns.
A short completed sample retains its current rules.

For [inspection Section 3.5](rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test)
apply [D4](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d4-complete-walk-forward-metrics)
before interpretation. Every recorded evaluation owes one row per registered
metric at its full key, even on failure (currently [nine metrics and a
separate trade count](../../../R/walk-forward.R#L1028-L1057)). Check links
independently first. Missing, duplicate, foreign or inconsistent metric rows
raise `ledgr_walk_forward_evidence_invalid` on open, both by-ID readers and
extraction. An absent evaluation has no metric rows. Preserve role, criterion, bounds, opening, flags and states through
filtering and truncation, live and reopened.

1. Report `no_test` where no test exists. Preserve a missing session
   criterion independently and report `missing_criterion` on present
   evaluations lacking it. Never substitute another metric.
2. With a criterion, consult recorded errors before suppression. A
   [scoring fault](../../../dev/spikes/performance_admissibility/scoring.R)
   recorded `metric_fault` with evaluation/completion pairs FAILED/DONE
   and INCOMPLETE/INCOMPLETE. The stopped test kept a [PARTIAL fold](../../../R/walk-forward.R#L782-L832).
   Its status alone cannot distinguish failed scoring from withholding.
   Report failure beside completion, including an error for unusable final
   equity. Preserve the
   actual run and evaluation statuses. A worker can lose completion on
   failure. No obligation to recover unrecorded state.
3. Separate observed values including zero, observed prefix values,
   undefined results, policy-withheld rates on successfully scored incomplete
   evidence and genuine unknowns. Keep uncertainty when evidence cannot
   distinguish causes. Revise the [Cut 58 classifier](https://github.com/blechturm/ledgr/blob/9088bbf45931ec468cb2c6054f68303cb1f0d310/R/walk-forward-comparison.R#L91-L110)
   after integration. Today that source lacks error input and distinguishes
   windows for the two rates. Keep WS119 parity until the coordinated change.

Labelled prefix rates can lose their labels in projections. Withholding
sacrifices two real calculations when paths were not retained, especially
in training. Explain this before execution. No parallel metric family or
mandatory training history.

## 5. Retained observations (Q4a-b)

Validate requested membership against the supplied view before using
[retained rows](../../../R/sweep-retention.R#L994-L1123). Check ownership by
sweep, candidate and original row. Refuse ambiguous, contradictory or
missing required evidence. Preserve unretained refusals. A failed
evaluation supplies no scored export. Check [saved ownership](../../../R/sweep-persistence.R#L433-L487)
before a join can hide orphan rows.

- **Long returns.** Preserve DONE and INCOMPLETE histories, recorded status
  on every row and the structural first missing return. Remove implicit
  DONE. Distinguish an empty achieved prefix from missing retained data.
- **Wide returns and equity.** Refuse a mixed default, no eligible population
  or any explicit ineligible ID. Name excluded IDs and direct callers to
  pass completed IDs or use qualified long histories. Silent omission
  changes the denominator. Preserve reversible column encoding, order and
  legitimate ragged completed series with missing observations. Complete
  panels still require alignment after first-row handling and explicit
  exclusion reporting.
- **Closed trades.** Return only completed owners by default and explicitly
  disclose excluded IDs, including when none qualify. Allow named incomplete
  owners for investigation. Qualify every trade with validated owner status.
  Check sequence and counts against recorded closed trades, preserving
  typed zero trades and refusing missing evidence. Keep minimal capture
  and storage, with no reconstruction from fills. The [only win](../../../dev/spikes/performance_admissibility/trades.R)
  belonged to the stopped strategy. A mixed default with a status column
  still lets pooled analyses count that win. Keep objectives completed-only.

## 6. Durable selection and retries (Q5)

Preserve [promotion](../contracts.md#contract-promotion-commit) through
`ledgr_run()`. Require the verified source snapshot hash match by default,
retain the explicit override and admit the effective pair against the
supplied experiment. Use its strategy, dependencies, features, schedule,
opening and calendar with candidate settings, execution seed, cost and
risk plans and quantity steps. Keep identity differences and unknowns
visible and warn on known differences. Target performance follows its own
evidence. Even a DONE target cannot qualify its source.

Keep the [compact ordered audit](../../../R/promotion-context.R#L226-L249).
It records the choice, supplied metric fields and summaries, without proof
of every admission input or ranking rationale. Save the source for detail.
Require the whole audit to agree except timestamp on repeat, recheck
completion and preserve the first record. [Changing only a losing member's
rates](../../../dev/spikes/performance_admissibility/repeat.R) produced a
conflict despite equal selected key and panel hash. Preserve conflict before
mutation for different audits or committed results lacking one, including
completion under FAILED or RUNNING. Only a genuinely unfinished unaudited
attempt can earn its first audit on successful admitted restart. Warn and
return the committed run on audit-write failure. Never backfill.

After Cut 58 integration, coordinate **one** [current-format transition](../contracts.md#contract-persistence-current-format)
for changed durable meaning across saved sweeps, evaluation scores and
promotion members. Bump the integrated format and canonical fingerprint.
Refuse old stores with `ledgr_store_rebuild_required` and recreate under the
[pre-CRAN rule](../rfc_cycle.md#pre-cran-compatibility-policy).
Producer-only changes leave two meanings. Masking on read rewrites the
apparent selection. A context hash alone cannot repair audit evidence.
No migration, inferred version or reinterpretation. Validate current values
on write and strict read against available evidence. Reject supplied stale
partial rates, including on detached alternatives and audit ingress, once
the policy changes. Preserve optional metric omission on detached views and
native missing, NaN and infinite distinctions where permitted. Never infer
discarded qualifiers from an audit or target.

## 7. Walk-forward and deliberate investigation (Q2)

Keep [fold lifecycle](../contracts.md#contract-execution-walk-forward-folds).
Only eligible finite training criteria enter rule selection. Retain
`fail`, `none` (no test, carry received opening) and `previous` (reuse both
settings matched by fingerprints, current calendar and test seed). Preserve
the current train observation separately from the missing previous-selection
score and identify the source fold. A verified DONE selected test can qualify
even then. Require an explicit DONE selected fold, error-free DONE test and
verified linked DONE run for extraction. Keep the one-member test view,
fold sequence, seed, keys, criterion and rationale rules. Verify selected
train, test and run agreement by session, fold, selected train key, test role,
linked run ID and both parameter fingerprints, even for recorded tests on
failed folds. Keys across windows need not coincide. A failed invocation
can leave training only.
An incomplete test retains its prefix, marks PARTIAL and ends carry.
No substitute test or evaluation during inspection.

Preserve the separate [safe retry then verified reopening](https://github.com/blechturm/ledgr/blob/52456ee419e33dd0a7c7c63fb78e1cf2432691fc/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md)
sequence. On execution retry, admit existing terminal tests before replacing
a session. Propagate lookup or open refusal unchanged, release handles,
preserve all prior tables and never rerun a refused test. Equal content
cannot alias a different snapshot ID. Allow rescoring after admission.
Preserve fresh failure, restart and atomic rollback rules. Read incomplete
runs only where source, clock, completion, stop and prefix verification
permit. Support on both clocks remains pending that work.

**Investigate today.** Inspect stop and valuation evidence, ledger, fills
and actions where available. Reconcile from opening through accepted events,
including effects beyond the last mark. [Manual investigation](../../../dev/spikes/performance_admissibility/investigate.R)
found cash 900 and exposure 104 before unsupported settlement. Changing
terminal policy gave DONE with cash 1004. The latter is a counterfactual.
A strategy error also recurred at the same pulse seed. A refusal before
execution may leave neither run nor draw. No partial ledger is promised.

For a new attempt use a fresh run ID and trusted experiment with both
parameter records from one unambiguous row and its actual execution seed
(`NULL` only for known unseeded execution). Match verified snapshot, universe,
strategy code and dependencies, effective features and pre-window history,
clock, schedule, execution and scoring bounds, opening and carry, timing,
costs, risk, sizing, valuation and action policies, and reporting context.
A master seed cannot replace an execution seed. Inspect saved code without
executing it. Code sensitive to run ID can change the result. For training, locate settings by session and both full fingerprints
in the grid. [The direct run](../../../dev/spikes/performance_admissibility/windows.R)
matched the prefix but requested January 14 instead of January 7.
Prefer the verified linked test where available.

Direct runs require manual assembly and provide no automatic selection
lineage. Record source, settings, seed, differences and new ID separately.
Flags, a mutable purpose or general promotion would blur the selection
claim and require distinct audit and retry semantics. Keep them out.

## 8. Independently reviewable obligations for v0.3.0

Before cutting, reconcile integrated Cut 58 with Cuts 59-60 and
[Revision 65](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65).
Cut 58 observations here are source-only. Retain its parity evidence.
The historical probes establish failure cases, never an integrated pass.
M1 owns Q6 separately after Q1. Keep the scope freeze and existing reviews.
The workflow audit authorizes no additional accessor or cut.

| Review separately | Required evidence |
|---|---|
| Q1 admission independent of rates and recovery | Reproduce the projection and status join. Preserve eligibility and failed diagnosis when only annotations gain suffixes. Remove, mistype or contradict selected and alternative evidence before extraction and after it, including repeat. Show no registration, strategy call or audit change. Preserve eligible frozen, assumed, detached and diagnostic controls and all draw guards. |
| Q6 after Q1 | Compare exact candidates and audits by both selectors on live, reopened and plain reviews. Beyond the preview, select a warned DONE member appearing in both tables and reject a ranking containing any stopped or failed alternative. Exercise ties, missing keys, singleton, empty, issue-only and ambiguous IDs, stale preview and original-grid conflict. Ranking runs once at construction. |
| Q3 and Q5 together | Compare all four projections on empty, short, flat, variable and stopped paths. Inject scoring faults over both DONE and INCOMPLETE completions. Verify D4, previous, none, PARTIAL and strict refusals. Check old-store refusal and stale rates. Compare snapshot roots, configs, economics, candidate and session identities, metric contexts, fingerprints, draws, panel hashes, membership, order and equal and conflicting promotion repeats. Record intended stored deltas and explain any identity movement. |
| Q4 exports | Reproduce mixed wide and trade cases live and reopened. Check named access, all excluded, empty, zero, ragged, missing retention and wrong owner. Preserve objective and diagnostic exclusions. |
| [WS11b public workflow audit](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#public-workflow-audit) | Follow the six tasks beyond display on the integrated API. Can researchers use documented fields, joins and ordinary R without understanding internal records or guessing ownership? Use Q6 as a reference case. Check what a plot omits, which ordered population the audit preserves and how to follow a fold to its test and close owned resources. Record working calls, gaps and consequences in the existing review and pass verified examples to WS12. |
| [WS12 teaching under R2](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/rfc/rfc_documentation_roles_v0_2_3_synthesis.md#public-workflow-teaching) | Teach retention and loss before execution, filtering and arranging with evidence, and thin plots beside the full source. Once delivered, show `review \|> ledgr_candidate(1)` and selection by unique ID on the review. Explain why transferring the ID back to the sweep can change the audit, why display size leaves the full ranking selectable and why first place can have undefined Sharpe. Distinguish withheld from undefined, qualified prefixes and trades, diagnosis from promotion and limits of direct attempts. Check visible examples on the frozen API, reopened identities and outcomes where supported, and the existing cold read. Reconcile the [issue hint](https://github.com/blechturm/ledgr/blob/9088bbf45931ec468cb2c6054f68303cb1f0d310/R/sweep-review.R#L179-L189), help and release disclosures. |
| Integrated verification | Independently repeat on the integrated candidate under existing reviews, including installed production probes, debug suite and package checks. Cover seeded and unseeded, serial and parallel, saved, reopened, by-ID and verified closed-copy workflows and recovery interactions. No new gate. |

## 9. Open questions promoted to spec-cut

Set the concrete version map and reader bindings against the integrated
format, including any durable effect of carrying test error fields. Choose
the grouped validation sites, classed messages and trade exclusion
disclosure. Reconcile comparison state labels and preview checks with
integrated representations. Name affected contract groups, help and evidence
deltas at implementation. No authority to relax the decisions above.

## 10. Future obligations recorded

At routing refer a bounded [design spike](../spike_protocol.md) to v0.3.1
on provenance-linked investigation. Distinguish exact reproduction,
diagnostic re-execution and deliberately changed assumptions. Examine
source sufficiency, durable purpose and differences, failure after execution
and retry without upgrading source eligibility. The referral approves no
public operation, name, representation or implementation.
