# Diagnostic Records Amendment: Seed v2

- Author: Claude, 2026-12-12, at the maintainer's request
  ([macro plan WS17](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12),
  revision 27).
- Status: seed v2. The maintainer names the review mode.
- Historical input since 2026-12-13: the
  [accepted synthesis](rfc_diagnostic_records_v0_2_3_synthesis.md) decides D1, D4, D5, D8
  and the default. This seed is not implementation authority.
- Revised by Claude on 2026-12-13, before any review, after the memory
  measurement of that day and the maintainer's "okay we have to tackle this.
  this is obviously a bad design". Section 1 gains the memory figures, D4
  changes its recommendation, D8 is new, and Sections 4 and 6 follow.
- Revises [seed v1](rfc_diagnostic_records_v0_2_3_seed.md) after the
  [Type 2 response](rfc_diagnostic_records_v0_2_3_response.md). D3 is
  accepted and implemented
  ([D3 synthesis](rfc_diagnostic_records_v0_2_3_synthesis_d3.md)) and is not
  reopened. This seed covers D1, D2, D4, D5 and v1 Section 4. It withdraws
  D6 and leaves D7 where it is (Section 5).
- Code citations resolve at `1fface52`. Evidence: the
  [probe and its output](../../../dev/spikes/diagnostic_records/seed_v2_probe/results.txt)
  (aggregates only), the
  [memory probes and their output](../../../dev/spikes/diagnostic_records/seed_v2_probe/check_results.txt)
  of 2026-12-13 (build `131f0c71`), and the profile figures of the Cut 41
  investigation that WS17 records.
- The logical trace, its sequence numbers and every public read stay exactly
  as today. Only the stored form changes.

## 1. What is different since v1

**The fold already works from counts.** Since the lean core, the loop builds
no hold row. After the last pulse, `loop_expand` (`R/fold-loop.R:946`)
turns every decision cell that is neither an explicit row, a clean fill nor
a rejection into a hold row, only so that it can be stored
(`R/fold-loop.R:1020-1062`). D2 is therefore done in substance.

**The fold owns exact positions.** Hold rows take their position from the
book net recorded after each position change, "never a sum of deltas"
(`ledgr_facts_moves`, `ledgr_facts_positions_at`, `R/fold-facts.R:221-250`).
This is the exact position owner the response asked for. It exists in the
fold and is not stored.

**What a run stores today** (probe, one run each, momentum with 10 holdings):

| Run | Compact rows | Fills | Zero holds | Open-position holds | Store growth |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dense, every pulse | 75,591 | 4,603 | 70,162 (92.8%) | 826 | 9.7 MiB |
| Sharadar, month starts | 172,574 | 4,458 | 168,034 (97.4%) | 82 | 22.7 MiB |
| Sharadar, every pulse | 3,619,427 | 74,638 | 3,542,315 (97.9%) | 2,474 | 307.2 MiB |

A zero hold is an instrument on the decision axis that is not held and not
wanted: target 0, position 0, valued at the current close.

**What it costs.** On the Sharadar run that decides at every pulse:

- Publication: building and writing the compact rows took about 3.7 s, and
  reading the trace back for the summary and the check before commit about
  2.8 s, of a 43.1 s profiled run. On the month-start run the same two
  steps took 0.1 s and 1.0 s of 17.6 s.
- Disk: the table's data is about 36 MiB of the 307 MiB. The rest is
  presumed to be its two keys and one index; they were not measured
  separately.
- Reads: a read validates the trace before it decodes
  (`ledgr_diagnostic_require_coverage`, `R/diagnostic-decoder.R:285`), and
  that validation scans the whole logical trace. In one session, in this
  order: a whole-history explain took 10.0 s, a one-time explain 3.9 s, the
  full table 2.4 s (3.8 million rows, 593 MiB in R). On the month-start
  run: 2.0 s, 0.9 s, 0.2 s.
- Memory: the validation sets the run's peak. On the every-pulse run the
  process's peak stays at or below 1.5 GiB until publication. The validation's
  queries then raise it to 5.6 GiB; the decision-order query
  (`ledgr_diagnostic_decision_order_bad`, `R/diagnostic-decoder.R:137`)
  alone adds 3.0 GiB in 2.3 s. R's heap peaks at 1.1 GiB, so the rest is
  DuckDB's working memory. On the month-start run the same query sets the
  peak, at 1.9 GiB. A run calls the validation three times: at registration
  and restart on the still empty trace (0.2 s each; the first raises the
  peak by 0.2 to 0.3 GiB) and at publication.
- A first read of a stored run pays the same validation. On its own in a
  fresh process it takes 3.0 s and 5.2 GiB on the every-pulse run, and 0.6 s
  and 1.1 GiB on the month-start run. About 1 GiB of it therefore does not
  depend on the number of stored rows.
- A DuckDB memory limit does not bound it. With a 1 GB limit the validation
  passes at a 1.9 GiB process peak; with 512 MB it refuses with
  `ledgr_diagnostic_resource_exhausted`. On one thread it takes 3.3 GiB and
  13 s.
- Running the decision-order query over ranges of pulses bounds its memory
  but not its time: 1,184 MiB and 6.9 s in 8 ranges, 785 MiB and 17.4 s in
  29, 663 MiB and 48.8 s in 145, against 5,207 MiB and 2.9 s in one. Each call of
  today's query carries a fixed cost of about 0.3 s.

**A storage fault scales with these rows.** DuckDB 2.0.1 intermittently
produces a compressed null-marker segment it then rejects, for exactly this
table's layout. WS17 records it. Fewer rows reduce the exposure; they are
not the fix, and the fix is not part of this RFC.

## 2. The response's findings

| Finding | Disposition in v2 |
| --- | --- |
| D2 needs path-specific treatment; equal target and position does not mean clean | Met by the lean core: a hold is only a cell with no explicit row, clean fill or rejection, and a stopped pulse or scheduled skip has none (`R/fold-loop.R:198`, `:1026-1031`), under the contract's clean-form rule. No change proposed. |
| D1 needs an exact position owner (the 0.20000000000000004 case) | Avoided for zero holds, whose position is exactly 0 (D1). For holds of open positions the owner now exists in the fold; whether to store it is question 3. |
| Placement by "the next stored row" is fragile; add a sequence base and axis extent | Adopted (D1). |
| D4's count rule omits clean-fill decisions | Corrected in D4, which v2 no longer recommends on its own. |
| D5's read cost is not shown | Still not shown. Section 1 gives today's cost on the large run as the baseline; question 5. |
| D6 cannot be derived from cash and events | Accepted. D6 is withdrawn; the reconciliation row stays. |
| Physical consumers: sequence numbering, restart clearing, stop queries | Carried as obligations in D5. |
| Keep the full logical trace by default for now | Kept (Section 4). |

## 3. Proposed decisions

**D1. Zero holds are stored as one certificate per decided pulse.** For each
pulse with decision cells, the run stores the pulse time, the sequence
number before its first decision cell, the number of cells, and the number
of zero holds. It stores no row for a zero hold. Everything else stays a
stored row: clean fills, holds of open positions, and every explicit row.

A reader rebuilds a pulse's zero holds as the cells of its decision axis
that have no stored decision row. Each rebuilt row is determined: target 0,
position 0 before and after, price the sealed close at that time, source
`current_close`, age 0, sequence number the base plus the cell's ordinal,
decision order from the ordinal and the instrument's run position
(`R/fold-loop.R:1047-1056`). The reader refuses the store as
`ledgr_diagnostic_corrupt` when the rebuilt count differs from the
certificate, when the cells do not add up to the stored extent, or when a
rebuilt cell has no sealed close.

Why this is exact where v1's D1 was not: today's validation already proves,
for every stored hold row, that its price equals the sealed close, that its
target equals its position, and that its place follows from the axis
(`R/diagnostic-decoder.R:375-448`). The one field it cannot check is the
position itself. For a zero hold that field is 0 by the rule, and the fold
decides it from its own exact net.

**D2. No further decision.** Implemented by the lean core.

**D4. The run does not read its own trace back (recommendation changed on
2026-12-13).** The first draft of this seed kept the read-back before
commit, because after D1 it reads about 2% of today's rows on the large run
and because it caught every bad segment of the storage fault before it was
committed. The memory figures change that: the validation costs about 1 GiB
whatever the row count, it sets the peak of both runs measured, and it runs
three times per run. Proposed:

- The summary comes from the fold's own counts. Decisions are explicit
  decision rows, clean-fill decisions, stored holds and certified zero
  holds; decision times include every certified pulse.
- Registration and restart write the empty trace's summary directly and
  validate nothing.
- At publication the full validation runs in debug mode only. It checks the
  writer's own output, an internal hand-off under the fold-core rule of
  `AGENTS.md`, and the suite runs with debug on.
- Every read still validates before it decodes, so a corrupt store is still
  refused before any result is shown.

What this gives up: a store that was damaged between the append and the
commit is found at the first read, not when the run ends. That is the case
the storage fault produced, and Cut 42's stopgap is today's protection
against it. Whether a cheap read-back should stay in production for it is
question 6.

**D5. One decoder; zero holds are generated on read.** The logical view
gains a branch that generates zero holds from the certificates, the decision
axis and the sealed closes. A one-time explain generates only its pulse.
The validation checks certificates and stored rows without generating every
hold. With the format change: sequence numbering accounts for certified
cells, restart clears the certificate table with the other evidence tables,
the codec rule and store versions bump, and older stores refuse.

**D8. The validation's memory does not grow with the run (new on
2026-12-13).** A read validates what it is about to decode, and the working
memory of that validation is bounded by a stated number of pulses, not by
the length of the run or the width of the axis times the run. The same
refusals stay: every stored row and every certificate is still checked
before the first row is returned, and a failure is still
`ledgr_diagnostic_corrupt`. The probe shows that slicing today's queries is
not enough, because each call repeats a fixed cost (the membership states
and the sealed-bar lookups are rebuilt per call). The implementing cut
rewrites the validation so that the run-wide inputs are prepared once and
the per-row work goes range by range. The reserved follow-up LDG-3210
(macro WS9) names this cost; whether WS17 takes it over is the maintainer's
decision.

**Section 4 of v1: the trace stays on by default.** With D1 the default
stores about 2% of today's rows on a run like the large one. Making the
trace opt-in remains a product decision for the maintainer; nothing here
needs it.

## 4. Expected effect (estimates, not measurements)

On the Sharadar run that decides at every pulse, D1 would store about
77,000 compact rows and 7,213 certificates in place of 3.6 million rows. By
row count, store growth would fall from about 307 MiB to something near the
month-start run's 23 MiB, and the 3.7 s of building and writing would mostly
go. A strategy that keeps a broad book without trading daily keeps one
stored hold per held name per decided pulse; for it D1 saves the unheld
share of the axis only.

Memory, from the month-start run's figures: with D1 alone the every-pulse
run's validation would cost about what the month-start run's does, so its
peak would be near 1.9 GiB in place of 5.6 GiB, and a first read near
1.1 GiB in place of 5.2 GiB. With D4 a run's peak would be set by snapshot
verification and feature preparation, 1.2 to 1.5 GiB on this snapshot. D8
is what holds for the broad book, where D1 removes few rows, and what takes
the fixed 1 GiB off the first read.

## 5. Out of scope

D3 (accepted). D6 (withdrawn). D7, per-stage telemetry, which stays open on
the pipeline row and is not part of WS17. Clean-fill rows, sizing rows and
scheduled-skip rows (as in v1). A workaround for the DuckDB fault and its
upstream report (maintainer decisions recorded under WS17). Sweeps, which
store no trace. Strategy replay on read, rejected by the durable-records
synthesis.

## 6. Questions for the response

1. Is D1 exact on every path that produces a hold today? In particular: can
   a hold's position be a negative zero, and does any path give a
   zero-position cell a price, source or age other than the current close's?
2. Where does a reader get a pulse's decision axis? Derived from the sealed
   membership facts on read (no extra storage; the validation already
   computes each stored row's expected place this way), or stored once per
   distinct axis and referenced by the certificates (more storage, a simpler
   reader). Which is exact and cheaper on membership exits, relisting and
   held non-members?
3. Holds of open positions: keep them as rows, or store the fold's exact
   position after each change and count them too? Measure a strategy that
   holds a broad book without daily trading, such as v1's crossover run.
4. Should fills and stored holds live in separate tables, so that no column
   is partly null? Which of the table's two keys and one index does a reader
   need, given that they appear to be most of the disk cost?
5. Can the D5 reader meet today's cost for the full table, a whole-history
   explain and a one-time explain on the large run, first read and later
   reads? Use the shared timing harness for the eventual gate.
6. D4: does any production path depend on the validation at publication
   beyond the storage-fault case? Is a cheap read-back worth keeping in
   production for that case, and which of today's queries would it be?
7. D8: can the validation prepare the membership states and the sealed-bar
   lookups once and check the rows range by range, with the same refusals,
   at a peak that does not grow with the run and at about today's time?
   Measure it on the every-pulse run and on a broad book. What is the
   about 1 GiB that today's validation costs on the month-start run?
8. May a point read (a one-time explain) validate only what it decodes, or
   must every read prove the whole trace first, as today?
