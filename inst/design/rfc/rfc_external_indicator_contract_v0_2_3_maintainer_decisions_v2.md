# External indicator contract · Additional maintainer decisions after Stage 8

Accepted 2026-12-22 for the v0.3.0 synthesis revision, retained v0.2.3
packet. The maintainer accepted the [Stage 8 framing](rfc_external_indicator_contract_v0_2_3_final_review.md)
and chose the following dispositions after the
[focused Type 2 review](rfc_external_indicator_contract_v0_2_3_response_v2.md).
[Stage 6 D1 and D2](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md)
stand. The [first synthesis](rfc_external_indicator_contract_v0_2_3_synthesis.md)
remains a historical draft. Address all five findings in revision 2
and verify independently before acceptance. No implementation or submission
is authorized.

## D3. F1 · Treat SMA-smoothed TTR RSI as a provider series

Keep the registered `RSI` form with `maType = "SMA"`. Use
`history_dependent` and preserve the generated ID, period, `n + 1`
input requirement, readiness rules and exclusion of carried prices.
The [sealed witness](rfc_external_indicator_contract_v0_2_3_final_review.md)
changed only the bar before the last 15 closes used for RSI(14). The series
crossed 50 and fills changed from zero to two. Keeping the bounded label
would misstate which prices could influence the decision.

Of the original 32 bounded TTR rows, 14 now move to provider series and
18 retain the strict claim. Both TTR RSI variants use segment history.
A nonterminal lifetime-inactive interval can require a fresh warmup.
Reflect the change in history evidence and declared-session identity.
Check bar-native invariance for the class change alone. Keep the witness
and compare each history against its own provider call. The native RSI
correction remains due. Never substitute native arithmetic for TTR.

A passing sample alone cannot establish boundedness. Record the basis
for retaining each bounded claim using shared checks and a reason where
one applies across a family. A new counterexample needs evidence and
an explicit disposition. D3 settles this row. It does not by itself
grant blanket authority for further public changes.

## D4. F4 · Keep lean feature provenance with each committed run

A colleague opening the shared snapshot should be able to identify the
feature calculations selected for the run, their effective history rules
and the recorded provider versions without loading an indicator provider
or executing research code. Adopt the lean form of option C.

- Record the actual kind (native, verified adapter or custom) and effective
  history class per resolved feature on both clocks. Make required inputs
  and input-carry rules inspectable on both clocks. Reuse existing records
  of ID, parameters, provider and version, selected output, readiness and
  policy where available. Fill gaps once per definition within the run.
- A custom function with a familiar ID or provider-shaped parameters
  remains custom. Label author claims separately from facts ledgr can
  attest. Preserve the distinction between the requested provider version
  and recorded environment. F3 still requires checking the actual provider
  before fresh calculation.
- Capture the classification used in preparation. Registration precedes
  the calculation choice (`R/backtest-runner.R:371,470,536`,
  `R/history-features.R:389–397`). Reuse that choice without a second
  provider call or another classification pass. Preserve the original
  evidence on completed-ID reuse. Reopening must work without the provider.
- Keep this small record in the same store. Exclude display-only metadata
  from economic identity and keep calculation-affecting inputs bound under
  the applicable identity rules. Apply the pre-CRAN format bump and
  old-store refusal when changing the stored format. No compatibility path.
- Generate explanatory text on read. The origin of each individual
  declaration is outside the required stored evidence. Keep existing
  live disclosures. Do not retain per-pulse feature values, infer why
  arbitrary strategy code traded, or treat a supplied `intent_reason`
  as independent proof. A list of prepared features cannot establish
  which signals a strategy consulted at a given pulse.

[Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml) owns capture, correctness
and evidence after reconciliation. The [WS11 inspection audit](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
owns discovery and the user-facing reader. WS12 teaches capabilities and
limits. No new subsystem or commitment to retain complete time series.
These decisions leave unrelated synthesis proposals for separate review.
