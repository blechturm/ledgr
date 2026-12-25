# Native representation · Maintainer decisions

2026-12-22 · The maintainer accepted all seven recommendations following
[Stage 4](rfc_native_representation_v0_2_3_response_review.md), ahead of
seed v2. These settle product choices for v0.3.0. They leave the writer,
schema, exact defensive limits and cut sequence for design. The [existing
contracts](../contracts.md) govern current execution. [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1)
remains open. The [prior-art review](../../../dev/spikes/parameter_identity/prior_art.md)
and [reuse review](../../../dev/spikes/native_reuse/review.md) informed D8
on the same date. [Seed v2](rfc_native_representation_v0_2_3_seed_v2.md)
incorporates the first eight decisions. [D9–D15](#stage-7-resolutions)
resolve the questions raised by the first synthesis and supersede the
conflicting proposals in the original seed v2 and synthesis.

1. **Top-level order.** Sort the keys of the named strategy and feature
   argument records deterministically before execution and identity on
   every route. Teach field access by name. Preserve order and names inside
   each value. Changing grid constructor or rearranging top-level arguments
   must leave effective inputs unchanged. Disclose the positional access change.
2. **Signed zero.** Preserve both signs in parameter values, fingerprints,
   comparisons and recovery. R can observe the sign and the tested typed
   path kept it. Expose the distinction when explaining a mismatch.
3. **R values.** Support plain logical, integer, finite double and character
   vectors, names, lists, typed missing values, NULL and empty containers,
   whole-day Date, ordinary factors including unused levels, and whole-second
   UTC POSIXct. Refuse unsupported inputs before execution with a field path
   and correction. Retain stricter consumer checks. Defer ordered factors,
   arrays, matrices and data frames. Exclude arbitrary classes, environments,
   connections and external pointers from parameters.
4. **Nesting.** Allow nested plain lists with a generous defensive depth
   limit. Sixteen was the suggested value. Define the counting convention
   and bounds in design. The two-level alternative excludes useful grouped
   research settings.
5. **Scalar feature arguments.** Strip incidental scalar names before
   resolution and identity for ledgr-owned constructors. Preserve names on
   values passed to research code, including custom indicators. Explain
   effects on generated bundle IDs and teach aliases.
6. **Draws.** Keep the [format-break decision](rfc_native_representation_v0_2_3_seed.md#L170-L176).
   Derive candidate draws from master seed, scope, effective strategy and
   feature parameters, plus walk-forward fold and window where applicable.
   Exclude labels, row position and authoring route. Reject duplicate
   effective candidates before execution or writes, including walk-forward.
   Compare admitted candidate inputs independently of seed equality.
   Keep pulse rule 2 and exact replay at fixed execution seed and calendar.
   Separate sweeps with different master seeds provide independent attempts.
7. **Release scope.** Plan to finish identity and promotion, experiment
   records and results, then snapshot representation and dependency removal
   before v0.3.0. If snapshot work proves disproportionate, return to the
   maintainer before changing scope. No automatic deferral or exception.
   Keep typed queryable evidence, one-file portability, read-only inspection
   and explicit format breaks. No migrations or compatibility readers.
8. **Standard construction at admission.** The maintainer accepted the
   [review framing and recommendation](../../../dev/spikes/native_reuse/probe_review_findings.md).
   Construct every admitted parameter value once in a specified form,
   including plain vectors, class attributes, names and nested values.
   Use that effective value for execution and identity. Reconstruct the
   same form from typed evidence on recovery. Do this at entry, outside
   the pulse loop. A pass-through shortcut would require separate evidence
   that each permitted construction gives identical bytes.
   The choice leaves the private writer and storage layout open.

[Replicates](../horizon.md#h138) and [additional value classes](../horizon.md#h139)
are future questions. None of these decisions authorizes implementation.

## Stage 7 resolutions

2026-12-22 · The maintainer accepted the original Stage 7 brief framing,
then all seven recommendations in discussion of [Section 6](rfc_native_representation_v0_2_3_synthesis.md).
D13 and D14 reverse two proposed refusals. D11 refines the provider
choice. Synthesis acceptance, verification and implementation remain separate.

9. **Indicator arguments.** Extend D1 to the top-level `params` of custom
   indicators, including both window and series functions. Require unique,
   nonblank keys. Sort by UTF-8 bytes before delivery and fingerprinting.
   Teach access by name. A positional read can change its answer.
10. **Direct captures.** Refuse data frames and matrices captured directly
    by custom indicators in v0.3.0. Name the capture and show how to pass
    small static settings as supported values. Time-dependent research data
    needs a causal input path. Keep constructor-owned data identities distinct.
    Avoid a second value domain or broader closure inspection. Revisit only
    for a concrete use under [H139](../horizon.md#h139).
11. **Provider provenance.** Use typed fields for interpreted evidence.
    Keep shared metadata once at snapshot or dataset/fact-family scope and
    preserve links to observation-specific source, knowledge and revisions.
    Allow optional verbatim source text as hashed evidence without assigning
    it semantics. No arbitrary nested payload on individual facts or ledgr
    structures encoded as text. Refuse removed inputs explicitly. Probe the
    maintained adapters and representative Sharadar inputs before freezing
    the schema. Preserve identity sensitivity to provenance changes.
12. **Dates and times.** Preserve integer versus double storage for Date
    and UTC POSIXct through comparison, identity and recovery. Identical
    display can conceal differences visible to research code.
13. **Factors.** Support an NA level label in ordinary factors. Preserve
    a missing code separately from a code selecting that level, including
    both in one vector. Preserve unused levels and their order. Require
    integrated persistence evidence.
14. **Repeated labels.** Preserve repeated nonempty names inside vector
    and list values in their original positions. Index by ordinal, including
    in mismatch reports where a name is ambiguous. D1 and D9 govern unique
    argument keys. Existing NA-name refusals remain a distinct question
    from the NA factor level in D13.
15. **Public results.** In the first repair, expose parameter records as
    `params` and `feature_params` lists, or list-columns in tables, wherever
    those records were exposed as text. Keep the remaining reporting names
    and presentation with the inspection RFC.

The [follow-up probe](../../../dev/spikes/native_reuse/probe_decisions.R)
reproduces the indicator collision and data-frame versus list collision
and exercises repeated labels and missing levels on the research projection.
This is separate from the frozen exchange and provides no product-store proof.
