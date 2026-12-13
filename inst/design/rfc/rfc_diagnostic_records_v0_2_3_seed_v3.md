# Diagnostic Records Amendment: Seed v3

- Author: Claude, 2026-12-13, at the maintainer's request ("okay lets revise
  the seed. speed will have to come down a lot").
- Status: seed v3. The maintainer names the review mode.
- Historical input since 2026-12-13: the
  [accepted synthesis](rfc_diagnostic_records_v0_2_3_synthesis.md) decides D1, D4, D5, D8
  and the default. This seed is not implementation authority.
- Revises [seed v2](rfc_diagnostic_records_v0_2_3_seed_v2.md) after its
  [Type 2 response](rfc_diagnostic_records_v0_2_3_response_v2.md) (Codex,
  2026-12-13, **Revise before synthesis**). D3 is accepted and implemented
  and is not reopened. D6 stays withdrawn and D7 stays where it is.
- Scope: macro plan
  [WS17](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12).
  Code citations resolve at `131f0c71`. Evidence:
  [probe output](../../../dev/spikes/diagnostic_records/seed_v2_probe/check_results.txt)
  (aggregates only) and the response's own probes, which stay in scratch.
- The logical trace, its sequence numbers and every public read stay exactly
  as today. Only the stored form changes, and what the validation reads.

## 1. Two requirements from the maintainer

- **Memory.** A run's peak of more than 5 GiB is excessive (2026-12-13). The
  diagnostic validation sets it.
- **Time.** "Speed will have to come down a lot" (2026-12-13), said of the
  response's bounded validation, which cut memory to 655 MiB and took 7.9 s
  where today's takes 3.1 s.

Proposed as the gate the synthesis sets: on the every-pulse full-history
run the validation no longer sets the run's peak, and it takes well under a
second before commit and on a first read. Section 4 gives the measured
basis for "well under a second".

## 2. The response's findings

| Finding | Disposition in v3 |
| --- | --- |
| 1. v2's D4 is wrong. Only the diagnostic reader validates; equity, returns, fills, trades, ledger and run comparison return results from a run whose trace is damaged. The validation before commit is a production integrity boundary. | Accepted. The validation before commit stays in production (D4). v2's claim that every read validates is withdrawn. |
| 1, second part. The summary can come from the producer, if sizing totals keep their exact reduction order; the empty trace's summary can be written directly. | Adopted (D4). |
| 2. D1 removes nothing from a broad book (100 names held over 500 pulses: 50,000 rows, none a zero hold). Storing the fold's exact position after each change, and certifying every clean hold, needed 100 anchors there and reproduced each hold. | Adopted as the proposed stored form (D1), with v2's D1 as the fallback. The response asked for a comparison before settling; question 1 asks it to break the proposal. |
| 3. A bounded validation is feasible and refuses the four planted defects, at 7.9 s against 3.1 s. Its time and total memory are not established. | The maintainer rejects that time. v3 bounds the work by storing fewer rows, not by slicing (D8). Slicing stays available as a fallback. |
| 3, second part. One expression of the decision-order query, the session existence test (`R/diagnostic-decoder.R:259`), is redundant once association has passed, and accounts for much of the 1 GiB that does not depend on row count. | Adopted (D8). |
| Q1. Zero-position decisions with a mark that is not the current close exist (534 in the every-pulse run) and must stay explicit rows. No negative-zero hold was found; do not rely on SQL equality for the sign. | Carried into D1. |
| Q8. A point read must still validate the whole trace before it returns. | Adopted (D5). |

## 3. Proposed decisions

**D1. The store holds events, not cells.** A run stores: every explicit
row, as today; every clean fill, as today; one header per decided pulse
(pulse time, the sequence number before its first decision cell, the number
of cells, the number of clean holds); and one position anchor per change of
an instrument's holding (the fold's exact book net after the change, with
its pulse and its phase, P1 or P4, plus opening positions). It stores no row
for a clean hold, whether the position is zero or open.

A reader rebuilds a pulse's clean holds as the cells of its decision axis
that have no stored decision row. A rebuilt hold's position is the latest
anchor of its instrument: a P1 change up to and including its pulse, or a P4
change before its pulse; 0 when there is none. Its target equals that
position, its price is the sealed close at that time, its source is
`current_close` and its age 0. Sequence number and decision order follow
from the header and the cell's place on the axis, as in v2. The axis is
derived with the existing sealed point-in-time resolver, with retained
nonmember decision IDs appended in provider order
(`R/availability-provider-prepared.R:560`).

The positions come from where the fold already keeps them exact
(`ledgr_facts_moves`, `ledgr_facts_positions_at`, `R/fold-facts.R:221-250`);
no event is summed and no strategy runs on read. The response's fixture
reproduced every held position this way. Its writer and its refusals are
not built.

Fallback: if the anchors cannot be made exact on some path, holds of open
positions stay stored rows on that path and only zero holds are certified
(v2's D1).

**D2. No further decision.** Implemented by the lean core.

**D4. The validation before commit stays; the summary comes from the
fold.** The run validates what it stored before it commits, in production.
With D1 that is the stored events and the pulse headers. The summary is
reduced from the fold's own counts, with the sizing totals in today's exact
reduction order (`R/diagnostic-codec.R:69`) and never as sums of per-pulse
subtotals. Registration and restart write the empty trace's summary
directly and validate nothing.

**D5. One decoder; holds are generated on read.** The logical view
generates clean holds from the headers, the axis, the anchors and the sealed
closes. Every diagnostic read, a point read included, validates the whole
stored trace first and then decodes only what was asked for. The
persisted-state reuse and its transaction check stay
(`R/diagnostic-decoder.R:285`). Sequence numbering accounts for certified
cells, restart clears the new tables with the other evidence tables, the
codec rule and store versions bump, and older stores refuse.

**D8. The validation's cost follows the stored events.** It checks, with
the same refusal class as today: association and order for every stored row;
per pulse, that stored decision rows and certified holds add up to the
header's cells and that the sequence bases are contiguous; that anchors are
ordered and consistent with the fills and postings that caused them. It does
not generate holds. The session existence test is dropped where association
has already proved a bar at that time. Slicing by pulse ranges is not
proposed; it remains the fallback if a run with very many fills needs a
bound (question 6). The reserved follow-up LDG-3210 names this cost;
proposed: WS17 takes it over.

**Section 4 of v1: the trace stays on by default.**

## 4. What is measured, and what is not

Every-pulse full-history Sharadar run (3,619,427 compact rows; 74,638 of
them fills) and the month-start run (172,574; 4,458), fresh processes,
single calls, build `131f0c71`:

| Validation | Every pulse | Month starts |
| --- | ---: | ---: |
| Today's, whole | 3.0 s, 5,297 MiB | 0.6 s, 1,168 MiB |
| Today's row checks alone (association and decision order) | 3.06 s, 5,218 MiB | 0.60 s, 1,177 MiB |
| The response's bounded scratch version | 7.9 s, 655 MiB | 0.6 s, 591 MiB |
| Today's row checks on the fills alone, session test dropped | 0.56 s, 734 MiB | 0.25 s, 448 MiB |
| The same on the rows v2's D1 keeps | 0.53 s, 672 MiB | 0.25 s, 459 MiB |

The last two rows are a cost proxy: today's association and decision-order
queries run on the rows a redesigned store would keep, with their verdicts
not read. On the every-pulse run the row checks fall from 3.06 s to about
0.55 s and from 5.2 GiB to about 0.7 GiB, with no slicing. They are not a
validator for the new form, and they leave out the header and anchor checks.

Not measured: a writer and a reader for the new form; the number and bytes
of anchors on the real runs; the header and anchor checks; whether the
existence of a sealed close for every certified hold can be proved without
work per cell (question 3); full-table, whole-history and point reads on
the new form; store bytes; a snapshot with interval membership; a large
book that changes often. v2's Section 4 estimates of run peak and store
size stay guesses.

## 5. Out of scope

D3 (accepted). D6 (withdrawn). D7. Sizing rows and scheduled-skip rows. The
DuckDB storage fault and its workaround. Sweeps, which store no trace.
Strategy replay on read.

## 6. Questions for the response

1. Break D1. On which paths does the latest anchor differ from the position
   the fold wrote into a hold row: fractional positions, a corporate action
   and a decision on the same pulse, dispositions, opening positions, a
   relisting, a signed zero? Which holds must stay explicit rows?
2. What must a pulse header hold so that a missing, duplicated or wholly
   omitted block of stored rows is refused without enumerating cells?
3. A rebuilt hold needs a sealed close. Can the validation prove that for
   every certified hold at a cost that does not grow with cells, or is a
   count per pulse over the sealed bars enough, and what does it cost?
4. Build the validation for the event store on the two stored runs and the
   broad fixture. Does it stay well under a second on the every-pulse run,
   and under the run's own peak? What is the remaining floor of about 0.2 s
   on the month-start run: membership resolution? Can it fall further
   without trusting the writer?
5. Reader parity: a whole-history explain, a one-time explain and the full
   table on the new form, first read and later reads, against today's
   10.0 s, 3.9 s and 2.4 s on the every-pulse run.
6. At what number of fills does the unsliced validation exceed a stated
   memory bound, and is slicing then worth its time?
7. Which of the compact table's two keys and one index does the new form
   need? Measure their sizes separately before dropping any.
