# Maintainer decision — Cut 70, shared DuckDB settings (verbatim, 2026-12-29)

I have considered the implementation proposal at 4294b979, the independent coverage review and its NEEDS_TYPE_2 verdict.

I accept the escalation. The reviewer has identified material omissions in the statement inventory and a genuine ambiguity concerning the supported execution environment.

I am establishing the following boundary for v0.3.0 and authorizing one focused independent Type 2 challenge before registration.

## 1. Supported execution boundary

The following remain supported:
- Ordinary use of DuckDB alongside ledgr, including shared database instances and multiple connections.
- Existing caller-supplied connection workflows, including transactional snapshot staging, visibility of uncommitted changes and rollback.
- Ordinary R evaluation semantics, including lazy evaluation, method dispatch, condition handling and supported callbacks.
- Settings changes originating from ordinary supported shared-instance usage, including changes during an operation.

The following are outside the required correctness guarantee:
- Deliberate interference with ledgr's execution through debugging, tracing, instrumentation or equivalent manipulation of the execution environment.
- Arbitrary application behaviour deliberately modifying connection settings to circumvent ledgr's validation.
- Hypothetical interference mechanisms for which no material exposure under supported usage has been established. These may be recorded as residual risks where relevant.

Do not categorically exclude finalizers, callbacks, condition handlers or other ordinary R mechanisms merely because they can execute indirectly.

Distinguish the execution mechanism from the behaviour being exercised.

A trace hook remains legitimate as a fault-injection technique. Its use to reproduce a schedule does not, by itself, establish or disprove that the schedule is reachable through supported application behaviour.

## 2. Required correctness guarantee

Under supported workflows, DuckDB settings must not silently change:
- Economic calculations, execution chronology or portfolio state.
- Instrument, candidate, snapshot or run identity.
- Membership resolution or research provenance.
- Persistent write eligibility, write scope, stored values or publication outcomes.
- Recovery behaviour or the interpretation of retained research evidence.

Where the required semantics cannot be preserved, refuse informatively before incorrect results are returned or durable effects are committed.

A settings-related refusal must not itself incorrectly publish a FAILED state or leave unintended effects in a caller-owned transaction.

Differences confined to incidental diagnostic wording, example selection or presentation ordering may be accepted where they have no material consequence and violate no existing public contract.

## 3. Implementation direction

Retain the existing proposed allocation of Cut 70 / WS133 / LDG-3459–3460.

### LDG-3459 — Connection-level protection

Retain the accepted direction:
- Pin default_order, default_null_order and default_collation on ledgr-owned connections.
- Preserve the existing caller connection on all six caller-supplied entry points, including idle connections.
- Validate effective settings at the appropriate store boundary and recheck where caller-controlled evaluation or transaction ownership makes that necessary.
- Reset initialization overrides before handing a connection back to the caller.
- Preserve existing transaction ownership, catalogue identity, argument evaluation semantics, refusal precedence and caller settings.
- Preserve the complete Cut 42 Roaring exception, including its scope, disclosure and retirement trigger.
- Avoid additional SQL statements on the ordinary warm, verified owned-connection path.
- Do not introduce a derived-connection architecture or force arguments that the existing API legitimately ignores.

### LDG-3460 — Targeted statement-level protection

Complete the material statement inventory, incorporating the independent review's findings, particularly:
- Cross-snapshot marks.
- Catalogue and relation discovery.
- Membership and availability resolution.
- Provenance joins.
- Diagnostic write admission.
- Chronological pulse ordering.
- Recovery and publication.
- Separate owned connections that bypass the persistent-store opener.

Classify operations by their actual effects and exposure.

Use existing connection-level guarantees, explicit SQL semantics or demonstrated fail-closed behaviour as appropriate.

Where a shared mechanism establishes the required guarantee for an entire group of operations, establish that once. Avoid duplicating protection and evidence independently for every statement.

Do not perform an indiscriminate rewrite of all potentially setting-sensitive SQL.

The five additional settings investigated may receive concise evidence-based dispositions. Their investigation does not automatically authorize additional production changes.

## 4. Focused independent Type 2 challenge

Please use the following as my operative brief, verbatim.

Mode: Type 2 — focused supported-use and correctness-boundary challenge.

Question: Given ledgr's existing public API, supported shared-instance and transactional workflows, and the maintainer's Cut 70 boundary decision, is the proposed bounded repair sufficient to prevent incorrect economic results, research evidence or persistent state? Where it is insufficient, what is the smallest defensible correction?

Inputs: The original investigation B and its executable evidence, the caller-connection Type 2 response, the revised Cut 70 proposal and statement inventory, the independent coverage review, the applicable contracts, the maintainer's recorded decisions and the current integration source.

Establish independently which relevant operations are reachable under supported usage and how their behaviour is protected. Distinguish demonstrated defects, plausible supported exposure, deliberately injected interference and speculative risks. Challenge both insufficient protection and unnecessary implementation complexity.

For each material finding, identify the affected workflow, the observable consequence, the existing guarantee at stake and the smallest sufficient response. Use executable evidence where practicable.

Existing transaction ownership, catalogue identity, the Cut 42 exception and the supported-use decision are binding. If the bounded approach cannot satisfy those requirements, explain precisely why and return the unresolved design question to the maintainer.

Do not implement changes, redesign unrelated infrastructure, initiate a general SQL audit or propose new governance machinery.

Report your independent conclusion, material findings, remaining uncertainty and recommended disposition. A finding-free conclusion is acceptable.

Please use a clean-context reviewer independent of the proposal author. Small, serial probes may run against the designated installation without interfering with the machine queue.

## 5. Scope containment

I want to be particularly explicit about avoiding overengineering in this cut.

The objective is a bounded correctness repair for v0.3.0.

The following are outside the authorized scope:
- A general database abstraction layer.
- A new SQL generation or query-validation framework.
- A generalized concurrency or execution-isolation architecture.
- Blanket rewriting of SQL statements.
- Additional persistence representations or format transitions.
- New release gates or permanent governance artifacts.
- General protection against arbitrary interference with the execution environment.

Keep the separately observed nested-transaction behaviour of ledgr_snapshot_seal() and the potential exit-handler cleanup defect outside this cut unless their direct relevance to the accepted repair is established. Route them separately according to demonstrated consequence.

Do not expand the cut merely because an adjacent improvement is technically desirable.

## 6. Verification and sequencing

Retain the proposed two-ticket grouping and qualify both together.

Verification must cover the material supported routes, including:
- DuckDB 2.0.0 and 2.0.1.
- Owned and caller-supplied connections.
- Transactional visibility and rollback.
- Ordinary caller-controlled evaluation.
- Relevant persistent and transient settings changes.
- Cross-snapshot and case-distinct identity controls.
- Successful and refused operations, including durable failure paths.
- Independent controls demonstrating that the protections detect the original defects.

Measure the incremental connection-opening cost and short-book impact using the existing harness and retained measurement obligations. Do not introduce a new performance gate.

Coordinate shared files with M1, particularly R/derived-state.R, and coordinate the membership-related SQL with WS132.

Cut 70 should land before Cut 64's integrated qualification and before the definitive performance campaign.

## 7. Authorization and next checkpoint

You are authorized to:
- Record this maintainer decision.
- Complete the revised proposal and material statement inventory with WS3/WS9.
- Commission the focused independent Type 2 challenge using the brief above.
- Disposition the findings and prepare the corrected coverage and grouping proposal.

Do not register or implement Cut 70 yet.

Return to me with the revised proposal, the independent conclusion, the approximate production change footprint, and any remaining substantive decision.

If the focused challenge establishes that the repair is sufficient within this boundary, proceed directly to the existing cut-approval checkpoint. No additional full RFC cycle is requested.

Continue all unrelated authorized work in parallel.

Please apply proportionality throughout. The amount of engineering and verification should be justified by the supported researcher workflows and consequences at stake.

---

## Disposition of the focused Type 2 challenge (maintainer, 2026-12-29)

The challenge response is at [cut70_type2_response.md](cut70_type2_response.md)
(REVISE_SEED). Codex refused the run on a cybersecurity-filter false positive.
The maintainer accepted an independent clean-context Claude reviewer as the
substitute, with the original brief and the reviewer's provenance recorded.

1. **Finding 1, accepted.**
   - Withdraw the statement-level SQL edits. LDG-3460 stays as the completed
     statement inventory, its evidence-based dispositions, and regression
     controls showing that the connection-level protections fix the original
     defects.
   - Coordinated application behaviour that changes and restores
     instance-wide settings across ledgr statements to circumvent validation
     is outside the v0.3.0 correctness guarantee.
   - Ordinary R evaluation stays supported: lazy arguments, dispatch,
     condition handling, finalizers and supported callbacks. No execution
     mechanism is excluded categorically.
   - The transient-interference scenario and the single-thread assumption
     are recorded as residual limitations. The question reopens if a
     material supported workflow is demonstrated.
2. **Finding 2:** the telemetry upsert goes in the inventory and in the
   case-distinct identity controls. No separate SQL rewrite.
3. **Finding 3:** explicit `SET SESSION` and `RESET SESSION`, with
   verification that the peer connection's settings are unchanged after
   handover.
4. **Finding 4:** the precise accepted settings for ordering, null order
   (`NULLS_LAST` only) and collation, as the reviewer identified.
5. **Finding 5:** a strengthened insertion-order witness, using a large
   multithreaded fixture. No production protection without demonstrated
   need.
6. **Finding 6:** adopt the simplifications wherever they preserve the
   guarantee, refusal precedence and transaction semantics. Prefer the
   settings check inside the existing store-gate query.

**Kept:**
- the two-ticket grouping, qualified together on DuckDB 2.0.0 and 2.0.1;
- transaction ownership and catalogue identity;
- the Cut 42 Roaring exception;
- the failure-path protections and the performance obligations.

**Next:** WS3/WS9 revises the proposal, then the existing cut-approval
checkpoint. No further RFC cycle or Type 2 challenge unless a new
substantive design issue emerges. Implementation is not authorized before
cut approval. Cut 69 and WS132 remain separate decisions.
