# Cut 69 and WS132: independent coverage and grouping review

Role: record. Type 1 review by a clean-context Claude reviewer, 2026-12-29.
I wrote neither proposal.

| Proposal | Verdict |
| --- | --- |
| Cut 69 (WS131, LDG-3456, MA1), `437a6030:dev/audit/ws3_ws9/cut69.md` | **PASS_AFTER_PATCHES** |
| WS132 (LDG-3458, MA2–MA4, inside Cut 64), `437a6030:dev/audit/ws3_ws9/cut64_ws132.md` | **PASS_AFTER_PATCHES** |

Neither proposal raises a design concern. Both carry the accepted
membership decisions, including the 2026-12-29 amendment. Cut 69 holds MA1
only and leaves out commit-time verification. WS132 holds MA2–MA4 in full,
including the mandatory commit-time comparison. All findings are coverage,
witness and coordination patches.

## What I read and checked

- The two proposals at `437a6030` on `origin/audit/ws3-ws9-v0.3.0`.
- `origin/integration/v0.3.0`: the maintainer decisions, the patched
  synthesis and its final review.
- `origin/plan/m1-v0.3.0`: `dev/audit/m1/release-lead.md` and
  `dev/audit/m1/ws126-format.md`.
- `origin/plan/release-v0.3.0:dev/release/v0.3.0/coordination.md`.
- The Cut 70 proposal and inventory at `437a6030`
  (`correctness_b_proposal.md`, `correctness_b_inventory.md`).
- The investigation A probe and `observations/axis_4bbd890d.csv`, the
  commitment prototype, cost CSVs and the WS132 preparation CSVs.
- The Cut 43 protocol gates.
- The integration source at `b5f06b03`. This is the published tip, and the
  worktree matches it.

The 15 cited `R/` files have no diff between the release build `4bbd890d`
and `origin/integration/v0.3.0`. Both proposals claim this, and it holds.

## Coverage map

| Accepted element | Where it lands | Status |
| --- | --- | --- |
| MA1: group by universe and both resolved clocks; partial-only union; complete lists must be equal and partials contained | Cut 69, "The rule" | Carried |
| MA1: precedence, intervals and missing-knowledge policy unchanged | Cut 69, "The rule" | Carried. "Joins no group" is a reading of "both resolved clocks" plus the preserved missing-knowledge policy. Such rows never become applicable (`R/availability-provider.R:76-77`, `R/diagnostic-decoder.R:231`). Approving the proposal settles that reading |
| MA1: one grouped check at construction, after civil resolution, and at seal; whole bundle, including out-of-window ties | Cut 69, "One check, two callers" | Carried |
| MA1: `ledgr_fact_structural_conflict` subclass with universe, clocks and set IDs | Cut 69, "Refusal" | Carried |
| MA1: attribution to all applicable declarations, byte order, locale `order()` removed in both resolvers | Cut 69, "Attribution" | Carried. Two sites are missing from the anchors (C2) |
| MA1: vendor priority deferred | Cut 69, "Not in this cut" | Carried |
| Decision 5: Cut 69 holds MA1 only; no commit check | Cut 69, "Not in this cut" | Carried |
| Decision 5: interim builds establish no correspondence evidence | Cut 69, "Interim" | Carried. One sentence needs a qualifier (C4) |
| MA2: required column, 64 lowercase hex, format check, header key and append | WS132, "Stored" | Carried |
| MA2: framing, vectors, empty-list digest, fixed and held-only headers | WS132, "Stored" | Carried. Precision is weaker in two places (W9) |
| MA2: capture at P2 before the callback, typed buffer, reuse only on a known-identical prefix, bounded flush, no-trace sinks | WS132, "Captured" | Carried |
| MA3: commit comparison inside the existing axis statement, with association, uniqueness and contiguity checks | WS132, "Verified" 1 | Carried. The empty-dictionary encoding is missing (W2) |
| MA3: full, selective, empty-selective and point reads, including the stored-row point; an independent branch; cache proves nothing; byte-exact SQL | WS132, "Verified" 2 and "Byte-exact SQL" | Carried |
| MA3: R availability projection, before filter or join, read-only | WS132, "Verified" 3 | Carried. Header scope and non-header times are missing (W3) |
| MA3: held suffix; refusal class; resource-exhaustion class kept | WS132 | Carried |
| MA3: the proof boundary (a shared resolver defect or a coordinated rewrite is outside the proof) | none | Missing (W8) |
| MA4: rollback, retained incomplete prefix, attempt replacement, committed recovery for DONE and INCOMPLETE before replay, repair or status | WS132, "Verified" 4 and "Lifecycle" | Carried |
| MA4: codec 3 to 4; WS126 owns the marker, version set and fixtures; older stores refuse; no migration; rebuild goes through MA1 | WS132, "Stored" and "Transition" | Carried (W11 wording) |
| Decision 4: all eight Cut 43 gates, no new gate, read-side cost and memory before format freeze | WS132, "Cost" | Carried. The schedule and the exposed gates are not explicit (W6). The fallback conflicts with MA3 (W5) |
| Decision 5: equal-width reproduction and positive control as WS132 acceptance | WS132, "Acceptance control" | Carried |

Nothing is misplaced between the two proposals. Neither widens scope
beyond the accepted decisions. Cut 69 adds one classed condition, which
the synthesis provides for. WS132 adds only the accepted column and codec
rule.

## Code anchors spot-checked (21) on `b5f06b03`

| Anchor | Claim | Result |
| --- | --- | --- |
| `R/availability-facts.R:1054` | civil resolution calls settle | Holds (1066) |
| `R/availability-facts.R:1167-1190` | snapshot branch sorts headers without an ambiguity check | Holds (radix sort, no check) |
| `R/availability-facts.R:1253` | exact-time build calls settle | Holds (1260) |
| `R/availability-persistence.R:243` | seal reads back stored declarations | Holds (244, 272) |
| `R/availability-provider.R:79-83` | locale `order()` on headers | Holds |
| `R/availability-provider-prepared.R:59` | locale `order()` on headers | Holds |
| `R/availability-provider-prepared.R:184-213` | single-winner header detail | Holds |
| `R/db-schema-current.R:483-490` | `run_diagnostic_pulses` DDL | Holds |
| `R/diagnostic-codec.R:6` | codec rule `3L` | Holds |
| `R/fold-loop.R:413` | P2 decision IDs | Holds |
| `R/availability-provider-prepared.R:566-609` | members, then held nonmembers | Holds (569-586) |
| `R/fold-loop.R:886-889` | bounded header flush | Holds |
| `R/diagnostic-decoder.R:470-515` | whole-trace axis statement | Holds. It checks extent, orphan, order, sequence and closes only |
| `R/diagnostic-decoder.R:634` | reconstructing statement | Holds (`ledgr_diagnostic_holds_cte`). Entry at 679 |
| `R/diagnostic-decoder.R:198` | `irank` under connection order | Holds |
| `R/diagnostic-decoder.R:228` | set `rk` under connection order | Holds |
| `R/availability-results.R:538`, `:631`, `:758` | declared, bar-native and explanation | Hold |
| `R/derived-state.R:22` | committed recovery | Holds, but the check belongs in `ledgr_rebuild_derived_state` (W10) |
| `R/run-resume.R:61-81` | attempt clear includes headers | Holds (68) |
| `R/store-gate.R:13` | codec rule in the binding set | Holds |
| `R/availability-diagnostic-writer.R:193-199`, `R/output-handler.R:136` | writer passes header fields through | Holds. "No change" is right |

The numbers also reproduce:
- Investigation A: 6 fixtures refuse and 3 are admitted, from `probe.R`
  lines 37-48 and `axis_4bbd890d.csv`.
- The prototype: 14 of 14 headers.
- The cost table: 0.034 s and 32.5 MiB; 0.115 s and 91 MiB; 0.747 s and
  528 MiB over counts.
- The preparation figures: 757 headers, 44 lists, a 22,223-row dictionary,
  0.065 s against 0.054 s, 0.219 s validation, one damaged digest counted
  as one.

## Cut 69 findings

**C1 · Shared files are not "none".** The proposal says "none claimed by
another cut" (`cut69.md:113`). Cut 70's inventory marks the availability
relation discovery at `R/availability-persistence.R:102-111` PROTECT
(`correctness_b_inventory.md:63`). That is the read
`ledgr_snapshot_validate_availability_for_seal()` depends on (`:244`). The
hunks differ, but the file is shared and the order must be stated.

Replace `cut69.md:113-116` with:

> Shared files: `R/availability-persistence.R` with Cut 70, which makes the
> relation discovery at lines 102-111 byte-exact. Cut 69 edits only the seal
> validator. The work is hunk-level, and whichever cut lands second rebases.
> `R/availability-provider-prepared.R` with WS132, which later adds the
> same-prefix signal to the decision view. Cut 69 lands first. Cut 69 touches
> no other cut's file.

**C2 · Two locale-sensitive tie-breaks the rule removes are not anchored.**
Interval `fact_id` order is locale `order()` in both resolvers:
`R/availability-provider.R:104-108` and
`R/availability-provider-prepared.R:75`. The synthesis cites the second.
The single-header state that attribution must widen sits in
`ledgr_membership_advance_prepared_header()`
(`R/availability-provider-prepared.R:23-52`).

Replace `cut69.md:54-56` with:

> ([resolver headers](../../../R/availability-provider.R#L79-L83) and
> [intervals](../../../R/availability-provider.R#L104-L108);
> [prepared headers](../../../R/availability-provider-prepared.R#L59),
> [intervals](../../../R/availability-provider-prepared.R#L75),
> [header advance](../../../R/availability-provider-prepared.R#L23-L52) and
> [header detail](../../../R/availability-provider-prepared.R#L184-L213)),

**C3 · The green control must exclude the probe paths Cut 69 does not
repair.** On the release build, every fixture's rows "reopened, caller SET
default_order='DESC'" refuse, the three admitted fixtures included. The
`nocase` rows return other instruments for several fixtures
(`axis_4bbd890d.csv`, for example the `equivalent_sets` and `two_partials`
DESC rows). Those rows belong to Cut 70 and WS132 and will still fail after
Cut 69. Unless the proposal says so, a reviewer reading the probe either
calls Cut 69 red or quietly drops rows. Admitted fixtures already differ in
attribution under the two collations: `equivalent_sets` cites `set_a`
under C and `Set_B` under English. That makes the attribution change a
real, failable part of green.

Insert after `cut69.md:85`:

> Green is judged on these probe paths only:
> - "facts constructed";
> - "resolved members" and "supporting evidence";
> - "strategy was given";
> - fills;
> - sweep and walk-forward;
>
> each under both R collations. For the three admitted fixtures,
> "supporting evidence" must name every tied declaration in byte order under
> both collations. The paths "record says, reopened, caller SET ..." and
> "record matches the strategy" stay with Cut 70 and WS132. They are
> reported, not judged here.

**C4 · Qualify the SQL-rank sentence so it cannot read as interim
correspondence.** `cut69.md:64-66` says the SQL rank "can no longer change
membership". That is true for ranks among admitted ties under default
settings only. Caller settings still change the decoded axis until Cut 70
and WS132 (C3 rows).

Replace with:

> After this cut, under default settings, the SQL rank among tied sets no
> longer changes membership, because admitted ties do not depend on order.
> This is not correspondence evidence. Caller settings and the stored
> commitment are Cut 70's and WS132's.

**C5 · The cost witness cannot fail as written.** "Adds no measurable
construction or seal time" (`cut69.md:95-97`) has no record or threshold,
and the project does not gate speed in tests.

Replace with:

> Cost, recorded and not gated: construction and seal time on a wide input
> (2,500 sets of 3,000 members, no tie), before and after, in fresh serial
> processes. Review confirms the check groups headers first and has no
> R-level loop over sets, instruments or pairs. A material regression
> returns to the maintainer.

**Observation, no patch.** `R/history-substrate.R:899` orders interval
`fact_id` with locale `order()` to count history segments. Only the
segment-limit guard uses this order, and MA1 names only the two resolvers.
It is outside Cut 69. The release lead may route it separately.

## WS132 findings

**W1 · The shared-surface table has one stale row and lacks Cut 70.**
- M1's reply says "WS126 needs **no fold-loop hunk**"
  (`plan/m1-v0.3.0:dev/audit/m1/ws126-format.md`, "Shared surfaces"). Yet
  `cut64_ws132.md:193` lists WS126 against `R/fold-loop.R`.
- Cut 70 edits `R/store-gate.R`, `R/db-schema-current.R` and
  `R/db-schema-validate.R` before Cut 64, and WS126 rebases
  (`correctness_b_proposal.md` §6). Row 189 omits this.
- WS123's second file, `R/run-store.R`, is not mentioned.

Replace rows 189 and 193 and add one row:

> | `R/db-schema-current.R`, `R/experiment-store-schema.R`, `R/store-gate.R`, `R/db-schema-validate.R`, current-format fixtures and their test | Supplies the column DDL and expected catalogue rows | **Cut 70** first (pin and catalogue statements, before Cut 64); then **WS126** applies the marker, typed bindings and fixtures once, after both deltas |
> | `R/fold-loop.R` | Capture and the header field | None (WS126 needs no fold-loop hunk) |
> | `R/run-store.R` | None | WS123, Cut 70 |

**W2 · The SQL side must encode an empty dictionary as the empty digest,
not NULL.** In the current statement, a header with no epoch, or one with
no members, has `member_n = 0` through `COALESCE`
(`R/diagnostic-decoder.R:284-286`). A per-epoch digest relation joined the
same way gives NULL. A `<>` against NULL counts nothing, so a planted
non-empty digest on a held-only header would pass. The synthesis requires
"Treat a genuinely empty dictionary as the empty encoding" (MA3, Commit).

Append to `cut64_ws132.md:63-65`:

> A header whose epoch has no members compares against the empty-list
> digest, never NULL. A missing comparison operand counts as a mismatch.

Add to the shape witnesses:

> a held-only header with a planted non-empty digest refuses.

**W3 · Scope the R-view check to committed decision headers.** Codec rule
3 stores one header per nonempty decision block
(`R/diagnostic-codec.R:2-5`). The bar-native path reads every equity time
(`R/availability-results.R:640-643`). The declared path reads every
diagnostic time (`:557`). Some of those times have no header, and an
implementation that requires one there would refuse valid runs. The
synthesis says the two paths "verify at committed decision headers on their
respective scopes. At other times project the existing availability
semantics."

Replace `cut64_ws132.md:80-83` from "the view's ordered prefix" with:

> at each committed decision header in the view's scope, the view's ordered
> prefix against that header's digest, for the same run and pulse, in the
> same consistent read, before instrument filtering or the explanation join.
> At times with no header the view projects today's semantics. The bar-native
> path's prefix is the configured vector in configured order. Read-only; the
> caller's transaction stays the caller's.

**W4 · Read and recovery witnesses can pass without exercising the new
checks.**
- A cold read first runs `ledgr_diagnostic_require_coverage()`
  (`R/diagnostic-decoder.R:684`, `553-616`). Its axis statement will carry
  the commit comparison, so a planted digest fault refuses there before the
  reconstruction's own branch runs.
- INCOMPLETE recovery already decodes through
  `ledgr_run_completion_require_stop()` (`R/derived-state.R:88-89`).
- After Cut 70, owned connections are pinned. A settings fault on them does
  not exercise byte-exact SQL.

Each surface therefore needs a state in which only its own check can
refuse, plus a control with that check removed.

Replace `cut64_ws132.md:167-179` (Reads, Faults, Lifecycle) with:

> - Reads: full, instrument-filtered, empty-filtered and point; a point
>   served from stored rows; the availability plane on both clocks; the
>   explanation. Each runs under each fault below, in a state where the
>   whole-trace validation cannot refuse first: the persisted-state proof
>   is warm, or the fault is applied after validation. Each has a control
>   with only that surface's check removed, which returns the wrong or empty
>   result. Run live, reopened and copied.
> - Faults:
>   - a setting changed between validation and decode, on a route the Cut 70
>     pin does not cover (a supplied connection), or with the pin disabled;
>   - SQL held correct while the R view is faulted;
>   - keys that differ in bytes but collate equal;
>   - a changed interior header;
>   - missing or malformed digests;
>   - a digest of another list, pulse or run.
> - Lifecycle:
>   - a retained stopped prefix; fold rollback; attempt replacement;
>   - status publication interrupted after a committed fold, then recovered
>     with no strategy call and the digests intact;
>   - a planted wrong digest refused before replay, repair or status write,
>     for DONE and INCOMPLETE;
>   - for DONE, a control with only the recovery check removed shows replay
>     and publication proceed.

**W5 · The batching fallback conflicts with MA3, and the plan's bound is not
named.**
- MA3 requires "one comparison in the existing axis statement, without an
  extra commit-time validation query".
- For reads, MA3 says "a cache hit or another statement carries no proof
  about the reconstruction here".
- `cut64_ws132.md:128-130` offers batches that "cost statements" as a
  fallback the workstream may take on its own.
- Synthesis §5.4 asks the spec cut to choose the reduction plan and its
  working-set limit.

Replace `cut64_ws132.md:126-132` with:

> - **Plan.** One aggregation fused into the existing axis statement, and the
>   same in each reconstructing statement. Working set: the used dictionary,
>   about 0.3 million rows on the registered long window. Bound: the 1,536 MiB
>   validation-peak gate. Measure it on the registered unscheduled Sharadar
>   cells before the code is finalized.
> - **If it does not fit:** the measured result returns to the maintainer
>   before the format is frozen. Batching within a statement is allowed. Any
>   added commit-time statement, or any proof outside the reconstructing
>   statement, needs a new disposition. The 90 MiB per million rows figure is
>   input to that decision.

**W6 · Name the gates most exposed and fix when the read-side evidence is
due.** Every reconstruction re-verifies, because a cache proves nothing
there. The ratio gates are therefore the most exposed:
- first full and first history at 1.05;
- later history at 1.05;
- later full at 1.60;
- the 1.00 s and 2.00 s decision gates.

The final review's FR4 says the same. Decision 4 asks for *integrated*
read-side cost *and memory* before format freeze. The proposal's "Also
measured" list (`:151-155`) names reads without memory and gives no
trigger.

Append to the Cost section:

> All eight gates are judged on the integrated Cut 64 candidate (WS126,
> WS132, Cut 69 and Cut 70 together), before WS126 fixes the format marker.
> The read-side ratio and decision gates are the ones the per-read proof
> moves most. Each read cell records time and process peak. A missed gate
> returns to the maintainer with the record before freeze.

**W7 · Say the checks run in production.** AGENTS.md allows debug-only
checks for internal hand-offs. The maintainer made this comparison
mandatory, so it is a contracted refusal.

Append to "Refusal" (`:100-102`):

> Every check in this workstream is a contracted refusal and runs with debug
> off. The acceptance control and the read faults run with debug off, and
> once with debug on.

**W8 · Carry the proof boundary into the contract text.** The synthesis
states it (MA3, last paragraph). It asks the maintainer to confirm it (§6),
and the decisions accept the synthesis as bound.

Add after "Refusal":

> - **Proof boundary.** The digest proves correspondence between the producer
>   and each reconstruction, including equal-width substitution and
>   reordering. It assumes intact producer evidence and correct capture and
>   checking. A wrong answer shared by both resolvers is Cut 69's authority
>   witnesses' subject. A coordinated rewrite of evidence and inputs is
>   outside it. The contract amendment says so.

**W9 · Framing and fixed-universe precision.**
- "The decimal byte length" drops "shortest", so leading zeros are not
  ruled out.
- `LF` is not defined.
- The bar-native clock is not named for fixed universes.

The vectors would catch most of this, but the contract text should be exact.

Replace `cut64_ws132.md:31-37` with:

> where `F(id)` is the shortest unsigned ASCII decimal of the byte length of
> the ID's UTF-8 bytes, ASCII `:`, and those bytes, and `LF` is byte `0a`.
> IDs exactly as handed to the callback, in that order. No case folding, no
> normalization. The synthesis pins five vectors; the empty list is
> `9a1efa23…86bd2`.
> - A fixed-universe header, on either clock, carries the digest of the
>   configured vector in configured order.

**W10 · Re-anchor recovery and capture.**
- The recovery anchor (`:85`) points at `ledgr_recover_run()`. The check
  belongs in `ledgr_rebuild_derived_state()`, after completion validation
  (`R/derived-state.R:78`) and the INCOMPLETE stop proof (`:88-89`), and
  before the first repair check (`:93`) and replay (`:110`).
- WS123 moves the source and calendar block into `ledgr_stored_run_clock`
  (M1 handoff, "Cut 70 overlap"), so the line will move.
- Capture cites P2 and the flush but not header assembly. The synthesis
  cites `R/fold-loop.R:1068` and `:1152`.
- The read site should also name the decoder entry and the stored-point
  shortcut: `R/diagnostic-decoder.R:679`, `:776-786`.

Replace `:84-88` with:

> 4. **On recovery of a committed run**
>    ([rebuild](../../../R/derived-state.R#L50), between
>    [completion](../../../R/derived-state.R#L78) and the
>    [first repair check](../../../R/derived-state.R#L93); re-anchored after
>    WS123 moves the clock block): the whole committed proof, in the recovery
>    transaction, before replay, repair or status publication. DONE and
>    INCOMPLETE. Recovery keeps the stored digests and never derives them.

Add [header assembly](../../../R/fold-loop.R#L1068) to "Captured". Add
[entry](../../../R/diagnostic-decoder.R#L679) and
[stored-point shortcut](../../../R/diagnostic-decoder.R#L776-L786) to
"Verified" 2.

**W11 · Do not pre-name the schema number.** M1 says "Fix the number at
coordinated Cut 64 review ... No number now"
(`release-lead.md`, reply to `8242680f`). `cut64_ws132.md:41-42` reads as
a choice.

Replace with:

> WS126 fixes the store schema number at the coordinated Cut 64 review (the
> synthesis expects 137 if 136 is still the predecessor).

## Grouping and dependencies

- **Cut 69 is independent of Cut 64.** It changes no format, identity or
  signature. It needs nothing from WS132 and lands first (queue item 4).
- **WS132 needs Cut 69** for the witness that an ambiguous rebuilt source
  refuses, and for hunk order in `R/availability-provider-prepared.R`. Both
  are stated. It needs Cut 70 and WS123 only for file order in
  `R/derived-state.R` and the format files, stated after W1. Its
  byte-exact decoder SQL does not rely on Cut 70's pin. Cut 70 relies on
  WS132 for the decoder statements (`correctness_b_proposal.md` §§3, 6).
  The two proposals agree on this.
- **WS132 rides inside Cut 64.** WS126 applies the one marker, typed
  bindings and fixtures, and neither selects a version alone. Separate
  Type 1 reviews come first, then joint qualification, with each damage
  type refusing while the other's evidence is intact (`:214`). This
  matches M1 and `ws126-format.md`.
- **Overlaps after the patches:**
  - Cut 70: shared SQL (WS132 owns the decoder), format files,
    `R/derived-state.R`, `R/availability-persistence.R` (C1).
  - WS123: `R/derived-state.R`; `R/run-store.R` none.
  - WS126: format files and fixtures.

  Each is named with its order.

## Scope

- No new gate, register, export or ticket authority in either proposal.
- Format change: only the accepted column and codec rule, applied once by
  WS126.
- Interim claims: Cut 69 records the interim limitation, and C4 removes
  the one sentence that could read as interim correspondence. WS132 makes
  no claim for pre-Cut 64 builds.

## Still for the maintainer

- Approve both proposals with the patches.
- Confirm the reading that declarations without a resolved knowledge time
  join no tie group.
- Under W5, any multi-statement fallback is a new disposition and not a
  workstream choice.
