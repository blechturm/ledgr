# Cut 69 (WS131, LDG-3456): implementation handoff

Role: record. From the WS3/WS9 agent, 2026-12-29, for the independent Type 1
close review and the release coordinator. Branch
`fix/ws131-membership-ties`, based on `integration/v0.3.0` at `a4813f38`.
Not merged. I do not review this myself.

Authority: the registered cut (`tickets.yml`, Cut 69) and the approved
proposal with its review dispositions (`dev/audit/ws3_ws9/cut69.md` on
`audit/ws3-ws9-v0.3.0` at `c635b94c`).

## What changed

| File | Change |
| --- | --- |
| `R/availability-facts.R` | `ledgr_fact_validate_membership_ties()`: the one check. Called from the snapshot branch of `ledgr_fact_family_settle()`, so it runs on exact-time construction and after civil labels resolve. Help text |
| `R/availability-persistence.R` | The same check on the stored declarations in `ledgr_snapshot_validate_availability_for_seal()` |
| `R/availability-provider.R` | The reading resolver applies a tied clock group as a whole and cites every declaration that asserts a state. Header and interval orders use byte order |
| `R/availability-provider-prepared.R` | The fold's prepared resolver precomputes the tied attribution in the plan and reads it by index. Header and interval orders use byte order |
| `R/condition-reference.R`, `man/` | The new class |
| `inst/design/contracts.md` | Point-in-time facts and provider groups |
| `NEWS.md` | The refusal and how to resolve it |
| Two topic test files | Rule-named cases, below |

No format, identity or public signature change. One new condition class,
`ledgr_fact_membership_tie_conflict`, a subclass of
`ledgr_fact_structural_conflict`. The proposal left the name to the cut
review; this is my choice and the reviewer may change it.

## The rule as built

- Headers are grouped by universe and both resolved clocks. A header without
  a knowledge time joins no group.
- Only groups with more than one set and at least one complete set can
  conflict. The reference list of a group is its first complete set in byte
  order. A conflict is a member of any set in the group that the reference
  does not list, or a complete set whose size differs from the reference.
- The work is grouped: tied groups are found on the headers; member rows are
  matched once, and only when a tied group with a complete set exists. No
  loop over sets, instruments or pairs.
- The condition carries `universe_id`, `effective_from`, `knowledge_time`
  and `set_ids` in byte order, for the first conflicting group.

## Two readings the reviewer should rule on

1. **Byte-sorted evidence IDs apply where several declarations are cited.**
   The accepted text says "deduplicate and byte-sort the evidence IDs". A
   state asserted by one declaration keeps today's order, the set reference
   then its fact reference (`set:x|fact:y`). Tied declarations give unique
   IDs in byte order (`fact:..|fact:..|set:a|set:b`). Read literally, the
   single-declaration case would also be sorted, which puts the fact before
   the set and changes the attribution text of every existing membership
   run for no gain in determinism. If the literal reading is wanted, it is a
   one-line change in each resolver, and every stored text that moves has to
   be listed. The contract text I wrote states the reading I built.
2. **The reading resolver now applies a tied group as a whole.** Before, it
   applied headers one at a time. For admitted ties the members are the same
   either way; the change is what makes the attribution cite all of them.

## Verified

ledgr at this branch, loaded from the worktree with debug on, DuckDB 2.0.1.

| Check | Result |
| --- | --- |
| The two topic files (`test-snapshot-point-in-time-facts.R`, `test-provider-knowledge-and-timing.R`) | 381 expectations pass, none fail. 45 of them are new |
| Five further topic files that touch membership facts, attribution or the condition reference | Pass, except one fresh-process case in `test-fact-inspection-and-calendar-adapters.R`, which fails identically on the unmodified `a4813f38` checkout under the same loader. It needs an installed build and is not caused by this change |
| Red and green on one fixture (two complete one-member lists tied on both clocks) | Installed integration build `b5f06b03`: admitted, and the member is `BBB` or `AAA` depending only on how the two sets are named. This branch: refused both ways |

New test cases, by rule:

- Six disagreements refuse however the sets are sized, named or submitted:
  equal width, unequal width, both set namings, reversed rows, a complete
  list with an outside partial.
- Admitted in either submission order: equal complete lists, two partial
  lists, a partial list inside a complete one. A later-known list still wins
  by precedence. A declaration without a knowledge time joins no group.
- The refusal after Date labels resolve in `ledgr_facts()`, and on stored
  declarations at seal for rows appended below the constructors.
- Attribution: both resolvers give identical evidence; a member of a tied
  group cites every declaration that contains it; an omission cites every
  tied complete list; a later winner cites only itself.

## Footprint

About 150 changed production lines in four files, against the proposal's
estimate of 60 to 90. The difference is the prepared resolver, which
precomputes the tied attribution so the fold reads it by index (about 55
lines), and the refusal's message and fields.

## Not done, owed at close

- The whole suite with debug on, the debug comparison and the package
  checks. Booked through the release coordinator.
- The nine-fixture probe under both R collations on an installed build of
  this branch, judged on the six paths the proposal names.
- Flat and trading committed runs, serial and two-worker sweeps and one
  walk-forward on an admitted tie.
- The before and after cost record on the wide input.
- The before and after comparison of fact hashes, snapshot root,
  configuration and run identity for admitted data.

## Left alone

- `tickets.yml`: the ticket stays `pending`; the coordinator records the
  close.
- The locale `order()` at `R/history-substrate.R:899`: outside this cut,
  routed by the coordinator.
- The decoder's SQL and the stored digest: WS132.
