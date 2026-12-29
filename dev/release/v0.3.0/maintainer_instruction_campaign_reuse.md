# Maintainer instruction: reuse-first campaign preparation (2026-12-29)

Role: record. Release lead. The maintainer's message of 2026-12-29, about
22:00, verbatim. It governs how the remaining campaign preparation is
implemented. It changes no accepted obligation, gate or decision; the
measurement decisions are in `maintainer_decisions_campaign_revision4.md`.

---

**To the release coordinator and WS3/WS9**

I have reviewed the proposed sixteen campaign scripts in
`measurement_scope.md` against the existing benchmark infrastructure and
historical workload implementations.

Please adopt a reuse-first implementation approach for the remaining
campaign preparation.

The objective is to minimize genuinely new engineering work, unnecessary
duplication and future maintenance costs while preserving every accepted
measurement and qualification obligation.

### 1. Existing infrastructure

Reuse the existing shared timing harness, protocol infrastructure,
checkers, night driver, process supervision, installation tooling and
rehearsal utilities wherever applicable.

Do not develop replacement orchestration, measurement or reporting
infrastructure where an existing mechanism can satisfy the obligation with
a bounded adaptation.

In particular, avoid introducing another general-purpose benchmarking
framework or abstraction layer for this release.

### 2. Specific reuse opportunities

Please consider the following during implementation.

| Area | Direction |
|---|---|
| Shared process management | Reuse existing fresh-process launch, library selection, temporary directory, guard and completeness-check patterns. Keep `common.R` limited to genuinely shared missing functionality. |
| H1 resource qualification | Reuse the existing revision 3 native observer and register/measure/replay implementation. Keep the new adapter thin. |
| Schur comparison | Derive the new protocol from the existing Cut 52 fixture, handwritten and composed strategies, experiment construction and economic checks. Replace incompatible instrumentation where necessary. |
| Historical signal construction and promotion | Reuse Cut 52 workload definitions. Investigate whether the paired historical comparisons can share protocol infrastructure with Schur, given their common baseline, provided all registration, clock, evidence and independent disposition requirements remain satisfied. |
| Verified opening | Adapt the existing `tiny_open` measurement loop for first and forced verification, adding the accepted warm experiment and current-format controls. |
| Short-book investigation | Reuse the corrected `ws3-integrated-1` workload definitions and economic checks. Add the required individual clocks, reset control, storage observations and separate attribution and interruption passes. |
| Cut 56 assembly | Derive the new registered protocol directly from the historical implementation. Preserve the fixture, economic assertions and historical expectations except for individually justified and explicitly approved changes. |
| Inspection and reconstruction | Reuse the Cut 43 and Cut 58 fixtures, reader definitions, projections and controls where applicable. Share reader recipes across timing, counting and reconstruction measurements while preserving their separate execution requirements. |
| Walk-forward | Reuse the established Cut 56 synthetic workload, the existing private 26-fold research recipe and the selection and promotion precedents. Concentrate new work on current semantics and evidence requirements. |
| Synthetic and private grids | Retain one common execution and economic comparison implementation wherever compatible across synthetic grids, Sharadar grids, worker parity and sampler qualification. |
| Snapshot growth | Reuse the existing growth companion with qualified rebuilt inputs and current-format compatibility verification. |

These are implementation directions. Where an existing mechanism is
unsuitable, use the smallest adequate replacement and briefly identify the
incompatibility.

### 3. Reproducibility and evidence integrity

Preserve the distinction between reusing an existing implementation and
introducing a runtime dependency on mutable historical tooling.

For registered timing protocols, retain the existing four-file layout,
frozen inputs and commit verification. A self-contained, narrowly adapted
copy of a proven workload is acceptable where the registration model
requires it.

Do not rewrite historical protocols or evidence.

Correct shared economic checks before deriving additional measurements
from them. Demonstrate that reused comparators cover the actual fields and
behaviours owed, including quantities, economic outcomes, execution seeds,
ordering and relevant identities.

Continue to separate instrumented diagnostic passes from authoritative
wall-clock measurements as required by the accepted methodology.

Historical namespace replacement, prototype dispatch implementations,
obsolete schema assumptions and source-loaded execution paths must not
silently enter retained-product qualification.

Where compliant instrumentation cannot supply an owed figure, retain the
existing Q7 referral process.

### 4. Future maintainability

Where practical within the existing design, make the resulting
infrastructure reusable for subsequent releases through explicit candidate
references, input registries, fixture rebuilding and approved expectation
changes.

Avoid unnecessary release-specific hard-coding, duplicated experiment
definitions and parallel implementations of the same economic checks.

This does not authorize a benchmark infrastructure refactor, a generalized
configuration system or additional product scope. Prefer straightforward
adaptations over speculative extensibility.

### 5. Revised campaign preparation estimate

The original estimate of sixteen scripts, approximately 1,520–2,330 lines
and twenty hours of preparation predates several final campaign decisions.

Please update the estimate alongside the already requested consolidated
campaign budget.

For each measurement area, distinguish:

- Existing tooling usable unchanged.
- Existing tooling requiring bounded adaptation.
- Genuinely new implementation and its justification.
- Deliberate duplication required for immutable protocol registration.
- Remaining rehearsal, qualification, registration and independent review
  effort.
- Dependencies on private tooling, rebuilt inputs or the joint candidate.

Explicitly account for the subsequently accepted historical signal
comparison, separate sampler compatibility record, second reconstruction
size, complete cold-reader inventory, snapshot rebuild and allocation
commands, and independent protocol-review corrections.

Please report the revised productive-hours estimate, expected elapsed
preparation time, remaining uncertainty and any resulting change to the
critical-path forecast.

I suspect meaningful savings are available through reuse, but I am
deliberately setting no numerical reduction target. Quality and
completeness of the evidence take precedence over script count or lines of
code.

### 6. Execution and authority

Continue implementation and preparation under the existing authorization.
Do not pause current work to produce a separate architectural assessment
or introduce another review cycle solely for this instruction.

A concise reconciliation within the existing campaign preparation and
budget records is sufficient.

Keep WS132, the joint Cut 64 candidate and parity remediation on their
existing priorities. Continue using Codex for suitable implementation and
verification work under the current allocation.

**All accepted campaign obligations, qualification gates, economic parity
requirements, measurement-integrity rules, reinstatement triggers,
independent review requirements, agent responsibilities and the v0.3.0
scope freeze remain unchanged.**

No reduction in evidence, methodology exception, production optimization,
additional product cut or formal measurement is authorized by this
instruction.

Max

---

## Release lead's notes

- **Where the reconciliation goes:** one table per measurement area in the
  consolidated budget the maintainer already asked for (the six
  distinctions of section 5), not a separate document.
- **One order the instruction fixes:** the shared economic checks are
  corrected first (the protocol review's work-check corrections in
  `protocol_review_ws3_integrated_1.md`), because the short-book, grid and
  parity measurements derive from them.
- **The independent check of the budget** also checks the reuse table: for
  each "reused unchanged" entry, that the tooling runs on the retained
  product without a namespace replacement, a prototype dispatcher, an old
  schema or a source-loaded path.
