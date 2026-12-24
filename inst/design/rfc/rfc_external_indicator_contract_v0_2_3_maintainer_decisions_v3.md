# External indicator contract · Confirmation of P1–P3

On 2026-12-22 the maintainer accepted all three proposals in
[revision 2, Section 13](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md#13-proposals-awaiting-confirmation)
for v0.3.0. [D1–D2](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md)
and [D3–D4](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md)
stand. The Stage 8 reviewer takes these decisions as inputs. Acceptance
of the synthesis as a whole remains a separate decision.

1. **P1. Refuse all adapter forms of TTR DPO, SAR and ZigZag in Cut 53.**
   Apply the rule in both constructors after name resolution, before
   returning a parameterized form or calling the provider. Aliases and
   fallback must not bypass it. The evidence covers explicit defaults.
   Extending the refusal to all argument forms is a scope decision.
   Researchers can still supply an explicitly custom causal calculation.
2. **P2. Refuse a stale provider version before strategy entry.**
   For a fresh calculation with a TTR adapter definition, raise a classed
   error naming the feature and the recorded and installed versions. A
   durable run that fails in preparation records `FAILED`. Rebuilding the
   definition under the installed version gives it a new identity. No
   silent change to custom execution or to the recorded version is allowed.
   Reading a completed result needs no calculation or version check.
3. **P3. Make native arithmetic changes visible in identity.**
   Add an integer `calculation` revision to native RSI and EMA `params`.
   Check the resulting fingerprint and config hash changes on both clocks
   and under aliases. Native SMA changes through its series function.
   Keep returns unchanged and add no calculation token to TTR rows.

Cut 53 remains a draft. These decisions authorize neither implementation
nor submission of the upstream issue drafts.
