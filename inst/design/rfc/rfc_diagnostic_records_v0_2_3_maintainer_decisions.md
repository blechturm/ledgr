# Diagnostic Records Amendment: Maintainer Decisions

- RFC cycle stage 6. Decisions of the maintainer on 2026-12-13, recorded by
  Claude from the conversation in which they were made. Each entry gives
  what the maintainer was told or asked and the answer, word for word.
- Scope: macro plan
  [WS17](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12),
  [seed v4](rfc_diagnostic_records_v0_2_3_seed_v4.md) and its
  [Type 2 response](rfc_diagnostic_records_v0_2_3_response_v4.md).
- These decisions are inputs the synthesis must honor. They accept no
  design, contract, codec or store change by themselves.

## Decisions

**M1. The validation's memory is a defect to fix.** Shown that the
no-schedule full-history run peaks above 5 GiB and that the diagnostic
validation sets that peak, the maintainer said: "please run the check, 5GB
is excessive", and then: "okay we have to tackle this. this is obviously a
bad design".

**M2. The validation must become much faster.** Shown the response to seed
v2, whose bounded validation took 7.9 s where today's takes 3.1 s, the
maintainer said: "okay lets revise the seed. speed will have to come down a
lot".

**M3. Stored position anchors are trusted.** Told that today's validation
does not check a hold row's position, that these positions appear only in
diagnostic explanations and enter no result, and that recomputing them
compares anchors with ledger records the same writer stored in the same
transaction, the maintainer asked: "is there a reason to not trust them?".
Told the one reason (damage on disk to an anchor that stays readable) and
offered a check that each anchor equals the previous one plus the ledger's
recorded change within rounding, the maintainer was asked "Should I revise
the proposal that way?" and answered: "yes". The validation checks anchors
for consistency with the ledger; it does not recompute them.

**M4. A slower full-table read is accepted.** Asked "Do you accept that
reading the whole diagnostic table gets about 50% slower (2.9 s against
1.9 s)?", the maintainer answered "yes" ("yes to both", with M5). The
figures are the response's on the every-pulse run: 2.91 s against a
same-process baseline of 1.93 s on a later read.

**M5. The other result readers stay as they are (seed v4's D9 is
declined).** Asked "Should the other result readers stay as they are,
without checking the diagnostic records?", the maintainer answered "yes"
("yes to both", with M4). Equity, returns, fills, trades, ledger,
availability and comparison do not validate the diagnostic trace, as today.
The reason given with the question: those results come from other tables,
so refusing them over damaged explanations protects nothing, while their
own tables stay unchecked either way. The validation before commit stays
(seed v4, D4), and every diagnostic read validates the whole trace first
(D5).

Consequence for wording: the review briefs for seeds v2 to v4 listed as
fixed that "a corrupt store is refused before any result is shown". That
sentence was Claude's and is broader than
`contract-persistence-fold-evidence` and than M5. The rule the synthesis
works to is: a corrupt diagnostic trace is refused before any diagnostic
result is shown, and before a run that wrote it commits.

## Not decided here

Left to the synthesis and its review, from the response to seed v4:
completeness of anchors (exactly one per position-changing ledger boundary,
openings included); the rounding bound of M3's check and which holds stay
stored rows because their anchors are not proved; the memory figure the
implementing cut is held to (the response proposes 1,536 MiB as a review
ceiling, not a runtime limit); dropping the compact table's optional
instrument index; the faster one-time explain the response demonstrated.
