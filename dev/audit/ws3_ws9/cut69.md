# Cut 69 proposal · settle membership authority at admission

Role: record
Status: draft
Authority: Proposal for maintainer approval. Numbering proposed by the
release lead: Cut 69, WS131, LDG-3456. Only tickets.yml can register the
cut. Source: MA1 of the accepted membership synthesis and its
[maintainer decisions](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_maintainer_decisions.md)
on `integration/v0.3.0` (decision 1, and decision 5 as amended: this cut
holds MA1 only). Both files are on the integration line, not on this branch.

Base: the published `integration/v0.3.0` tip. The four files this cut
changes are identical there and on the release build `4bbd890d`, where the
defect was reproduced. No format, identity or public signature change. It
runs in parallel with M1 and lands before Cut 64.

What a researcher gets: two membership lists for one universe that disagree
for the same date are refused when the facts are built, with both lists
named. Today the run proceeds and which list wins depends on how the lists
are named and on the session's locale. On the release build, two one-member
lists tied on both clocks gave the strategy AAA under the C collation and
BBB under an English one.

## LDG-3456 · refuse order-dependent ties; attribute to every tied declaration

- **The rule.** Group a universe's set declarations by both resolved
  clocks. With only partial declarations in a group, their union holds.
  With any complete declaration, every complete list in the group must
  equal it and every partial list must stay inside it. Otherwise refuse.
  Effective-time precedence, then knowledge-time precedence, the interval
  rules and the missing-knowledge policy are unchanged. A declaration with
  no resolved knowledge time keeps today's treatment and joins no group.
- **One check, two callers.** One function holds the rule. It is called
  from [`ledgr_fact_family_settle()`](../../../R/availability-facts.R#L1167-L1190),
  the snapshot branch, where a family's time comparisons already run; that
  is reached on exact-time construction
  ([`ledgr_fact_family_build()`](../../../R/availability-facts.R#L1253)) and
  after civil labels resolve
  ([`ledgr_fact_resolve_civil_families()`](../../../R/availability-facts.R#L1054)).
  It is also called on the stored declarations the seal reads back
  ([`ledgr_snapshot_validate_availability_for_seal()`](../../../R/availability-persistence.R#L243)).
  The whole submitted bundle is checked, including a tie outside any run's
  window. One universe's conflict does not touch another universe's rows,
  but the bundle does not seal.
- **Grouped, not pairwise.** Find tied groups on the headers first; they
  are few. Compare member lists only inside those groups, with grouped
  operations on the set rows. No loop over sets, instruments or pairs.
- **Refusal.** A subclass of `ledgr_fact_structural_conflict`, named at cut
  review, carrying the universe, both resolved clocks and the conflicting
  set IDs in byte order. The message says what to do: give the lists
  distinct knowledge instants if one is known later, or declare two
  universes.
- **Attribution.** In both R resolvers
  ([resolver headers](../../../R/availability-provider.R#L79-L83) and
  [intervals](../../../R/availability-provider.R#L104-L108);
  [prepared headers](../../../R/availability-provider-prepared.R#L59),
  [intervals](../../../R/availability-provider-prepared.R#L75),
  [header advance](../../../R/availability-provider-prepared.R#L23-L52) and
  [header detail](../../../R/availability-provider-prepared.R#L184-L213)),
  cite every declaration of the winning clock group that asserts the state:
  for a member, the complete and partial lists that contain it, with their
  asserting rows; for an omission, every tied complete list that omits it.
  Evidence IDs deduplicated and in byte order. The remaining `set_id` and
  interval `fact_id` tie-breaks use byte order, as admission already does;
  the locale-sensitive `order()` calls go.
- **Not in this cut.** The decoder's SQL and the stored commitment are
  WS132's, in Cut 64. After this cut, under default settings, the SQL rank
  among tied sets no longer changes membership, because admitted ties do
  not depend on order. This is not correspondence evidence. Caller settings
  and the stored commitment are Cut 70's and WS132's. Vendor priority is
  deferred by the maintainer.
- **Interim, as the maintainer recorded it.** Development builds before
  Cut 64 do not establish authoritative membership-correspondence evidence.
  A store sealed before this cut is not re-checked on load here; Cut 64's
  format change makes every older store rebuild, and the rebuild passes
  through this rule.

## Witnesses

Strategy inputs against retained decisions: instruments, order, times,
prices, targets. Never final equity alone.

- **Red, today:** [the probe](../../spikes/membership_axis/probe.R) on the
  installed build: nine fixtures under C and an English collation; the
  equal-width tie is given BBB with a record of AAA and no refusal.
- **Green:** six of the nine refuse at construction under both collations:
  equal-width, unequal-width, renamed IDs, generated IDs, reordered rows,
  complete with an outside partial. Three are admitted and resolve
  identically under both: equivalent sets, two partials, the later-known
  control.
- **Green is judged on these probe paths only,** each under both R
  collations:
  - "facts constructed";
  - "resolved members" and "supporting evidence";
  - "strategy was given";
  - fills;
  - sweep and walk-forward.

  For the three admitted fixtures, "supporting evidence" must name every
  tied declaration in byte order under both collations. The paths "record
  says, reopened, caller SET ..." and "record matches the strategy" stay
  with Cut 70 and WS132. They are reported, not judged here.
- Attribution: a complete list with a contained partial; a complete
  omission; each with a later winner. Exact evidence IDs.
- Civil labels that resolve to a tie; a tie outside the run window; a
  low-level append followed by seal.
- Flat and trading committed runs, serial and two-worker sweeps,
  walk-forward: one fold, one rule.
- Unchanged for admitted data, compared before and after: fact hashes,
  snapshot root, configuration and run identity. Any stored attribution
  text that changes is listed.
- Cost, recorded and not gated: construction and seal time on a wide input
  (2,500 sets of 3,000 members, no tie), before and after, in fresh serial
  processes. Review confirms the check groups headers first and has no
  R-level loop over sets, instruments or pairs. A material regression
  returns to the maintainer.

## Verification and release boundary

Extend the existing point-in-time facts and provider topics
(`test-snapshot-point-in-time-facts.R`, `test-provider-knowledge-and-timing.R`);
rule-named cases, no new helper family. Amend the
[point-in-time facts](../../../inst/design/contracts.md#contract-snapshot-point-in-time-facts)
and [availability provider](../../../inst/design/contracts.md#contract-availability-provider-and-timing)
contract groups, the help of `ledgr_facts_membership_snapshots()` and NEWS.
WS12 teaches the two ways out of a refusal.

One independent Type 1 close. Installed red and green controls, the two
topic files while editing, then once at close: the whole suite with debug
on, the debug comparison and the package checks, through the machine queue.
A semantic question that the accepted rule does not answer goes to Type 2.

Shared files: `R/availability-persistence.R` with Cut 70, which makes the
relation discovery at lines 102-111 byte-exact. Cut 69 edits only the seal
validator. The work is hunk-level, and whichever cut lands second rebases.
(Later on 2026-12-29: Cut 70 revision 3 withdrew its statement edits on the
maintainer's disposition and no longer touches this file.)
`R/availability-provider-prepared.R` with WS132, which later adds the
same-prefix signal to the decision view. Cut 69 lands first. Cut 69 touches
no other cut's file.

Estimated production footprint: about 60 to 90 lines across four files,
most of it the grouped check and the two attribution sites.

## Review dispositions

Independent coverage and grouping review, 2026-12-29: PASS_AFTER_PATCHES, no
design concern (`dev/release/v0.3.0/cut69_ws132_review.md` on
`plan/release-v0.3.0`). All five findings are applied with the review's
text.

| Finding | Disposition |
| --- | --- |
| C1 Shared files are not "none" | Applied. `R/availability-persistence.R` is shared with Cut 70 at hunk level; the prepared provider with WS132 |
| C2 Two locale-sensitive tie-breaks not anchored | Applied. Both interval orders and the header advance are now cited. I confirmed the two `order()` sites on the integration tip |
| C3 The green control must exclude paths this cut does not repair | Applied. Green is judged on six named probe paths; the caller-setting and record-match paths are reported, not judged |
| C4 The SQL-rank sentence could read as interim correspondence | Applied. "Under default settings"; "not correspondence evidence" |
| C5 The cost witness could not fail | Applied. Recorded, not gated; review checks the grouped shape |

Left for the maintainer, as the review says: the reading that a declaration
without a resolved knowledge time joins no tie group. The review's
observation about `R/history-substrate.R:899` is outside this cut and is
routed by the release coordinator.
