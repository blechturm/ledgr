# Cut 64 proposal · one transition for performance and membership evidence

Role: record
Status: draft
Authority: For independent coverage and grouping review and maintainer
approval. Registration belongs to the release lead through tickets.yml.
No marker or implementation approved by this proposal.
[Independent coverage and grouping review](cut64-review.md).

## Decision and handoffs

Use [Q3 and Q5](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#4-standard-performance-and-inspection-q3)
and [membership MA2–4](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_maintainer_decisions.md).
Incorporate the [approved WS132 proposal with W1–11 applied](https://github.com/blechturm/ledgr/blob/4edf5de87/dev/audit/ws3_ws9/cut64_ws132.md)
and [independent review](https://github.com/blechturm/ledgr/blob/bdef987ce/dev/release/v0.3.0/cut69_ws132_review.md)
in full. LDG-3457 withdrawn. No membership redesign. One release boundary
prevents two rebuilds and avoids different meanings under one current
format. Neither workstream changes the other's proof.

Planning pin dc0d9b4a includes Q1, Cut 66 and Cut 67. [Revision 68](https://github.com/blechturm/ledgr/blob/166d4386/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-68)
changes campaign scope without changing the registered Cut 43 gates.
Before implementation
the lead names one later integrated base for both teams. Reconcile WS123,
Cuts 63, 68, 69 and 70 and the WS135 prints on that base. Preserve Cut 69
admission and hunk order in availability-provider-prepared.R. Land WS123
then Cut 70 before WS132 in derived-state.R. Cut 70 first on store files.
Retain its connection protections alongside WS132's byte-exact decoder SQL.
WS135 prints and WS132 read validation share availability-results.R.
WS126 needs no fold-loop edits. Cut 68's aligned handles and stored fold
order checks must survive score and recovery tests.

| Owner | Scope and dependencies | Independent verification |
| --- | --- | --- |
| WS126 · LDG-3448 | M1. Performance and strict admission on existing projections. Parallel with LDG-3458 on the same base. | Installed red and green including corruption, comparisons, promotion and identity controls. |
| WS132 · LDG-3458 | WS3/WS9. Capture, commit, reconstruction, recovery, DDL and codec under the reviewed proposal. | Separate implementation review and cost evidence. Supply expected catalogue delta and codec to M1. |
| WS126 · LDG-3449 | M1 after both implementation deltas. One combined marker, fixtures, integrated checks and reconciliation. | Separate WS126 Type 1 close across both tickets. Independent WS132 Type 1 close covers the integrated membership delta. |

Use disposable development stores only on partial branches. No intermediate
format for consumers. The [maintainer's 2026-12-29 decision](https://github.com/blechturm/ledgr/blob/028594ab2/dev/audit/m1/release-lead.md)
supersedes the order of steps 3 and 4 for the marker in
[WS132's handoff, Section 5](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md).
After registration and explicit go-aheads, obtain independent technical
review of both implementations. Combine both deltas on the common pin.
**WS126 applies the single candidate marker before timing.** Use the
joint candidate with codec 4, its typed bindings and the independently
reviewed catalogue delta. Create separate fresh stores for the two
timing arms. Confirm both constructors and fixtures. Keep the candidate
provisional. Freeze and final acceptance require passing all eight gates.

[The registry witness](https://github.com/blechturm/ledgr/blob/c7ca9a3c2/dev/audit/m1/cut64-registry.md)
shows why two arms at the same schema with incompatible codec markers
cannot share the registered lookup. Do not bypass the gate or promote
a partial build. On a miss stop finalization and return to the maintainer.
Record the measured commit. No second marker edit. Any subsequent R or
src change returns the applicability of the window to the maintainer.
Keep both reviews separate from the joint qualification. No duplicate
heavy run.

## LDG-3448 · what the researcher can compare

[Installed observations](https://github.com/blechturm/ledgr/blob/a30036f9/dev/audit/m1/handoff-63.md#inputs-to-the-next-proposals-outside-the-cut-63-decision)
on 65ac3a8d found a stopped training Sharpe of 19.437368 while the same
criterion in a stopped test was withheld. The complete candidate won.
Reproduce on the implementation base. Supersede Cut 11 LDG-3202 only for
partial sweep and training volatility and Sharpe. Preserve LDG-3003,
[formulas](../../../inst/design/contracts.md#contract-result-standard-metrics)
and the existing annualized return correction.

- One internal rate list and policy after calculation, at
  [ledgr_compute_metrics](../../../R/backtest-results.R#L437-L448) and
  [ledgr_sweep_run_candidate](../../../R/sweep.R#L1873-L1877). Use the
  recorded completion field already in hand. Explicit false withholds
  annualized_return, volatility and sharpe_ratio as NA_real_, including
  empty, short or constant incomplete prefixes. Keep the existing run
  attributes and reason "achieved window is shorter than requested".
  No inference from status alone, missing evidence, finite values or a
  successful subsequent run. Unknown never qualifies. No new public
  metrics, storage reads, mandatory histories or per-pulse work.
- Preserve final equity, total return, maximum drawdown, closed trade
  count, win rate, average trade and time in market where defined.
  Exposure divides invested valued timestamps by achieved valued
  timestamps. Preserve histories, genuine zeros, bounds, stop evidence,
  frozen and assumed-terminal disclosures. Preserve complete short samples.
- Training takes the corrected sweep values. Tests take committed values.
  Preserve [fold policy](../../../inst/design/contracts.md#contract-execution-walk-forward-folds),
  previous-selection provenance, no selection, carry, PARTIAL and
  [safe retry](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md).
  In walk-forward-comparison.R remove the window distinction for the two
  rates. Preserve Cut 58 precedence. Absent test is no_test. Missing
  criterion stays missing_criterion on a present evaluation. A recorded
  scoring fault on absent value is failed, even INCOMPLETE/INCOMPLETE.
  Preserve FAILED/DONE, lost worker completion and unusable final equity.
  Distinguish observed including zero, observed prefix (incomplete),
  undefined, withheld and unknown. Never excuse a missing required row
  as missing_score. Preserve existing labels and role, selection source,
  window, opening and valuation evidence through clipping and reopening.
- **Console boundary for WS136.** Metric names, withholding reason and
  committed print meanings are fixed as above. No new overview, full
  summary, focused completion, explanation, snapshot or pulse print
  layout or literal-line tests. Pin comparison values, states and counts
  and keep existing print controls. Update only obsolete training-state
  expectations with positive witnesses, including the anchored and rolling
  cases in test-walk-forward-fold-lifecycle.R. Cuts 63 and 65 likewise
  need none of those prints. WS136 owns overview counts, summary opening
  and focused completion after this integration.

### Refuse stale supplied values

Check values in existing grouped validations. An explicitly withheld rate
supplied as finite, infinite or NaN is not a typed missing value. Preserve
legitimate optional omission and distinctions elsewhere. Use exact field
names, types and row alignment before coercion, projection or hydration.
Reuse the existing classed refusals at the following boundaries.

1. Sweep storage candidate rows and open in sweep-persistence-schema.R
   and sweep-persistence.R, with ledgr_sweep_invalid_completion. Keep
   [Q1](../../../inst/design/contracts.md#contract-promotion-selection-status)
   checking every supplied member before completed-only projections.
   At extraction, including Q6, and independently at promotion and retry,
   reject stale selected or alternative values through the existing
   invalid-candidate path. Test edits before and after extraction.
2. Walk-forward split and full-key join in walk-forward.R and the
   read-session checks in walk-forward-inspection.R. Verify the existing
   D4 membership and link guarantees before interpreting metrics. Each
   evaluation in a full session has exactly one row per registered
   metric (nine today, plus separate trade count), including errors.
   Require full sets at production and whole-session read. Check the
   mapped values supplied to a projection join without demanding the
   full set there. Preserve [shuffled partial joins](../../../tests/testthat/test-native-selection.R#L520-L542)
   and nonfinite controls. No rows for an absent evaluation. Require ledgr_walk_forward_evidence_invalid for missing,
   duplicate, foreign or inconsistent rows on open, both by-ID readers and
   extraction. Keep the actual recorded errors and statuses.
3. [Compact promotion](../../../inst/design/contracts.md#contract-promotion-commit)
   ingress, stored members and reads, including Cut 67's scoped reader.
   [Paired records](https://github.com/blechturm/ledgr/blob/2138dcc0/dev/audit/m1/ws126-format.md)
   differed only in run_id, volatility and Sharpe with equal summary_binding.
   Check the actual metric columns, presence declarations and stored
   member status. An admitted stopped sweep alternative cannot carry a
   rate. Preserve legitimate missing fields. Never infer absent completion
   from the target or assign a completion to a failed member. Preserve
   conflict-before-mutation for invalid retries, exact audit equality
   except first timestamp, no backfill and existing audit-write failure
   handling. No extension of the compact audit.

No extra SQL, row-by-row candidate validation, model replay or second
metrics calculation for WS126. Use vector checks over the three fields
where membership is already checked. WS132 separately owns its production
checks and bounded capture.

## LDG-3458 · independent owner and cost

WS132 owns the mandatory member_digest pulse-header column, codec 3
to 4, accepted framing and vectors, actual ordered prefix at the strategy
boundary, commit-time proof, every reconstructing statement, R view
and recovery. Preserve held suffix proof and empty-list semantics.
No extra commit statement or proof outside a reconstructing statement.
Exercise fixed and changing universes, filtered, empty and stored-point
reads, cache reuse, byte-exact identity, stopped prefixes, rollback,
replacement and interrupted publication. Require the reviewed removal
controls including equal-width substitution. No digest work on a
discarded trace. No competing assignment of shared surfaces. Independent
WS132 review owns these witnesses on the combined candidate.

Use the [Cut 43 protocol](../../bench/timing/protocols/cut43-diagnostic-records-1/protocol.md#gates)
unchanged. The [same-build window](https://github.com/blechturm/ledgr/blob/4edf5de87/dev/audit/ws3_ws9/cut43_baseline/README.md)
at a4813f38 establishes variation only. For that calibration WS3/WS9
must reinstall a4813f3826ec36591aa4c90080b26240b98c0907 as the paired
timing base. Use the joint integrated Cut 64 candidate in the other arm.
The teams' shared implementation base serves a different purpose. Check
the exact timing commit, work by cell, frozen requests and row counts
against the calibration under [the existing checker](../../bench/v0_2_3_cut43_diagnostic_records/timing/gates.R#L258-L262).
Confirm equal sealed roots across separate format-compatible stores,
including the rebuilt dense store. A different timing base needs a
matching A/A agreed with the lead and maintainer before booking.
Measure validation and peak before
finalizing the implementation. Require checker-valid integrated evidence
on ten cells, eight pairs and all eight gates before freeze. Include
the 1.05 history limits. A miss or changed proof boundary returns to
the maintainer. Coordinate the exclusive window with the lead.

## LDG-3449 · current-format transition and integrated evidence

Under the [pre-CRAN rule](../../../inst/design/rfc_cycle.md#pre-cran-compatibility-policy)
and [store contract](../../../inst/design/contracts.md#contract-persistence-current-format),
WS126 applies the next integer experiment-store marker once on the
verified predecessor. No number allocated here. Confirm the concrete
map at coordinated review on the common base. Reconcile
R/experiment-store-schema.R, R/store-gate.R, WS132's codec declaration
and R/db-schema-current.R. Both changed integers already have keys.
The [accepted conditional rule](https://github.com/blechturm/ledgr/blob/166d4386/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md#L216-L224)
applies only if 136 remains the verified predecessor. Recheck all 46
typed bindings against the common base. The only expected changes are
experiment_store_schema_version and ledgr_diagnostic_codec_rule_version.
No new key. The [measured catalogue input](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md#1-column-and-catalogue-delta)
on b5f06b03 under DuckDB 2.0.0 and 2.0.1 adds just two rows to
run_diagnostic_pulses. Expect ordinal 6 member_digest VARCHAR NOT NULL without
default, then a CHECK using regexp_full_match(member_digest, '[0-9a-f]{64}').
Verify row ordering and any shifted fixture ordinals. WS132 supplies
the measured implementation delta on the common pin for independent
comparison. Preserve WS135 explanation prints. Prototype cost is
preparation evidence only.
Verify typed values, exact differences and refusal for missing, stale,
malformed or extra entries. No parallel fingerprint.

Proposed component map if the current inputs survive reconciliation:
keep saved sweep 10, promotion v6, metric context 1, session v4,
candidate v5 and reproduction/provenance v5. These identify unchanged
record layouts, context inputs and identity rules. The global format
boundary separates durable rate meanings on every entry. Metric context,
session and candidate constants also feed identity. An independent
semantic version change or an entry without format proof requires
review before proceeding. No migration, retrospective masking, reader
fallback or historical inference. Earlier embedded, attached, split and
copied stores must refuse with ledgr_store_rebuild_required. Rebuild each
side from admitted source. Confirm both constructors against the existing
two schema-current-golden CSVs amended from the reviewed catalogue
delta and [provenance](../../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md).
Do not generate expected rows from the implementation.

### Verification and decision to close

- Use [matched paths](../../spikes/performance_admissibility/probe.R),
  [errors](../../spikes/performance_admissibility/scoring.R) and
  [audit controls](../../spikes/performance_admissibility/repeat.R)
  with the documented Q1 substitutions. Adapt the alternative-rate
  witness to injecting stale values after the change. Use another
  legitimate supplied-field difference for the retry conflict. Preserve
  first timestamps and execution counts. Require failed admission before
  mutation. Keep the tests for insufficient evidence on ordinary views.
- Extend existing standard-metrics, completion, sweep retention and
  persistence, walk-forward lifecycle, promotion, diagnostic and
  current-format topics. Compare all four paths on empty, single, flat,
  varying and completed prefixes. Include stopped candidates with
  nonzero partial statistics, a genuine zero, corrected comparison
  counts, all-DONE ranking, finite selection, previous, no selection,
  PARTIAL, both scoring faults and strong D4 corruption controls. Test
  supplied stale rates through every affected public boundary, a
  nonselected alternative, compact member-only numeric damage and
  omission. Check damage in each workstream with the other intact.
- Compare live, saved, reopened, by-ID and closed-copy results, both
  clocks, serial and parallel, seeded and unseeded. Record intended
  column and value deltas. Compare factual and snapshot roots, configs,
  execution and recovery outcomes, parameter fingerprints and draws,
  candidate, sweep, session and test identities, metric contexts, panel
  hashes, population order and audit equality. Keep genuine seed
  variation distinct from identity drift. Exercise Cuts 59–60, WS122–125,
  Cut 67, aligned test handles and Cut 69 ties. Escalate unexplained
  movement. No interim correspondence claim for earlier builds.
- Amend [walk-forward](../../../inst/design/contracts.md#contract-execution-walk-forward-folds),
  [metric](../../../inst/design/contracts.md#contract-result-standard-metrics),
  [discovery](../../../inst/design/contracts.md#contract-persistence-run-discovery),
  selection, promotion and format rules, linked help and print-state
  explanations, plus WS132's named contract groups. Keep WS12's warning
  before execution about loss of unretained prefix statistics. No
  documentation redesign. Only the lead reconciles shared planning.
- Each owner supplies installed red/green controls, production refusals,
  affected topics and source correspondence. Independent Type 1 reviews
  cover the final joint pin. Coordinate one [full debug suite](../../../tests/README.md#running-the-suite),
  debug comparison, build, both package checks and applicable release gates
  through the lead. Require separate accepted closes. Return substantive
  design questions to Type 2. After integration the lead sequences Cut 65,
  WS136, revalidation and the identity record. No new gate or ticket.
