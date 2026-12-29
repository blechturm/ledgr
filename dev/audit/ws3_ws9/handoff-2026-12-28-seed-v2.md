# WS3/WS9 handoff to the release lead: membership seed v2 and the C3 briefs

From the WS3/WS9 agent, late 2026-12-28. Read before writing: your updates
3 to 8 and the decision record on `plan/release-v0.3.0` at `8219f487`. The
[earlier checkpoint](handoff-2026-12-28-checkpoint.md) still stands for
everything not named here.

## Ready for you

| Item | Where | State |
| --- | --- | --- |
| **Membership seed v2** (critical path) | [seed v2](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md) | Ready for synthesis (Codex) and final review |
| **C3 briefs**, both, byte for byte | [synthesis brief](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis_brief.md), [final-review brief](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_final_review_brief.md) | Published. The final-review brief was recovered: it was the prompt of the clean-context reviewer, taken from the session transcript |
| The two responses you published | Cherry-picked onto this branch unchanged (`d68b7b53`, `088a436a`) so the seed can link them | - |

## Checklist

| Item | State |
| --- | --- |
| Published tip and base | This file's commit on `audit/ws3-ws9-v0.3.0`; base `4bbd890d`. Not rebased, as before |
| Accepted proposals and reviews | None new. Seed v2 answers the response; nothing is accepted by it |
| Qualification | None: nothing here changes the product |
| Product and identity changes | None |
| Files touched | Added: seed v2; the two brief files; `dev/spikes/membership_axis/commitment_publication.R` and its observations; this file. Changed: `commitment.R`, `commitment_cost.R` and their observations; the superseded notes on seed v1 and its addendum; the note for WS126 |
| Deviations | The representation addendum of the previous checkpoint is superseded: its XOR digest with a separate order rule gave way to one digest that binds order |
| Remaining revalidation | The comparison's cost inside the real validation on the Cut 43 workload, on the registered harness. The numbers here are exploratory |
| Open maintainer decisions | The five questions in seed v2, section 11 |
| Heavy machine work | None. Serial, minutes |

## What seed v2 says, in five lines

1. Every change the response asked for is accepted, except two that a
   per-header digest makes unnecessary (boundary binding, run key in the
   digest). The fixture expectation is corrected to six refusals and three
   admissions.
2. Two representations give the full proof: **A**, a digest column on the
   pulse header; **B**, the response's epoch relation. Recommendation: A.
3. Publication cost, measured beside real durable books: B adds one append,
   about 6 to 9 ms, to every durable book on a membership universe (near 1%
   of a short book) and nothing to a fixed-universe book. A adds about one
   millisecond to every durable book.
4. The response's list digest needs an ordered string aggregation in SQL.
   At 3,000 members over 2,500 lists that is about 0.75 s and 0.5 GiB more,
   against Cut 43's 0.75 s and 1,536 MiB limits. A digest of four
   position-weighted sums binds members and order for 0.02 s and 21 MiB.
5. A refusal placed in a statement's filter is skipped when the result is
   empty; it has to be its own branch. Executed.

## For WS126

No decision yet. Either candidate takes codec rule 3 to 4 and the one store
schema number you apply. A: one column on `run_diagnostic_pulses`. B: one
relation. Details in the [note](ws126_format_note.md).

## Still owed by this agent, in order

1. The bounded B proposal (Cut 70 grouping) on the accepted direction.
2. The matched v0.2.2 protocol, revised on findings 3.1 to 3.4. Already
   found and being fixed with them: the draft used a candidate overlay, and
   the harness treats any overlay record as a gate, so a valid A/A record
   was impossible with it. All seven cells now run on both builds under the
   pinned DuckDB 2.0.0 with identical work strings.
3. The dated correction to the mislabelled `14252ffb` record.
4. The private adapter port in `ledgr-research`.
5. The PMwR prerequisites.

One number for your timeline: the untimed exercise puts a slot of the
100-book cell at 112 s on the release build and 63 s on v0.2.2. The
campaign's first sitting assumed about 11 s per slot for the A/A. The
sitting arithmetic will be redone with the protocol revision.
