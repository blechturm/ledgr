# Maintainer instruction: separate v0.3.0 qualification from optimization research (2026-12-30)

Role: record. Release lead. The maintainer's message of 2026-12-30, received
about 13:32, verbatim. It approves a direction and asks for one consolidated
amendment with the campaign budget. Until he accepts that amendment,
existing obligations remain in force.

---

I have reviewed the remaining campaign measurement obligations, the
instrumentation requirements emerging from the preparation sessions and the
existing Horizon entries.

I want to separate the qualification of ledgr v0.3.0 from detailed
investigations into future optimization opportunities.

I approve the direction of deferring detailed optimization investigations
to Horizon, subject to one consolidated amendment for my acceptance
alongside tomorrow's campaign budget.

Preserve all substantive qualification requirements, the existing
governance process and the scope freeze.

## 1. Governing principle

For v0.3.0, the performance campaign must establish:

* Economic correctness and parity.
* Performance against v0.2.2 on equivalent workloads.
* The existence, magnitude and researcher impact of material regressions.
* A credible explanation and explicit disposition of material costs.
* Resource consumption and practical worker guidance.
* Correctness and usability of inspection, reconstruction and persistence.
* Compliance with all binding performance and resource gates.

Detailed internal attribution should remain a release requirement where
necessary to establish one of these conclusions.

Investigations whose principal purpose is to quantify potential future
optimization savings, compare alternative architectures or demonstrate the
safety of changes we are not proposing should generally be deferred.

## 2. Short-book attribution

Retain:

* The complete matched v0.2.2 comparison, including the accepted cold and
  warm workloads.
* Early versus late books and the fresh-store reset at book 51.
* Flat and ordinary price controls.
* Exact economic agreement.
* Storage growth, evidence volume and existing operation counts.
* Representative phase profiles and credible attribution of the difference
  between versions.
* Researcher impact and explicit disposition under rule 16.

Propose deferring where additional dedicated instrumentation would
otherwise be required:

* Exclusive timing of every internal phase.
* Transaction-only and checkpoint-only costs.
* Exact CPU-side registration, diagnostic, certification and
  fingerprinting invocation counts.
* Individual feature-record construction and append costs.
* Repeated package-version lookup costs.
* Exhaustive interruption experiments immediately before and after every
  internal commit boundary.

The last item is particularly relevant when proposing to remove or
consolidate repeated operations. No such change is proposed for this
release.

Preserve all existing durability, interruption, recovery, retry and refusal
requirements. Do not characterize an operation as safely avoidable without
the evidence required to establish that conclusion.

Route the deferred questions primarily to H007.

## 3. Sweep and fold attribution

Retain:

* The accepted synthetic and private grids.
* Economic, seed, ordering and worker parity.
* The Cut 56 assembly recheck and approved result expectations.
* The matched residual fold-time investigation.
* Representative one-worker profiles.
* Fixed per-candidate versus per-pulse and diagnostic costs at a resolution
  sufficient to identify material regressions.

Investigate reuse of the existing `t_engine`, `t_results` and related
telemetry before proposing additional instrumentation. In particular,
`t_engine` already surrounds `ledgr_execute_fold()` on both historical
builds involved in the residual fold investigation and the integrated
build.

Propose deferring:

* Exhaustive exclusive P1–P5 timing.
* Exact internal context construction and strategy-call attribution.
* Individual diagnostic initialization, writing and materialization costs.
* Detailed attribution of shareable versus book-dependent computation
  beyond what the existing evidence supports.

Retain the distinction between overlapping samples, measured elapsed time
and realizable savings. An overall sweep improvement alone does not
discharge the residual fold investigation.

Route the deferred questions to H117, H126 and H127 as applicable.

## 4. Worker startup, dispatch and transport

Retain:

* End-to-end worker scaling on the accepted workloads.
* All five H1 limits and the registered observer requirements.
* Parent and concurrent-worker memory evidence.
* Two-worker overlap and peak assessment.
* Staged-copy measurement and its existing referral rule.
* Worker parity, RNG equivalence and supported worker guidance.
* Sampler neutrality, compatibility and the existing fallback requirements.

Propose deferring where dedicated instrumentation is required:

* Exact daemon launch and readiness timestamps.
* Per-worker replication acknowledgements.
* Detailed first-job and subsequent-job chronology.
* Internal submission and collection timestamps.
* Wire-level serialization measurements.
* Unused native action-column access counts.
* Detailed dispatch and alternative job-size investigations where
  materiality has not otherwise been established.

Q4 and Q16 explicitly address isolated dispatch measurement. Identify the
amendment needed if that measurement cannot be obtained economically.

An unavailable dispatch measurement must remain unresolved. Do not infer
immateriality, claim batching savings or change dispatcher defaults from
insufficient evidence.

Route the deferred questions to H117, H092 and the existing parked
sweep-architecture RFC as appropriate.

## 5. Inspection, feature preparation and reconstruction

Retain:

* Accepted cold and repeated user-facing measurements.
* Point, history, stopped-run and no-action cases.
* Correct answers, proof integrity and corruption refusals.
* Existing feasible SQL statement and operation counts.
* Representative lifecycle and feature-preparation measurements.
* Realistic reconstruction and large cold-read measurements, including peak
  memory and output sizes.

Propose deferring:

* Exact internal proof-cache hit accounting.
* Logical decoder invocation and internal row counts requiring additional
  instrumentation.
* Individual seed-rederivation and linked-proof timings.
* Exact feature-phase attribution inside `ledgr_run()` where an independent
  preparation measurement already provides useful evidence.
* Detailed feature recomputation and reuse opportunities across overlapping
  windows.

Preserve existing reader reinstatement triggers. Where a proposed deferral
affects our ability to evaluate one, identify that explicitly in the
amendment.

Route these questions to H110, H126, H128 and H147 as applicable.

Reconstruction workspace remains a separate decision. Establish whether a
binding product contract requires independently demonstrated chunk-bounded
workspace. If so, preserve that proof. Otherwise, present the option of
retaining the two-size reconstruction and peak measurements while
explicitly withholding the stronger workspace claim.

Do not infer bounded workspace from lifetime process peaks alone.

## 6. Schur and other retained obligations

The Schur comparison remains owed, including all three comparisons, both
clocks, identical economics, the accepted confirmation rule and regression
referral.

Investigate the smallest credible benchmark-only method of observing the
historical fold boundary consistently across both builds, preserving
measurement integrity. Correct the economic projection issue identified in
review.

If this cannot be accomplished without product instrumentation, return the
specific decision to me with its cost and limitations.

No production instrumentation is authorized by this message.

Retain the verified-opening gates, snapshot-growth companion, historical
signal and promotion comparisons, calibration requirements, applicable
reinstatement triggers, PMwR obligations and all other substantive release
requirements.

## 7. Horizon routing

Prefer extending existing Horizon entries over creating new ones.

Preserve the newly identified technical questions, relevant measurement
boundaries, existing observations and references to the preparation reports
so future optimization work can resume without repeating the investigation.

Horizon remains non-binding design memory.

Do not assign these investigations to v0.3.1 or any subsequent release by
default. Do not create implementation commitments, new tickets or
additional RFCs solely to accommodate the deferrals.

## 8. Consolidated amendment with tomorrow's budget

Please bring me one jointly reconciled proposal covering:

* Each affected measurement and its original governing obligation.
* What is already available through existing infrastructure.
* What remains required for v0.3.0.
* What is proposed for deferral and its Horizon destination.
* The precise conclusion or claim we relinquish by deferring it.
* Any affected acceptance wording, earlier maintainer decision or
  reinstatement trigger.
* The remaining instrumentation, preparation, independent review and
  machine-time cost.
* The resulting effect on night 1, night 2, reserve capacity and the
  expected freeze date.

Distinguish binding numerical gates, required qualification evidence,
investigative obligations and conditional optimization research.

Where an existing requirement genuinely needs amendment, identify it
explicitly. Moving an item to Horizon alone does not discharge it.

Until I accept the consolidated amendment, existing obligations remain
formally in force. Continue preparation of clearly retained work and
preserve completed evidence. Avoid spending additional effort on disputed
instrumentation pending disposition.

## 9. Future governance

Please add the following consideration to the existing H146 governance
review for v0.3.1:

Detailed performance attribution should become a release requirement where
necessary to establish correctness, evaluate a binding gate, explain a
material regression or support a specific public performance claim. Further
optimization research should remain in Horizon until a concrete engineering
decision requires it.

This does not change the current governance process.

The objective is to qualify the product we have built rigorously and
economically, while preserving the knowledge needed to improve it in future
versions.

Retain the January 4–5 freeze objective wherever supported by the evidence.
Do not compromise qualification integrity to achieve that date, and do not
initiate another general design cycle around this assessment.
