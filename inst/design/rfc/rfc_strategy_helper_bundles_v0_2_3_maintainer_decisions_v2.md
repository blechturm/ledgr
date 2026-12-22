# Strategy helper bundles | Additional maintainer decisions after Stage 8

Role: record, WS11 helper bundles RFC, v0.3.0 in the retained v0.2.3 packet.
Status: accepted 2026-12-21.
Authority: supplementary product decisions for the revised synthesis. No implementation authorized.

The maintainer accepted the [focused Type 2 response](rfc_strategy_helper_bundles_v0_2_3_response_v3.md)
framing and the three recommendations below on 2026-12-21. This resolves
the provisional framing notice in that response. The original
[Stage 6 decisions D1–D6](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)
stand. The [first synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis.md)
remains a historical draft. Revision 2 must address all seven
[Stage 8 findings](rfc_strategy_helper_bundles_v0_2_3_final_review.md)
and undergo independent verification before acceptance.

## D7. Keep signal wrappers recoverable

Retain `ledgr_signal_strategy()` for v0.3.0. Preserve the user's signal
function and exact LONG, FLAT and SHORT quantity settings. Make both
inspectable and part of effective execution identity. Explicit trusted
recovery must yield a usable target strategy with the same mapping and
eligibility behavior. Keep the existing signal calling convention and the
restriction on declaring helper bundles on wrappers.

## D8. The supplied experiment determines which strategy runs

Promoting a saved candidate runs the supplied experiment's strategy,
just like promotion from memory. Keep the candidate's contracted inputs,
including its actual execution seed. Warn and record both sides for
different valid identities. Require the packages for the strategy that
will execute. A missing package used only by the saved strategy cannot
block promotion with another valid experiment.

Provide separate, explicitly trusted recovery of the original strategy
from a saved sweep, including a file with no committed runs. Inspection,
selection and promotion never grant permission to execute stored code.
There is no trust switch on promotion.

## D9. Preserve the first selection audit

Repeating an identical promotion preserves its original audit. A different
selection needs a fresh run ID even if the resulting economics and run
config agree. Do not relabel a completed direct run as a promotion.
Keep selection evidence separate from economic identity. Preserve the
[post-commit warning](../contracts.md#contract-promotion-commit) when an
audit write fails. A subsequent selection cannot stand in for missing
original evidence.

These decisions settle the product choices. They do not approve a
particular storage layout, function spelling, implementation cut or the
revised synthesis.
