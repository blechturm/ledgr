# Cut 62 proposal · require evidence for candidate admission

Role: record
Status: draft
Authority: Proposal for maintainer approval. [Reserved](ws11b-handoff.md)
as WS124, LDG-3445–3446. Only tickets.yml can register the cut.

[Integration](integration.md) at `346216d7` contains Cut 58, schema 136,
and Cuts 59–60. This cut owns [Q1](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#2-positive-admission-at-both-boundaries-q1)
under the accepted operation matrix and Section 8. It can start in parallel
with WS122 after each cut's approval and registration. It requires neither
recovery changes nor metric withholding. Removing evidence must never
increase eligibility.

## LDG-3445 · validate supplied members and the choice twice

A five-column projection of a stopped candidate bypassed intact refusal
and produced a committed promotion with unknown source status. Withholding
its 19.44 Sharpe alone would leave positional selection open.

- At [candidate extraction](../../../R/sweep.R#L518-L597) and independently
  at [promotion](../../../R/sweep.R#L827-L898), including direct invocation
  and equal repeats, require the [typed completion block](../../../R/evaluation-completion.R#L32-L82)
  of 20 fields, known evaluation status and applicable error evidence on
  **every member** of the supplied ordered view. Require exact unique names,
  native types, shape and alignment before coercion, partial matching, name
  repair or projecting away columns. Reuse grouped consistency checks,
  including availability, requested and achieved bounds, valuation and
  execution times, stop details, affected IDs, exposure and assumptions.
  Preserve recorded absence on failure and unknown versus known-empty.
  Require error_class and error_msg with typed missing values on success and
  the recorded failure on error. Do not invent lost worker evidence.
- Only a score-error-free DONE evaluation with available DONE completion and
  true complete_performance can be the promotion-ready choice. Keep stopped
  and failed alternatives with valid evidence. Preserve classed refusals
  for incomplete and failed candidates, and explicit allow_failed diagnosis
  of valid FAILED sweep rows only. No diagnostic promotion. Keep ordinary
  selectors and defaults. Neither a score, label, parent, target outcome nor
  class supplies missing proof.
- Check candidate, selected row, position and view together. Preserve
  [pair and draw checks](../../../R/promotion-members.R#L14-L54), both seed
  rules, strategy identity, fingerprints, provenance, source binding and
  mismatch rules. Missing feature records still require independent proof
  of emptiness for every member. Keep sufficient full detached, filtered,
  joined and reordered views, recorded order, optional metric omission,
  lineage and its absence. Consistent fabrication cannot be authenticated.
- Refuse before registration, economic execution or audit mutation. Verify
  no rejected attempt invokes the strategy or changes any existing run or
  audit. Preserve valid equal repeats and original timestamp, unequal audit
  conflicts, no backfill and existing restart protections. Do not attempt
  retrospective admission proof from compact summaries.
- Include the necessary producer handoff for [the verified single-test
  row](../../../R/walk-forward-inspection.R#L286-L342) when activating the
  shared check. It immediately calls ordinary extraction. Carry the test's
  actual typed error fields without defaulting missing evidence to success.
  LDG-3446 verifies this boundary end to end. Avoid an intermediate state
  in which valid walk-forward extraction breaks.

## LDG-3446 · apply the same proof before population projection

Depends on LDG-3445. Reuse its member check before choosing a population
in [review](../../../R/sweep-review.R#L53-L84),
[objective filtering](../../../R/sweep-filter.R#L141-L170) and
[sweep panels](../../../R/sweep-retention.R#L413-L455), including explicit
candidate requests. Validate the supplied population before exclusions or
ranking. Preserve source-specific refusals. Keep DONE warnings visible and
eligible, including frozen or assumed-terminal valuations with their flags.
Preserve incomplete and failed issues. Only eligible observations contribute
to stable-region evidence while the original grid supplies context.
Preserve independent matrix panels, Cuts 59–60 ordered IDs and both source
checks, strict panel alignment and explicit foreign-sweep refusal.

Verify the selected walk-forward route on live and reopened sessions.
Require an explicit selected DONE fold, error-free DONE test and verified
linked DONE run. Preserve session, fold, role, selection and test links,
both fingerprints, test seed, previous source and missing selection score,
one-member order and rationale. Keep D4 metric rows and strict refusals for
broken links. Reject absent, failed or PARTIAL tests. A verified previous
test may qualify despite an unselectable current training score. Preserve
finite-only rule selection, none, carry and scoring-error precedence.
No rerun on inspection or new session write.

## Verification and release boundary

Use the [integration witnesses](integration.md) in disposable stores.
First reproduce the bypass with [probe.R](../../spikes/performance_admissibility/probe.R)
and the detached saved projection in [controls.R](../../spikes/performance_admissibility/controls.R).
Then require refusal at extraction and separately after mutating a valid
candidate prior to promotion, including repeat. Test selected and alternative
field loss, mistyped or duplicated authority, ambiguous names, inconsistent
bounds, stop, flags, status, error and row disagreement. Use meaningful public
cases rather than a cross product. Contrast [status suffixes and relabelling](../../spikes/performance_admissibility/views.R)
with harmless note suffixes, including failed diagnosis. Assert that review,
filter and singleton panel reject relabelling before a conclusion. Keep
seeded, unseeded, reordered and subset controls and both audit conflicts.

Extend existing candidate-evidence, promotion-commit-and-audit, selection,
panel, objective and fold lifecycle topics as applicable. Coordinate shared
test hunks with WS122. Preserve reader and persistence proofs. Fuse checks
with existing validation and masks. No new full traversal, per-candidate
loop, selection-view copy for checking, store dependency or hot-path work.
No change to execution, hashes, candidate or session identity, compact audit,
format, retention or calculated scores. Compare actual records, draw coordinates of
seeded candidates, objective and panel hashes, selection order and equal
promotion evidence. Resolve any unexpected durable delta before proceeding.

Consolidate [candidate evidence](../../../inst/design/contracts.md#contract-promotion-candidate-evidence),
[selection eligibility](../../../inst/design/contracts.md#contract-promotion-selection-status),
[commit](../../../inst/design/contracts.md#contract-promotion-commit),
affected result and fold rules, examples and help. Until Q6, select on the
intact ranked table. Transfer from a thin display only to the intended
ordered source. ID transfer to another population can change audit equality.
Use the [WS11b handoff](ws11b-handoff.md). No direct review method in this
cut. WS126 owns stale rate checks and the coordinated format transition.
WS127 owns export changes. Neither requires dropping today's evidence.

One independent Type 1 close after both tickets, before WS125 or another
cut depends on this proof. One claim spans all entry points. Run installed
red/green controls, affected topics, full debug suite, debug comparison,
production probes, installed identity, build, package checks and applicable
resource and verification gates. Keep the [test rules](../../../tests/README.md#running-the-suite).
Unresolved semantic or evidence choices require Type 2.
