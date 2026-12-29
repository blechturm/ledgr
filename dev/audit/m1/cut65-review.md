# Cut 65 · independent coverage and grouping review

Role: record
Status: draft
Authority: Provisional pending maintainer acceptance of the agent-drafted
brief and responses together. [Revised proposal](cut65.md) at db8e669b8
on 9a8a4017a. Registration belongs to the release lead.

## Operative brief

Type 1 — Does every accepted requirement have an owner in the Cut 65
proposal, and are its supporting inputs sufficient and correct?
Then Type 2 — Are the grouping, evidence boundaries, disclosure and
review points appropriate? Challenge independently from concrete evidence.
The appropriate next step is open.

## Independent response · review65

On 2cdb7f7cf, **Type 1 PASS**. Both Q4 decisions have owners and
appropriate witnesses. Reproduced the live, saved and orphan evidence
on the matching build. **Type 2 PASS_AFTER_PATCHES**. Keep both tickets
in this order under one WS127 close. Address the following before
submission.

- Filtered views can retain both owners' attached rows. The independent
  dplyr 1.2.1 probe saved eight and five histories plus the omitted owner's
  only trade, while the sole selected owner had eight and no trades.
  Base subsetting persisted just that subset. An inner join masked
  the discrepancy. Checking all inherited rows as if they were current
  members would break legitimate research subsets. Narrowing only by ID
  would discard contradictory row matches. Check either-key matches
  against both keys and source. Scope writes before tightening reads.
- Preserve the full input map separately from saved membership, save
  order and original row order on reopen. Never authorize a saved
  result child from a map-only input.
- Duplicate wide requests currently collapse. Refuse ambiguous selectors.
  Disclose failed exclusions without suggesting named access to failures.
  Reuse Q1 admission within objective filtering.

The reviewer saw four locale startup warnings, no package or assertion
failure. The author independently reproduced the filtered case and
extended [the witness](exports65.R) to compare base, filter and slice.
The revised proposal assigns these controls and decisions explicitly.

## Focused recheck

Same reviewer at db8e669b8, **Type 2 PASS**. Type 1 coverage stands.
The revision resolves the findings above. Read-only recheck. One
correction round, no outstanding design issue. No implementation or
qualification claim. The lead can submit the package with the proposed
classed disclosure once Cut 64 integrates.
