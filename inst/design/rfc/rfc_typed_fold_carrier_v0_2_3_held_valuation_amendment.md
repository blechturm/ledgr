# Focused Amendment: Held Valuation Record On Scheduled Skips

**Status:** Accepted by the maintainer on 2026-12-10 ("accepted"), with the
mechanism choices of Section 2.7, after the
[Type 2 review](rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment_review.md)
(`CHANGES_REQUIRED`, five findings, all applied with the review's text) and the
[focused confirmation](rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment_confirmation.md)
(`PASS_AFTER_PATCHES`, one patch applied). Implemented by Cut 39 / LDG-3335
(product `6e516740`), kept by the maintainer on 2026-12-11; the Section 3
text is installed in `../contracts.md`. Cut 39 closed on 2026-12-11 after two
close review rounds; the corrected product is `7cf432f9`, and the review's
comparison sentence is installed in the contract's Typed Fold Carrier section.
**Author:** Claude, for maintainer adjudication. **Date:** 2026-12-10.
**Amends:** Sections 3.2 and 4 of the
[accepted typed-fold-carrier synthesis](rfc_typed_fold_carrier_v0_2_3_synthesis.md)
through a dated amendment notice and the supersession table in Section 6,
and two rule groups of `../contracts.md`:
[Fold Core](../contracts.md#contract-execution-fold-core) and
[Typed Fold Carrier](../contracts.md#contract-execution-fold-carrier).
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
scheduling, the stored evidence of a skip, the decision packet of a full
view, the one fold core, the provider's four operations, the strategy-state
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

  Baseline and probe are arm medians; saving is the median adjacent-pair
  difference, and percentage divides that saving by the baseline median.
  Peak differences are paired medians from peaks logged to whole MiB.
  The numbers include both of Cut 39's sites; the record's own share was
  measured only in an earlier placeholder form (10.1% of the full-history
  run, six pairs). The short-window run's peak change ranged from +9 to
  +121 MiB across its pairs. None of this is a timing record or a memory
  approval.
- Stored outputs by Cut 34's method on the five cells, with two fresh
  baseline runs in the same work folder: every column but the named wall
  clocks is identical, the run configuration included. The whole suite
  passes against the probe with debug on and with debug off (627 tests,
  8,119 expectations each, none failed or skipped). The probe has no debug
  differential, no construction check and no added witness; Section 5
  requires all three. The Type 2 review ran five synthetic public cases
  against both installed builds (a formerly frozen holding sold before a
  skip, a frozen terminal, a held nonmember, an empty axis, a holding
  never marked) and found equity, ledger and diagnostics identical with
  only run/event IDs excluded, and completion status and stop reason
  identical. The remaining completion fields were not compared.

The contract stands in the way, and rightly. The carrier rule fixes the
decision packet's fields, types and missingness and names its producer. A
packet filled only for holdings would ask every later reader to know which
missing values are safe. The maintainer ruled that form out on 2026-12-10
and directed a separate record, written up as this amendment before any
implementation: "I wouldn't treat a chat decision as approval of the
replacement contract text."

## 2. What the amendment binds

**2.1 Every pulse, as today.** On a run valued from the valuation state, P1
resolves the complete ordered decision axis (members in provider order, then
held nonmembers in stable-ID order). The valuation state advances over every
prepared instrument on every pulse. Context recording and strategy-state
alignment retain their existing placement after P1 stop handling and
dispositions, using the final full axis. So a departed or re-entering
instrument is treated as today, and an instrument that is not held has the
right mark history when it later enters the portfolio. A P1 stop retains
today's unprocessed-pulse behavior.

**2.2 Eligible initial skip views.** P1 builds its initial view after cash
posting and its quantity check, before dispositions. That view uses the held
valuation record when all of these hold: the run is valued from the
valuation state; the compiled schedule does not decide the pulse; no
corporate-action refusal is pending after cash posting and the quantity
check; and every ID in the carried frozen set has a nonzero current
position. Every other view is a full view and builds the decision packet as
today. After either successful disposition path the initial record is
discarded and the existing full re-read uses the newly installed positions;
P2 to P5 consume that replacement.

The two exceptions exist because their evidence can name an instrument that
is not held. A refusal is raised on the entitled quantity, which can be
nonzero for an instrument already sold, and its stop record reads that
instrument's mark. A holding that leaves the frozen set writes its exit row
from its valuation, also after it has left the book. The predicate is
sufficient and conservative; it is not the smallest possible one.

**2.3 The record.** An eligible initial skip view hands downstream the held
valuation record in place of the decision packet's provider and valuation
columns: one entry per instrument with a nonzero position, in context order.

| Field | Type | Rule |
| --- | --- | --- |
| `context_k` | integer | the holding's ordinal on the pulse's context |
| `pos` | integer | its run position |
| `lifetime` | integer code | the provider's lifetime level; never NA |
| `terminal_event`, `lifetime_fact_id` | character | provider text, empty strings kept; never NA |
| `mark`, `reference`, `source_ts` | double | as in the decision packet; a missing mark keeps its reference and source time |
| `mark_age` | integer | non-negative where present |
| `mark_source` | integer code | the existing mark-source dictionary; never NA |
| `priced`, `permissible`, `frozen` | logical | `priced` exactly when the mark is finite; never NA |

Its columns are plain vectors in the table's exact order. Let `context_pos`
be the full ordered context's run mapping. `context_k` is exactly
`which(position[context_pos] != 0)`, and `pos` is exactly
`context_pos[context_k]`; both are nonmissing integers, with ordinals in
`1..length(context_pos)` and positions in `1..n_run`. The debug construction
check verifies these relations, complete coverage, field types, lengths and
missingness, finite present doubles, dictionary bounds and the valuation
invariants. A named boundary adapter, `ledgr_carrier_held_valuation()`,
converts provider and valuation output and supplies the full context
mapping; it is an authorized ID-to-position boundary and shares the provider
adapter's removal owner. Production does not revalidate this internal
hand-off. A pulse with no holding carries typed length-zero columns. The
values are those the decision packet would carry for the same instruments on
the same pulse. The record holds no membership, trading status, restriction
or buyable field, and no P2 input exists on such a pulse.

**2.4 Readers.** The equity row sums holdings at their marks in run order,
as today. Scheduled and terminal dispositions, the valuation stop and the
freeze transitions read the held instruments' lifetime facts and valuation.
The skip row's valuation evidence reads the record's mark, source and age.
P5's three gross exposures are the holdings at their marks, since targets
equal positions on a skip. P3 plans nothing and P4 binds the next
corporate-action boundary from the full positions, as today.

**2.5 Debug.** In debug mode the record is checked where it is constructed,
like every other carrier group. On every eligible initial skip view, debug
compares the full-path and held-path ordered context IDs, context-to-run
mapping, complete held mask, and every held-record field with `identical()`,
including types, attributes, missing values and order. It also compares the
observable projections actually handed to readers: equity reduction inputs
in run order and the result; scheduled and lifetime disposition inputs,
resolution, event and mark metadata; complete stop reason, affected-exposure
value, details and time, and diagnostic rows; freeze entry and exit sets and
rows; skip and evidence rows; P3's empty action set; P4's unchanged
boundary-binding input and absence of decision cells; and P5's
reconciliation values and carried strategy state. Full-path exception
projections include the nonheld IDs those readers use. These comparisons
occur before installing or publishing the corresponding effect, using the
existing semantic helpers, without posting, invoking callbacks or binding a
boundary twice. A mismatch raises `ledgr_internal_error`. Compare success
against error and, for errors, the full class vector, message and semantic
payload; matching errors re-signal the production outcome unchanged.
Deliberately absent membership, status, restriction and P2 planes are not
compared as equal packets.

Build both projections from the same pulse and position state before any
consumer effect. The implementation documents why repeated equal-cutoff
seeks and valuation materialization cannot change subsequent answers, RNG,
diagnostics or production instrumentation. Mark history advances once
economically; callbacks, settlement, boundary binding and publication
execute once. Debug consumes the production representation after comparison
and never substitutes the canonical packet as a way to make parity pass.

This is the differential the optimization manual's fast-path rule requires;
the canonical path is the full view. The exit: the record's branch is
removed when one resolution serves both kinds of view at this cost.

**2.6 Unchanged.** Scheduling and which pulses decide; every stored output,
diagnostic row and refusal; the public API; identity and the feature-engine
version; full views on deciding pulses, on unscheduled runs and after
dispositions; runs valued directly from complete prepared closes, which
keep their constant view. No pulse is skipped or batched, and no cache is
added.

**2.7 Mechanism choices, accepted with this text.** The maintainer
directed the record, the full axis, the two exceptions and the debug
comparison. Three choices below that level were the author's or the
reviewer's; the maintainer accepted them with the amendment on 2026-12-10:

- the provider keeps four operations, and `decision_view` gains an internal
  projection argument that retains the complete ordered axis and resolves
  only the held lifetime and terminal projection (a fifth operation was the
  alternative);
- the boundary adapter is named `ledgr_carrier_held_valuation()`;
- the provider's coded view is named as the candidate that would meet the
  exit condition. Naming it commits nothing.

## 3. Replacement contract text

Installed in `../contracts.md` by the implementing cut together with a kept
product change. On a revert nothing is installed.

**Fold Core, the scheduled-skip rule.** Replace "Only P2 context/callback
work and P3 planning are skipped." with:

> P2 decision work and P3 planning are skipped. On a run valued from the
> valuation state, an initial scheduled-skip view uses the held valuation
> record when no corporate-action refusal is pending after cash posting and
> the quantity check, and every ID in the carried frozen set has a nonzero
> current position. Otherwise it uses the full decision packet. A successful
> disposition always triggers the existing full re-read with the installed
> positions. Every valuation-state view preserves the complete ordered
> context, and valuation history advances over every prepared instrument on
> every pulse. The record and debug comparison follow
> [Typed Fold Carrier](#contract-execution-fold-carrier). Runs valued
> directly from complete prepared closes retain their constant-view path.

**Fold Core, the stage description.** Replace "P1 (observe and settle) reads
the pulse's closes and, on a run valued from the valuation state, the
provider's decision view and marks." with:

> P1 (observe and settle) reads the pulse's closes and, on a run valued from
> the valuation state, the provider observation and valuation represented by
> the decision packet or held valuation record under the scheduled-skip
> rule.

**Fold Core, the two kinds of run.** Replace "Any other run takes its marks,
decision axis, membership and restrictions per pulse from the valuation
state and the provider's decision view (`ledgr_carrier_provider_view()`).
Both kinds run the same stages." with:

> Any other run obtains its complete ordered axis and valuation per pulse
> from the provider and valuation state. Full decision views additionally
> resolve membership and restrictions; eligible initial skip views use the
> held valuation record. Both kinds run the same stages.

**Typed Fold Carrier, the carrier table.** In the decision packet's row,
the last cell becomes:

> P1, once per full produced view through `ledgr_carrier_provider_view()`,
> on a run valued from the valuation state: every deciding or unscheduled
> pulse, every ineligible initial skip view, and every re-read after a
> disposition, including on an initially eligible skip; through P5.

After that row insert:

> | held valuation | `context_k`, `pos`, `lifetime`, `terminal_event`, `lifetime_fact_id`, `mark`, `reference`, `source_ts`, `mark_age`, `mark_source`, `priced`, `permissible`, `frozen` | plain vectors in this order, one entry per instrument with a nonzero position after cash posting and its quantity check, in context order; `context_k` exactly `which(position[context_pos] != 0)` and `pos` exactly `context_pos[context_k]`, nonmissing, within the context and the run axis; codes, text and flags never NA; `priced` exactly when the mark is finite; a missing mark keeps its age, source and reference; non-negative mark age; marks finite where present; no membership, status or restriction field | P1 through `ledgr_carrier_held_valuation()`, on a run valued from the valuation state: the initial eligible skip view; replaced by a full view after any successful disposition; otherwise through P5 |

**Typed Fold Carrier, the carrier groups sentence.** Replace "Every
execution clock emits the same carrier groups." with:

> Every execution clock uses the same carrier schemas and the same
> conditional production rules above.

**Typed Fold Carrier, the transitional adapters.** Replace
"`ledgr_carrier_provider_view()` and `ledgr_carrier_execution_view()`
(WS4b)" with:

> `ledgr_carrier_provider_view()`, `ledgr_carrier_held_valuation()` and
> `ledgr_carrier_execution_view()` (WS4b)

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
- Run `tools/debug-comparison.R` in fresh debug-off and debug-on processes
  against the installed candidate, in addition to the debug-on suite and
  module-property tests. Its workloads exercise the new eligible path and
  both exceptions, comparing economics, complete diagnostic evidence, stops
  and refusals. Add the held projection, selector, canonical oracle,
  exercised topic case and merge condition to
  `../ledgr_v0_2_2_spec_packet/history_representation_map.md`.
- The existing scheduled-skip topic case is extended, on the public surface,
  so that skipped sessions hold: a pulse with no holding; a holding that
  freezes and later leaves the frozen set; a carried frozen holding that is
  no longer held; a held instrument disposed at a labelled terminal; a held
  nonmember; a membership departure and re-entry whose asset-state value is
  observed at the next decision; a valuation-horizon stop; and a
  corporate-action refusal for an instrument entitled but already sold.
  Public topic witnesses assert independently expected skip, freeze,
  disposition and stop evidence; manual every-pulse runs compare economics
  and applicable state, not equality of deliberately different
  hold-versus-skip diagnostics. An unwitnessed requirement remains
  unresolved at the two-hour stop.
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

Accepted on 2026-12-10 after the Type 2 review and its focused confirmation.
With acceptance this file's status, a dated notice on Sections 3.2 and 4 of
the parent synthesis, a `../decisions.md` row marked pending implementation
and the RFC index entry were updated; Cut 39 was revised to this record and
returns to its cut review before the maintainer decides on the cut. Shipped contract text is installed only with a kept
implementation. A fallback or revert does not erase the accepted pending
decision: it is recorded as unimplemented or explicitly withdrawn.

| Parent text | Superseded for eligible initial scheduled-skip views only | Retained |
| --- | --- | --- |
| Synthesis 3.2, "Convert provider/valuation outputs once per produced view" | The conversion yields the held valuation record. | Every full view, including the re-read after a disposition. |
| Synthesis 3.2, "do not rewrite their internals" | `decision_view` gains an internal projection argument that retains the complete ordered axis and resolves only the held lifetime/terminal projection; valuation history still advances over all prepared instruments. | Default full views, full re-reads, precedence rules and all other provider/valuation internals remain unchanged. |
| Synthesis 3.2, "Scheduled skips ... still settle, value, bind the next boundary and commit" | Nothing. | All of it. |
| Synthesis 4, decision packet rows | The eligible initial skip view may emit the held valuation group instead of the decision packet's provider/valuation columns. | Existing scalar accounting values and complete context remain with their current owners; every full produced view, including disposition re-reads, retains its packet fields, types and rules. |
| Synthesis 4, carrier contract | Gains the held valuation group. | Every other group. |

The schedule synthesis D7 and D8 and the pulse plumbing synthesis's check
placement need no amendment; their existing later amendments still apply.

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

The Type 2 review answered these: no missing reader or field, no third
exception, and the answers to 3 and 4 are its findings 1 to 3.

## 8. Revision history

- 2026-12-10: first draft (Claude), after the Cut 39 cut review and the
  maintainer's direction of the same day.
- 2026-12-10: revised after the Type 2 review (Codex, `CHANGES_REQUIRED`).
  F1: the debug comparison covers what readers are handed, not only the
  record's fields (2.5). F2: the record's mapping, construction check,
  named adapter and replacement after a disposition are bound (2.1 to 2.3,
  Section 3). F3: the contract text now carries the valuation-state
  prerequisite, the re-read and the two surrounding Fold Core sentences
  (Section 3). F4: debug-off against debug-on comparison and the
  representation-map row are required (2.5, Section 5). F5: the
  supersession table names the changed provider operation and narrows the
  decision-packet row (Section 6). The measurement table gained its
  statistic note, and Section 2.7 lists the mechanism choices left to the
  maintainer.
- 2026-12-10: focused confirmation (Codex, `PASS_AFTER_PATCHES`): Section 1
  now says which completion fields the review's five cases compared.
- 2026-12-10: accepted by the maintainer ("accepted"). Status, the parent
  synthesis notices, the decisions index and the RFC index updated; Cut 39
  revised to this record for its second cut-review round.
- 2026-12-11: implemented by Cut 39 (`6e516740`) and kept by the maintainer
  after the registered timing and memory result; Section 3 installed in
  `contracts.md`.
- 2026-12-11: Cut 39 closed. The close review's two debug corrections are in
  `7cf432f9` (refusal payloads compared with their parents; the debug-only
  build leaves the valuation's counters alone), and its sentence stating
  Section 2.5's comparison is installed after the contract's carrier table.
