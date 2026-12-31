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
