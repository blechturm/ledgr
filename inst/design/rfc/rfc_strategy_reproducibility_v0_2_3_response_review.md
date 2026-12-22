# What does ledgr promise when a strategy is reproducible? Response review

Role: record, RFC stage 4, WS11, v0.3.0. Codex, seed author, 2026-12-22.
Status: consolidated. The maintainer accepted the [response](rfc_strategy_reproducibility_v0_2_3_response.md) framing on 2026-12-22.
Receiver: [Seed v2](rfc_strategy_reproducibility_v0_2_3_seed_v2.md).
Authority: design input. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml) stays paused.
The [accepted synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md) bound at review. See the [subsequent decision](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map).

**Revise the [seed](rfc_strategy_reproducibility_v0_2_3_seed.md). No separate
spike before seed v2.** Four of eight deliberately chosen public reruns changed
fills under matching hashes. See the [executed probe and limits](../../../dev/spikes/strategy_reproducibility/response_review_findings.md).
The remaining choice is how much ordinary R behaviour to promise.

## 1. Disposition of the ten findings

- **F1, F5, F6, F10 — agree.** Promise recorded definitions, rebuildability
  under stated requirements and conditional determinism. Reserve “reproduced”
  for compared reruns. Keep tiers as preflight findings. Change the displayed
  claim, leave the storage spelling alone. The real pulse gave 2 through
  `ex$strategy` and 1 through WS85 preparation for the workspace method.
  Teach that field once S3 puts the admitted callable there. Preview cannot
  certify future branches. Disclose possible package loading on construction
  and preflight. Keep passive reading inert (`R/strategy-extract.R:218-253,301`).
- **F2 — prefer comparison, limit the claim.** The same base fallback gave
  1 twice. A private mask gave 9 versus 1. Missing on both sides errored
  twice. Compare actual functions and verified providers, never environment
  labels alone. Record needed non-base fallbacks. Refuse conflicts and
  unsafe bindings. A missing fallback alone need not condemn a valid callback.
  These observations support the rule, without proving that the analyser
  finds every site (`R/strategy-scope.R:15-36,205-228`). Retain MASK-1,
  including explicit disposition of changed S18 controls before test edits.
- **F3 — narrow.** Literal quotation is reasonable. Inspect both `bquote`
  interpolation forms, `.()` and `..()` with splicing, and retain private
  checks throughout. A workspace column changed neither public nor pending
  tier in this formula case. Present data won. Missing `x` errored, but
  missing `pi` silently changed 9 to base pi. Prefer permitting ordinary
  formula data names while refusing observed conflicts with a different
  surviving provider. This may reject a real `pi` column. Name the ambiguous
  symbol and suggest renaming. Never exempt executable calls or direct
  global access inside a formula. Do not promise to infer a model's data.
- **F4 — strengthen.** Refuse direct global and option access, including
  `options()` and `.Options`. All six direct forms read 2 then 7 in prepared
  code. Disclose indirect option, locale and registered-method effects.
  Teach explicit contrasts, missing-data policy and radix ordering. An
  option blacklist cannot close the process (`R/strategy-definition.R:51-85`).
- **F7, F8 — keep reachable-only, qualify stale detection.** I withdraw
  whole-list storage. Unused private code, requirements and identity churn
  are poor defaults. Follow explicit references including values and defaults.
  Exclude implicit method discovery and disclose omitted names. Refuse a
  visible same-name definition conflict, subject to maintainer choice.
  The cheap comparison missed a same-text replacement wrapper returning
  7 instead of 2. Its new leaf was private to the replacement. The list
  remains authoritative. Never claim transitive freshness or silently
  substitute the live function (`R/strategy-definition.R:43-49`).
- **F9 — agree on a fixed list.** Keep ledgr and the seven named providers
  in fixed order, independent of actual attachments. Require qualification
  elsewhere. Only three admitted literals used non-ledgr mapped providers.
  One unknown name loaded 19 namespaces here. Bound both the cache miss
  and cold lookup (`R/strategy-bindings.R:48-61`, `R/strategy-preflight.R:764-790`).

## 2. Spike decision and handoff

The existing builder exposed the lookup failures, the public package tested
the handoff and the [earlier composition spike](../../../dev/spikes/strategy_helpers/composition/README.md)
already tested the narrow shape. A second composer or a partial R analyser
would prejudge the supported surface. No new mechanism is needed to choose
that boundary. Reconsider a bounded spike only if the maintainer requires
distinguishing a real formula column from a hidden fallback before execution.
This probe has no such discriminator.

Seed v2 should isolate the product costs of refusing an intentional stale
override, a provider collision in model data and explicit option reads.
Map supersessions before resuming. Leave actual admission, parity, F2's
stored-path sentinel and the unchanged speed gate to reviewed Cut 52 work.
