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

# Thirty-second message to the release lead: private drivers, observer driver, budget decision 3, Cut 65 (2026-12-31, about 12:12)

Decisions 1–4 approved, with the following dispositions.

1. Private drivers — option B approved.

Retain the two driver sets side by side for v0.3.0. Authorize one bounded Sol implementation round incorporating the five previously authorized corrections into the private set, followed by one independent confirmation. Preserve the universe-definition check and all existing private-data safeguards.

Leave broader consolidation to the v0.3.x benchmark infrastructure initiative.

2. Observer driver — approved.

I accept the simplified driver at "54c909196" as it stands, including its documented residual detection limitation and the operator's manual post-run check.

Authorize WS3/WS9 to conduct one trial of the qualification program and the proposed 15-minute exclusive observer control attempt, subject to the existing host, restoration and evidence conditions. Any failure returns to me before another attempt.

I will confirm the host availability separately.

3. Campaign budget — decision 3 approved.

Accept the proposed deferral of dedicated isolated worker-phase measurements and the associated optimization investigations to Horizon.

Remove the six-minute startup allocation from night 2, provided the retained grid measurements cover the required end-to-end worker evidence. If the existing end-to-end startup observation remains necessary, retain that observation and adjust the booking accordingly.

Preserve worker scaling, economic and RNG equivalence, concurrent memory evidence, overlap, staged-copy measurement and its existing referral rule, supported worker guidance and all applicable materiality investigations and confirmation requirements.

An unmeasured dispatch cost remains unresolved. No conclusion of immateriality or change to dispatcher defaults follows.

Retain the existing provisional campaign allowances and the approximately 60 minutes of apparent headroom until the representative rehearsal establishes the actual costs. Neither campaign night is authorized by this decision.

4. Cut 65 — accepted.

I accept Cut 65 at "661c93258", covering WS127, LDG-3450 and LDG-3451, on the independent review and combined q12 qualification record.

Retain the original performance record and my previous cost disposition. Proceed with integration and formal closure in the register. Complete the previously owed integrated revalidations as scheduled.

WS136 remains subject to its separate visual acceptance.

All existing governance, substantive qualification requirements, scope restrictions and resource budgets remain unchanged except for the expressly approved measurement deferrals above.

**Release lead's note on decision 1.** The five rounds missing from the
private set at `6e6f9ed68`, checked by ancestry: grids third round
(`c2a996ea5`), dispatcher third round (`5ab286e6b`), reads family third,
fourth and fifth rounds (`6873bf9f4`, `8edc50d14`, `0a28bd0df`). Each of
their findings is ported or stated as not applicable with its reason; no
measurement clock moves; all private rows, the grids included, wait for
the confirmation.

# Thirty-third message to the release lead: budget decisions 2, 4, 5 and 6, Cut 65 clarification (2026-12-31, about 12:19)

I approve budget decisions 2, 4, 5 and 6 as follows.

**2. Private memory record**

Keep the private memory record in night 1, conditional on successful observer qualification, valid registration and satisfaction of all existing prerequisites before the night's authorization.

Otherwise move it to the reserve night. Retain all five binding memory limits and existing fallback requirements.

**4. Reconstruction workspace**

Approve the proposed amendment to the macro plan, obligation 24 and Q11.

Retain both realistic ledger sizes, both workflows, repetitions, exact reconstruction checks, large cold reads, lifetime process memory peaks and retained output sizes.

Defer independent proof of chunk-bounded reconstruction workspace. Make no bounded-workspace claim for v0.3.0 and preserve this question in Horizon for future investigation.

**5. Noise margin**

Approve option B, with one reporting clarification.

Use twice the absolute deviation of that night's same-build calibration ratio from unity, with a minimum margin of 2.1%, exclusively for calibrated, ungated cells whose baseline median is at least 1.5 seconds.

Report the measured ratio, spread and applied margin. Use wording such as “difference within the measurement resolution” rather than an unqualified “no difference”.

This convention establishes no statistical equivalence. Preserve calibration validity checks, reinstatement rules and all existing binding thresholds. Shorter and uncalibrated cells retain numerical reporting without a no-difference conclusion.

**6. Schur comparison**

Approve the fold-only `t_engine` clock as proposed. Retain the separate full-run measurement, disclose the clock's resolution and its distinction from the historical wrapper, and preserve the complete economic qualification, confirmation and referral requirements.

**Cut 65 clarification**

Retain the integrated functional revalidation specified in the proposal. My previous acceptance of the original descriptive performance measurement without a correction-related repeat remains in force. Please distinguish these obligations in the register and flag any separate requirement for another performance measurement.

**Standing conditions**

These decisions settle the remaining four budget questions. Preserve the existing provisional allowances pending representative rehearsal and confirmation of reserve capacity. Neither campaign night is authorized by this message.

All other qualification requirements, governance, resource limits and scope restrictions remain unchanged.

**Release lead's notes.** The Cut 65 proposal names no further performance
measurement: "Repeat on the integrated pin" is functional, and its one
paired performance record was due before close and is accepted. The
register says so now. On decision 3 of the thirty-second message: the
release lead had described it as the worker start-up measurements only,
while the paper's decision 3 also proposes deferring other internal
attribution. Only the worker-phase and job-size deferrals are installed;
the others are back with the maintainer.

# Thirty-fourth message to the release lead: remaining deferrals of budget decision 3, observer attempt, night 1 priority (2026-12-31, about 12:23)

I approve the remaining non-workspace deferrals under budget decision 3 as proposed in the consolidated amendment.
Move the following detailed investigations to Horizon:

* Exact internal short-book, transaction, checkpoint and feature-persistence timings.
* Exhaustive interruption experiments around every individual internal commit boundary.
* Fine-grained sweep and fold phase attribution.
* Exact worker transport bytes and individual action-column usage.
* Detailed internal reader, proof-cache, decoder and promotion measurements.
* Exact repeated feature-work accounting across overlapping windows.

Preserve representative profiles, existing feasible operation counts, all binding performance and memory gates, economic correctness, worker parity, user-facing timings, and all existing durability, interruption, recovery, retry and refusal requirements.
Retain the obligation to explain and disposition material regressions. Where a deferred investigation becomes necessary to resolve an actual correctness finding or establish a substantive qualification requirement, bring it back to me with the specific evidence gap and smallest credible remedy.
No conclusion about achievable optimization savings or the safety of removing internal operations follows from these deferrals.
Please consolidate the deferred investigations into existing Horizon entries wherever appropriate. No additional v0.3.0 instrumentation or administrative workstream is requested.
I acknowledge the successful observer trial and the explanation of its short duration. Proceed with preparations for the authorized exclusive qualification attempt. I will confirm host availability separately.
Prioritize night 1 readiness and prepare the proposed partial rehearsal for tonight. Preserve the existing authorization requirements for the rehearsal and campaign nights, all governance rules, resource budgets and the scope freeze.
