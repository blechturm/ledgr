# Read cost of the Cut 64 candidate: release lead's check of the localization

Date: 2026-12-30, 02:15 (commit time; an earlier version of this line said "about 02:50", an estimate that ran ahead of the clock). Subject: WS3/WS9's diagnostic note
`dev/audit/ws3_ws9/cut43_gate/localization.md` on `audit/ws3-ws9-v0.3.0`
at `0010bd1a`. The note has no standing as gate evidence. This check reads
its attribution against the product code and its tables against its raw
files. No R was run for it.

## Result

The attribution holds on both points. The cost arrives with Cut 64, in the
read paths of LDG-3458 (WS132). It is not in the cuts integrated before
Cut 64 and not in the format step (LDG-3449).

## What was checked

| Claim of the note | Checked against | Result |
|---|---|---|
| A decision read now always runs the hold-generating statement with its proof | `R/diagnostic-decoder.R`, `c9ee62fb` against `ab5e0794`: the base answers one cell whose decision is stored from the stored row ("no axis is resolved for a hold"); the candidate removes that branch | Holds |
| A history read checks every decision pulse's view in R | `R/availability-results.R`, same pair: the per-pulse loop of `ledgr_backtest_availability_declared` calls `ledgr_availability_view_flags` and `ledgr_availability_require_view` once per pulse; indexes and the digest are reused across identical pulses, the comparisons are not | Holds |
| Integration without Cut 64 is not distinguishable from the base | `localize_reads.csv`: later history 2.66 to 2.85 s base, 2.74 to 2.92 s integration, 3.21 to 3.49 s candidate; later decision 0.80 to 0.81, 0.75 to 0.78, 1.08 to 1.13 s | Holds |
| The R check costs about 0.4 s per history read | `localize_switch.csv`: 3.44 and 3.30 s as built, 2.99 s with both parts off (first instrument) | Holds, approximate |
| Neither cost has a cold share | Gate record, `read_cells_by_part.csv`: first and later reads carry the same increase | Holds |

## What the note does not settle

- **The split inside the history read** rests on one process with the
  checks switched off; its noise is about 0.1 s.
- **About 0.1 s of the history increase is not separated.**
- **The second instrument's smaller increase in the gate window** (+0.25 s
  against +0.46 s) is not explained.
- **All diagnostic times were taken under the Balanced plan,** about a
  quarter longer than in the window. Differences between builds are read,
  not absolute times.

## What it means for the two gates outside their limits

Both are history reads (gates 5 and 7). The decision read is slower by
0.19 s but inside its gate (0.871 s against 1.00 s).

**Corrected at 02:21.** The first version of this section compared the
switch-off run (2.99 s) with the base's fresh-process median (2.79 s) and
gave a ratio of 1.03 to 1.07. WS3/WS9 pointed out that the switch-off reads
are repeated in one process and are not comparable with fresh-process
medians. That comparison is withdrawn.

What the data support: the R check is about 0.4 s of the 0.5 to 0.6 s
increase, and about 0.1 s (plus or minus about 0.1 s) is not separated.
After a complete removal of the per-pulse cost the later-history ratio
would read somewhere between about 1.00 and 1.07 against a limit of 1.05.
**This diagnostic cannot say whether a repair of the R check alone brings
gate 5 inside.** The first-history gate has more room (the same remainder
on 3.2 s).

## The decision read is not open

The stored-row answer was removed because the accepted design requires the
proof on that read: "A point verifies the complete prefix at the requested
header, including a point served from stored decision rows"
(`rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md`,
MA3; checked in the candidate tree). Restoring it would need MA3 changed.
The gates do not need it: the decision read is under absolute limits and
inside them. The WS132 handoff had disclosed the 0.2 s.

## The history check and its measurement gap

The per-pulse R check comes from review round 1, finding 1, enlarged by
round 2's flag checks. WS3/WS9 measured the history read against the Cut 69
build once, before round 1 (later 1.06, first 1.10, "the two 1.05 history
gates are at risk"), and afterwards compared WS132 builds only with each
other. WS3/WS9 records that omission as its own. The release lead did not
ask for a base comparison after rounds 1 and 2 either.

## The label defect

WS3/WS9's note `label_defect.md` (`c46c4a67`): the work label's text lives
in its local store registry, not in the frozen protocol. Proposed
correction: one source text per sealed snapshot whatever the store schema.
It rests on reading the two stores as one work (equal snapshot root, 29 of
29 content digests equal); that reading is the maintainer's. Dry run: ten
cells on the candidate with the corrected registry, 10 of 10 labels equal
the A/A record's. A pass through the shared runner and checker was not
possible as preparation: the runner needs the timing power plan, and the
checker needs all eight pairs. It would take about twelve minutes on two
cells and needs the maintainer's word for the plan.

## Constraint on any repair

The maintainer's condition 4 for WS132 requires the membership proof in
every reconstructing statement, independent of the cache. A repair may make
the proof cheaper; it may not skip it. Both paths passed three review
rounds and the close review, so any change needs its own review and
witnesses, and a further correction on LDG-3458 is the maintainer's to
authorize.
