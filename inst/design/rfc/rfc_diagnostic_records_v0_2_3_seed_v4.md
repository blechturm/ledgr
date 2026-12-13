# Diagnostic Records Amendment: Seed v4

- Author: Claude, 2026-12-13, at the maintainer's request.
- Status: seed v4. The maintainer names the review mode.
- Historical input since 2026-12-13: the
  [accepted synthesis](rfc_diagnostic_records_v0_2_3_synthesis.md) decides D1, D4, D5, D8
  and the default. This seed is not implementation authority.
- Revises [seed v3](rfc_diagnostic_records_v0_2_3_seed_v3.md) after its
  [Type 2 response](rfc_diagnostic_records_v0_2_3_response_v3.md) (Codex,
  2026-12-13, **Revise before synthesis**, the second in a row). The response
  asked for the maintainer's disposition before another round; Section 1
  records it. D3 is accepted and implemented and is not reopened.
- Scope: macro plan
  [WS17](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12).
  Code citations resolve at `131f0c71`. The response's prototype, counts and
  timings are cited from the response; its probe files stay in scratch.
- The logical trace, its sequence numbers and every public read stay exactly
  as today. Only the stored form changes, and what the validation reads.

## 1. The maintainer's disposition

The response's prototype stores events and position anchors in place of hold
rows and rebuilds every clean hold exactly: 168,116, 3,544,789 and 49,900
holds on the month-start, every-pulse and broad-book inputs, with 4,479,
74,663 and 100 anchors. Its validation took 2.19 s on the every-pulse run,
of which 1.80 s is recomputing every anchor from the accounting records.
That misses the maintainer's requirement of seed v3 ("speed will have to
come down a lot").

Told that today's validation does not check a hold row's position either,
that these positions appear only in diagnostic explanations and enter no
result, and that the recomputation compares anchors with ledger records the
same writer stored in the same transaction, the maintainer asked "is there
a reason to not trust them?". The answer given: one weak reason, damage on
disk to an anchor that stays readable, which would show a wrong holding in
explanations until that instrument's next change. Asked "Should I revise the
proposal that way?" (trust the stored positions and add a cheap consistency
check), the maintainer answered "yes".

So v4 fixes: **anchors are stored facts. The validation checks that they are
consistent with the ledger within rounding; it does not recompute them.**

## 2. The response's findings

| Finding | Disposition in v4 |
| --- | --- |
| 1. The axis loses held nonmembers. The provider appends instruments that are held but no longer members (`R/availability-provider-prepared.R:560`); with their hold rows gone, 80 and 1,704 cells disappear on the two real runs. | Accepted. The reader takes held nonmembers from the anchors before it orders the axis (D1). |
| 2. Pulse and phase do not identify the latest anchor: several P1 settlements can change one instrument at one pulse. | Accepted. One anchor per instrument, pulse and phase, holding the final net of that boundary (D1). |
| 3. Recomputing anchors exactly costs 1.80 s of 2.19 s. Comparing with the planned fill net is wrong for a fractional position. | Settled by Section 1: a consistency check within rounding, no recomputation (D8). The rounding bound is question 1. |
| 4. After commit only the diagnostic reader validates. With one committed hold price changed, equity, returns, fills, trades, ledger, availability and comparison still return. | True today and unchanged by this amendment. Whether every result surface must validate is a separate decision for the maintainer (D9, proposed). |
| Q2. Sequence bases alone are not contiguous across sizing, execution and reconciliation rows. | Adopted: the validation proves that decision intervals and the retained single sequences cover `[1, logical_count]` exactly (D8). |
| Q3. Counting bars per pulse does not prove a close for each certified hold; count finite closes for the resolved axis minus the stored decisions. | Adopted (D8). |
| Q5. Reads on the new form are exact. A full-table read is slower (3.16 s against today's 2.4 s once validated); a point explain is about equal. | Recorded in Section 4; question 3. |
| Q6. No fill threshold for slicing is established; the seed states no byte bound. | Question 4. |
| Q7. On a made-up 75,000-event store the data are 0.5 MiB, the primary key 0.75, the execution key 0.75 and the instrument index 1.5 MiB. | The integrity keys stay. The instrument index is question 5. |

## 3. Proposed decisions

**D1. The store holds events, not cells.** As in v3: every explicit row,
every clean fill, one header per decided pulse, and position anchors; no row
for a clean hold. Two corrections:

- An anchor is unique per instrument, pulse and phase and holds the final
  exact book net of that boundary. Opening positions are anchors.
- A pulse's axis is the resolved members followed by the held nonmembers in
  provider order, and the held nonmembers are the instruments whose latest
  anchor is nonzero and that are not members. Stored decision rows for IDs
  outside both stay stored and keep their place.

Holds whose exactness is not shown stay stored rows: the response names
corporate actions, dispositions and signed zero as not yet covered.

**D4. The validation before commit stays; the summary comes from the
fold.** As in v3.

**D5. One decoder; holds are generated on read.** As in v3: every
diagnostic read validates the whole stored trace first, then decodes only
what was asked for, and the persisted-state reuse stays.

**D8. The validation reads the stored events and trusts the anchors.** It
checks, with today's refusal class:

- association and order for every stored row, as today;
- that the decision intervals of the headers and the retained single
  sequences cover `[1, logical_count]` exactly, with no gap or overlap;
- per pulse, that the finite sealed closes of the resolved axis minus the
  stored decision rows number the header's clean holds;
- that anchors are unique per instrument, pulse and phase and ordered;
- that each anchor equals its instrument's previous anchor plus the position
  change the ledger records for that boundary, within a stated rounding
  bound.

It does not generate holds and does not replay accounting. The session
existence test goes where association has passed. Estimated from the
response's split, not measured: about 0.4 s on the every-pulse run, against
3.1 s today.

**D9 (proposed; the maintainer's decision). Every result surface validates
the trace, or holds its proof.** Equity, returns, fills, trades, ledger,
availability and comparison would refuse a run whose diagnostic trace is
corrupt, through the same persisted-state proof the diagnostic reader uses.
It adds one validation to the first read on a handle and a new refusal on
surfaces that do not refuse today, so it changes
`contract-result-read-surfaces`. Not adopting it leaves today's behavior.

**LDG-3210** (reserved, macro WS9): proposed that WS17 takes it over.
**Section 4 of v1:** the trace stays on by default.

## 4. Measured, estimated and unknown

Measured by the response's prototype (single calls, fresh processes):

| | Every pulse | Month starts | Broad book |
| --- | ---: | ---: | ---: |
| Validation with exact anchor recomputation | 2.19 s, 1,275 MiB | 0.39 s, 418 MiB | 0.11 s, 195 MiB |
| of which anchor recomputation | 1.80 s | | |
| Full table, first read / later | 5.17 / 3.16 s | 0.50 / 0.25 s | 0.16 / 0.09 s |
| Whole-history explain, first / later | 9.35 / 6.79 s | 1.51 / 0.95 s | 0.21 / 0.06 s |
| One-time explain, first / later | 5.02 / 3.89 s | 1.42 / 0.84 s | 0.20 / 0.06 s |

The peaks include the prototype's own encoding. Today, in one session on the
every-pulse run: whole-history explain 10.0 s (it paid the validation),
one-time explain 3.9 s, full table 2.4 s.

Estimated: D8's validation at about 0.4 s on the every-pulse run; first
reads about 1.8 s below the table's first-read figures.

Unknown: D8's validation as built; an integrated run's peak and publication
time; store bytes on the real runs; a snapshot with interval membership or
partial sets; a large book that changes often; why a one-time explain takes
3.9 s when its validation is already paid.

## 5. Out of scope

D3 (accepted). D6 (withdrawn). D7. Sizing rows and scheduled-skip rows. The
DuckDB storage fault and its workaround. Sweeps, which store no trace.
Strategy replay on read.

## 6. Questions for the response

1. The consistency check of D8: what rounding bound is right for "previous
   anchor plus the ledger's change", so that the fractional fixture passes
   and a damaged anchor refuses? Build it and measure the whole validation
   on the three inputs.
2. Build D1's two corrections and show the held-nonmember cells and the
   tied settlements exact on the inputs that failed. Which holds must stay
   rows (corporate actions, dispositions, signed zero)?
3. A full-table read is slower than today and a one-time explain costs
   seconds after validation. Where does the time go, and what would bring a
   one-time explain well under a second?
4. State a memory bound for the validation and find the turnover at which
   the unsliced form exceeds it. Is slicing then worth its time?
5. Does any read use the instrument index of the compact table? Measure
   with and without it on the real runs.
6. D9: what does validating before every result surface cost on a first
   read, and which surfaces and recovery paths would need it?
