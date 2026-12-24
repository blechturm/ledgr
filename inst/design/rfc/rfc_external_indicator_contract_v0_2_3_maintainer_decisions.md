# External indicator contract · Maintainer decisions

Stage 6 record for v0.3.0, retained v0.2.3 packet. Accepted by the
maintainer on 2026-12-22 following [seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md) Section 8
and the discussion of upstream ownership. These decisions bind synthesis.
The maintainer accepted the first recommendation and chose a third
option for the second. [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains a draft. The current contract and accepted amendments stand
pending reconciliation. This record authorizes no implementation.

## D1. Keep literal provider series

Keep both `ledgr_ind_sma(20)` and `ledgr_ind_ttr("SMA", input = "close", n = 20)`.
Native SMA promises the mean of the admitted window. The TTR adapter
promises the provider's calculation on the eligible history. A verified
adapter covers integration. The provider owns its arithmetic. ledgr owns
native arithmetic, documented derivations, argument and output mapping,
readiness, history, causal delivery, identity and reproducibility.

Accept the trade and restart consequences in seed v2 Sections 2–4.
A strict comparison can trade on a provider residual, even at constant
prices. Earlier observations in the segment may matter. A lifetime-inactive
interval can restart a provider series where a bounded window would count
expected sessions across the interval. Disclose period, readiness and
effective history separately. Keep the two existing history classes.
Use `history_dependent` for provider series. Preserve exact window
independence and validity for every retained bounded claim.

Apply this to the named SMA, non-cumulative runMean, SMA MACD and
Bollinger forms and to the retained outputs in D2 where the
[existing evidence](../../../dev/spikes/external_indicator_contract/probe_findings.md)
or [other fixtures](../../../dev/spikes/indicator_numerics/probe_findings.md)
contradict boundedness. Synthesis must account for each affected variant
and sibling. Preserve legitimate recursive state. Correct integration
errors such as MACD readiness. Never substitute native arithmetic,
round signals or change strategy predicates.

## D2. Retain coverage and disclose provider limitations

**Replace both alternatives in seed v2 question 2.** Keep TTR MFI, CMF,
CCI, Bollinger percent B and SMA-smoothed ATR available, including
the affected variants and complete output bundles. Researchers should
not need a custom wrapper or acknowledgement to request those calls.
Withdraw the proposed local numerical repairs as well as the proposed
restrictions. Preserve RSI's ordinary provider and validation behaviour.

The maintainer accepts that a finite, misleading provider value can
reach a strategy and change a trade. Preserve generic validation,
including refusal of unexpected post-warmup NaN and infinities, and
existing missingness and carry semantics. A flat input can still stop
preparation. Do not mask, clip or replace provider results to enforce
a financial convention. Native correctness obligations remain.

- Show the provider, version, calculation and history in inspection.
  Explain numerical ownership prominently in the indicator teaching.
  Use version-dated examples to show why flat or zero-volume windows
  and strict thresholds deserve attention. A historical example makes
  no claim about later versions.
- Avoid routine indicator-specific warnings, a defect registry and
  continuous upstream monitoring. They would require tracking fixes
  across providers and releases. Keep shared offline integration checks
  and the research witnesses. Avoid per-indicator shadow calculators,
  additional production comparisons and per-window provider calls.
- No lookahead remains binding. Refuse known non-causal integrations,
  including aliases and fallback. A provider warning cannot excuse a
  causal violation. Check the actual version before restoring support.
  Preserve versioned identity, replay and run idempotence.

## Handoff

Stage 7 must reconcile seed v2 Sections 4 and 7 with D2. Name the
superseded external obligations from [revision 45](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45)
and [revision 46](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
and the effect on [v0.3.1 verification](rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-certification).
Preserve the evidence, native scope and performance requirements.
Do not treat the absence of a local repair as a deferral to a later cut.

Contribute reproducible defects upstream when appropriate. The
[MFI draft](../ledgr_v0_2_3_spec_packet/ttr_mfi_issue_draft.md) and
[CMF draft](../ledgr_v0_2_3_spec_packet/ttr_cmf_issue_draft.md) are
for maintainer review only. Neither has been submitted. Filing and
upstream resolution are independent of release acceptance.
