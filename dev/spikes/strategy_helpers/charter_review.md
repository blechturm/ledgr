# WS11 strategy helpers | Type 2 charter review

Role: record, WS11 helper RFC, independent Type 2 charter review.
Status: draft by Codex, 2026-12-21. Reviewer had no prior role in this work.
Authority: provisional. Codex drafted the brief at the maintainer's request. The
maintainer must read the brief and review together and accept the framing
(`inst/design/rfc_cycle.md:356-360`).

**REVISE before execution.** One readable block settles the inspection
choice. Keep the two alternatives and one composition question. The charter
passes the smell test (`inst/design/spike_protocol.md:88-97`). Its 145 lines
cover a bounded prerequisite and comparison, with no extra gate, ledger or
unsupported claim that generation already works. The inline evidence is real
(`evidence/absent.csv:2`, `evidence/sweeps.csv:2`, `evidence/controls.csv:2`).

## Required changes

1. **Make accidental capture observable in one of the two callers.**
   `charter.md:29-44,56-59` allows the generator to reproduce the handwritten
   nesting in `session.R:73-81` twice. Both could agree while putting a
   standalone helper in the wrong scope. In `research.R:2-7`, `move_book`
   calls the script's `limit_step`. A caller could define its own local
   `limit_step` before calling `move_book`. Inserting both helpers into that
   caller's frame could redirect the trade even though both definitions passed
   separately. Require one caller where such rebinding would change trades,
   with an independently handwritten control preserving the standalone
   meaning. This tests the uncertainty in [stage 4](../../../inst/design/rfc/rfc_strategy_helper_bundles_v0_2_3_response_review.md#5-is-a-composition-spike-worth-doing-f11),
   lines 99-111, without building a general resolver or adding a third arm.

2. **Require agreement across processes within each form.**
   `charter.md:61-68,94-100,134-141` can be read as comparing forms only
   within each path. Both could drift together. Require a clean recipient R
   process without the script or author bindings. Compare each original to
   its own fresh trusted rerun and each serial candidate to its worker result
   at the same execution seed. Shared drift blocks green even when identities
   match. The attached `lag` example shows why (`response_evidence/recovery.csv:4`,
   `response_evidence/workers.csv:2`). Live calls use the supplied closure
   (`R/strategy-provenance.R:25-30`), while recovery rebuilds export bindings
   (`R/strategy-extract.R:267-280`). The [recovery contract](../../../inst/design/contracts.md#contract-strategy-provenance)
   limits verification to stored text. These comparisons reuse planned runs.

**Can wait.** Keep MASK-1 and SOURCE-1 independent. Leave package policy,
saved sweeps, promotion, walk-forward coverage and timing to their owners.
Keep the independent charter author responsible for revisions
(`inst/design/rfc_cycle.md:375-380`).

**Scope.** Static review of `release/v0.3.0` at `1ededc25` plus local drafts,
RFC stages 2-4, both probe scripts and their CSVs, contracts and R paths.
No rerun, spike execution, implementation or authorization.
