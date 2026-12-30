# Maintainer instruction: WS13 as a parallel workstream (2026-12-30)

Role: record. Release lead. The maintainer's message of 2026-12-30, received
about 10:45, verbatim. The answer is `ws13_execution_plan.md`.

---

I have reconsidered the revised WS13 estimate in the context of its
expected lifetime and the remaining product development.

I regard WS13 primarily as a one-time investment in reusable release
infrastructure that should materially reduce the marginal cost and
complexity of subsequent ledgr releases.

The selected architecture stands. I do not want another extensive
simplification or redesign exercise at this stage.

Instead, I would like us to optimize the execution schedule and exploit the
parallelism available to us.

## 1. Treat WS13 as a parallel infrastructure workstream

Please plan and coordinate WS13 as a dedicated parallel workstream
alongside:

- Remaining product implementation, integration and qualification.
- Economic parity and performance campaign preparation.
- Documentation and frozen-build preparation.

The objective is to have the release machinery substantially ready around
product freeze, with only genuinely candidate-dependent activities
remaining afterwards.

Target the expected January 6–7 product freeze for tooling readiness
wherever technically feasible.

This is a planning objective, not permission to compromise qualification
requirements or introduce premature production changes.

## 2. Exploit available Codex capacity

Please assess an execution arrangement with three to four concurrent,
bounded Codex implementation sessions under your existing ownership,
subject to available capacity and genuine dependencies.

An illustrative decomposition would be:

- A: Dependency floor, exact restoration, verification and associated
  witnesses.
- B1: Shared CI checks, certification workflow, artifact handling and
  execution matrix.
- B2: Evidence adapters, registered-record validation, certificate
  aggregation and failure handling.
- C: Publication script, protected workflow, provenance verification and
  rehearsal preparation.

You may adjust this decomposition where shared files, interfaces or review
boundaries make another arrangement more efficient.

These are temporary execution assignments within your existing workstream.
No new permanent specialist roles or changes to agent responsibilities are
intended.

Establish clear interface contracts, file ownership and integration
boundaries before parallel implementation. Avoid unnecessary coordination
overhead and duplicate implementations.

Use the existing delegated-work startup verification rule and bounded
waiting arrangements to minimize avoidable idle time.

## 3. Begin independent work as early as its prerequisites permit

Identify which components can be developed and tested independently of the
final integrated product.

Where appropriate, use synthetic fixtures, scratch inputs, representative
evidence records and provisional interfaces to develop and exercise the
machinery before the final candidate exists.

In particular, investigate how much of the following can be completed in
advance:

- Certification workflow and shared CI checks.
- Artifact transfer and identity verification.
- Certificate generation and failure classification.
- Publication verification and partial-publication handling.
- Negative controls and detecting witnesses.
- Rehearsal preparation and configuration inventories.
- Contract, playbook and census preparation.

Preserve final verification against the actual integrated or frozen
candidate wherever required.

Do not substitute synthetic evidence for binding release evidence.

Continue to respect exclusive machine reservations, performance campaigns
and host availability. Prefer hosted execution where authorized and
appropriate.

## 4. Preserve authorization and governance boundaries

All existing governance, independent review requirements, agent
responsibilities, scope freeze and qualification obligations remain
unchanged.

Your existing coordination, integration and scheduling ownership remains
unchanged.

Part A is already authorized through its normal process. Parts B and C
remain subject to the focused third review, their operative briefs,
registration and implementation authorization.

Please bring forward any required decisions that would allow independent
work to begin earlier.

No external repository creation, production configuration change,
credential change, publication or other separately controlled action is
authorized by this instruction.

## 5. Produce a resource-based critical-path forecast

Please revise the schedule around actual execution dependencies and
available parallel capacity.

Distinguish explicitly between:

- Total agent implementation effort.
- Independent review effort.
- Productive elapsed execution time.
- Shared and exclusive local machine requirements.
- Hosted execution and queue time.
- Maintainer-attended time.
- Dependency and handoff delays.
- Explicit contingency and correction allowances.

Where possible, calibrate estimates against observed implementation, review
and qualification throughput during v0.3.0.

Avoid accumulating the same contingency in individual task estimates and
again at the overall release level.

Please identify:

1. The earliest technically credible tooling readiness date.
2. The expected readiness date under the proposed parallel arrangement.
3. The actual dependencies preventing earlier readiness.
4. The incremental calendar delay that WS13 imposes on publication after
   product freeze.
5. The remaining risks to January 11–12 publication.

Retain January 11–12 as an objective worth pursuing without compromising
release quality. Report the expected outcome independently of that
objective.

## 6. Estimate the recurring workload for v0.3.1

I would like to understand the return on this infrastructure investment.

Please provide a concise assessment of the expected recurring
release-engineering workload for v0.3.1, assuming WS13 is successfully
implemented and accepted in v0.3.0.

Distinguish between:

- One-time implementation and setup costs incurred in v0.3.0.
- Routine work required for every subsequent release.
- Conditional work triggered by dependency, architecture, infrastructure or
  repository-setting changes.
- Ongoing maintenance of the release tooling itself.
- Version-specific product qualification that remains independent of WS13.

Estimate recurring agent effort, independent review effort, machine time,
elapsed release preparation and my attended time.

Where practical, compare this with the v0.2.2 release procedure and
identify which recurring activities WS13 eliminates or substantially
reduces.

I would particularly like to understand what a routine release looks like
once the machinery is established and operating as intended.

Treat these as planning estimates to be validated through the actual v0.3.0
rehearsal and publication experience.

## 7. Keep the exercise proportionate

Please use existing records and planning machinery. No new reporting
framework, monitoring system or extensive estimation methodology is
requested.

Record estimated versus actual execution durations where readily available,
beginning with Part A, so subsequent forecasts can benefit from observed
throughput.

The principal objective is to minimize the calendar impact of WS13 on
v0.3.0 while delivering reusable, maintainable infrastructure that makes
subsequent releases materially easier.

I am willing to invest substantial one-time agent effort where it produces
durable value and can be executed in parallel without displacing
higher-priority product work.

I am considerably less willing to accept recurring administrative
complexity or an unnecessarily prolonged release schedule.

Please proceed with planning and all already authorized work accordingly.
