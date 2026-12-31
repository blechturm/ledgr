# Maintainer decisions, 2026-12-31

Role: record. The maintainer's messages to the release lead, verbatim, in
order. Numbering continues from `maintainer_decisions_2026-12-30.md`.

# Twenty-eighth message to the release lead: reads driver closed, Codex priorities, planning commit (2026-12-31, about 10:49)

Three decisions following your morning checkpoint.

1. Reads driver — close without a sixth correction round.

I accept the residual limitation as described. The existing inventory check is sufficient, provided that its failure prevents subsequent consumption and the validated manifest remains unchanged.

Record the limitation and the required execution order in the night sheet. Do not duplicate the check across the three consumers. Reopen only if evidence emerges that the prescribed execution path can bypass this protection.

2. Codex allocation — approved with revised priorities.

Retain today's 11-point budget, the maximum of three concurrent sessions and the existing model allocation and escalation policy.

Proceed in this order.

1. Operator-held-input driver confirmation, Astra high.
2. Observer driver simplification, real-process exercise and independent confirmation, Sol.
3. WS136 scratch render, ahead of the general documentation refresh, so I can provide visual acceptance promptly.
4. Lint cleanup, with Luna for mechanical edits and Astra for equivalence verification.
5. Cut 74 implementation.
6. Remaining stale vignette updates.

Protect sufficient capacity for the campaign night-sheet wiring in parallel with these priorities. It is now a critical-path dependency and should not be left to whatever capacity happens to remain.

Continue running deterministic qualification work independently of active Codex sessions wherever practical.

I also approve the proposed Claude conservation measures, including reserving Fable for difficult correctness questions.

3. Incorporate planning commit "ac2826fd7".

Please incorporate the remaining planning commit into integration, preserving its authorship where possible. It complements "d5719b543" and covers the proposed convergence criteria for discretionary review, the philosophical foundations and the dual adversarial objectives of correctness and simplicity.

This is planning material for the v0.3.1 process review. It creates no additional v0.3.0 implementation, investigation or review obligation.

Standing requirements

All existing governance, agent responsibilities, independent review requirements, qualification gates, evidence obligations and scope-freeze restrictions remain unchanged. The reads-driver disposition accepts only the specific residual limitation described above.

Please proceed accordingly and record these decisions in the usual place. No additional administrative work is requested.

**Release lead's note.** The limitation in decision 1, as put to the
maintainer: an interrupted manifest build can leave a manifest without its
digest; the inventory step refuses that state; the reads, counts and
reconstruction steps would consume it (fifth confirmation at `0a28bd0df`).
Decision 3 done: `integration/v0.3.0` fast-forwarded to `ac2826fd7`, the
maintainer's own commit, unchanged.

# Twenty-ninth message to the release lead: Claude allocation until Sunday's reset (2026-12-31, about 10:57)

I have reviewed our remaining Claude allowance following yesterday's final Fable reset. We have sufficient capacity to retain Fable selectively through Sunday's weekly reset.

Current allowance, December 31 at 10:55

- Claude weekly allowance, all models — 76% remaining.
- Fable allowance — 93% remaining.
- Weekly reset — Sunday, January 3 at 14:00 Vienna time.
- No further discretionary Fable resets available.

1. Revised model allocation, effective immediately

- Release coordinator — Opus. I will switch this session myself.
- WS3/WS9 — Fable. Remain on Fable for the technically demanding campaign preparation, parity work, private-data boundaries and measurement operations.
- Exceptional independent reviews involving material economic correctness or difficult architectural questions may use Fable where justified under the existing allocation policy.
- Routine independent reviews and delegated execution continue through Codex under the existing model allocation and escalation policy.

2. Claude consumption targets

Until Sunday's reset, target a combined daily consumption across all Claude sessions of approximately:

- 20 percentage points of the weekly all-model allowance.
- 25 percentage points of the weekly Fable allowance.

These are simultaneous consumption targets across the entire account. They leave a contingency for unexpected findings and correction work.

Retain the efficiency measures already introduced, including concise reporting, file-based review handovers, bounded delegation, event-driven coordination and independent execution of deterministic scripts without continuous agent supervision.

WS3/WS9 should remain available for its assigned technical responsibilities but avoid unnecessary activity between actionable tasks.

I will provide updated usage readings at the morning checkpoints. We will reassess allocation against actual consumption tomorrow.

3. Codex budget unchanged

The existing Codex budget, three-session concurrency limit, slot allocation, model selection and escalation rules remain in force through the January 6 reset. The improved Claude position does not authorize an increase in Codex consumption.

4. Governance unchanged

All existing agent responsibilities, decision rights, independent review requirements, correction-round authorization rules, private-data restrictions, qualification obligations and scope-freeze provisions remain unchanged.

This is a resource-allocation adjustment only. Please incorporate it into the existing coordination record without creating additional reporting machinery.

# Thirtieth message to the release lead: fourth correction round on the operator-held-input drivers (2026-12-31, about 11:03)

I authorize the bounded fourth correction round as proposed.

The universe-definition mismatch represents a credible risk to the economic validity of the campaign. An otherwise successful measurement on the wrong universe would constitute invalid evidence.

Authorized scope

- Introduce one shared universe-definition check, called by both the walk-forward and private-grids drivers before any measurement clock starts.
- Verify both the instrument list and the membership rule against the independently prepared reference run.
- Refuse real inputs without the required reference run.
- Preserve the existing separation between reference-run preparation and the input being verified.

Include focused witnesses demonstrating that:

- The intended study definition passes.
- An identical instrument list with the membership rule removed is refused.
- An identical instrument list with a materially different membership rule is refused.

Use one Sol implementation session and one independent Sol confirmation, within the existing Codex budget and slot allocation. Keep the night-sheet wiring allocation intact.

Leave the opening-clock finding disposition unchanged.

This is an appropriate application of validation at a trust boundary. Do not extend the correction into repeated downstream validation, additional infrastructure or unrelated hardening.

All existing qualification requirements, private-data restrictions, governance and scope-freeze provisions remain unchanged. Any further correction round returns to me under the existing rules.

**Release lead's note.** The proposal answered here: the third confirmation
at `040b01814` was NOT CONFIRMED (no leak in 103 consoles; the walk-forward
driver compared the declared instrument list with runs executed from the
same declaration). With a membership rule, an experiment's instrument list
is every instrument of the snapshot and the rule is recorded apart from it,
so a check of the list alone passes a dropped rule. The grids driver has
the same gap by the release lead's own reading; the checker did not report
it. The opening-clock finding (the read path starts its opening clock
before the universe check, refuses all the same) stays as it is.

# Thirty-first message to the release lead: benchmark consolidation planning commit (2026-12-31, about 12:02)

Please incorporate planning commit "e83798207" from "plan/v0.3.1-safeguard-review" into "integration/v0.3.0", preserving authorship where possible.

The amendment establishes a benchmark infrastructure consolidation initiative across v0.3.x, beginning with a deliberately bounded investment in v0.3.1.

The objectives are to:

- Develop permanent representative benchmarks alongside substantial new research capabilities.
- Consolidate reusable infrastructure across ledgr, ledgr-bench and ledgr-research while preserving their respective responsibilities.
- Establish measurement methods and rehearse workloads during development, reducing late-stage release preparation.
- Maintain longitudinal performance evidence across releases and progressively retire redundant benchmark implementations.

The initial v0.3.1 scope is limited to one reusable PIT fundamentals benchmark and the adaptations necessary to support it. Broader consolidation proceeds incrementally in subsequent releases.

This is exclusively forward-looking planning work.

It changes no v0.3.0 product scope, campaign obligation, qualification requirement, evidence-reuse rule, publication requirement or existing authorization. It creates no additional implementation, investigation or review work for the current release.

Please incorporate the commit into the existing planning record and continue the current release work as scheduled. No separate administrative workstream is required.

**Release lead's note.** Done: `integration/v0.3.0` fast-forwarded to
`e83798207`, the maintainer's own commit, unchanged.
