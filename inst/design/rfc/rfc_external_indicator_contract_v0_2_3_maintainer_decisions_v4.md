# External indicator contract · WMA and minimum periods

On 2026-12-22 the maintainer accepted the [focused Type 2 framing and
both recommendations](rfc_external_indicator_contract_v0_2_3_response_v3.md) following
[Stage 8 verification of revision 2](rfc_external_indicator_contract_v0_2_3_final_review_v2.md).
[D1–D2](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md),
[D3–D4](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md) and
[P1–P3](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md) stand.
D5 narrows D3's original count of wholly bounded rows. Revision 2 stays
as reviewed. Revise the synthesis and resume independent verification
before acceptance. Cut 53 remains a draft.

## D5. Keep one-period TTR WMA as a provider series

Keep the registered `WMA` form with `n = 1` available. Classify it as
`history_dependent` at concrete resolution. Preserve its ID, one required
close, default `stable_after = 1` and eligible input carry. Direct and
parameterized calls must agree. Periods of two or more keep the bounded
claim subject to the same evidence requirements as other retained rows.
The existing custom boundary still applies to non-catalogue forms.

TTR 0.24.4 returned `NA` at the first observation of each tested segment.
Dropping the preceding day changed two fills to none on the same decision
day. A one-bar window cannot explain validity. Preserve the provider's
answer and ordinary validity rules, including after a restart. A researcher
can keep one in a sweep. No local repair, new warning, provider-version
branch or per-window calculation is needed.

Of the original 32 bounded TTR rows, 14 move entirely to provider series,
17 stay entirely bounded and WMA splits. Reconcile catalogue counts,
history evidence, restart and identity consequences on both clocks.
Retain the sealed witness as dated evidence. D3 still requires explicit
disposition of any further counterexample.

## D6. Include minimum periods in the shared offline checks

Exercise the minimum admitted period alongside an ordinary period where
applicable. Use the existing shared offline comparisons. Cover the first
eligible observations, validity and restarts, including the WMA boundary
and comparison to each history's own provider call. The reference follows
the promised history class. Avoid routine runtime checks and a separate
test suite for each indicator.

These decisions authorize no implementation or upstream submission.
