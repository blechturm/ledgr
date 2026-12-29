# Maintainer decisions on the Cut 65 proposal (2026-12-29)

Role: record. Release lead. The maintainer's message of 2026-12-29, about
22:35, verbatim. It answers the release lead's question "Do you approve the
Cut 65 proposal with decisions 1 to 4 as recommended and the four changed
test expectations, for implementation after Cut 64 integrates?" The
proposal is `dev/audit/m1/cut65.md` at `plan/m1-cut65` `cb9d68e5`. The
independent check is `cut65_proposal_check.md`.

---

I approve the Cut 65 proposal (WS127, LDG-3450 and LDG-3451), subject to
the corrections identified in the independent review.

I accept the existing independent coverage and grouping reviews, including
the focused recheck, and authorize registration and implementation after
Cut 64 integrates and the proposal has been reconciled against that
integrated baseline.

## 1. Maintainer decisions

**Exclusion disclosure — approved as recommended.**

Use one classed `ledgr_sweep_trades_excluded` warning listing excluded
candidate IDs in view order, with the corresponding structured payload.

Signal it even when no candidate qualifies. Return the correctly typed
empty result in that case.

Do not warn for genuinely empty views or entirely completed populations.
Explain explicit investigative access for INCOMPLETE candidates only. Never
suggest requesting FAILED candidates.

**Duplicate selectors — approved as recommended.**

Refuse duplicate candidate IDs in wide exports, where the existing
behaviour silently collapses columns. Preserve the existing selector
behaviour elsewhere.

**Retained-history completeness — approved as recommended.**

Require both ownership keys and source consistency before discarding
observations, together with the recorded endpoints and saved pulse
sequence.

Preserve legitimate ragged completed histories, evidenced empty stopped
prefixes and interior gaps that the available evidence cannot establish as
corruption.

Do not infer missing dates, manufacture observations or introduce a
mandatory common grid for exploratory exports.

Preserve the distinction between unavailable retention, missing promised
evidence, legitimate empty results and corrupt evidence.

**Condition messages and precedence — delegated to M1.**

Retain existing condition classes wherever appropriate. Provide a distinct
reason for missing promised evidence and precise guidance for empty, mixed
and failed-only populations.

Preserve existing timestamp ordering and reversible candidate-name
encoding. Return any substantive public semantic departure to me.

## 2. Existing test dispositions

I approve all four proposed changes.

1. Use owner-bearing rows for the ragged-results fixture, preserving the
   alignment refusal and retaining the original missing-owner case as a
   separate refusal.
2. Append `status` to the exact public trade-column assertion.
3. Move Cut 64's two-trade assertion to explicit selection by both
   candidate IDs, with a separate completed-only default assertion and
   exclusion disclosure.
4. Preserve both zero counts in the failed-only fold-core test and add the
   classed warning and typed-empty assertions.

All existing economic assertions remain binding.

## 3. Required corrections and implementation discipline

Incorporate all corrections from the independent proposal review before
registration.

In particular:

- Close the base-subsetting boundary where filtering by candidate ID alone
  can erase contradictory ownership evidence before subsequent validation.
- Validate ownership consistently across base subsetting, supported dplyr
  operations, export, save and reopen.
- Preserve the full input map separately from retained membership and both
  ordering conventions.
- Prevent saved observations belonging to omitted candidates from
  surviving subset persistence.
- Refuse orphaned or contradictory stored evidence before projection can
  conceal it.
- Reconcile against integrated Cut 64 and repeat the applicable witnesses
  on rebuilt stores in the new format.

For performance, provide the proposed read-path implementation and
measurement plan. Prefer grouped validation and reuse of the already
admitted population within each operation.

Avoid additional persistent queries, per-candidate scans, redundant
admission passes and unnecessary reconstruction. Report the measured
impact on representative large retained results before close.

## 4. Sequencing and qualification

M1 may amend the proposal now. Implementation remains conditional on
Cut 64 integration.

Retain the existing ticket order, independent implementation and close
reviews, installed controls, combined qualification and applicable
integrated revalidation requirements. Combined qualification with WS136 is
acceptable under the existing rules.

Preserve all existing economic, identity, persistence, performance and
qualification requirements. No additional stored field, format transition,
public function, argument, dependency or unrelated refactoring is
authorized.

Please record these decisions and post update 54 for M1. Let me know when
it is available so I can reactivate the session.

Max
