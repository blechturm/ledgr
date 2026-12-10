# Focused Amendment: Held Valuation Record On Scheduled Skips

**Status:** Draft for Type 2 review. Not accepted; nothing here is
implemented or binding.
**Author:** Claude, for maintainer adjudication. **Date:** 2026-12-10.
**Would amend if accepted:** Sections 3.2 and 4 of the
[accepted typed-fold-carrier synthesis](rfc_typed_fold_carrier_v0_2_3_synthesis.md)
through a dated amendment notice and the supersession table in Section 6,
and two rule groups of `../contracts.md`:
[Fold Core](../contracts.md#contract-execution-fold-core) (the scheduled-skip
rule) and [Typed Fold Carrier](../contracts.md#contract-execution-fold-carrier)
(the carrier table).
**Parent authority:** that synthesis; the
[strategy-schedule synthesis](rfc_strategy_schedule_decorator_v0_1_9_x_synthesis.md)
D7 and D8, which this amendment does not change; the
[pulse plumbing synthesis](rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
(internal hand-offs are checked in debug only).
**Route:** the [WS14 optional bounded pass](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
and proposed Cut 39, whose
[cut review](../ledgr_v0_2_3_spec_packet/cut_review_39.md) returned
`NEEDS_TYPE_2`.

This is a focused amendment under `../rfc_cycle.md`. It does not reopen
scheduling, the stored evidence of a skip, the decision packet of a deciding
pulse, the one fold core, the provider's four operations, the strategy-state
rule or the valuation policy.

## 1. Problem and necessity

On a deciding pulse ledgr needs to know what it could trade. On a scheduled
skip it needs to know what it owns and what that is worth. Today P1 answers
the first question on every pulse. Before P2 finds a pulse not due, P1 has
built the provider's decision view for every member, advanced the valuation
over the whole decision axis, and built the carrier's provider view and the
P2 input.

Nothing a skip writes needs that. Its outputs are the equity row, cash
postings and dispositions of held instruments, a stop when a holding has no
usable mark, the freeze transitions of holdings, the skip row with the
valuation evidence of stale or frozen holdings, and the reconciliation row,
which the schedule synthesis already defines on "current cash and held
exposure" (D7).

Measured on release `cd056d51` (product `b9a257e8`), Windows R 4.6.1, DuckDB
2.0.1:

- The registered Sharadar cells are scheduled monthly. The full-history run
  has 7,213 pulses of which 344 decide; the short-window run 672 of which 33
  decide.
- One profile of the full-history run (17.19 s, on `f147b19b`; the pulse
  loop is unchanged since): the per-pulse marks take 3.43 s, of which the
  decision view is 1.94 s, the valuation over the axis 1.01 s, the carrier's
  provider view 0.34 s and the P2 input 0.09 s. These are overlapping
  elapsed-stack estimates from one profile.
- Scratch probe `66d251c1` on `claude/quiet-pulse-probe` (not for merge)
  builds the record of Section 2 with the full path kept for the two
  exceptions, together with Cut 39's separate change to the corporate-action
  plan's column writes. Six alternating fresh-process pairs per cell on the
  Balanced plan, a probe and not a record:

  | Cell | Baseline | Probe | Paired saving | Peak working set |
  | --- | ---: | ---: | ---: | ---: |
  | Sharadar full-history run | 16.54 s | 13.92 s | 2,623 ms, 15.9% (6/6) | +28 MiB |
  | Sharadar short-window run | 8.50 s | 8.18 s | 343 ms, 4.0% (6/6) | +40 MiB |
  | Sharadar short-window sweep | 9.59 s | 8.91 s | 723 ms, 7.5% (6/6) | -2 MiB |
  | Dense run | 1.80 s | 1.80 s | -5 ms (3/6) | -2 MiB |
  | Dense sweep | 2.22 s | 2.22 s | -2 ms (3/6) | 0 MiB |

  The numbers include both of Cut 39's sites; the record's own share was
  measured only in the earlier placeholder form (10.1% of the full-history
  run, six pairs). The short-window run's peak change ranged from +9 to
  +121 MiB across its pairs.
- Stored outputs by Cut 34's method on the five cells, with two fresh
  baseline runs in the same work folder: every column but the named wall
  clocks is identical, the run configuration included. The whole suite
  passes against the probe with debug on and with debug off (627 tests,
  8,119 expectations each, none failed or skipped). The probe has no debug
  differential and no added witness; Section 5 requires both.

The contract stands in the way, and rightly. The carrier rule fixes the
decision packet's fields, types and missingness and names its producer. A
packet filled only for holdings would ask every later reader to know which
missing values are safe. The maintainer ruled that form out on 2026-12-10
and directed a separate record, written up as this amendment before any
implementation: "I wouldn't treat a chat decision as approval of the
replacement contract text."

## 2. What the amendment binds

**2.1 Every pulse, as today.** P1 resolves the complete ordered decision
axis (members in provider order, then held nonmembers in stable-ID order),
records the pulse's context, and aligns strategy state when the axis
changes. The valuation state advances over every prepared instrument on
every pulse. So a departed or re-entering instrument is treated as today,
and an instrument that is not held has the right mark history when it later
enters the portfolio.

**2.2 Eligible skips.** A pulse is on the held valuation record when all of
these hold: the run is valued from the valuation state; the compiled
schedule does not decide the pulse; no corporate-action refusal is pending
from the pulse's cash posting or quantity check; and every instrument in
the carried frozen set is still held. Every other pulse builds the decision
packet as today. So does the re-read after a disposition inside P1.

The two exceptions exist because their evidence can name an instrument that
is not held. A refusal is raised on the entitled quantity, which can be
nonzero for an instrument already sold, and its stop record reads that
instrument's mark. A holding that leaves the frozen set writes its exit row
from its valuation, also after it has left the book.

**2.3 The record.** On an eligible skip P1 hands downstream the held
valuation record in place of the decision packet: one entry per instrument
with a nonzero position after P1's cash posting, in context order.

| Field | Type | Rule |
| --- | --- | --- |
| `context_k` | integer | the holding's ordinal on the pulse's context; strictly increasing |
| `pos` | integer | its run position; unique |
| `lifetime` | integer code | the provider's lifetime level; never NA |
| `terminal_event`, `lifetime_fact_id` | character | provider text, empty strings kept; never NA |
| `mark`, `reference`, `source_ts` | double | as in the decision packet; a missing mark keeps its reference and source time |
| `mark_age` | integer | non-negative where present |
| `mark_source` | integer code | the existing mark-source dictionary; never NA |
| `priced`, `permissible`, `frozen` | logical | `priced` exactly when the mark is finite; never NA |

Every field has the record's length; a pulse with no holding carries typed
length-zero columns. The values are those the decision packet would carry
for the same instruments on the same pulse. The record holds no membership,
trading status, restriction or buyable field, and no P2 input exists on
such a pulse.

**2.4 Readers.** The equity row sums holdings at their marks in run order,
as today. Scheduled and terminal dispositions, the valuation stop and the
freeze transitions read the held instruments' lifetime facts and valuation.
The skip row's valuation evidence reads the record's mark, source and age.
P5's three gross exposures are the holdings at their marks, since targets
equal positions on a skip. P3 plans nothing and P4 binds the next
corporate-action boundary, as today.

**2.5 Debug.** In debug mode the record is checked where it is constructed,
like every other carrier group. On every eligible skip the fold also builds
the decision packet and compares what the pulse consumes: the ordered axis,
the run positions, the held mask, and for every holding each field of the
record and the mark-source text handed to the skip row. The comparison is
`identical()`. Both builders' outcomes are compared: success against error,
and an error's class vector and message. A mismatch raises
`ledgr_internal_error`. This is the differential the optimization manual's
fast-path rule requires; the canonical path is the decision packet. The
exit: the record's branch is removed when one resolution serves both kinds
of pulse at this cost, for which the provider's coded view is the named
candidate.

**2.6 Unchanged.** Scheduling and which pulses decide; every stored output,
diagnostic row and refusal; the public API; identity and the feature-engine
version; the provider's four operations (its `decision_view` takes one more
argument); deciding pulses and unscheduled runs. No pulse is skipped or
batched, and no cache is added.

## 3. Replacement contract text

Installed in `../contracts.md` by the implementing cut together with a kept
product change. On a revert nothing is installed.

**Fold Core, the scheduled-skip rule.** After "Only P2 context/callback work
and P3 planning are skipped." insert:

> On a scheduled skip P1 resolves the complete ordered decision axis and
> advances the valuation state over every prepared instrument, as on a
> deciding pulse. It hands downstream the held valuation record
> ([Typed Fold Carrier](#contract-execution-fold-carrier)) in place of the
> decision packet. A skip with a pending corporate-action refusal, or whose
> carried frozen set holds an instrument that is no longer held, builds the
> decision packet instead. In the internal debug mode every skip on the held
> valuation record also builds the decision packet and requires every value
> the pulse consumes to be identical.

**Typed Fold Carrier, the carrier table.** In the decision packet's row,
the last cell becomes:

> P1, once per produced view through `ledgr_carrier_provider_view()`, on a
> run valued from the valuation state: on every deciding pulse and on a
> scheduled skip that is not on the held valuation record; through P5

After that row insert:

> | held valuation | `context_k`, `pos`, `lifetime`, `terminal_event`, `lifetime_fact_id`, `mark`, `reference`, `source_ts`, `mark_age`, `mark_source`, `priced`, `permissible`, `frozen` | one entry per instrument with a nonzero position after P1's cash posting, in context order; `context_k` strictly increasing context ordinals and `pos` their unique run positions; codes, text and flags never NA; `priced` exactly when the mark is finite; a missing mark keeps its age, source and reference; non-negative mark age; marks finite where present; no membership, status or restriction field | P1 on a scheduled skip of a run valued from the valuation state, with no pending corporate-action refusal and every carried frozen holding still held; through P5 |

The sentence "Every execution clock emits the same carrier groups." stays
true and stays.

## 4. Rejected alternatives

- **A decision packet with missing entries for instruments that are not
  held.** Cheapest to build. Rejected by the maintainer: it weakens the
  packet's no-missing rule for every later reader.
- **Keep the full packet on every pulse.** No contract change, and the
  measured cost stays. It is the fallback (Section 5).
- **Value a stretch of skipped pulses in one step.** A second path inside
  the fold core, with bit-identical sums unproven.
- **Make P1 held-only on every pulse and move the decision view into P2.**
  It changes the stage hand-off on deciding pulses and is larger than a
  bounded pass.
- **Keep the decision view between fact changes.** A cache before the work
  is removed.
- **A fifth provider operation.** Not needed: `decision_view` can limit its
  fact resolution to holdings.

## 5. Evidence the implementing ticket must produce

- Stored outputs exact on the five registered cells, baseline and candidate
  run in the same work folder, with no column but the named wall clocks
  excluded.
- The debug differential of 2.5 and the construction check of the record
  exist. The whole suite passes with debug on, and the three Sharadar cells
  each complete once with debug on.
- The existing scheduled-skip topic case is extended, on the public surface,
  so that skipped sessions hold: a pulse with no holding; a holding that
  freezes and later leaves the frozen set; a carried frozen holding that is
  no longer held; a held instrument disposed at a labelled terminal; a held
  nonmember; a membership departure and re-entry whose asset-state value is
  observed at the next decision; a valuation-horizon stop; and a
  corporate-action refusal for an instrument entitled but already sold.
  Each is compared with the same decisions taken by hand on every pulse.
  A behavior that cannot be witnessed inside the ticket's two-hour test
  stop is named and returned; it is not accepted silently.
- Scratch faults, one-off and not committed, each detected by the
  differential or the topic case: a wrong mark for a held nonmember; the
  pending-refusal exception removed; the frozen-set exception removed.
- Timing on the shared harness: keep the change only if the full-history
  Sharadar run saves at least 5% of its paired median wall and more than its
  A/A noise, with no slowdown beyond noise in the other four cells.
- Peak working set under the unchanged rule: a registered rise beyond a
  cell's A/A noise returns to the maintainer with the measured cost and the
  measured speedup together. No rise is approved in advance.
- If implementing the record needs a reader or an exception this amendment
  does not name, implementation stops and returns to the maintainer. The
  fallback is to keep the decision packet on every pulse and to measure the
  corporate-action column writes on their own; the 4.7% attributed to them
  is the difference of two probe arms, not a standalone result, and no gate
  is lowered on it.

## 6. Routing and supersession

Type 2 review by Codex, then the maintainer's decision. On acceptance:
this file's status, a dated notice on Sections 3.2 and 4 of the parent
synthesis, a `../decisions.md` row marked pending implementation and the
RFC index entry are updated; Cut 39 is revised to this record and returns
to its cut review before the maintainer accepts the cut.

| Parent text | Superseded for eligible scheduled skips only | Retained |
| --- | --- | --- |
| Synthesis 3.2, "Convert provider/valuation outputs once per produced view" | the conversion yields the held valuation record | on every other pulse, and for the re-read after a disposition |
| Synthesis 3.2, "Scheduled skips ... still settle, value, bind the next boundary and commit" | nothing | all of it |
| Synthesis 4, decision packet rows | not emitted | fields, types and rules on every pulse that emits it |
| Synthesis 4, carrier contract | gains the held valuation group | every other group |

## 7. Questions for adversarial review

1. Is there a reader of P1's result on an eligible skip that needs a field
   the record does not carry, or an instrument it does not hold?
2. Are the two exceptions complete? Name an input, reachable from the public
   surface, on which a skip on the record would write a different output,
   stop record or refusal than the decision packet would.
3. Do the record's rules say enough for a construction check, and does the
   differential of 2.5 compare everything the pulse consumes?
4. Does the replacement contract text say exactly what Section 2 binds, no
   more and no less?
5. Does anything here change a deciding pulse, an unscheduled run, stored
   evidence or identity?
6. Is the exit condition real, and is the fallback stated so that it cannot
   be taken by default?

## 8. Revision history

- 2026-12-10: first draft (Claude), after the Cut 39 cut review and the
  maintainer's direction of the same day.
