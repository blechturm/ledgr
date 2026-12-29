# Cut 64 · independent proposal review

Role: record
Status: draft
Authority: Provisional pending maintainer acceptance of the agent-drafted
brief and responses together. [Proposal](cut64.md) reviewed at dd5d13b9c
against dc0d9b4a. WS132 retains its separately approved direction.

Agent-drafted brief. Type 1 — Does the proposed cut cover the accepted
direction, and are its supporting inputs and evidence sufficient for
the affected workflows? Then Type 2 — Are the grouping, handoffs,
dependencies and independent review points appropriate? Challenge the
proposal independently with concrete evidence. The appropriate next
step is open.

## Independent response · cut64_verify

**Type 1 PASS.** Q3 and Q5 have owners. The integrated observations
support the change. Preserve partial metric joins. The
[projection fixture](../../../tests/testthat/test-native-selection.R#L520-L542)
passes shuffled one-metric subsets including zero, missing and both
infinities. The full-session boundary already requires all nine metrics.

**Type 2 PASS_AFTER_PATCHES.** Keep two independent reviews and one
transition. Clarify the paired timing base. The
[checker](../../bench/v0_2_3_cut43_diagnostic_records/timing/gates.R#L258-L262)
requires the same base commit as calibration, identical work by cell and
the frozen requests and row counts. Using the newer shared development
base in place of the approved A/A base could invalidate the window.

## Disposition

Accept both points. Keep the full-set invariant at production and
whole-session read, leaving the full-key projection join usable on
subsets. Use a4813f38 for the base arm with this calibration and the
joint Cut 64 candidate for the other. Confirm the sealed roots in
separate format-compatible stores. A change of timing base requires
agreement through the lead and maintainer and matching calibration.
These clarifications change no protocol, format, ticket or product rule.
No implementation or timing result is certified here.

## Input reconciliation · revision 68 and WS132

The reviewer confirmed the calibrated base and partial-join corrections
at a0bf5a34a. The [measured catalogue input](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md)
then introduced a timing order conflict. The independent recheck of
b3d43e48e found that the same schema with incompatible codec markers
cannot serve both arms in the [registered loader](../../bench/timing/protocols/cut43-diagnostic-records-1/workloads.R#L15-L30).
[Executable confirmation](https://github.com/blechturm/ledgr/blob/c7ca9a3c2/dev/audit/m1/cut64-registry.md)
used disposable stores. A later source edit would also return timing
applicability to the maintainer. The catalogue, codec and revision 68
inputs agreed.

**Maintainer decision, 2026-12-29.** Apply one candidate marker before
timing, freeze only after passing. Supersedes the post-window marker
order. No alternate registry, format number selection or implementation
authorization follows.

**Focused PASS**, cut64_verify on b0247942c. The decision resolves
the conflict. All eight gates remain. Changes under R or src after the
window return to the maintainer. Separate approvals still required.
