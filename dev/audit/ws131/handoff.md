# Cut 69 (WS131, LDG-3456): implementation handoff

Role: record. From the WS3/WS9 agent, 2026-12-29, for the independent Type 1
close review and the release coordinator. Branch
`fix/ws131-membership-ties`, based on `integration/v0.3.0` at `a4813f38`.
Not merged. I do not review this myself.

Authority: the registered cut (`tickets.yml`, Cut 69) and the approved
proposal with its review dispositions (`dev/audit/ws3_ws9/cut69.md` on
`audit/ws3-ws9-v0.3.0` at `c635b94c`).

**Later on 2026-12-29:** the close review of `2cfe770c` returned
CHANGES_REQUIRED ([close_review.md](close_review.md)).
[Correction round 1](#correction-round-1) at the end of this file answers
it and replaces three sections below: "Two readings the reviewer should rule
on", "Footprint" and "Not done, owed at close". The rest describes
`2cfe770c` and still holds except where round 1 says otherwise.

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

## Correction round 1

Review `5779ca56` (verbatim), patches `83ee2a8a`. Dispositions are the
release coordinator's; the maintainer confirmed reading (a) himself ("sort
everywhere is good", recorded in `maintainer_decisions_2026-12-29.md` on
`plan/release-v0.3.0`).

| Finding | What changed |
| --- | --- |
| 1. Empty tied lists break the prepared resolver | The eager citation build is gone from the plan (finding 3), so there is nothing to run on zero rows. Two empty complete lists now pass through `ledgr_availability_provider_prepare()` and both resolvers cite both lists for every omitted instrument |
| 2. Seal can mix universes | The check matches a row to its set column by column (`ledgr_fact_scope_group()` on `universe_id`, `set_id`) and pairs group and instrument by integer code; no pasted key is left. At seal it runs after the set-row sweep, so the existing malformed-row refusals come first and it counts valid, unique rows |
| 3. Scale-dependent work | Reading resolver: the header loop is replaced by grouped index work. The latest clock group per instrument decides its state; cited rows are selected by one comparison, sorted and deduplicated in one pass, and split once into the returned list. `last_complete$header` is removed. Prepared resolver: the plan keeps one integer group code per header and nothing else new; the cursor keeps the winning row's index instead of its fact text; attribution is built in `header_detail()` from an integer cell index made on the first detail request |
| 4. Attribution tests | Both resolvers are compared with exact text built from the fixture's own rows, under C and a language collation that ranks the set IDs `p` and `Q` the other way (the test requires two different orders). Cases: a complete list with a contained partial; two equal complete lists; two empty complete lists; a tied pair that wins later, omitting an instrument asserted before and one never asserted; a single later winner; tied interval rows. Defect and ticket lines sit beside the tests |
| 5. Reading (a) | No declaration-count exception. Every membership citation is unique and in byte order, so one positive declaration reads `fact:y\|set:x`. Contract text and both resolvers changed; inventory below |
| 6. Class name, NEWS | Class kept. NEWS says partial lists combine and that the reported IDs are the lists sharing the two times, the group that holds the disagreement. The refusal message says the same |
| 7. Close evidence | Accepted list below, with what is done |

### Things the reviewer should know

- **The prepared resolver's detail path has no production caller.**
  `attr(members_at, "resolve")` is set at
  `R/availability-provider-prepared.R` and read only by this cut's test and
  two old spike scripts. Runs, sweeps and walk-forward read positions and
  members. So the only place a user sees attribution text is
  `ledgr_facts_resolve()`, through the reading resolver. I kept the detail
  path in step because the accepted proposal names both resolvers; whether
  it should exist at all is not this cut's question.
- **Interval fact IDs cannot be made collation-sensitive through the
  constructors.** ledgr generates them as `fact_` plus lowercase hex, which
  every collation ranks alike. The test therefore checks the public path
  with generated IDs, and checks the byte-order tie-break by handing both
  resolvers the same two rows renamed `p` and `Q`. Only rows written below
  the constructors could carry such IDs.
- **The reading resolver now decides state by clock group, the cursor still
  by header index.** For admitted data these agree, because an admitted tie
  cannot hold a member outside its complete list. The test compares the two
  on every case.
- **Loops left as they were:** the reading resolver's loop over interval
  rows and its per-instrument assembly of the result, and the cursor's
  advance per eligible header. None is new, and none was changed.

### Attribution text that changes, and where it is stored

| Where | Before | Now |
| --- | --- | --- |
| `ledgr_facts_resolve(, "membership")`: `rows$evidence_ids` and the `support` list, member asserted by one set | `set:x\|fact:y` | `fact:y\|set:x` |
| Same, member asserted by several sets tied on both clocks | one set and its row, chosen by set name | every asserting set and row, in byte order |
| Same, omission by tied complete sets | one set | every tied complete set, in byte order |
| Same, omission by one set; interval states | `set:x`; `fact:y` | unchanged |
| The prepared resolver's `winner` text | as the first three rows | as the first three rows; no production reader |

Stored: none. No table, result or run record holds membership evidence
text; `ledgr_results()` views do not carry it. The evidence table of a
resolution (`$evidence`) selects rows by ID and does not depend on the
order. No vignette or help page prints the text. No existing test pinned the
old order: `test-snapshot-native-evidence.R` compares sets, and the omission
in `test-fact-inspection-and-calendar-adapters.R` has one ID. The only
expectations changed are in this cut's own attribution test.

### Verified in round 1

DuckDB 2.0.1. Topic runs only.

| Check | Result |
| --- | --- |
| The two topic files, loaded from the worktree with debug on | 422 expectations pass, none fail |
| Eight further topic files that read membership facts, attribution or the condition reference, same loader | Pass (six of them: 900 expectations, none fail), except the fresh-process case named before, which needs an installed build |
| The same two files against the installed build of the reviewed commit `2cfe770c` | Two tests fail, as they should: provider preparation stops on the empty tie with the reviewer's `split()` error, and the two-universe seal refuses falsely |
| Four topic files against an installed build of `83ee2a8a`, among them the fresh-process topic | 849 expectations pass, none fail |
| Light scale look, 400 sets of 1,000 members (400,000 rows), single unpinned calls on installed builds. Not the cost record | Construction 3.2 s (integration `b5f06b03`: 3.5 s); public resolve 2.1 s (2.7 s); plan 0.18 s (0.24 s); first detail request 0.03 s. With an admitted tie of two equal lists: 3.1 s, 1.8 s, 0.22 s, 0.03 s. Both resolvers return identical text for all 1,000 members |
| Nine fixtures on the installed `2cfe770c`, before round 1 (`axis_2cfe770c.csv` on the audit branch) | The six disagreements refuse at construction under both collations. The three admitted fixtures give the same members, strategy inputs, fills and serial sweep under both. This run has the gaps finding 7 names; the probe is amended and the rerun on `83ee2a8a` is owed |

### Footprint

Four runtime files, against `a4813f38`: 209 lines added, 46 removed, net
163. The estimate was 60 to 90, and `2cfe770c` stood at about 150. Round 1
removed the eager attribution and the header loop and added two small bulk
helpers and the lazy cell index, so the net did not fall. By part: the
grouped check with its message, fields and comments about 73, its help text
about 14, the reading resolver 36 with the two helpers, the prepared
resolver 36, the seal call 4.

### Owed at close

The coordinator accepted this list. Heavy parts are booked through the
machine queue.

| Item | State |
| --- | --- |
| Exact installed green control | Done: the amended probe on the installed `83ee2a8a`, in the slot the coordinator granted (`axis_83ee2a8a.csv` on the audit branch). Result below |
| A tie after the run window, at construction and at seal | Done as tests: a tie dated 2031 refuses at construction, and two stored lists dated 2031 refuse at seal on a snapshot whose bars end in 2024 |
| Exact attribution text and its storage inventory | Inventory above. Exact text is tested; the probe now writes it unredacted beside the text built from the declared rows |
| Ordered callback IDs, times, prices and targets beside retained decisions | Done in the probe: the trading run writes each call and the retained decisions in one format and compares them |
| Two verified locales | Done: the test requires two different orders, and the probe stops unless a second collation ranks the set IDs differently |
| Admitted ties through run, sweep (serial and two workers) and walk-forward | Done in the probe, for every admitted fixture |
| Fresh-process topic on the installed build | Done on `83ee2a8a`: passes |
| Cost record on 2,500 sets of 3,000 members, before and after, fresh serial processes | Owed, booked |
| Fact hashes, snapshot root, configuration and run identity for admitted data, before and after | Owed with the cost slot. The probe's snapshot hashes for the three admitted fixtures are equal on `4bbd890d` and `2cfe770c` |
| Whole suite with debug on, debug comparison, package checks | Owed, in the combined qualification |

### The installed green control

Nine fixtures on the installed `83ee2a8a`, DuckDB 2.0.1, under C (which
ranks `Set_B` before `set_a`) and `English_United States.utf8` (which ranks
them the other way). Judged on the six paths the proposal names.

| Path | Six disagreements | Equivalent sets, two partials, later-known control |
| --- | --- | --- |
| Facts constructed | Refused with `ledgr_fact_membership_tie_conflict` under both collations | Admitted under both |
| Resolved members, supporting evidence | not reached | Same members under both. The evidence text equals the text built from the declared rows, character for character: equivalent sets cite both rows and both sets per member, two partials cite each member's own row and set, the control cites the later list alone |
| Strategy was given | not reached | Same instruments on all 14 pulses under both. In the trading run the retained decisions equal the calls: time, instrument order, close and target |
| Fills | not reached | Same instruments under both |
| Sweep and walk-forward | not reached | Serial and two-worker sweeps end `DONE` with the same equity; the walk-forward's test fills name the same instruments; equal under both collations |

Snapshot hashes of the three admitted fixtures are unchanged from the
release build `4bbd890d` and from `2cfe770c`. The rows "record says,
reopened, caller SET default_order='DESC'" still refuse with
`ledgr_diagnostic_corrupt`, the control included. They belong to Cut 70 and
WS132 and are reported, not judged.

One correction to my own probe on the way: its first run compared numbers as
padded text and reported the control's retained decisions as different from
its calls. The values were equal. The probe now writes each number alone and
was rerun whole; the record is from that run.

## Correction after the round 2 re-check

Re-check `0b6be66f` (verbatim, appended to [close_review.md](close_review.md)),
patch `1aef1e81`. The re-check resolved findings 1, 2, 4, 5 and 6 and ruled
on the three handoff points: keep the prepared detail path; the renamed
interval rows are an adequate witness; the footprint is advisory. The
maintainer authorized this third correction round himself, limited to the
two blocking items (`maintainer_decisions_2026-12-29.md` on
`plan/release-v0.3.0`). Nothing else changed.

| Blocking item | What changed |
| --- | --- |
| Finding 3: `header_detail()` rescanned every header after each invalidation | Clock groups and their header spans are built once, on the first detail request, from the numeric clocks: headers are in clock order, so a group is a run of headers. An omission looks up the winning group and reads only its span |
| Finding 3: the ordinary plan computed a detail-only group vector | Removed. The plan keeps the numeric effective clock it had already computed beside the knowledge clock it already kept (one existing vector retained, nothing computed), because both clocks are needed to tell groups apart later |
| Finding 3: the width loop called R per citation position | Removed with its helper. Citations are collapsed once per returned cell in the prepared resolver's detail path, where they become text. The reading resolver returns the split list and collapses in its existing result assembly, as before |
| Finding 7: the probe compared padded text and grouped by sorted pulse keys | The trading run's calls and its retained decisions are compared as ordered rows of time, instrument, numeric price and numeric target: calls in the order made, decisions in diagnostic-sequence order, nothing sorted or grouped. The probe reports the row counts and one equality per column. Audit branch `223342f8` |

This replaces, in round 1 above: "the plan keeps one integer group code per
header", and the callback comparison in the installed green control, which
the re-check treats as superseded. The rest of that control (refusals,
members, evidence text, fills, sweeps, walk-forward) was not questioned and
is rerun with the booked evidence.

### Verified

| Check | Result |
| --- | --- |
| The two topic files and three membership readers' topics, worktree, debug on, DuckDB 2.0.1 | 932 expectations pass, none fail |
| Light scale look, 400 sets of 1,000 members, worktree | Both resolvers return identical text for all 1,000 members, with and without an admitted tie; first detail request 0.05 s. The machine was shared with other checks, so the other times say nothing |
| The amended probe, one admitted fixture on the installed `83ee2a8a`, written to scratch only | 14 calls against 14 decisions; time, instrument, price and target each equal row by row, under both collations |

Footprint after this round: 213 lines added and 46 removed in the four
runtime files, net 167 (round 1: 163). The width loop and its helper went;
the two lazy indexes and their comments came.

### Owed, to book as one evidence run after a pass

The installed green control on the six judged paths with the row-by-row
probe; the installed topics; the whole suite with debug on and the debug
comparison; the package checks; the identity comparison for admitted data;
the cost record on 2,500 sets of 3,000 members.

## After the round 3 re-check: the evidence run

Round 3 re-check `13672a5b` (verbatim). It resolved finding 3 and accepted
`header_effective`. One item was left, in the probe: the callback numbers
still went through text. The maintainer disposed of it as a probe fix
inside the evidence run, with no product change and no further review round
on the product. Product code is as at `1aef1e81`.

**Probe.** The strategy prints the time and the instruments of each call
and appends its closes and its targets as binary doubles to a file named in
`params`. The probe reads them with `readBin()` and compares four columns
with the retained decisions, row by row, calls in the order made and
decisions in diagnostic-sequence order. Numbers are formatted only for the
displayed rows. An R object could not carry the values out of the strategy:
strategy preflight refuses a strategy that calls `getOption()` or captures
an object (`ledgr_strategy_tier3`), so a file named in `params` is the
channel.

**Evidence**, one booked slot, serial, on installed builds: before is the
integration build `b5f06b03`, after is `40343f75`. Record and commands:
`dev/audit/ws3_ws9/cut69_evidence/README.md` on `audit/ws3-ws9-v0.3.0`.

| Item | Result |
| --- | --- |
| Installed green control, six judged paths, two verified collations | The six disagreements refuse under both. The three admitted fixtures give the same members, evidence text equal to the declared rows, calls equal to retained decisions on time, instrument, price and target (28 rows against 28; 14 against 14 for the control), fills, serial and two-worker sweeps and walk-forward, equal under both |
| Installed topics, fresh-process case included | 4 files, 849 expectations, none fail |
| Identity for admitted data, before and after | 36 values equal: set headers, member rows, fact IDs, snapshot root, run ID, config hash, ledger, equity and decisions, for four fixtures |
| Cost, 2,500 sets of 3,000 members, two fresh runs per build | Before: construction 80.3 and 78.6 s, write and seal 102.0 and 99.1 s, peak 10,752 MiB. After: 77.9 and 84.8 s, 101.9 and 97.9 s, peak 10,756 MiB. The builds differ by less than two runs of one build do. Recorded on a shared machine, not gated: no material regression; a small one would not show |

Still owed: the whole suite with debug on, the debug comparison and the
package checks, in the next combined qualification.
