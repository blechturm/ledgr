# Lean Core Interface Table

- Status: Parts A-C accepted by the maintainer on 2026-11-06 after a
  section-by-section review (LDG-3211, Cut 12, workstream 26), as the first
  checkpoint's table. Part D holds one section per family; each binds by its
  own status line (macro WS16 family method, point 5). The title dropped
  "First Checkpoint" when the first family (P3) started.
- Pin: `7f65733f`, the release head at Cut 26's close, since Cut 27 (the
  maintainer, 2026-11-27; the lean fold core synthesis's
  [pin record](../rfc/rfc_lean_fold_core_v0_2_3_synthesis.md#amendment-maintainer-2026-11-27-the-pin-advances)).
  Before it, `d5b3a151`, the Cut 11 close: every `file:line` in sections
  written before Cut 27 refers to that commit. `R/fold-engine.R` is
  identical in both. `C:` means a line of `inst/design/contracts.md`.
- Authority: the [skeleton synthesis](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md)
  Sections 2-5 with its accepted
  [pulse plumbing amendment](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md),
  and macro WS16. The semantic baseline is
  [Typed Fold Carrier](../contracts.md#contract-execution-fold-carrier)
  (C:243-342).
- Evidence: [`dev/bench/v0_2_3_ws16_interface/`](../../../dev/bench/v0_2_3_ws16_interface/).
  Its two probes ran the pinned code and recorded what each stage reads and
  writes and which stored data each read touches. The
  [fold plumbing spike](../../../dev/spikes/fold_plumbing/README.md)
  (`d8aeb04c`) replayed real folds with stages that do no work and measured
  what moving the data costs (Section 4.1).

Part A explains the fold core and should be read first. Part B is reference:
one row per field, with the code line that writes or reads it. Part C says
how the recorder captures each boundary, and checks the checkpoint against
the accepted design rules.

# Part A. How the fold core works

## 1. What this document is for

Macro WS16 replaces today's fold core with a lean one, built beside it in
`dev/lean_core/` and proven piece by piece. This checkpoint builds three
pieces:
- the lot kernel, the FIFO arithmetic behind every fill;
- memory-bounded data preparation;
- a stage recorder that both pieces, and every later family, are proven
  with.

The recorder runs today's code (the pin), freezes what goes into and comes
out of each stage, and the lean piece must reproduce the outputs exactly.
That only works if we know everything each stage reads and writes. This
document is that list. It describes today's code. Where an accepted
decision already fixes the lean core's shape, it says so and links the
decision; everything else is left to the family that builds it.

## 2. One run: preparation, then the pulse loop

```text
 sealed snapshot
      |
      v
 PREPARATION (once per run)
   load bars ----------> substrate: bar planes, facts, calendar, masks
   compute features ---> projection: one matrix per feature
   build provider -----> availability provider: membership, status
      |
      v
 FOLD (ledgr_execute_fold -> ledgr_fold_envelope)
   E builds fold state and services, then for each pulse:
      P1 observe -> P2 decide -> P3 plan -> P4 apply -> P5 commit
   E writes completion evidence and returns the result
```

A **pulse** is one decision time, normally a session close. The run's
pulses are a subset of the prepared **sessions**. `ledgr_run()`,
`ledgr_sweep()` and walk-forward all prepare this way and call the same fold
(`R/backtest-runner.R:847`, `R/sweep.R:1827`).

## 3. E and the five stages

**E** is the envelope, `ledgr_fold_envelope()` (`R/fold-engine.R:1670-2098`).
- Before the loop it validates the execution spec, imports the opening lot
  book, builds the fold reader and valuation cursor, and creates `services`
  and the fold state (Section 4).
- In the loop it calls the five stages in order. When a stage returns a stop
  result, only E installs it (`ledgr_fold_apply_stop()`), flushes the
  pulse's diagnostics and ends the loop.
- After the loop it flushes pending events, writes the completion row and
  returns the result. On an error it writes one exception diagnostic and
  re-signals the condition.

| Stage | Function (`R/fold-engine.R`) | What it does | Hands on |
| --- | --- | --- | --- |
| P1 observe and settle | `ledgr_fold_stage_observe_settle` `:296` | Reads this pulse's and the next session's bars. Asks the provider who is a member, buyable or halted. Values holdings, with stale or frozen marks where needed. Posts corporate actions and terminal dispositions to the ledger and the book. Aligns strategy state to the new decision axis. Writes the pulse's equity row. P1 is the only stage that reads the prepared data. | observation (decision packet and decision data) to P2; execution packet (next bar) to P3; or a stop |
| P2 decide | `ledgr_fold_stage_decide` `:729` | Builds `ctx`, the strategy's view, and calls `strategy(ctx, params)`. Requires a full target vector (a missing target is refused, never zero). Applies the risk chain and records intent and sizing evidence. | decision: strategy and post-risk targets, and which instruments must trade; or a stop |
| P3 plan | `ledgr_fold_stage_plan` `:1086` | For each instrument that must trade, decides fill or rejection: membership and restrictions at execution time, next-session open price, costs, affordability. | plan: fills and rejections, with the expected final cash; or a stop, including the affordability-reconciliation stop (INCOMPLETE, `:1178-1203`) |
| P4 apply | `ledgr_fold_stage_apply` `:1382` | Runs the fills through the lot kernel on a copy of the book. If that succeeds, installs the book, publishes the ledger events through the output handler, then sets positions from the lots and cash by an ordered scan. | changes the fold state |
| P5 commit | `ledgr_fold_stage_commit` `:1520` | Reconciles cash with the plan, drains the pulse's staged diagnostics to the writer, applies the strategy's state update, counts the pulse, records telemetry, and stops at `max_pulses`. | continue or end |

On a pulse the strategy schedule skips, P2 and P3 are replaced by
`ledgr_fold_scheduled_skip_decision` (`:667`, hold every position) and
`ledgr_fold_scheduled_skip_plan` (`:706`, empty plan). P1, P4 and P5 still
run.

```text
 E, pulse i
  |
  +--> P1 observe ----stop?----------------------------> E installs stop, ends loop
        | observation                     | execution packet (next bar)
        v                                 |
       P2 decide (strategy, risk) --stop? |
        | decision                        |
        v                                 v
       P3 plan (fill or reject) <---------+  --stop?
        | plan
        v
       P4 apply (lot kernel, ledger events, positions, cash)
        |
        v
       P5 commit (reconcile, flush diagnostics, strategy state)
```

## 4. Fold state, `services` and carrier groups

Stages share data through three containers.

**Fold state** (Section 8). One locked environment with exactly 22 named
slots, created by E (`R/fold-engine.R:1783-1800`): cash, positions, the lot
book, strategy state, counters, the pulse's diagnostic staging and the equity
record. Stages change it in place. It is the run's only mutable state apart
from the objects listed under `services` below.

**`services`** (Section 9). A plain named list of 46 fields that E builds
once per fold (`R/fold-engine.R:1848-1895`) and passes to every stage. In
this document "services" means this list and nothing else. It holds two
kinds of fields:
- fixed inputs: instrument IDs, the strategy function and its parameters,
  the risk plan, calendars and epochs, feature ID maps;
- stateful objects: lists of closures or environments with their own
  internal state. These are the fold reader (`history_reader`), the
  availability provider, the valuation cursor, the corporate-action plan,
  the output handler, which publishes events, and the diagnostic writer.

Each stage receives the whole list and reads the fields it needs. Eleven
fields hold objects whose internal state changes during a run (ten measured,
`schedule_query` by its code); the rest never change.

**Carrier groups** (Section 10). What one stage hands to the next: the
decision packet, decision data, execution packet, decision, plan, stop
result. Each is a named list of plain typed vectors of equal length (columns,
not rows), checked once when built by `ledgr_carrier_problem()`
(`R/fold-carrier.R:207`); today that is every pulse, in the lean core only in
debug mode (pulse plumbing R1). Their exact fields are a spec in the code,
`R/fold-carrier.R:45-180`.

### 4.1 How writes land on a pulse, and what moving data costs

Every write goes to the next row of a buffer that already exists. One loop
runs one pulse at a time with the stages in a fixed order, so a row's
position is its order of writing. Each row also carries its own stamp:
- **Fill events.** P4 numbers them from `fold_state$event_seq` and the
  handler holds the block; P5 copies it into the event buffer
  (`R/output-handler.R:567`). The append check refuses a sequence that does
  not increase or a time that goes back (`R/accounting-replay.R:141-152`).
- **Diagnostics.** Stages stage rows in `pending_segments` (fixed capacity).
  P5, or E at a stop, drains them as one block stamped with the pulse time
  and numbered from `diagnostic_seq` (`R/fold-engine.R:268-293`).
- **Equity.** P1 writes row `n + 1` of a record preallocated to the pulse
  count (`R/fold-carrier.R:979`).

Nothing checks that equity row k belongs to pulse k; after a stop the record
is a shorter prefix and its `ts` column names the pulses.

In the lean core (pulse plumbing amendment): a fill becomes a compact record
in reserved rows, committed at P5, with the ledger's wide columns built at
the output boundary (R7, R9); only residual diagnostic rows are written,
directly (R10); equity goes straight into epoch vectors.

The spike replayed both workloads through stub stages that read the same
`services` fields, hand on that pulse's real outputs and write through the
real code. Both first variants (today's, and outputs preallocated and
overwritten) and the later lean variants (`lean.R`) reproduced every event,
diagnostic row and equity row exactly.
Microseconds per pulse (`evidence/timing.csv`):

| | momentum 40 x 504 | fill-heavy 500 x 1,260 |
| --- | ---: | ---: |
| real loop | 1,925 | 6,087 |
| moving the data, as today | 1,190 | 1,976 |
| of which per-pulse carrier and append checks | 476 | 825 |
| of which diagnostic staging | 714 | 445 |
| of which fill publication (block, hold, copy) | 60 | 929 |
| handing outputs on and `services` reads | under 40 | under 40 |
| lean compact shape, floor v1 (`evidence/lean_timing.csv`) | 22 | 71 |

The parts overlap and do not add up: each removes a whole component, so it
is no design's saving. Handing data between stages is nearly free; the cost
is fixed R work per pulse. Where the lean core checks and writes is decided
by the accepted [pulse plumbing amendment](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md).

## 5. Data structures, with examples

**Axes.** Positions live on the **run axis**, the run's fixed instrument
list (N). The strategy sees the **context axis**, this pulse's decision axis
(members, then held former members). `context_pos` maps one to the other.

```text
run axis:        AAA  BBB  CCC  DDD        positions = c(10, 0, 5, 0)
context (pulse): CCC  AAA                  context_pos = c(3L, 1L)
decision packet: position = positions[context_pos] = c(5, 10)
```

**Lot book** (Section 11). One flat structure for all instruments, not a list
of per-instrument lots. Instrument `i` owns slots `offset[i] + 1` to
`offset[i] + capacity[i]` of `lot_qty` and `lot_price`; its live lots, oldest
first, are slots `head[i]` to `tail[i]` of that segment. Dead slots hold NA.
Example: AAA buys 100 at 10, then 50 at 11, then sells 30 at 12; BBB is flat.

```text
offset   = c(0L, 4L)     capacity = c(4L, 0L)   # a full segment grows to max(4, 2 x capacity)
head     = c(1L, 1L)     tail     = c(2L, 0L)   # BBB empty: head 1, tail 0
lot_qty  = c(70, 50, NA, NA)                    # the sale consumed 30 of the oldest lot
lot_price= c(10, 11, NA, NA)
net_by_inst = c(120, 0)  cost_basis_by_inst = c(1250, 0)   # 70 x 10 + 50 x 11
total_cost_basis = 1250  realized_pnl = 60      # (12 - 10) x 30, no fee
```

The kernel `ledgr_lot_apply(book, input)` takes a block of operations on
distinct instruments: fills, openings and dispositions. It returns a new
book and one applied row per operation, and never changes the book it was
given.

**Prepared data** (Section 12). The substrate holds each bar field as one
matrix, instruments by sessions:

```text
bars$close[i, j]   = close of instrument i at session j     (N x T, NA where no bar)
bars$observed[i, j] = TRUE where a bar exists
feature_values$return_63[i, j] = the feature at session j  (same N x T shape)
history_reader$pulse_columns[k] = the session column of pulse k
```

At 500 instruments and 5,040 sessions each plane is 20 MB. History reads also
build full-size mask planes lazily, in the substrate's `history_memo`. The
**read service** is the object behind `ledgr_history_matrix()` and
`ledgr_history_frame()`. Each decided pulse gets a **view** on it: the read
service plus the pulse's cutoff column, so a strategy can read only the past.
In the lean core, stages pass positions into these planes rather than copying
columns out of them (pulse plumbing R6).

**Chunked hydration** (lean core, whole-planes amendment 2026-11-08,
Section 12.3). The lean core keeps the pin's full N x T planes, but fills
them in place from one bar query per chunk of sessions, so it never holds a
long frame of the whole history. The values, admission and evidence of every
read stay the same. (The tiles approved with LDG-3215 were replaced; the
amendment records why.)

## 6. What the first checkpoint changes

| Piece | Today | Lean | Proven at |
| --- | --- | --- | --- |
| Lot kernel | `ledgr_lot_apply`, used by P4, replay, opening import and terminal dispositions | one R kernel with no call into the old arithmetic; compiled later only through WS14, with this R kernel as the reference (pulse plumbing R12) | the kernel boundary, on every captured call |
| Preparation | full N x T planes, one long bars query, full feature matrices | whole planes filled in place by chunked bar queries, no long frame (Section 12.3, amended 2026-11-08) | bar hydration, substrate, feature series, fold-reader packets and every registered history read |
| Recorder | none | captures every boundary in Section 14 from the pin | its own replay check |

The stages, E and every other existing function stay as they are.

## 7. Terms and units

| Term | Meaning |
| --- | --- |
| E, P1-P5 | The envelope and the five stages (Section 3). "P2 skip" and "P3 skip" are the scheduled-skip replacements. |
| Boundary | A function whose complete input and output the recorder captures (Section 14). |
| Owner | The one function or object that may write a field. Everything else reads it. |
| Fixed / mutable | Fixed: never changes after E builds it. Mutable: changes during the run. For `services` this was measured: each field's full serialization was hashed at the fold's first stage call and at its end, over 45 folds of ten workloads. `schedule_query` is mutable by its code but unchanged in every workload. |
| (s) | A read or write found only in the code, not in the probe: an argument passed on but never evaluated, or a branch no workload reached. |
| A0 workloads | The eight small reference workloads of `dev/bench/v0_2_3_output_freeze/`. |
| Units | `money`: account currency. `qty`: instrument units, signed, long positive. `epoch`: UTC seconds as a double. `sessions`: a count of sessions. `pos`: a 1-based index. `code`: a position in a fixed word list, 0 meaning empty. POSIXct appears only at output boundaries, in four fold-state slots, in three `services` axes (`bar_axis`, `pulses_posix`, `execution_opportunities_posix`) and in the observation's `ts`. |
| Axes | `run` (N), `context`, `row` (a group's own rows), `segment` (the total of a code list), `session` (T columns), `pulse`. |

**Time values in the lean core (maintainer, 2026-11-06).** Every time inside
the fold is an `epoch`: the four POSIXct fold-state times, the three
`services` axes and the observation's `ts`. E prepares one POSIXct pulse axis
that `ctx$ts_utc` indexes; results, the completion record and exception
diagnostics convert at the output boundary. Users see no change
([Typed Fold Carrier](../contracts.md#contract-execution-fold-carrier); the
manual's "No POSIXct in the hot loop").

# Part B. Reference

## 8. Fold state slots

Owner: E. Validator: `ledgr_fold_state_validate()`
(`R/fold-phase-contract.R:82-155`), at creation and after a stop, never per
pulse. Slots: `R/fold-phase-contract.R:1-24`. In the lean core, internally
assembled state and the state after a stop are checked only in debug mode
(pulse plumbing LR-17).

| Slot | Type, axis | Unit | Invariant | Written by (line) | Read by |
| --- | --- | --- | --- | --- | --- |
| `cash` | double scalar | money | finite | P1 settlement `R/fold-engine.R:248`; P4 `:1512` (ordered scan `:1506`) | P1, P2, P3, P3 skip, P4, P5 |
| `positions` | double run, unnamed | qty | finite; a fill or disposition sets touched positions from the book net (`:1505`); imported positions are kept as given (C:331-336) | P1 `:249`; P4 `:1511` | P1, P2 (`ledgr_position_fact_source`), P3, P3 skip, P4, P5 |
| `lot_state` | lot book (Section 11) | Section 11 | book rules with `reduction = FALSE` | P1 `:250`; P4 `:1478`, compiled `:1428` | P1 (equity row), P2 (position facts), P4 |
| `strategy_state` | list of declared fields | declared | aligned to `state_axis` | P1 align `:547`; P5 `:1629` | P1, P2 (`ledgr_strategy_state_view`), P5 |
| `position_facts` | list(`entry_bar`, `exit_bar`), integer run | session pos | NA when not anchored (`R/position-facts.R:1-9`) | P1 `:242`; P4 `:1432`, `:1482` (`R/position-facts.R:197`) | P1, P2, P4 |
| `state_axis` | character context IDs or NULL | ID | the axis `strategy_state` is aligned to | P1 `:555` (s); P5 `:1627` | P1 |
| `state_axis_changed` | logical scalar | flag | not NA | P1 `:554` (s); P5 `:1628` | validation only |
| `event_seq` | integer scalar | sequence | at least 1; the next ledger sequence | P1 `:380`, `:411`, `:495`; P4 `:1436`, `:1493` | P1, P3 (implicit block), P4 |
| `status` | character scalar | token | non-empty; `DONE` until a stop | E stop `R/fold-phase-contract.R:198` | E completion `R/fold-engine.R:2039-2047`, empty run `:1906`, result `:2088` |
| `stop_reason` | character scalar | token | NA until a stop | E stop `R/fold-phase-contract.R:199` | E completion |
| `affected_exposure` | list(`value`, `details`, `ts_utc`, `specified`) | money; POSIXct | the four fields present | E stop `:200` | P3 (s) affordability stop `R/fold-engine.R:1195`; E completion |
| `processed` | integer scalar | pulses | non-negative | P5 `:1631`; E stop `R/fold-phase-contract.R:206` | P5; E telemetry sampling `R/fold-engine.R:1935`; E stop; E result `:2089` |
| `full_run` | logical scalar | flag | not NA | P5 `:1660` | E completion and result |
| `last_fully_valued` | POSIXct scalar | time | the last valued pulse | P1 `:586` | E completion |
| `last_executed` | POSIXct scalar | time | the latest fill time | P5 `:1550` | P5; E completion |
| `frozen_set` | character IDs | ID | held instruments with a frozen mark | P1 `:545` | P1 |
| `current_stage` | character scalar | label | non-empty | E `:1932`; P1 `:304`; P2 `:823`, `:1015`; P3 `:1094`; P4 `:1389` | E exception diagnostic `:2072` only |
| `current_ts` | POSIXct scalar | time | the current pulse | E `:1931` | E exception diagnostic `:2071` |
| `pending_segments` | diagnostics staging (carrier) | rows | used prefix valid; capacity fixed in E `:1795-1797` | stages via `ledgr_fold_staging_add`, `_add_residual`, `_write` (`R/fold-carrier.R:876-928`); P2 skip `:673` and E's skip row `R/fold-engine.R:1969-1977` stage rows; E stop; flush drains `:286-287` | flush; P1-P5; P2 skip `:673`; E stop `R/fold-phase-contract.R:201` |
| `equity_facts` | equity record (carrier) | money; epoch | rows preallocated to the pulse count | P1 `R/fold-engine.R:633` (`R/fold-carrier.R:979`) | P1; E result `R/fold-engine.R:2096` |
| `diagnostic_seq` | integer scalar | rows | non-negative; rows drained so far | flush `:288`; P5 through the flush it calls `:1599` | P3, flush; P5 through the flush it calls `:1599` |
| `telemetry_idx` | integer scalar | samples | non-negative | P5 `:1635` | P5 |

`current_stage`, `current_ts` and `pending_segments` change on every pulse,
so a whole-state comparison names them; it does not skip them.

## 9. `services` fields

Owner: E for the list; a stateful object owns its own internal state.
Nothing validates the list as a whole; each field is checked by its
producer or where the table says. Section 14 freezes nine of the eleven
mutable fields and records the calls of `output_handler` and
`diagnostic_writer`. Lines are `R/fold-engine.R` unless named.

| Field | Type | Fixed / mutable (code) | Read by (helper) | Producer |
| --- | --- | --- | --- | --- |
| `run_id` | character | fixed | P1 (`ledgr_accounting_rows`), P2, P3 (implicit blocks), P4 (compiled), P5 (flush) | E `:1672` |
| `instrument_ids` | character run | fixed | every stage; P2 skip (s) | E `:1673` |
| `id_to_idx` | integer | fixed | no stage | E `:1674` |
| `history_reader` | list of closures | mutable: read counter `R/history-substrate.R:507-511`; substrate memo `R/history-frame.R:151-158`, written by later reads | P1 (`bars`, `view`, `pulse_columns`) | `ledgr_history_substrate_fold_reader`, `R/history-substrate.R:488` |
| `empty_df` | data.frame | fixed | P2 (s) | E `:1753` |
| `runtime_projection` | projection (Section 12) | fixed | P2 (`ledgr_update_pulse_context_helpers`) | `R/backtest-runner.R:675`, `R/sweep.R:285` |
| `projection_pulse_idx` | integer pulse | fixed | P1 (settlement install), P2 | E `:1762` |
| `def_ids` | character | fixed | P2 (s) | E `:1755` |
| `active_alias_map` | named character or NULL | fixed | P2 (s) | E `:1698` |
| `risk_plan` | compiled risk plan | fixed; checked once `:1699` | P2 (`ledgr_apply_risk_plan`) | E `:1699` |
| `execution_seed` | integer or NULL | fixed | P2 | E `:1702` |
| `pulse_seeds` | integer pulse or NULL | fixed | P2 (`ledgr_pulse_seed_at`, `R/rng.R:101`) | E `:1711` |
| `strategy_fn` | function | mutable only through user state in its closure (1 of 45 folds) | P2 (`ledgr_call_strategy_fn`) | E `:1675` |
| `strategy_params` | list | fixed | P2 (`ledgr_call_strategy_fn`, strategy helpers) | E `:1676` |
| `strategy_call_signature` | character | fixed | P2 | E `:1677` |
| `strategy_is_functional` | logical | fixed | P2 | E `:1678` |
| `strategy_state_declaration` | declaration | fixed | P1 (s), P5 (`ledgr_strategy_state_defaults`) | execution spec |
| `strategy_state_default_scalars` | list | fixed | P1 (s), P5 (`ledgr_strategy_state_apply_values`) | execution spec |
| `availability_provider` | provider | mutable: cursor `seek` `R/availability-provider-prepared.R:316-343` | P1 (`decision_view`), P3 (`ledgr_carrier_execution_view`) | `R/history-substrate.R:1621` |
| `valuation_state` | list of closures | mutable: `advance` cursor `R/availability-economics.R:82-107` | P1 | E `:1733` |
| `corporate_action_plan` | plan or NULL | mutable: state environment `R/corporate-action-settlement.R:243` (8 folds) | P1 (`check_clocks`, `post`, `check_quantity_effects`, `has_disposition`, `post_disposition`; `:368-411`), P4 (`bind_boundary`); E (`event_kinds` `:1745`, `bind_boundary` `:1922`) | execution spec |
| `terminal_policy` | policy | fixed | P1 (`ledgr_terminal_resolve`) | E `:1837` |
| `output_handler` | handler | mutable: buffers and connection | P1 (passed to corporate-action `post`, `post_disposition` and `ledgr_disposition_post`, which call `append_event_rows`), P4, P5 | caller |
| `availability_feature_name_state` | list | fixed | P2 (s) | E `:1815` |
| `availability_feature_lookup_state` | list | fixed | P2 (`ledgr_attach_feature_helpers`) | E `:1822` |
| `context_build_counts` | environment | mutable: `R/pulse-context.R:88-90` (6 folds) | P2 (`ledgr_refresh_pulse_context_lookup`) | E `:1812` |
| `context_preparation_counts` | environment | fixed in the fold: written only by E `:1813-1847` | P2 (held in each context lookup, `R/pulse-context.R:657`) | E `:1813` |
| `bar_axis` | POSIXct session | fixed | P2 (`ledgr_position_fact_source`) | E `:1876` |
| `position_fact_fill_axis` | list | fixed | P4 (`ledgr_position_fact_fill_bar`) | E `:1830` |
| `position_fact_unknown_basis` | character | fixed | no stage | execution spec |
| `position_fact_unknown_basis_mask` | logical run | fixed | P2 (`ledgr_position_fact_source`) | E `:1879` |
| `pulse_notes` | environment | mutable: P2 writes `sizing_skipped` `:819` and `raw_sizing_notice_written` `:925`; exposed to the strategy as `ctx$.notes`, so values read back from it are user output and checked under pulse plumbing R2 | P2 | E `:1838` |
| `schedule_query` | closure | mutable: memoizes each newly queried schedule `R/strategy-schedule.R:174-176` | P2 (s), only through `ctx$.schedule_query` `:778` | E `:1842` |
| `execution_opportunities_posix` | POSIXct or NULL | fixed | P1 (execution packet `exec_ts`) | execution spec |
| `execution_epochs` | double, epoch | fixed | P3 | E `:1729` |
| `execution_epoch_valid` | logical | fixed; checked once `:1730` | P3 | E `:1730` |
| `cost_resolver` | function | fixed | P3 (`ledgr_plan_resolve`) | execution spec |
| `pulses_posix` | POSIXct pulse | fixed | P4 | E `:1679` |
| `use_compiled_spot_fifo` | logical | fixed | P3, P4 | E `:1717` |
| `event_mode` | character | fixed; retired in the lean core with `execution_mode` (LR-12) | P4, P5 (s) | E `:1713` |
| `diagnostic_writer` | list of closures | mutable: `R/availability-diagnostic-writer.R:89-205` | P3 (`can_encode`, `append_implicit`), P5 flush (`keep`, `append_block`, `record_coverage`) | E `:1803` |
| `telemetry` | environment | mutable: P5 `:1637-1648`, E `:2084-2085` | P5 | execution spec |
| `telemetry_stride`, `checkpoint_every`, `max_pulses` | integer, integer, double | fixed; `checkpoint_every` retires with `execution_mode` (LR-20) | P5 | E `:1682-1684` |
| `decision_due` | logical pulse or NULL | fixed | P1, E `:1958` | E `:1895` |

## 10. Groups passed between stages

Each value is owned by the stage that builds it and never written after that
stage returns. Carrier groups are checked once by `ledgr_carrier_problem()`
(`R/fold-carrier.R:207`) through their constructor. Rows marked "plain" are
ordinary lists that nothing checks. Every group is built fresh on every
pulse, so today every check also runs on every pulse: about nine to ten per
pulse on the spike workloads, counting P3's execution view
(`check_census.csv`). In the lean core these group checks run only in debug
mode (pulse plumbing R1, LR-13).

| Group | Fields and units | Producer (line) | Validator | Consumers |
| --- | --- | --- | --- | --- |
| decision packet | spec `R/fold-carrier.R:46-65`. `pulse_idx` pos; `ts` epoch; `context_pos` pos; `cash`, `positions_value` money; `position` qty; `member`, `held`, `buyable`, `target_restricted`, `priced`, `permissible`, `frozen` flags; `restriction_*` code list; `status`, `lifetime` provider codes; `terminal_event`, `lifetime_fact_id` text; `mark`, `reference` money per unit; `source_ts` epoch; `mark_age` sessions; `mark_source` code | P1 `R/fold-engine.R:589-598`, from `ledgr_carrier_provider_view` (`R/fold-carrier.R:549`) | `ledgr_carrier_packet` `R/fold-carrier.R:488` | P2, P3, P5, P2 skip |
| decision data | spec `:66-72`. OHLC money per unit; `volume` qty; `observed` flag; `source_row` pos; `source_column` session pos; `history` the pulse's view | P1 `R/fold-engine.R:602-612` | `ledgr_carrier_packet` | P2 only; E drops it `:1988` |
| execution packet | spec `R/fold-carrier.R:73-77`. `exec_ts` epoch; `has_next` flag; next-session OHLC money per unit and `volume` qty, run axis | P1 `R/fold-engine.R:620-628` | `ledgr_carrier_packet` | P3 only |
| observation (plain) | `pulse_idx`, `ts` (POSIXct), `ts_iso`, `positions_value`, `packet`, `data`; clocks `sample_start`, `t_feats`, `t_bars` | P1 `:648-661` | none | P2-P5 |
| decision | spec `R/fold-carrier.R:78-83`. `context_pos` pos; `strategy_qty`, `target_qty` qty on context; `actionable_k` context ordinals that must trade; `state_update`, `intent_reason` opaque | P2 `R/fold-engine.R:1068-1075`; skip `:688-695` | `ledgr_carrier_decision` `R/fold-carrier.R:495` | P3, P5 |
| decision extras (plain) | `diagnostic_decision`, `diagnostic_risk` (unexpanded diagnostic segments); clocks `sample_start`, `t_ctx`, `t_strat`, `t_target` | P2 `R/fold-engine.R:1076-1083`; skip `:696-701` | segment builder `R/fold-carrier.R:821` | P3, P5 |
| plan (`batch`), with fill and rejection | spec `R/fold-carrier.R:91-113`. Plan: `expected_final_cash` money; `economic_event_kinds` codes. Fill: `k` ordinal, `pos` pos, `side` +1/-1, `qty` qty, `price` money per unit, `fee`, `cash_delta` money, `position_delta`, `position_before`, `planned_position_after` qty, `exec_ts` epoch, info code list. Rejection: `k` ordinal, `pos` pos, `emit`, `primary`, reason code list, `resolved_price` money per unit, `exec_ts` epoch, `position` qty | P3 `ledgr_fold_build_availability_pulse_plan` `R/fold-engine.R:1126`; skip `:709-720` | `ledgr_carrier_plan` `R/fold-carrier.R:501` | P4, P5 |
| plan extras, apply result (plain) | clocks `sample_start`, `t_target`, `t_fill`; P4 returns `sample_start`, `t_event`, `t_state` | P3 `R/fold-engine.R:1338-1343`; P4 `:1513-1517` | none | P4, P5 |
| execution view | spec `R/fold-carrier.R:86-90`. `member`, `restricted` flags; reason code list; one row per instrument that must trade | P3 `R/fold-engine.R:1120` | `ledgr_carrier_execution_view` `R/fold-carrier.R:622` | P3 only |
| publication | spec `R/fold-carrier.R:117-133`. Ordered `ledger_events` columns: IDs and tokens text, `ts_utc` epoch, `qty`, `position_delta` qty, `price` money per unit, `fee`, `cash_delta` money, `event_seq` sequence, typed missing evidence | P4 handler `ledgr_fill_event_payload` `R/backtest-runner.R:92` (called `R/output-handler.R:538`, `R/ledger-writer.R:142`) | `ledgr_carrier_new` `R/fold-carrier.R:507`, at `R/backtest-runner.R:108-111`, `:138-140` | the handler, which keeps it. In the lean core replaced by compact fill records in reserved rows; the wide ledger columns are built at the output boundary (R7, R9) |
| leg | spec `R/fold-carrier.R:134-138`. `event_seq`; `qty` qty; `price`, `fee`, `realized_pnl` money; `ts_utc` epoch | P4 handler `ledgr_fill_leg_block` `R/output-handler.R:44` (called `:769`) | `ledgr_carrier_new`, at `R/output-handler.R:70` | the memory sink, which keeps it |
| stop result | spec `R/fold-carrier.R:175-179` | P1 `R/fold-engine.R:353`; P2 `:1006`; P3 `:1191` | `ledgr_fold_stop_result` `R/fold-phase-contract.R:161` | E only |

## 11. Lot kernel boundary

`ledgr_lot_apply(book, input)` (`R/lot-accounting.R:402-704`) is the one
FIFO arithmetic (layout example in Section 5). It returns `list(book,
applied)` or raises a condition, and never changes its input book (C:325-330).

| Group | Fields, type, unit | Invariant | Validator (where) | Lean core: external check and phase; kept refusal; debug check; unit test |
| --- | --- | --- | --- | --- |
| book | `offset`, `capacity`, `head`, `tail` integer run (slot pos); `lot_qty` double slots (qty, signed); `lot_price` double slots (money per unit); `net_by_inst` double run (qty); `cost_basis_by_inst` double run (money); `total_cost_basis`, `realized_pnl`, `realized_comp` double scalars (money) | C:281 and `R/lot-accounting.R:50-67`: disjoint segments in axis order; live lots `head..tail`; dead slots NA; finite totals; a flat net is exactly 0; cached net and basis equal the lot sums only for books built by openings | `ledgr_lot_book_problem` `:68`; `reduction = TRUE` only when built from openings (`:819`); `FALSE` at fold entry (`R/fold-engine.R:203`), in fold-state validation, at the compiled unpack (`R/compiled-spot-fifo.R:134`) and in the kernel's overflow check (`:566`) | external: imported opening and carried books at E (`R/lot-accounting.R:819`), replayed books through the read validator; kept: corrupt book at fold entry, `ledgr_lot_state_invariant` (`R/fold-engine.R:203-207`); debug: `ledgr_lot_book_problem` after every kernel call; test: disjoint segments, live `head..tail`, dead slots NA, flat net exactly 0, cached sums for books built by openings, finite totals |
| lot input | `operation` integer (1 fill, 3 opening, 4 disposition), `pos` integer, `side` integer; `qty` qty, `price` money per unit, `fee` money, `position_before` qty, `realized_model_pnl` money | C:290; distinct positions in one call | `ledgr_lot_input` `:286-336`, in the operation wrappers `:707-729`. In the lean core the economic input rules stay (R3); shape re-checks on input ledgr built are debug-only (LR-18) | external: none inside the fold (P3 builds it from checked data); import and replay inputs at their entry; kept: position outside the axis and the economic rules of C:290, `ledgr_invalid_lot_fill`; debug: shape, type and distinct-position checks (LR-18); test: each operation's sign and value rules, fee and witness recycling |
| applied row | eight doubles per row: `position_before`, `position_after`, `close_qty`, `open_qty` qty; `realized_close`, `realized_delta`, `event_realized`, `event_cost_basis` money | C:291; the close/open split is checked against the lots before and after | `ledgr_lot_applied` `:351-394`, every call. In the lean core this self-check is debug-only (LR-13); the contracted refusals below stay (R3) | external: none; kept: none of its own; debug: `ledgr_lot_applied` (LR-13); test: close/open split against the lots before and after, an opening closes nothing, finite values, split within its slack |
| refusals | `ledgr_invalid_lot_fill` (axis `:405-410`, overflow `:592-596`); `ledgr_lot_state_invariant` (opening through an opposing lot, disposition exhaustion `:604-613`; capacity `:648-653`); witness mismatch through `ledgr_accounting_event_error` (`:598-603`) | the earliest failing row refuses; within a row: closing overflow, opening through an opposing lot, disposition exhaustion, realized witness, later overflow (`:549-615`) | in the kernel, as it runs | external: n/a; kept: all, same classes and order (R3); debug: none extra; test: each refusal, earliest failing row first, in-row order as listed |

| Caller | Pinned entry | Census calls (A0 / fill-heavy / tests) |
| --- | --- | --- |
| fold P4 fill block | `ledgr_fold_fill_candidate` `R/fold-engine.R:1355`, through `ledgr_lot_fill` | 56 / 1,249 / 12,795 |
| replay and readers | `ledgr_replay_accounting_events` `R/accounting-replay.R:445`, blocks `:491`, through `ledgr_lot_apply_blocks` `R/lot-accounting.R:747` | 124 / 1,250 / 103,238 |
| opening and carried-lot import | `ledgr_lot_book_from_opening` `R/lot-accounting.R:786`, called by `R/backtest-runner.R:596` | 27 / 0 / 416 |
| terminal disposition and recovery | `ledgr_disposition_post` `R/terminal-outcomes.R:125`, kernel `:170` | 7 / 0 / 63 |

The census also counts 40,019 direct calls from tests and one P4 call outside
the candidate (`../../../dev/bench/v0_2_3_ws16_entry/evidence/fifo_blocks_tests.csv`).
P4 finds its earliest failing fill by bisecting block prefixes itself
(`R/fold-engine.R:1366-1379`), one kernel call per prefix. That `failed`
index is a P4 output, not a kernel output. The compiled spot FIFO
(`R/fold-engine.R:1411-1446`, `R/compiled-spot-fifo.R:109`) does not call the
kernel and is outside this checkpoint.

## 12. Prepared data and the preparation adaptation

### 12.1 Today's prepared data

| Object | Fields | Type, axis, unit | Producer | Owner, lifetime | Lean core: external check and phase; kept refusal; debug check; unit test |
| --- | --- | --- | --- | --- | --- |
| substrate | `substrate_version`, `clock_kind`, `snapshot_hash`, `policy_identity`, `history_policy`, `source_start_utc`, `data_start_utc` | scalars; POSIXct times | `ledgr_history_substrate` `R/history-substrate.R:1499-1619` | immutable; one per execution | external: snapshot open, sealing and hash verification, then identity and axis checks once in preparation (`R/history-substrate.R:1509-1530`); kept: their existing refusals; debug: none; test: identity unchanged by tiling |
| substrate | `instrument_ids`, `instrument_index`; `axis`, `pulse_index` | character N with ID-to-pos map; POSIXct T with ISO-name-to-pos map | `:1599-1602` | immutable | external: preparation, as above; kept: as above; debug: none; test: one global instrument map serves every tile |
| substrate | `bars`: `open`, `high`, `low`, `close`, `volume` double N x T (money per unit; qty), `observed` logical N x T | instruments by sessions; NA where no bar | `ledgr_history_substrate_bar_matrices` `:422-461`; duplicate bars refuse `:448` | immutable | external: import and sealing, plus coverage (`:94`) and duplicate bars, `ledgr_invalid_history_substrate` (`:448`), once in preparation; kept: both; debug: none; test: tile planes equal the full planes' values and absence |
| substrate | `bar_gap_runs` per field | runs of missing values (session pos) | C++ `ledgr_cpp_history_gap_runs` `:1575-1581` | immutable | external: none (derived); kept: none; debug: run bounds; test: a run crossing a tile edge stays one run |
| substrate | `segments` (`lifetime`, `lifetime_terminal`), `segment_counts`, `sessions`, `provider_plan` | typed segment columns with effective and knowledge times (epoch); counts; calendar; provider plan holding membership and status facts | `:1547-1589` | immutable | external: fact knowledge, `ledgr_availability_data_require_fact_knowledge` (`:1531`), once in preparation; kept: its refusal; debug: none; test: segment resolution unchanged across tiles |
| substrate | `history_memo` | environment of mask planes built on first use (Section 12.2) | `:1615` | mutable; never staged | external: none (derived); kept: none; debug: mask consistency; test: per-tile masks equal full-plane masks at every cutoff |
| substrate | `feature_projection` | projection | `ledgr_history_substrate_bind_features` `:409-420` | immutable after binding | external: feature outputs once in preparation, `ledgr_invalid_feature_output` (with the accepted post-warmup NA decision); kept: it; debug: none; test: tile-served feature reads equal full-matrix reads |
| projection | `feature_values` | per feature ID a double N x T matrix, dimnames IDs x ISO pulses | `R/runtime-projection.R:1-55` | immutable | external: shape once, `ledgr_invalid_runtime_projection` (`R/runtime-projection.R:10-36`); kept: it; debug: none; test: as `feature_projection` |
| projection | `feature_planes` | per feature, sparse evidence keyed `(row - 1) * n_pulse + col`, sorted | `ledgr_projection_index_planes` `R/runtime-projection.R:62-102` | immutable | external: none (derived); kept: none; debug: key order; test: evidence identical per tile |
| projection | `instrument_index`, `pulse_index`, `pulses_posix`, `pulses_iso`, `feature_engine_version`, `alias_index` | maps and identity | `:39-52` | immutable | external: preparation; kept: none; debug: none; test: maps unchanged by tiling |
| read service | `substrate`, `feature_defs`, `feature_names` | locked environment | `ledgr_history_read_service` `R/history-frame.R:461-481`, which first builds the mask summaries `:446-457` | fixed per fold | external: history request arguments at each request (user code, R2; `R/history-frame.R:991-1043`); kept: their refusals, e.g. `ledgr_invalid_history_field`; debug: none; test: every registered history read returns identical frames, matrices and metadata on tiles |
| view | `service`, `cutoff_col` (session pos) | list | `ledgr_history_view` `R/history-frame.R:483-488` | one per decided pulse; never changed | external: none (built by E per pulse); kept: none; debug: cutoff within the axis; test: a view never reads past its cutoff |

### 12.2 Where data is read and allocated, and what tiles change

Each row is an existing function the checkpoint keeps. "Today" is what
`tile_probe.R` recorded on a history test fixture (late-known lifetime fact,
bar gap, price carry) and on the 40 x 504 momentum run
(`tile_access_by_site.csv`). Tiles may change only how data is stored,
fetched and allocated; the calculation, order, admission and evidence stay.
LDG-3215 chooses widths, residency and eviction.

> Whole-planes amendment (2026-11-08): the "Change for tiles" column below
> records the superseded tile design. Under Section 12.3 only bar hydration
> changes (chunked queries into preallocated whole planes); every other row
> keeps the pin's storage and access.

| Function (pinned) | Today | Change for tiles |
| --- | --- | --- |
| bar hydration: `ledgr_precompute_fetch_bars_frame` `R/precompute-features.R:477`, called from `R/history-substrate.R:320`; the runner's own query `R/backtest-runner.R:629` | one long query over every instrument and session, ordered by instrument and time (20,160 x 7 at 40 x 504) | query by tile session range into tile planes; same rows, values and duplicate refusal |
| bar planes `R/history-substrate.R:422` | six N x T planes, instruments by sessions | time-major tiles (sessions x stored instruments) with one global instrument map and explicit absence (skeleton Section 3) |
| gap runs `:1575-1581` | runs over each full plane | runs computed across tile edges; a run crossing an edge stays one run |
| fold-reader packets `:465-486`, `:510-529` | one column of every plane per packet; `next_bar` reads the next column | tile column read; `next_bar` may cross a tile edge |
| feature input `R/history-features.R:169-218` | one instrument's row from column 1 to the range end (41 calls for 40 instruments) | gather that instrument's prefix across tiles; the gathered row is a measured allocation |
| feature output `R/history-features.R:456-460`, written `:487` | one N x T matrix per feature, written by instrument and knowledge range | write each range into tile output planes; no full matrix |
| payload and projection: `ledgr_history_precompute_payload` `R/history-substrate.R:376-407`; `ledgr_projection_from_payload` `R/runtime-projection.R:134-187`; run path `ledgr_projection_from_feature_matrix` `:108-132` | sweep and precompute split each matrix into per-instrument vectors, then rebuild an N x T matrix; the run path wraps the matrices | the projection serves tile ranges; any split or rebuild copy is counted |
| memo masks and carry sources: `ledgr_history_prepare_masks` `R/history-frame.R:60-95`, `ledgr_history_prepare_positions` `:101-121`, `ledgr_history_mask_barrier` `:126-146`, overlays `:186-204` | full-axis planes: base masks N x T, carry source N x T per field, last barrier N x T, a 1 x T overlay per late-known instrument fact | prepared per tile, or kept whole and counted in the working set (LDG-3215 decides); overlays keep the cutoff and vintage choice (`:207`, `:257`) |
| compact bar read: `ledgr_history_bar_compact` `:625-663`, C++ through `ledgr_history_value_slice` `:602-623` | the whole stored plane and the full masks go to C++ with row and column indices; carry reach starts at `dependency_first` (`:535-544`) | pass a gathered slice of the requested rows and columns `dependency_first` to cutoff, with remapped columns, or tile-aware access in the same C++ |
| long bar read: `ledgr_history_bar_evidence` `:287-325` | `stored[rows, columns]`; carried values read by linear index into the stored plane (`:298-305`), possibly before the window | gather the window and every referenced source column |
| feature reads: compact `:665`, evidence `:359-432` | `feature_values[rows, columns]`, `observed[rows, columns]`, the base-mask slice | tile range gather |
| pulse feature read: `ledgr_projection_feature_vector_accessor` `R/runtime-projection.R:232-257` | one projection column per feature per decided pulse | tile column read |
| valuation cursor `R/availability-economics.R:3-11` | holds `bars$close`, the full N x T plane | reads closes by tile column |

The probe found no function that needs more than storage, fetch and
allocation changes, so this ticket does not return `NEEDS_TYPE_2`. Other
reused functions, unchanged: snapshot open, sealing and verification
(`ledgr_snapshot_ensure_handle`); fact segments and their resolvers
(`R/history-substrate.R:539-1495`); the provider plan
(`R/availability-provider-prepared.R:346`); feature certification and
calculation (`R/history-features.R:19`, `:282-407`); treatment and carry
(`R/history-treatment.R`); the read plan and admission
(`R/history-frame.R:991-1227`, `:770-829`); the C++ history kernels
(`src/`); projection lookups (`R/runtime-projection.R`); the strategy context
(`R/pulse-context.R`).

### 12.3 Whole planes and chunked hydration (whole-planes amendment, accepted by the maintainer on 2026-11-08)

The tile design approved on 2026-11-07 (LDG-3215) was built and proved exact
in LDG-3216 (8a82831f), then measured against the pin in
`dev/bench/v0_2_3_ws28_prep_diag/`: up to 2x on short history reads, because
every read sliced and copied tile pieces in R before the pinned C++ kernels
ran, for about 6% at the private H1 run peak. The
[whole-planes amendment](../rfc/rfc_lean_core_whole_planes_v0_2_3_seed.md)
replaced it; its Sections 2-3 hold the measurements.

| Choice | Value | Reason |
| --- | --- | --- |
| Planes | the pin's representation: each bar field, `observed`, each feature series and each derived plane (expected mask, last barrier, carry sources) is one instruments x sessions matrix, allocated once at full size | Reads, packets and the C++ kernels take whole matrices and positions without a copy. Whole planes measured r1-r6 at 0.98-1.14x pinned against 1.07-2.09x for the best tiled variant (8 rounds, 500 x 5,040). |
| Hydration | one pinned bar query (`ledgr_precompute_fetch_bars_frame` with the range) per chunk of 4 x max(252, ceiling(126,000 / instruments)) sessions through the verified handle, scattered into the preallocated planes by position (`collapse::fmatch`); duplicate bars refuse as the pin's do | No whole-history long bar frame (the entry record's +142-160 MiB at 500 x 5,040 and +1,009-1,081 MiB on H1). A chunk is 1,008 sessions at 500 instruments and on H1 and one query on the long intraday shapes. Peak during preparation, MiB: 903 against the pin's 979 at 500 x 5,040, 1,683 against 2,539 on H1. |
| Derived planes, features, reads | the pinned code, unchanged, over the whole planes; masks built on first read as the pin builds them | One semantic path; nothing to recycle, so retained results are ordinary R values. |
| Spilling | none: no run-local file | Unchanged from the tile measurement: a spill file costs what a memory copy costs because the OS cache serves it, and the peak is set elsewhere (Cut 12 decision 6). |
| Feature input | the existing per-instrument input and calculation, unchanged | Same sequence, knowledge ranges, restarts and arithmetic. |

**Memory claim** (Cut 12 decision 6, amended): no whole-history long bar
frame, and the lean preparation peak at most the pinned arm's on every
registered shape. History-length growth is reported, not bounded. The run
peak is set after preparation in every arm measured (H1: pinned 4,875 MiB,
tiles 4,500, whole planes 4,767).

## 13. Validation placement

> R1-R5 and pulse-plumbing Section 4 decide validation placement. For every
> field record type, axis, unit, invariant, producer, owner, external
> validator and phase, retained R3 refusal/class/order, debug assertion and
> module-property test. Internal construction is not a production validation
> boundary. Publication retains P3 effects and uses R7-R10 committed ranges,
> including P1 and stop drainage. Recorder captures are copied at the semantic
> boundary under R13; worker debug mode is explicit.

Scope (maintainer, 2026-11-06): this checkpoint fills the lean-core column
for the fields its code touches, Sections 11 and 12.1. Each later family
fills its own stage's rows at its cut, before its code.

| Guarantee | Checked at | Trusted after |
| --- | --- | --- |
| Substrate identity and axis | `R/history-substrate.R:1509-1530`; rectangular coverage `:94`; duplicate bars `:448` | every read |
| Projection shape | `R/runtime-projection.R:10-36`: named feature IDs, N x T double matrices | every feature read |
| Fact knowledge | `ledgr_availability_data_require_fact_knowledge` `R/history-substrate.R:1531` | segments and masks |
| Fold state | `R/fold-phase-contract.R:82`, at creation and after a stop. In the lean core the internally assembled state and the state after a stop are checked only in debug mode (pulse plumbing LR-17) | stages |
| Risk plan, execution epochs | once in E, `R/fold-engine.R:1699`, `:1730` | P2, P3 |
| Carrier groups | once at construction (Section 10), which today is every pulse: 238 us per pulse on momentum, 389 on fill-heavy. Only the conditions that can fail on data cost 10 and 25 (spike `checks_timing.csv`). Under the accepted [pulse plumbing amendment](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) (R1-R3) the lean core checks ledgr's own groups only in debug mode | consumers |
| Fill events | the publication group check (Section 10), then the append check `ledgr_validate_accounting_append` `R/accounting-replay.R:88` (called `R/output-handler.R:468`), about 250 us per fill block whatever its size; the same check runs again on read (typed accounting synthesis 3.4). Under the amendment (R4) the fold's own events are checked on read only | the event buffer |
| Diagnostic staging | capacity per row (C:223-229); the staging group at E and at each drain. In the lean core the staging and writer-block assertions are debug-only and the capacity refusal stays (LR-17) | the writer |
| Strategy return, post-risk targets | `ledgr_validate_strategy_targets` `R/fold-engine.R:868`; `:1020-1022`. In the lean core the strategy return stays checked on every decided pulse; the post-risk quantity re-check is debug-only, and post-risk admissibility and short-exposure refusals stay (LR-16) | P3 |
| History requests | at the request (`R/history-frame.R:991-1043`, lookback `:515`, cutoff `:1084`) | the read |
| Lot input, applied rows, dynamic refusals | Section 11 | the calling boundary |

Kept limits (C:331-342, skeleton Section 2): imported positions are not
required to equal the lot-derived net, and a book reached by fills or
dispositions is not required to equal a fresh sum of its lots. Passing typed
vectors instead of carrier objects keeps every carrier guarantee.

# Part C. Recording and checks

## 14. Recorded boundaries

> R1-R5 and pulse-plumbing Section 4 decide validation placement. For every
> field record type, axis, unit, invariant, producer, owner, external
> validator and phase, retained R3 refusal/class/order, debug assertion and
> module-property test. Internal construction is not a production validation
> boundary. Publication retains P3 effects and uses R7-R10 committed ranges,
> including P1 and stop drainage. Recorder captures are copied at the semantic
> boundary under R13; worker debug mode is explicit.

How the recorder freezes what it captures:
- Plain values are frozen by serialize and restore, so no live environment
  or reused buffer is held.
- Fixed `services` fields are captured once per fold.
- Mutable fields are captured at entry and exit by serializing each binding
  of their environments into a store keyed by digest. An unchanged large
  binding (the substrate inside `history_reader`, the close plane inside
  `valuation_state`) is therefore stored once per fold.
- `output_handler` and `diagnostic_writer` are not frozen. The capture
  records their calls in order, with frozen arguments and return values, and
  replay substitutes a recording handler that returns them. That includes
  `keep`: the durable sink keeps every staged diagnostic row
  (`R/output-handler.R:88`), the memory sink filters (`:331`).
- A captured value is copied, never held by reference. If a later family
  writes stage outputs into reused buffers, a recorder that keeps references
  records the last pulse's values: in the spike, 500 of 504 and 1,259 of
  1,260 recorded decisions were wrong (`parity.csv`).
- The spike's `tape.R` is a working prototype of this capture for stage
  results, staging calls, fill publication and equity rows. It wraps the
  pinned functions from outside, and its replay reproduced the real events,
  diagnostic blocks and equity record exactly.
- `.Random.seed` is part of P2's input and output: E seeds once
  (`R/fold-engine.R:1706-1712`) and strategies draw from the global stream.
- A raised condition is recorded with its class, message, and the state and
  handler calls before it.

Comparison: `identical()` over values, names, attributes, types and order.
Only these clock fields are dropped: `sample_start`, `pulse_start`,
`t_feats`, `t_bars`, `t_ctx`, `t_strat`, `t_target`, `t_fill`, `t_event`,
`t_state`, and the `telemetry` fields `t_pulse`, `t_bars`, `t_ctx`, `t_fill`,
`t_state`, `t_feats`, `t_strat`, `t_target`, `t_event`, `t_exec`, `t_loop`
and `t_pre`. Counters are compared. Function source references are not.

Replay check: re-run each pinned boundary on its frozen input, giving it only
the fold-state slots and `services` fields that Sections 8 and 9 list for
it, and compare with the frozen output. A match proves the capture is
complete.

| Boundary (pinned) | Complete input | Complete output |
| --- | --- | --- |
| E `ledgr_fold_envelope` `R/fold-engine.R:1670-2098` | execution spec; output handler | result list `:2087-2097`; handler calls `init_buffers`, `run_transaction`, `write_run_evidence` or `write_run_diagnostics`, `pending_event_count`, `flush_pending`, `write_exception_diagnostic`; the diagnostic writer's `drain`, `release`; a re-signalled condition `:2082` |
| P1 `ledgr_fold_stage_observe_settle` `:296-662` | arguments `pulse_idx`, `ts`, `ts_iso`, `sample_telemetry`, `sample_start`; P1's slots and fields | observation and execution packet, or a stop; slot writes (Section 8); handler `append_event_rows`; mutable fields after; conditions |
| P2 `ledgr_fold_stage_decide` `:729-1084` | observation; P2's slots and fields; `.Random.seed` | decision and extras, or a stop; staged rows; `pulse_notes`, `context_build_counts`, the `schedule_query` memo and `strategy_fn` closure state; `.Random.seed`; `ledgr_strategy_error` and validation conditions |
| P3 `ledgr_fold_stage_plan` `:1086-1344` | observation, decision, execution packet; P3's slots and fields | plan and extras, or a stop; staged rows; `diagnostic_writer$append_implicit` blocks |
| P4 `ledgr_fold_stage_apply` `:1382-1518` | observation, plan; P4's slots and fields | apply result; `cash`, `positions`, `lot_state`, `position_facts`, `event_seq`; handler `write_fill_events`, `record_accounting_fact` or `append_compiled_spot_batch`; corporate-action `bind_boundary`; on refusal, the earlier fills' publication and then the failing fill's condition `:1459-1468` |
| P5 `ledgr_fold_stage_commit` `:1520-1664` | observation, decision, plan, apply result; P5's slots and fields | `continue`; slot writes; handler `flush_pulse_events`, `pending_event_count`, `flush_pending`; telemetry; the flush below; reconciliation conditions `:1560`, `:1584` |
| Scheduled skip: decision `:667-702`, plan `:706-727`, E's skip row `:1969-1977` | observation; `cash`, `positions`; `instrument_ids` | decision with nothing to trade; empty plan; staged `scheduled_skip` and `marked` rows |
| Stop installation `ledgr_fold_apply_stop` `R/fold-phase-contract.R:197-210` | fold state; stop result | `status`, `stop_reason`, `affected_exposure`, staged rows, `processed`; validation condition |
| Pulse flush `ledgr_fold_flush_pulse_block` `R/fold-engine.R:268-294` | `pending_segments`, `diagnostic_seq`; `run_id`, `ts` | the drained block and the `keep`, `append_block`, `record_coverage` calls; reset staging; new `diagnostic_seq` |
| Lot kernel `ledgr_lot_apply` `R/lot-accounting.R:402` | book; lot input | book and applied rows, or a condition (Section 11) |
| Bar hydration (Section 12.2) | snapshot handle, universe, start and end | the bars frame: rows, column types and order |
| Substrate `ledgr_history_substrate` `R/history-substrate.R:1499` | bars, IDs, axis, facts, config, hash, start, clock kind | the substrate list without `history_memo` and `feature_projection`, which are compared through the reads |
| Feature series `ledgr_history_compute_feature_series` `R/history-features.R:447` | substrate, definitions, calculation start and end | value matrices and the `ledgr_feature_planes` attribute |
| Fold-reader packets `ledgr_history_substrate_fold_reader` `R/history-substrate.R:488-537` | substrate; pulses; features; aliases | `pulse_columns`; `bars(pulse_idx)` current and next packets per pulse; `view(pulse_idx)` cutoff |
| History reads (`R/history-frame.R:969-1227`, `:1479`) | view; request (kind, name, lookback, instruments, `min_observations`, `min_instruments`, layout); the context's decision planes | the returned frame or matrix: values, classes, names, dimnames and metadata (`:1198-1217`), or the request's condition |

## 15. Observable-data notes

These six notes mark where a later data contract would extend the design
([observable-data synthesis](../rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md)
Section 2). They add no field, placeholder or descriptor.

1. Prepared values and evidence (Section 12.1 bar planes): today numeric
   OHLCV and an observed mask; a later data contract may extend this owner.
2. Identity and axes (Section 12.1 `instrument_ids`, `axis`): a market-level
   series must not acquire execution semantics to fit the instrument axis.
3. Feature input and output (Section 12.2): the input frame names OHLCV
   (`R/history-features.R:230`); later dependencies extend here.
4. P1 packets and the read service (Section 10 decision data, Section 12.1
   read service and view): a contracted extension stays possible without
   making the valuation packet a bag of readable data.
5. P2's strategy context (Section 9 P2 fields): today's `ctx` is not a
   general external-data accessor (`R/pulse-context.R:100`, `:166`).
6. History requests and admission (Section 12.2 reads): bar or feature
   requests with numeric finite-value admission stay as contracted.

## 16. Fixed boundaries and the five-scenario check

The fixed boundaries of the [core extension architecture](../rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md)
(Section 2), as this checkpoint keeps them:

| Boundary | How the checkpoint keeps it |
| --- | --- |
| One fold | Lean code lives in `dev/lean_core/`; nothing in `R/` calls it; no mode branch. Run and sweep both call `ledgr_execute_fold` (`R/backtest-runner.R:847`, `R/sweep.R:1827`). |
| Strategy | Untouched; the recorder observes the callback and its return check from outside (`R/fold-engine.R:821-836`, `:868`). |
| Causality and trust | Tiles load only through the verified snapshot handle (`R/history-substrate.R:313`); P1 stays the only reader of prepared data (`R/fold-engine.R:305-308`); history reads keep the cutoff and vintage rules (`R/history-frame.R:207`, `:257`). |
| Accounting | One kernel arithmetic with the same refusals; cash stays a separate ordered scan (`R/lot-accounting.R:263-271`). |
| Ownership, publication and reads | Copy on modify (`R/lot-accounting.R:677-687`); retained views are copies that tiles never write; P4's install-then-publish order (`R/fold-engine.R:1478-1495`) is recorded and compared. |

Affected-owner check for this checkpoint's three pieces (preparation, lot
kernel, recorder):

| Scenario | Owners it would change elsewhere | This checkpoint |
| --- | --- | --- |
| Order management (OMS) | P3 planning, order state in E, P4 batching, lifecycle publication in P4/P5 | No change. The kernel keeps blocks of distinct instruments and never merges repeated rows (`R/lot-accounting.R:735-742`); no lifecycle field. |
| Other order types | P3 fill resolution; preparation and P1 execution slices | Tiles keep every OHLCV plane and the next-bar packet (`R/fold-engine.R:620-628`); no order-type field. |
| Short selling and leverage | P2 and P3 policy; financing publication | Signed lots and openings stay (`R/lot-accounting.R:321-328`); the kernel keeps today's arithmetic and refusals. |
| Other asset classes | preparation terms; valuation, sizing and settlement functions | No per-instrument term or constant is added to the substrate (`R/history-substrate.R:1590-1618`); any kernel change takes its own contract. |
| New observable data kinds | ingest and identity, preparation, feature functions, P1, P2's context | The six notes of Section 15 mark these owners; tiles store today's numeric planes only (`R/history-substrate.R:422-461`). |

## 17. `dev/lean_core/` layout and loading

```text
dev/lean_core/
  README.md       how to load, capture, replay and compare
  load.R          lean_core_load(lib): pinned build plus lean environment
  recorder/       LDG-3212: capture.R, compare.R, replay.R, run.R, check.R, omissions.R
  fifo.R          LDG-3213 lean kernel
  prepare.R       LDG-3216 preparation (whole planes, chunked hydration)
  plan.R          P3 family (Section 18)
  parity/         family runners (FIFO, preparation, whole-run stage parity)
```

`lean_core_load(lib)`:
1. Loads ledgr from the installed pinned library and refuses unless the
   library's `LEDGR_INSTALLED_FROM_COMMIT` is `d5b3a151` and ledgr loaded
   from it (the entry record's `ws16_load_installed`).
2. Sources the lean files into one environment whose parent is the ledgr
   namespace. Lean code can therefore call existing validators and functions
   by name, and writes nothing into the namespace.
3. `lean_core_load(lib, debug = FALSE)`: `debug = TRUE` runs every internal
   assertion. The parity runners run both settings and pass the setting to
   their workers explicitly (pulse plumbing R1); it is not a public option.

The test-suite capture loads the pinned source archive with `pkgload`
instead (`LEDGR_SOURCE_COMMIT`). Captures go to a directory the caller names;
private captures stay on E:, and only manifests of counts and digests are
committed. `dev/` is excluded from the package (`.Rbuildignore` `^dev(/|$)`).

# Part D. Families

Each family after the first checkpoint follows the macro WS16 family method
(accepted 2026-11-08): its lean stage replaces the stage's binding inside an
otherwise pinned run and reads and writes the pin's fold state and groups
unchanged. Its section here is its cut note; it binds once its status line
names the maintainer's acceptance. From Section 19 on, the compact-state
loop amendment (macro WS16, 2026-11-09) applies instead: the lean loop
replaces the envelope, owns its state and grows by coverage slices.

## 18. P3 plan

- Status: closed at its measured state as reference code (maintainer, 2026-11-09, compact-state loop amendment); not accepted as a design for the switch.
- Order: first family, chosen by the maintainer on 2026-11-09 from the
  per-stage profile (`dev/bench/v0_2_3_ws16_stage_profile/`, `eade94f4`):
  P3 is the largest stage on both daily workloads (21.7% of the run on
  crossover 10 x 7,200, 683 us per pulse; 18.5% on 500 x 1,260, 1,261 us).
- Code: `dev/lean_core/plan.R`, `lean_stage_plan()` over
  `ledgr_fold_stage_plan` (`R/fold-engine.R:1086`) through
  `lean_plan_install()`.

**Where P3's time went** (Rprof of the pinned 10 x 7,200 run, 315 samples
in P3; inclusive shares overlap): carrier validation of its own groups 22%
(`ledgr_carrier_new`, `ledgr_carrier_problem`: the execution view, the plan
and its fill and rejection groups); the planner 36%, of which its plan
validation 17%; fill and rejection diagnostic segments 13%; the
execution-view adapter 12% (the provider call 2%); reason segments 9%
(planner and view); the diagnostic codec's clean-pair checks 6%.

**Interface.** The same arguments and value as the pin. The plan (`batch`)
is the pin's, field for field (Section 10); the stop result is the pin's.
Writes: `fold_state$current_stage`; the staging rows and `logical_n`
through `ledgr_fold_staging_write` (decision residuals, risk rows,
rejections, fill residuals, in that order); the implicit fill and hold
blocks through `services$diagnostic_writer$append_implicit`. P4 and P5 stay
pinned.

**What changes.**

| Pin | Lean P3 |
| --- | --- |
| execution view, plan, fill and rejection groups validated at construction every pulse (`R/fold-carrier.R:501`, `:644`) | validated only in debug (pulse plumbing R1-R3); the view's key check against the candidate IDs is debug-only |
| P3's event-kind gates (`R/fold-engine.R:140-146`) on every pulse | debug-only: the kinds are this stage's own output, `{}` or FILL |
| empty reason segments built by ordering and tabulating nothing | built directly as zero offsets and counts |
| fill and rejection diagnostic segments built every pulse with fills or rejections | built only when one of their rows is staged; logical positions advance as before |
| staged residual rows validated as a staging group (`R/fold-carrier.R:871`) | validated only in debug; the staging capacity refusal stays (`ledgr_fold_staging_write`) |
| reconciliation `all.equal()` every pulse | exact comparison first; `all.equal()` only when the sums differ (same result: `all.equal` returns TRUE for equal values) |
| first-failing-row refusal scan every pulse | run only when a row fails a check; the refusal, class and order are the pin's |
| clean fill and clean hold certified separately, each gathering the same ten decision fields (`R/diagnostic-codec.R:33-82`) | one pass over the fields (`lean_plan_clean`); each flag is the same conjunction with NA as FALSE; debug-only identity check of the resulting block |
| implicit fill rows and implicit hold rows appended as two blocks, timestamps built as POSIXct (`R/diagnostic-codec.R:84-148`) | one block with the same rows in the same order (the writer splits chunks by row, so the same chunks flush); timestamps as epoch seconds into the writer's POSIXct columns; in debug the block is compared with the two pinned blocks every pulse |
| affordability priority: generators first, then a radix order of the candidates' ID strings, every pulse (`R/availability-economics.R:338-339`) | the same permutation from integer ranks of the run's IDs computed once (IDs are distinct, so ranks preserve their order); no sort for zero or one candidate; a missing generator flag keeps the pin's formula; in debug the scan is compared with the pin's every pulse |

**Kept in production** (R3), with the pin's classes and order: the cost
resolver's shape refusal; the target-delta, execution-epoch and
short-exposure refusals of the first failing row in decision order; the
execution-view dictionary refusal; the affordability scan (a justified
sequential loop, `lean_plan_affordability`, the pin's loop); the
affordability-reconciliation stop (INCOMPLETE).

**Validation placement** (Section 13 rows for P3):

| Guarantee | Checked at | Trusted after |
| --- | --- | --- |
| Execution view | provider output; key and group checks debug-only; dictionary refusal kept | P3 planner |
| Plan, fill and rejection groups | debug-only (R1-R3); P4's lot input keeps its economic rules (Section 11) | P4, P5 |
| Event kinds | debug-only | P4 |
| Staged diagnostic rows | debug-only group check; capacity refusal kept | P5 drain |

**Parity** (family method point 3): `dev/lean_core/parity/plan_parity.R`
runs each workload twice in one process, pinned and with lean P3, and
compares every run-store table (diagnostics decoded), the fill, trade and
metric readers and the run conditions in A0 canonical form (doubles at
`%.17g`). Workloads: the eight A0 workloads (run, one-worker sweep, compiled
FIFO, restart, abort and walk-forward paths), momentum 40 x 504,
fill-heavy 500 x 1,260, the cross-edge fixture with trading on, crossover
10 x 7,200 and 500 x 1,260, and the portable shapes 500 x 1,260, 2,520 and
5,040. A0's two-worker sweep runs in worker processes that load the plain
pin; it is compared but does not exercise lean P3. Three mutations must
fail: a fill price one ulp high, an implicit hold block's target changed,
two rejection reason codes swapped.

**Timing**: protocol `dev/bench/timing/protocols/ws16-p3-1/`, eight
alternating pairs per cell, whole-run and P3 clocks on the profile's three
workloads.

## 19. Compact-state loop, slice 1

- Status: accepted by the maintainer on 2026-11-10 after a section-by-section
  walkthrough (A1; macro WS16 "Compact-state loop", accepted 2026-11-09),
  including the three 19.2 decisions. Binding for slice 1. Patched on
  2026-11-10 with cut review R1, R2 and R4-R9 ([cut_review_13.md](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/cut_review_13.md)); R3 is
  resolved by the accepted diagnostic-records D3 synthesis
  (`rfc_diagnostic_records_v0_2_3_synthesis_d3.md`, accepted 2026-11-10):
  per-pulse logical commitment in memory, followed by bounded terminal
  materialization. Acceptance provenance is recorded in that synthesis.
- Ticket: LDG-3219 (Cut 13, workstream 30). Code-line budget: 900 code lines
  for the slice-1 loop, excluding the existing `fifo.R` and `prepare.R`
  (maintainer, 2026-11-10). Budget by role (maintainer, 2026-11-10, at
  close): the budget binds production code; debug-only checks, witness and
  mutation hooks and the harness file are reported beside it, uncapped.
  Later cuts state an estimated size per file in their cut text; an overrun
  is recorded with its reason at close and the maintainer decides it.
- Starting points: the R-floor spike stages 2-3 (`dev/spikes/r_floor/`).
  Stage 2 matched its `0d6c0b11` reference fills, equity, cash and
  reconstructed trace at 26 and 103 us per pulse loop-only on crossover
  10 x 7,200 and 500 x 1,260, plus 0.18 and 0.28 s of trace reconstruction
  and separately reported durable writes; stage 3 separately supports fresh
  retained contexts. These are neither whole-run costs nor current-pin
  full-surface parity. Also lean P3's planner (Section 18), lean preparation
  (Section 12.3) and the lean FIFO kernel (Section 11).

### 19.1 Entry and exit

The lean loop replaces `ledgr_fold_envelope(execution, output_handler)`
(`R/fold-engine.R:1670`) through a harness install function, as lean
preparation replaces its binding. Everything before it (registration,
preflight, preparation, features, provider, output handler) and after it
(finalisation, run evidence, telemetry, result readers) stays the pin's.
Same inputs; the same return list (status, processed, full_run, telemetry,
state, strategy_state, next_event_seq, equity_facts, `:2087-2097`); the same
handler effects inside `output_handler$run_transaction()`. P4/P5 retain
per-pulse logical acceptance, sequence/time boundaries, committed extents
and leg visibility against the lean loop's owned in-memory records,
including P5's capacity refusal on its original pulse. P1/non-fill
publication keeps its own boundary. No persistent store write occurs
while pulses are processed. After loop exit, bounded terminal batches
consume only committed records inside that fold transaction; they do
not publish the run anew. Equity finalization and recovery remain the
pin's. The accepted diagnostic-records D3 synthesis governs memory,
stop/error prefixes and the `checkpoint_every` entry restriction (only the
pin's default `10000L` and no `control$checkpoint_every` key; otherwise the
coverage refusal).

Committed-prefix reads (maintainer, 2026-11-10, close review round 1): the
lean loop's own records answer reads during the run. A read expands only
the fill events of completed P5s, in memory, through a scratch handler built
by the pin's constructor; the pin's handler passed to the envelope is the
terminal sink and holds nothing until the terminal transfer. P5 refuses with
`ledgr_event_buffer_capacity_exceeded` when the committed fill events would
exceed the run's limit, `max(1, pulses x instruments)` as handed to
`init_buffers()`, on that pulse; harnesses force a smaller limit through
`lean_entry$capacity` (the pin's seam is its handler's `init_buffers()`).

Harness seam (maintainer, 2026-11-11, close review round 3): `loop.R` holds
the fold only. It reaches a harness through one hooks object,
`lean_hooks`, whose default is inert (nothing recorded, watched or forced);
`loop_harness.R` installs its own set. The harness answers entry refusals
the fold cannot see (a `control$checkpoint_every` key; walk-forward,
refused at `ledgr_walk_forward()` entry; a sweep with more than one worker,
refused at sweep entry before dispatch, round 4), keeps the attempt mark, which
sends the attempt to a complete rerun on the pin however the attempt ends
(a coverage condition raised mid-run; the history-name stubs are gone since
Cut 19, decision 6),
and runs two detectors while pulses run: every call into the DuckDB
backend bridges (`duckdb:::rapi_*`, which every statement, bind,
registration and relation goes through) and every call to the fold's output
handler. Broken variants for the witnesses are text patches the parity
runner applies when it loads the code; the production code holds no
witness branch. Obligations and their witnesses:
`dev/lean_core/parity/loop_checklist.md`.

Context reads (maintainer, 2026-11-10): the same install also rebinds the
`$` methods of the pulse context and the strategy-state view
(`R/pulse-context.R:166`, `R/strategy-state.R:207`) to lean methods for as
long as the lean loop is installed. A stored field, a cached lazy field or
a feature column is read directly; every other name (retired, unknown,
NULL-valued, dot and asset fields) goes to the pin's method, so values,
caching, build counts and refusals stay the pin's. `hold()` returns the
aligned finite positions directly and otherwise calls the pin's helper. In
debug each pulse compares every public read, twice, and the retired and
unknown refusals with the pin's methods. LDG-3220 (Cut 14) removed the
strategy-state view's lean method: in paired timing it saved under 2
percent on every shape, so that view keeps the pin's method; the pulse
context's lean method stays (4.7-5.2 percent).

Telemetry (maintainer, 2026-11-09): the loop keeps the stored run row
(status, mode, elapsed seconds, pulse, decided and skipped counts) and the
whole-run times (`t_pre`, `t_loop`, `t_post`), and drops per-stage
sampling. The samples are never stored, so parity is unaffected; on this
host `proc.time()` ticks in about 10-16 ms against a 3 ms pulse, so the
pin's stage samples are mostly zero (every stage median 0 in
`ledgr_backtest_bench()` on crossover 10 x 7,200). What
`ledgr_backtest_bench()` reports after the switch is a decision of the
diagnostic-records amendment (seed D7).

### 19.2 Coverage (slices 1 to 5)

The loop runs a fold only when all of these hold, and otherwise refuses with
one classed condition naming the first uncovered feature, before the first
pulse; the harness then runs the workload on the pin:

| Covered | Refused (slice) |
| --- | --- |
| fixed universe and membership universes; trading-status and lifetime facts with every restriction, the empty public domain and a context axis other than the run axis; plan and terminal dispositions with every terminal outcome and stop (slice 4, Section 19.13); a frozen holding's hold-or-exit restriction (slice 3) | - |
| bar-native pulses or a declared session calendar with its execution opportunities; strategy schedules and schedule queries; missing bars and closes with stale and frozen marks under `ledgr_valuation_stale()` (slice 3, Section 19.11) | - |
| every cost model and chain; risk chains of `long_only` and `max_weight` on fresh marks; raw full targets, `ledgr_target_rebalance()` and `ledgr_target_adjust()` with their sizing evidence, or `ledgr_strategy_result()` with declared state (slice 2, Section 19.9) | - (slice 3 covers the stale-mark risk rows, the unavailable risk-mark stop and sizing at an unusable mark) |
| cash and position openings, carried openings (frozen set, lots, pending entitlements, position facts) and unknown-basis positions; corporate actions (cash dividends, cash, stock and mixed acquisitions, spin-offs) with the plan's refusals (slice 4, Section 19.13) | - |
| strategy reading `ctx` fields, `hold()`, state and the pulse seed; `ledgr_history_matrix()`, `ledgr_history_frame()` and `ledgr_history_info()` of bars and features (slice 3) | - |
| committed runs, including a restart (fresh replacement, INCOMPLETE reopen, completion recovery); sweep candidates with one worker or on workers; a sweep selecting `compiled_accounting_model = "spot_fifo"`, after the pin's two admission checks; walk-forward with its training sweeps and test runs (slice 5, Section 19.14) | a `control$checkpoint_every` key, refused at entry until the switch removes the control (D3 Section 2) |
| the in-memory event path | `db_live`, refused before the first pulse (retired by the pulse-plumbing synthesis R8) |
| pulses on the prepared axis | a fold pulse outside the prepared axis (the prepared-axis guard) |

Also covered, each with a small parity or refusal witness (cut review R4):
strategy returns in the pin's numeric and `ledgr_target` forms, the
ordinary `list(targets, state_update, intent_reason)` form and
`intent_reason`; declared-state keep, patch, replacement, reset and default
rules; seeded and unseeded sequential RNG with the pin's kind, stream and
restoration rules; every current public `ctx` field, `flat()`, `hold()`,
inspection and alias or concrete-feature resolution over the pin's prepared
features (registration, `feature_params` and precomputed-feature
preparation stay upstream); non-finite but correctly named targets;
retained, not yet forced context fields; `max_pulses`.

Decided by the maintainer (2026-11-09):

1. **Detection.** Until slice 3, sizing helpers (until slice 2) and history
   reads were found by scanning the strategy's code before the first pulse,
   and a call the scan missed reached a lean stub. Slice 3 covers history
   reads, so no strategy body is scanned and the history-name stubs are
   deleted (Cut 19 decision 6; the eight history witnesses run lean and
   their 32 backstop_off and rng_restore_off variant rows are retired).
   The attempt mark, the callback check and the rerun stay for any
   coverage condition raised mid-run (`lean_abort_attempt()`, for example
   the context-axis refusal of Section 19.11): it aborts the whole lean
   attempt. Durable
   transactional writes roll back; a memory candidate's handler and all its
   retained state are discarded (the memory handler keeps writes on error,
   `R/output-handler.R:96-104`). The harness reruns the complete public
   workload on the pin with fresh candidate state, or the same durable
   `run_id` through the pin's fresh-attempt cleanup, and restores the
   attempt-entry RNG state before retrying (unseeded folds have no envelope
   restore, `R/fold-engine.R:1705-1712`). A run is never part lean, part
   pin; a miss costs one rerun. Witness: a late backstop after earlier
   fills, including an unseeded RNG draw, against a pin-only invocation
   (cut review R2).
2. **Constructed workloads.** The crossover runs never run short of cash, so
   three small workloads are added inside slice 1, built with public
   constructors and the pin as oracle, as A0 is: tight cash (insufficient
   cash rejections and the affordability order), a sell and a buy on the
   same pulse, and trades requested on the final pulse.
3. **Sweeps.** One-worker sweep candidates are in slice 1, so the first
   measurement includes the keep rule. Sweeps on workers stayed on the pin
   until slice 5, because worker processes load the installed package;
   since Cut 26 the harness loads the lean fold into each worker (Section
   19.14).

Since Cut 19 no coverage condition is raised mid-run, so nothing calls
`lean_abort_attempt()`. Cut 26 adds a harness test seam (`backstop_after`,
`dev/lean_core/loop_harness.R`) that marks an attempt after a set number of
strategy calls, so the mark, the rerun and the RNG restore stay witnessed,
including from sweep workers.

### 19.3 State (allocated once in E)

All on the run axis by integer position, or one entry per pulse:

- `pos` double N; `cash` double; the lean lot book (Section 11);
- strategy state: one typed vector per declared field;
- fills: preallocated typed columns (pulse, pos, side, qty, price, fee,
  cash delta, position before and after, event seq, and the FIFO applied
  result's `close_qty`, `open_qty` and `realized_close`, which the memory
  sink's accounting facts consume, `R/output-handler.R:44-69,764-770`; never
  recomputed at publication) and a used count; capacity grows by doubling;
- equity: one row per pulse (ts, cash, positions value, realized P&L,
  cost basis), the pin's equity record;
- position facts, as the pin keeps them (`fold_state$position_facts`);
- diagnostics: exception rows in typed columns with their logical offsets;
  per pulse the hold count, the reconciliation tuple (typed, formatted
  after the loop) and the pulse's first logical sequence number.

Prepared once: the open and close planes and feature planes by position
(lean preparation), the decision axis (fixed: `seq_len(N)`), the execution
epochs, the pulse seeds, ISO timestamps.

### 19.4 One pulse

- **P1** values holdings at the close plane column and writes the equity
  row. No settlement work exists in slice 1 (refused upstream).
- **P2** builds a fresh context for the pulse from the planes by column
  (`ctx$close`, features, `ctx$state`, `hold()`, positions, cash, equity,
  seed); it is not reused, because a strategy may keep a pulse's `ctx` and
  read it later (contracts, "retained context views ... are copied or never
  written again"; `test-flat-lazy-context.R:96`). It calls the strategy and checks its return once (`identical(names,
  axis)` fast path, then the pin's validation on mismatch; R-floor stage 3
  rules). Targets stay on the decision axis.
- **P3** compares targets with holdings by the canonical threshold; with
  nothing actionable it plans nothing. A clean hold needs the target to equal
  the position exactly (lean P3's `lean_plan_clean`); a target that differs
  by less than the threshold trades nothing but stays an explicit decision
  row, so the hold count is the exact-equality count, not N. Otherwise lean P3's planner logic
  over vectors: next-open prices, the cost resolver, the refusal order, the
  affordability scan; on the final pulse, final-pulse rejections. P3 hands
  P4 an explicit typed order-shaped record (skeleton synthesis Section 2):
  instrument position, side, quantity, market order type, next-open timing,
  the resolved fills and rejections and their carried economic effects;
  fixed order-type and timing values may be shared constants.
- **P4** applies the fills through the lean FIFO kernel, sets positions
  from the book's net, books cash fill by fill in event order (the pin's
  scan), appends to the fill columns and updates position facts.
- **P5** records the reconciliation tuple and the strategy state update,
  counts the pulse and stops at `max_pulses`.

Structure (LDG-3220, Cut 14): inside `lean_fold_envelope` (E) the stages
are named functions: `lean_p1_value(i)`, `lean_p2_decide(i, v1)`,
`lean_p3_plan(i, v1, v2)` (returning the plan's batch and whether the
affordability stop ended the run), `lean_p4_apply(i, v1, v2, batch)`
(including the explicit decision rows; returns the fill count) and
`lean_p5_commit(i, v1, v2, batch, n_fill)`. Each takes the pulse index and
what earlier stages of the pulse returned and writes by index into the
run-long state of 19.3. `lean_e_advance()` counts the pulse and stops at
`max_pulses`; `run_loop()` calls the stages in order inside the run
transaction and then the terminal transfer `lean_loop_publish()` (19.5),
whose helpers are `lean_loop_layout()`, `lean_loop_expand()`,
`lean_loop_keep()`, `lean_loop_positions_at()` and
`lean_loop_explicit_block()`. Statement order inside each stage is the
slice-1 loop's.

Diagnostics per pulse: the hold count is the number of decision-axis
instruments whose decision is clean (the pin's clean-hold conditions,
Section 18's fused pass); the pulse records rows only for non-clean
decisions, rejections, non-clean fills and the run's single sizing notice.
Clean fills are recorded as fill indices. Holds are counted only on a pulse
that completes P3 normally (the diagnostic-records response found hold
omission is specific to that path). P3 can also return the pin's
affordability reconciliation stop (`R/fold-engine.R:1178-1204,2003-2006`;
cut review R1 reaches it on a cash-only fixed basket with prices near
1e16). E installs that stop with the same processed count, keeps the valued
equity and the accepted event prefix, records the deferred explicit
decisions and the stop row without certifying holds on that pulse, skips P4
and P5, and publishes INCOMPLETE completion evidence. Errors and interrupts
discard the attempt under 19.5; `max_pulses` preserves its nonterminal
prefix without completion evidence.

### 19.5 After the last pulse

1. Use the committed prefix selected during processing: every completed
   P5, any independently accepted P1/non-fill records, and E's installed
   INCOMPLETE stop evidence. No failed reservation or unprocessed pulse
   enters it. Keep the valued equity prefix and the distinct last-valued
   and last-executed clocks.
2. For the current-format slice-1 experiment, expand diagnostics after
   the loop from Section 19's recorded exceptions, clean-fill indices,
   hold counts, pulse sequence offsets and reconciliation tuples, in
   bounded batches. Rebuild positions from the exact recorded book nets,
   never sums of fill deltas; preserve all fields, logical sequences,
   canonical JSON and the current implicit codec. This does not decide
   whether a future store omits hold rows or reconciliation evidence.
   A sweep candidate applies its existing keep rule before expansion;
   it builds only retained output and reserves the other logical positions.
3. Materialize committed events, legs and diagnostics through terminal
   adapters to the pin's handler/writer. Each bounded batch transfers
   already committed records; no whole-run handler call replaces P4/P5
   acceptance or repeats their guards. Store rows are written exactly
   once, followed by current codec coverage/summary and, for a full_run
   exit, completion evidence, all within the existing fold transaction.
   No pulse-loop store write or persistent spill is allowed. The memory
   sink and workers perform no store write. Equity is returned to the
   pin's existing finalization; its transaction/recovery boundary stays.
4. On an error discard the attempt's memory; durable fold writes,
   including any terminal batches, roll back. Retain the pin's original
   condition and post-rollback exception/FAILED handling (pulse time,
   stage, condition class/message and refreshed diagnostic sequence).
   Interrupts re-raise after rollback. Failed memory handlers are
   discarded, not reused. A normal INCOMPLETE stop instead materializes
   its accepted prefix and completion evidence. A max_pulses exit
   materializes its accepted prefix without completion evidence and
   follows the pin's nonterminal equity-prefix/return behavior.

### 19.6 Gate and evidence

As LDG-3219's acceptance: whole-run parity on every covered workload, the
three constructed workloads (19.2), the reconciliation-stop workload (19.4)
and the 19.2 witnesses, debug on and off (the parity runner gains a
lean-loop mode and records refusals for uncovered workloads); mutations (a
fill price one ulp high, a dropped hold count, a hold rebuilt with the wrong
position); no store write inside the loop (the harness wraps the store-write
boundaries during the loop) and zero calls and rows at the actual
hold-expansion constructor during the loop, the detector demonstrated by
moving one real hold expansion inside the loop (cut review R6); a timing
record with the PMwR comparison, the rough end-to-end loop timed before
hardening. Close also records actual code lines against the 900-line
budget, the subtraction review, the five-scenario affected-owner check and
focused module-property checks for newly changed guarantees, run debug-on
(cut review R7). Per the D3 synthesis Sections 2 and 5: record used and
allocated capacity and the terminal-materialization peak on the covered
workloads, including an exception-heavy case; the slice-1-covered prefix,
capacity and transfer witnesses (batch size one, a pulse spanning batches,
the R1 stop, `max_pulses`, a middle-batch fault rolling back earlier
batches, the `checkpoint_every` entry restriction, the store-write detector
shown on one real misplaced write). If a memory-sink run reaches the pin's
pre-LR-19 event count, record it as the LR-19 difference; do not change the
oracle (D3 final review note).

### 19.7 To verify in code before relying on it

- that the in-memory owner enforces the per-pulse P4/P5 range, boundary,
  leg and capacity protocol, including refused pulses;
- that bounded terminal adapters transfer that prefix exactly once with
  identical current-format events, legs, diagnostics, coverage and summary,
  and that a batch fault rolls back every prior transfer in the fold;
- that position facts need nothing beyond the fill columns and pulse counts;
- the strategy-state carrier's update rules for `ledgr_strategy_result()`.

### 19.8 Tuning (Cut 15, workstream 32)

Cut 15 tunes the slice-1 loop with no behaviour change (decisions 1-6 of
Cut 15 in `tickets.yml`). Each fast path below names its dispatch
predicate, the upstream guarantees it relies on, its canonical comparator
(checked in debug on every call it serves) and its runtime fallback.

LDG-3222 (the strategy boundary in P2):

- State view, `lean_strategy_view()`. Predicate: the declared state is a list
  whose only attribute is its names. Guarantee: the fold's declared state is
  such a list, empty when nothing is declared, built as an ordinary list (not
  a pairlist) by `ledgr_strategy_state_defaults()`, and every field is an
  unclassed atomic vector: defaults are cast scalars, and every update,
  patch and reset passes `ledgr_strategy_state_validate_value()`, which
  refuses a classed field or any attribute but names; on such a field the
  comparator's `x[]` returns the field unchanged. The loop replaces state
  values but never writes into them, so R's copy-on-modify keeps a retained
  view frozen. Comparator: `ledgr_strategy_state_view()`, whose result it
  equals (`identical()`) on every input inside the guarantee. Fallback: any
  other input goes to `ledgr_strategy_state_view()`. Dispatch on both sides:
  `parity/loop_dispatch.R`, which also shows that two direct inputs outside
  the guarantee (a pairlist, a list holding a classed field) pass the outer
  test and are refused by the debug comparator (close review round 1,
  finding 2). Kept by the maintainer (2026-11-12) at a
  median loop saving of 1.5, 2.3 and 2.9 percent, unresolved by the rule.
- The context is built as a list with its class assigned, not through
  `structure()`; the positions snapshot uses `names<-`; the short-exposure
  test is `any(sq < 0 & sq < pos)`, the same set as `sq < pmin(pos, 0)` for
  finite values (targets are finite here). Comparator: the debug context
  comparison of every raw field and public read, which now also reads
  `.feature_vector` with names the resolver refuses.
- Deleted by the maintainer (2026-11-12) after the keep rule found them
  unresolved below 2 percent on every shape: a per-run feature-name table
  (median saving 0.5, 0.9 and -1.4 percent) and the inlined cache write of
  the context read method (2.0, 1.0 and 1.5 percent). The feature read and
  accessor are Cut 14's again.

The per-pulse `tryCatch()` around the strategy call stays (its cheaper forms
save under the stop rule's 2 percent; Cut 15 R2).

LDG-3223 (planner and FIFO kernel):

- Simple lot path, `lean_lot_simple()` inside `lean_lot_apply()`.
  Predicate: a non-empty block of fill rows on distinct positions inside the
  book axis, each row either opening from a flat instrument (empty segment,
  cached net exactly zero, segment capacity at least one) or closing exactly
  the one live lot it opposes (one live lot, opposite sign, absolute
  quantity equal to the row's), with every resulting value finite.
  Guarantee: for such rows the general kernel takes one consumption step
  with no remainder, or appends one lot with no compaction or growth; the
  simple path performs the same floating-point operations in the same
  order (including its `0 + x` accumulations and the row-order compensated
  realized scan). Comparator: the general lean kernel `lean_lot_general()`
  on the same input, checked in debug on every served block; the pinned
  kernel stays the independent oracle of both through the FIFO suites
  (`fifo_check.R`, `fifo_simple_cases.R`). Fallback: any other block, and
  any non-finite value, goes to the general lean kernel, which grows,
  compacts, refuses and reports as before. The FIFO calls no new ledgr
  function. Kept by the rule (median loop saving 6.7, 6.0 and 6.8 percent).
- The planner keeps one path: a prototype fast path for the same common
  case saved about 8 us per call (about 1.8 percent of the loop on
  10 x 7,200), under the stop rule's 2 percent.

LDG-3224 (recording, commit and valuation): no change. Every cell it owns
falls under the stop rule's 2 percent on 10 x 7,200 (measured on the real
objects): skipping the state patch's name checks for repeated names (about
5 us per pulse), an inlined field validator (2 to 3 us), gross exposure
(4 us for both), P1 and P4's per-pulse record writes. A one-call encoding of
the terminal reconciliation details through the pin's NDJSON writer was
built and measured: it saved 0.04 to 0.09 s per run (under 1 percent of
the envelope) and was deleted by the maintainer (2026-11-12).

### 19.9 Slice 2: costs, the risk chain and sizing helpers (Cut 16)

- Status: accepted by the maintainer with Cut 16 on 2026-11-13 (A1);
  implemented in workstream 33 (LDG-3226, LDG-3227). Slice 2 adds coverage
  with no behaviour change against the pin and the contracts; it needs no
  RFC under the family method (macro WS16).
- Probe (2026-11-13, at 21e89c27; `dev/spikes/slice2_probe/`, its patch
  and result CSVs): with the three refusals lifted, the pin's risk call in
  P2 and a rough sizing record, the final probe patch matched the pin on
  23 workloads and 364 tables with debug off (13 short p2 workloads, eight
  existing workloads and two 10 x 7,200 p2 workloads; cost cases fixed
  fee, notional bps fee, spread bps and their chain). Debug-on records
  belong to intermediate versions; there is no final-patch debug-on
  record. These are inputs, not evidence: Cut 16 produces its own.

Coverage moves in Section 19.2's table from "refused (2)" to covered:

| Covered in slice 2 | Still refused (slice) |
| --- | --- |
| every cost model and chain the pin's cost resolver accepts | - |
| risk chains of `long_only` and `max_weight` on fresh marks | stale-mark risk rows and the unavailable risk-mark stop (3) |
| `ledgr_target_rebalance()` and `ledgr_target_adjust()` with their sizing evidence | sizing that skips an instrument for an unusable price (3; unreachable in slice 2, see below) |

What changes in the loop:

- **Coverage.** The cost and risk-chain refusals and the scan entries for
  the two sizing helpers go; the history entries stay (slice 3). The
  run-entry refusal of a risk plan with a step the pin does not support
  stays the pin's (`ledgr_risk_validate_compiled_plan()` in E).
- **Costs.** No loop change. P3 already resolves fills through the pin's
  cost resolver (Section 18) and P4's FIFO already splits fees (LR-21).
- **Risk (P2).** After the strategy's targets are validated, the pin's
  `ledgr_apply_risk_plan(targets, risk_plan, ctx)` runs on the lean
  context, then the pin's post-risk admissibility check and the
  short-exposure refusal on the risked targets. The post-risk recheck of
  numbers, length and finiteness runs in debug only (LR-16). With no risk
  step the slice-1 path is unchanged.
- **Explicit decision rows.** A decoded decision preserves the strategy
  target in `target` and `target_before_risk`, and the transformed target
  in `target_after_risk`, even when the strategy requested its current
  holding. A risk-changed decision cannot be certified as a clean hold or
  clean decision/fill pair. In slice 2, add post-risk target equality to
  the existing hold-omission condition; retain the pin's clean-fill
  certification. The full certification predicates, including reasons,
  marks and exclusions, remain those of `ledgr_diagnostic_clean_hold()`
  and `ledgr_diagnostic_clean_fill()` (LR-23; without it the decoded
  coverage count disagrees and the run fails closed).
- **Sizing (P2 and after the loop).** The pin's
  `ledgr_validate_sizing_evidence()` validates the helper's evidence, and
  the loop uses its returned value: NULL evidence follows the raw-target
  path; valid zero-row evidence emits neither sizing rows nor a raw
  notice; a helper target changed by ordinary R assignment discards stale
  evidence and follows the raw path; malformed evidence keeps the pin's
  condition classes, message, parent and precedence after intent and
  target validation and before risk application. Its rows go into a pulse-ordered sizing record (preallocated, written by
  index, grown by doubling like the decision record), and the pulse's
  pre-decision count grows by their number. After the loop they are
  rebuilt as `sizing / recorded` rows between the intent row and the
  decision segment, with the intent reason in `reasons`, as the pin
  writes them. The run-level raw-quantity notice is written only for a
  pulse without sizing evidence, as the pin does. A helper skips an
  instrument (and the pin marks its decision row `sizing_unavailable`)
  only for a missing or non-positive close; sealing refuses non-positive
  prices (`R/snapshots-seal.R:367`) and slice-1 coverage refuses missing
  closes, so no covered workload skips. The loop checks in debug that the
  pulse's `sizing_skipped` note is empty; the skip path arrives with
  missing bars in slice 3.

New loop.R production lines, estimated: about 45 (coverage 5, risk 10,
decision rule 1, sizing record and rebuild about 30).

### 19.10 Lean-owned checks and simplified hand-offs (Cut 18)

- Status: Cut 18 (workstream 36), accepted by the maintainer on 2026-11-14
  with `amendment_lean_owned`; implemented in LDG-3235. No behaviour change
  against the pin. It supersedes, for the call sites below, Section 19.9's
  "the pin's" wording and Section 19.4's single target fast path.

Lean-owned replacements (`dev/lean_core/checks.R`). Each accepts exactly
what the pin accepts, with the pin's value; any input outside its plain
accept path goes to the pin's function, which raises the pin's refusal
with its class, message, payload and precedence. With debug on, each
result is compared with the pin's on every pulse (`lean_debug_same()`:
a value identical, or a refusal's class vector, message, `reason`,
`instrument_ids` and parent). Direct differential witnesses:
`dev/lean_core/parity/cut18_witness.R` on `cut18_witness_cases.csv`.

| Pin function (call site) | Lean replacement | Plain accept path | Fallback: package functions still called, success and refusal paths |
| --- | --- | --- | --- |
| `ledgr_validate_strategy_targets()` (P2) | `lean_targets()` | a numeric vector named exactly by the axis; a helper `ledgr_target` (class exactly `ledgr_target`, numeric) with finite values named exactly by the axis, returned as `unclass(x)[ids]` on a non-empty axis (on an empty one the pin keeps the helper's attributes, so it goes to the pin); both behind the pin's universe predicate, evaluated once per run | `ledgr_validate_strategy_targets(raw, ids, allow_empty = TRUE)` for every other input (unnamed, reordered, integer or classed helpers, the helper on an empty axis); it normalises what it accepts and raises every target refusal (`ledgr_invalid_strategy_result`: not numeric, names, non-finite values, missing or extra instruments, an intermediate signal through `ledgr_abort_intermediate_strategy_result()`). The package also calls it from `ledgr_signal_strategy()` and the strategy contracts. At the strategy boundary, before the check, the lean code itself calls `ledgr_is_strategy_intermediate()` with `ledgr_abort_intermediate_strategy_result()` (the intermediate-signal refusal) and `ledgr_strategy_targets_contract()` (the message of the malformed-result refusal) |
| `ledgr_validate_sizing_evidence()` (P2) | `lean_sizing_evidence()` | a list of exactly class `ledgr_sizing_evidence` and the helper's fields, every column without a class, checked for shape before any field is read, passing every refusal test with no `sizing_unavailable` row; stale evidence (the pin's four `identical(as.numeric(...))` comparisons) returns NULL | `ledgr_validate_sizing_evidence()` for any container or column outside the plain path, any `sizing_unavailable` row, and every refusal (`ledgr_invalid_strategy_result`: shape, rows, an instrument outside the axis, column types, reason codes, typed values) |
| `ledgr_apply_risk_plan()`, `ledgr_availability_validate_post_risk()`, `ledgr_availability_validate_short_exposure()` (P2) | `lean_risk_steps()` (once per run), `lean_risk_targets()`, `lean_risk_apply()` | `long_only` and numeric `max_weight` steps on equity = cash + positions value and the decision close, in the pin's expressions; a plan with any other step, or a pulse the pin refuses, takes the pin's path; the refusals raise through the pin's functions | `ledgr_apply_risk_plan()` with its step functions and context accessors for the whole run when a step is not `long_only` or a numeric `max_weight` (or carries a parameter reference), and on a pulse whose equity or close the pin refuses, where it raises that refusal; `ledgr_availability_validate_post_risk()` and `ledgr_availability_validate_short_exposure()` raise every post-risk and short-exposure refusal on both paths. Run setup: `ledgr_risk_validate_compiled_plan()` (the plan validated once, as the pin does) and `ledgr_is_param_ref()` (in `lean_risk_steps()`, sending a parameter-reference step to the pin's path). Debug only: `ledgr_availability_validate_strategy_targets()` and `ledgr_validate_post_risk_quantities()` (the post-risk quantity recheck, LR-16) |
| `ledgr_plan_resolve()` and the resolver's `ledgr_cost_model_resolve()` (P3) | `lean_cost_steps()` (once per run), `lean_cost_resolve()` | the pin's own resolver closure with numeric step arguments; steps in compiled order (fees added in turn, the notional fee on the unrounded spread price, the price rounded last) | `ledgr_plan_resolve()` with the run's resolver for the whole run when the resolver is not the pin's own closure or a step argument is not a numeric scalar; that path keeps the resolver's own errors and the output-shape assertion (`ledgr_invalid_pulse_plan`), which on the lean path runs in debug only. Run setup keeps `ledgr_cost_resolver_from_model()`, and calls it with `ledgr_cost_zero()` in `lean_cost_steps()` to identify the pin's closure by its body |
| `ledgr_strategy_state_apply_values(..., patch = TRUE)` and `ledgr_strategy_state_validate_value()` (P5) | `lean_state_apply()`, `lean_state_value()` | a non-empty list (not a data frame) with unique, non-missing, non-empty names, each a declared field present in the state, in any order and any subset; a patch naming all the state's fields in the state's order skips that name check (the state's names checked once per run); a plain value of the declared type | `ledgr_strategy_state_apply_values(..., patch = TRUE)` for a non-list or data-frame patch, an empty one, or one with missing, empty, duplicated or undeclared names, and `ledgr_strategy_state_validate_value()` for a broadcast, reordered, classed, attributed, wrongly typed or non-finite value; both raise every state refusal. Run setup: `ledgr_strategy_state_default_scalars()` when the caller supplies no defaults (the reset values) |

Fallback inventory (maintainer, 2026-11-14, after cut review round 1 of
workstream 36). The lean functions are fast paths in front of the package
functions in the last column, which remain the complete rule: every input
outside a plain accept path, and every refusal and error, goes through
them, and with debug on they are the differential oracle on every pulse.
Cut 18 deletes and merges none of them. The intended post-switch
architecture is one authoritative implementation per semantic rule, with
optimised common paths and complete fallback behaviour. A
deletion-readiness audit before the switch classifies every fallback
dependency in this table, refusal and error paths included, as one of:
retain as an independent semantic owner; merge fast path and fallback
into one implementation; replace with a lean-owned implementation after
full parity proof; or delete because it is genuinely obsolete.

Run constants evaluated once in E, not checks moved to debug: each is a
pure function of a value that does not change during the run, so the
refusal point cannot move: the target check's universe predicate
(`lean_targets_axis_ok()`), the risk steps (`lean_risk_steps()`, including
the `max_weight` argument test), the cost steps (`lean_cost_steps()`) and
the state's own names (`state_names_ok`).

One check moved to debug: the cost resolver's output-shape assertion
(`ledgr_plan_resolve()`, class `ledgr_invalid_pulse_plan`). Producer:
`lean_cost_resolve()`, whose price and fee columns are built by vector
arithmetic on the planner's own open column (doubles of the batch's
length). Input origin: the planner's columns (`side` from
`ledgr_plan_side()`, `qty` and `open` doubles), not user code. Under pulse
plumbing R1 and Section 4 it is an internal assertion, not an economic
refusal. With debug on, the lean columns pass through the pin's assertion
before the comparison with the pin's resolver; variant `cost_columns_short`
(debug on, `s2_cost_chain`) shows a short fee column raising
`ledgr_invalid_pulse_plan`. The external-entry checks on what the strategy
returned (targets, sizing evidence, state) stay in production.

Simplified hand-offs (forwarders removed): the planner takes the execution
timestamp and the next open column directly (`exec_ts`, `next_open`) and
the run's position and membership vectors, instead of a per-pulse
execution list and rebuilt constants; `lean_plan_result()` replaces a
closure built on every planner call; P5's reconciliation record reuses the
strategy targets' gross exposure when no risk step runs. The affordability
priority walks the run's radix ID permutation (`lean_plan_id_perm()`) with
`match()` instead of sorting each pulse (the pin's order: generators first,
then ID order).

### 19.11 Slice 3: sessions, marks, schedules and history reads (Cut 19)

- Status: accepted by the maintainer with Cut 19 on 2026-11-15; implemented in
  workstream 37 (LDG-3237 to LDG-3239). Slice 3 adds coverage with
  no behaviour change against the pin and the contracts; it needs no RFC
  under the family method (macro WS16).
- Probe (2026-11-15, at `a0ca20e2`; `dev/spikes/slice3_probe/`, its
  README, patch, result CSVs and probe review): with the slice-3 refusals
  lifted, marks taken from the pin's valuation state and provider view,
  and a skip pulse added, the final probe patch matched the pin on 17
  slice-3 workloads (266 tables) and on the full gate of 90 workloads
  (1,561 tables), each with debug off and on. The probe review added seven
  cases (P1-P7), all identical on the patch. These are inputs, not
  evidence: Cut 19 produces its own.

Coverage moves in Section 19.2's table to covered:

| Covered in slice 3 | Still refused (slice) |
| --- | --- |
| declared session calendars (`ledgr_facts_sessions()`), with the declared execution opportunities | membership, trading status and lifetime facts (4) |
| missing bars and closes: stale and frozen marks, `ledgr_valuation_stale()` with `exhausted = "freeze"` or `"refuse"` | restrictions other than a frozen holding's (4) |
| the stale-mark risk rows and the unavailable risk-mark stop | - |
| sizing helpers that skip or liquidate an instrument at an unusable mark | - |
| strategy schedules (`ledgr_schedule_*()`), schedule queries in the strategy | - |
| `ledgr_history_matrix()`, `ledgr_history_frame()` and `ledgr_history_info()` in the strategy, bars and features | - |

What changes in the loop:

- **Coverage.**
  - The refusals of declared sessions, schedules, declared execution
    opportunities, missing bars, missing closes and history reads go.
  - The membership refusal narrows to declared families other than
    `sessions`: the session calendar is always declared once availability
    is active.
  - The history-read scan (`lean_loop_scan_names`) and the history-name
    binding stubs are deleted: no scanned name remains. The generic
    attempt-mark, callback check, RNG restoration and whole-workload retry
    stay while `lean_abort_attempt()` remains a coverage exit (the
    context-axis refusal uses it).
- **Marks (P1).** The pin's mark rule is used, not copied:
  - On a run whose prepared planes hold a missing bar or a non-finite
    close, P1 advances the pin's valuation state
    (`ledgr_availability_valuation_state()`, built once in E with the
    provider's policy, as the pin builds it). It reads the provider's
    decision view and applies the pin's
    `ledgr_availability_restrict_frozen()` and
    `ledgr_carrier_provider_view()`.
  - A run with complete planes keeps the constant fixed-basket packet,
    compared with the provider's view on every pulse with debug on.
  - On a fixed basket the context axis is the run axis
    (`R/availability-provider-prepared.R:472`); another axis is refused by
    name.
- **Valuation (P1).** Positions are valued at the marks.
  - A holding with no usable mark stops the run with
    `valuation_horizon_exhausted`, as the pin does. The stop comes before
    the pulse's equity row, does not count the pulse, and records the
    affected exposure in the completion row.
  - `valuation_frozen` and `valuation_freeze_exited` rows record each
    pulse's change in the frozen set, which the lean loop keeps across
    pulses.
- **Decision (P2).**
  - The view is the provider's, with `risk_mark` set to the mark.
  - Sizing evidence and the max-weight price use the marks.
  - `ledgr_availability_validate_strategy_targets()` runs in production on
    a marked run: a frozen holding may only be held or exited. This
    corrects the deletion-readiness seed v2, finding F3: the call becomes
    production in slice 3, not slice 4. Its class (retain) is unchanged.
  - A new or larger long position at an unusable mark stops the run with
    `risk_mark_unavailable`. The stop counts the pulse, the pulse's whole
    decision segment is explicit with no post-risk target, and the
    completion row records the affected exposure.
  - Holdings and targets at a permissible stale mark get
    `stale_mark_reduction` or `stale_mark_pass_through` risk rows.
- **Schedules.** A pulse the schedule does not decide calls no strategy.
  It writes the `scheduled_skip` row, a `marked` evidence row for each
  holding at a stale or frozen close, and a reconciliation row with targets
  equal to positions. It has no decision cells and no holds. A valuation
  stop on a skip pulse keeps the pin's precedence.
- **Records.**
  - The new rows go to typed, preallocated, pulse-ordered records grown by
    doubling and written by index (the optimization coding style).
  - Explicit decision rows carry their mark, mark source, mark age, reason
    and reasons (a restriction or `sizing_unavailable`).
  - Row order (cut review R3). On a normally valued pulse, emit newly
    frozen rows in context order, then freeze-exit rows in the previous
    frozen-set order. A skipped pulse then emits scheduled_skip, marked
    holding evidence in context order, and reconciliation, with no
    decision cells or implicit holds. A deciding pulse then follows the
    pin's intent, sizing, decision, risk, rejection, fill and
    reconciliation order. A valuation stop occurs before equity and
    frozen-set transitions and emits no skip or decision segment. A
    risk-mark stop retains the accepted P1 and intent/sizing prefix, the
    whole explicit decision segment with missing post-risk targets, then
    the risk-stop rows; it emits no ordinary stale-risk segment, fills or
    reconciliation. Preserve the pin's logical sequence offsets and
    processed counts on each path.
  - A row's `reasons` defaults to its reason code, as the pin's segment
    builder does.
  - A decision cell or fill is implicit only on a current-close mark of
    age 0 with the plain decision reason and no risk row
    (`ledgr_diagnostic_clean_hold()` and `_fill()`; LR-23 extended).
  - Reconciliation gross exposures are taken at the marks.
- **History reads.** No loop change: the lean context already carries the
  pin's history view (`ctx$.history`).

Switch obligations (deletion-readiness rule 4, macro plan): slice 3 copies
no package rule. The lean loop calls the pin's valuation state, provider
view, frozen restriction and strategy-target availability check as their
owners. Each is "retain" unless the switch cut's scripted old-fold caller
list shows otherwise.

### 19.12 Hashed envelope frame (Cut 20)

- Status: accepted by the maintainer with Cut 20 on 2026-11-16; implemented
  in workstream 38 (LDG-3241 and LDG-3242), close outcome kept (decision 7:
  speed and pulse-regression conditions met; the unresolved outside-loop
  cells accepted by the maintainer as noise on 2026-11-16, see LDG-3242).
  A tuning cut with no behaviour change; it needs no RFC under
  the family method (macro WS16). The maintainer chose the form on
  2026-11-16 (`dev/spikes/hashed_frame/closeout.md`, Decision).
- Why. R searches an unhashed function frame name by name. The envelope
  binds about 140 names, so every lookup of a name it does not bind (base
  and package functions, the lean helpers) passes all of them, about 1 us
  per binding per pulse (Cut 19's close). The spike evaluated the
  envelope's compiled body in a hashed environment: 40 to 47 us per pulse
  saved on the four comparison shapes, identical results.
- Form. `loop.R` keeps the envelope as an ordinary function,
  `lean_fold_envelope_plain`, unchanged inside. Its body is compiled once
  when `loop.R` is sourced (`lean_envelope_code`). The seat,
  `lean_fold_envelope(execution, output_handler)`, runs the plain function
  when `.lean_debug` is TRUE and otherwise evaluates the compiled body in
  `new.env(hash = TRUE, parent = environment())`, whose parent is the
  wrapper's call frame, so `execution` and `output_handler` resolve as
  before. Section 19.1's seat, install and return are unchanged.
- Inside the body (cut review R4). Inside the evaluated body, `on.exit()`
  is registered on the eval context and runs when that context exits,
  normally or during unwinding; `return()` exits that eval context, and the
  wrapper returns its value. Do not use `missing()`, `sys.call()`,
  `sys.function()`, `match.call()`, `nargs()` or `parent.frame()` directly
  at the body's top level. Ordinary calls and lexical `<<-` updates from
  nested stage closures retain their intended state semantics. A nested
  function still has its own function frame, but code inspecting its
  caller, including a helper called from the body's top level, can observe
  the hashed environment and eval frames. Top-level `stop()` and
  `rlang::abort()` can consequently record a different condition call;
  rlang backtraces and caller environments are not identical. Audit any
  value that retains a call or environment before treating it as a
  compared or persisted result. The static six-call scan does not prove
  those indirect cases.
- Proof of the hashed form with assertions on (cut review R1). A test-only
  witness adapter evaluates the production-loaded body in a hashed frame
  with `.lean_debug = TRUE`, so the internal comparisons also run on the
  hashed form; production dispatch is unchanged.
- Debugging. With debug on, the plain function runs, so `debug()` and
  `debugonce()` on `lean_fold_envelope_plain` step through it, and every
  parity run checks both forms (hashed with debug off, plain with debug
  on). With debug off, `traceback()` shows two extra `eval()` lines and
  `recover()` still reaches the envelope's state.
- Loading. `lean_core_load()` and the timing protocol use `sys.source()`,
  which sets the `topLevelEnvironment` option; the compile call clears it
  for its duration. Compiling takes about 0.35 s per load.
- Switch obligation. When the loop moves into `R/`, the body is compiled
  when the package is installed, the `topLevelEnvironment` workaround goes,
  and the package's debug mechanism keeps the plain function as the path
  that can be stepped through.

### 19.13 Slice 4: opening imports, corporate actions, facts and the context axis (Cut 21)

- Status: accepted by the maintainer with Cut 21 on 2026-11-16, after the
  cut review passed at re-review 2. Slice 4 adds coverage with no
  behaviour change against the pin and the contracts; it needs no RFC
  under the family method (macro WS16). The maintainer's decisions on the
  probe (2026-11-16): one cut, two workstreams (39 without facts, 40 with
  facts); the package's corporate-action plan is called, not copied; every
  slice-4 feature is ported; a 300-line allowance with loop.R under its
  cap; a debug cash check after corporate actions.
- Probe (2026-11-16, at `5c70734b`; `dev/spikes/slice4_probe/`): the
  final probe patch matched the pin on 16 workloads (362 tables) and on the
  full gate of 121 workloads (2,038 tables), each with debug off and on.
  With only the refusal lifted, a dividend was silently missed and debug
  on did not catch it. These are inputs, not evidence: Cut 21 produces
  its own.
- Implementation (2026-11-17): workstream 39 (LDG-3243 to LDG-3245, closed
  after its close review passed at round 2) and workstream 40 (LDG-3246 to
  LDG-3248) implement this section in `dev/lean_core/facts.R`, `loop.R` and
  `marks.R`. Section 19.2's table now lists slice 4 as covered; the only
  coverage refusals left are slice 5's and the prepared-axis guard. The
  evidence is in tickets.yml (LDG-3243 to LDG-3248).
- Closed (2026-11-17): workstream 40's Type 1 close review ended at round 3
  (F1 and F3, two capacity gaps at the capture, fixed; F2, the FIFO
  check's count population, closed by the maintainer's decision with a
  follow-up on the FIFO census). The capture reads the handler's room and
  append boundary from lean-owned facts and the handler's public
  `events()`, never from a method's closure. The timing record
  `cut21-loop-1` (label `ws40-review1`) passes, and plain runs stay inside
  Cut 15's 5 percent rule.

Coverage moves in Section 19.2's table to covered:

| Covered in slice 4 | Still refused (slice) |
| --- | --- |
| opening positions, carried openings (frozen set, lots, pending entitlements, position facts), unknown-basis positions | sweep workers (5) |
| corporate actions: ordinary cash dividends, cash, stock and mixed acquisitions, spin-offs, with the plan's refusals | compiled FIFO (5) |
| membership, trading status and lifetime facts | restart (5) |
| plan and terminal dispositions, every terminal outcome and its stop | walk-forward (5) |
| execution restrictions, the empty public domain | the checkpoint control (5) |
| a context axis that differs from the run axis | - |

What changes in the loop:

- **Which runs are marked.** Slice 3's marked path also covers a run that
  declares a fact family other than sessions, carries a corporate-action
  plan, or opens with a frozen set. Other runs keep the constant packet.
  The frozen set starts from `execution$opening_frozen`.
- **P1, in the pin's order** (`R/fold-engine.R:296-560`):
  1. corporate-action clocks, posting and quantity effects;
  2. the provider's decision view and the valuation;
  3. the plan's dispositions, with the view re-read after any;
  4. terminal dispositions of lifetime-inactive holdings
     (`ledgr_terminal_resolve()`, `ledgr_terminal_mark_meta()`,
     `ledgr_disposition_post()`); a blocked outcome stops the run;
  5. the valuation stop;
  6. the frozen-set rows, and strategy state aligned to the context when it
     changed (`ledgr_strategy_state_align()`).

  Every P1 stop takes one path, with the pin's reason codes, reasons,
  counts and affected exposure. Settlement updates cash, positions, the lot
  book and the position facts from the plan's returned state.
- **No store write in the loop (D3).** The plan posts into a lean capture
  handler (`append_event_rows()` only). After the loop the captured blocks
  and the fill blocks are published in `event_seq` order. Each fill keeps
  its own `event_seq`; a fill block splits where the numbering skips a
  corporate-action row. Captured blocks are split at the terminal batch
  bound too. Cut review R3-R4 added two rules:
  - **Acceptance.** The capture append is the in-memory acceptance
    boundary. It calls the package's accounting append validator before
    the caller installs the returned settlement state, so a refusal keeps
    the pin's condition, pulse and stage. This stays in production.
  - **Committed prefix.** The running fold's committed-prefix reader
    returns the accepted mixed prefix: the opening rows, each accepted P1
    cash or disposition append (visible before that pulse's strategy call)
    and the accepted fills, with their original `event_seq`.
- **The context axis (P2 and P3).**
  - The strategy, the target and availability checks, sizing evidence,
    risk and the marks rows run on the pulse's context. Targets are
    embedded on the run axis: outside the context the target is the
    position and nothing is actionable.
  - State patches apply on the context axis.
  - The planner gets the pin's arguments in the context frame
    (`R/fold-engine.R:1117-1135`), including the provider's execution view
    for the actionable instruments; fill and rejection keys map back to
    run positions.
  - An empty context means no decision-axis instrument, not no member
    (cut review R5). On a deciding empty context the strategy is still
    called, its zero-length target is accepted, portfolio state is kept,
    asset state is aligned to the empty axis, and the pin's one
    `empty_public_domain` decision row is written. With no members but
    held nonmembers, those holdings stay on the context under the ordinary
    rules.
- **Records.** Each pulse's context is kept as an offset and a length into
  one typed position vector, grown by doubling. A decision row's number is
  its ordinal in the context; `decision_order` is
  `(ordinal - 1) * axis size + run position`, as the pin writes it.
  Reconciliation gross is taken on the context. The position history
  behind implicit records includes P1 non-fill position changes as well as
  fills, recorded as exact book nets with their pulse and stage (cut review
  R2), so a disposition shows in that pulse's holds.
- **Debug.** At every P1 with a corporate-action plan, a debug check
  verifies exactly one post call and that its returned state was installed
  before valuation, and the same after each disposition call. The check
  does not depend on the production branch it checks, so an omitted call
  still fails it (cut review R6). Dropped or duplicated captured rows are
  caught by the event tables, not by this check. The context check
  compares the lean context with the pin's builder.
- **Code.** Stateless slice-4 helpers go to `dev/lean_core/facts.R`; the
  slice-4 state lives in one environment, like slice 3's.

Switch obligations (deletion-readiness rule 4, macro plan): slice 4 copies
no package rule. The lean loop calls the corporate-action plan, terminal
resolution, disposition posting, position-fact updates, state alignment
and the provider's views as their owners. Each is "retain" unless the
switch cut's scripted old-fold caller list shows otherwise. No public
constructor sets `position_fact_unknown_basis`; only the sweep payload
reads it from the experiment. The switch cut's caller list records this.

### 19.14 Slice 5: sweep workers, the compiled selector, restart and walk-forward (Cut 26)

- Status: accepted by the maintainer with Cut 26 on 2026-11-26, after the
  cut review passed at re-review 2. Slice 5 adds coverage with no behaviour
  change against the pin and the contracts. The maintainer's decision on
  the probe (2026-11-26): the lean loop ignores the compiled selector until
  WS14 (the pulse-plumbing synthesis amendment "the compiled selector (Cut
  26, 2026-11-26)"; rules ledger LR-25).
- Probe (2026-11-26, at `2bd1a33e`; `dev/spikes/slice5_probe/`): with each
  refusal lifted, the full gate of 205 workloads matched the pin with debug
  off and on. It also found a pre-existing harness gap: run from a source
  tree, sweep workers loaded that tree. These are inputs, not evidence.
- Implementation (workstream 46, LDG-3271 to LDG-3274): the evidence is in
  tickets.yml and `dev/lean_core/parity/evidence/ldg3271` to `ldg3274`.

Coverage moves in Section 19.2's table to covered:

| Covered in slice 5 | Still refused |
| --- | --- |
| sweep candidates on workers, in gate and inert modes | a `control$checkpoint_every` key (D3 Section 2; removed with the control at the switch) |
| a sweep selecting `compiled_accounting_model = "spot_fifo"` | `db_live` (non-buffered) execution (retired at the switch) |
| restart: fresh replacement, INCOMPLETE reopen, completion recovery | a fold pulse outside the prepared axis |
| walk-forward, its training sweeps (on workers too) and test runs | - |

What changes:

- **Worker launch (LDG-3271).** Every runner that can start workers
  resolves its paths, then moves to a directory outside any ledgr source
  package (`lean_harness_workdir()`); otherwise the pin's
  `ledgr_parallel_ledgr_source_path()` makes each worker load that source
  tree. Each worker's namespace origin is checked against the arm's
  declared pin (`lean_worker_origin_install()`); a mismatch is the WORKER
  verdict.
- **Sweep workers (LDG-3273, `dev/lean_core/loop_workers.R`).** After the
  pin starts its workers, each loads the lean core from the same pinned
  library with the parent's debug setting, hook mode and any variant's
  edits, and installs the lean loop. Each worker writes one record per
  candidate task on every exit path: attempt, sweep, candidate, process,
  namespace origin, envelope entries and whether each was the lean
  envelope, debug, hook mode, the detector counters and bounds, and every
  store call over the whole candidate. The parent merges them (counters by
  sum, bounds by maximum) and fails closed on a missing, duplicated,
  undispatched or foreign-attempt record, a failed boot, another build,
  the pinned envelope, another debug setting or hook mode, or, with the
  harness hooks, an envelope entry without exactly one outcome. An entry's
  outcome is a lean fold, a coverage refusal, or an error that ends it
  before its fold, such as the pin's E-stage admission refusals. The worker
  records the error's class, and the condition passes on unchanged (WS46
  close review round 1, F1). An entry that leaves early without an error
  faults. Inert hooks mark no fold start, so an inert record's error class
  says nothing about where the error arose (re-review 1, N1). A worker's backstop mark reaches the
  parent, which reruns the whole workload on pin-only workers with the
  entry RNG restored.
- **Compiled selector (LDG-3272).** The lean E stage calls the pin's two
  admission checks where the pin's envelope does
  (`ledgr_require_compiled_spot_fifo_dispatch()`,
  `ledgr_require_compiled_spot_fifo_event_kinds()`), then runs the lean R
  FIFO. LR-19 and D3-B's capacity and committed-prefix rules stay binding.
- **Restart (LDG-3272).** The restart check is deleted: since pulse-level
  resume was retired every fold starts at pulse one
  (`R/run-resume.R:55`). A fresh replacement enters a fresh lean fold; an
  INCOMPLETE reopen and a completion recovery enter no fold.
- **Walk-forward (LDG-3272).** The entry refusal and its recorder are
  deleted.
- **Backstop seam.** See Section 19.2 (after the maintainer's decisions).

The feature bridge (decision 5; `dev/lean_core/parity/feature_bridge.R`)
is not the gate. The gate runs the lean loop over the pin only, so no gate
run exercises the new package feature path. On the final feature build
(`2bd1a33e`) and the pin, the bridge reads, at every fold-envelope entry
in parent and worker processes, what the lean fold reads from the
execution: values, NA masks, indexed planes, axes and the feature mapping.
It covers implicit preparation, explicit precompute and reuse, and both
with two workers; the accepted feature oracle passes on the same build.

Switch obligations:

1. **Worker channel.** Retire `loop_workers.R` and the worker binding in
   `lean_loop_install()`: at the switch the lean loop is in the package
   and workers load it with the package. Keep a worker-origin check in the
   harness that remains.
2. **Compiled selector.** It stays inert until WS14: the switch keeps the
   two admission helpers (`ledgr_require_compiled_spot_fifo_dispatch()`,
   `ledgr_require_compiled_spot_fifo_event_kinds()`) and their dependencies
   (`ledgr_normalize_compiled_accounting_model()`, the native routine
   lookup, `corporate_action_plan$event_kinds()`) in the deletion
   inventory as "retain". WS14 either installs one compiled FIFO or retires
   the selector with `spot_fifo.cpp`.
   Confirmed by Cut 27 decision 10 (2026-11-27): the compiled FIFO's R
   wrappers (`ledgr_run_compiled_spot_fifo_batch()`,
   `ledgr_carrier_compiled_pack()`, `ledgr_carrier_compiled_unpack()`,
   `ledgr_compiled_spot_fifo_suspect()`) and `spot_fifo.cpp` also stay,
   inert, although only the old fold reaches them
   (`dev/spikes/switch_probe/c_reachability.csv`). Their direct tests stay
   unchanged until WS14 (LDG-3280 inventory rows R021, R136 and R137,
   handling g).
3. **Checkpoint control.** Remove the control and its entry refusal (LR-20,
   already listed). `db_live` is removed with the old fold.
4. **Integrated feature path.** Run the full integrated proof: the lean
   loop consuming the new package feature path, end to end. The bridge
   above covers only the consumer boundary.
   Discharged by Cut 27 (LDG-3281): with the pin advanced to 7f65733f, the
   gate runs the package feature engine in both arms, and the bridge's
   routes (both clocks, parameterised aliases, two candidates, implicit,
   precompute and reuse, each also on two workers) run end to end as the
   workloads fe_bar_native and fe_declared (parity/loop_workloads_features.R),
   with the value and alias faults as the variants feat_value_perturbed and
   feat_alias_swapped. feature_bridge.R is retired; its evidence stays in
   evidence/ldg3273/bridge/.
5. **Backstop seam.** Retire the test seam with the harness entry.
6. **Test seams into the lean stages (Cut 27, amendment_test_inventory
   (10)).** The suite's injection and observation points into E and P1 to
   P5 are designed in Cut 28 as an explicit item with its own review. The
   harness hooks retire at the switch, so a seam a test keeps is designed,
   not inherited. The rows and the open shapes are in
   `dev/lean_core/parity/evidence/ldg3280/cut28_design_item.md`.

### 19.15 The overflow refusal at P4 (Cut 27)

- Status: accepted by the maintainer with Cut 27 on 2026-11-27 (decision
  3, LDG-3276). It is the one exception to LR-15 (the pulse-plumbing
  amendment "the overflow refusal"; LR-26).
- Behaviour. P4 keeps the fill cash and position-delta finiteness refusal,
  as `R/fold-engine.R`'s P4 publication raises it, with the same class,
  message and precedence:
  - a successful lot candidate checks all its fill rows, vectorised, with
    `lean_fill_deltas_finite()` (`fifo.R`);
  - a failed lot candidate finds its first failing row by prefix
    bisection with `lean_lot_first_failure()` (`fifo.R`, as
    `ledgr_fold_fill_candidate()` does), checks the rows before it, then
    re-raises the lot refusal.
- Witnesses (`parity/loop_workloads_overflow.R`): ovf_sell_1.9,
  ovf_hold_1.9 and ovf_sell_10 (one fill), ovf_delta_then_lot and
  ovf_lot_then_delta (two fills in one pulse, both orders). Each covers the
  run, the failed sweep candidate and the stopping sweep. Each P4 refusal
  is asserted at stage "accounting" on its pulse.
- Variants: ovf_delta_check_omitted, ovf_check_too_early and
  ovf_earlier_rows_skipped.

### 19.16 The switch (Cut 28)

- Status: Cut 28 (workstreams 48 and 49, LDG-3284 to LDG-3293). The lean
  core is the package's one fold engine. The old fold, its FIFO kernel and
  the harness loader are deleted with no shim. The pre-switch tree is the
  tag `pre-lean-core` (`0277f184`). The maintainer's decisions during
  workstream 49 are `amendment_ws49` to `amendment_ws49k` in tickets.yml.
- Where the fold lives: `R/fold-loop.R` (the envelope, E and the pulse
  loop), `R/fold-plan.R`, `R/fold-facts.R`, `R/fold-marks.R`,
  `R/history-prepare.R`, and one lot kernel in `R/lot-accounting.R`. The
  lean-name to package-name map is
  `dev/lean_core/parity/evidence/ldg3287/name_map.csv`.
- Debug mode: `LEDGR_INTERNAL_DEBUG` (`R/internal-debug.R`) replaces the
  harness `debug` flag. A bad value refuses with
  `ledgr_invalid_internal_debug`. A sweep worker whose setting differs from
  the parent's refuses with `ledgr_internal_debug_mismatch`
  (`R/parallel-workers.R`). The checks moved by the switch run where
  `call_placements.csv` (`evidence/ldg3285/`) puts them: production or debug
  only.
- Rules: the rules ledger is closed. LR-31 (the P1 non-finite delta
  refusal, kept in production by amendment_ws49b) was the last entry and is
  in `contracts.md` beside LR-26.

Section 19.14's switch obligations:

1. **Worker channel: discharged.** `loop_workers.R` and the worker binding
   in `lean_loop_install()` are deleted with the loader. Workers load the
   fold with the package. The worker-origin check stays in the harness that
   remains (`parity/oracle_workers.R`; LDG-3292 O1, 18 of 18 worker records
   from the candidate build).
2. **Compiled selector: carried, owner WS14.** The two admission helpers
   (`R/compiled-spot-fifo.R`) are called from `R/fold-loop.R` E and P3, then
   the R FIFO runs (LR-25). The compiled FIFO's R wrappers and
   `src/spot_fifo.cpp` stay inert with their direct tests (LDG-3280 rows
   R021, R136, R137). WS14 either installs one compiled FIFO or retires the
   selector with `spot_fifo.cpp`.
3. **Checkpoint control: discharged.** `checkpoint_every`, `execution_mode`,
   `event_mode`, `db_live` and `telemetry_stride` are removed (LR-12, LR-20,
   LR-27, LR-28). A retired key refuses by name with `ledgr_retired_control`
   at `ledgr_experiment()`, `ledgr_config()`, the run and the sweep
   (`R/backtest-config.R`).
4. **Integrated feature path: discharged by Cut 27** (LDG-3281), as
   recorded in Section 19.14. LDG-3292 O1 reran those workloads on the
   switched package.
5. **Backstop seam: discharged.** The seam left with the harness entry;
   nothing in `R/` or `tests/` names it.
6. **Test seams: discharged.** The seams were designed in the accepted
   [test-seams seed v3](../rfc/rfc_lean_core_test_seams_v0_2_3_seed_v3.md)
   and installed by LDG-3287 and LDG-3291: `ledgr_test_fold_probe()`
   (`tests/testthat/helper-fold-probe.R`) compiles a test copy of the
   envelope with `ledgr_fold_envelope_compile()`, and
   `ledgr_test_context_build()` builds contexts on
   `ledgr_pulse_context_build()`. Observation points (a) to (d) (seed v3
   Section 4.4) run in `parity/oracle_points.R`.

Gate (LDG-3292; evidence under `dev/lean_core/parity/evidence/ldg3292/`):

- Recorded pin outcomes (`parity/oracle_check.R`, pin `7f65733f`): O1
  passes with debug off and on (3,064 identical, 489 accepted, 2 retired);
  O3, O4, O7, Section 19.12 and items 5, 6 and 10 pass. O6 and O8 are
  dispositioned under amendment_ws49d.
- Private Sharadar reference (O2, `ledgr-research`), pin `7f65733f`
  against candidate `aeeb87d7`:
  - Part A: 193 tables identical, 14 accepted under identity rule 6 (with
    amendment_ws49d (11)), 0 differ (ledgr-research `10b39b4`).
  - Part B, the H1 paired resource check: passes on the corrected rerun
    (`3abf009`). The five parent ratios are 0.990, 0.787, 1.004, 1.004 and
    1.003, with exact fills, equity and sweep-candidate agreement.
    - The first record (`e836cb7`) is superseded. It was launched from a
      ledgr source tree, so `ledgr_parallel_ledgr_source_path()` made both
      arms' sweep workers `load_all` the candidate tree. Its two-worker
      ratios and sweep timings compared the candidate with itself.
    - The launchers now refuse a source-tree working directory (`be582db`).
      The product defect is routed to the cleanup cut.
  - Reported, not gated: `ledgr_run()` 44.25 s to 29.61 s (0.67), and the
    process walls of the rerun 55.69 s to 41.20 s (0.74) for the single run
    and 44.22 s to 35.62 s (0.81) for the two-worker sweep.
  - The per-stage profiles (`8d65a09`, workers `2905c4a`) put the remaining
    time in snapshot verification, the store append, P1 valuation and
    feature preparation. P2 to P5 and E together take under 3 s.
    - The sweep workers take 0.60 to 0.62 of the pin's task time, so the
      switch adds no sweep-only cost.
    - This is WS14 input.
- Timing record (item 9; `dev/bench/timing/records/cut28-switch-1/`). This
  is a record, not a gate. It times `aeeb87d7`.
  - `ledgr_run()` on the WS16 tuning shapes: 0.20 to 0.36 of v0.2.2's time,
    0.14 to 0.70 of the pin's, and 0.94 to 1.04 of the lean core's in the
    harness at `pre-lean-core`.
  - The 2 to 4 percent against lean on the two long narrow shapes matches
    the switch cost audit's per-pulse additions, which are routed to the
    cleanup cut.
  - Production R/ is 624 lines smaller across the switch.
  - The dense peer lane is stale and did not run, and the hot-path scan
    needed new roots. Both are routed. The dense peer cells of
    amendment_ws49g are deferred to the WS3 peer-suite repair
    (amendment_ws49k (R2)).
- Resource gates (item 8; `evidence/ldg3292/i8/`, the maintainer's
  dispositions in amendment_ws49j). The portable cells measured the switch
  build `aeeb87d7` (`cut28-lib-final`), before the C1 fix, and are
  accepted for the final build (amendment_ws49k (R1)); the private G3 and
  G13 cells measured `bc3791bd`.
  - Every gate with a numeric criterion passes but one: the W3
    preparation peak on momentum 500 x 1,260 (429.7 against 415.4 MiB,
    1.034; 1.104 with two harness processes). It is accepted for that cell
    only and routes to LDG-3210; the earlier waiver is not generalized.
  - The private H1 cells, pin `7f65733f` against `bc3791bd` (ledgr-research
    `d51ebe6`), three alternating repetitions, all 18 workers loading their
    arm's library:
    - G3, the preparation peak, passes: 0.652 of the pin with one worker
      (1,641.7 against 2,519.6 MiB) and 0.651 with two.
    - G13, the read-side peak of the diagnostics and both explanations, is
      an observation: 1.016 by maximum, 0.932 by median, within the 10%
      spread between repetitions.
  - G7 routes to WS9b. The observations without a criterion are recorded;
    the higher validation and read peaks on momentum 5,040 route to
    LDG-3210. About half the DuckDB drivers are left to garbage collection,
    the same on both arms; explicit shutdown routes to the cleanup cut.
- Routed findings: `dev/lean_core/parity/evidence/ldg3293/routed.md`.
- Final correctness batch on the patched build `bc3791bd`
  (`evidence/ldg3292/final2/`, `o1_final2`, `o4_final2`,
  `switch_check_final2`, `probes_final2`):
  - Suite: 0 failing with debug off and on. R CMD check: Status OK.
  - LTB-0570 fails on `aeeb87d7` and passes on the patched build.
  - O1 and O4 pass in both modes.
  - `switch_check` gives exactly the 33 approved differences.
  - The 113 retired-control, identity and store-version probes per mode
    refuse as contracted.
