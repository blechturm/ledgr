# ledgr Contracts

Role: living, current-release contracts.
Status: working.
Authority: normative for shipped public behavior and preserved internal invariants.

Code and tests provide implementation evidence. They do not silently
change these rules. When code disagrees with a clause,
the clause stands provisionally while the defect or an authorized contract
change is routed.

Accepted rules or direction not yet consolidated remain authoritative in their
exact accepted source. An affected clause links to that source through an
`Accepted change pending` entry in the design-decision bridge. The implementing
packet removes that link only when it rewrites the clause under the accepted
authority. Historical packets explain how rules arose; they are not the
current contract merely because they are newer or nearby.

**Contents**

- [Public Naming Contract](#public-naming-contract)
- [Execution Contract](#execution-contract)
- [Sweep Promotion Contract](#sweep-promotion-contract)
- [Config Contract](#config-contract)
- [Snapshot Contract](#snapshot-contract)
- [Availability Contract](#availability-contract)
- [Persistence Contract](#persistence-contract)
- [Native Representation Contract](#native-representation-contract)
- [Strategy Contract](#strategy-contract)
- [Context Contract](#context-contract)
- [Result Contract](#result-contract)
- [Documentation Contract](#documentation-contract)
- [Verification Contract](#verification-contract)

## Public Naming Contract

<a id="contract-public-name-shapes"></a>
### Export And Family Name Shapes

- Exported user-facing helpers must use `ledgr_` prefixes. No unprefixed public
  helper exports remain. S3 method registrations such as `print.*`,
  `summary.*`, `close.*`, and `as_tibble.*` follow dispatch naming and are not
  user-facing helper exceptions to the prefix rule.
- Public names are family-first whenever a durable artifact family exists:
  run helpers use `ledgr_run_*`, snapshot helpers use `ledgr_snapshot_*`, sweep
  helpers use `ledgr_sweep_*`, and walk-forward helpers use
  `ledgr_walk_forward_*`.
- General verb-first exports are limited to:
  `ledgr_compute_metrics()`, `ledgr_precompute_features()`,
  `ledgr_validate_schema()`, `ledgr_backtest_bench()`, and
  `ledgr_promote()`. Execution entry points such as `ledgr_run()`,
  `ledgr_sweep()`, and `ledgr_walk_forward()` are family roots, not allowlist
  cases. The strategy-authoring grammar separately allowlists
  `ledgr_passed_warmup()` and `ledgr_align_weights()`; they are ordinary
  strategy/panel bridges, not durable-artifact methods.
- Reopen surfaces for durable evidence use `open`, for example
  `ledgr_run_open()`, `ledgr_sweep_open()`, and `ledgr_walk_forward_open()`.
- Public evidence accessors must not use `extract_`, `get_`, or `fetch_` as
  their primary naming shape. Promotion-ready candidate extraction uses the
  `ledgr_candidate()` generic.

<a id="contract-public-indicator-and-rule-names"></a>
### Indicator And Rule Names

- Public indicator names distinguish constructors from infrastructure:
  `ledgr_ind_*` names are indicator constructors, constructor bundles, or
  constructor-family support helpers such as `ledgr_ind_ttr_warmup_rules()`;
  `ledgr_indicator_*` names are registry, lookup, development, and
  infrastructure surfaces.
- Candidate-selection rule constructors use the `ledgr_rule_*` family.
  `ledgr_rule_argmax()` and `ledgr_rule_argmin()` construct the unchanged
  `ledgr_selection_rule` payload; `ledgr_select_argmax()` and
  `ledgr_select_argmin()` are not public aliases.

<a id="contract-public-internal-names"></a>
### Internal Names

- Internal helpers may keep implementation-oriented names, but they must not be
  exported merely to avoid writing a narrow public wrapper.

## Execution Contract

<a id="contract-execution-entry-points"></a>
### Entry Points And One Execution Path

Accepted change pending: [OMS order lifecycle](decisions.md#oms-order-lifecycle).

- `ledgr_run()` is the public single-run API over a `ledgr_experiment` object.
  Raw data enters through `ledgr_snapshot_from_df()`; there is no alternate
  data-frame execution constructor.
- There is one canonical execution path. Public APIs must build canonical
  config and delegate to the existing runner; they must not
  implement alternate pulse, fill, ledger, feature, or replay semantics.
- Convenience APIs may reduce setup friction, but must not implement alternate
  execution semantics.
- ledgr is a deterministic backtesting core with adapter boundaries to the R
  finance ecosystem. Indicator, data, and visualization packages should plug
  into ledgr through explicit adapters rather than replacing or bypassing the
  canonical execution path.
- The runner owns pulse order, fills, strategy state, ledger events, features,
  and equity output.

<a id="contract-execution-fold-core"></a>
### Fold Core And Output Handlers

- The fold-core/output-handler boundary is a required architecture
  contract before sweep mode. The fold core is the deterministic per-pulse
  execution engine: pulse calendar order, context construction, feature lookup,
  strategy invocation, target validation, target-risk transformation,
  fill timing, cost resolution, final-bar no-fill behavior,
  cash/position/state transitions, and the canonical in-memory event stream.
  The output handler is the persistence or accumulation layer that materializes
  fold outputs into `ledger_events`, `features`, `equity_curve`, telemetry,
  summaries, comparison rows, or future in-memory
  sweep result objects.
- `ledgr_run()` and `ledgr_sweep()` must call the same fold core. Sweep
  mode may use a cheaper output handler, skip DuckDB persistence, batch
  materialization, or keep only summary/ranking output. It must not change
  strategy semantics, target validation, feature values, pulse order, fill
  timing, cost semantics, state transitions, random-state semantics, final-bar
  behavior, or event-stream meaning.
- Output handlers may differ only after the fold has produced the same semantic
  result for the same experiment, params, seed, snapshot, universe, feature
  definitions, and date range. A persisted run's ledger rows and a sweep
  candidate's in-memory event stream must be semantically equivalent even when
  one is written to DuckDB and the other is accumulated in memory.
- Every execution prepares one immutable causal-history substrate from the
  data start of the experiment snapshot through the requested end. That
  substrate alone owns the bar-native or declared-session axis, canonical
  instrument index, bars, facts (stored lifetime and terminal segments, and
  the provider execution plan that holds membership and trading-status facts
  once), expected-session masks and feature inputs. It replaces `bars_by_id`,
  `bars_mat` and `static_bars_views`; no second dense representation or fold
  survives. A fact-free fixed basket compiles constant membership,
  tradability and valuation planes over the ordered distinct sealed bar
  timestamps. Declared sessions compile their point-in-time planes over the
  authoritative session axis.
- The stages read the substrate's immutable prepared planes by pulse column
  and copy no N-wide packet per pulse. P1 (observe and settle) reads the
  pulse's closes and, on a run valued from the valuation state, the provider
  observation and valuation represented by the decision packet or held
  valuation record under the scheduled-skip rule. P2 (decide) builds the strategy context
  from the pulse's column, the prepared feature projection and the
  cutoff-bound history view. P3 reads only the next bar's open on the run
  axis, for execution pricing. No stage reads a later column for a decision,
  and P2 receives no execution data. Cursor-bearing provider and history
  readers are declared fold services and remain local to one
  daemon/consumer; they are not stored in or shared through the immutable
  substrate.
- A declared strategy schedule is compiled once against the authoritative
  parent session axis before fold entry. On a due pulse P1 through P5 run as
  usual. On a scheduled skip P1 still observes and settles, P4 still binds the
  next corporate-action boundary and applies an empty plan, and P5 still
  reconciles, updates carried in-memory strategy state and commits evidence.
  P2 decision work and P3 planning are skipped. On a run valued from the
  valuation state, an initial scheduled-skip view uses the held valuation
  record when no corporate-action refusal is pending after cash posting and
  the quantity check, and every ID in the carried frozen set has a nonzero
  current position. Otherwise it uses the full decision packet. A successful
  disposition always triggers the existing full re-read with the installed
  positions. Every valuation-state view preserves the complete ordered
  context, and valuation history advances over every prepared instrument on
  every pulse. The record and debug comparison follow
  [Typed Fold Carrier](#contract-execution-fold-carrier). Runs valued
  directly from complete prepared closes retain their constant-view path.
  The skip writes one pulse diagnostic with stage `decision`, outcome
  `skipped`, reason `scheduled_skip`, empty instrument ID and `{}` detail;
  it is not an explicit strategy hold and creates no target or instrument
  decision trace. When a held mark on that pulse is `stale_close` or
  `frozen_close`, the skip also writes its valuation evidence with stage
  `valuation`, outcome `marked` and an empty reason; it writes no current
  marks, and run and sweep valuation readers count these rows with ordinary
  decision evidence. A resolved schedule with no due pulse refuses a flat run,
  but a run with opening or carried positions remains valid and processes its
  economic events on every pulse.
- Strategy-schedule declaration version 1 contains the five fixed boundary
  rules, explicit dates, fixed-rule parameter lookup, exact lowercase weekday
  and numbered month-day rules. Adding a tagged variant is additive and does
  not bump the declaration version; changing the meaning or normalized
  arguments of an existing variant does. Weekday and month-day anchors resolve
  to the first declared open session on or after the anchor only inside the
  same Monday-Sunday week or calendar month. An anchor before the first open
  session on the parent axis is unproved and contributes no decision. Their
  normalized argument remains in compiled identity; no pulse evaluates civil
  calendar rules.
- E (`ledgr_fold_envelope()`) owns the fold's state for one invocation:
  cash, positions as an unnamed double vector on the fixed run axis
  (`execution$instrument_ids`), the typed lot book, position facts, the
  declared strategy state, the event sequence, the fold equity record and
  the run-long output records. E checks the imported opening state once, at
  entry: an invalid typed lot book refuses with `ledgr_lot_state_invariant`
  (`ledgr_carrier_import_state()`). State the stages assemble from accepted
  values is not revalidated in production (LR-17). The groups that pass
  between stages are the typed column groups of the
  [Typed Fold Carrier](#contract-execution-fold-carrier) rule group.
- A run whose prepared planes are complete (no missing bar or non-finite
  close, no declared fact family other than sessions, no corporate-action
  plan and no frozen opening holding) values at the pulse close and builds
  its P2 availability view once, setting only `held` and the risk mark per
  pulse. Any other run obtains its complete ordered axis and valuation per
  pulse from the provider and valuation state. Full decision views
  additionally resolve membership and restrictions; eligible initial skip
  views use the held valuation record. Both kinds run the same stages.
- P2 normalizes the strategy return once per decided pulse, on the complete
  context axis (`ledgr_validate_strategy_targets()`); a missing target is
  refused, never zero-filled. The intent reason and sizing evidence are
  checked at the same return (`ledgr_validate_sizing_evidence()`: malformed
  evidence refuses, stale but well-formed evidence is discarded), and on a
  run valued from the valuation state so are the restricted-target and
  nonmember-exposure rules. After the risk chain ledgr checks post-risk
  admissibility (`ledgr_post_risk_inadmissible`) and short exposure
  (`ledgr_short_exposure_unsupported`), and risk application keeps its
  equity and decision-mark refusals (`ledgr_invalid_risk_context`). The
  transformed quantities are not rechecked for type, length or finiteness in
  production; `ledgr_validate_post_risk_quantities()` runs only in the
  internal debug mode (LR-16). E validates the compiled risk plan once per
  fold, and setup refuses an unresolved `ledgr_param()` reference in a risk
  plan with `ledgr_invalid_risk_plan` before any pulse runs.
- P3 returns one plan per pulse that has an actionable decision
  (`ledgr_plan_pulse()`). Its fill and rejection rows hold each actionable
  context ordinal exactly once; fills are in decision order, and early
  rejections precede affordability rejections, each in decision order. Cost
  steps apply to the plan's columns in their compiled order.
  `ledgr_fill_publication_deltas()` runs once per pulse in the planner, and
  affordability, both reconciliation sums, P4 cash and every sink reuse its
  result. E computes the execution epochs once from the prepared opportunity
  axis; the planner refuses an invalid epoch, a non-finite target delta and
  new short exposure for the first failing row, with the classes and
  messages of the per-fill checks. The plan's carrier is checked only in
  debug (`ledgr_carrier_plan()`, LR-13). A scheduled skip has no actionable
  decision and runs no planning. Planned after-positions are diagnostic
  evidence only. When the pulse's recorded cash (fold cash plus the accepted
  fills' cash effects) does not reconcile with the affordability scan's cash
  within the fixed tolerance, P3 stops the run `INCOMPLETE` with
  `affordability_reconciliation_failed`; the pulse counts as processed and
  gets no P4 or P5 effects (LR-14).
- P4 binds the next corporate-action boundary, then applies the whole fill
  batch to the lot book with the typed fill operation
  (`ledgr_lot_fill_checked()`). A refusal leaves the book, cash, positions,
  event sequence and records unchanged; the batch refuses with its earliest
  failing fill's own condition, after the fill-delta finiteness refusal of
  an earlier fill ([accounting events](#contract-execution-accounting-events),
  LR-26). Otherwise P4 installs the book, writes the fills' compact owned
  rows including their leg columns, advances the event sequence, then
  installs positions from the lot-derived net and cash by an ordered scan of
  P3's cash effects (`ledgr_cash_scan()`), in that order. No store is written
  during the pulse loop. An error during the loop or the terminal transfer
  aborts: durable writes of the whole invocation roll back and a failed
  memory candidate exposes no successful result; private state already
  changed is not restored.
- P5 checks the run's fill-event limit
  ([event staging](#contract-execution-event-staging)), commits the pulse's
  fills, refuses a recorded cash that differs from the affordability scan's
  cash (`ledgr_affordability_reconciliation_failed`) and a non-finite
  reconciliation value (`ledgr_config_non_finite`), records the
  reconciliation values and applies the declared-state update, in that order
  (LR-14).
- During the loop the fold records diagnostics only as exceptions to the
  certified clean forms, in run-long typed records: one header per pulse
  (intent, raw-sizing notice, counts, reconciliation values, stop detail),
  sizing rows, explicit decision residuals, rejections, fills, and the
  valuation, risk and stop rows of a run valued from the valuation state.
  It certifies exact clean decision/fill and clean-hold forms by context
  ordinal (LR-23) and builds no hold row. Each pulse's logical diagnostic
  sequence follows from its counts in emission order. There is no per-pulse
  staging buffer and no staging-capacity refusal (LR-28). After the loop the
  committed records are expanded by pulse range and written in batches of at
  most 65,536 rows: physical residual rows to the bounded diagnostic writer
  and, when the sink has a codec, certified clean-fill pairs to its codec
  buffer, and pulse decision headers and position anchors to their evidence
  tables; the memory sink's keep filter and sequence gaps are unchanged. P1 writes one equity row per valued pulse into the fold
  equity record, preallocated to the pulse count, which cannot overflow and
  has no capacity refusal (LR-30). E hands its used prefix to finalization
  and to the memory sink's inline summary; the memory sink holds no equity
  buffer. Every producer and sink finalizes from the fold equity record.
- A stop is installed once and ends the loop: P1's corporate-action,
  terminal-settlement and valuation stops (before the pulse's equity row;
  the pulse is not counted as processed), P2's risk-mark stop and P3's
  affordability reconciliation stop (both counted). It sets status
  `INCOMPLETE` and its reason, keeps its affected exposure, records the
  stopped pulse's rows as explicit physical rows and creates no P4 or P5
  effect on that pulse. When `max_pulses` is reached, P5 commits the last
  permitted pulse and the loop ends without completion evidence. In every
  case the accepted prefix is materialized after the loop, before any
  completion evidence and fold transaction success, with distinct last-valued and
  last-executed clocks.
- Internal hand-offs between ledgr's own stages are checked only in the
  internal debug mode: carrier groups, the plan, the settlement value's
  shape, applied-row self-checks, assembled state, diagnostic and equity
  records, and the generic accounting validator on ledgr's own appends
  (LR-13, LR-15 to LR-18). Production keeps every external-entry check
  (snapshot data, feature outputs, strategy returns, sizing evidence, state
  updates, imported state, stored rows) and every contracted economic
  refusal. The mode is a contributor setting, `LEDGR_INTERNAL_DEBUG=1` read
  once when ledgr loads; it changes assertions only, never arithmetic,
  ownership, publication or identity, and a parallel worker whose mode
  differs from its parent's refuses with `ledgr_internal_debug_mismatch`.

<a id="contract-execution-fold-carrier"></a>
### Typed Fold Carrier

Within each due stage and pulse, apply the [economic posting order](#economic-posting-order).

The carrier contract of the typed-fold-carrier synthesis (Section 4) as
implemented in v0.2.3 cut 5 (LDG-3164 to LDG-3168), extended by the Cut 11
diagnostic codec and by the one fold engine of Cut 28 (pulse plumbing R1-R13
with its amendments). The codec is a store-format binding.

- Every typed column is a plain vector without attributes, of storage type
  double, integer, logical or character, and of exactly its axis length:
  scalar, the run axis, a group's context or row axis, or a code segment's
  total. Empty groups hold typed length-zero columns. Times inside the
  carrier are UTC epoch seconds stored as doubles; POSIXct appears only at
  the output boundaries. These rules and the group invariants below are
  guarantees of ledgr's own producers, covered by module tests. In
  production no internal group is revalidated (LR-13). In the internal
  debug mode ([Fold Core](#contract-execution-fold-core)) each group is
  checked where it is constructed (`ledgr_carrier_problem()`) for its exact
  field set and order, storage types, axis lengths, missingness, finiteness,
  dictionary bounds and invariants; the execution view, fill, rejection and
  plan groups refuse with `ledgr_invalid_pulse_plan` (parent
  `ledgr_invalid_fold_execution`), the lot book and applied rows with
  `ledgr_lot_state_invariant`, and every other group with
  `ledgr_internal_error`. Production keeps the entry checks: the imported
  lot book at fold entry (`ledgr_lot_state_invariant`), the
  lot kernel's economic input rules (`ledgr_invalid_lot_fill`) and the
  applied rows' non-finite refusal (LR-22).
- Code dictionaries keep today's tokens in their order of first emission,
  and code 0 decodes to the empty string. Restriction codes:
  `trading_halted`, `quotation_only`, `status_unknown`,
  `status_unknown_or_conflicting`, `lifetime_inactive`, `valuation_frozen`.
  Mark sources: `missing`, `expired_close`, `current_close`, `stale_close`,
  `frozen_close`. P3 reasons: `final_pulse_no_execution`,
  `execution_bar_missing`, `insufficient_cash`,
  `membership_changed_before_execution`, `trading_halted`,
  `quotation_only`, `status_unknown`, `status_unknown_or_conflicting`,
  `lifetime_inactive`. Economic event kinds: `FILL`, `CASHFLOW`,
  `DISPOSITION`. Provider status and lifetime codes index the prepared
  provider's fixed level vectors. Reason segments are ordered and
  deduplicated per row, and text is built at the diagnostic boundary.
  Diagnostics carry text, not codes.

| Group | Fields | Rules | Writer; lifetime |
| --- | --- | --- | --- |
| book | `offset`, `capacity`, `head`, `tail`; `lot_qty`, `lot_price`; `net_by_inst`, `cost_basis_by_inst`; `total_cost_basis`, `realized_pnl`, `realized_comp` | disjoint prefix segments in axis order; live lots `head..tail` in FIFO order, finite; dead slots NA; an empty segment has head 1 and tail 0; finite aggregates and totals; a flat instrument's net is exactly 0 | E, P1, P4 and replay through the lot operations; run |
| decision packet | `context_pos`, `member`, `held`, `buyable`, `target_restricted`, `restriction_offset`, `restriction_count`, `restriction_code`, `status`, `lifetime`, `terminal_event`, `lifetime_fact_id`, `mark`, `reference`, `source_ts`, `mark_age`, `mark_source`, `priced`, `permissible`, `frozen` | `context_pos` unique run positions in prepared decision order; buyable implies member; `target_restricted` exactly when a restriction segment is non-empty; `priced` exactly when the mark is finite; a missing mark keeps its age, source and reference; non-negative mark age; marks finite where present | P1, once per full produced view through `ledgr_carrier_provider_view()`, on a run valued from the valuation state: every deciding or unscheduled pulse, every ineligible initial skip view, and every re-read after a disposition, including on an initially eligible skip; through P5. |
| held valuation | `context_k`, `pos`, `lifetime`, `terminal_event`, `lifetime_fact_id`, `mark`, `reference`, `source_ts`, `mark_age`, `mark_source`, `priced`, `permissible`, `frozen` | plain vectors in this order, one entry per instrument with a nonzero position after cash posting and its quantity check, in context order; `context_k` exactly `which(position[context_pos] != 0)` and `pos` exactly `context_pos[context_k]`, nonmissing, within the context and the run axis; codes, text and flags never NA; `priced` exactly when the mark is finite; a missing mark keeps its age, source and reference; non-negative mark age; marks finite where present; no membership, status or restriction field | P1 through `ledgr_carrier_held_valuation()`, on a run valued from the valuation state: the initial eligible skip view; replaced by a full view after any successful disposition; otherwise through P5 |
| execution view | `member`, `restricted`, `reason_offset`, `reason_count`, `reason_code` | contiguous code segments; restricted exactly when a segment is non-empty | P3 through `ledgr_carrier_execution_view()` on a run valued from the valuation state, else a constant unrestricted view; P3 |
| plan | `expected_final_cash`, `economic_event_kinds`, `fill`, `rejection` | distinct kind codes; `FILL` declared exactly when the plan has fills; an empty plan declares no kind; one row per actionable ordinal; `expected_final_cash` is the affordability scan's cash, which an accepted sale's infinite proceeds may carry to Inf; the acceptance mask and priority permutation stay private to `ledgr_plan_affordability()` | P3; P5 |
| fill | `k`, `pos`, `side`, `qty`, `price`, `fee`, `cash_delta`, `position_delta`, `exec_ts`, `position_before`, `planned_position_after`, `info_offset`, `info_count`, `info_code` | `pos = context_pos[k]`, distinct, in decision order; side +1 or -1; positive quantity and price; `position_delta = side * qty`; `planned_position_after` is diagnostic only; `fee` and `cash_delta` admit infinities and arithmetic NaN (NaN cash only with a non-finite fee), which accounting refuses as before, but never NA | P3; P5 |
| rejection | `k`, `pos`, `emit`, `primary`, `reason_offset`, `reason_count`, `reason_code`, `resolved_price`, `exec_ts`, `position` | `emit` 1 (early) before 2 (affordability), each in decision order; at least one reason, `primary` the first; resolved price NA exactly for early rows; epoch NA exactly for `final_pulse_no_execution`; finite position | P3; P4 |
| lot input | `operation` (1 fill, 3 opening, 4 disposition), `pos`, `side`, `qty`, `price`, `fee`, `position_before`, `realized_model_pnl` | distinct positions in one call; an opening has side 0, a signed non-zero quantity and a finite basis of either sign; a fill has side +1 or -1, positive quantity and price and a finite non-negative fee; a disposition has a non-negative price, zero fee and an optional replay witness | E, P1, P4 and the replay preparer; one kernel call |
| applied row | `position_before`, `position_after`, `close_qty`, `open_qty`, `realized_close`, `realized_delta`, `event_realized`, `event_cost_basis` | finite, and a non-finite value refuses in production (LR-22); actual positions from lots; an opening closes and opens nothing and takes no Kahan step; the close/open split against the lots before and after is checked in debug only | the lot kernel; the calling boundary |
| fill record | `pulse`, `k`, `pos`, `side`, `qty`, `price`, `fee`, `cash_delta`, `position_delta`, `exec_ts`, `position_before`, `planned_position_after`, `clean`, `info`, `infos`, `target`, `strategy_target`, `close_qty`, `open_qty`, `realized_close`, `net_after`, `evseq` | one row per accepted fill, in pulse and event order, written by index and grown by doubling; P3's effects carried unchanged; `close_qty`, `open_qty` and `realized_close` are the applied rows' leg columns and `net_after` the installed book net; a pulse's rows are committed at its P5 and published once, at the terminal transfer | P4; run, through the terminal transfer |
| diagnostic records | one header per pulse; typed sizing, decision-residual, rejection and mark (valuation, risk, stop) rows | pulse order; only exceptions to the certified clean forms; each pulse's logical diagnostic sequence follows from its counts; persisted defaults and missingness are unchanged; `run_id`, `diagnostic_seq` and `ts_utc` are added at expansion | P1, P2, P3, the scheduled skip, P4 and the stops; run, through the terminal transfer |
| publication | `status`, `next_event_seq` and the ordered typed `ledger_events` columns: common identity/execution, `cash_delta`, `position_delta`, `source`, `source_fact_id`, corporate-cash evidence and disposition evidence | `WROTE` exactly when the block has rows, else `NO_OP`; contiguous sequences; IDs formatted once per block from run and sequence; existing tokens; `position_delta` the signed quantity; non-applicable evidence is typed missing; no accounting JSON or metadata list | `ledgr_fill_event_payload()` at the terminal transfer, from the fill record, at most 65,536 rows per block; the handler retains it |
| leg | `event_seq`, `instrument_id`, `side`, `action`, `ts_utc`, `qty`, `price`, `fee`, `realized_pnl` | event order with CLOSE before OPEN, once each; the canonical fee split (`ledgr_fill_leg_fees()`); an OPEN leg realizes 0 | `ledgr_fill_leg_block()` at the terminal transfer, from the fill record; the memory sink retains it |
| equity | `ts`, `cash`, `positions_value`, `realized_pnl`, `cost_basis`, `n` | rows preallocated to the pulse count, at most one per pulse; only the first `n` are valid, in strictly increasing time; values as valued | P1; E hands its used prefix |

On every eligible initial scheduled-skip view, debug compares the full-path and held-path ordered context, mapping, complete held mask, every held-record field and reader projections, including error outcomes, exactly as specified in the [held-valuation amendment, Section 2.5](rfc/rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment.md#2-what-the-amendment-binds); it preserves production effects and instrumentation and consumes the held representation after successful comparison.

- The fold samples no stage clocks. It records the loop total `t_loop` and
  `telemetry_samples = 0`; compact `run_telemetry` is unchanged (LR-27).
  Every execution clock uses the same carrier schemas and the same
  conditional production rules above.
- One typed lot implementation serves every consumer: the fold (also when a
  sweep selects `compiled_accounting_model = "spot_fifo"`, LR-25), replay,
  the chunked fills reader, opening initialisation, walk-forward carry and
  as-of state, terminal dispositions and recovery and the handler's
  accounting fact. No fold calls the compiled spot-FIFO batch. Its operations are
  opening, fill and disposition (`ledgr_lot_opening()`, `ledgr_lot_fill()`,
  `ledgr_lot_disposition()`). Within one call FIFO consumption is sequential
  per instrument and vectorized across the call's distinct instruments; the
  total cost basis and the Kahan-compensated realized P&L follow one scalar
  scan in event order. The kernel computes no cash: cash is a separate
  ordered scan of already computed effects, and replay adds each published
  effect exactly once. When several corporate-action cash credits post
  at one pulse, P1 starts from incoming cash and adds each published
  `cash_delta` separately in `event_seq` order, just as replay does.
  Replay applies consecutive conflict-free blocks
  without reordering. Each ordered scan (the
  cash scan, the affordability scan and the kernel's event-order cost-basis
  total) adds one already computed value at a time in double precision, in
  its stated order; an extended-precision accumulation such as R's `cumsum()`
  is not an equivalent booking and can differ in the last bits. This does not
  replace the Kahan-compensated realized P&L step, and the reconciliation
  row's `cash_before` is derived from the recorded cash rather than scanned
  (LR-04).
- Instruments are positions on the run axis. ID-to-position conversion
  happens only at named boundaries: the opening import
  (`ledgr_carrier_import_state()`, `ledgr_lot_book_from_opening()`), the
  replay preparer, the P2 input and return (`ledgr_carrier_p2_input()`,
  `ledgr_validate_strategy_targets()`), the publication input at the
  terminal transfer (one instrument ID per fill row), the fold's returned
  state (positions named by instrument) and the walk-forward carry.
  Transitional adapters name their removers:
  `ledgr_carrier_provider_view()`, `ledgr_carrier_held_valuation()` and
  `ledgr_carrier_execution_view()` (WS4b), and `ledgr_carrier_settlement_state()` and
  `ledgr_carrier_settlement_install()` (WS8).
- The fold owns its state and its run-long records through the terminal
  transfer, the handler owns event and leg retention, and the diagnostic
  writer owns bounded chunks. Mutable records have one owner and are written
  by index; retained context views and returned values are copied or never
  written again. The lot
  kernel copies on modify and writes no book column by reference.
  Candidates and workers never share a book.
- When a carried opening supplies FIFO lots, the lots must name exactly
  the instruments with nonzero opening positions. Each position must
  equal the sum of its lots computed left to right in FIFO order.
  Configuration validation rejects even a last-bit mismatch with
  `ledgr_invalid_config` before any store write (Cut 46, LDG-3339,
  [continuous carry](#contract-execution-walk-forward-folds)). Without
  supplied lots, each nonzero opening position with a usable cost basis
  forms one opening lot.
- Fold entry validates the imported lot book and keeps the supplied
  positions. It does not recompute positions or repeat the configuration
  check (Cut 5 amendment of 2026-10-30, synthesis F4.01). A fill or
  disposition takes each affected position from the book.
- At construction, the cached net and cost basis must
  equal the left-to-right FIFO reductions of the opening lots. Subsequent
  [fills and dispositions](#contract-execution-fills-and-lots) maintain
  the exact FIFO net (Cut 44, LDG-3353). Cost basis updates can still
  accumulate rounding over the history. For a book reached by transitions,
  the validator checks that a flat instrument's net is exactly zero
  without repeating the full reductions. Production refuses non-finite
  applied values. Debug mode also checks the split and slack of each
  applied row (workstream 12 close review F3, accepted residual, LR-22).

<a id="contract-execution-window-start"></a>
### Scoring And Feature Start

- **Scoring start (Cut 9).** Every entry point evaluates the strategy, fills,
  writes equity and contributes metric input only from its scoring start: the
  experiment's opening date for `ledgr_run()`, `ledgr_sweep()`,
  `ledgr_promote()` and `ledgr_precompute_features()` (the snapshot start when
  the opening is undated or dated earlier; a run records that clamped start as
  its config start, Cut 12 LDG-3004), and the window start for walk-forward
  training and test windows. A distinct
  `execution_start_utc` refuses with `ledgr_unsupported_execution_start`; a
  scoring range with fewer than two pulses refuses with
  `ledgr_run_window_too_short` in runs and sweeps alike. A sweep's
  `scoring_range` names the first and last pulse it scored, in memory and
  after reopening, regardless of which return rows were retained. Its two
  endpoints are stored on the saved sweep, not inferred from retained rows.
- **History start (Cut 16, LDG-3064; Cut 6, LDG-3172).** History has one start,
  the data start: the first pulse of the experiment's prepared substrate.
  Every run, sweep, promotion, run or sweep window, walk-forward
  training and test window, explicit precompute and experiment-derived pulse
  inspection reads feature, mark and entitlement history from it through one
  shared causal preparation; the scoring start bounds decisions, fills, equity
  and metric input only. A window, stored fold row, precomputed payload or
  condition carries no second history start: `hydration_start_utc`,
  `ledgr_unsupported_hydration_start`, `ledgr_precomputed_hydration_mismatch`
  and the payload `warmup_range` no longer exist. An availability payload
  records its causal axis (data start, first calculated session, cutoff and
  session stamps) and a sweep or sweep window reuses it only when that axis,
  the cutoff, the history policy, the snapshot and every candidate's feature
  identity match exactly; otherwise it refuses before any candidate runs with
  `ledgr_precomputed_range_mismatch` (cutoff or calculation start),
  `ledgr_precomputed_history_mismatch` (policy or axis),
  `ledgr_precomputed_snapshot_mismatch` or
  `ledgr_precomputed_feature_mismatch`. A payload also records its substrate
  clock kind and never serves a different clock kind. When no candidate trades in a
  walk-forward training window, volatility-based selection metrics have no
  finite value and that fold has no selection; see No selection.

<a id="contract-execution-walk-forward-folds"></a>
### Walk-Forward Fold Lifecycle
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Fold-aligned test runs (Cut 68, LDG-3455). The shared session reader
  requires recorded `fold_seq` values to form a contiguous prefix starting
  at one, including an empty prefix. It refuses a non-prefix with
  `ledgr_walk_forward_evidence_invalid` before returning or extracting
  evidence. The returned `test_runs` is a plain list of length `nrow(folds)`
  with names identical to `as.character(folds$fold_seq)`, including
  `character(0)` names for an empty prefix. Each exposed slot contains its
  own fold's backtest handle live or run ID when reopened. `NULL` means the
  recorded fold exposes no test in this list. After failed scoring a failed
  fold may have a committed run. After failed invocation it may have only
  an intended ID. Use the fold's `test_run_id` and the verified run readers
  to establish what is available. Check name membership before character
  lookup, since an unknown name also returns `NULL`. Numeric alignment
  applies to the originally returned list and `length()` counts recorded
  folds. Iterate over available tests with `Filter(Negate(is.null),
  wf$test_runs)` and close the live backtest handles you own.
- Before open, by-ID inspection or extraction, every recorded test requires
  a single test evaluation, the selected train evaluation and a linked run
  with the same two parameter fingerprints. This includes failed scoring
  after execution. A recorded selection time on a failed fold means
  the test returned. DONE and PARTIAL selections require all three even
  when scores were removed or the selection time is damaged. Check
  evaluation and fold status, role, time and run completion for agreement
  independently of metrics. Refuse inconsistent links with
  `ledgr_walk_forward_evidence_invalid`. Failed invocations may have only
  training scores and an intended run ID. Never extract a failed fold.
- A scored metric ineligible for scalar selection refuses with
  `ledgr_walk_forward_metric_class_invalid`. The message lists the eligible
  metric names.
- Candidate comparison (Cut 58, LDG-3430). Live and reopened results carry
  `candidate_comparison`, a `ledgr_candidate_comparison` tibble projected
  from the fold, evaluation and score rows the result already holds, after
  the strict-read checks, with no further read and no grid payload. It has
  one row per recorded training evaluation per fold at the session's
  selection metric, ordered by fold and candidate key; without a recorded
  criterion every row stays, with missing scores in state
  `missing_criterion`. Train joins test within the fold by the fold's
  selected training key, never by label, grid position or another window's
  key. Only the selected row carries test values and `test_run_id`.
  `source_fold_seq` names the training fold behind a selection, for a
  previous selection the latest earlier one, whose `selection_score` is
  missing with state `previous`. Each score has a state from its status,
  completion evidence, recorded scoring error and value: `observed` (zero
  included), `undefined`, `incomplete`, `withheld` (annualized return,
  annualized volatility and Sharpe ratio on explicitly incomplete
  performance in either window), `failed` (a failed evaluation, or a missing value whose
  evaluation recorded a scoring error, whatever its status; never
  `withheld`), `missing_score`, `no_test`, `missing_criterion` or `unknown`
  where the evidence cannot separate them. Every row carries its criterion, fold
  bounds, opening policy, `fold_status` and both roles' valuation flags, so
  a filtered or truncated view keeps them. The print states criterion,
  bounds (UTC instants unless every fold bound is day-aligned), opening
  policy, tie rule and return base, counts every row it receives before
  display truncation, and compounds no window returns. When a done
  evaluation among those rows froze a holding or used an assumed terminal
  outcome, it states the per-role counts in the walk-forward print's
  wording within its first 20 lines at 80 columns. The walk-forward
  result print names `x$candidate_comparison` below its fold table, as
  the route to every candidate of a fold, reused selections included.
- No selection (Cut 10, LDG-2974). `ledgr_walk_forward(no_selection = )`
  decides what a fold does when no training candidate has a finite, `DONE`
  selection metric. Under the default `"previous"` the fold runs its test
  window with the strategy and feature records last selected in training.
  Both admitted fingerprints must match one current candidate. No match
  fails the fold. More than one match is an internal error. The test uses
  this fold's calendar and test seed. For a previous selection,
  its `selected_candidate_key` is this fold's train key for those parameters,
  and its train selection metric is reported as `NA` in degradation, selected
  rows and candidate provenance while the stored train score row is unchanged.
  Before any training window has selected, the fold runs no test window,
  carries the opening it received and is `DONE`. A previous fold follows the
  train-fold status rules (`DONE`, `PARTIAL` on an `INCOMPLETE` test run,
  `FAILED` on a failed test run). `"fail"` keeps the session-ending
  `ledgr_walk_forward_no_selection`. Every fold row records `selection_source`
  (`train`, `previous`, `none`, or `NULL` for a failed fold without a
  selection; current experiment-store schema). None folds are omitted from
  selected rows and refuse candidate extraction; a previous fold's candidate
  provenance names its source and source fold. The policy is required
  in the typed session header. The printed session counts folds by source.
  Both live and reopened results name `selection_metric`, with
  `NA_character_` for an absent criterion.
- Contiguous carry (Cut 11, LDG-2979; maintainer Type 2 decision 2026-10-09).
  Under `opening_state_policy = "carry_test_state"`, consecutive test windows
  must be chronologically ordered and contiguous: each test window starts
  strictly after the previous one ends, and no pulse lies strictly between
  them. `ledgr_walk_forward()` checks this before any training sweep or store
  write. A window that does not start after the previous one ends (overlap or
  reverse order) would open from state the previous window reached later in
  time and refuses with `ledgr_walk_forward_overlapping_carry`; a pulse
  between windows would be carried across unvalued and refuses with
  `ledgr_walk_forward_gapped_carry`. Both also carry
  `ledgr_walk_forward_invalid_fold_window`, and each message names the first
  offending pair and both remedies: contiguous folds (`step` equal to
  `test_window`) or `"flat_test_state"`. The pulses are the open-session
  closes of an availability-aware experiment, otherwise the universe's bar
  timestamps. Single folds and contiguous fold lists are unchanged.
  `"flat_test_state"` accepts gapped, overlapping and reverse-ordered fold
  lists, because no state crosses fold boundaries. Reconstructing carried
  state at an overlapping window's start is not supported.
- Continuous carry (Cut 16, LDG-3064). In an availability-aware session
  under `"carry_test_state"`, the test windows are one economic chain. Every
  test window except the last executes its final decision in the same run at
  the following session's open, preserving the decision-to-fill join; the run
  records that instant as its final execution and its completion may report
  it as the last execution. The next window opens from the resulting cash and
  positions, its FIFO lots (one opening row per lot), every corporate-action
  row the previous window bound but one run would settle later (cash
  entitlements, dispositions and quantity effects, with the bound quantity),
  and the holdings frozen at the previous window's last pulse. A carried
  opening that supplies FIFO lots must name exactly its nonzero opening
  positions in those lots, and each position must equal its FIFO-order lot
  net exactly; otherwise configuration validation refuses with
  `ledgr_invalid_config` before any store write (Cut 46, LDG-3339). The carried
  rows come from the previous window's own settlement plan, rebuilt from its
  ledger over its pulses and the next window's first pulse; in the next
  window a passed posting or effective clock counts as reached on its first
  pulse and the knowledge clock is resolved as in one run, so each row
  becomes due on the pulse one run uses. Feature, mark and entitlement history come from the shared
  data-start preparation and are never window-local. Strategy state does not
  cross a window. The concatenated test runs equal one public run whose
  strategy switches parameters at the same decision pulses on fills,
  corporate-action postings, marks, equity and decision diagnostics; each run
  reports realized profit and loss from its own opening lots. The last window,
  `"flat_test_state"` windows and standalone runs keep the terminal rule: the
  final decision is recorded as `final_pulse_no_execution` and nothing
  crosses.
- Calendar-month folds (Cut 16, LDG-3064). `ledgr_folds_rolling()` and
  `ledgr_folds_anchored()` derive every boundary from the original anchor plus
  whole multiples of the train, test and step periods. Months and years apply
  to the anchor's civil date and clamp to the last day of the result month;
  fixed durations are then added exactly. No boundary is derived from a
  preceding clamped boundary, so a monthly chain anchored on 2019-12-31 has
  neither day drift nor a pulse gap.
- Test-run restart. Look up the selected run ID once. Open a `DONE` or
  `INCOMPLETE` test as recorded for rescoring. A lookup or open error
  propagates unchanged, without executing a replacement test or publishing
  a session. Equal content under a different local snapshot ID still raises
  `ledgr_run_not_found`. A scored incomplete test retains its achieved
  evidence and ends the session `PARTIAL`.
  Missing or restartable tests, including a test left `FAILED` after
  interruption, use the ordinary run path with the same window, parameters
  and seed. Retrying an interrupted session with the same arguments produces
  the uninterrupted folds, selections and results. A changed configuration
  still raises `ledgr_run_hash_mismatch`. A fresh test execution failure
  publishes a `FAILED` fold with its training evidence.
- Sealed-date boundaries (Cut 11, LDG-2991). Window and precompute boundaries
  are checked against the sealed snapshot range by calendar date (UTC). A
  start on the first sealed date before its first bar resolves to that bar's
  timestamp, and an end on the last sealed date after its last bar resolves
  to that bar's timestamp; boundaries already inside the range are kept as
  given, so fold identity and in-range windows are unchanged. A boundary on
  a date outside the range refuses (`ledgr_walk_forward_invalid_fold_window`
  for windows, `ledgr_invalid_precompute_range` for precompute) with a
  message naming the requested window and the sealed first and last dates.

<a id="contract-execution-event-staging"></a>
### Event Staging And Parallel Sweeps

- ledgr has one write path (LR-12, LR-20). During the pulse loop the fold
  writes no store and no handler buffer. P4 writes each accepted fill's
  compact owned row, with P3's carried cash and position effects and its leg
  columns, into the run-long fill record; a pulse's fills are committed at
  its P5. P1's corporate-action and disposition rows are accepted at their
  pulse through an in-memory capture, which advances the carried event
  sequence and time boundary before the settlement state is installed.
- After the loop, at a normal end, an `INCOMPLETE` stop or `max_pulses`,
  the committed records are transferred exactly once, in event-sequence
  order and in batches of at most 65,536 rows: fill rows as typed
  publication blocks through the handler's `write_fill_events()`
  (`ledgr_fill_event_payload()`: event IDs formatted once per block,
  contiguous sequences, the carried effects), each with its event-order legs
  (`ledgr_fill_leg_block()`) on the memory sink, and the accepted P1 rows
  through `append_event_rows()`. The durable sink appends each batch to the
  store inside the fold's one transaction; a batch is neither a pulse
  publication nor a transaction commit, and one pulse's fills may span
  batches, but only committed pulses are transferred. The transfer computes no economic
  value, and publication stages no per-fill, per-leg or accounting-metadata
  list. There is no execution mode, live per-fill insert or checkpoint
  flush.
- The run's fill-event limit is `max(1, pulses x instruments)`, counted
  cumulatively over fill events only. P5 checks it before committing the
  pulse's fills and refuses with `ledgr_event_buffer_capacity_exceeded`;
  the terminal transfer neither enforces it nor resets the count. On a
  memory sink a run that can post corporate-action or terminal rows also
  counts those accepted rows, with the sink's entry events, against the
  sink's room (LR-19).
- Parallel sweep is candidate-level dispatch over the same fold core. Workers
  return compact candidate result rows to the orchestrator; they must not write
  candidate ledgers, equity curves, feature panels, run telemetry, or promotion
  artifacts. The orchestrator owns row ordering, warning/error association,
  result binding, and any durable writes.
- Workers load the parent's installed namespace or its explicitly loaded
  source build. Their package path and code must match before the first
  candidate; the working directory is never a selector. A bootstrap mismatch
  refuses with `ledgr_parallel_worker_build_mismatch` and stops the workers.
- Parallel sweep interruption is discard-all. If a worker-backed
  sweep is interrupted before all candidate results return, ledgr must stop the
  worker backend where possible and throw a structured
  `ledgr_parallel_sweep_interrupted` error. It must not return a partial sweep
  table or partially promotable candidate result; partial-result recovery
  requires a future explicit contract.
- Availability-aware local sweeps stage the immutable causal-history input
  once on each persistent daemon. Candidate tasks carry an owner-scoped
  descriptor key for the staged substrate plus candidate-varying fields. A
  missing or different descriptor refuses with `ledgr_staged_history_mismatch`
  before strategy invocation, fills or result writes. Daemons rebuild only
  consumer-local pulse text and cursors. One and two local workers are the
  measured history envelope;
  larger counts remain runnable but are labelled unmeasured. Worker count and
  resource settings never enter experiment, candidate or run identity.
- An implicit feature sweep and experiment-derived pulse inspection project
  the prepared feature matrices directly. Only explicit
  `ledgr_precompute_features()` materializes the per-instrument payload as
  returned data. Before staging its implicit preparation for two or more
  workers, the sweep runs one garbage collection to release temporary objects;
  sequential sweeps and pulse inspection do not collect (Cut 16 decisions
  25 and 26, Cut 31 LDG-3312).

<a id="contract-execution-snapshot-trust"></a>
### Snapshot Trust Boundary

- Production entry into the fold core must be guarded by the Snapshot Contract
  trust boundary. Production run and sweep setup must enforce the accepted
  sealed-snapshot guard before fold construction. Committed runs ensure a
  current-process verified entry for the snapshot; a miss recomputes the
  complete current-rule root and compares it with the stored root. Sweep and
  walk-forward evaluation ensure once at their first content-dependent outer
  read, before candidate or fold execution; inner guards reuse that entry.
  Compact candidate provenance still carries the stored root. Primitive fold
  hot paths may then rely on trusted normalized snapshot inputs.

<a id="contract-execution-accounting-events"></a>
### Cost Resolution And Accounting Events

Within each due stage and pulse, apply the [economic posting order](#economic-posting-order).

Accepted change pending: [OMS order lifecycle](decisions.md#oms-order-lifecycle).

- Cost resolution belongs inside the fold before any output handler sees
  events. Output handlers must not resolve, reinterpret, or rewrite fill
  prices, fees, cash deltas, or cost metadata. A fill row's cash and
  position deltas come only from the one publication computation,
  `ledgr_fill_publication_deltas()`, which P3 applies once per pulse to the
  resolved sides, quantities, prices and fees of its typed fill rows; the
  fill record carries them unchanged, and every handler and sink publishes
  those carried effects and computes none. A resolved fee is split across
  the fill's close and open legs only by `ledgr_fill_leg_fees()`, in the
  fold's leg group and in the stored fills reader alike. These are row
  projections of the resolved fill, not a second economic computation. A
  sweep that selects `compiled_accounting_model = "spot_fifo"` uses the same
  path (LR-25).
- A pulse plan declares every economic-event kind it carries, as codes of
  the closed kind dictionary (`FILL`, `CASHFLOW`, `DISPOSITION`); `FILL` is
  declared exactly when the plan has fills, and an empty plan declares none.
  The planner declares its kinds from that rule alone, so every kind a plan
  declares is handled; the plan-kind check (`ledgr_fold_plan_event_kinds()`,
  and under `spot_fifo` the selector's FILL-only check of those kinds) runs
  only in the internal debug mode (LR-29). Under `spot_fifo` the
  corporate-action plan's kinds are refused at fold entry in production
  (`ledgr_compiled_spot_fifo_unavailable` for any kind other than `FILL`).
- A terminal outcome, modeled or evidenced, posts one `DISPOSITION` event at
  the effective pulse before the strategy decision. It is not a fill and uses
  no fill timing or cost model. The event, its lot close, its cash change and
  its policy summary commit together: an error raised before the append
  leaves none of them. The event's quantity and price equal those recorded in
  its common typed `qty` and `price` columns. Typed source and evidence columns
  name the source (`corporate_action_disposition` or
  `lifetime_terminal_disposition`), source fact, terminal event, matched label,
  choice, basis (`label`, `default`, `frozen_fallback` or `evidence`), policy
  identity, haircut fraction, mark provenance, cash delta and realized model
  P&L. Stored rows are validated on read before replay; ledgr producers are
  asserted only in debug under R4. Accounting events have no JSON evidence
  envelope or compatibility decoder.
- `ledger_events` is one ordered wide typed table. Every producer publishes the
  common columns, finite `cash_delta` and `position_delta`, a bound source when
  the event kind requires one, and only the evidence columns permitted for
  that kind. ledgr's own producers (P1 rows, openings and fills) append
  without the generic accounting validator in production; it runs in the
  internal debug mode without advancing the carried boundary on failure, and
  every stored-ledger read validates its rows with their carried sequence
  and time boundary (LR-15). Durable and memory sinks carry the same columns;
  public ledger reads are `SELECT *` in event-sequence order. Resume
  deduplication uses the typed `(source, source_fact_id)` pair and never
  derives accounting state by parsing persisted payloads.
- A fill row whose cash or position delta is not finite (an overflowing
  sale's proceeds, for example) refuses at its pulse's P4 publication
  boundary, on run and sweep alike, with `ledgr_invalid_accounting_event`
  (secondary class `ledgr_invalid_ledger_meta`) and the message "Accounting
  event metadata must provide finite cash_delta and position_delta values."
  When the pulse's lot calculation fails at fill row j, the rows before j are
  checked first, and a non-finite delta among them refuses before j's lot
  refusal; j's own lot refusal comes before any publication check on row j.
  This one refusal stays in production although the generic producer
  accounting check does not (LR-26, narrowing LR-15).
- A P1 row (a corporate-action posting) whose cash or position delta is not
  finite (a dividend whose cash overflows, for example) refuses when P1
  accepts it, in its pulse's valuation stage, on run and sweep alike, with
  the same classes and message as a fill row. This refusal also stays in
  production, so the refusal and its stage do not depend on the internal
  debug mode (LR-31, narrowing LR-15; v0.2.3 Cut 28 `amendment_ws49b`).

<a id="contract-execution-compiled-accounting"></a>
### Compiled Accounting Dispatch

- Compiled accounting dispatch is closed by accounting model. The
  only scoped public opt-in model is
  `compiled_accounting_model = "spot_fifo"` for memory-backed sweep execution;
  `NULL` means the canonical R fold path and remains the default. Unsupported
  accounting-model values must fail closed with a named
  unsupported-accounting-model error before compiled work runs. Committed
  durable `ledgr_run()` execution on a fixed basket fails closed for
  `"spot_fifo"` with `ledgr_compiled_spot_fifo_unavailable`. Declared-session
  execution refuses `"spot_fifo"` at preparation with
  `ledgr_compiled_availability_unsupported`.
- A sweep that selects `"spot_fifo"` keeps the selector's two admission
  checks at fold entry (`ledgr_require_compiled_spot_fifo_dispatch()`,
  `ledgr_require_compiled_spot_fifo_event_kinds()`), which refuse as before,
  and then accounts with the one R lot kernel: it produces the canonical
  tables and selects no compiled code, so it neither reproduces the earlier
  compiled arm's state-before-append order nor its speed (LR-25). The
  compiled C++ batch is not a derivatives, margin, options, or general
  instrument accounting engine.
  The `ledgr.internal.compiled_accounting_model` option is an internal legacy
  hook and must not influence public `compiled_accounting_model = NULL`
  execution.

<a id="contract-execution-decision-and-fill-contexts"></a>
### Decision And Fill Contexts

- Strategy contexts carry decision-time information only. Future cost/fill
  contexts may carry execution-bar data for pricing, but those objects must
  remain separate so next-bar execution data cannot leak into strategy
  decisions.
- Fill timing and cost application are separate execution-contract layers.
  The public timing surface exposes `timing_model = ledgr_timing_next_open()`
  and requires an
  explicit classed `cost_model`, such as `ledgr_cost_zero()` when the caller
  wants zero transaction costs.
- Public experiment construction requires an explicit `opening` and explicit
  `cost_model`. `ledgr_opening(cash = 0, positions = ..., cost_basis = ...)`
  is valid when `positions` contains a non-zero holding; omitted capital is not
  an investor default. Extracted, resumed and carried books propagate their
  evidenced opening rather than asking again.

<a id="contract-execution-cost-model"></a>
### Cost-Model Identity And Arithmetic

- Cost-model identity is part of execution identity. `cost_plan` is the
  typed cost plan. `cost_model_hash` binds its `ledgr.cost` envelope. Sweep persistence and walk-forward candidate/session identity
  consume these fields. Cost-grid sweep composition remains separate future
  work.
- Cost resolution applies price transforms first. Notional fees use the
  spread-adjusted execution price. The booked
  `fill_price` is the stored next open when no step transforms the price, and
  the final transformed price otherwise; nothing rounds it, to a tick or to a
  number of decimals, and no cash amount is rounded. Fill price, fee, cash
  delta and event metadata retain those distinct, deterministic values
  (Cut 44 LDG-3347).

<a id="contract-execution-target-risk"></a>
### Target-Risk Transformation

Accepted change pending: [OMS order lifecycle](decisions.md#oms-order-lifecycle).

- Target risk is a target-vector transformation layer. Strategies still return
  full named numeric target quantities. The fold applies the normalized
  `risk_chain` after strategy target validation and before fill timing, cost
  resolution, and event emission. The public surface exposes only classed ledgr risk
  objects: `ledgr_risk_none()`, `ledgr_risk_chain()`,
  `ledgr_risk_long_only()`, and `ledgr_risk_max_weight()`. Arbitrary
  user-supplied risk callbacks are not part of the public contract.
- Target-risk identity is part of execution identity. `risk_plan` is the
  typed risk plan. `risk_chain_hash` binds its `ledgr.risk` envelope. Omitted `risk_chain`, `risk_chain = NULL`, and
  `risk_chain = ledgr_risk_none()` normalize to the same no-op risk plan for
  new configs. Parameterized risk arguments use `ledgr_param()` and resolve
  through ordinary candidate params; there is no separate risk-parameter grid.
  A parameter whose value is itself an unresolved `ledgr_param()` reference,
  and a compiled step that still carries one, refuse at setup before any
  pulse with `ledgr_invalid_risk_plan`; a sweep candidate with such a value
  fails at setup.
- Target risk does not implement affordability enforcement, cash-floor checks,
  silent buy scaling, portfolio optimization, margin, shorting or borrow
  policy, liquidity/capacity modeling, OMS lifecycle behavior, broker-grade
  risk controls, cost estimation, or automatic candidate selection. Those
  remain separate future layers or RFC topics.
- Risk-enabled sweep rows expose `risk_chain_hash`, and row-level provenance
  carries `risk_plan`. Saved sweep schema 10 checks the parent's native
  ordered plan against its hash and the independent risk hash on every
  saved candidate. Any other saved-sweep
  schema value refuses with `ledgr_sweep_schema_incompatible`.
  Promotion must preserve the selected candidate's risk identity and re-execute
  through `ledgr_run()`; retained return rows are not replayed as committed
  evidence.

<a id="contract-execution-identity"></a>
### Execution And Feature Identity

Accepted change pending:
[objective-filtered walk-forward identity](decisions.md#objective-filtered-walk-forward-identity) and [inspection and reporting](decisions.md#inspection-reporting-api).

- Use the [effective strategy digest](#contract-strategy-provenance) for
  execution identity. The definition hash alone cannot distinguish signal
  quantities or direct requirements. Keep the schedule separate. The digest
  does not enter the pulse or walk-forward candidate draw coordinates.
- Walk-forward evidence adds two identity layers over existing run and sweep
  identity. `candidate_key` identifies one fold/window/candidate evaluation and
  includes strategy, feature, alias, metric-context, cost, risk, seed, fold, and
  window-role inputs. `session_id` identifies the walk-forward session envelope
  and includes snapshot, experiment, grid, fold-list, selection-rule,
  metric-context, cost, risk, seed, and opening-state policy identity, plus
  the no-selection policy when it is not `"fail"`. A `"fail"` policy is
  omitted from the identity payload; every other no-selection policy is
  included.
  Locator attributes on `ledgr_walk_forward_results` objects (`db_path`,
  `snapshot_id`, and `snapshot_hash`) are recovery and resolve-at-call
  verification metadata. They are not identity bytes and must not enter
  `config_hash`, `candidate_key`, or `session_id`.
- A caller-supplied snapshot override for a walk-forward candidate must match
  both the recorded `snapshot_id` and `snapshot_hash`; `db_path` may differ.
  A mismatch refuses with `ledgr_walk_forward_snapshot_override_mismatch`
  before promotion or execution.
- Rule 9 uses the guarded XDR v2 body for experiment identity. Each
  envelope contains its domain, integer version and typed payload in
  that order. Order ledgr maps by UTF-8 bytes and keep sequences and
  explicit absence. Keep user ordering inside the constructed parameter
  fingerprints. The execution domain uses 9, strategy and component 2,
  feature engine 4, active feature 3, staged history and return panel 2.
  Remaining new domains use 1. Snapshot rule 6 leaves draw rules unchanged.
  Candidate v5 and session v4 carry their schema in their payloads.
  Verify session identity from the header, including the recorded package
  version, seed, policy and grid hash, on open and before replacement.
  Exact training ties still select the lowest candidate key. Only such
  a tie can change the selected pair across key versions at fixed scores.
  Carried state and later fallback selections can follow that change.
- Config and feature identity fields must keep their layers distinct.
  `config_hash` identifies the logical execution config after removing
  store-local and run-local fields such as DuckDB paths, `run_id`, and
  declaration-order diagnostics. Every run records `identity_rule_version`.
  Under identity rule 9 the config carries the sealed
  `data.snapshot_hash` and `config_hash` drops the store-local
  `data.snapshot_id`, so identical content sealed under two snapshot IDs gives
  equal identity and different content under one reused ID does not; the
  walk-forward `experiment_hash` and `session_id` follow, and each session
  records the rule in its typed metadata. Rule 9 binds the typed parameters
  of each role and indicator through the [native rules](#contract-native-parameter-identity).
  It preserves rule 7, which carries rule 6's execution fields and
  means exact-price execution (see
  [the cost-model rules](#contract-execution-cost-model)): for the same
  snapshot, cost plan and sizing, a rule-7 identity is not a rule-6 identity.
  The bump changes the identities that derive from the config: `config_hash`,
  the walk-forward `experiment_hash` and `session_id`. The walk-forward
  `candidate_key` and an ordinary sweep's candidate reproduction key have no
  identity-rule input and, with their other inputs fixed, do not change from
  the bump alone; a walk-forward candidate's reproduction key does, because
  its source sweep is the `session_id`. Exact-price execution is told apart
  by the config-derived identity, by the session where there is one, and by
  the current-only store and saved-sweep gates; a saved sweep also records
  `identity_rule_version` on its parent row (Cut 44 LDG-3347). Rule 6 retained rule 4's removal of the
  feature-retention switch and deterministic direct captures of indicator
  functions and rule 5's binding of the causal-history policy, axis, cutoff
  and treatment rule versions. It removed the execution-mode and checkpoint
  fields (`engine.execution_mode`, `engine.checkpoint_every`, and an
  execution-mode or checkpoint key in `engine.control`) from the config, and
  the execution mode from the walk-forward experiment payload, so
  `config_hash`, the walk-forward `experiment_hash` and `session_id`, and
  identities derived from them changed; snapshot, feature, cost, risk and
  policy identities were unchanged (LR-12,
  LR-20), and rules 7 and 8 keep all of that. A config that still carries a retired `engine` field refuses with
  `ledgr_invalid_config`, and a retired key in `engine.control` with
  `ledgr_retired_control`; neither is dropped silently. Declared and assumed
  price bases remain distinct; worker and resource controls are excluded.
  Every config and session carries identity rule 9 as the exact integer
  `9L`; a missing, differently typed or different rule is refused rather
  than coerced, inferred or migrated.
  `feature_set_hash` identifies resolved
  concrete feature definitions by feature fingerprints. `feature_params_hash`
  identifies effective feature parameter values. `alias_map_hash`
  identifies alias declarations and must not change solely because a
  parameterized feature declaration resolves to a different concrete parameter
  value; that concrete identity belongs in `feature_set_hash`.
- Scheduled sweep and walk-forward candidate identity records the authored
  `strategy_schedule` and its hash separately from the candidate-resolved rule
  and its hash. Candidate compilation resolves the declaration from ordinary
  strategy parameters before execution. The compiled pulse mask is neither an
  identity input nor a persisted or worker-transported artifact. Candidate
  reproduction keys use version 2, walk-forward candidate and inspection
  provenance use version 2, and older versions refuse rather than migrate.
- Quantity steps (Cut 44 LDG-3349). An experiment's effective quantity-step
  policy is execution identity. Whole units, however declared (the argument
  omitted, `NULL`, steps of 1, or steps for instruments outside the
  universe), leave no field: the whole-unit config, `config_hash`,
  `candidate_key` and reproduction key are those of an experiment without
  the argument. A fractional policy is stored at `sizing.quantity_step` as
  exactly `rule_version` (the integer 1), `instrument_ids` (the fractional
  instruments in ID byte order) and `digits` (their digit counts, integers
  1 to 7), and so enters `config_hash`, the walk-forward `experiment_hash`
  and `session_id`. It is bound by name in the walk-forward candidate
  payload and the candidate reproduction key, which do not take new config
  fields by themselves, and recorded in a sweep's `execution_assumptions`
  and each candidate's provenance; cost identity is unchanged. Every reader
  of a recorded policy (config, saved sweep, candidate, linked walk-forward
  run) accepts only that form and refuses any other with
  `ledgr_invalid_quantity_step_policy`; nothing is repaired. The codec's
  version `ledgr_quantity_step_rule_version` is a store-format binding, so
  a store written without it refuses through the opener with
  `ledgr_store_rebuild_required`; the quantity-step change itself did not bump execution identity.

<a id="contract-execution-preflight"></a>
### Strategy Preflight

- `ledgr_strategy_preflight(strategy, helpers = list())` and experiment
  construction share the [admission rules](#contract-strategy-reproducibility).
  A standalone report cannot authorize later execution. Refuse Tier 3 before
  registration, worker dispatch or candidate output. Recheck the locked
  admission at execution boundaries, including live retries and on workers.
  Keep provider and definition checks outside the fold.
- Strategy preflight runs before entering the fold core. Sweep mode inherits
  the public preflight semantics: Tier 1 and Tier 2 strategies may execute, and
  Tier 3 strategies must stop before any fold execution or output handler side
  effects.

<a id="contract-execution-fills-and-lots"></a>
### Fill And Lot Validity

- The default fill model is `next_open` with zero spread and zero fixed
  commission. A target emitted at pulse `t` is filled at the next available bar;
  a target emitted on the final pulse has no next bar and is not filled.
- A fill belongs to the first decision pulse at or after its execution time:
  that pulse's holdings, cash and equity row include it, and the pulse that
  decided it does not. A declared-session fill at session `t + 1`'s opening
  belongs to the decision at session `t + 1`'s close; a bar-native fill
  stamped at bar `t + 1` belongs to pulse `t + 1`. A continued carry
  window's final fill has no later pulse in its run and reaches the next
  window through that window's opening (LR-10).
- FIFO lot accounting must pop machine-epsilon-scale fractional dust that
  remains after a close operation in the one R lot kernel, which the fold
  and replay share. This tolerance is only a representation cleanup for
  arithmetic residue after matched close quantities; it is not a new
  affordability rule, quantity granularity, liquidity policy, or identity
  component. A fill or disposition that consumed lots and keeps live lots
  takes its position from the left-to-right sum of those lots, the
  reduction openings maintain, so the position never drifts from its lots
  over a history. A whole close, a fill or disposition whose quantity equals
  the position and whose live lots all oppose it (a terminal disposition, or
  a fill to a zero target), consumes every live lot, closes exactly its
  quantity and leaves the instrument exactly flat. Every other close keeps
  its remainder, cleaned only of dust within one
  `.Machine$double.eps * max(1, |quantity|, |lot|)`, and a partial or
  oversized disposition still refuses (Cut 44, LDG-3353).
- The typed fill operation (`ledgr_lot_fill()`) accepts only a known side,
  finite positive quantity and finite non-negative fee. Ordinary fills
  require a finite positive price. A terminal `DISPOSITION` alone
  (`ledgr_lot_disposition()`, zero fee) may close lots at a finite zero
  price; a negative or non-finite price always fails. Invalid transitions
  fail closed with a classed condition.
- A fill from a valid book whose lot accounting overflows to a non-finite
  value from finite inputs (its realized P&L, closing or opened cost basis,
  position, or the event-order cost-basis, realized or compensation totals;
  for example buying 1e308 units at a price of 10) is refused as invalid fill
  input: `ledgr_invalid_lot_fill`, message
  `Invalid fill input for lot accounting.`, the refusal an overflowing fee
  already gets. Runs and sweeps both refuse, also under
  `compiled_accounting_model = "spot_fifo"`, which uses the same kernel
  (LR-25). The earliest failing fill of a batch refuses, found by prefix
  bisection; nothing of a refused batch is installed or published. A
  non-finite result from a corrupt book stays `ledgr_lot_state_invariant`.
  Openings and dispositions are not covered by this refusal (v0.2.3 cut 5
  `amendment_overflow`). A non-finite applied value that no earlier refusal
  caught (an opening's or a disposition's overflow, or any overflow from a
  corrupt book) refuses with `ledgr_lot_state_invariant`, message
  `Invalid applied lot rows.` (LR-22).
- A valuation is not a fill. When finite admitted holdings value to a
  non-finite run-order `positions_value` (for example 1e308 units marked at
  10), the fold carries it, and the run fails or completes where the
  accounting reaches it: P5's reconciliation check refuses a non-finite
  reconciliation value as `ledgr_config_non_finite` (LR-14). A fill that
  follows still refuses as above when its own lot accounting overflows, and
  a fill whose cash or position delta is not finite refuses at P4
  ([accounting events](#contract-execution-accounting-events), LR-26)
  (v0.2.3 cut 5 `amendment_valuation`).

## Sweep Promotion Contract

<a id="contract-promotion-candidate-evidence"></a>
### Candidate Evidence

- A simple strategy sweep accepts an ordinary rectangular data frame or tibble:
  one candidate per row and one strategy parameter per column. Columns are
  unclassed logical, integer, finite double or character vectors without
  missing cells. Row order is execution order; row names are not identity.
  Duplicate rows and unsupported or classed columns refuse before execution.
  `ledgr_strategy_grid()` is the constructor form of the same strategy
  namespace. A direct rectangular or strategy grid never introduces feature
  parameters. Use `ledgr_grid_cross()` to compose either with a feature grid;
  `ledgr_grid_named()` remains the explicit structured-candidate alternative.
- Sweep results are summary outputs, not committed run artifacts. They
  must still carry enough compact candidate identity for deliberate promotion:
  candidate label, params, status, standard summary metrics, warnings, error
  fields, candidate-specific feature fingerprints, row-level `execution_seed`,
  and row-level `provenance`. In sweeps and walk-forward training
  `ctx$run_id` is the candidate label and carries no identity.
- Sweep, reopened-sweep and sweep-review printing show every candidate's
  settings. Sweep prints and the review's top candidates project parameters
  at print time into one column per parameter before `candidate_id` (the
  review takes its top rows of `ranked` by position). A name used by both
  strategy and feature parameters, equal to a result column, or not
  holdable as a column name is prefixed with its role (`strategy_`,
  `feature_`); a parameter absent from a candidate shows missing; a column
  holding a value that is not a plain scalar of one type shows the compact
  settings text. Candidate ID, status, `sharpe_ratio` and `total_return`
  (and the review's rank) stay within the display width. The next three
  slots prefer settings that vary across the printed rows after the cell
  clip, including visible missingness. Varying and constant settings each
  keep their projected order. Then `max_drawdown` and `n_trades` follow
  where they fit, and the printer's column overflow list names the rest.
  These prints shorten text cells and column names by display width before
  the tibble printer sees them. The review's issue print shows the first
  ten issue rows, each led by its status and cause and followed by a
  bounded preview of its typed
  settings on the compact renderer (the review keeps those records for the
  print; without them, the returned settings text), counts the rest, and
  names the routes to the full settings and the full rows. Sweep prints
  state the selection counts, the issue pointer and the row order before
  the rows. Prints
  that cannot use columns (walk-forward grid, promotion context, sweep
  candidate) show settings through one compact renderer: fields in record
  order within a fixed width, strings quoted once (a long one shortened
  inside its quotes), dates as dates. Printing
  is presentation only: sweep rows and review `top` and `issues` keep their
  columns and values, and complete parameters remain in the candidate row and
  are extracted with `ledgr_candidate()`.
- At extraction and independently at promotion (including equal repeats),
  validate every supplied member before projecting away fields. Require exact,
  unambiguous, aligned and natively typed evaluation status, the full
  [completion block](#contract-persistence-completion-evidence) and both
  error fields. Validate availability, requested and achieved windows,
  execution and valuation times, stop details, affected IDs, exposure and
  assumptions together. Preserve unknown versus known-empty evidence.
  A failure may have no completion or a recorded outcome with a scoring
  error. A successful evaluation has typed missing errors.
- Match the selected row to the candidate and the supplied position. Only
  error-free DONE with available DONE completion and complete performance
  qualifies. Keep diagnostic extraction of valid FAILED sweep rows by
  explicit request. A score, class, key or target outcome supplies no proof.
  Detached, joined, reordered and filtered populations can qualify on their
  own evidence. Keep both seed rules, the parameter pair and provenance on
  every member. Omit feature parameters only with proof of emptiness.
  No claim authenticates a consistently fabricated detached record.
- `ledgr_candidate(review, which)` requires an explicit positive whole
  position in the full ranking or one nonempty ID matching exactly once
  there, even for one row. A repeated ID still permits a positional choice.
  Refuse an empty ranking, missing, malformed or ambiguous choices, issue-only
  IDs and extra arguments including `allow_failed`. The ordinary table
  default and its diagnostic route stay unchanged.
- `execution_seed` is the actual fold seed used by the candidate. It is
  `NA_integer_` for unseeded candidates and maps to `seed = NULL` when
  promoted. A non-`NA` value must be passed to `ledgr_run(seed = ...)` during
  promotion so stochastic candidates can be replayed exactly on the same
  snapshot and config.
- Row-level `provenance` is compact lineage, not full durable run provenance.
  Its structure is versioned by
  `provenance_version = "ledgr_provenance_v5"` and includes snapshot hash,
  the effective `strategy_hash`, compact component hashes, feature-set
  hash, both parameter fingerprints, master seed, both seed rules and
  evaluation scope. For scheduled candidates it additionally carries the
  authored declaration and candidate-resolved schedule with distinct hashes.
  Version 5 carries native cost and risk plans, alias-to-ID and alias-to-identity
  maps in author order. Absent maps stay NULL. Reproduction key v5
  keeps both maps and the native plans, hashes and seed markers.
- `ledgr_candidate()` is the canonical extraction helper for a promotion-ready
  candidate. `ledgr_promote()` is the canonical commit helper and must call
  `ledgr_run()` with the candidate params and execution seed. Users should not
  need to manually extract `params[[1]]` or seed values from a sweep row.

<a id="contract-promotion-commit"></a>
### Promotion Commit And Audit

- `ledgr_promote()` requires the candidate and experiment to have the same
  snapshot hash by default. A mismatch refuses with
  `ledgr_candidate_snapshot_mismatch` before creating a run; the message names
  `require_same_snapshot = FALSE`, which permits promotion on the experiment's
  snapshot. A missing or `NA` candidate snapshot hash refuses with
  `ledgr_candidate_missing_snapshot_hash`.
- Refuse contradictory or missing admission evidence before registration,
  execution or audit mutation. Carry verified selected-test error fields
  through walk-forward admission. Preserve absent errors in its compact
  one-test summary and typed missing errors in ordinary sweep summaries.
  Compact records do not recreate admission proof. Preserve exact prior
  audit equality on repeat apart from the first timestamp, which survives.
- Promotion uses only the supplied experiment's strategy, direct packages,
  signal quantities, schedule, features and opening. It applies the selected
  strategy and feature parameters, execution seed, cost and risk plans and
  quantity steps. It never recovers the selected strategy. A missing package
  required only by the selection does not block promotion.
- Runs created through `ledgr_promote()` store durable selection-audit metadata
  in `run_promotion_context` with
  `promotion_context_version = "ledgr_promotion_v6"`. Promotion context records
  the selected candidate, `sweep_id`, source sweep metadata, user note, and the
  compact selection-view summary passed to `ledgr_candidate()`. Read each
  stored rate against its declared presence and member status. An omitted
  rate or an admitted `INCOMPLETE` member must have a missing stored rate.
  A `FAILED` member alone proves no completion. Never infer the source
  outcome from the target run. Version 2 adds
  `identity_check` (Cut 12 LDG-3005): the candidate's strategy, feature-set,
  universe, valuation-policy, corporate-action-policy and opening identity
  hashes, recorded by the sweep in its execution assumptions, beside the
  promoting run's, with the fields that differ and those the sweep did not
  record (a walk-forward candidate records strategy and feature-set identity,
  plus schedule identity when scheduled). Version 3 also preserves authored
  and resolved schedule identity.
  A difference warns with `ledgr_promote_identity_mismatch`; it does
  not refuse. Version 4 binds selected and executed effective strategy
  identities and names their differing components. Repeating a promotion
  requires the full audit to agree except for timestamp. Preserve the first
  row. Refuse a different selection or a completed run without a matching
  audit before mutation with `ledgr_selection_conflict`. Use a new run ID.
  This includes committed completion under FAILED or RUNNING. An equal
  repeat rechecks admission and completion. Missing or malformed completion
  cannot authorize replacing an audit. Only a genuinely unfinished attempt
  with no completion and no audit can earn its first audit on successful
  restart after matching admission. Never backfill an audit after a failed
  write. Selection evidence stays outside economic identity.
- Version 5 stores one ordered view with one typed parameter pair per
  member. `selected_position` identifies its selected member. Retain
  `candidate_row` only if recorded. For walk-forward results it identifies
  the tested fold (`fold_seq`), never a training grid position. The
  extracted view has one member. Detached views may omit `feature_params`
  only if every member proves an empty record. Before execution verify
  the selected object, its row, all view pairs and their draw coordinates.
  The promoting experiment must admit the same effective pair.
  Walk-forward selection keys, rationale, source, source fold and criterion
  travel with the audit. Missing training and test scores stay missing
  doubles. The promoted run executes its own calendar with the test seed.
- Version 6 keeps the source record and member summaries as typed data.
  Store metrics as native numeric columns. Keep missing, NaN and infinite
  values distinct. Detached members retain only the metrics supplied.
  Audit warning counts and classes do not imply message availability.
- Promotion context is written only after the committed run succeeds. If the
  promotion-context write fails, ledgr warns and returns the committed run; it
  must not roll back a successful run.
- Direct `ledgr_run()` calls have no promotion context. Promotion context is
  distinct from full run provenance and compact saved-sweep persistence through
  the family-first sweep surfaces.
- `ledgr_run_promotion_context()` resolves the run in the experiment's
  snapshot, including archived runs, before selectively reading its audit and
  signals `ledgr_run_not_found` for unknown, foreign-snapshot or orphaned IDs,
  while `NULL` from any promotion reader means the run has no stored audit.

<a id="contract-promotion-selection-status"></a>
### Selection Status And Eligibility
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Every selection surface reports attempted, done, incomplete and failed
  counts: run-list and comparison prints, sweep prints, `ledgr_sweep_review()`
  (as `counts`) and walk-forward prints, per window. Typed `stop_reason` and
  `affected_instrument_ids` stay inspectable on sweep candidates,
  review rows and walk-forward scores. They travel with the ordered
  completion block and its five valuation fields. Counts are disclosure
  only. Undefined and withheld values keep their metric rows. No
  evaluation means no metric rows for it. Each recorded evaluation carries
  exactly one row per registered metric, including on scoring failure.
  Match even partial projections on the full evaluation key. Reject
  [inadmissible rates](#contract-result-standard-metrics) on supplied
  rows before any completed-only projection, including alternatives at
  candidate extraction, promotion and retry. Refuse contradictory values
  on save and read without rewriting the evidence.
- Review, objective filtering and sweep-sourced return panels validate
  [terminal evidence](#contract-promotion-candidate-evidence) on every
  supplied row before projecting a completed population, including explicit
  panel requests. Only error-free DONE rows with complete performance enter
  that population. Preserve warnings and issue disclosure. A standalone
  return matrix proves only its own observations.
- Every member of a review ranking must qualify as DONE at extraction,
  including alternatives beyond the preview. Require coherent counts,
  unique components, consecutive integer ranks and a positive display
  limit. Count a warned DONE member once per ranked occurrence even
  when also shown in issues. It remains selectable. A choice can have
  an undefined score. Its position alone establishes no optimum.
- A frozen or assumed-terminal `DONE` candidate or run stays eligible for
  ranking, filtering, extraction and promotion under its declared model; its
  valuation flags travel beside ranking output in review and comparison.
  `INCOMPLETE` and `FAILED` candidates stay visible in inventory and review
  issues but never enter ranking, filtering, promotion or full-run
  comparison. An `INCOMPLETE` candidate is never extracted. A `FAILED`
  candidate is extractable only through explicit
  `ledgr_candidate(..., allow_failed = TRUE)`, for diagnosis.

## Config Contract

<a id="contract-config-construction"></a>
### Construction And Validation

- `ledgr_config()` is an internal construction helper. It returns an
  S3 object of class `ledgr_config`, validates the object before returning, and
  has a concise print method for diagnostics.
- `validate_ledgr_config()` is the internal validator used by execution code.
- Direct config construction is not exported. Public workflows start with
  `ledgr_experiment()` and run with `ledgr_run()`.
- The run controls `execution_mode`, `event_mode`, `db_live`,
  `checkpoint_every` and `telemetry_stride` are retired (LR-12, LR-20,
  LR-27). Each is refused by name, also when its value is `NULL`, with class
  `ledgr_retired_control` (also `ledgr_invalid_args`): as an argument to
  `ledgr_experiment()`, `ledgr_config()` or `ledgr_walk_forward()`, in
  `ledgr_config(control = )`, and in an experiment's control at the run,
  sweep and walk-forward entries. `ledgr_experiment()` and `ledgr_config()`
  take `...` only for this check; any other unused argument refuses with
  `ledgr_invalid_args`.
- Every current config carries the canonical causal-history identity produced
  by `ledgr_history_policy()`. Missing or non-current history identity refuses;
  it is not inferred from other config fields.

<a id="contract-config-policies"></a>
### Corporate-Action And Valuation Policies

- Corporate-action and valuation policies use schema 2 (terminal-outcomes
  synthesis, accepted 2026-10-05). `ledgr_corporate_actions()` takes
  `held_terminal_position` as one choice or as an ordered named map of exact
  sealed `terminal_event` labels to choices with a required `default` entry.
  The choices are `last_permissible` (research default), `last_mark`,
  `haircut`, `write_off` and `refuse`. `haircut` requires one finite fraction
  in `[0, 1]`, accepted only when an entry selects it.
  `frozen_terminal_position` is `write_off` (research default), `last_mark` or
  `refuse` (strict preset). Map order, labels, choices, the haircut fraction
  and the frozen fallback enter identity. Every terminal choice carries a
  `v002` identity because its trigger widened to lifetime terminal facts;
  `v001` keeps its earlier meaning. Every `unsupported_quantity` choice
  carries a `v002` identity because its trigger widened to held refused
  facts (Corporate Actions And Valuation; Cut 17 LDG-3089); `v001` keeps its
  earlier meaning.
- `ledgr_valuation_stale(max_sessions, exhausted = "freeze")` records
  `schema_version = 2` with `exhausted` of `"freeze"` or `"refuse"`. The field
  is invalid under any other schema.
- Every executable or inspectable current config carries schema-2
  corporate-action and valuation policy records. Missing or different policy
  schemas are invalid rather than inferred, translated or migrated.
- `ledgr_history_policy()` is the canonical experiment-level history policy.
  It defaults to `price_carry = 5L`, `output_carry = NULL` and
  `segment_limit = NULL`. `NULL` disables each carry stage independently; a
  supplied carry age or segment limit is a finite positive whole number that
  fits in an R integer.
  Omission and an explicit default policy have identical behavior and identity.

## Snapshot Contract

<a id="contract-snapshot-identity-and-verification"></a>
### Identity And Verification

- Run-bound verification checks the expected content root against the
  sealed header before a cache hit or recomputation. A missing bound ID or
  different root raises `ledgr_run_snapshot_mismatch`. Matching headers with
  damaged rows retain the specific content verification failure. A failed
  check invalidates the source entry, including after a header is restored.

- Backtests run against sealed snapshots.
- Snapshot hash rule 6 is the sole executable content identity rule.
  The [sealed-input manifest](../../dev/bench/cut57/manifest.md) fixes the
  owners, fields, byte order, numeric conventions, section projections,
  block domains, fact IDs, family and bundle version 2 and root. Keep the
  rule-5 bar bytes. An unchanged market panel still gets a new root.
  Physical order, batches, thread settings, snapshot IDs and descriptive
  metadata cannot change it. Verification never changes caller threads.
- Before encoding, a process-local check compares DuckDB's actual
  binary encoding against independent literal pins. Drift refuses with
  `ledgr_snapshot_hash_engine_incompatible`, never a fallback or a corrupt
  snapshot diagnosis. A successful engine check is not snapshot proof.
- Every newly sealed snapshot records `hash_rule_version = 6`. In a current
  store, a snapshot row whose marker is missing or is not 6 is invalid stored
  evidence and refuses with `ledgr_snapshot_hash_rule_unsupported`. No legacy
  root, fallback encoder or missing-marker default remains executable.
- Snapshot content reads have three classes. Metadata-only reads may return
  status, root, rule, counts and timestamp ranges without proving rows.
  Durable-result-only reads use persisted run-store evidence and compare its
  recorded root without proving snapshot rows. Every snapshot-dependent read
  ensures a current-process verified entry before row values affect execution,
  identity, metrics, marks, reports or returned data. Row values, including
  instrument IDs returned by snapshot summary, are not metadata.
- Content identity, a successful complete verification, a current-process
  verified entry and possession of a stored root are distinct. The verified
  entry is private, process-local, PID-guarded and keyed by snapshot-store key,
  snapshot ID, stored root and rule. Only a committed seal or a successful
  complete recomputation may establish it. A failed status or verification
  check removes every entry for the matching snapshot store and snapshot ID,
  so restoring an older root cannot reactivate a stale proof. The entry is
  never serialized. In-memory or unresolved stores are never entered.
- Cut 51 applies [the four portability amendments](rfc/rfc_snapshot_portability_v0_2_3_synthesis.md#7-amendments-to-accepted-texts).
  Verification policy 3.2 keys the actual source catalogue and checks the
  expected root even on hits. Sections 3.3 and 3.4 retain ordinary proof
  reuse and require the embedded header check on reopen and fresh proof for
  [explicit reconstruction](#contract-result-reconstruction). Rule-5 amendment
  3 changes only that recovery proof boundary. Bytes, key fields and
  invalidation stay unchanged.

<a id="contract-snapshot-off-session-bars"></a>
### Off-Session Bars

- A valid bar that falls on no declared open-session close is sealed in
  `snapshot_bars` and never becomes a pulse when the snapshot declares
  sessions. Ingest records each one in the quarantine table under reason
  `off_session_bar` (in either `invalid_observations` mode);
  `ledgr_snapshot_quarantine()` lists it with `disposition`
  `sealed_not_a_pulse` (quarantined rows read `excluded`),
  `ledgr_snapshot_info()` counts it as `off_session_bar_count` (0 when there
  is none), and `summary()` of an availability-aware result reports the
  snapshot-wide count when it is not zero. The record is derived from hashed
  bars and sessions, so it is outside the snapshot hash and the quarantine
  acknowledgement; rule 6 continues to exclude that derived record (Cut 12
  LDG-3011).

<a id="contract-snapshot-bar-validation"></a>
### Bar Validation

- Snapshot hash clocks come from typed stored `TIMESTAMP` or `DATE` columns.
  Noncanonical column types, infinite dates or timestamps and non-integral
  timestamp seconds all fail closed; clocks are not rendered as text.
- Sealing validates referential integrity and OHLC consistency before writing a
  snapshot hash or transitioning to `SEALED`. Every stored open, high, low and
  close is positive: a fact-free snapshot refuses a
  zero or negative price at its seal check (`ledgr_ohlc_non_positive`), and a
  fact-bearing ingest treats the row as an invalid observation with reason
  `ohlc_non_positive` (refused, or quarantined under
  `invalid_observations = "quarantine"`), so no non-positive price becomes a
  mark. Positivity and the high/low bounds are tested on the values as given,
  which are the values stored; no rounding admits or refuses a price. Zero
  volume with positive prices is valid (Cut 12 LDG-2999).
- `ledgr_snapshot_from_df()`, and through it `ledgr_snapshot_from_csv()` and
  `ledgr_snapshot_from_yahoo()`, store the admitted open, high, low and close
  exactly as given, with or without facts, and store volume rounded to eight
  decimal places; execution reads the stored values. Rows appended directly
  to `snapshot_bars` before `ledgr_snapshot_seal()` are stored as given
  (LR-09), so for equal admitted doubles both import lanes and a direct
  append store equal prices (Cut 44 LDG-3346).

<a id="contract-snapshot-point-in-time-facts"></a>
### Point-In-Time Facts

- Point-in-time fact intervals are half-open and knowledge-bounded. Session
  facts form a complete venue calendar with one open/closed row per civil date;
  daily vendor labels are mapped explicitly to declared session closes. The
  expected-session clock is independent of observation presence.
- Effective and knowledge clocks remain separate through construction,
  persistence and preparation. A Date-backed fact stores its original civil
  date together with the resolved UTC instant, venue zone and calendar
  identity; it must resolve to exactly one declared open venue session.
  A Date-valued fact interval bound resolves to its session open, for the
  inclusive start and the exclusive end alike, as does a Date-valued
  knowledge time; run, sweep, window and fold ends given as Dates resolve
  to the session close, as stated for availability-aware entry points
  below. A Date-valued corporate-action entitlement,
  effective or payment event resolves to that session's close, while its
  Date-valued knowledge time resolves to session open. POSIXct boundaries
  remain exact instants. Interval bounds, corporate-action clock order,
  correction order and family row order are checked on resolved instants, so
  a Date field is never compared through a UTC-midnight stand-in: a mixed
  Date and POSIXct row is accepted or refused by its resolved session
  instants (Cut 16 LDG-3073). Membership-snapshot headers are ordered by
  resolved effective and knowledge times after resolution (Cut 16 decision
  34).
- The [manifest](../../dev/bench/cut57/manifest.md) binds typed source
  records per family and scope. Every link resolves once and every record
  is used. Retain verbatim `source_text` separately from `source`, civil
  inputs, knowledge, assumptions and validation fields. Refuse encoded
  input and nested per-row provenance. Validate before projection.
  A membership declaration owns its set note and link even on an empty set.
  Members own their own evidence. Reject conflicting declarations and
  misaligned vectors. Never copy an arbitrary member's claim to the set.
- A fact family carries the hash of its own rows, headers and metadata.
  `ledgr_facts()` resolves and rehashes only a family that still holds civil
  labels, and checks that family's recorded hash first; every other family
  keeps its hash. A family edited after construction is therefore refused,
  with `ledgr_invalid_facts`, whatever else its bundle holds.
- Trading-status corrections form an acyclic supersession forest within one
  source and instrument. A successor cannot become knowable before its
  predecessor, may start earlier, and must cover the predecessor through its
  end. Supersession removes every ancestor before precedence resolves the
  remaining assertions. Tied contradictory siblings or unrelated descendants
  refuse; same-assertion components and later revivals remain valid.
- <a id="economic-posting-order"></a>[Economic ordering](ledgr_v0_2_3_spec_packet/cut57_design.md#3-economic-order)
  binds the full ascending key within each due stage and pulse. Keep current
  eligibility and refusal precedence. Break ties by fact ID only after all
  economic terms, never by provider evidence. Apply sequentially in ledger
  order. The transition may change rounding and downstream decisions only
  through a demonstrated change of posting order.
- A corporate-action row with an event clock and no knowledge clock is known
  when its event becomes effective; the event clock is the effective time,
  else the entitlement time (Cut 16 decision 11). A POSIXct event is known at
  that instant. A Date-valued event is known at the declared open of its
  venue session, so a strategy can act on it during that session, and stays
  effective at that session's close (Cut 16 decisions 12 and 27). Each such
  filled row's provenance records knowledge `assumed` with reason
  `knowledge_assume_effective`, and a family holding one records
  `knowledge = "assume_effective"` in its metadata (Cut 17 LDG-3085). A
  supplied knowledge time, Date or POSIXct, is never replaced and its
  provenance records knowledge `evidenced` (Cut 16 decision 31).
  For membership, trading-status and lifetime facts,
  `knowledge = "assume_effective"` fills only a missing knowledge time from
  the effective time (and a Date effective time's civil label); a supplied
  knowledge time is always kept (Cut 16 decision 32). A row with no event or
  knowledge clock is audit-only and is never due. A row with knowledge time
  but neither entitlement nor effective time refuses, at that knowledge cutoff
  and not before, with `ledgr_corporate_action_clock_missing` carrying its
  fact and clock fields.
- A complete `ordinary_cash_dividend`, `cash_acquisition`,
  `stock_acquisition`, `mixed_acquisition` or `spin_off` row with an effective
  clock but no entitlement clock does not act or post: it refuses with `ledgr_corporate_action_entitlement_missing` at the
  pulse it would act on (its effective clock, or its knowledge clock when
  later), carrying its fact and instrument IDs, subtype and effective and
  knowledge clocks, in every execution mode. A carried walk-forward chain
  refuses on the same pulse as one run, including when the effective clock
  falls in an earlier test window than the knowledge clock (Cut 16 decisions
  28, 33 and 35). The user supplies the entitlement time.
- Local session wall times must resolve to exactly one UTC instant. Ambiguous
  fall-back and nonexistent spring-forward labels fail closed; an explicit
  POSIXct instant is already disambiguated and remains valid. An open
  session's open and close instants must fall on its `session_date` in the
  venue zone (`ledgr_session_instant_off_date`), and no two open sessions
  share an open or a close instant (`ledgr_session_instant_duplicate`);
  both are refused when the sessions family is built (Cut 12 LDG-3000).
- `ledgr_facts_membership_snapshots()` accepts either row-per-member evidence
  or a `members` list-column, never both. Both shapes normalize to the same set
  headers and member assertions before hashing. `character(0)` is an empty set;
  complete sets establish omission for their knowable effective state, while
  partial sets never fabricate negative assertions.
- Set declarations of one universe that share both resolved clocks are one
  authority and must not depend on order (Cut 69 LDG-3456, membership MA1).
  With only partial sets in a tied group their union holds. With a complete
  set, every complete set in the group must hold the same members and every
  partial set must stay inside them; otherwise the family refuses with
  `ledgr_fact_membership_tie_conflict`, a subclass of
  `ledgr_fact_structural_conflict` carrying the universe, both clocks and, in
  byte order, the set IDs of the group that holds the disagreement. The check
  runs when the family is
  built, again after civil labels resolve, and on the stored declarations at
  seal, over the whole bundle including ties outside any run window. A
  declaration without a resolved knowledge time joins no group.
  Effective-time then knowledge-time precedence, the interval rules and the
  missing-knowledge policy are unchanged.
- Invalid observations fail snapshot creation by default. The dataframe adapter
  may exclude them only through explicit
  `invalid_observations = "quarantine"` with declared sessions. Excluded rows,
  reasons, source, disposition, submitted core values and acknowledgement
  enter sealed evidence. `original_row` restores the submitted named record,
  including column order and types. Extra columns and all derived off-session
  records stay outside the root. Reject unsupported retained fields with
  `ledgr_invalid_observation_field`. Structural duplicates,
  malformed facts, and an empty valid partition still fail closed.

<a id="contract-snapshot-open-and-trust"></a>
### Open, List And Trust Boundary

- Descriptive snapshot metadata is a bounded native record outside the
  root. Keep compatible recorded counts separate from actual counts. Refuse
  unsupported types with `ledgr_invalid_snapshot_metadata`. Preserve absence
  separately from typed missing. Verify user nodes against their own owner
  in the snapshot catalogue even when attached. These checks do not prove
  provider authenticity or the truth of notes.
- The opened file supplies the embedded source. The private split
  binding attaches its recorded file read-only under an owned alias for
  one operation. A missing or inaccessible file raises
  `ledgr_snapshot_source_unavailable`. A demonstrable non-store or an
  incompatible marker requires a rebuild. No fallback to a local row or
  a caller's alias is allowed. Release only owned aliases on every exit.
- Close all handles before copying a current-format file. Open the copy
  with a compatible build in a writable location. Inventory every snapshot
  including archived runs. Copying discloses all stored code, notes, data
  and other work. Check redistribution rights and trust separately. A
  verified snapshot does not authenticate run evidence or third-party code.

- Split snapshot/run DB mode must ensure the source snapshot from the snapshot
  DB while writing run artifacts to the run DB. Any reusable entry is keyed by
  the snapshot store, never the run store.
- `ledgr_snapshot_open(db_path, snapshot_id)` may reopen an existing sealed
  snapshot. It must never create, silently overwrite, or silently reseal a
  snapshot. `verify = TRUE` always recomputes the complete rule-6 root before
  returning, even when the snapshot is already verified in the process.
- Snapshot sealing, loading, and fold-entry guards form the trust boundary for
  normalized market data. After a production caller has accepted a sealed
  snapshot under its execution mode's guard, fold-core hot paths may treat bars,
  pulses, timestamps, instruments, and universe membership as trusted normalized
  primitives. They should not repeatedly revalidate OHLC shape, POSIXct/UTC
  status, or sealed-snapshot invariants per pulse, feature, or instrument.
- `ledgr_snapshot_open()` is the normal new-session resumption path. After
  loading a snapshot handle, ordinary
  run-management APIs should use the snapshot object rather than a `db_path`
  argument.
- `ledgr_snapshot_list()` accepts either a DBI connection or a DuckDB file path.
  Path inputs are opened read-style for discovery and closed before returning.
- Explicit custom snapshot IDs are allowed. The generated `snapshot_` pattern is
  a convention for generated IDs, not a ban on durable user names; warn only
  when a user-supplied ID starts with `snapshot_` but is malformed.
- Snapshot-backed workflows use sealed `snapshot_hash` values plus
  explicit selector bounds; run/resume and snapshot adapters must not rehash
  run-window bar values.

## Availability Contract

<a id="contract-availability-activation-and-calendar"></a>
### Activation And Session Calendar
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Every experiment prepares the same execution substrate and fold path. A
  snapshot that declares membership, sessions, trading-status or lifetime
  facts, or an experiment that declares a valuation policy, requires the
  declared-session clock and its point-in-time services. A fact-free fixed
  basket instead derives a run-local `bar_native` clock from the ordered
  distinct sealed bar timestamps. There is no public mode flag.
- Every declared-session experiment requires a complete declared session
  calendar over the requested range and runs under a
  `ledgr_valuation_stale()` policy. A run, sweep, run window or
  walk-forward fold whose first or last sealed bar inside its requested range
  falls outside the declared calendar's civil days in the venue zone refuses
  with `ledgr_sessions_incomplete` instead of running over the shorter
  calendar (Cut 12 LDG-2998). The check runs at those execution
  entry points; reading or reconstructing a stored run does not repeat it.
  `ledgr_valuation_stale()` defaults to `max_sessions = 5` (decided from
  Sharadar gap data) and `exhausted = "freeze"`; `max_sessions = 0` means
  that only a current-session mark is permissible. When snapshot facts make an
  experiment availability-aware and it supplies no `valuation_policy`, it runs
  under `ledgr_valuation_stale()`; that policy is the same record, with the
  same config identity, as declaring it explicitly. A defaulted policy never
  activates the declared-session clock: a fact-free snapshot stays
  bar-native. `ledgr_experiment_plan()` and `summary(bt, what = "valuation")`
  mark a horizon of 5 sessions as the default; the
  marker follows the value, as for every plan assumption (Cut 12 LDG-3014).
- On declared-session entry points a Date is a venue civil-session label,
  not UTC midnight. Opening, run, sweep, window and fold starts resolve to the
  unique declared session open; ends resolve to its close. Zero or multiple
  matching open sessions refuse. POSIXct inputs retain their exact instants.

<a id="contract-availability-units-and-universe"></a>
### Units, Price Basis And Universe
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- ledgr accounts in split-adjusted share units: no split event acts on a
  position, so quantities, fills and marks are consistent only when bars are
  back-adjusted for splits. An availability-aware experiment on a snapshot
  sealed without a price basis runs on that model as an assumed default:
  identity keeps the basis undeclared (`data_identity$price_basis` and the
  run config's `data.price_basis` stay `NULL`), so it stays distinguishable
  from a declared `split_adjusted`, while every disclosure surface shows
  `split_adjusted` labeled as an assumed default. `distribution_adjusted` stays
  refused for execution. Under
  `split_adjusted`, level rules and integer sizing read back-adjusted price
  levels, so a quantity or price threshold before a split is in post-split
  units, and as-traded bars across a split would book a phantom loss.
  Corporate-action per-parent-unit terms use the same units:
  `gross_cash_per_parent_unit` and `recipient_quantity_per_parent_unit` are
  per split-adjusted parent share, and `recipient_quantity_per_parent_unit`
  counts recipient shares in the recipient's own split-adjusted units. A cash
  entitlement posts the cash term times the held split-adjusted quantity,
  and nothing converts at a split, so a cash amount declared per as-traded
  share before a later parent split must be divided by the parent's
  cumulative split factor from the entitlement to the bars' adjustment
  reference before it is supplied; supplied unconverted, it is credited that
  factor too large. A recipient ratio declared in as-traded shares is
  supplied as that ratio times the recipient's cumulative split factor over
  the same span, divided by the parent's (the term currently feeds only the
  reported estimated consideration, since quantity effects refuse). The
  source adapter owns both conversions (Cut 16 LDG-3068). The
  basis appears in `ledgr_experiment_plan()`, in
  `summary(bt, what = "actions")` (`price_basis`, `price_basis_default`)
  and in `print()` of a result, labeled declared or assumed default. A
  bar-native experiment may still run undeclared and shows `undeclared`
  (Cut 12 LDG-3012).
- A character-vector universe remains a fixed basket even when it consumes
  session, trading-status, or lifetime facts. Dynamic membership is explicit
  through `ledgr_universe_members(universe_id)` and must name a membership
  universe declared by the snapshot.
- Trading-status coverage is all or nothing. Without a trading-status family
  no instrument is restricted by status. Once the family holds any row, every
  instrument-time without an applicable status assertion is `status_unknown`:
  target-restricted, allowing hold or exit only (Cut 12 LDG-3009, audit
  S2-018).
- The history-treatment primitive does not change the universe or execution
  planes. It keeps structural expectedness, observed/raw missingness, input
  carry, calculation validity, output carry, readiness and estimator admission
  as distinct evidence. The public selectors (`instruments`,
  `min_observations`) and the boundary between estimation exclusion and
  target intent are bound under Pulse Data And Axis-Aligned Accessors and
  Strategy Outputs And Helper Values.
- Under the default history policy the treatment primitive carries an observed
  price level forward for at most five later expected sessions. Carry is causal
  and field-local: it never fills backward, never fabricates a leading value,
  never carries volume, retains the original source timestamp and age, and
  stops at lifetime or terminal barriers. The terminal state follows the shared
  lifetime resolver, so a later relisting clears it, but the carry barrier is
  sticky: once a terminal assertion is knowable at the cutoff, carry stays
  blocked from its boundary onward, even after a relisting (maintainer,
  2026-10-17). It exposes raw missingness and
  carried price levels separately; return- and volatility-family features
  consume no carried price (Availability-Aware Strict Features). Output carry is separately
  declared and disabled by default. A valid declared carry may make an
  instrument complete enough for the admission primitive; ledgr imposes no
  carried-share threshold.

<a id="contract-availability-disclosure"></a>
### Plan And Result Disclosure
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- A scheduled experiment plan exposes the canonical declaration as
  `strategy_schedule`. Experiment and plan printing use exactly
  `Strategy schedule: <label>`. Scheduled run information prints the same line and additionally prints
  `Decision pulses: <n>; scheduled skips: <n>`. The overview validates any
  declared schedule. Unscheduled result printing does not read schedule
  evidence from the store.
- Public scheduling is declared as `schedule =` on `ledgr_experiment()`.
  Omitting it means every executable pulse. `ledgr_schedule_due(ctx, schedule)`
  is a pure query over the same compiled parent axis and is available only
  inside a real strategy context; it lets a callback run every pulse while
  gating an inner allocation decision. It does not alter outer scheduler
  ownership, execute a callback, compile a second calendar or make an outer
  skipped callback run.
- Experiment and plan printing identify the supplied opening cash and position
  count and whether the explicitly supplied cost model is zero. They disclose
  effective scheduling and sizing defaults without executing strategy code.
- `ledgr_experiment_plan()` is read-only disclosure of effective availability,
  universe, valuation, and fact-family checks. It distinguishes disabled,
  omitted, declared, and assumption-backed families without executing a
  strategy or writing evidence. Its `assumption_reasons` keep assumed
  knowledge time separate from generated schedule content. Its `assumptions`
  table lists the declared valuation horizon, exhaustion choice, held
  terminal map entries in order and frozen fallback, marking each value that
  equals its constructor default.
- Results of an availability-aware run state what their point-in-time view
  rested on. `summary(bt, what = "valuation")` records `universe_kind`
  (`"membership"` with `universe_id`, or `"fixed"`), `membership_declared`,
  and the applied fact families whose knowledge clocks or schedules were
  assumed (`assumption_backed_families`, `assumption_reasons`, read from the
  sealed fact headers as the plan reads them; a fixed basket applies no
  membership facts, so membership is never among them). Sealed
  corporate-action facts apply to every run, so `equity_corporate_actions`
  is among them, with reason `knowledge_assume_effective`, whenever its
  family holds a knowledge time filled known-when-effective (Cut 17
  LDG-3085). The overview identifies the families of assumption-backed
  facts when present. The focused valuation summary prints the universe,
  assumption-backed families and reasons, stale-mark horizon and history
  policy. The focused actions value carries the logical `knowledge_assumed`
  field from the sealed corporate-action family. Its print discloses a true
  value on either clock. The financial displays include that notice on bar-native
  runs and name the family in the point-in-time line on declared-session runs.
  A run whose applied facts are all evidenced shows no assumption
  label (Cut 12 LDG-3010).
- The focused valuation summary prints `Stale-mark horizon` and marks it
  `default` or `declared`. The plan and experiment retain their `Valuation:`
  line and `History:` line. The plan's `assumptions` table adds
  `history.price_carry`, `history.output_carry` and `history.segment_limit`.
  Each field is marked `default` when it equals the `ledgr_history_policy()`
  constructor default (omission and an explicit default share identity) and
  `declared` otherwise. Bar-native results, experiments and plans disclose
  their `bar_native` execution clock and show no declared-session history
  policy (Cut 16 LDG-3081; Cut 6 LDG-3172).

<a id="contract-availability-fact-inspection"></a>
### Fact Inspection And Calendar Adapters

- `ledgr_facts_history()` is a retrospective audit of supplied membership or
  session assertions. `ledgr_facts_resolve()` is a separate decision-cutoff
  view using only evidence both effective and knowable at its required `at`.
  Both accept normalized facts or a sealed snapshot and return eager classed
  lists with `rows`, supporting `evidence`, and serializable `metadata`.
  Snapshot calls ensure a current-process verified entry before reading fact
  rows, close only connections they opened, perform no persistent write, and
  invoke no callback. Explicit membership IDs retain true, false, and unknown
  states in request order; default resolution enumerates current members only
  and never discovers future members. Complete-set omission cites the set
  header rather than fabricating a negative fact. Neither result is a strategy
  context.
- Default fact-inspection prints are curated by family and operation while the
  complete programmatic evidence remains unchanged in `$rows` and `$evidence`.
  Membership history exposes evidence type, membership state, effective time,
  knowledge time, and completeness; membership resolution exposes state and
  reason at the printed cutoff. Session history exposes its civil date, state,
  opening, close, and knowledge time. Session resolution exposes the same
  session fields plus reason and a knowledge time derived only from applicable
  supporting evidence. That derived knowledge time is presentation-only and is
  disclosed as coming from `$evidence`, not as a value stored in `$rows`. Every
  print states the full row count and names omitted stored columns.
- `ledgr_facts_sessions_qlcal()` is an optional preparation adapter over an
  explicit qlcal calendar object. It materializes every civil date, applies
  complete per-date replacements, then delegates to
  `ledgr_facts_sessions()`. Hashed metadata records generated schedule basis,
  provider and version, calendar ID, declared hours, canonical overrides, and
  provenance, but no generation time or external pointer. qlcal remains in
  `Suggests`; materialized snapshots run, reopen, and inspect without it.

<a id="contract-availability-provider-and-timing"></a>
### Provider, Knowledge And Timing

- Availability-aware execution uses one internal provider with `facts`,
  `decision_view`, `execution_view` and `identity` operations; history is
  read only from the shared causal-history substrate. Its
  decision axis preserves declared member order for character-vector universes.
  For membership-rule universes, members are ordered by C-locale stable ID;
  nonzero held nonmembers then follow in the same stable-ID order. The provider
  resolves point-in-time evidence and shapes context only; target enforcement,
  risk, valuation economics, affordability, fills, and writes remain in the
  shared fold and its output handlers.
- Facts become applicable only after both effective time and knowledge time.
  Preparation refuses any membership, trading-status or lifetime fact whose
  knowledge time is missing with `ledgr_fact_knowledge_missing`, before any
  run, sweep, precompute, walk-forward or inspection side effect (Cut 16
  decision 23). A missing knowledge time is assumed for these families only
  under `knowledge = "assume_effective"`, which fills it from the effective
  time and never replaces a supplied one (Cut 16 decision 32); corporate
  actions follow the known-when-effective rule in Point-In-Time Facts.
  A higher-precedence assertion that is effective but not yet knowable cannot
  shadow a lower-precedence tie. Future facts may change snapshot and descendant
  identity but must not rewrite earlier context, errors, features, or supported
  telemetry.
- A membership state is attributed to every set declaration of its winning
  clock group that asserts it (Cut 69 LDG-3456). A member cites the complete
  and partial sets that contain it with their asserting rows; an omission
  cites every tied complete set. The evidence IDs of a state are unique and
  in byte order, so a member asserted by one set cites its row and then its
  set (`fact:..|set:..`). Both resolvers, the reading
  one and the fold's prepared one, give the same attribution, and their
  remaining `set_id` and interval `fact_id` tie-breaks use byte order, never
  the session locale. Development builds before the Cut 64 format establish
  no membership-correspondence evidence.
- Declared-session decisions occur at declared session closes. Each
  non-terminal decision resolves execution-time facts and records accepted
  fills and events at the next declared session opening. Membership remains
  frozen from the decision; the terminal decision has no execution opportunity.
  Bar-native decisions occur at sealed bar timestamps and execute at the next
  bar pulse.
- New declared-session configs record `execution_timing_version = 2L` in the
  availability payload. It participates in canonical config identity,
  walk-forward descendant identity, sweep execution assumptions, and candidate
  reproduction keys. Bar-native configs omit the declared-session timing
  field and disclose their substrate clock separately.
- Every stored active config carries execution-timing version 2 and the
  `availability_open_v2` convention. A missing or different version is
  refused; no timing convention is inferred from stored rows.
- The provider and history preparation share the existing family resolvers as
  the only precedence implementation. Prepared lifetime state, including its
  terminal label, is stored as flat bitemporal segments over separate
  observation and knowledge clocks; membership and trading-status state is
  counted as such segments for the segment guard and is not stored, its facts
  being held once, in the provider execution plan (Cut 16 decision 22).
  Adjacent segments merge only when state,
  winning fact and reason all match; active, inactive, unknown and conflicting
  membership remain distinct, while family declaration and set completeness
  remain separate metadata.
- Preparation counts segments for every instrument and family, with one
  canonical two-clock count for every membership shape (Cut 16 decision 24),
  so a family is refused at its limit whatever its clock layout. The default
  limit is `max(4 * fact_count, 16)`; a declared experiment-level
  `segment_limit` replaces it and participates in config identity. Exceeding
  the limit never truncates: it raises
  `ledgr_history_segment_limit_exceeded` with the instrument, family, fact and
  segment counts, ratio and limit. Reads may move forward, backward or out of
  order without mutating shared storage or changing their answers.

<a id="contract-availability-context-and-state"></a>
### Context Planes And Strategy State

- Every context exposes `ctx$members` and the universe-aligned flat columns
  `ctx$member`, `ctx$held`, `ctx$buyable` and `ctx$holding_value`. The engine's
  private P2 view additionally carries `target_restricted`,
  `target_restriction_reason`, `priced`, `mark_age`, `risk_mark`
  and `mark_source`. `risk_mark` is the close a holding is valued and
  risk-checked at (`NA` without a permissible or frozen mark) and
  `mark_source` names it: `current_close`, `stale_close`, `frozen_close`,
  `expired_close` or `missing`.
  The decision axis Daxis is `ctx$universe` in its existing order. The
  allocation membership M is `ctx$members`; for a fact-free fixed basket this
  is the complete decision axis, while a declared-session axis may additionally
  contain held nonmembers.
  Context-mode helpers keep the full Daxis and apply eligibility as
  "Decision Axis And Eligibility" in the Strategy Contract states. An empty Daxis still invokes the strategy and
  accepts a named numeric zero-length target while preserving portfolio-level
  state. Empty M with nonempty Daxis is a holdings-only decision, not an empty
  portfolio.
- Strategy state is declared once through the experiment's flat typed
  `asset_state` and `portfolio_state` defaults. `ctx$state` is a pulse-frozen
  complete view: asset fields are named vectors aligned to the current decision
  axis and portfolio fields are typed scalars. Unknown reads, undeclared
  updates, type changes and malformed asset coverage fail with
  `ledgr_invalid_strategy_state`. Departed IDs are removed and newly visible or
  re-entering IDs receive their declared defaults.
- `ledgr_strategy_result()` returns a declared-field patch: omitted fields
  retain their values and a typed `NA` restores the field's declared default. A raw
  `state_update` is a complete replacement, so omitted fields restore defaults;
  `list()` restores all defaults. An omitted update retains state.
  `reset_state = TRUE` restores all defaults and cannot accompany a patch.
  Strategy memory is local to one fold invocation and is not persisted as a
  pulse checkpoint. A rerun of a nonterminal attempt restarts at pulse one from
  the declared defaults; a new walk-forward test fold applies its declared
  opening-state policy independently of that rule.

<a id="contract-availability-targets"></a>
### Execution And Target Semantics

- Compiled spot-FIFO admission is a preparation-time capability check: it
  admits a bar-native fixed basket with no runtime fact families and refuses a
  declared-session experiment with `ledgr_compiled_availability_unsupported`.
- Strategy targets may hold or exit a restricted ID.
  Unrestricted held nonmembers may also reduce without reversing sign.
  Post-risk targets must be zero or preserve the strategy target's sign while
  not increasing its magnitude. New or enlarged short exposure fails before
  any fill from that pulse is accepted; existing short quantities remain
  algebraically holdable and coverable without defining short financing.
- The two ctx-first target verbs share one sizing implementation.
  `ledgr_target_rebalance()` replaces the eligible allocation, subject to
  explicit `keep` and `index_leavers` decisions. `ledgr_target_adjust()` changes
  only named positions. Both return complete targets; raw full named numeric
  targets remain literal. Weighted rebalance requires `capital_base` when
  preserved or added exposure makes total and remaining equity differ.
  Weighted adjust defaults to total equity. `invest_fraction` applies to the
  chosen base. Preserved and added exposure is reserved exactly once.
- Unpriced members (Cut 10, LDG-2973). In a rebalance, an
  eligible member with a positive weight but no positive accepted current
  close is skipped for that rebalance: it keeps its current quantity, zero if
  unheld, and its weight is never redistributed. Let A be the chosen capital
  base, V the sum of `weight * invest_fraction * A` over priced positive-weight
  members and E the sum of `abs(quantity * risk_mark)` over held skipped
  members. Priced targets are `floor(s * weight * invest_fraction * A / close)`
  with `s = 1` when `V + E <= A` and `s = max(0, A - E) / V` otherwise, or,
  for an instrument with a fractional quantity step, the fractional rule
  below applied to the budget `s * weight * invest_fraction * A`. A held
  skipped member, or a preserved holding, without a finite mark fails with
  `ledgr_target_sizing_unavailable`. Each skip is written to the fold's
  per-pulse note slot and recorded as the instrument's decision diagnostic
  with reason `sizing_unavailable`, whatever the strategy does to the returned
  target; memory sweep candidates and walk-forward training keep these rows in
  their in-memory diagnostics only. The same skip rule applies on bar-native
  and declared-session clocks.
- Quantity steps (Cut 44, precision synthesis Section 3).
  `ledgr_experiment(quantity_step = )` names instruments of the snapshot with
  one of the steps `1`, `0.1`, ..., `1e-7`; an unnamed instrument, and every
  instrument by default, is sized in whole units by the formulas above, with
  no new check. Any other declaration refuses with
  `ledgr_invalid_quantity_step`. A step changes only the two native sizing
  verbs; a raw full named target stays literal, on the grid or not, and so
  does a risk-transformed target. Every printed quantity-step disclosure
  says that the steps govern the sizing verbs and that raw and risk targets
  stay literal; returned values such as `ledgr_experiment_plan()$quantity_step`
  keep the description alone. For an
  instrument with digits `d` let `n = 10^d`, `K = 2^52 - 2`,
  `g(k) = fl(k / n)`, `P` the close and `A` the instrument's budget (the
  scaled weighted value, or `add_value`). A weighted target is `g(k)` for
  the largest `k` in `[0, K]` with `fl(g(k) * P) <= A`. An `add_value` from
  holding `H` takes the largest `k` with `fl((fl(H + g(k)) - H) * P) <= A`
  and returns `fl(H + g(k))`, or `H` itself when that sum equals `H`. A
  budget of zero gives a zero weighted target or the unchanged holding. A
  positive budget with `fl(A / P)` above `fl(K / n)`, or not finite, refuses
  the whole call with `ledgr_quantity_step_out_of_range` (under
  `ledgr_invalid_strategy_result`); nothing is clamped and no sizing note
  is written. Budgets and the scale are computed once for a call that mixes
  whole-unit and fractional instruments. Sizing evidence keeps its fields and
  reasons in quantity units: a weighted `requested_quantity` is
  `requested_value / P` and its `pre_floor_quantity` is
  `fl(requested_value * s) / P`; for an add both are `fl(H + fl(A / P))`;
  `rounded_quantity` is the returned target. A collapsed held add keeps `H`
  with `sizing_rounded`. A positive fractional `add_value` from zero that
  collapses uses `sizing_rounded_to_zero_addition`; a zero budget retains
  its existing `sizing_rounded` reason. The fold's action tolerance
  (`sqrt(.Machine$double.eps)` units) is unchanged, so not every one-step
  change at every held position trades.
  `ledgr_pulse_snapshot(exp, ...)` sizes on the experiment's steps; the
  snapshot form sizes in whole units.
- Optional sizing basis (Cut 45, sizing-basis synthesis Sections 2 and 3).
  `ledgr_adjust_basis(ctx, instruments, capital_base, invest_fraction = 1,
  exit = NULL)` resolves one selective adjustment on a prepared pulse
  context before its weights exist, through the resolver both target verbs
  use. `instruments` are unique buyable decision-axis IDs, or the included
  IDs of an intact `ledgr_history_matrix` read from its metadata; no
  selected ID may be held short or be exited. Every other held position
  that is not explicitly exited keeps its exact quantity and its absolute
  marked exposure is reserved once, kept shorts included; exits reserve
  nothing. `budget` is `invest_fraction` times equity, or times
  `max(0, equity - reserved)` for remaining equity; with a positive budget
  `current_weights` are the selected marked values over it, unheld IDs 0,
  not normalized; a zero budget reads `NULL`. A held selected or kept
  position without a permissible mark refuses with
  `ledgr_target_sizing_unavailable`; a permitted stale mark values a
  holding. Preparation sizes nothing and writes no note.
  `ledgr_target_adjust(ctx, weights = , basis = )` sizes against that
  resolution once, with the arithmetic, price admission, unavailable-price
  guard, quantity steps and sizing evidence of the direct call; the weights
  name exactly the basis IDs. It refuses with `ledgr_invalid_adjust_basis`
  a non-basis, a basis from another pulse context (bound to the context's
  pulse lookup, so a later pulse and a second inspection context refuse),
  a differing weight set, any supplied `add_value`, `exit`,
  `invest_fraction` or `capital_base`, and a positive weight on a zero
  budget, before any target or note. All-zero weights give explicit zero
  targets and the bound exits. Without `basis`, or with `NULL`, both verbs
  are unchanged. A basis is not stored, serialized or carried to workers,
  and its budget is neither cash nor exit proceeds.

<a id="contract-availability-valuation"></a>
### Valuation And Terminal Outcomes

- Fresh and policy-permitted stale closes may value holdings and feed target
  risk through the separate risk-mark plane. Stale marks never become observed
  closes or execution prices. Held marks age on the declared venue-open-session
  clock, including during known inactivity. An exhausted mark follows the
  declared exhaustion choice before the next decision.
- Terminal triggers are distinct (terminal-outcomes synthesis Sections 3.1 to
  3.4). A modeled terminal disposition is eligible only for a held instrument
  with an effective and knowable `known_inactive` lifetime row whose
  `terminal_event` is nonempty, when no supported settlement fact resolves it
  and the declared policy does not refuse it. An empty label is never
  normalized to a reason; it stops `terminal_settlement_unsupported`. Labels
  match map keys byte for byte; ledgr interprets no vendor synonym.
- Settlement evidence runs first. A supported settlement fact pre-empts every
  modeled terminal choice. A scheduled corporate-action disposition row is
  evidence: it disposes at the permissible mark, or at the frozen last close
  when the holding is frozen. Only an explicit `last_mark` default, which uses
  the last observed close of any age, or `refuse` changes that; `haircut`,
  `write_off` and `frozen_terminal_position` never apply to it. A scheduled
  row is a precedence barrier: when its settlement is refused or has no usable
  mark, the run stops typed and the lifetime path does not dispose that
  holding on that pulse.
- Valuation-horizon exhaustion proves no economic event. It never creates a
  fill, a disposition, cash or a quantity change. Under `exhausted = "refuse"`
  it stops `valuation_horizon_exhausted` with affected IDs, age and last
  reference, and no frozen state exists. Under `exhausted = "freeze"`, a
  holding whose last mark crosses `max_sessions` freezes: quantity and cash
  are unchanged, its last close stays the risk mark, `mark_source` becomes
  `frozen_close` while age keeps increasing, it becomes target-restricted with
  reason `valuation_frozen`, and the next traded bar restores
  `current_close`. A holding with no mark at all still stops
  `valuation_horizon_exhausted`. A holding covered by an effective
  `known_inactive` row never freezes: a labeled terminal resolves under the
  terminal policy and an unlabeled one stops.
- A terminal reached while frozen consults `frozen_terminal_position` only
  when the matched choice needs a currently permissible mark
  (`last_permissible` or `haircut`). An explicit `write_off`, `last_mark` or
  `refuse` choice applies directly, and `haircut` is never a frozen fallback.
  A choice whose mark does not exist stops `terminal_mark_unavailable` with the
  accepted prefix; it never aborts the run.

<a id="contract-availability-affordability"></a>
### Affordability And Reason Codes

- Active affordability evaluates accepted cash-generating reductions first,
  then cash-consuming fills in C-locale stable-ID order against the fixed
  `1e-8` tolerance. Rejected sales fund nothing. Accepted fills remain emitted
  in decision-axis order, and recorded cash must reconcile with the virtual
  ledger without implying an intrapulse cash floor. The reconciliation row's
  typed projection records `virtual_final_cash`, the affordability scan's cash booked
  fill by fill in that priority order, and `recorded_final_cash`, the cash
  after the accepted fills booked fill by fill in event (decision-axis)
  order; the two are compared at that tolerance and may differ in the last
  bits. Its `cash_before` is the recorded cash less the pulse's summed fill
  cash effects (LR-03). A failed reconciliation stops at P3 as
  `affordability_reconciliation_failed` before any fill is applied; P5's
  cash equality refusal (`ledgr_affordability_reconciliation_failed`) and
  its non-finite reconciliation value refusal (`ledgr_config_non_finite`)
  stay in production with their classes and order, and the reconciliation
  row remains (LR-14).
- The durable availability reason-code vocabulary is closed for this schema.
  The table binds each exact token to its stage and public interpretation:

  | Exact reason token | Stage | Action / interpretation |
  | --- | --- | --- |
  | `decision_recorded` | decision | record an unrestricted decision |
  | `empty_public_domain` | decision | invoke the strategy on an empty axis; emit no targets |
  | `trading_halted` | decision restriction | allow hold or exit only |
  | `quotation_only` | decision restriction | allow hold or exit only |
  | `status_unknown` | decision restriction | allow hold or exit only |
  | `status_unknown_or_conflicting` | decision restriction | allow hold or exit only |
  | `lifetime_inactive` | decision restriction / terminal detail | allow hold or exit; never fabricate settlement |
  | `stale_mark_reduction` | risk | accept a reducing target evaluated with a permissible stale mark |
  | `stale_mark_pass_through` | risk | accept an unchanged target evaluated with a permissible stale mark |
  | `risk_mark_unavailable` | risk stop | preserve the accepted prefix and finalize incomplete |
  | `restricted_target` | target validation | raise the classed strategy-result failure |
  | `nonmember_exposure_increase` | target validation | raise the classed strategy-result failure |
  | `post_risk_inadmissible` | post-risk validation | raise the classed risk failure |
  | `short_exposure_unsupported` | target validation | raise the classed strategy-result failure |
  | `insufficient_cash` | execution | reject the cash-consuming fill |
  | `execution_bar_missing` | execution | record no fill; never carry a standing order |
  | `membership_changed_before_execution` | execution diagnostic | report the change without making membership an execution gate |
  | `final_pulse_no_execution` | execution | record no fill because no later execution pulse exists |
  | `affordability_reconciled` | reconciliation | apply accepted fills and record reconciliation |
  | `affordability_reconciliation_failed` | reconciliation stop | preserve the accepted prefix and finalize incomplete |
  | `valuation_horizon_exhausted` | valuation stop | under `exhausted = "refuse"`, or for a holding with no mark at all, preserve the accepted prefix and finalize incomplete |
  | `valuation_frozen` | valuation / restriction | under `exhausted = "freeze"`, carry the holding at its last close; hold or exit only, no transaction |
  | `valuation_freeze_exited` | valuation diagnostic | record that a frozen holding resumed, was exited or was disposed |
  | `terminal_disposition` | valuation | post one modeled `DISPOSITION` before the strategy decision |
  | `terminal_settlement_unsupported` | valuation stop | unlabeled or refused terminal; preserve the holding and never fabricate cash settlement |
  | `terminal_mark_unavailable` | valuation stop | the terminal choice needs a mark that does not exist; preserve the accepted prefix and finalize incomplete |
  | `corporate_action_cash_refused` | valuation stop | the policy refuses a held corporate-action cash settlement (`cash_amount` or `cash_posting = "refuse"`); post nothing, preserve the accepted prefix and finalize incomplete (Cut 12 LDG-2997) |
  | `corporate_action_quantity_refused` | valuation stop | the policy refuses a held quantity effect or unmodeled fact (`unsupported_quantity = "refuse"`); preserve the accepted prefix and finalize incomplete (Cut 12 LDG-2997) |
  | `fold_exception` | error | finalize failed after the fold transaction rolls back |

  An uncomplicated accepted fill has an empty reason code.

## Persistence Contract

<a id="contract-persistence-connections"></a>
### Connections And Cross-Connection Durability

- ledgr-owned DuckDB drivers explicitly use session-local extension and secret
  storage when the installed DuckDB exposes that control. This avoids shared-home
  startup notices on affected versions without suppressing package messages,
  warnings, errors, or rendered example output. Older DuckDB versions retain their
  native driver behavior.
- On every connection opened by `ledgr_store_open()`, before store creation or
  validation, ledgr adds Roaring to the database instance's disabled
  compression methods, preserving other exclusions; this also affects joined
  caller connections, is not restored at close, and failure to apply it fails
  the open.
- Three DuckDB settings change what a statement means and are instance-wide
  unless a connection sets its own: `default_order`, `default_null_order` and
  `default_collation` (Cut 70 LDG-3459). Under supported use none of them
  silently changes economics, chronology, identity, membership, write scope,
  stored values, recovery or the reading of retained evidence.
  - **Pin.** On every connection `ledgr_store_open()` opens, right after the
    Roaring statement and before any store read, ledgr sets the three for
    that session only (`ASC`, `NULLS_LAST`, empty collation). A peer on the
    same instance keeps its own values. `ledgr_db_init()` returns its
    connection with the three session values reset, following the instance.
  - **Check.** The store gate reads the three values in its one statement.
    After its format refusals it refuses any other value with
    `ledgr_duckdb_setting_unsupported` (also `ledgr_invalid_con`), carrying
    `setting` and `value`. Accepted: `ASC` or `ASCENDING`; `NULLS_LAST` only;
    the empty collation, not an explicit `binary`. Refusals that run before
    the gate keep precedence; an argument refusal that runs after it follows
    the settings refusal.
  - **Before an effect.** A setting left changed during a call is refused by
    one further check before `ledgr_snapshot_list()`,
    `ledgr_snapshot_info()` and `ledgr_validate_schema()` return, before
    `ledgr_snapshot_seal()` returns an already sealed hash, before it
    commits, and before recovery commits (`ledgr_state_reconstruct()` and a
    resumed `ledgr_run()`), whose transaction then rolls back with nothing
    published. A settings refusal never marks a snapshot `FAILED`: a seal
    failure with a refused setting in force leaves the snapshot `CREATED`
    and raises the settings class with the seal error as its parent.
  - **Boundary.** Code that changes and restores a setting between ledgr's
    statements to get past these checks is outside the guarantee.
- Runner-owned DuckDB write connections must issue `CHECKPOINT` before
  disconnect/shutdown when a later fresh connection is expected to read the
  same database file.
- Cross-connection read-back is part of the persistence contract: completed
  runs and their `ledger_events` and `equity_curve` rows must be visible from a
  newly opened connection. Runtime feature values are ephemeral and are not a
  durable result table.

<a id="contract-persistence-current-format"></a>
### Current Store Format
- Session v4 stores typed metadata and one ordered `walk_forward_grid`
  membership per admitted effective pair with its label. Each member has
  a strategy and feature root in the bounded parameter relation, including
  empty records. The ordered storage binding protects labels, strategy
  hash and pairs. Only the byte-sorted pair set contributes grid identity.
  Committed test runs still own the settings they executed.
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Registration writes `runs.snapshot_id`, `snapshot_hash`, `snapshot_source`
  and `snapshot_locator` once with config and config hash. The ID, root and
  kind are required. The locator is NULL for embedded runs and an absolute
  file path for external runs. Public creation is always embedded. Only
  the private runner accepts a distinct, explicit external source.
  Durable config omits both `db_path` and `data.snapshot_db_path`. Neither
  location nor source kind changes execution identity. Check the recorded
  ID and root against decoded fields, never by hashing a rendered record.

- After preparation and before the first pulse, `run_features` records one
  row per resolved feature of a committed run on either clock. The key is
  run ID and feature ID. Preparation supplies kind (`native`,
  `verified_adapter` or `custom`), history class, required fields and
  input-carry family. These rows add no config or snapshot identity.
  A matching completed ID preserves them. Opening stored results needs
  neither provider nor strategy. The rows establish preparation, not which
  values a strategy read. They contain no per-pulse values or display text.
- `ledgr_run_preparation(snapshot, run_id)` joins those rows to the checked,
  hydrated definitions by concrete feature ID. A complete set has one row
  per definition ID, the matching run ID, each required field present and
  ordered `required_fields` identical to the declaration. No declarations
  and no rows returns typed zero rows on every status. Contradictory rows
  refuse with `ledgr_invalid_run` on every status. With declarations,
  CREATED reports `ledgr_run_preparation_unavailable` even with a complete
  set. RUNNING and FAILED report the same condition when rows are absent.
  DONE and INCOMPLETE with declarations and no rows refuse with
  `ledgr_invalid_run`. A complete set on RUNNING, FAILED, DONE or INCOMPLETE
  returns the recorded evidence with its run status. `provider_version`
  comes from the hydrated definition's recorded parameter. `provider_attested`
  is true when the registration record lists the ID for a provider, including
  adapter closures certified as custom. It is false for unverified provider
  parameters and for definitions without provider parameters. The reader loads
  no provider. `ledgr_run_info()`
  points to the reader without calling it.
- Session list (Cut 58, LDG-3431). `ledgr_walk_forward_list(snapshot)`
  returns a `ledgr_walk_forward_sessions` tibble of the sessions whose
  snapshot hash is the snapshot's, ordered by `created_at_utc` and then
  `session_id`, both descending: `session_id`, `snapshot_hash`, `status`,
  `opening_state_policy`, `selection_metric` (`NA` without a criterion),
  UTC `created_at_utc`, integer `n_folds` from one grouped count (`0L`
  without folds, counted over this snapshot's sessions only) and logical
  `invalid_evidence`. It validates session headers only and reads no scores,
  grid, runs or linked runs. A header that fails validation keeps its row,
  flagged; a shown field is missing only when it cannot be read (status or
  criterion outside its domain; opening policy outside its domain,
  contradicting the cold-start flag or unbound by a verified identity), and
  readable fields keep their values. Other sessions list normally and opening
  the flagged session still refuses. No sessions give typed zero rows.
- Experiment-store schema 137 is the sole current store schema. It binds
  the grouped run versions record, snapshot hash rule 6 and diagnostic codec
  rule 4. It also binds the withholding of annualized return, volatility
  and Sharpe ratio when performance is explicitly incomplete. It retains
  the typed `ledger_events` columns
  bound by the accounting contract, and retains the canonical
  strategy-schedule declaration and hash in `run_provenance` and
  the compiled decision-pulse and scheduled-skip counts to `run_telemetry`;
  readers recover and verify the declaration rather than inferring it from
  diagnostics. The store fingerprint also binds
  `ledgr_diagnostic_codec_rule_version`. Physical diagnostic residuals,
  compact clean-fill pairs, certified pulse decision headers, exact position
  anchors, logical coverage and exact run summaries form the sole current
  diagnostic representation under codec rule 4. Missing or inconsistent
  evidence refuses; older representations have no compatibility reader. It
  stores no
  `walk_forward_folds.hydration_start_utc` column, and its sealed
  corporate-action provenance distinguishes assumed from evidenced knowledge
  (Cut 17 LDG-3085). Neither `runs` nor `run_telemetry` has an
  `execution_mode` column (LR-12). Saved sweeps persist both scoring bounds.
  Schema 136 and earlier stores are older stores. One opener and
  one gate compare the schema version and typed bindings before any
  package-owned persistent read or write. `mode = "create"` may initialize an
  empty file transactionally with the marker written last. Persistent
  objects in other schemas, sequences, types and macros count as content.
  Temporary objects and attached databases do not. Every non-empty
  older, newer, unmarked, invalid or fingerprint-mismatched store refuses with
  `ledgr_store_rebuild_required`. The current DDL is defined once, validation
  compares normalized DuckDB catalogues, and no migration path is supported
  before the first CRAN release.
- Runtime schema creation and validation must not write data rows in ledgr
  tables. They may create current DDL and inspect DuckDB metadata to verify
  table shape and constraints, but must not prove constraints by writing
  invalid probe rows into ledgr tables.
  Constraint enforcement belongs in isolated tests with disposable database
  connections.
- Current stores carry normalized point-in-time fact and quarantine evidence.
  Existing sealed snapshots retain their stored hashes and are never resealed
  in place.

<a id="contract-persistence-fold-evidence"></a>
### Fold Evidence And Early Exit
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Availability-aware direct runs preserve one logical decision trace row per
  invoked axis ID plus ordered risk, execution, reconciliation, and stop
  evidence. Exact current-close clean fills may use certified compact pairs.
  Clean holds may be represented by pulse decision headers and exact final
  book-net anchors; every unproved field or path remains physical residual
  evidence. Headers certify presence, axis extent, omitted-hold count and
  sequence interval. Each header also stores `member_digest`: the SHA-256
  digest of the ordered member list handed to the strategy at that pulse,
  taken before the callback (the configured vector on a fixed universe; the
  empty list where no instrument is a member; held nonmembers are cells but
  not in it). The digest is lower-case hex over `ledgr:membership-axis:1`, a
  line feed and, per ID in order, the decimal length of its UTF-8 bytes, a
  colon and those bytes. A sink that keeps no trace digests nothing. Every
  reconstruction of the decision axis is compared with it: whole-trace
  validation in its axis statement; each read that generates holds, in its
  own statement: a full or filtered history, a point read also when a stored
  decision answers it, and such a read whose filters select no row; the
  availability views at committed headers; and recovery. A difference refuses
  `ledgr_diagnostic_corrupt` with the run and the pulse. The comparison proves
  that a reconstruction names the list the producer handed over, in its
  order, an equal-width substitute included. It assumes intact producer
  evidence and correct capture and checking: an answer wrong in both
  resolvers alike is the tie rule's and the authority witnesses' subject, and
  a coordinated rewrite of evidence and facts is outside it. The validation
  and read statements compare text keys by bytes and name their sort
  directions; they do not follow the session's collation or sort settings.
  Anchor keys cover all accepted position-affecting ledger
  boundaries, including openings, uniquely and without unexplained extras.
  Whole-trace production validation before fold commit and before diagnostic
  reads checks stored association/order, interval coverage, axis-conditioned
  finite closes, anchor completeness and ledger consistency within the cut's
  fixed arithmetic-derived bound. It neither generates holds nor recomputes
  anchors. Scheduled skips, stops and errors remain physical. Missing,
  duplicated or corrupt evidence refuses `ledgr_diagnostic_corrupt`; absence
  never means hold. Producer summaries preserve the exact terminal reduction
  values and order. The summary binds the producer's keyed reconciliation
  columns. Validation checks the ordered projection and residual kinds.
  Keep all six amounts and basis at the existing sequence. Error classes
  retain order. Stops associate contributions by instrument identifier.
  Expected valuation exhaustion, unavailable risk marks, unsupported terminal
  settlement, and reconciliation stops return through the normal fold
  transaction and finalize as `INCOMPLETE`, preserving only accepted prefix
  economics. For n valued pulses, decoded stop rows must agree with the
  completion reason and stage at pulse n + 1 for valuation, or pulse n for
  risk and affordability. Unexpected fold exceptions remain `FAILED`, roll back the fold
  transaction, and record error diagnostics only after that rollback.
  A nonterminal attempt may retain its evidence until the next invocation.
  Before rerunning, ledgr validates identity, snapshot trust and any terminal
  completion evidence, then atomically replaces all derived attempt output and
  restarts from pulse one. Evidence from two attempts is never mixed.
- An instrument's decision row records the strategy's target in `target`
  and `target_before_risk`, the risk-transformed target in
  `target_after_risk` (missing when the pulse stopped before the risk chain
  ran), and the pulse-start holding, not zero, in `quantity`,
  `position_before` and `position_after`, also when the strategy requested
  its current holding (LR-01, LR-23). Only an exact clean form may use the
  implicit codec: a clean hold or clean decision/fill pair needs a
  transformed target equal to the strategy target, a finite current-close
  mark of age 0, the plain `decision_recorded` reason and no stale-mark risk
  row for its instrument. A decision the risk chain changed, or one on a
  stale, frozen, expired or missing mark, with a restriction reason or with
  `sizing_unavailable`, stays an explicit physical row (LR-23).
- Each actionable decision (post-risk target differing from the holding by
  more than `sqrt(.Machine$double.eps)`) on a pulse without an execution
  opportunity (the final pulse, unless a continued carry window executes it)
  writes one `execution` row with outcome `no_fill` and reason
  `final_pulse_no_execution`: the post-risk target in `target` and
  `target_after_risk`, the strategy target in `target_before_risk`, the
  holding in `quantity`, `position_before` and `position_after`, and no
  price or execution time (LR-02).
- Early exit (Cut 10, LDG-2975). On an admitted attempt, an invocation that
  ends by an error or an interrupt condition without having written a terminal
  status records the row `FAILED`, with the condition's message or
  `Run interrupted before completion.` as `error_msg`, and the condition still
  reaches the caller. This applies to rows that are `CREATED`, `RUNNING` or
  already `FAILED` from an earlier attempt; `DONE` and `INCOMPLETE` rows are
  never changed. A `CREATED`, `RUNNING` or `FAILED` row with matching
  identity and no committed completion starts a fresh attempt at pulse one
  after the atomic replacement described above. Opening positions are posted
  exactly once in the new attempt.
  Corporate-action entitlement therefore binds exactly as a fresh fold: the
  position after every event at or before the pulse before the entitlement
  pulse, so a fill executed at the entitlement session's open is not
  entitled; an entitlement on the run's first pulse binds the opening
  positions. The acquisition and spin-off composition in
  `summary(bt, what = "actions")` counts the same way and, like the fold,
  binds no fact entitled before the run's first pulse or after the last pulse
  it processed (an INCOMPLETE run's stop pulse, whose facts the fold binds
  before it stops) (Cut 12 LDG-2993). An
  availability run whose invocation values no pulse (a stop on its first
  pulse) still finalizes through its equity prefix and stores no fabricated
  equity row. An interrupt inside the durable fold
  transaction
  rolls the transaction back and is then re-raised, so the invocation ends
  `FAILED` rather than finalizing the rolled-back pulses as a completed run.
- The fold writes no store during the pulse loop and makes no partial
  persistence promise. The fold transaction remains the durable atomicity
  boundary: an unexpected exception during the loop or the terminal transfer
  rolls back every row of that invocation, including batches already
  transferred, preserving the original condition, and a failed in-memory
  sweep candidate exposes none of its rows to another candidate.

<a id="contract-persistence-completion-evidence"></a>
### Completion And Resume Evidence
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- One nullable completion belongs to each sweep candidate by sweep ID
  and candidate row, or walk-forward evaluation by session ID, fold
  sequence, window and candidate key. Only the metric name and value
  extend that key on score rows. Every metric must reference exactly
  one evaluation. Every recorded evaluation has each registered metric
  exactly once (currently nine rows), including after failed scoring.
  After checking links independently, reject missing rows with
  `ledgr_walk_forward_evidence_invalid` on open, both by-ID readers
  and extraction, including through an existing locator. No training
  run is required. The recorded test run owns its terminal result.
- Expose the [20 completion fields](rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#completion)
  in order after `status`. Completion and scoring status are distinct.
  No completion means FALSE availability and typed missing payload.
  A present record has a logical `assumptions_available`. A missing
  extension leaves its five fields missing. Ordered affected IDs distinguish
  unknown (`NA_character_`, absent completion only) from known none
  (`character(0)`). A returned test must agree with the committed run
  on stopped IDs, assumption availability and all five flags. Preserve
  zero values, partial intervals, UTC timestamps and exposure evidence.
  Reject inconsistent saved completion with `ledgr_sweep_invalid_completion`.
- On both clocks, `DONE` and `INCOMPLETE` completion rows are terminal
  evidence. Repeating an achieved `INCOMPLETE` run ID verifies identity and
  validates the exact stored equity timestamp prefix and recorded stop
  diagnostic before returning without invoking strategy code, deleting a
  tail, changing status, or rewriting projections. A `RUNNING` or `FAILED`
  row with valid committed completion evidence performs finalization only and
  commits the intended terminal status without replaying the fold or
  duplicating evidence. Both publication entry points use the same
  [recovery transaction](#contract-result-reconstruction). A refusal
  during publication leaves the prior status and error intact. Malformed
  or inconsistent completion bounds fail closed with
  `ledgr_run_terminal_evidence_invalid`.
- Availability-aware selection evidence retains its five compact flags
  independently of focused run completion. Freeze and terminal
  state is never stored as separate accounting state. Freeze entry and exit
  are diagnostics; a restarted attempt rebuilds the frozen set from sealed
  bars, facts, policy identity and its fresh ledger events. Memory, durable
  reopen and a restarted interrupted attempt therefore agree on events,
  equity, diagnostics and summary fields.

<a id="contract-persistence-durability"></a>
### Constraint Metadata And Artifact Durability

- DuckDB constraint metadata is an introspection contract. If a runtime
  validator or create-side compatibility check cannot interpret expected
  constraint metadata, it must fail loudly rather than mutate user rows or
  silently recreate durable tables.
- Completed run artifacts are durable when `ledgr_run()` returns. User-facing
  `close(bt)` and `ledgr_snapshot_close(snapshot)` calls are resource-management
  tools for long sessions and explicit opens; documentation must not frame them
  as data-loss prevention. Public result readers are eager and do not require a
  cursor cleanup lifecycle.
- A durable `ledgr_backtest` handle is a locator identified by its `run_id` and
  `db_path`. `close(bt)` releases resources owned by that handle without
  deleting evidence or changing locator identity. Later reads may use the
  closed handle, or a new session may reopen the snapshot and completed run
  with `ledgr_snapshot_open()` and `ledgr_run_open()` without executing the
  strategy, recomputing fills, or writing persistent rows.
- User-facing metadata mutations such as run labels, archives, and tags promise
  immediate fresh-connection visibility. They must use strict checkpointing or
  an equivalent durable-read guarantee before returning.
- Best-effort checkpointing is reserved for cleanup paths where a secondary
  checkpoint error would mask the primary run or cleanup error. It must not be
  used as the only durability mechanism for public mutating APIs.

<a id="contract-persistence-snapshot-workflows"></a>
### Snapshot Workflows

- CSV snapshot workflows must survive close and reopen:
  `ledgr_snapshot_from_csv()` followed by `ledgr_snapshot_open(verify = TRUE)`
  must preserve hash verification, seal-time metadata, and subsequent
  `ledgr_run()` execution. `ledgr_snapshot_create()` and
  `ledgr_snapshot_seal()` remain public and keep their CREATED and SEALED
  status rules.
- Public experiment-store APIs are snapshot-first. A `db_path` appears
  in normal workflows only at snapshot creation or snapshot loading.

<a id="contract-persistence-run-discovery"></a>
### Run Discovery And Summaries
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Run list and info report the registered `snapshot_hash`. In list,
  `snapshot_source` (character) and `snapshot_evidence_invalid` (logical)
  precede `schedule_evidence_invalid`. In info they precede completion.
  TRUE signals a missing or inconsistent config ID or root, unreadable
  config where otherwise listable, or a missing, unsealed or mismatched
  embedded header. FALSE requires a matching embedded sealed header.
  A consistent external record yields typed NA even with a same-ID local
  snapshot. Do not expose a locator, contact the external source, verify
  market rows or decode the trace. Print distinguishes invalid evidence
  from an unchecked source. Preserve independent schedule refusals.
- After missing-ID and non-DONE handling, `ledgr_run_compare()` refuses
  all selected mismatches together by run ID with
  `ledgr_run_snapshot_mismatch`. Unchecked external rows remain eligible.
- Codec 2 discovery checks coverage and the stored summary hash. Damaged
  coverage refuses the listing and names the run even without freezes. Stopped
  IDs come from nonempty stored IDs in first diagnostic sequence order.
  Only held frozen decisions and marked valuations enter the frozen
  reducer, in instrument and time order. Notices contribute nothing.
  A held frozen decision without matching equity counts a session but
  supplies no weight.

- `ledgr_run_list()` and `ledgr_run_info()` are read-only experiment-store
  discovery APIs. In a current store, row absence for unfinished telemetry is
  missing/`NA`, not corruption.
- Configuration, metric context, source identity and dependency versions
  occupy distinct bound records in the typed node relation. Run registration
  publishes them with the parameter owners in one transaction. Restoration
  checks the owner's binding and each independent identity before use.
  An omitted metric option resolves at registration. A missing stored
  context, including a missing binding, hash and version together, refuses
  with `ledgr_invalid_metric_context`. An explicit reporting override
  still uses its own settings. Recovery checks the committed preparation,
  metric and version records before publishing an interrupted attempt.
  Live, moved and reopened `bt$config` and `info$config` contain the same
  research fields. Runtime paths remain on handles and source bindings.
  Inventory uses header projections without hydrating those records.
  Compare preparation `required_fields` as ordered OHLCV lists against the
  concrete declarations. The field list must be nonempty and unique.
- The run inventory includes a `strategy_schedule` list column,
  `schedule_hash`, `decision_pulse_count`, and `scheduled_skip_count` columns.
  `ledgr_run_info()` exposes the verified declaration
  as `strategy_schedule`. For a scheduled completed (`DONE` or `INCOMPLETE`)
  run, `ledgr_run_info()` and `ledgr_run_open()` require both provenance fields, exact agreement with
  the recorded configuration, and finite
  non-negative integer counts; missing, malformed or inconsistent evidence
  refuses with `ledgr_schedule_identity_mismatch` rather than hiding the
  schedule or printing unknown counts. Failed and unfinished scheduled runs
  keep verified schedule provenance but may expose missing counts so
  `ledgr_run_info()` can report their status and original error.
- `ledgr_run_list()` preserves stored schedule evidence and flags row-local
  `ledgr_schedule_identity_mismatch` findings in the logical
  `schedule_evidence_invalid` column, before the completion/valuation tail.
  Healthy and corrupt rows remain discoverable together. Print names flagged
  runs even if their rows are not printed. This is not a validation
  certificate: store-level refusals and unrelated errors still propagate.
- `ledgr_run_list()` appends the recorded completion projection in this order:
  `completion_evidence_available`, `completion_status`,
  `requested_start_utc`, `requested_end_utc`, `achieved_start_utc`,
  `achieved_end_utc`, `stop_reason`, `last_fully_valued_ts_utc`,
  `last_executed_ts_utc`, `complete_performance`, and
  `affected_instrument_ids`, then the valuation flags `valuation_state`,
  `frozen_instrument_sessions`, `max_frozen_equity_weight`,
  `frozen_at_end_value`, and `assumed_terminal_outcomes`, read from stored
  diagnostics in grouped queries. Status does not gate real completion evidence,
  including evidence retained by a `FAILED` run. Missing evidence stays typed
  unknown. The affected-ID list column distinguishes unavailable, known-empty,
  and known sets. Inventory printing places completion beside raw metrics.
  Print the achieved-prefix footer once when the supplied `status` column
  contains `INCOMPLETE`, after filtering and before print truncation.
  Missing values and an absent column supply no match. A `FAILED` run with
  retained `completion_status` of `INCOMPLETE` keeps its evidence but does
  not itself trigger the footer.
- `summary.ledgr_backtest()` follows recorded completion evidence rather than
  run status. When complete performance is false, the metrics heading names
  the achieved window, total return and maximum drawdown remain visible as
  prefix-only evidence, and annualized return, annualized volatility, and
  Sharpe ratio are withheld with an explanation. Complete performance keeps
  the established metric content and order. `ledgr_compute_metrics()` follows
  the same completion evidence: those three fields are `NA` with a `withheld`
  attribute and print as withheld, and total return and maximum drawdown stay
  (Cut 12 LDG-3003). The same [disclosure policy](#contract-result-standard-metrics)
  applies to sweeps and both walk-forward windows.
- `print.ledgr_run_info()` presents status and any recorded completion evidence
  before identity and telemetry fields without removing any field from the
  record. Neither the run list, run info, run comparison nor their prints
  carries an execution mode (LR-12).
- The backtest summary labels `n_trades` as `Closed Trades`, because that
  statistic counts closed trade rows rather than fill rows. The computation is
  unchanged.
- `ledgr_run_info()` exposes the committed run's `risk_chain_hash` by reading
  recorded config identity. Current configs always carry the field; inspection
  must not infer a plan, substitute current experiment state, add a top-level
  `risk_plan_json` field, execute recovered strategy code, or write persistent
  rows.

<a id="contract-persistence-telemetry-and-recovery"></a>
### Telemetry And Recovery

- Completed and failed runs persist compact `run_telemetry`: `status`,
  elapsed seconds, pulse count and the decision-pulse and scheduled-skip
  counts. Detailed telemetry remains session-scoped through
  `ledgr_backtest_bench()`: the run's preparation, loop and finalization
  clocks (`t_pre`, `t_loop`, `t_post`), one value each per run. The fold
  records no sampled per-stage clocks (LR-27).
- A failure after the fold has committed but before equity and `DONE`
  finalization records `FAILED` with the original error. Valid committed
  completion evidence permits publication recovery without strategy execution,
  after the committed decision trace has been validated as
  [State Reconstruction](#contract-result-reconstruction) requires;
  if completion is absent the next admitted execution atomically replaces
  derived attempt output and restarts the same run identity from pulse one.
  It must not mix attempts, and
  its ordered economic evidence must equal a clean run.
  Best-effort failed telemetry must not mask the original error; successful
  `DONE` finalization of a fresh fold precedes non-transactional telemetry
  persistence. Recovery publishes status telemetry in its transaction.
- Infrastructure-owned temporary names used by snapshot ingestion and eager
  result reads must preserve the caller's `.Random.seed`, including its
  absence, and must not change the caller's next random draw.

<a id="contract-persistence-run-lifecycle"></a>
### Run Open And Metadata Lifecycle
- Publish and replace the entire admitted grid, header, folds, evaluations
  and scores atomically. Check the grid hash and session ID on publication.
  Include unsuccessful and unscored alternatives on every published
  session, even before a first fold completes. A pre-session refusal
  publishes nothing. A selected test lookup or open refusal at any fold
  leaves the prior publication intact, including native grid owners and
  nodes. A write failure rolls the entire replacement back. Release all
  acquired test handles, including earlier folds, when a result cannot
  reach its caller. Keep borrowed stores open.
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Reopen checks the registered snapshot ID and root against the config.
  Embedded DONE additionally requires a matching sealed header before a
  handle is returned. A disagreement raises `ledgr_run_snapshot_mismatch`.
  This local check does not require the current hash rule or market proof.
  Walk-forward session inspection checks each test run against its own
  config, embedded source and the session identity.

- On a repeat, reconcile the requested identity, snapshot ID, source kind,
  locator and metric context before changing the attempt. A conflict raises
  `ledgr_run_hash_mismatch`. Check the expected root and source fact
  knowledge before registration or reuse. A failed source proof marks only
  a matching unfinished attempt FAILED. This live admission rule also
  applies to a RUNNING or FAILED row with committed completion. It precedes
  publication. A refusal in the publication transaction or anywhere in
  store-only reconstruction writes nothing. A knowledge refusal changes
  nothing.
  DONE returns after admission. INCOMPLETE repeat and reopen validate the
  exact committed prefix against the bound calendar without rewriting it.

- `ledgr_run_open()` returns a `ledgr_backtest` handle for terminal `DONE` and
  `INCOMPLETE` runs on either clock. For INCOMPLETE, bind and prove the
  recorded snapshot before deriving the calendar. Require intended bounds
  and the exact ordered equity timestamps through the last fully valued
  pulse, or an empty prefix before the first valuation. Check the
  [recorded stop](#contract-persistence-fold-evidence). Opening never
  executes strategy code, recomputes fills or repairs persistent evidence.
- `ledgr_run_label()` and `ledgr_run_archive()` mutate only run metadata.
  They must never rename `run_id`, delete artifacts, or change experiment
  identity hashes. Archive is non-destructive and idempotent.
- Run comparison, run tags, and strategy-source recovery are available. Hard
  delete is not available and must not be documented as such.

<a id="contract-native-parameter-identity"></a>
### Native Parameter Identity

Schema 137 binds parameter value, identity encoding and candidate seed
rule 1. Run identity, feature preparation, sweep persistence, grid identity
and candidate draws use the constructed records. Pulse draws retain rule 2.

- Parameter rule 1 implements [construction and direct capture equality](rfc/rfc_native_representation_v0_2_3_synthesis.md#31-admission-and-construction--q1).
  Count the root and NULL children toward 65,536 nodes. Sum atomic leaf
  lengths through 16,777,216 elements. Bound the total number of factor
  levels separately at 16,777,216 per record. List depth starts at zero and ends
  at 16. Rebuild names and levels separately. Root keys sort by unsigned
  UTF-8 bytes. Convert declared Latin-1 as R does. Reject bytes 81, 8d, 8f,
  90 and 9d (hex) in that encoding because their translation varies across
  platforms. Captured data is a value, so a captured list keeps its order.
- Before calling research code, construct strategy, feature and direct
  indicator arguments as records. Both indicator callbacks receive the
  same sorted settings. Keep nested order, type, names and signed zero.
  Keep all strategy fields unchanged after construction. A schedule or
  risk rule strips a scalar name only on its own copy. In the feature
  record strip that name only on keys used exclusively by registered
  scalar constructors. Unused fields remain. A factory reads the strategy
  record. Reject invalid arguments and direct data captures before
  calculation, dispatch or registration, preserving the condition and path.
  An indicator capture must already have the observable constructed value.
  Static code signatures and constructor-owned data identities stay distinct.
- Config rule 9 binds the role fingerprints, including definition settings.
  Resolved bundle IDs use the first eight hex digits of the rule 1
  `ledgr.bundle` envelope over constructor and resolved arguments.
  Literal alias arguments preserve type. Precompute checks the effective
  pair for each label and checks the resolved definitions separately.
  On run conflict `ledgr_run_hash_mismatch` gives differing parameter
  paths and kinds without values. Repeated sibling names use ordinals.
- Encoding rule 1 pins the [XDR v2 body](rfc/rfc_native_representation_v0_2_3_synthesis.md#32-private-writer--q2)
  after the 14-byte header. Hash it with SHA-256. Check the digest interface
  and independent vectors before the first identity use in each process.
  Refuse an unsupported writer. Never persist the serialized object.
  The parameter envelope is an unnamed list of `"ledgr.parameter"`, `1L`,
  one of `"strategy"`, `"feature"`, `"indicator"` or `"capture"`, and the
  constructed value.
- [Candidate seed rule 1](rfc/rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4)
  takes the normalized master seed and the two raw fingerprints. Preserve
  both NULL slots on sweeps. Unseeded candidates keep a missing integer.
  The parent owns derivation. No rule here changes pulse draws.

<a id="contract-native-parameter-storage"></a>
### Native Parameter Storage

The private storage boundary implements [native Section 3.4](rfc/rfc_native_representation_v0_2_3_synthesis.md#34-parameter-relation--q3).
Run, sweep and promotion owners are live. Intermediate stores remain disposable.

- Within the owning transaction, write one header per owner kind, parent
  ID, member ordinal and role to `parameter_owners`. Bind that key, the
  expected fingerprint and both counts under `ledgr.parameter_owner` rule 1.
  Store one typed row per node in `parameter_nodes`, including empty roots.
  A run owns its test inputs. A definition can serve several candidates.
  Neither folds nor aliases own extra copies.
- Read only requested keys in the run catalogue. In one consistent read,
  check headers and actual node, label, level and payload sizes in SQL
  before fetching values. Check the six structural rules before rebuilding
  through the constructor. Match both the header and the parent's expected
  fingerprint. Refuse missing or corrupt evidence with
  `ledgr_parameter_evidence_invalid` and the applicable integrity class.
  Never infer empty settings, evaluate code or repair the store on read.
- Commit the admitted map and requested result order separately on
  `sweeps` before projection. Each has a count and a rule 1 digest under
  `ledgr.sweep_map` or `ledgr.sweep_saved`. Bind positions, original rows,
  labels, both fingerprints, resolution, declarations and ordered definition links for
  the map. Bind positions, map links, IDs, both fingerprints and seeds for
  the saved view. Verify both orders and memberships before returning
  results. A mapping-only candidate owns both inputs.

<a id="contract-native-sweep-inputs"></a>
### Native Sweep Inputs

- A generated label is `c` and the first seven lowercase hexadecimal digits
  of the encoding-rule-1 pair hash of
  `list("ledgr.candidate_label", 1L, strategy, feature)` after construction,
  before experiment-specific scalar normalization; a component grid row
  pairs with an empty other side. Only a label whose seven digits repeat
  another generated label or equal an explicit label in the same grid grows,
  to the shortest prefix unique in that grid. The grid marks its generated
  labels so `ledgr_grid_add_baseline()` and crossing re-resolve them.
  Retain explicit labels; duplicates refuse. An omitted or NULL named side
  is an empty record.
  Rectangular inputs retain the stricter candidate evidence rules.
- The parent constructs both effective records and checks their fingerprint
  pairs. A matching pair requires equal values, including signed zero.
  Refuse duplicates with `ledgr_duplicate_effective_candidate` naming both
  rows. Unequal values under equal fingerprints are an internal error.
  Complete factory admission before candidate work or writes. An invalid
  parameter or capture aborts the grid regardless of continue-on-error.
  Precompute also checks label alignment and the resolved definitions.
- Candidate rule 1 binds scope, master seed and the pair. Walk-forward also
  binds fold sequence and train or test role. Grid v2 hashes the radix-sorted
  fixed-width hexadecimal pairs. Labels, row order and other execution
  choices stay outside draw identity. Workers receive the actual seed.
- Saved sweep 10 stores each effective pair under its complete map position.
  Qualify definition ordinals by sweep. Separate sweeps may use the same
  concrete ID with different settings. Within a sweep, share a definition
  across aliases and refuse distinct definitions with the same concrete ID.
  Retain the full map on subsetting, including omitted rows.
  Bind to the original candidate row, check saved positions before sorting,
  then return saved rows in ascending original order. Public open reads
  data only. It never needs a factory.
- Store the sweep's universe, cost and risk plans, scoring settings,
  execution assumptions, strategy evidence and definition references
  in bound records. Project retention fields directly for listing.
  `strategy_record` and `reproducibility_level` describe the parent.
  Strip the readable record with the source on candidate extraction.
  Reopened warnings keep ordered class vectors and messages as data.
  Distinguish disabled retention from a retained empty table.
- Only a failed resolution with its diagnostics may lack a feature-set
  hash. Preserve both input records and both hashes in that case. Resolved
  empty sets and failures after resolution retain their feature-set hash.

<a id="contract-native-run-parameters"></a>
### Native Run Parameters

- Register both run roots and every definition in stored order with the
  run and its provenance in one transaction. The residual config contains
  their fingerprints only. Attempt cleanup preserves this evidence.
  Verify it on repeat, restart and publication repair. Check the typed
  strategy-state declaration directly and check residual bytes separately.
- Live and reopened configs expose `params`, `feature_params` and
  `features$defs[[i]]$params`. `ledgr_run_info()` returns the verified
  `config` and `params`. Listings skip payloads. Strategy extraction reads
  just its role. A linked test obtains both roots from the recorded run,
  including on a copied store. No read invokes a strategy. An unreadable
  stored string retains the driver error as its cause. Other driver failures
  propagate unchanged.

## Native Representation Contract

<a id="contract-json-durable-bytes"></a>
### Durable Canonical Bytes

- Use the [native writer](#contract-native-parameter-identity) for experiment
  identity and the [sealed-input manifest](../../dev/bench/cut57/manifest.md)
  for snapshot identity. No JSON field, codec, marker, dependency or extension
  is required or permitted in the product. Older databases require a rebuild.
  Preserve the rule-group anchors for verification history.

<a id="contract-json-session-local-keys"></a>
### Session-Local Keys

- Session-local lookup keys must be deterministic and unambiguous in the
  session. They need no durable encoding and cannot stand in for persisted
  evidence or identity.

<a id="contract-json-feature-map-objects"></a>
### Feature-Map Authoring Objects

- Feature-map authoring objects are wrappers around existing indicator
  definitions. Equivalent feature maps and plain feature lists must preserve
  feature-related config identity for equivalent indicator definitions unless a
  later contract deliberately changes run identity semantics.

## Strategy Contract

<a id="contract-strategy-outputs"></a>
### Strategy Outputs And Helper Values

- Strategy output is a full named numeric target vector, a `ledgr_target`, or a
  list containing `targets`.
- A structured result may also contain `intent_reason = NULL` or one non-empty
  character scalar. When supplied, it is retained once at portfolio level for
  that invoked pulse as a `strategy_intent` diagnostic; it does not alter
  state, risk, execution, accounting, configuration or identity. The value is
  free text, with short snake-case values recommended for analysis, while the
  diagnostic reason vocabulary remains closed. This is a narrow decision note,
  not a durable factor, prediction, rank, selection or weight evidence surface.
- History estimation exclusion is not a target. An instrument that a
  history read excludes for failing `min_observations` from an
  estimator sample still receives a target like every decision-axis
  instrument; the exclusion alone creates no zero target, liquidation,
  position change or fill. Keeping, exiting or refusing a held excluded
  instrument is the strategy's separate target choice.
- Names must exactly match `ctx$universe`; missing, extra, duplicate, unnamed,
  or non-finite targets fail with `ledgr_invalid_strategy_result`.
- Target values are desired instrument quantities after the next fill, not
  portfolio weights, order sizes, or signals. `ledgr_target` is a thin wrapper
  around those same target quantities and is unwrapped before execution.
- Ordinary target inspection uses the numeric-vector contract:
  `target[[instrument_id]]` extracts one named quantity and `c(target)` returns
  the full named numeric vector. No separate target-values reader is required.
- Strategy calculations may use ordinary named numeric scores, plain character
  selections and plain named double weights. Those intermediate values are
  invalid direct strategy outputs. Pipelines terminate in `ledgr_target` or a
  plain full named numeric target vector.
- `ledgr_signal()` and `ledgr_selection()` accept either their established
  value forms or a `ledgr_pulse_context` first argument. In context mode,
  signals require named `values`; selections accept no payload, named `ids`, or
  named `where`. Supplying `universe`, combining payloads, passing explicit
  `NULL`, or supplying a context payload in value mode fails with
  `ledgr_invalid_strategy_helper`. Malformed contexts fail closed with the same
  family rather than falling through to value mode.
- Context payloads, context-mode results and eligibility follow
  "Decision Axis And Eligibility" below. Numeric values admit finite numbers
  and missing scores but reject infinity anywhere. Context-mode
  `missing = "exclude"` treats a missing decision on an eligible ID as not
  selected, which means a later rebalance targets that held member to zero
  rather than preserving it. Type, length, name, coverage, score and ID
  failures use `ledgr_invalid_strategy_type`; a selected or weighted
  ineligible ID in a target helper uses `ledgr_invalid_strategy_helper`.
- The four helper value types admit an explicit `character()` universe.
  Zero-length numeric and logical values receive `character()` names, empty
  signals and targets retain their existing classes, and final target
  completeness remains strict whenever the allowed axis is nonempty.
- Helper weights are public authoring helpers only. They do not alter
  the execution contract, and target constructors must reject negative weights
  or leverage until explicit short-selling and leverage semantics are specified.
- The reference helper pipeline is deliberately small:
  `ledgr_signal_return()` reads an already-registered concrete return feature;
  any other feature is read from the flat context by its authored name.
  `ledgr_select_top()` and `ledgr_select_lowest()` rank ordinary named scores,
  exclude missing values and unknown logical pool decisions, and break ties by
  instrument-ID C-locale (radix) order. `ledgr_weight_equal()` returns strict
  long-only named weights. The ctx-first target verbs convert weights into
  full-axis quantities through the existing execution path. These helpers do
  not auto-register indicators, silently normalize weights, or add a second
  execution path.
- The helper composition contract is
  `score -> selection -> weights -> target quantities -> existing execution
  path`. A fixed-quantity rule may skip the weights: `ledgr_target_quantity()`
  maps `selection -> target quantities`, giving each selected eligible ID
  the same non-negative quantity, every other eligible ID zero, and every
  ineligible decision-axis ID its current quantity, as
  `ledgr_target_rebalance()` does. It performs no sizing and needs no price.
  `ledgr_target` is the only helper value type that may unwrap into executable
  target quantities.
- `ledgr_target_rebalance(ctx, ...)` replaces the decided eligible allocation;
  `ledgr_target_adjust(ctx, ...)` changes only named positions. Empty adjust
  holds. Empty rebalance clears the decided eligible allocation while honoring
  preservation and explicit leaver policy. Both floor positive weighted or
  added requests to whole shares, preserve unavailable weighted holdings rather
  than redistributing their weight, reserve permitted marked exposure once and
  emit `sizing_unavailable` through the common decision-diagnostic path.
- A target made by either ctx-first helper carries typed sizing evidence only
  to the strategy-return boundary. Durable `run_diagnostics` rows use stage
  `sizing`: `target_before_risk` is requested quantity, `target` is post-guard
  pre-floor quantity, `quantity` is rounded quantity, and `price` and
  `position_before` are the accepted sizing mark and pulse-start holding.
  Reason codes distinguish ordinary rounding, rounded-to-zero addition,
  rounded-to-zero liquidation, exact zero/liquidation and unavailable sizing.
  `reasons` carries the optional strategy intent reason; the physical non-null
  column uses an empty sentinel when none was supplied and the public result
  surface exposes typed missing. If ordinary R code changes a helper target after
  construction, its stale private sizing evidence is discarded and the pulse
  follows the raw-target unavailable-evidence path; malformed evidence still
  refuses. The pulse path never JSON-encodes these values. Raw quantity
  strategies instead emit one `sizing_intent_unavailable` notice per run.
- D8 coverage belongs only to durable committed runs. A sweep candidate's
  memory sink retains no sizing row and makes no coverage claim; a promoted
  candidate reports it after durable execution. The focused sizing print reports
  exposure-weighted pooled, minimum-decision and last-decision coverage with
  the decision clock and currency, alongside native final actual invested
  exposure. Cross-decision quantity/value sums are diagnostics, never
  portfolio exposure or P&L. Decisions with no sizing instruction are distinct
  from unavailable sizing evidence; evidenced and unavailable counts may
  overlap when different instruments on one decision have each outcome.
  Undefined denominators remain typed missing.
- `keep` accepts unique IDs or an exact logical decision-axis mask. For held
  leavers, a character `keep` is the most specific decision, followed by
  `index_leavers`, followed by a logical keep mask. Undecided held leavers make
  rebalance refuse. Adjust has no leaver policy: unmentioned quantities stay
  held and `exit` may close them. Contradictory keep, weight, add and exit
  instructions fail.
- `ledgr_signal_return()` remains the exact-ID convenience for a concrete
  return lookback. Parameterized or other features are read directly from the
  flat context by their stable alias or concrete ID. A plain score does not
  carry automatic eligibility; ranking examples state `within = ctx$buyable`.

<a id="contract-strategy-decision-axis"></a>
### Decision Axis And Eligibility

One decision axis and one eligibility plane hold on bar-native and
declared-session clocks alike, so a strategy written as named-vector
manipulation, or as a helper pipeline, means the same thing on both.

- **Eligibility.** An ID is eligible when it is a member and not
  target-restricted. `ctx$buyable` is that plane in every context:
  declared-session folds, bar-native folds, `ledgr_pulse_snapshot()` and
  interactive contexts. Fixed-basket contexts expose `ctx$members` as
  `ctx$universe`, and
  `ctx$member` and `ctx$buyable` (both all `TRUE`). No second eligibility
  plane exists: a context helper never rebuilds eligibility from
  `ctx$members`. An availability context without a logical, axis-length,
  non-missing `buyable` column, or any context whose column is present but
  malformed, fails with `ledgr_invalid_strategy_helper`
  (`ledgr_invalid_strategy_result` in the `ledgr_signal_strategy()` wrapper).
- **Context payloads.** An unnamed `values`, `where` or warmup payload has
  exactly length(Daxis) and aligns by position. A named payload uses unique
  Daxis IDs in any order and covers every eligible ID; an uncovered ineligible
  ID is `NA`. Unnamed input of any other length, a named ID off the axis, and a
  classed, list, factor or dimensioned payload fail with
  `ledgr_invalid_strategy_type` in both kinds of run. The entrance rules are
  unchanged: `universe` in context mode, an unknown, duplicated, combined or
  `NULL` payload, a missing required payload and an invalid `missing` value
  fail with `ledgr_invalid_strategy_helper`.
- **Scores and rankings.** A strategy reads registered features directly from
  the flat context. `ledgr_signal_return()` is a retained exact-ID convenience,
  while ordinary ranking consumes a plain named numeric score vector.
  `ledgr_select_top()` and `ledgr_select_lowest()` accept exactly one of `n`
  or `fraction`, return plain character IDs, exclude missing scores and unknown
  logical pool decisions, and use radix ID order for ties. `within` supplies
  the candidate pool and aligns logical input by exact names or exact
  positional length. Short and empty pools are valid.
- **Target helpers.** The ctx-first target verbs and
  `ledgr_target_quantity()` never buy an ineligible ID. Rebalance requires an
  explicit decision for each held leaver and otherwise follows its `keep` and
  `index_leavers` policy. Adjust leaves unmentioned positions unchanged.
  Positive unavailable requests preserve quantity and report
  `sizing_unavailable`; zero weights target zero without a price lookup.
  The admitted and recovered signal wrappers use the same mapping rule.
  `ledgr_signal_strategy()` requires a signal for every eligible ID, may omit
  or include ineligible ones, and fails with `ledgr_invalid_strategy_result`
  otherwise. A frozen holding is a target-restricted member: the helpers keep
  its quantity and reserve its absolute exposure at its frozen risk mark, so
  reported equity includes that value but allocation never spends it a second
  time. No second equity basis exists. Hand-written targets may hold a frozen
  quantity or request zero; a zero target is an attempted exit, and no order
  is queued or filled until an execution bar exists.
- **Literal targets and today's behaviour.** Raw named targets,
  `ledgr_target()`, `ctx$flat()` and `ctx$hold()` are literal. A strategy
  states intent; ledgr's later steps judge and execute it (Cut 22 decision
  4). The current consequences are these. Every target is attempted at the
  next open and is never queued. A rule starting from `ctx$flat()` sells a
  departed holding at
  the next open. A zero target for a halted holding is recorded as not
  executed (`trading_halted`) and discarded; the holding is sold only if the
  strategy states zero again on a pulse whose next open can fill. A rule
  starting from `ctx$flat()` does that on every pulse, so it sells at the first
  open after the halt; a rule that states zero once during the halt does not
  sell. Increasing a held nonmember fails with
  `ledgr_nonmember_exposure_increase`. Changing a restricted holding other
  than holding or exiting fails with `ledgr_restricted_target`. Exiting or
  reducing an ineligible holding is a valid target, so the validators do not
  catch a hand-built rule that does so without meaning to; that is what
  masking with `ctx$buyable` is for.
- **Empty axis.** Every context helper returns a zero-length named result.
  `ledgr_signal_strategy()` still invokes its function and returns a named
  zero-length target; a zero-length signal is valid whenever no ID is
  eligible.
- **Warmup.** `ledgr_passed_warmup(ctx, values)` takes a context payload or a
  signal (aligned by its names). It returns `TRUE` when every eligible value
  is non-missing, and `TRUE` when no ID is eligible. Non-numeric `values`, or
  `values` without a context, fail with `ledgr_invalid_warmup_input`. The
  one-argument numeric-vector form is unchanged, including its zero-length
  failure. The one-argument history-frame or history-matrix form returns the
  recorded result of that read's `min_observations` and `min_instruments`
  requirements without rescanning the returned cells.
- **Fixed-basket results.** Every fixed-basket ID is eligible unless a
  prepared rule restricts it, and the same helper semantics apply on both
  clocks.
- **History selection.** `ledgr_history_frame()` selects from this plane at
  its cutoff. `instruments = "admissible"` requests the `ctx$universe` IDs
  whose `ctx$buyable` is `TRUE`, `"decision_axis"` requests every
  `ctx$universe` ID, and an explicit vector requests known instrument IDs in
  its own order. An explicit ID is never dropped for current
  inadmissibility; its selection row records `admissible` and an
  `admissibility_reason` (`target_restricted` for a current-axis restriction,
  `not_member` or `not_on_decision_axis`). The flat context exposes only the
  combined `buyable` plane, so current-axis restriction subtypes remain
  intentionally collapsed. Richer current-axis restriction reasons belong to
  the focused `availability-follow-ups` decision, not context inspection.
  Membership at a past session does not by itself
  remove an otherwise admissible observation from the returned history.

Domains, for a decision axis `BBB, CCC, AAA` where `BBB` is a halted member
and `AAA` a held nonmember, each holding 5:

| Object | Type | Domain | Names | Ineligible entries | Example |
|---|---|---|---|---|---|
| flat context columns | numeric or logical | Daxis | named | `ctx$buyable` marks eligibility | `ctx$buyable` is `BBB=FALSE, CCC=TRUE, AAA=FALSE` |
| `ctx$members` | character IDs | allocation membership M | not applicable | not applicable | `BBB, CCC`; fixed basket: `ctx$universe` |
| context signals | `ledgr_signal` (numeric) | Daxis | named | raw value; `eligible` attribute | `ledgr_signal_return(ctx, 1)` is `BBB=0.02 CCC=-0.01 AAA=0.01` |
| context selections | `ledgr_selection` (logical) | Daxis | named | always `FALSE` | `ledgr_selection(ctx)` is `BBB=FALSE CCC=TRUE AAA=FALSE` |
| rankings | plain character IDs | the named score pool | IDs are values | excluded by `within` | `ledgr_select_top(score, 2, within = ctx$buyable)` returns `CCC` when it is the only usable candidate |
| weights | plain named double | selected IDs | named | a weight on one fails at the target boundary | `ledgr_weight_equal("CCC")` gives `CCC=1` |
| helper targets | `ledgr_target` (numeric) | Daxis | named | current quantity | `ledgr_selection(ctx) \|> ledgr_target_quantity(ctx, 10)` is `BBB=5 CCC=10 AAA=5` |
| raw targets, `ctx$flat()`, `ctx$hold()` | named numeric | Daxis | named | literal | `ctx$flat()` sells `AAA` at the next open |
| value-mode signals, selections, weights | their class | their `universe` | named | none: every entry is eligible | unchanged |

<a id="contract-strategy-feature-maps"></a>
### Feature Maps

- Feature maps are authoring UX over the existing feature registry and pulse
  context. They may make feature registration and pulse-time lookup easier, but
  they must not add a second strategy path: strategies still return full named
  numeric target vectors, `ledgr_target`, or `list(targets = ...)`.
- `ledgr_feature_map()` may bundle aliases, indicator objects, and resolved
  feature IDs for registration and lookup. Existing
  `ledgr_experiment(features = list(...))` workflows remain valid.
- Feature-map aliases are readable names for strategy authors. They are not
  roles, selectors, recipes-style preprocessing groups, or execution
  instructions.
- `ledgr_passed_warmup()` is a guard used inside strategy logic after feature values
  have been read. It is not a helper-pipeline transformation and must not imply
  a second signal/selection/weight/target execution path.

<a id="contract-strategy-supported-surface"></a>
### Supported Strategy Surface

- ledgr does not define a supported broker-style short-selling contract.
  Negative target quantities are outside the supported public workflow until
  explicit shorting semantics are specified.
- Raw signal strings such as `"LONG"` and `"FLAT"` are invalid core outputs.
  `ledgr_signal_strategy()` is an explicit convenience wrapper that maps signals
  to normal targets before validation. It maps eligible IDs only and holds
  every ineligible ID at its current quantity (see "Decision Axis And
  Eligibility"). Nonempty helper lists on signal wrappers refuse. Pass
  a plain two-argument strategy to compose helpers.
- Functional strategies and configured strategy-list compatibility surfaces use
  the same target validator. Legacy R6 strategy objects are not reauthorized by
  this contract.
- Public experiment workflows accept only functional strategies with
  signature `function(ctx, params)`. `params` defaults to `list()` and is passed
  as the second argument. `ctx$params` is not part of the public contract.

<a id="contract-strategy-reproducibility"></a>
### Reproducibility And Preflight

Supported strategies rely on standard R evaluation of language constructs
and fundamental operators. Locally redefining how `function`, `$` or `@`
evaluates its operands, for example, falls outside that model. Preflight
may admit such code. A tier does not guarantee detection of every
unsupported construct. Ordinary field access, nested functions and
standard method dispatch keep their existing rules.

- `ledgr_strategy_preflight()` checks the strategy and declared helpers for
  common mistakes.
  `ledgr_experiment()` admits and rebuilds the executable definition once.
  `ex$strategy(pulse, params)` is that callable on a matching pulse snapshot.
  The schedule remains separate. ledgr never runs both definitions to compare them.
  - Tier 1 can be rebuilt with ledgr and packages distributed with R.
  - Tier 2 needs recorded direct external packages or contains detected
    ambient draws. Users manage package installation, transitive dependencies,
    system libraries and runtime settings.
  - Tier 3 refuses before registration or candidate execution with
    `ledgr_strategy_tier3`. There is no force override.
- Qualification uses the active R distribution's base and recommended
  package metadata. For unqualified names the binding rule uses ledgr,
  stats, graphics, grDevices, utils, datasets, methods and base in that order.
  Check original lexical bindings, including values, nested functions and
  defaults. Resolve ordinary calls with R's function lookup. Refuse masks,
  unproved fallbacks, undeclared user helpers, implicit captured data and user promises
  or active bindings without reading them. Use explicit parameters or
  `pkg::fn()`. Rebuild over the recorded providers with base as parent.
- Only `ledgr_strategy_preflight()` and `ledgr_experiment()` accept a named
  `helpers` list for functional strategies. Use the full argument name at
  construction. Reserve the two strategy arguments and R's dots names.
  [SR7](rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md) checks each
  declared name from every original scope, including unused entries.
  Refuse unsafe bindings unread and conflicting visible functions. Compare
  closure formals and bodies without source references. A visible primitive
  conflicts with a closure. Same-text wrappers can hide changed dependencies.
  The list supplies absent names and always supplies the code incorporated.
  Follow free calls and values through defaults, branches and nested functions.
  Refuse cycles and free context or parameters in reachable helpers. Pass
  those inputs explicitly. Recheck at construction. Only reachable helpers
  contribute code, dependencies and identity. No method discovery.
- Under the [supported R evaluation rules](rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#16-supported-r-evaluation),
  refuse direct `.GlobalEnv`, `globalenv()`, `pos.to.env()`, `getOption()`,
  `options()` and `.Options`, including qualified calls, interpolations and
  arguments of shadowed quotation. Literal operands of base quotation
  and model-data names follow SR5. The private-carrier names, `.GlobalEnv`
  and `.Options` remain forbidden even there. Report model-data names
  without looking up columns. Supply complete model data and set contrasts,
  missing-data handling, formatting and ordering explicitly where relevant.
  Indirect reads and arbitrary runtime dispatch remain the author's risk.
  A generic called inside a package can use a workspace method. A missing
  data column can resolve to a base binding. Verify names and dependencies
  yourself. Preflight cannot prove safety, causality or future success.
- Forbidden nondeterministic calls that cannot be represented safely in
  execution identity, including `Sys.time()`, `Sys.Date()`, `date()`, `get()`,
  `eval()`, `assign()`, and `Sys.getenv()`, are Tier 3 in preflight and must
  fail before `ledgr_run()` or `ledgr_sweep()` creates execution artifacts.
- A strategy reads the pulse context only through its public fields, its
  public functions and exported ledgr helpers. Strategy preflight is a
  best-effort static check, not a sandbox (Cut 16 decision 30). It refuses as
  Tier 3, before any run, sweep or walk-forward side effect, accidental and
  common deliberate access to private context carriers, non-exported ledgr
  internals and environment-reaching functions (Cut 16 LDG-3072):
  - a `$`, `@`, `[[` or `[` extraction, on any object, of a literal private
    context field name (`ledgr_pulse_context_private_fields()`: `.history`,
    `.pulse_lookup`, `.feature_vector`, `.notes`,
    `.positions`, `.safety_state`, `.schedule_query`);
  - a field that holds prepared data beyond the pulse (`.history`,
    `.pulse_lookup`, `.feature_vector`) named
    anywhere, as a string or as a symbol, including inside `quote()`,
    `bquote()` or `substitute()`;
  - a non-exported ledgr object, named as a symbol (also inside `quote()`)
    other than as the member after `$` or `@` and other than a name the
    strategy binds itself, or referenced as `ledgr:::name`; only the
    exported namespace is Tier 1-compatible;
  - an environment-reaching function: closure, call, frame and namespace
    access (`environment()`, `parent.frame()`, the `sys.*()` frame
    functions, `asNamespace()`, `getFromNamespace()`, `get0()`, `mget()` and
    their `rlang` equivalents) and rebuilding a function inside an existing
    enclosure (`body<-`, `formals<-`, `as.function()`, `unserialize()`,
    rlang `fn_body<-` and `fn_fmls<-`), when it is called (unqualified,
    including through an attached package, or qualified), assigned through
    (`body(f) <-`, `base::body(f) <-`, `rlang::fn_body(f) <-`), passed as a
    value, extracted as a member and called directly
    (`baseenv()$environment(...)`), or named as a string or member in the
    function slot of a functional (`FUN`, `f` or `what`: `lapply(x,
    "environment")`, `match.fun("environment")`, `do.call("environment",
    ...)`);
  - `substitute()` with an environment or list, and `bquote()` with
    `where`, by name or by position.

  An ordinary name that is data keeps its tier: a dot-prefixed name that is
  not a private context field (a model's `$.fitted`, a `.pred` column), a
  field, column or label called `environment` (also as data handed to a
  functional, such as `tapply(d$environment, ...)` or `sapply(s, "[[",
  "environment")`), and a strategy's own name that happens to equal a ledgr
  internal (a local `config_hash`, `res$config_hash`). R offers no private
  memory: the context's carriers, the closures behind its public functions
  and ledgr's namespace hold prepared data beyond the pulse, and preflight
  is static. Outside ledgr's guarantee is a strategy that deliberately
  subverts R evaluation by a route preflight does not recognise: for
  example, a function reached through an alias, parentheses or
  `getElement()` before it is called, another package's replacement
  function (`methods::functionBody<-`), `trace()`, names built at run time,
  iteration over the context, code evaluated in the context or in a
  function's enclosure by other means, objects supplied from outside the
  body, or a future-data file. ledgr guarantees that its own public
  history, feature and fact APIs return only data known at the decision
  time.
- Ledgr's exported public namespace is Tier 1-compatible because ledgr itself
  is the required execution environment for ledgr experiments. Documented
  strategy helpers such as `ledgr_signal_return()`, `ledgr_select_top()`,
  `ledgr_weight_equal()`, `ledgr_target_rebalance()`, and `ledgr_passed_warmup()` must not be
  treated as unresolved Tier 3 symbols merely because examples omit the
  `ledgr::` qualifier.
- Static analysis is not a proof of semantic reproducibility. The preflight may
  use `codetools::findGlobals()` or a similar mechanism, but it must document
  limits around dynamic dispatch, `do.call()`, dynamically constructed
  strategies, S3/S4/R6 runtime state, `<<-`, and closures that mutate captured
  environments.
- The minimum `ledgr_strategy_preflight` result contract contains `tier`,
  `allowed`, `reason`, `unresolved_symbols`, `package_dependencies`,
  `ambient_rng_symbols`, and `notes`, and has class
  `ledgr_strategy_preflight`. `allowed` is `TRUE` for
  `tier_1` and `tier_2`, and `FALSE` for `tier_3`.
- Preflight reports direct package requirements and frozen providers.
  Check the admitted function, bindings and exact direct versions on each
  execution entry, including repeats and restarts, and in every participating
  worker before any candidate executes. A failed worker check stops the sweep.
  User-requested worker attachments cannot supply a missing strategy binding.
  Preflight, construction and trusted recovery may load namespaces and run
  startup hooks. They never source scripts or invoke a strategy.
- Ambient strategy RNG calls such as `runif()`, `rnorm()`, and `sample()` are
  Tier 2 for ordinary sequential runs, including a fresh nonterminal rerun,
  but they are not certified for parallel equivalence. Parallel equivalence is
  guaranteed only for strategies deterministic in `(ctx, params)`. Strategies needing
  pulse-specific stochastic inputs in parallel paths should derive them from
  `ctx$pulse_seed`, not from ambient `.Random.seed`. Preflight detects only
  direct calls to `runif()`, `rnorm()` and `sample()`: a sweep with
  `workers > 1` refuses such a strategy with
  `ledgr_strategy_ambient_rng_parallel`. Other draws, such
  as `sample.int()`, `rbinom()` or draws inside package functions, are not
  detected, and they are not certified either. Detection is parked in
  `horizon.md`, "Ambient RNG detection for strategies".
- The documented recipe for a stochastic strategy draws inside
  `withr::with_seed(ctx$pulse_seed, ...)` behind a guard that stops when
  `ctx$pulse_seed` is `NULL` (an unseeded run). Its draw uses a function that
  preflight does not flag, such as `sample.int()`; a flagged `sample()` call
  would be refused with several workers even inside `with_seed()`.
- Pinned RNG kind: whenever ledgr seeds R's RNG, it sets the seed and the kind
  `Mersenne-Twister`/`Inversion`/`Rejection` in the same call. That happens
  in every seeded fold (runs, reruns, windows, sweep candidates, walk-forward
  and promotion) and in `ledgr_sim_bars()` and `ledgr_sim_pit_inputs()`.
  Parallel workers set the same kind when they start; the fold envelope remains
  the enforcing point. An unseeded fold sets neither seed nor kind. A strategy
  that passes its own kind to `withr::with_seed()` keeps that kind. Under R's
  default kind the pin leaves sequential results unchanged.
- Pulse seeds: `ctx$pulse_seed` is `NULL` in an unseeded fold. In a seeded
  fold it follows pulse-seed rule v2,
  `fmix32(fmix32(u32(s)) xor u32(p)) mod (2^31 - 1) + 1`, where `s` is the
  execution seed, `p` is the 1-based position of the pulse on the run's own
  pulse calendar, `fmix32` is the MurmurHash3 32-bit finalizer and `u32(x)` is
  `x mod 2^32`. Values lie in `[1, 2147483647]`. ledgr computes the vector
  once per fold with exact integer arithmetic held in doubles, so the values
  do not depend on the platform, and reads it by index; there is no per-pulse
  hashing. The rule passes bounded empirical checks; it is not a claim of
  independent streams, and two pulses can share a seed.
- Walk-forward session v4 records an independent strategy digest and both
  seed markers, including when unseeded. Verify them before evaluation
  and verify linked test runs on reopen and extraction. Candidate v5
  binds the actual seed, strategy and execution assumptions.
- Both scopes record `candidate_seed_contract = "ledgr_candidate_seed_v1"`
  and `pulse_seed_contract = "ledgr_seed_v2"` on results and in candidate
  provenance. Their rule constants enter the store fingerprint separately.
  The pulse rule is recorded as
  `engine.pulse_seed_rule = 2` in a seeded run configuration. An unseeded
  configuration carries no rule field. The constant is part of the
  experiment-store format fingerprint. Changing the rule bumps the constant.
- For the same execution seed and the same pulse calendar, a straight run, a
  fresh rerun of a nonterminal attempt, a
  run window, a scheduled skip (whose seed is computed but not read), sweep
  candidates with any worker count and promotion obtain the same pulse seed at
  each position. No equality is claimed between calendars of different length:
  the same bar in a shorter window, such as a walk-forward test window, and in
  the full-calendar run that promoting its candidate creates need not get the
  same pulse seed.
- RNG-neutral storage: every ledgr store write that can consume R's RNG
  (DuckDB's nonempty `dbAppendTable()` draws to name a temporary view) goes
  through one helper that leaves `.Random.seed`, or its absence, as it was, on
  normal and error exits. A strategy's draws therefore see the same stream
  whether or not ledgr writes to a store (a fold writes none until its pulse
  loop ends), so its results do not depend on `ledgr_run()` versus
  `ledgr_sweep()`. The strategy
  and the fold themselves are not wrapped.
- Caller restore: ledgr restores the caller's RNG kind and `.Random.seed` (or
  their absence) around its own work (store writes, seeding, worker start and
  stop) and around the user code it runs as part of its service: strategies,
  indicator and feature callbacks, ranking and selection expressions such as
  `ledgr_sweep_review()`'s `rank_by` and the grid helpers' `.filter`, and the
  `test` and `test_dates` helpers that `ledgr_indicator_dev()` returns, which
  restore on each call. The restore runs for every seed value, including
  `NULL`, on success, error and interrupt, after ledgr's own cleanup (worker
  stop, store close, snapshot release). Every other exported function draws
  nothing itself except through the store helper.
- The boundary of that promise:
  - Arguments are evaluated first, before ledgr saves the caller's state, so
    draws in them advance the caller's stream as if made directly: two calls
    of `ledgr_run(exp, seed = sample.int(1e6, 1))` get different seeds. The
    same holds for the arguments of `ledgr_indicator_dev()`'s `test` and
    `test_dates`.
  - Expressions that ledgr captures and runs later, such as `rank_by` and
    `.filter`, are not evaluated early and are restored.
  - A user-defined S3 method is restored when a restoring ledgr function
    dispatches to it after entry, and is the caller's own code when another
    ledgr function calls it.
  - The strategy from `ledgr_signal_strategy()` and the indicator function
    from `ledgr_adapter_r()` do not restore: inside a run they draw like any
    strategy or indicator, and called directly they are the caller's own code.
  - A pending Box-Muller normal variate, and state that a user-supplied
    generator keeps outside `.Random.seed`, is not part of the restored state
    and is not preserved: after a ledgr call, a caller using
    `normal.kind = "Box-Muller"` with an odd number of normals drawn can get a
    different next `rnorm()` value than an untouched session.
- Before a snapshot hold or run, `ledgr_promote()` verifies the two seed
  markers, parameter fingerprints and actual seed, even for detached rows.
  Both markers are mandatory on seeded and unseeded candidates. An
  old or missing marker is refused with `ledgr_seed_rule_mismatch` (also
  `ledgr_invalid_args`); re-run the sweep or walk-forward session. A seeded run
  configuration whose `engine.pulse_seed_rule` is not 2 is refused with
  `ledgr_seed_rule_mismatch` (also `ledgr_invalid_config`). An experiment
  store written without the current rule constant is refused when opened with
  `ledgr_store_rebuild_required`. There is no compatibility path.
- Sweep mode inherits the public preflight semantics. Sweep may accept Tier 1
  and Tier 2 strategies, but Tier 3 strategies must be rejected before
  execution.

<a id="contract-strategy-provenance"></a>
### Provenance And Recovery

- The v1 effective strategy digest binds canonical component hashes of
  kind, definition text hash, binding rule v1, provider map, exact direct
  package versions, signal mapping rule and each of long, flat and short
  quantities. Inapplicable components are explicit. A signal stores its
  inner definition and mapping v1 (`signal_strategy`), calls the inner
  function with `ctx` only and preserves ineligible positions. Ordinary
  definitions use `deparse_function`. For `composed_helpers`, store one
  function containing the reachable definitions once in radix name order
  and a separate call frame for the root. Verify the complete definition.
  Empty or omitted lists preserve ordinary admission and the verified kind
  of recovered code. Admission requires an exact source
  round trip except for source locations. Pass lossy literals via `params`.
- Registration writes run and strategy evidence atomically. The registry,
  config strategy key, candidate provenance, reproduction key v4, promotion
  and walk-forward use the effective digest. Run and saved sweep parents
  each store one readable definition and identity record. Rows carry compact
  components and digest. Verify those independently and against the parent
  when present. Reject inconsistent, stale and missing evidence before use.
- Run provenance stores `strategy_source_hash`, `strategy_params_hash`, the
  admitted definition and reproducibility tier. The bound versions record
  describes the registering session and survives retries. Its top-level `R`
  and `ledgr` versions are cross-checked against `run_provenance`. `engine`
  records collapse, duckdb, DBI, digest and tibble. `providers` records each
  adapter package attested by the certification closure test, with its version,
  direct imports' versions and the definition IDs it attested. Adapter lookup,
  certification and provider recording never load a provider that none of the
  run's definitions claim. A claim without attestation can load the package
  for canonical matching and does not add a provider entry. The strategy's own
  direct package requirements come from the strategy record. Use renv or an
  equivalent tool to capture the whole environment. Experiment execution must
  not treat R6 strategy objects as supported Tier 2 strategies.
- `strategy_source_hash` is R-version-sensitive and should be compared directly
  only between runs created under the same `R_version`.
- Mark admitted strategy text as UTF-8 before hashing so the source read
  back from DuckDB has the same representation.
- `ledgr_run_strategy()` and `ledgr_sweep_strategy()` inspect by default.
  Both verify the stored definition and identity as data. They never parse
  or evaluate research code, read scripts or load research packages during
  inspection. Printing escapes terminal controls. A saved sweep needs no
  run. Recover the shared declaration separately from the parameters
  and seed of a selected row. Sweep display and save help disclose the
  private code, settings and literals that travel with the file.
  Signal inspection labels the inner function as receiving only `ctx`,
  shows all three quantities and explains that ineligible positions keep
  their current quantity.
- With `trust = TRUE`, after integrity checks verify direct versions and
  providers, then parse. Require exactly one function definition before
  evaluation. Recovery rebuilds bindings and signal settings without calling
  the strategy. Package hooks can run. The reader's workspace never
  supplies fallback bindings. Inspect the text and dependencies first. Matching hashes
  cannot establish safety. Reproduction requires a fresh execution and
  comparison of economic results.
- Native parameter records distinguish `NULL` from typed missing values.

## Context Contract

<a id="contract-context-pulse-data"></a>
### Pulse Data And Axis-Aligned Accessors

- Runtime and interactive pulse contexts are flat named lazy views over
  `ctx$universe`. The asset columns are `open`, `high`, `low`, `close`,
  `volume`, `position`, `held`, `member`, `buyable`, `holding_value`,
  `entry_price`, `entry_at`, `exit_at`, `bars_since_entry` and
  `bars_since_exit`; every declared feature alias and registered engine ID is
  also directly readable. Aliases resolve first. Unknown and retired names
  fail with `ledgr_unknown_context_field`.
- The run-axis service, fill-axis map and feature resolver are prepared once
  per run or candidate; the changing decision axis is bound once per pulse.
  P2 binds only aligned primitive columns, lookup metadata, the projection
  ordinal, numeric cutoff and once-prepared readable feature names; it stores
  no current bar, long-feature or wide-feature frame.
  Each requested column is built at most once in one view;
  `names()` and `str()` enumerate without forcing columns. A saved view is
  pulse-frozen and cannot observe later book, state or reusable fold buffers.
- `member`, `held` and `buyable` are named logical columns on the decision
  axis. `holding_value` is zero when unheld and signed quantity times the
  permissible mark when held; it is `NA_real_` for a held instrument without
  such a mark. Fixed-basket and declared-session contexts use the same shape.
- The flat `open`, `high`, `low`, `close` and `volume` columns hold the
  instrument's sealed bar at the pulse and are `NA` without one. The history
  policy's price carry applies only to feature inputs and history reads,
  and a stale or frozen mark never fills these columns (LR-08).
- `entry_price` is remaining FIFO basis divided by held quantity;
  `entry_at` and `exit_at` are the shared-axis bars of the current opening and
  last closing fill. Additions and partial exits retain the entry anchor.
  Non-fill closes clear entry facts without inventing an exit, and non-fill
  openings have unknown entry facts. Ages use the shared absolute bar axis;
  supplied openings and pulse inspection never fabricate anchors.
- `ctx$vec`, `ctx$feature()`, `ctx$features()`, scalar OHLCV readers,
  `ctx$position(id)`, `ctx$idx()` and `ctx$tradable()` are not public context
  members. Use flat columns and ordinary named-vector indexing or `match()`.
  `ctx$bars`, `ctx$feature_table`, `ctx$features_wide` and `ctx$bar(id)` are
  retired and reserved. They refuse through `ledgr_unknown_context_field`;
  no alias, warning period or compatibility path exists. Current-pulse
  inspection uses `ledgr_pulse_features()` or `ledgr_pulse_wide()`.
- `ctx$hold()` copies pulse-start positions into full named portfolio intent;
  editing that target or a returned flat column never mutates the view.
- `ctx$flat(default = 0)` constructs a full target vector initialized to a
  scalar quantity. `ctx$hold()` constructs a full target vector initialized to
  current positions. Strategies choose between them based on whether the default
  behavior is flat-unless-signal or hold-unless-signal.
- Every experiment-derived pulse context carries the causal history of its
  pulse.
  `ledgr_history_frame(ctx, feature = NULL, bar = NULL, lookback,
  instruments = "admissible", min_observations = NULL,
  min_instruments = 1L, layout = "wide")` reads
  exactly one numeric series, a sealed bar field (`open`, `high`, `low`,
  `close`, `volume`) or one feature resolved active-alias-first then by
  concrete ID, and returns a fresh classed `ledgr_history` data frame. Every
  returned value is observed at or before the pulse, with facts knowable at
  it; later-known facts change only later reads and never an earlier
  returned object. `lookback` is required; all-history access is the explicit
  `lookback = Inf`. The snapshot-and-universe `ledgr_pulse_snapshot()` form
  has no experiment policy or history and refuses with
  `ledgr_history_unavailable`; malformed requests refuse with
  `ledgr_invalid_history_request`, `ledgr_invalid_history_field`,
  `ledgr_unknown_feature_id` or `ledgr_history_unknown_instrument`, and a
  cutoff outside the prepared axis with `ledgr_history_outside_axis`.
- The history axis is the prepared substrate's pulses from the data start
  through the cutoff: declared expected sessions on a declared-session clock,
  ordered sealed bar timestamps on a bar-native clock,
  with one cutoff-resolved expected-session mask per instrument for bar
  reads. `lookback = Inf` returns the whole axis; a finite lookback returns the last `lookback`
  sessions and is the exact value suffix of the `Inf` result. An explicit
  long diagnostic request is also the exact cell-evidence suffix.
  `lookback = 0` returns the empty axis. Bar values follow the experiment's
  history policy: open, high, low and close carry forward within the declared
  expected-session horizon from their original source, volume never carries,
  nothing fills backward or across a lifetime or terminal barrier, and a
  print inside a knowable lifetime-inactive interval stays readable with its
  structural flag. Bar history is restated with the cutoff's knowledge;
  feature history is a vintage view (Cut 16 decision 29): each cell keeps the
  value and the evidence it had at its own pulse, its masks being the
  lifetime and terminal state knowable then, so a fact that becomes known
  later changes feature cells only from its knowledge pulse on. For example,
  when an inactive interval at sessions 5 and 6 becomes known at session 7, a
  read at session 7 shows those sessions' bar prints as inactive-interval
  prints, while their feature cells keep the valid values they were computed
  with at sessions 5 and 6, and the session-7 feature cell is computed with
  the interval known. Feature values are the shared feature preparation's
  values on the same axis, and feature cell evidence is the evidence that
  preparation produced, with the column meanings of the availability-aware
  feature planes: `calculated` means the required inputs were admitted after
  treatment, `ready` means an admitted cell at or after its segment's
  `stable_after` row, `calculation_valid` means ready with a finite
  calculated value, `input_carried` marks a cell whose own required input was
  policy-carried (never for a definition excluded from input carry), and
  `output_carried` marks a value carried from an earlier valid cell with that
  cell's `source_ts_utc` and `carry_age_sessions`. `missing_reason` is one of
  `not_expected`, `outside_calculation`, `required_input_missing`,
  `carried_input_excluded`, `not_ready` (warm-up or re-warming),
  `calculation_non_finite` (a ready cell whose calculation is not finite,
  Cut 16 decision (21)), `output_carry_expired` or `output_carried`, so every
  cell that is not `calculation_valid` carries a reason. Preparation retains
  segment spans, reason runs and carry exceptions; a read derives warm-up and
  `calculation_non_finite` by index and locates its cells by binary search;
  nothing is recomputed per read.
- Ordinary wide results have `ts_utc` plus one numeric column per included
  instrument and retain no cell-aligned evidence. Explicit long diagnostic
  results have `ts_utc`, `instrument_id`, `source` (`bar:<field>` or
  `feature:<id>`), `value` and the cell evidence columns. The
  `ledgr_history` attribute records structural provenance for the originating
  read, not authentication of the current numeric cells: the data start,
  returned-window start,
  cutoff, requested and available lookback, source and policy identity, the
  selection table, `used_before_window` (whether any returned value used an
  observation or calculation state before the returned window; for a
  feature this includes an output-carried value whose source precedes the
  window, a bounded value whose reach of `stable_after` expected sessions
  (its window and the segment readiness it depends on) reaches a leading
  run of input-carried sessions or does not fit inside the window's
  expected sessions, for example across a lifetime-inactive interval, and
  any history-dependent value when the window does not start at the data
  start). Long-layout cell evidence uses `expected`, `observed`, `is_missing`, `input_carried`,
  `calculated`, `output_carried`, `source_ts_utc`, `carry_age_sessions`,
  `ready`, `calculation_valid`, `missing_reason` and `barrier_reason`;
  selection evidence uses `requested`, `included`, `exclusion_reason`,
  `finite_observation_count`,
  `required_input_count`, `carried_input_count` and `carried_input_share`
  plus the cutoff admissibility of each instrument. Empty results keep their
  typed columns: an empty wide axis has zero rows and one numeric column per
  included instrument, a zero-instrument wide result keeps its sessions with
  only `ts_utc`, and an empty long result keeps all typed columns.
- `ledgr_history_matrix()` has one causal reader and one adapter. Given a
  pulse context and the same request arguments as `ledgr_history_frame()`, it
  manifests the shared causal plan directly as a sessions-by-instruments
  double matrix without an intermediate frame. Given an intact history frame,
  it adapts that result and reads no data. Row names are ISO 8601 UTC session
  stamps and column names are included instrument IDs (R stores a zero-length
  dimension's names as `NULL`). The classed result remains compatible with
  ordinary matrix estimators. Registered ledgr arithmetic, replacement and
  subsetting methods remove the provenance. Attribute-preserving base or
  third-party transforms may retain it; metadata helpers validate structural
  provenance and shape, not numeric-cell equality. Both forms own no separate
  cutoff, axis, treatment or missingness logic. A result whose structure no
  longer matches its recorded axis and instruments refuses with
  `ledgr_invalid_history_result`.
- `min_observations` is the per-instrument estimator admission rule. `NULL`
  means the finite lookback, or every returned session for `lookback = Inf`;
  an explicit non-negative integer may be smaller but may not exceed a finite
  lookback. The count is finite values in the returned treated plane, so a
  finite input-carried or output-carried value counts. Instruments below the
  requirement are excluded with `insufficient_observations`.
  Under the default a finite-lookback read therefore admits an instrument
  only with a complete window of `lookback` finite treated values, and
  before `lookback` sessions exist on the history axis it admits no
  instrument and returns no instrument columns; an explicit smaller
  requirement admits earlier (LR-07).
  `min_instruments` does not filter columns. The read records
  `passed_warmup = included_count >= min_instruments` after admission, and
  `ledgr_passed_warmup()` returns that bit for an intact history frame or
  matrix without a second value scan.
- One intact matrix therefore carries the admitted column identity and panel
  readiness needed by an ordinary estimator. Its unnamed solution aligns
  through `ledgr_align_weights()` without a second history read or manual
  reconstruction of instrument IDs. An excluded instrument still requires an
  explicit execution choice; admission alone neither keeps nor liquidates it.
- `ledgr_history_info()` returns a result's recorded metadata as a
  `ledgr_history_info` list (source, cutoff, data and window starts,
  requested and available lookback, selector, `min_observations`,
  `min_instruments`, `passed_warmup`, layout,
  `used_before_window`, included and excluded instrument IDs, the selection
  table as a tibble, policy identity and snapshot hash) after the same
  structural consistency check as
  `ledgr_history_matrix()`. Frame checks use exact names and column types.
  Long frames accept reordered rows and added columns, require a numeric
  `value`, and require any `source` column to be character and agree with
  the read. `print()` uses the same check before showing the originating-read
  header and the footer naming `ledgr_history_info()`. A frame that fails
  the check prints an ordinary preview of at most ten rows with a note.
  `ledgr_align_weights(solution, history)` turns estimator output
  into `ledgr_weights` with origin `ledgr_align_weights`, named by the
  history result's included instruments: an unnamed vector is read in the
  matrix column order, a named vector is matched by name, and a one-column
  or one-row matrix is read as a vector; a non-numeric value, a wider
  matrix, a length that differs from the included instruments, or wrong,
  duplicated or missing names refuse with `ledgr_weight_alignment_mismatch`
  (also `ledgr_invalid_args`), and a missing or non-finite weight refuses
  through `ledgr_weights()` with `ledgr_invalid_strategy_type`. Both read no
  data. (Cut 16 LDG-3071 API items.)
- History reads add no public context field, durable artifact or snapshot
  row. The history view is a private carrier, `ctx$.history`, that holds the
  read service and therefore the whole substrate; strategies read history
  only through `ledgr_history_frame()` or `ledgr_history_matrix()`, and the
  strategy preflight refuses,
  as a best-effort static check, direct access to private context
  internals, non-exported ledgr objects and environment-reaching functions
  as Tier 3 (Reproducibility And Preflight, Cut 16 LDG-3072 and decision
  30). P1
  issues the cutoff-bound history view; P2 places it on the context, and the
  strategy's history call reads prepared planes shared by the
  owning run, sweep or walk-forward session. Treatment planes are prepared
  once per substrate and history policy; no read rematerializes the causal
  prefix.

<a id="contract-context-feature-resolution"></a>
### Feature Resolution And Explicit Maps

- Each declared feature alias and registered concrete feature ID is a flat
  named numeric column on `ctx$universe`. Resolution is alias-first and fails
  loudly for unknown names. A known feature whose current value is warmup
  `NA` remains a normal `NA` lookup, not an error. No alias or concrete ID may
  shadow a reserved context field.
- Every explicit-map inspection consumer (`ledgr_pulse_features()` and
  `ledgr_pulse_wide()`) may add a call-local alias but may not redefine an
  active alias or registered engine ID to mean another feature. A conflict
  fails with `ledgr_invalid_feature_map`, naming the alias, requested feature
  and existing feature. An own-name same-feature mapping remains valid.
- The decision-time guarantee concerns supported context operations. Public
  accessors may retain engine-owned prepared state internally only when every
  supported operation enforces the invoking pulse and permitted axis.
  Instrument and feature-ID indexes and the active alias map are prepared
  once for one run-local context factory; the pulse-local decision axis is
  bound positionally. The active alias map is
  fixed for that run and prepared state is never shared across runs or sweep
  candidates. The inspection helpers keep no explicit-map memo or cache.
  Dot-prefixed context fields are not API and carry no guarantees; deliberate
  R introspection of closure environments, call stacks or internal bindings is
  outside this contract.
- The prepared singular resolver is owned by one run or sweep candidate and is
  reused by bar-native and declared-session reads. Resolution precedes decision-axis
  restriction. No package-global resolver cache or plural feature plane is
  part of this contract.

<a id="contract-context-prepared-views"></a>
### Prepared Views And Eligibility

- `ctx$buyable` is the public target-admission column. A permissible stale
  mark may remain priced while still failing current-close sizing, so
  `buyable` guarantees neither a current sizing close nor execution at the
  next open. The absence of a current bar does not by itself change
  `buyable`: an unrestricted member without a bar at the pulse stays
  buyable (LR-06).
- A frozen holding stays on the decision axis with its position. Its
  `risk_mark` is its last close, `mark_source` is `frozen_close`, `priced` is
  `TRUE` and `mark_age` keeps increasing. It is `target_restricted` with
  reason `valuation_frozen` unless an earlier restriction reason applies, so
  `ctx$buyable` is `FALSE`. The frozen close
  is not an observed close and is never an execution price.
- `ledgr_passed_warmup()` is a strategy-authoring guard for named numeric flat
  feature columns. It is not a helper-pipeline transformation and
  zero-length input must fail loudly rather than returning vacuous success.
  The context-aware form `ledgr_passed_warmup(ctx, values)` reads a
  decision-axis vector and considers eligible IDs only; there, no eligible ID
  is a pass.

<a id="contract-context-inspection"></a>
### Inspection And Signal Views

- `ledgr_feature_contracts()`, `ledgr_pulse_features()`, and
  `ledgr_pulse_wide()` are read-only inspection views over declared features
  and pulse-known data. They must not precompute unavailable data, mutate
  persistent ledgr tables, or change strategy execution semantics. They
  materialize fresh ephemeral R values from the pulse context's prepared
  primitives and make no callback-cost, durability or serialization promise.
- `ledgr_pulse_wide()` uses stable names
  `{instrument_id}__ohlcv_{field}` and
  `{instrument_id}__feature_{key}`. A mapped view uses its stable alias as
  `key`; an unmapped view uses the engine feature ID. The long
  `ledgr_pulse_features()` view retains both `alias` and `feature_id`.
  Long rows follow decision-axis instrument order. Feature rows follow map
  declaration order when mapped and radix concrete-ID order otherwise; wide
  instrument blocks use radix instrument order. A known mapped feature over an
  empty decision axis returns typed empty output, while unknown IDs and map
  collisions retain their classed refusals.
- Strategy callbacks read features directly from the flat context, whose
  singular alias-first resolver preserves decision-axis order.
  `ledgr_signal_return()` remains the exact-ID convenience for one concrete
  return lookback; parameterized maps are read through their stable flat-context
  alias.
- `ledgr_feature_contracts()` and `ledgr_feature_contract_check()` accept
  `feature_params` and resolve parameterized maps through the same validator
  and resolver as execution. Without concrete parameters they retain a classed
  refusal; no general map materializer is exported.
- There is no context frame or `ctx$features_wide()` contract; the public wide
  current-pulse inspection API is `ledgr_pulse_wide()`.
- The pulse context is the inspection helpers' only data source. An optional
  explicit feature map selects names from that context; the helpers do not
  seal, hash, authorize, query a store, or construct provenance.
- Contexts returned by either `ledgr_pulse_snapshot()` form carry no public or
  private `feature_params`, active-alias-map, alias-map JSON, alias-map hash, or
  alias-map-version metadata. Feature resolution is prepared behind the same
  private pulse lookup used by execution.
- `ledgr_pulse_snapshot()` is an external development and inspection helper;
  no strategy callback calls it, receives an experiment or supplies a history
  policy. Called with a `ledgr_experiment`, its concrete
  `params` and `feature_params`, and a cutoff `ts_utc` naming one session
  close (a `Date` names that session's close), it takes snapshot, universe,
  features, history policy, data start and opening state from that experiment
  alone and accepts no other configuration argument. It prepares what a run of
  the experiment starting at the cutoff prepares and drives the shared fold
  core through P1 observe-and-settle and P2 context construction for that
  first pulse only: due facts settle exactly as in execution, no strategy is
  called, P3 through P5 never run, and no fill, event, run row or other
  durable state is written. The returned context is the one that run passes
  to its strategy, so its data-dependent planes and public history reads
  equal that run's first pulse. A cutoff off the prepared venue axis
  refuses with `ledgr_history_outside_axis`, a pulse whose P1 stops before the
  context is built refuses with `ledgr_pulse_inspection_stopped`. Fixed-basket
  experiments use the implied bar-native substrate; declared-session
  experiments use their prepared point-in-time substrate. The
  snapshot-and-universe form remains a minimal inspection branch and carries
  no history.
- Strategy evaluation errors are wrapped with pulse context while preserving the
  original condition as the parent. The wrapper must name the run, timestamp,
  instruments, and available feature IDs so users can distinguish strategy
  logic failures from feature ID and warmup behavior.

<a id="contract-context-indicator-computation"></a>
### Indicator Computation And Identity

- Every indicator definition is `bounded` or `history_dependent`.
  `gap_contract = "strict_window"` declares a bounded window; combined with
  `history_class = "history_dependent"` it refuses with
  `ledgr_indicator_history_contradiction`. A custom definition without a
  history declaration is disclosed as `history_dependent`; bounded is
  declared, never inferred.
- A definition declares the bar fields it requires (`required_fields`, from
  `open`, `high`, `low`, `close` and `volume`); an undeclared custom
  definition requires the four price fields. Required-field admission tests
  exactly those fields and records every field that blocks a calculation.
  Invalid declarations refuse with `ledgr_invalid_indicator_declaration`.
- For a bounded definition `requires_bars` is the dependency width and the
  window handed to `fn`; `stable_after`, at least `requires_bars`, is the
  first eligible position. Readiness implies neither a finite value nor
  convergence. For a history-dependent definition `requires_bars` is an
  input minimum. Earlier eligible rows can affect the answer.
- Native SMA, EMA and RSI use only the declared window. Scalar R on
  stored doubles defines the answer including threshold ties. SMA uses
  `mean()`. EMA preserves constants. Flat native RSI returns 100. Their
  calculation revisions change fingerprints and config hashes on both
  clocks, including through aliases. Returns are unchanged.
- Package built-ins and registered TTR forms take exact declarations from one
  package catalogue keyed by function, selected output and algorithm-changing
  argument and, for WMA, period. Package tests check every row on hostile
  fixtures, including minimum periods and restarts. Catalogue rows carry
  no runtime tolerance. A TTR form outside the catalogue,
  including a known function with an unregistered argument or a different
  `requires_bars`, follows the custom rules. Catalogue rows also mark the
  return and volatility families: a row whose value depends on
  session-to-session price changes or price dispersion has
  `input_carry = "excluded"`; a level row is eligible. TTR `aroon` declares
  its `n + 1` dependency width in every execution mode.
- A custom definition may declare `input_carry = "excluded"` to mark itself a
  return or volatility definition; an undeclared one consumes the
  policy-treated input, disclosed as the default. The declaration enters
  rule-4 feature identity. A built-in or registered TTR row takes its family
  from the catalogue, and declaring another family on it refuses with
  `ledgr_indicator_history_contradiction`.
- A custom bounded definition that supplies both `fn` and `series_fn` is
  compared exactly unless it declares a nonzero scaled `tolerance`; a
  tolerance on any other definition refuses as a contradiction.
- Indicators may provide an optional `series_fn(bars, params)` for full-series
  precomputation. The input is one instrument's full bar series in ascending
  time order, and the output must be a numeric vector aligned to `nrow(bars)`.
- Full-series precomputation may return warmup `NA_real_` directly without
  calling `series_fn()` when `nrow(bars) < stable_after`; strategy-visible
  output remains an aligned all-`NA_real_` series for that feature/instrument.
- Feature warmup `NA_real_` and warmup `NaN` are normalized to `NA_real_`.
  Post-warmup `NA_real_` is accepted on both the scalar `fn` and the
  `series_fn` path: the cell is ready but not calculation-valid, and history
  evidence reports `calculation_non_finite`. Infinite values and post-warmup
  `NaN` values are invalid on both paths.
- Indicator fingerprints include `series_fn` when present and bind deterministic
  direct captures of `fn` and `series_fn`. Changing either function, its direct
  atomic/list captures, parameters, or warmup requirements changes the
  fingerprint. Unsupported direct captures refuse as non-deterministic. A
  captured function is represented by its function identity without recursively
  including that function's own captures. The CSV adapter represents its
  constructor-owned captured values through `params$data_hash`; public source or
  adapter labels do not authorize that private route.
- Bar-native indicator fingerprints omit declared-session history
  declarations. Under identity rule 9, as under rules 5 through 7, a declared-session feature fingerprint binds the bar-native
  fingerprint (functions, captures, `id`, `requires_bars`, `stable_after` and
  `params`, which carry the TTR version and algorithm arguments) together with
  the history class, gap behavior, required fields, input-carry family,
  tolerance and the feature-history rule version. The stored availability
  config definition carries the same declarations, so each changes config
  identity. Declaration provenance and display labels do not enter identity.

<a id="contract-context-strict-features"></a>
### Availability-Aware Strict Features

- Availability-aware features are calculated over the shared causal-history
  substrate. Every bounded and history-dependent definition runs; no
  declaration is refused for its class. Each instrument's price fields are
  treated once per preparation under the experiment's history policy: by
  default each open, high, low and close field is carried for at most five
  expected sessions, volume is never carried and
  `ledgr_history_policy(price_carry = NULL)` keeps raw inputs.
- Admission tests only a definition's required fields after treatment. A
  bounded definition's value at a session is a function of its last
  `requires_bars` expected sessions on the instrument's mask; sessions on which
  the instrument is lifetime-inactive are not counted. `fn` receives exactly
  that window and an incomplete window is `NA_real_`. A terminal interval ends
  bounded windows as well as carry (Cut 16 decision (20)): after a relisting a
  bounded definition restarts at every relisting (a run breaks at each row
  that follows a column inside a terminal interval, read from the same
  per-column terminal assertion the sticky carry barrier is derived from;
  the carry barrier itself stays sticky), needs
  `requires_bars` treated rows from the relisting and is ready again at its
  `stable_after` row, so no window mixes pre-delisting and post-relisting
  prices.
- A history-dependent definition runs once per contiguous segment of available
  input on the common axis. A missing input beyond the carry horizon or a
  lifetime-inactive interval ends the segment; the next segment restarts and
  warms up again. Restart, not skip, is the gap policy. `stable_after` is the
  first eligible position after each start or restart.
- Return- and volatility-family catalogue rows never consume a carried price:
  their calculated output is `NA_real_` wherever a required input is missing
  or would have been carried; optional output carry may still fill such a
  session from an earlier valid value, disclosed as `output_carried`.
  A custom definition declaring `input_carry = "excluded"` follows the same
  rule; an undeclared custom definition consumes the policy-treated input.
- A real print inside a knowable lifetime-inactive interval enters no
  calculation. Valuation marks never enter feature computation. Each pulse's
  value uses the lifetime and terminal facts knowable at that pulse; a
  later-known fact changes only later pulses. Features are calculated from
  the data start through each window's scoring end (see
  [Scoring And Feature Start](#contract-execution-window-start)).
- Raw missingness, input carry, required-field admission, readiness,
  calculation validity and optional output carry remain separate planes.
  Output carry fills only a session whose own required input is unavailable,
  from an earlier valid output and within the policy's output age; warm-up and
  re-warming sessions are never filled.
- Built-ins and catalogue rows are computed with the package constructor's own
  functions, so a definition that claims their identity cannot execute other
  code. A custom bounded definition that supplies `fn` and `series_fn` takes
  its values from `series_fn` per segment; the sampled causality checks under
  [Feature Path](#contract-context-feature-path) refute it against `fn`. A
  history-dependent pair is not refuted.
- Bar-native indicator fingerprints and the bar-native feature-engine identity
  omit declared-session declarations. Two earlier corrections changed
  fixed-basket results:
  TTR `aroon` declares its `n + 1` width in both modes, which changes its
  bar-native fingerprint and adds one warm-up row (Cut 16 decision (14));
  and a custom indicator whose id matches a built-in pattern (`sma_<n>`,
  `return_1`) runs its own function in both modes, in any session and
  call order, and is never replaced by the built-in (Cut 16 decision
  (19)). A run resolves each feature from the experiment's own
  definitions, which travel with its config outside config identity and the
  stored config; runs, sweeps, walk-forward and config building never write
  the session indicator registry, which a run reads only for an id its
  config does not carry. A stored fingerprint that matches neither the
  built-in nor a resolvable indicator refuses with `ledgr_run_hash_mismatch`.
  The availability feature-engine
  identity binds every helper of this calculation.

<a id="contract-context-ttr-adapter"></a>
### TTR Adapter

- TTR indicators created by `ledgr_ind_ttr()` store TTR function name, TTR
  version, input shape, output column, and forwarded TTR arguments in indicator
  params. Only `params$args` are forwarded to TTR; metadata fields are identity
  fields for fingerprints and diagnostics.
- TTR warmup inference is allowed only for functions listed by
  `ledgr_ind_ttr_warmup_rules()`. Each listed rule must be deterministic from
  explicit arguments alone. The minimum period is one. MACD uses
  `max(nFast, nSlow) + nSig - 1` for every output in either order. Aroon depends
  on `n + 1` rows even though TTR returns a partial-window value at row `n`.
- The adapter preserves provider arithmetic, including finite residuals.
  Verification covers inputs, output selection, alignment and agreement
  with that provider on the promised history. It makes no claim of
  mathematical correctness, convergence or equality across versions.
  There is no runtime shadow calculation or indicator-specific repair.
- SMA, non-cumulative runMean, EMA, RSI, MACD, BBands, CCI, CMF, MFI,
  ATR `atr` and WMA(1) use eligible segments. The remaining registered
  ATR columns, ROC, momentum, aroon, DonchianChannel, runSD, runVar,
  runMAD and WMA from period two are bounded. For the last four the
  evidence is empirical comparison with isolated windows.
- Both constructors refuse every form of DPO, SAR and ZigZag with
  `ledgr_invalid_args` before deferral or provider execution. A custom
  causal window can use `ledgr_indicator()`.
- Resolved adapter definitions bind the provider version. Check it at
  concrete declared-session admission (no run on refusal) and on entry to
  feature preparation, including resolved factories and both clocks. A mismatch
  raises `ledgr_indicator_provider_version_mismatch` before strategy entry.
  Registered durable attempts record `FAILED`. Returning a completed ID,
  recovering a committed fold, and validating finalized INCOMPLETE evidence
  skip the preparation check. Resolution can still precede registration.
  Custom provider metadata remains the author's claim.
- Registered TTR forms are package catalogue rows keyed by function, output and
  algorithm-changing argument (`maType`, `wilder`); each row declares its
  history class, required fields and input-carry family. WMA also keys
  on the period split. Any other argument combination or a different
  `requires_bars` follows the custom rules. Multi-output bundles flatten to
  ordinary catalogue rows, one per output.
- TTR adapter parity tests must cover every listed warmup rule and every
  documented multi-output column. Derived outputs such as MACD `histogram` are
  verified against the documented derivation applied to direct TTR output, not
  against a nonexistent TTR column.
- Supported TTR indicators must handle short samples consistently: validly
  constructed indicators should produce aligned warmup `NA_real_` values rather
  than leaking low-level TTR errors from ordinary feature precomputation.
- TTR input mappings are adapter contracts: `close` maps to `bars$close`, `hl`
  maps to `High/Low`, `hlc` maps to `High/Low/Close`, `ohlc` maps to
  `Open/High/Low/Close`, and `hlcv` maps to `High/Low/Close/Volume`. The
  mapped fields are the definition's required fields.
- TTR-backed generated IDs use rules-table `id_args` first and then any other
  supplied scalar arguments in sorted order before the optional output suffix.
  Users must provide `id` explicitly when non-scalar TTR arguments would make a
  generated ID ambiguous.
- `ledgr_feature_id()` is a discovery helper over existing `ledgr_indicator`
  IDs. It must not generate aliases, rename indicators, or change fingerprint
  semantics; list input returns IDs in list order.

<a id="contract-context-feature-path"></a>
### Feature Path And Intent Constructors

- Fn-only indicators remain supported. `fn` receives exactly the last
  `requires_bars` calculation rows ending at the current session (expected
  sessions for a bounded definition), never an expanding full-history window.
- Availability-aware feature preparation checks causality before it returns,
  so a refusal precedes the fold or sweep candidates it prepares for and any
  precompute payload.
  Each concrete definition, including built-ins, catalogue rows and fn-only
  definitions, is probed once on the instrument with the most calculated
  cells, at no more than four fixed positions among its calculated cells with
  later history in their calculation range (the first, the last and the two
  interior thirds). The value recomputed on the history ending at a position
  must equal the prepared value exactly, or preparation refuses with
  `ledgr_feature_lookahead_detected`, naming the definition, instrument and
  session. A custom bounded definition that supplies both `fn` and
  `series_fn` is also refuted at the same positions: `fn` on its window must
  equal the `series_fn` value on the full causal prefix exactly, or within a
  declared nonzero tolerance that enters its fingerprint, or preparation
  refuses with `ledgr_indicator_gap_parity`. History-dependent pairs are not
  refuted. Package tests compare built-ins and catalogue adapters to their
  respective references. Production probes sample prefixes. Their cost
  is a fixed number of recomputations of one instrument per definition.
  Passing them does not prove a definition causal.
- A durable `ledgr_run()` prepares features after it registers the run, so a
  refused definition leaves that run recorded `FAILED` with no strategy call,
  ledger event or equity row (Cut 16 decision 18); sweep and precompute
  refusals write nothing. The segmented feature engine and its admission checks
  serve both execution clocks.
- Feature computation follows one uncached production path. Explicit
  `ledgr_precomputed_features` payloads are validated against current feature
  identity before reuse; a mismatch refuses before candidate execution.
- In public workflows, `ctx$flat()` creates a full named target vector
  initialized to flat positions. It is appropriate when unspecified instruments
  should go flat.
- In public workflows, `ctx$hold()` creates a full named target vector
  initialized from current holdings. It is appropriate for hold-unless-signal
  strategies and rebalance throttling.
- Interactive pulse and indicator tools are read-only against persistent ledgr
  tables.

## Result Contract

<a id="contract-result-read-surfaces"></a>
### Result Reads And Explanations
- `ledgr_walk_forward_grid(snapshot, session_id)` reads a verified snapshot
  and returns a tibble in admission order with `session_id`,
  `candidate_label`, `params_hash`, `feature_params_hash`, `params` and
  `feature_params`. The last two columns contain native R records.
  Verify both fingerprints, complete membership, the session envelope
  and every recorded training pair in one consistent read. Invalid
  membership or identity raises `ledgr_walk_forward_invalid_session`,
  malformed owners or values raise `ledgr_parameter_evidence_invalid`.
  Admission alone proves no evaluation. Join on session and both full
  fingerprints. The bounded print is offline. Ordinary opening, by-ID
  reads and extraction do not load grid payloads.
Accepted change pending: [inspection and reporting](decisions.md#inspection-reporting-api).
- Check handle, config and registered snapshot identity on each operation.
  Ledger, equity, returns, metrics, bar-native fills and trades use local
  evidence alone. Metrics consult the completion row directly and withhold
  annualised fields only for present evidence with incomplete performance.
  No fills means no alignment. For session fills and trades, verify the
  bound calendar before alignment. Missing or ambiguous associations in
  a valid calendar remain typed missing. A missing required source refuses.
- Prove the bound snapshot with the registered root before diagnostic
  decoding, explanations, detailed completion with evidence, snapshot-backed
  availability, valuation, sizing currency, corporate-action and warmup reads, backtest
  print and summary. Reuse an eligible proof and release any attachment
  at operation end. Never recover, persist answers or execute callbacks
  during inspection.
- `summary(bt)` returns a visible `ledgr_backtest_summary` list: `run_id`;
  `metrics`, the `ledgr_compute_metrics()` value for the same arguments
  with its attributes; `withheld` and `withheld_reason`, those attributes
  as fields (`character(0)` and `NA_character_` when nothing is withheld);
  `capital` (opening cash, initial equity and final equity); `completion`,
  `valuation`, `actions` and `sizing`; and the `schedule`,
  `warmup`, `execution_timing`, `quantity_step` and `off_session_bars`
  values its print renders. The overview reads inside one held
  connection. Its print performs no I/O and returns its input invisibly.
  `summary(bt, what = )` with `"completion"`, `"valuation"`, `"actions"`
  or `"sizing"` calls only that producer before any overview hold, keeps
  its boundary and refusals (completion proves the snapshot only when a
  completion row exists; valuation answers `not_applicable` before any
  connection on a bar-native run; actions and sizing prove it), never
  retries through the overview, and returns a value identical to the
  overview component. Sizing has class `ledgr_sizing_summary`. A `what`
  outside those four and `"overview"` refuses with
  `ledgr_invalid_summary_what` under `ledgr_invalid_args`; unused
  arguments, a `metrics` value other than `"standard"` (by name or
  position) and a non-`NULL` `metric_context` or `risk_free_rate` on a
  focused read refuse with `ledgr_invalid_args`. Every refusal fires
  before a connection opens; the forwarded defaults pass. A named or
  otherwise attributed selector reads as its bare string.
- The overview and summary lead with the run ID and recorded status, then
  the valued period or the requested and valued windows when they differ.
  When no portfolio valuation was possible, they say so and omit the prefix
  heading. Any required
  assumption warning and its declaring arguments precede the returns.
  Without completion evidence they report the recorded status and explain
  that coverage cannot be verified. Metric admissibility is unchanged.
  The stop reason appears once, in the stop block, or in the Reason row of
  focused completion. The stop block identifies the recorded stop time
  and affected holdings when available.
  In the financial displays, dollar amounts below a magnitude of 1e12 use
  fixed cents and percentages below a ratio magnitude of 1e10 use fixed
  notation. Larger amounts and percentages use scientific notation. Counts
  use integer notation. In each financial block, `withheld`, `unavailable` and
  `N/A` end at the percentage column, with any qualification after the label.
  The overview groups initial and final equity, total and annualized
  return, maximum drawdown, Sharpe ratio and closed trades. Initial equity
  is portfolio equity at the first recorded valuation, the denominator of
  total return. It can differ from wealth immediately before execution
  begins. Opening cash is shown separately when it differs from initial
  equity. The overview uses the default metric context and admissibility
  and raises the same inconsistent-calendar warning as the summary.
  It retains economic-event and price-basis disclosures, held and sealed
  corporate-action refusal counts when facts were refused, and material
  valuation and point-in-time limitations. A run that did not finish names
  `summary(bt, what = "completion")`.
  The summary groups Performance, Risk, Trading and Exposure, followed by
  execution clock, quantity-step policy, annualization, warnings and routes
  to further evidence.

- Results are derived from ledger and equity tables.
- `print()`, `summary()`, `plot()`, and `tibble::as_tibble()` must not mutate the
  backtest object or persistent run state.
- Warmup and zero-trade diagnostics may appear on result-inspection surfaces
  such as `summary(bt)`, but they must not mutate the backtest object,
  persistent run state, result tables, metrics, or run identity.
- Ordinary result-access APIs over durable `ledgr_backtest` handles should use
  per-operation read connections where practical so inspecting results does not
  leave a DuckDB connection open and block a later write in the same session.
- `tibble::as_tibble(bt, what = ...)` supports the closed result set:
  `equity`, `returns`, `fills`, `trades`, `ledger`, `diagnostics`,
  `availability` and `reconciliation`. Every run result table carries
  `run_id`: `equity`, `returns`, `fills`, `trades` and `availability` lead
  with it, as character equal to the handle's run ID and also on zero rows,
  added at this shared boundary without a read (maintainer decision M1,
  Cut 58); the other three tables store it.
- `ledgr_results(bt, what = ...)` is the package-prefixed wrapper over that
  same result path. It must delegate to `tibble::as_tibble()` and must not
  duplicate reconstruction logic.
- `ledgr_results(bt, what = ...)` may return a ledgr-owned tibble subclass for
  display. That subclass must remain tibble-compatible, and
  `tibble::as_tibble()` must expose the raw result table.
- `diagnostics` is the ordered logical trace recorded by every run. One
  decoder owns full and filtered diagnostic reads and the exact summaries
  derived from them; consumers do not treat the physical diagnostic table as
  the logical trace. The decoder preserves column order and types, typed
  missing values, exact values, timestamps, associations,
  row order and `diagnostic_seq`. It executes no strategy, custom indicator,
  risk or cost callback and writes no persistent table, projection, metadata
  or cache.
  Filtered explanation reads decode only their requested dependency window;
  `availability` is the common execution-state view, using prepared constants
  on a bar-native fixed basket and sealed facts plus the stored effective plan
  on a declared-session clock. Neither
  view executes strategy code, reconstructs a strategy target, writes durable
  rows, or changes run identity.
  Whole-trace validation, or its valid persisted-state proof, precedes every
  diagnostic result, including point/filtered reads; only the requested
  dependency window is decoded. That proof does not stand for the decision
  axis a read rebuilds: a read that generates holds compares, in its own
  statement, the member list of every header in its time scope with the
  header's [`member_digest`](#contract-persistence-fold-evidence), and a
  point read its header's whole list, also when a stored row answers it. A
  read whose filters select no row still refuses an unproved axis. A read of
  one cell whose decision is stored generates no hold. A held nonmember of a
  header in scope needs a stored decision or a finite sealed close, or the
  read refuses. The availability views are checked on the axis and flags
  they publish, before any instrument filter. The flags are read by
  instrument ID; a missing or ambiguous flag refuses; a held flag is the one
  the decision-time position gives; and the published values are the checked
  ones. At each committed header the members come first with the header's
  digest, the rest are held, unique and in byte order, and the axis fills
  the header's cells. A pulse at which the
  decoded trace holds an instrument decision must have a header; at other
  times the views project as before.
  An availability or explanation read sees one committed state of the store,
  from the decision trace through membership, positions, marks and header
  checks to the published projection. The store gate, the run's source
  binding and the snapshot's seal check come before that state. On an idle
  connection ledgr opens its
  own read transaction and rolls it back on every exit, a refusal and an
  interrupt included; it writes nothing. A caller's active transaction is
  borrowed, neither committed nor rolled back, and validated cold. Inside
  ledgr's own read transaction the persisted-state proof may be used and is
  never stored: it is stored only by validation outside a transaction, before
  the read, and only when the store token is the same before and after that
  validation, and it is used only while the store token, read after the
  transaction's snapshot of the run store is fixed, equals the stored one. A
  separately attached snapshot file is read-only on the connection, and its
  snapshot is fixed at its first read. Where the token differs or
  cannot be taken, the read validates its own snapshot. The token sees a
  commit through the size and modification time of the store files. It
  supports reuse and guarantees nothing: a change that left both unchanged (a
  commit inside one file-time tick, or a file replaced by one of the same
  size and time) would not be seen by it, and each read statement proves its
  own axis whether or not a proof is reused.
  `feature_identity` and `detail` are native list-columns. Absent records
  give `NULL` and an explicitly empty detail gives `list()`. Keep the
  memory sink's restricted retention and original diagnostic sequences.
  `reconciliation` projects the typed physical rows in sequence order
  after the same validation, without generating decisions. It returns
  `run_id`, `diagnostic_seq`, `ts_utc`, `cash_before`, `virtual_final_cash`,
  `recorded_final_cash`, `intended_gross_exposure`, `post_risk_gross_exposure`,
  `actual_gross_exposure` and `exposure_basis`. The trace retains the marker
  with `NULL` detail. Run and sequence join a row to its marker only; the
  cash at a decision joins on decision time (an explanation's `ts_utc` or an
  execution row's `decision_ts_utc`). A lawful absence returns
  zero typed rows. Corrupt required evidence refuses `ledgr_diagnostic_corrupt`.
  Other result readers retain their existing validation boundaries; damage
  to diagnostic explanations does not add a refusal to their independent
  economic tables. The full logical trace remains available by default.
- Availability result reads derive marks from history starting at the data
  start, as the fold does, so a run's first pulse may report a stale mark from
  before its scoring start. A continued carry window's final decision is
  executed and recorded by that run at the following session's open; its
  results, explanations and completion evidence read that execution from the
  run's own configured final execution instant.
- `ledgr_run_explain(bt, instrument_id, ts_utc)` joins one retained decision
  trace to its availability, execution, valuation, feature-identity, position,
  and terminal evidence. The `ledgr_run_explanation` tibble uses filtered
  trace and availability reads. It prints offline as a single-decision record,
  history, selection or empty result, preserving exact recorded codes and
  using only evidence in the returned value. `ts_utc` is decision time.
  Count linked attempts per decision and instrument before reading execution
  fields. Zero leaves `execution_ts_utc` missing. One supplies the recorded
  UTC time, also missing for a final-pulse refusal without an execution
  opportunity. Use outcome and reason to distinguish it from no action.
  More refuses `ledgr_run_explanation_unavailable`. The explanation alone
  labels feature evidence `recorded`, `configured` (fallback, no claim of
  use) or `absent` in `feature_identity_source`. It returns the same row
  after close/reopen. Missing decision trace fails
  `ledgr_run_explanation_unavailable`; the function must not invent an intent
  from positions, facts, or current strategy code.
- The explanation row exposes its run, decision, availability, target,
  execution, valuation, resulting-position, and completion fields directly.
  When an unchanged target has no execution diagnostic, `execution_outcome`
  is `no_action` and `execution_reason` plus `execution_reasons` are
  `no_target_change`. Those values are explain-time defaults, not durable
  diagnostic reason codes, and are never persisted.

<a id="contract-result-completion-and-valuation"></a>
### Completion And Valuation Disclosure
- `summary(bt, what = "completion")$insufficient_cash_count` counts validated
  logical diagnostics for that run with stage `execution`, outcome
  `no_fill` and primary `reason_code` of `insufficient_cash`. Count each
  such row once, including repeated attempts and recorded executions on
  a stop session or at a carried window's execution boundary. A secondary
  reason in `trading_halted|insufficient_cash` contributes zero because
  the halt independently prevents the fill. Return a scalar integer,
  `0L` for no matches and `NA_integer_` without completion evidence.
  Corrupt required diagnostics retain their existing refusal. The overview
  carries the same value in `summary(bt)$completion`. The focused value
  includes `run_id`. Without completion
  evidence the value's `completion_status` is the run's persisted status,
  taken from the run row the read already loads; its evidence fields stay
  typed missing.
  `first_insufficient_cash_instrument_id` and
  `first_insufficient_cash_decision_ts_utc` name the first counted row by
  decision time, then diagnostic sequence, from the rows decoded for the
  count, with no further query; they are `NA_character_` and a missing UTC
  time when the count is `0L` or unavailable.
  `print(bt)`, `summary(bt)` and printed completion disclose the count
  once when positive and direct those cases to the
  diagnostics and to an executable `ledgr_run_explain()` call keyed by the
  first counted row. The count uses singular or plural wording. Zero is
  silent. A missing count prints `Cash refusal count unavailable.`
  Cash refusals leave
  window completion, stop evidence and affected IDs unchanged. Run info,
  metrics and inventory do not acquire the count.
- `ledgr_run_info()` and `summary()` project existing terminal completion
  evidence read-only. Every run exposes requested and achieved
  windows, terminal status and stop reason, last fully valued and executed
  times, complete or incomplete performance, and affected instrument IDs from
  recorded stop diagnostics; inspection must not reconstruct or persist it.
  When a valuation is recorded, the focused completion print shows its last
  fully valued time as Valued Through. With completion evidence it prints
  Last Execution, using `none recorded` for a missing timestamp. For a stop, Reason shows the
  plain explanation and Reason Code the recorded code. Both say
  `not recorded` if the code is missing.
- `ledgr_results(bt, what = "fills")` returns execution fill rows, including
  opening and closing actions. `ledgr_results(bt, what = "trades")` returns
  closed trade rows only. Public `n_trades` and `win_rate` metrics are computed
  from closed trade rows, so open-only fills do not count as trades until
  quantity is closed.
- Public fill `ts_utc` is economic execution time. Declared-session version-2
  fills use the next declared session opening, while equity remains stamped at
  the close pulse. The read-only `recording_pulse_ts_utc` column is derived from
  the typed fill time and the run's declared session-opportunity calendar,
  without reading execution diagnostics. A unique session opening maps to its
  session close; an unavailable or ambiguous association remains typed missing.
  recorded fill association and sealed session facts; it is not persisted and
  remains `NA` when the association is missing or ambiguous. Bar-native
  alignment is the fill timestamp. Align fills to equity only after grouping fills
  by recording pulse, so multiple fills cannot duplicate equity rows.
- Timestamp display options are print-only. `options(ledgr.print_ts_utc =
  "auto")` may compact all-midnight UTC timestamps to dates in ledgr-owned
  print paths, but returned and stored `ts_utc` values remain POSIXct UTC.
- `ledgr_run_compare()` reads stored completed-run artifacts only. It must not
  rerun strategy code, evaluate recovered source, or mutate the experiment
  store while producing comparison tables.
- With explicit `run_ids`, `ledgr_run_compare()` rejects every non-`DONE` run
  with `ledgr_run_not_complete`. Without `run_ids`, it excludes non-`DONE`
  rows and discloses the attempted, done, incomplete and failed counts in its
  `selection_counts` attribute and print. An incomplete horizon changes the meaning of return, Sharpe,
  and drawdown rather than merely qualifying those metrics. The completion-aware
  run inventory is the supported side-by-side view of runs with different
  horizons.
- `ledgr_run_compare()` returns raw numeric metric columns for ranking and
  filtering. Percentage formatting is a print-only concern; users must not need
  to parse display strings such as `"+5.2%"` to rank runs.
- Run information, reopened summaries, and comparisons expose timing version
  and convention provenance. Comparison metadata reports selected-set-wide
  `fill_timing_comparable` and `fill_timing_comparability_reason` without
  filtering or changing recorded metrics. Differing conventions cannot
  support fill equivalence; matching conventions establish timing
  compatibility only, not economic equivalence.
- `ledgr_run_tag()`, `ledgr_run_untag()`, and `ledgr_run_tags()` manage mutable
  run grouping metadata in `run_tags`. Tags must not alter run identity hashes,
  stored artifacts, comparison semantics, or strategy provenance.
- Metrics are descriptive only and must never feed back into strategy execution.

<a id="contract-result-corporate-actions"></a>
### Corporate Actions And Valuation
- The overview and financial summary describe the four existing economic-event
  fidelity states in sentences. The financial summary puts modeled events,
  supplied events with no effect on held instruments, and a declared price
  basis below annualization. The financial displays separate run outcomes from
  data limitations, including absent economic-event facts, unknown price
  adjustments and recorded knowledge-time assumptions. With an undeclared
  price basis, possible double counting is disclosed when corporate-action
  cash was posted. For unsupported fidelity all three displays say
  "Economic events unsupported. At least one supplied effect was not represented."
  The focused actions print renders the full policy record and terminal
  outcomes. These disclosures cover the modeled event families (Cut 20 LDG-3108).
- Terminal outcomes extend `summary(bt, what = "actions")` and
  `corporate_action_fidelity`; there is no separate terminal headline. Its
  `terminal_outcomes` table lists every scheduled and lifetime `DISPOSITION`
  with source, terminal event, matched label, choice, whether the choice was
  `declared` or `default`, an assumption label, price, quantity, proceeds and
  realized model P&L. A defaulted frozen-fallback write-off reads exactly
  `default: assumed worthless`. Settlement evidence is reported as evidence,
  not as an assumption.
- A corporate-action fact whose effect ledgr does not represent takes the
  unsupported-quantity route when its parent is held at entitlement: a
  complete fact of a subtype outside `ordinary_cash_dividend`,
  `cash_acquisition`, `stock_acquisition`, `mixed_acquisition` and
  `spin_off`, and a refused fact (`complete = FALSE`) of any subtype. Under
  `unsupported_quantity = "refuse"` (the strict preset) a run stops
  `INCOMPLETE` with `corporate_action_quantity_refused` at the fact's
  effective pulse; a held fact with no
  effective clock has no effective pulse, so under either value it only
  counts in `unsupported_facts` and makes `corporate_action_fidelity` read
  `unsupported`; otherwise nothing posts, the
  fact counts in `unsupported_facts` and `corporate_action_fidelity` is
  `unsupported`. Ingest keeps the subtype
  vocabulary open (Cut 12 LDG-2996; Cut 17 LDG-3089).
- `summary(bt, what = "actions")` discloses refused facts in two counts
  keyed by sealed `refusal_reason`: `sealed_refusal_counts` counts every
  sealed refused fact, and `refusal_counts` counts those whose parent the run
  held at entitlement, with `refusal_entitled_quantity` summing their
  absolute entitled parent quantities. `print()` and `summary()` show both
  counts. An unheld refused fact changes neither fidelity nor the run outcome
  (Cut 17 LDG-3089).
- The summary's `choice_counts` counts exercised choices: the cash amount and
  posting choices once per corporate-action `CASHFLOW`, the terminal choices
  once per `DISPOSITION`, and `unsupported_quantity.report_only` once per held
  fact on the unsupported-quantity route under `"report_only"`, refused facts
  included, so there it equals `unsupported_facts`. Every `refuse` choice
  reads 0: a refusal is reported by the run's status and stop reason, not
  counted here (Cut 17 LDG-3091; Cut 6 LDG-3174).
- `summary(bt, what = "valuation")` reports one run's valuation state (`current`,
  `stale`, `frozen`, or `not_applicable` for bar-native runs), stale and frozen
  instrument-sessions and holdings, longest stale age and longest freeze,
  maximum frozen gross value and equity weight, frozen-at-end count, value
  and weight, and `total_return_if_frozen_worthless`. That field subtracts
  the frozen-at-end marked value from final equity before computing endpoint
  return; it is a long-only bound, not a corrected return, Sharpe or
  drawdown. Stored equity and standard metrics are unchanged.
- During a freeze, cash, quantity and ledger accounting are exact under the
  declared model, but equity is an assumption-backed estimate. Endpoint
  return converges once every freeze resolves, provided the carried marks
  changed no decision in between; path statistics may remain distorted
  because the price move books on the resumption date.
- The overview and summary disclose stale and frozen marks when present.
  A valuation stop identifies the unvalued holdings and stop pulse in
  the stop block. The focused valuation print retains the detailed mark
  state and names the reason in its stop headline.
  `summary(bt, what = "valuation")` records them in
  `valuation_stop_reason`, `valuation_stop_ts_utc` and
  `valuation_stop_instruments`. Whenever the run entered frozen
  valuation or used an assumed terminal outcome, they print one warning before
  any metric that names each assumption and the argument that declared it;
  the summary's lead carries it as one line naming the assumptions, and the
  lines naming each declaring argument follow the lead, ahead of the metric
  sections.
  The warning has no materiality threshold. Refused exhaustion, settlement
  evidence alone and a clean run do not warn, and a bar-native run shows no
  valuation output.

<a id="contract-result-reconstruction"></a>
### State Reconstruction

- `ledgr_state_reconstruct(run_id, con)` requires an idle DuckDB connection.
  Refuse an active or aborted caller transaction with `ledgr_invalid_con`
  before reading markers. Never end the caller's transaction. Resolve any
  preliminary binding and manage owned attachments outside the transaction.
  Inside one owned transaction recheck the store, run and source agreement,
  recompute the complete rule-6 root of that source against the registered
  root even on a warm hit, read its marks and the run ledger, rebuild and
  compare, and finish any repair or publication. If a consistent view cannot be established,
  refuse. A failure leaves persistent rows unchanged, including on reconnect.
- For a `FAILED` or `RUNNING` row, verify the registered config identity
  and committed completion against the bound source and calendar. Publish
  the exact equity prefix, intended status and status telemetry together.
  Clear the attempt error, derive schedule counts from the declaration and
  calendar, preserve measured clocks and never invent missing observations.
  No strategy execution, research package loading or inferred selection.
  Without committed completion, refuse and direct the caller to full
  admission through `ledgr_run()`. A contradictory proof cannot authorize
  publication or a new attempt. `ledgr_run_open()` remains read-only.
- Reopening an incomplete run and reconstruction derive the same calendar
  from the verified recorded source, each retaining its own proof and
  source lifetime. Use ordered distinct sealed instants with complete
  registered-universe coverage for bars, or the full declared sessions
  including open sessions without observations. A permitted continuation
  adds only the next execution opportunity. Never derive pulses from
  surviving equity rows.
- Validate the whole committed decision trace, each header's
  [`member_digest`](#contract-persistence-fold-evidence) with it, before any
  replay, repair or status publication, for `DONE` and `INCOMPLETE` alike.
  Recovery reads the stored digests and never derives them.
- The ledger remains the authoritative source for economic reconstruction.
  Recovery refuses a detectable contradiction between the ledger and the
  run's retained evidence before replay, repair or publication, with
  `ledgr_diagnostic_corrupt`, and leaves persistent state unchanged: a
  ledger fill edited away from the fill the run's diagnostic trace recorded
  is such a contradiction. Snapshot verification does not authenticate
  ledger events. A coherent alteration that evades the available
  consistency checks can still affect reconstruction.
- Validate terminal evidence against the run calendar. An `INCOMPLETE`
  stop must agree in stage, reason and pulse, including before the first
  valuation. In that case verify the config and return the opening positions
  with typed zero-row cash, P&L and equity tables and no synthetic timestamp.
  This applies to publication and repair. An empty `DONE` prefix is invalid.
  Use all required closes on the prepared bar timestamps for bar-native
  runs. On declared sessions, use each held instrument's last observed close
  through the pulse, including eligible pre-window history, as in the fold.
  Never look ahead, re-execute strategy code or change execution times.
  The state and cash and position checks end at the last fully valued pulse.
  A later fill, including one on an INCOMPLETE run, stays in ledger and fills.
- For an already terminal run, compare all ordered equity values and
  timestamp instants exactly. On equality write nothing. Otherwise replace
  only the run's equity rows atomically, including a missing or partial
  projection. Refuse detected contradictions.
- `ledgr_run_fills()` and `ledgr_results(bt, "equity")` are user-facing
  read helpers over existing run artifacts; they must not become alternate
  reconstruction implementations.
- Current runs retain their recorded config, hashes, events, diagnostics,
  projections, completion evidence, and fill timestamps byte for byte. Reads
  may classify timing provenance and derive unambiguous pulse alignment, but
  must not write it back, replay strategy code, recompute fill eligibility, or
  restamp recorded events.

<a id="contract-result-fills-and-sweep-restoration"></a>
### Fills And Sweep Restoration

- `ledgr_run_fills(bt)` has exactly one public formal and eagerly returns the
  full fills-schema tibble for empty and populated runs: the columns and
  values of `ledgr_results(bt, "fills")`, with `run_id` first (Cut 58). It has no public
  cursor, lazy-read, or row-threshold mode. A continued carry window's
  boundary fill belongs to the deciding run and is returned by it with its
  next-session execution timestamp; the next window's run does not repeat it.
  Training sweeps never continue a window.
- When one source fill reverses a position and projects to derived CLOSE and
  OPEN rows, its fee is allocated pro rata by the non-negative absolute leg
  quantities. The derived fees for that event must sum to its source fee in
  durable, reconstructed and memory-backed projections.
  This projection rule must not change cash, lot state, realized PnL, or closed
  trade metrics. The fold's leg group and the stored fills reader split each
  fill row's fee with the one rule (`ledgr_fill_leg_fees()`): the closing
  leg takes
  `fee * close_qty / (close_qty + open_qty)` and the opening leg the fee less
  that amount, and a row without a positive finite total leg quantity
  assigns no leg fee. The lot kernel's realized P&L delta for a fill
  subtracts the whole fee from its closing realization (LR-21).
- In the fills reader and the fold's leg group, a `CLOSE` row's
  `realized_pnl` is that leg's own FIFO realization (its closed quantity
  against the consumed lots' prices, before any fee) and an `OPEN` row's is
  0; it is neither the fill's fee-net realized delta nor the book's running
  realized total (LR-11).
- For classed sweep input, `ledgr_sweep_review()` restores `review$ranked` as a
  `ledgr_sweep_results` view with applicable source and risk lineage, including
  `risk_chain_hash` and `risk_plan`. Compatible plain input must not gain
  invented lineage. `review$top` is a lineage-free presentation table, not a
  promotion-ready candidate surface. Direct review extraction preserves the
  exact candidate and [promotion audit](#contract-promotion-commit) of
  extraction from `review$ranked`, including order, position and any
  original row and lineage. Never rerun or parse `rank_by`. Require
  `top` to cover the first `min(n, nrow(ranked))` rows in order and
  agree on shared native fields, including flags and scores. Settings
  text supplies no selection evidence. Rebuild stale reviews from the
  intended population.
- Sweep-result restoration preserves `risk_chain_hash` and `risk_plan`
  when present and preserves their absence on compatible plain input as `NULL`
  rather than
  synthesizing provenance.

<a id="contract-result-standard-metrics"></a>
### Standard Metrics

- Omitting the calendar from any public metric-context constructor keeps the
  US-equity daily convention and marks its stored, hash-excluded display label
  `(default)`. Experiment plans, experiments and the financial summary
  disclose that default. The financial summary carries it through durable reopen. Explicit US-equity and crypto calendars
  remain unmarked; labels never alter metric values or identity (Cut 20
  LDG-3107).
- Public standard metrics use the equity rows returned by
  `ledgr_results(bt, what = "equity")` and the closed trade rows returned by
  `ledgr_results(bt, what = "trades")`.
- `initial_equity` is the `equity` value in the first public equity row for the
  completed run. Total return is `final_equity / initial_equity - 1`, where
  `final_equity` is the `equity` value in the last public equity row. If no
  equity row exists or `initial_equity` is zero, total return is `NA`.
- After calculation, a recorded `complete_performance = FALSE` withholds
  annualized return, annualized volatility and Sharpe ratio as `NA_real_`
  for committed runs, sweeps and both walk-forward windows. This supersedes
  Cut 11 LDG-3202 for incomplete sweep and training volatility and Sharpe.
  A supplied rate on such a row must be a missing double. Finite values,
  infinities and NaN contradict withholding. A scoring error takes
  precedence in [comparison](#contract-execution-walk-forward-folds).
  Neither a missing record nor status alone establishes this policy.
  Keep achieved final equity, return, drawdown, closed trades, win rate,
  average trade and time in market where defined. Exposure uses the
  achieved valued timestamps as its denominator.
- Annualized return is the geometric annualized return from the same first and
  last public equity rows: `(final_equity / initial_equity)^(1 / years) - 1`,
  where `years = (n_equity_rows - 1) / bars_per_year`. If fewer than two equity
  rows exist, `bars_per_year` is invalid, or `initial_equity` is zero, the
  metric is `NA`.
- Max drawdown is the maximum peak-to-trough decline in public equity rows:
  `min(equity / cummax(equity) - 1)`.
- Annualized volatility is `sd(period_returns) * sqrt(bars_per_year)`, where
  `period_returns` are adjacent public equity-row returns
  `equity[t] / equity[t - 1] - 1`. If fewer than two period returns exist, the
  metric is `NA`.
- The standard metric set ships `sharpe_ratio`.
- Sharpe-style metrics are computed from period excess returns:
  `excess_return[t] = equity_return[t] - rf_period_return[t]`. The annualized
  ratio is `mean(excess_return) / sd(excess_return) * sqrt(bars_per_year)`.
  The formula consumes a pulse-aligned per-period risk-free return vector; the
  source of that vector must not change the formula.
- The risk-free-rate provider is a scalar annual rate expressed
  as a decimal, so `0.02` means two percent per year. The default is `0`.
  Conversion to a per-period return is geometric:
  `(1 + rf_annual)^(1 / bars_per_year) - 1`. Non-finite rates, rates less than
  or equal to `-1`, or invalid `bars_per_year` values make the metric `NA`
  rather than producing misleading values.
- Time-varying risk-free-rate series and real data providers such as FRED,
  Treasury, ECB, or central-bank adapters are not supported. The metric formula
  consumes only the pulse-aligned `rf_period_return` vector described above.
- Risk-adjusted metrics must not silently assume daily bars. They reuse the
  documented `bars_per_year` cadence contract and must either snap known
  cadences, accept an explicit provider value, or fail/defer loudly when
  cadence is unknown.
- Run, sweep, comparison, and walk-forward metric surfaces emit the classed
  `ledgr_metric_context_cadence_mismatch` warning when a daily calendar is
  applied to evidence whose observed median interval is clearly subdaily. An
  explicit intraday calendar stays quiet. This is an honesty guardrail only:
  it must not change metric values, metric recipes, stored evidence,
  metric-context hashes, or run, sweep, candidate, session, promotion, or
  walk-forward identity, and it does not authorize first-class intraday
  execution behavior.
- Sharpe-style metrics return `NA_real_` for short samples, all-missing return
  inputs, invalid adjacent equity returns, flat equity, and constant-return
  cases. Near-zero excess-return volatility is defined as
  `sd(excess_return) <= .Machine$double.eps`. Infinite Sharpe values must not
  be emitted silently.
- Sortino, Calmar, Omega, information ratio, alpha/beta, benchmark-relative
  metrics, VaR, and tail-risk metrics are deferred until the standard
  risk-metric contract is stable.
- Optional PerformanceAnalytics parity tests are external evidence only. They
  must name the exact PerformanceAnalytics functions, annualization scale, and
  risk-free-rate units used for comparison, and they must not redefine ledgr's
  owned metric formulas or become a runtime dependency.

<a id="contract-result-return-panels"></a>
### Return Panels And Retained Evidence

- `ledgr_return_panel()` constructs source-neutral return evidence from clean
  candidate period returns. `ledgr_sweep_returns_panel()` is the sweep-sourced
  accessor into the same `ledgr_return_panel` contract. Diagnostic panels must
  preserve deterministic row-label ordering, deterministic candidate-column
  ordering, explicit structural first-row handling for retained
  `period_return`, and completed/excluded candidate reporting when sourced
  from a sweep. Complete-panel consumers must fail closed when selected
  completed candidates do not share a common timestamp grid after first-row
  handling. Every panel carries a source-neutral `panel_hash` over normalized
  evidence only: schema tag, value, ordered candidate ids, ordered labels, and
  the return matrix. `panel_hash` is evidence provenance only and must not
  participate in execution, sweep, candidate, promotion, run, config, or
  walk-forward identity. Optional package projections such as `xts` are
  external evidence only and must remain `Suggests`-only with no `NAMESPACE`
  imports.
- Retained observations must match the source sweep, original candidate row
  and ID before narrowing. A filtered view may inherit rows for proved
  omitted owners. Save only member observations, preserving the full input
  map. Reject stored orphans and inconsistent evidence before projection.
  Missing promised evidence carries `reason = "missing_promised_evidence"`.
- Long returns carry each owner's terminal status, including on the structural
  first missing return. Each history spans the recorded achieved endpoints
  with distinct increasing timestamps and consecutive saved pulse indexes
  starting at one. A stop before valuation supplies a typed empty prefix.
  `INCOMPLETE` prefixes remain visible as explicitly incomplete evidence,
  but complete-panel projections, selection, candidate extraction, and
  promotion exclude or reject them even through `allow_failed` paths.
  Candidate extraction fails with `ledgr_incomplete_sweep_candidate`, and
  promotion fails with `ledgr_promote_incomplete_candidate`.
  Sequential and parallel sweeps carry the same canonical completion payload;
  the parent remains the only parallel persistence owner.
- A continued carry window's equity rows cover only its own scoring pulses;
  the cash and position effect of its boundary fill first appears in the next
  window's first equity row, exactly where one continuous run records it.
- Walk-forward training selection admits only `DONE` candidates. An
  `INCOMPLETE` selected test run records its canonical completion payload,
  marks the fold and session `PARTIAL`, preserves the achieved evidence, and
  ends a carry-state chain without constructing a later opening state or fold.
  Candidate and session identity formats remain unchanged.
- Wide returns and equity require a nonempty population of distinct completed
  IDs. The default requests the entire supplied view. Refuse ineligible
  populations with ordered `excluded_candidate_ids`. Preserve the first-seen
  timestamp union and gaps among completed series without inferring dates.
  `ledgr_sweep_returns_wide()` reserves `ts_utc` as its structural timestamp
  column. A candidate ID equal to `ts_utc` or beginning with
  `..ledgr_candidate_` is represented by that prefix followed by the lowercase
  hexadecimal form of its UTF-8 bytes. The column name is intrinsically
  reversible without a persisted mapping registry. Long, matrix, panel, and
  candidate-extraction surfaces retain the original candidate ID, and this
  presentation encoding participates in no execution or artifact identity.
- Retained sweep closed-trade evidence is derived at sweep time from
  `ledgr_closed_trade_rows()` / `ledgr_results(bt, what = "trades")` and is
  exposed through `ledgr_sweep_trades()`. It is opt-in via
  `ledgr_sweep_retention(trades = "closed")`, defaults to unretained, and
  persists only the minimal evidence columns `candidate_row`, `trade_seq`,
  `close_ts_utc`, `realized_pnl`, and `win_loss` plus stable candidate/sweep
  identifiers. Saved-sweep reopen must never reconstruct retained trade
  evidence from fills; consumers that require trade evidence must fail closed
  with retained-trade condition classes when the evidence is unretained or
  missing. Require sequences from one through each recorded trade count.
  Default to completed candidates. Warn once with `ledgr_sweep_trades_excluded`
  and `excluded_candidate_ids` in view order when excluding any owner, even
  if none qualify. Named requests permit completed and incomplete owners.
  Reject named failures. Public trades append character `status` from the
  validated owner, including the typed zero-trade schema.
  Retained trade evidence is not execution, candidate, run, config, or
  walk-forward identity.

<a id="contract-result-validation-diagnostics"></a>
### Validation Diagnostics

- `ledgr_pbo()` is a native PBO/CSCV diagnostic over a `ledgr_return_panel` or
  retained sweep returns. It uses the same panel gates, reports
  completed/used/excluded candidate ids where available, prevalidates even `S`
  partitions, carries `panel_hash`, and carries native diagnostic schema
  metadata. It is evidence only: it must not select, promote, filter candidates
  through a business objective, mutate sweep artifacts, or change walk-forward
  identity. CRAN `pbo` may be used only as optional reference evidence, never
  as a required runtime dependency.
- `ledgr_min_track_record()` is a native minimum track record length diagnostic
  over a `ledgr_return_panel` or retained sweep returns. It reports
  per-candidate observed Sharpe, skewness, kurtosis, minimum required return
  observations, significance, and extra observations needed. It uses the same
  panel gates and is evidence only: it must not select, promote, filter
  candidates through a business objective, mutate sweep artifacts, or change
  walk-forward identity. PerformanceAnalytics may be used only as optional
  reference evidence, never as a required runtime dependency.
- `ledgr_k_ratio()` is a native Kestner (2013) compounded-return K-Ratio
  diagnostic over a `ledgr_return_panel` or retained sweep returns. It fits an
  ordinary least-squares trend to cumulative log wealth and applies the
  published observation-count and periodicity adjustment. Callers must supply
  `periods_per_year` explicitly; panel labels do not silently determine
  annualization. The result reports the fitted slope, slope standard error,
  raw ratio, adjusted K-Ratio, `panel_hash`, nullable sweep provenance, and
  input identity when sweep-sourced. Other K-Ratio variants are non-scope.
  K-Ratio is evidence only and independent of the `positive_trajectory`
  business-objective criterion: it must not select, promote, filter candidates,
  mutate sweep artifacts, or change execution or walk-forward identity.
- `ledgr_effective_trials()` is a native deterministic effective-trial-count
  diagnostic over a `ledgr_return_panel` or retained sweep returns. V1 uses
  exactly one method: hierarchical complete-linkage clustering over `1 -
  correlation` distance. It has no RNG, no seed argument, and no method menu.
  The output reports cluster membership, effective independent trial count,
  method parameters, `panel_hash`, nullable sweep provenance, and input
  identity when sweep-sourced. It is evidence only: it must not select,
  promote, filter candidates through a business objective, mutate sweep
  artifacts, or change walk-forward identity.
- `ledgr_dsr()` is a native Deflated Sharpe Ratio diagnostic over a
  `ledgr_return_panel` or retained sweep returns. It uses observed per-period
  Sharpe, skewness, kurtosis, candidate-Sharpe variance, sample length, and an
  effective independent trial count. When `effective_trials` is omitted, the
  count comes from `ledgr_effective_trials()`. DSR is independent of PBO/CSCV
  and remains evidence only: it must not select, promote, filter candidates
  through a business objective, mutate sweep artifacts, or change walk-forward
  identity. quantstrat may be used only as optional reference evidence through
  `dev/manual/verify-dsr-quantstrat.R`, never as an automated-test or runtime
  dependency.

<a id="contract-result-business-objectives"></a>
### Business Objectives

Accepted change pending:
[objective-filtered walk-forward identity](decisions.md#objective-filtered-walk-forward-identity).

- `ledgr_business_objective()` composes an ordered, non-empty set of
  ledgr-owned `ledgr_objective_*()` criterion steps with one v1 rule: all
  criteria must pass. Criterion steps are classed, hashed, canonically
  serializable objects with a stable criterion id, declared evidence key,
  normalized parameters, and one internal evaluation closure. Bare functions,
  arbitrary lists, unclassed or unknown criteria, duplicate criterion ids, and
  non-serializable parameters fail closed. Validation reconstructs the
  evaluator from the ledgr-owned criterion id and normalized payload; a stored
  replacement closure is never trusted as criterion authority. The internal
  criterion-step shape is not a public third-party extension contract.
- Every business objective carries a native `plan` and a deterministic
  `business_objective_hash` over its ordered criterion-step payloads. Changing
  a threshold, embedded diagnostic source, or criterion order changes the
  hash. The hash is objective provenance only: constructing an objective must
  not alter run, config, snapshot, sweep, candidate, promotion, session, or
  walk-forward identity. V1 objectives do not evaluate a sweep, rank
  candidates, select a winner, promote a candidate, or persist evidence.
- `ledgr_sweep_filter()` evaluates a business objective over completed
  candidates and returns an all-candidates, candidate-by-criterion tear-down
  table. The default `as_tibble()` and `print()` surfaces preserve every
  evaluated candidate and criterion row, including failed criteria and
  ineligible candidates, in sweep order. Rows report the measured value,
  threshold, pass/fail, reason, evidence source, criterion parameters,
  `business_objective_hash`, `sweep_id`, and available metric, cost, risk, and
  snapshot provenance. The candidate-level `eligible` flag is an all-pass
  summary, not a rank or pick. The result contains no chosen candidate and is
  rejected explicitly by `ledgr_candidate()`, `ledgr_promote()`, and
  walk-forward selection. The filter is not a dplyr replacement, writes no
  persisted artifact, and changes no execution, sweep, candidate, promotion,
  run, session, config, snapshot, or walk-forward identity.
- The v1 ledgr-owned criteria threshold already-computed evidence. Maximum
  drawdown and minimum trades consume sweep-summary `max_drawdown` and
  `n_trades`; the canonical signed drawdown metric is exposed by the criterion
  as a positive loss magnitude before thresholding. Positive trajectory
  regresses cumulative log equity on the
  zero-based retained-row index; `slope_min` is measured in log-equity units
  per retained observation and is independent of K-Ratio. Even trades uses the
  largest closed-trade count share across four equal-duration bins of the
  sweep scoring interval. Even profit uses the largest absolute
  `realized_pnl` share of total absolute closed-trade realized P&L. Stable runs
  uses the longest consecutive WIN or LOSS run in deterministic `trade_seq`
  order, with BREAKEVEN resetting a run and an all-BREAKEVEN history reporting
  a longest run of zero. Missing, invalid, or indeterminate evidence fails
  closed with classed objective conditions; no criterion reconstructs evidence
  from fills or positions.
- Stable region is ledgr's strict-lattice operationalization of Pardo's broad
  parameter-plateau idea, not a transcription of a Pardo formula. It requires
  a complete factorial grid whose axes are numeric, logical, Date/POSIXct, or
  explicitly ordered factors. Plain factors, unsupported or collapsed axes,
  duplicate tuples, and sparse grids fail closed. Establish the axes and
  tuples on the original supplied population. For this criterion only,
  excluding failed and incomplete rows must leave a complete factorial
  rectangle of contiguous original level indices with at least two levels
  on every axis. Otherwise refuse with a classed invalid-grid explanation
  of the exclusion. Edge trimming preserves the distances between retained
  levels. Never bridge a gap or infer missing levels from a parent sweep.
  Use only retained scores and pairs for all statistics. Adjacency is Manhattan
  distance one in level-index space. The tolerance is the median absolute
  score difference over adjacent unordered pairs; a neighbor supports a
  candidate when its normalized score is at least the candidate score minus
  that tolerance. `min_neighbors` is the only eligibility control; support
  ratio and local smoothness are audit evidence only. Boundary candidates have
  fewer available neighbors and cannot pass when `min_neighbors` exceeds that
  available count; `available_neighbors` remains visible as audit evidence.
- `ledgr_objective_diagnostic_threshold()` embeds a hashed, serializable
  snapshot of a named candidate-level output from an already-computed
  `ledgr_dsr()` or `ledgr_min_track_record()` result. Admissible v1 fields are
  DSR `dsr_probability` / `status` and MinTRL
  `min_track_record_length` / `status`. The criterion records the source
  diagnostic metadata and source hash, recomputes no diagnostic, and makes no
  profitability endorsement. Numeric diagnostic thresholds preserve `Inf` and
  `-Inf` as determinate boundary evidence, while `NA` and `NaN` fail closed.
  PBO/CSCV is sweep-level evidence and is not an admissible candidate-level
  threshold criterion.
  Before taking this snapshot require a single nonmissing, nonblank
  character source across the nonempty summary. Require one exact field
  at each step of `x$metadata$panel$panel_hash` in the native lists and
  a dimensionless character scalar equal to that source. Refuse missing,
  malformed, ambiguous or conflicting direct evidence with
  `ledgr_invalid_diagnostic_threshold` and `ledgr_invalid_args`. Do not
  coerce, partially match, substitute or check subordinate cluster hashes.
  Freeze the same row source. This checks consistency at construction only.
  Existing snapshots keep their verification rules. Coherent evidence from
  another panel constructs and fails at the independent sweep comparison
  with `ledgr_sweep_filter_diagnostic_source_mismatch`.

<a id="contract-result-trade-statistics"></a>
### Trade Statistics

- `n_trades` is the number of closed trade rows. It is not the number of fill
  rows.
- `win_rate` is the share of closed trade rows with strict `realized_pnl > 0`.
  Breakeven trades are not wins. If no closed trade rows exist, `win_rate` is
  `NA`.
- `avg_trade` is the mean `realized_pnl` across closed trade rows. If no closed
  trade rows exist, `avg_trade` is `NA`.
- `time_in_market` is the share of public equity rows with absolute
  `positions_value > 1e-6`.

## Documentation Contract

<a id="contract-documentation-example-style"></a>
### Example Style And Article Placement

- README and narrative vignettes use the base pipe `|>` in canonical examples.
- README and narrative vignettes prefer `filter()` / `between()` over
  `subset()` for applied data preparation examples.
- First-path examples avoid raw `as.POSIXct(..., tz = "UTC")` boilerplate when
  `ledgr_utc()` or an equivalent clearer pattern is available.
- Narrative run-list and comparison examples should demonstrate curated print
  defaults directly. Full-column access belongs in explicit tibble-compatible
  "dig deeper" examples.
- Background and positioning articles such as "Who ledgr is for" and "Why
  ledgr is built in R" live under `vignettes/articles/` for pkgdown. They must
  not be installed vignettes, copied into `inst/doc/`, or mixed into the
  operational vignette set.

<a id="contract-documentation-discovery"></a>
### Installed Documentation Discovery

- README must document noninteractive installed-documentation discovery for
  `Rscript` and agent workflows, including `vignette(package = "ledgr")` and
  `system.file("doc", package = "ledgr")`.
- Core function-level help pages must point to relevant installed articles with
  both interactive and browser-free lookup paths. The browser-free form is
  `system.file("doc", "<article>.html", package = "ledgr")`.
- Feature-map and pulse-inspection help pages must point to the installed
  articles that teach them: `strategy-development` for strategy authoring and
  `indicators` for indicator contracts and pulse views.
- Package help (`?ledgr` / `?ledgr-package`) must include a compact "Start
  here" spine with `vignette(package = "ledgr")`,
  `system.file("doc", package = "ledgr")`, and direct paths for core installed
  articles such as `strategy-development`, `metrics-and-accounting`, and
  `experiment-store`.

<a id="contract-documentation-indicators"></a>
### Indicator Teaching

- Indicator concepts must have one installed teaching article, `indicators`,
  covering built-in indicators, TTR-backed indicators, feature IDs, and warmup
  `NA`. `ttr-indicators` is the installed TTR adapter article.
- TTR-specific reference facts, including multi-output column names and
  detailed warmup formulas, belong in function help such as `?ledgr_ind_ttr`
  and `?ledgr_ind_ttr_warmup_rules`.
- Indicator documentation should make the adapter boundary explicit: ledgr owns
  feature contracts and execution semantics, while calculation packages such as
  TTR and future adapters supply indicator computations through normal
  `ledgr_indicator` objects.
- README and package help should describe ledgr as a deterministic backtesting
  core that connects to the R finance ecosystem through adapters. This
  positioning must not claim unshipped adapters or frame ledgr as replacing
  existing finance packages.
- Help pages must not present pkgdown-only background articles as installed
  vignettes.
- Visible vignette code must not depend on hidden setup helpers. Prefer
  exported helpers such as `ledgr_utc()` or show local helpers before first
  visible use.
- Installed documentation must not expose stale retired article paths such as
  `ttr-and-adapter-indicators`; pkgdown redirects may retain the retired path.
- Teach strict native windows, provider arithmetic, restart and threshold
  effects, minimum inputs, version and name refusals and the custom window
  route. Date the TTR examples and distinguish version at resolution from
  installed versions at registration. Stored inspection uses the record,
  never a new provider call or classification pass.
- Indicator teaching distinguishes bounded and history-dependent definitions,
  distinguishes period, `stable_after` readiness, validity and convergence, and cites the
  measured gap-recovery ranges as evidence instead of promising convergence.
  It states that declared-session preparation runs sampled causality and
  `fn`/`series_fn` checks, that a passing check is not a proof of causality,
  and identifies which checks also apply on a bar-native clock.

<a id="contract-documentation-strategy-context"></a>
### Strategy Context Teaching

- `man/ledgr_strategy_context.Rd` owns one explicit reference table for every
  public runtime context member and plane. It records bar-native and
  declared-session
  applicability, shape, axis, units, missingness and counterpart, and
  distinguishes metadata, state reads and intent constructors. A documentation
  contract compares the authored table in both directions against real
  bar-native and declared-session callbacks; it is not generated from the
  observed fixture.
- Strategy teaching distinguishes flat named columns for decision logic,
  `ledgr_pulse_features()` and `ledgr_pulse_wide()` for explicit current-pulse
  inspection, and `ledgr_history_frame()` or `ledgr_history_matrix()` for
  causal windows. It teaches an ordinary named-column matrix idiom rather than
  a replacement context-frame API.
- Strategy-authoring documentation teaches both allocation pipelines and
  hold-and-edit intent. Representative executed examples cover equal-member
  allocation, a predicate with a held nonmember, momentum with an explicit
  missing-input hold guard, deliberate zero weights, and stateful entry and
  exit. They state that helper weights use allocatable rather than total NAV
  when held nonmembers are reserved, and that hold does not bypass risk or
  guarantee an absence of fills.
- The causal-history article (`vignettes/causal-history.qmd`) opens with a
  short path that opens an existing sealed snapshot and completes a run
  before any point-in-time ingestion, which the next article in the reading
  flow teaches. With executed output it then teaches the explicit full-history
  `ledgr_history_frame()` read, the direct matrix reader and frame adapter,
  `ledgr_history_info()`, explicit instrument selection, finite-observation
  admission and recorded panel readiness through `ledgr_passed_warmup()`, the
  bounded and history-dependent indicator classes, carry evidence including
  `carried_input_share`, reading return features rather than differencing
  carried closes, the vintage feature view against restated bar history,
  one continuous history across walk-forward windows, the advice to read a
  finite lookback, and the boundary that ledgr guarantees causal access
  through its own history, feature and fact readers while strategy code
  outside them is the author's responsibility, checked best-effort by
  preflight.
- One executed portfolio-estimation example goes from a history read through
  an estimator and `ledgr_align_weights()` to `ledgr_target_rebalance()`
  with no manual timestamp removal, column-name reconstruction or second
  history reader. It explains estimation exclusion separately from execution
  intent: an instrument the estimate drops receives a zero target from the
  rebalance unless its held position is passed in `keep`.

<a id="contract-documentation-terminal-disclosure"></a>
### Terminal And Release Disclosure

- Public documentation distinguishes settlement evidence, a modeled terminal
  disposition, stale valuation, frozen valuation, refusal and the
  frozen-at-end bound, and never calls assumption-backed equity exact.
- Release claim boundary (terminal-outcomes synthesis Section 6). Until
  accepted upstream untraded-bar
  evidence (ledgr-research LFB-027) and a passing end-to-end record are
  linked, no release note, README, article or record may claim that the
  reference Sharadar workflow ages halted or untraded carried prices or
  prevents fills on them. The survivorship-bias and missing-data-and-sessions
  articles and the current release notes state this boundary verbatim: "Halts and untraded sessions that a data source encodes as zero-volume bars carrying the previous close, as the reference Sharadar data does, are still read as observed prices: they can fill and they bypass valuation ageing and freezing." A documentation-contract
  test pins the sentence. It is removed only together with linking that
  evidence.

## Verification Contract

<a id="contract-verification-release-gates"></a>
### Release Gates

- Full regression tests must pass before release-ticket completion.
- Package check target:
  `R CMD check --no-manual --no-build-vignettes ledgr_*.tar.gz`.
- Coverage target: at least 80 % total coverage, reported on every coverage
  run via `tools/check-coverage.R`. A drop below 80 %, or a large drop in one
  change, is raised in review and does not fail the build.
- CI runs the whole suite through the full package check and includes at least
  Ubuntu and Windows R CMD check coverage appropriate to the release.
- For tickets that touch executable R code, package metadata, vignettes,
  pkgdown, DuckDB persistence, snapshots, file paths, time zones, encodings, or
  other OS-sensitive behavior, a local WSL/Ubuntu gate should run before push.
  At minimum this gate runs package tests and `R CMD check` under Linux; docs
  and pkgdown changes also require a local pkgdown build where practical.
- Release-ticket execution should follow `inst/design/release_ci_playbook.md`.
  A release tag is valid when it names the candidate of a completed successful
  certification run with a successful G10 and was created by the approved
  publication workflow.
- Changes to causal-history preparation, worker transport or fold memory
  require the paired H1 resource check on the registered Sharadar workload
  and Windows host. For each of a full-history `ledgr_run()` and a
  two-candidate `ledgr_sweep()` on two local workers, alternate three fresh
  processes per arm against a freshly built pre-change baseline.
- **H1 memory revision 3.** For new comparisons the maintainer replaces
  only the sampling and peak definitions of [history v12 Section 10](rfc/rfc_point_in_time_historical_projection_v0_2_x_synthesis_v12.md#10-detecting-evidence-and-release-gates)
  and Cut 16 decision (9). Use the same monitor and boundaries on both arms.
  For each stage take the parent process's Windows lifetime peaks for
  working set and private commit through completion of all measured work.
  For the sweep use Windows `PeakJobMemoryUsed` for the whole job from
  launch through teardown. Never substitute individual peaks or periodic
  sums. Disclose sampled summed working set separately when available.
  Apply the [H1 measurement rules](manual/benchmark_methodology.qmd#h1-memory-revision-3)
  for process coverage, counter reads and record validity.
- Each of these five limits passes separately when the candidate median of
  three peaks is at most **1.10 times** the corresponding baseline median,
  using unrounded bytes. Incomplete evidence blocks certification. Preserve
  prior records under their original protocol. A miss requires correction or
  an explicit maintainer exception with a user-visible limit and a routed
  follow-up.
- The same record shows that sequential, current-dispatch and
  staged-dispatch sweeps agree on final equity, trade count, execution seed
  and the snapshot, strategy and reproduction-key hashes; reports
  `(workers - 1) * staged_invariant_bytes / median_sweep_job_commit`, below
  10 percent of which shared-memory transport stays rejected and at or above
  which it is routed to a maintainer decision rather than implemented; and
  records the read-side peak of the full decision trace through
  `ledgr_results(bt, "diagnostics")` and `ledgr_run_explain()`; a material
  read cost is routed as performance work and never answered by weakening
  the trace.

<a id="contract-verification-diagnostic-inputs"></a>
### Diagnostic Input Gates

- Effective-trial and DSR inputs remain completed comparable panels.
  Attempted, incomplete and failed counts never become trials, raw-trial
  counts or return columns, and naming an incomplete or failed candidate in a
  panel, effective-trial or DSR input fails with
  `ledgr_sweep_returns_candidate_not_completed`. On a mixed sweep these
  diagnostics equal those of a sweep over its completed candidates only,
  apart from sweep identity and the excluded-ID disclosure.

<a id="contract-verification-terminal-and-snapshot-gates"></a>
### Terminal And Snapshot Gates

- Each of the eight terminal-outcomes synthesis Section 7 cases has a test:
  settlement precedence; policy outcomes and identity; missing terminal labels
  or marks; freeze, resumption and one-shot non-queueing; frozen-holding
  visibility, restriction and reservation; frozen-terminal fallback and
  evidence precedence; memory, reopen and restart agreement; selection counts
  and completed-panel diagnostic inputs. A vendor-neutral release fixture
  crossing a held terminal, freeze, resume and frozen-at-end case runs only
  through the long-window suite's
  `run_release.R --release` entry point.
- Fold-core trust-boundary work must include regression coverage proving that
  public production run/sweep paths cannot reach fold execution without the
  accepted sealed-snapshot guard. The guard belongs at entry/setup boundaries,
  not inside per-cell, per-feature, or per-pulse hot loops.
- The production rule-6 encoder must reproduce the independent byte and root
  pins on Windows and Ubuntu. The [rule-5 amendment, Section 4](rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#4-detecting-evidence-before-adoption)
  binds local floor-version evidence, tiny/default installed gates and
  one-thread growth. Report every installed one-thread loss to the
  maintainer. Hosted-CI clocks do not gate. The [Cut 57 disposition](ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition)
  accepts the recorded misses for that cut alone. No corrected W1 result
  or change to the general limits follows.

<a id="contract-verification-store-and-codebase-gates"></a>
### Store And Codebase Gates

- Use the connection's own database for run evidence and writes,
  independently of the caller's current catalogue and temporary relations.
  Qualify the envelope, hash, facts and bars against the selected source.
  The source binding cannot outlive the operation. Neither paths in config
  nor caller views select a catalogue.

- Package code obtains a persistent store connection through
  `ledgr_store_open(path, mode)` or passes a borrowed, cached or
  caller-supplied connection through its one existing-connection check. Each
  entry that opens, accepts, borrows or attaches a persistent ledgr store
  checks the current store version and format fingerprint first. Code review
  checks these connection boundaries; runtime store refusals remain.
- The format fingerprint is the exact set of typed rows in
  `ledgr_schema_metadata`. The primary key names the contract. Exactly
  one of `value` (INTEGER) and `text_value` (VARCHAR) is present.
  Record `experiment_store_schema_version` once, as an integer.
  Check that key first so incompatible versions refuse before interpreting
  current fields. No text fallback for a current store. Write the entire
  set last in the creation transaction. Recheck on every entry, independent
  of row order, locale and caller catalogue. Only the expected declaration
  can be cached. Missing, duplicate, extra, malformed, conflicting or
  stale entries refuse. Propagate unrelated DuckDB errors.
- Explicitly enumerate the package's fixed schema, rule and record versions.
  Include schedule, substrate, alias, metric context, execution spec, provider,
  provenance, reproduction and promotion alongside the existing rules.
  Local literal tags inside a record are verified with that record.
  Any change to its durable format also bumps the owning gate binding.
  Compare independently pinned names, scalar types and values. Installation
  and engine evidence stays on each experiment. Rebuild refusals retain
  `cause`, `path`, `recorded_version` and `differing_constants`. Remove the
  obsolete `recorded_fingerprint` text. A well-formed but different set
  reports `fingerprint_mismatch` and differing names in radix order.
- Code review checks that each top-level, non-exported, non-S3 helper has a
  static or resolved string reference in `R/` or `tests/testthat`; hooks are
  considered separately. Having a reference does not by itself justify a
  one-caller helper.
- Every public `ledgr_` condition class must have both an alias and prose
  description in the condition reference. A newly introduced wholly private
  class uses the `ledgr_internal_` prefix. Code review checks these naming and
  documentation rules, including dynamic class expressions. Indexed for
  result reads: `ledgr_invalid_summary_what` (with `ledgr_invalid_args`),
  raised before any connection opens by a `summary(bt, what = )` value that
  is not exactly one of `"overview"`, `"completion"`, `"valuation"`,
  `"actions"` and `"sizing"`.
- Availability run, sweep and fold code must not build a per-instrument bar
  list, aligned bar matrices or static bar views beside the causal-history
  substrate, or give a fold stage other than observe-and-settle a substrate
  reader. Code review checks these architectural rules.
- A daemon refuses a missing, stale or altered staged-invariant identity
  before any strategy call, fill or result write.
