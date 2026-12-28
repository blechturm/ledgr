# Direct diagnostic agreement · accepted implementation proposal

The maintainer accepted the review and the proposal at 15cb3ed3 with
the following verification clarifications on 2026-12-27. This supplement
takes precedence over draft status in [implementation.md](implementation.md).
One workstream, one ticket, still unnumbered pending Cut 58 coordination.
Register after Cut 59 with its own close review. No production edits here.

## Independent review

Agent-drafted brief accepted with response. Type 1, does the proposal cover
the accepted direction with the right inputs? Type 2, are scope, sequence
and review points sound?

Independent direct_cut_review on 15cb3ed3, Windows R 4.6.1, installed
d22beb29. Type 1 PASS for ownership with a fixture correction. probe.R
originally dropped timestamps on the negative matrix. Holding labels and
candidate IDs equal, both numeric controls and MinTRL status changed from
TRUE TRUE to FALSE FALSE. DSR status stayed TRUE TRUE. Coherent foreign
evidence still failed only on filtering. All 20 original direct.R mutations
failed to trigger the expected refusal. R/business-objective.R:691-718 is
the last point that can check direct agreement before R/sweep-filter.R:211-231.
Type 2 PASS for separate delivery after both original checks with one
independent Type 1 close before freeze. No new design or timing work.

## Registration requirements

Use the equal-label economic control and check both error classes. Verify
that a matching subordinate hash cannot rescue a missing or conflicting
direct hash. Mutating only the subordinate hash preserves the exact
evidence snapshot, criterion and objective identities. Repeated construction
itself creates a fresh evaluator closure, so compare values and identities.
The expanded [direct.R](direct.R) checks clustered DSR and MinTRL on both
columns. On installed d22beb29, all 36 metadata mutations retained the same
snapshot, and the four row-only relabelings changed the accepted snapshot.
The --require-refusal mode exits nonzero. Repeat after Cut 59 and after
the separate repair, exercising explicit trials as well.
