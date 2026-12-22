# WS11 strategy helpers | Type 2 charter re-review, round 2

Role: record, independent focused review by Codex, 2026-12-21.
Status: draft. The reviewer had no prior role in this work.
Authority: provisional. Codex drafted this brief at the maintainer's request.
The maintainer must read the brief and review together and accept the framing
(`inst/design/rfc_cycle.md:356-360`).

**PASS.** Both findings are resolved. I found no material regression or
protocol breach blocking charter approval. The maintainer's acceptance of
one readable block leaves lexical scope and recovery as the open questions
for composition (`inst/design/rfc/rfc_strategy_helper_bundles_v0_2_3_response_review.md:97-113`).

**F1 resolved** (`charter_review.md:18-28`). In `research.R:2-7`, the shared
`move_book` calls the script's `limit_step`. The first caller must also use
its own same-named function. The control inlines the standalone calculation
before the author sees the generated text. Redirecting the shared call in
scratch must change trades. An insensitive fixture cannot pass. The second
caller checks reuse, and the separate edit must affect both callers
(`charter_v2.md:28-36,56-77`).

**F2 resolved** (`charter_review.md:30-40`). For both callers, before and
after the edit, each form must match its own fresh trusted run in a clean
process and each serial candidate must match its worker result at the same
execution seed. Shared drift blocks green even with matching hashes
(`charter_v2.md:81-95,135-142`). The earlier `lag` rows demonstrate the risk
(`response_evidence/recovery.csv:4`, `response_evidence/workers.csv:2`).
Live calls use the supplied closure while recovery rebuilds export bindings
(`R/strategy-provenance.R:25-30`, `R/strategy-extract.R:267-280`).

**Scope and limits.** Static review at `1ededc25` plus local drafts and probe
evidence. The scratch fault tests sensitivity within the two-form comparison.
The prerequisite, observation before checker, product provenance, stop rule
and three deliverables remain intact (`charter_v2.md:38-60,97-131`,
`inst/design/spike_protocol.md:25-43,59-97`). No spike ran in this review.
Feasibility remains unproven. Execution and implementation require separate
authorization.
