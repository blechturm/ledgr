# Maintainer decisions on the campaign measurement decisions, revision 4 (2026-12-29)

Role: record. Release lead. The maintainer's message of 2026-12-29, about
21:45, verbatim. It is recorded against revision 4 of
`dev/audit/ws3_ws9/night/measurement_decisions.md` at `d04bbbb2` on
`audit/ws3-ws9-v0.3.0`. The independent checks that preceded it are in
`campaign_decisions_check.md`.

The question numbers of revision 4 are added in brackets by the release
lead. They are not part of the maintainer's text.

---

To the release coordinator and WS3/WS9

Thank you for the consolidated recommendation and the independent checks.

I accept the revised campaign proposal under the following dispositions.
Please record these against revision 4 of `measurement_decisions.md`.

## 1. The four individual decisions

**Memory baseline — approved as recommended.** [Q1]

Use `e9b46a70`, covering the Cut 57 correction and all subsequent changes
through the retained candidate. Preserve all five binding limits and
qualify the rebuilt baseline and controls. A second interval remains
conditional on an attribution need.

**Schur confirmation — approved with one clarification.** [Q2]

Retain the proposed initial record and conditional full repeat whenever an
initial comparison exceeds 1.00.

A regression is confirmed when the same comparison and clock show a
reproducible slowdown across both valid records that is distinguishable
from the demonstrated measurement variation.

Two marginal ratios above 1.00 within measurement noise are insufficient by
themselves to establish a confirmed regression. Return ambiguous cases to
me with the underlying observations and spread before disposition.

Retain all three comparisons, both clocks, identical economics and referral
of every confirmed regression for correction before release, including a
composed-only regression.

**Version-comparison protocol — approved as recommended, subject to the
independent protocol review.** [Q13]

Accept the proposed eight-cell comparison and exact three-cell A/A subset
covering `run_10x7200`, `book_12x90_cold` and `sweeps_12x90_n100`.

Retain all calibration reinstatement triggers.

The verified-opening protocol proceeds separately through qualification and
registration after correction and qualification of the attempt association.
All existing gates and attempt-integrity requirements stand.

**Direct driver — leave pending.** [Q12, second part]

Retain the current implementation. No direct-driver behavioural
investigation, timing or implementation change is authorized at this point.

Keep the conditional obligation visible and return it for disposition if
the integrated measurements establish a sufficiently material reason to
pursue it. Do not silently discharge or waive it.

## 2. Block of thirteen

I approve the thirteen recommended dispositions as a block, including all
associated evidence requirements in revision 4, with the following
clarifications.

- **Dispatch.** [Q4, Q16] Measure dispatch independently of start-up and
  staging. Obtain independent confirmation at both worker settings if the
  initial evidence is insufficient. Materiality remains my judgement. No new
  numerical threshold or dispatcher change is authorized.
- **Cut 56 digests.** [Q6b] Investigation and preparation are authorized.
  Actual replacement digests require my explicit approval after every
  differing field is explained. Preserve the historical oracle, independent
  arm validation, common useful-work check, unchanged economics, seeds and
  ordering, and both 1.000 bounds.
- **Cold reads.** [Q17] Staged booking is acceptable. Establish the complete
  applicable surface and scale inventory and its estimated cost before final
  schedule approval. The initial five cold summaries do not establish
  complete coverage. Preserve genuinely cold processes, separately
  attributable peaks and all required repetitions.
- **Verification clocks.** [Q15] Confirm the proposed whole durable book as
  the warm experiment workload. Use seven independent processes per tiny
  fixture with the proposed combined clocks, subject to rehearsal and
  disclosure of clock-order effects.
- **Worker parity.** [Q9] Retain complete same-input economic comparisons on
  both five-year grids. Untimed parity supplies no sequential timing
  reference or quantitative speedup claim.
- **Missing evidence.** [Q7] Any required figure that cannot be obtained
  returns to me with the relevant obligation, proposed remedy and price.
  Reporting its absence leaves the obligation outstanding.

The remaining recommendations are accepted as submitted, including the
historical signal comparison [Q5], snapshot-growth companion [Q6a], sampler
sequence and fallback [Q3, Q14], reconstruction evidence [Q11], overlap
assessment [Q8] and memory investigation requirements [Q10].

## 3. Revised campaign budget

Please proceed with campaign preparation and return one consolidated,
independently checked budget incorporating these decisions.

Include:

- Mandatory exclusive time by campaign block and night.
- Separate daytime qualification, profiling, parity and preparation work.
- Rehearsal-based estimates for the currently unpriced growth comparison,
  historical signal workload, cold-reader coverage and other outstanding
  runtime assumptions.
- Conditional reinstatements and fallback capacity, separately identified.
- Reconciliation against both the previously accepted minimum and the full
  campaign.
- A proposed two-night primary schedule with a third reserve night
  available.
- Separate accounting for ledgr-bench and PMwR, preserving compute-once and
  existing evidence-reuse decisions.
- The resulting effect on the expected freeze and publication dates.

Do not force the campaign into two nights at the expense of evidence
quality. Equally, avoid unnecessary repetitions, speculative instrumentation
and additional engineering where the accepted obligations can already be
discharged.

## 4. WS132

The reported real-store probe is encouraging. Proceed with the cache
tightening under the existing condition 3 and retain its dedicated witness.

Ensure the independent reviewer examines both the cache change and the
repaired index reuse, including invalidation when the relevant name lists
change.

The preparation readings establish no formal performance verdict. All
existing Cut 64 correctness and performance gates remain binding.

## 5. Authority and sequencing

Keep WS132 and the joint Cut 64 candidate on their existing priority.
Continue parity reconciliation and campaign preparation alongside them
where dependencies permit.

The existing governance process, agent responsibilities, independent review
requirements, qualification gates, measurement-integrity rules,
reinstatement triggers and v0.3.0 scope freeze remain unchanged.

This authorizes preparation under the above decisions. It does not
authorize formal timing, automatic retries, additional product scope or an
optimization cut.

I will review the revised budget before approving the execution schedule.
Each overnight run still requires my separate go-ahead.

Max

---

## Release lead's notes

- **Q12, first part** (owners and commands for the snapshot rebuild and the
  allocation counts) is in the block: the campaign owner qualifies the
  commands by day.
- **Rehearsals** needed for the budget are preparation. They are not formal
  timing, carry no verdict and run under the machine queue rule. A
  rehearsal that needs the machine alone is booked with the release lead.
- **Owed to the maintainer:** the independent protocol review (release lead
  commissions it); the consolidated, independently checked budget with the
  eight items of section 3 (campaign owner drafts, release lead has it
  checked and adds the bench and PMwR accounting and the date effect).
