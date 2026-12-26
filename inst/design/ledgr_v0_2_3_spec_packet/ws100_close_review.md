# WS100 independent close review

Type 1, three fresh Claude CLI Fable sessions at high effort, read only.
Codex drafted the briefs for the maintainer and ran the
[installed checks and negative controls](../../../dev/identity/selection.md).
[LDG-3399 and LDG-3400](tickets.yml) own the scope.

## Round 1, CHANGES_REQUIRED

**F1. Prove the linked run read after scoring fails.** Removing the link
itself stopped too early. The [failed-session controls](../../../tests/testthat/test-native-selection.R)
now also delete the run with its link intact and separately substitute a
different admitted training key. Check all four routes on fresh copies.

**F2. Prove target admission.** An unused named scalar survives the source
sweep. Make the promoting experiment own that scalar and require refusal
before run entry when the name would be stripped. Verify zero run rows.
Disabling each safeguard in isolation made the corresponding test fail.

**F3 and F5. Strengthen the oracles.** Plant a first fold claiming a prior
selection. Pin the exact refusal class for each detached change. Verify
position two chooses quantity one in the reversed two-row view, without
inventing an original ordinal.

**F4. Preserve and explain the public fold convention.** The
[candidate](../../../R/walk-forward-inspection.R#L268-L270), reproduction
key and audit already have a source for `candidate_row` on walk-forward
results, the tested fold number. Keep it consistent across all three.
Removing it would change public keys. It does not locate a training grid
row, even beside the candidate label. Use `provenance$evaluation_scope`
to distinguish the two meanings. The decision can come from an earlier
fold. The view always has position one. A detached sweep can supply
an ordinal as metadata. Without its parent we cannot independently
establish that ordinal. Missing ordinals stay absent. The maintainer accepted this interpretation.

**F6 and F7. Update records.** Reconciled the [storage contract](../contracts.md#native-parameter-storage)
and measured selection, promotion, context and repeat on 1,000 rows.
This observation carries no gate.

## Focused re-review, PASS

The reviewer traced F1 through F6 to their product routes and checked
the price paths and both missing Sharpe scores by hand. No code change
or design escalation requested. Clarified the [extra timing steps](../../../dev/identity/selection.md#exploratory-observation)
after the review. The linked setup measures a sweep on its own.

The reviewers did not run R. The two seed literals are frozen observations.
The wrong prior-pair path also has a disposable fault replay. The reviewer
noted pre-existing redundant missing-column handling outside this change.
Strict reads already require the source column. No older store is admitted.

## Catalogue addendum, PASS

The concurrent full suite exposed a stale table count in both
[reconstruction layouts](../../../tests/testthat/test-state-reconstruction.R).
The reviewer verified the new fortieth table against the independent
[fixture history](../../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md)
and DDL. Comparing every table name also detects swaps. Both shadowing
loops and all sentinel checks remain intact. Added the reference header
and matched the existing explicit column and literal NA handling.

The maintainer accepted the review framing, corrections and WS100. WS101 retains PARAM-1 and cut close.
