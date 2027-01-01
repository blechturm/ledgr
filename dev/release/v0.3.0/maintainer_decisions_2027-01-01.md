# Maintainer decisions, 2027-01-01

Role: record. The maintainer's messages to the release lead, verbatim, in
order. Numbering continues from `maintainer_decisions_2026-12-31.md`.

# Forty-fifth message to the release lead: campaign runner corrections, Schur rehearsal, assessment of night 1 (2027-01-01, before 01:23)

It answers the release lead's request of 2026-12-31 about the campaign
runner. "Tonight" is the evening of January 1, as section 2 states.

To the coordinator and WS3/WS9,

I authorize the proposed campaign runner corrections and the Schur rehearsal tonight. I would also like you to assess whether binding night 1 can follow immediately afterwards.

1. Campaign runner corrections — approved

Proceed with the three proposed corrections:

- Restrict process enumeration to processes created since the row began, retaining coverage of all relevant descendants.
- Tolerate a process that has demonstrably terminated, while retaining the refusal for a live process whose memory cannot be established.
- Reject unknown command-line options before starting work or changing host settings.

One implementation session and one focused independent confirmation are authorized.

Demonstrate with real processes that the memory guard still detects relevant descendants and enforces the existing memory limit.

Preserve all existing measurement protocols, sampling frequencies, memory limits, restoration requirements and host checks.

Leave the existing overnight scheduling restriction unchanged for v0.3.0. Record configurable, explicitly authorized measurement windows under the planned benchmark infrastructure consolidation for v0.3.1.

2. Schur rehearsal — authorized

I authorize one repeat of the interrupted Schur row on January 1, from 22:00 to 22:30 CET.

- Use the corrected and independently confirmed runner.
- Apply the usual exclusive-period and host-readiness procedures.
- Use a new record location and preserve the original rehearsal evidence.
- Confirm completion of all 32 slots, the expected work and successful restoration.
- One attempt only. Any failure returns to me.

The four previously completed rehearsal rows retain their existing status. No repeat of those rows is requested.

The rehearsal remains preparation evidence only.

3. Assess binding night 1 immediately afterwards

Please work backwards from a potential 22:30 start for binding night 1 tonight.

The current maximum estimate of 302 minutes would put completion at approximately 03:32, leaving more than three hours before the existing 07:00 cutoff.

I see no inherent reason to dedicate an entire overnight window to a ten-minute rehearsal if the remaining prerequisites can be satisfied during the day.

Please establish whether this is feasible, including:

- Completion, integration and qualification of the lint cleanup and retained product candidate.
- Completion and confirmation of the campaign runner corrections.
- H1 readiness and its remaining authorization requirements.
- Candidate-specific installations, rebuilt stores, input registries and evidence declarations.
- Applicability of the existing calibration and previously accepted records.
- Completion of the required untimed work-label comparisons and preflight checks.
- A complete, executable and independently confirmed night 1 sheet.
- Any remaining substantive qualification or governance dependencies.

Prioritize work that enables this start within the existing resource budget and concurrency limits. Continue independent preparation in parallel wherever possible.

4. Decision checkpoint

Please give me a concise readiness assessment as early as practicable today, with a final recommendation before the rehearsal.

For each remaining blocker, distinguish:

- Actual outstanding implementation or qualification work.
- Mandatory sequential dependencies.
- Measured durations and estimated durations.
- Operational scheduling assumptions and discretionary contingency.

If tonight is infeasible, identify the concrete reason and the earliest technically credible alternative. January 2 should be assessed explicitly before retaining January 4 as the working date.

This message authorizes the runner corrections and the Schur rehearsal only. Binding night 1 remains subject to my separate explicit authorization and successful completion of all prerequisites, including the rehearsal.

If the rehearsal succeeds and every other condition is satisfied, I am prepared to make that decision tonight.

5. Boundaries

All existing substantive qualification requirements, governance, independent review requirements, agent responsibilities, resource limits and the product scope freeze remain unchanged.

No gate, threshold, evidence obligation or confirmation may be weakened to achieve an earlier start. No speculative product changes or additional permanent infrastructure are authorized.

The objective is to remove avoidable calendar delays while preserving the full integrity of the release evidence.

# Forty-sixth message to the release lead: feature engine version may change once (2027-01-01, before 01:33)

Asked "Do you approve the feature engine version changing once through the
lint cleanup, with the before-and-after comparison extended as described?",
the maintainer answered: "yes".

**What was put to the maintainer.** The independent coverage check of Cut 75
(fresh Codex session) returned CHANGES_REQUIRED. One of the 48 token-level
fixes under `R/` adds braces in `ledgr_feature_adapter_ttr_candidates`
(`R/indicator-ttr.R:1216`), whose deparsed body enters
`ledgr_feature_engine_version()`. Sweeps store that value, and ledgr checks it
before it reuses prepared features. The release lead checked all 48 against
the 171 bound functions: no other fix reaches it. Features prepared with an
earlier development build must be prepared again, as the v0.3.0 release notes
already say for earlier changes of the value.

**What is approved.** This one movement. The comparison on installed builds
also covers the feature engine version, stored strategy sources and feature
fingerprints. Any other movement still returns to the maintainer.
