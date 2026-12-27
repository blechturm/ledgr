# Feature Engine Stages 2-3: Synthesis

- Author: Codex, 2026-11-25. Mode: Decision synthesis; RFC cycle stage
  "synthesis". Claude drafted the brief; the maintainer approved its decisions
  on 2026-11-25. Codex wrote the response, not seed v2.
- Status: **accepted by the maintainer on 2026-11-25** as the binding design
  for the stages 2-3 cut (Cut 24). Acceptance authorizes pending scope, not a claim of implementation.
On 2026-12-27 the maintainer accepted the [indicator catalogue amendment](#adapter-extension-check)
for future extension reviews only.
- Inputs, all read in full from the supplied `a04ab730` snapshot:
  [seed v1](rfc_feature_engine_stages_v0_2_3_seed.md),
  [Type 2 response](rfc_feature_engine_stages_v0_2_3_response.md),
  [response review](rfc_feature_engine_stages_v0_2_3_response_review.md),
  [seed v2](rfc_feature_engine_stages_v0_2_3_seed_v2.md), and the accepted
  [parent](rfc_feature_engine_v0_2_3_seed_v2.md), especially Stages 2-3 and
  Sections 4, 6 and 7. Recorded provenance: v1 reviewed at `b3454fc7`;
  review/v2 code baseline `ff8e9a63`; parent acceptance corrections `c01e7445`;
  measured R/ `68b505b9`; permanent oracle pin `d5b3a151`. These commit
  attributions were verified by the final review with `git log`; R/ is
  unchanged from `68b505b9` to `db3d0502`.
- Revision note (2026-11-25): patched in place after the
  [final review](rfc_feature_engine_stages_v0_2_3_final_review.md)
  (PASS_WITH_PATCHES, findings 1-6), patch texts applied verbatim: rule 4's
  eager domain, rule 9's retention test, rule 1's Q3 fallback, rule 11's
  stage-2 checker gate, rules 5 and 12's pulse-inspection reach and
  empty-bounds witness, and four citations.
- Maintainer decisions, 2026-11-25: one private R/ debug flag, restoring prior
  state, explicitly set in parity/timing workers and on for the suite, reused by
  the lean core after its switch; one cut with stage 2 then stage 3, separately
  close-reviewed, stage 3 starting only after stage 2's close review; a small
  fixed `ledgr` adapter beside `TTR` only if it removes the parallel built-in
  branch; lazy in-order construction only for measured stage-2 savings, with
  the maximum-width SMA refusal as the sole new oracle exception, otherwise
  eager construction and that question lapses. The real-data count remains
  deferred under the 2026-11-18 decision; the looser gate is outside this cut.

Paths and line numbers below refer to this worktree; RFC short names refer to
the linked inputs above. Contract citations use stable rule-group addresses.

The [v0.3.1 amendment](#indicator-coverage) records later scope. The original
rules and exclusions below apply to Cut 24.

**Amendment accepted 2026-12-22.** The maintainer accepted
[external indicator contract revision 3](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes).
Its Section 12 table governs the amended clauses below. The historical
examples remain evidence. Cut 24 and C10 stand.

## Evidence boundary

The measuring step justifies trying stage 3, not shipping an assumed speedup.
Its six dense rows compare 13,408 TTR SMA cells with no recorded value/segment
differences (`dev/spikes/feature_stage23_probe/results/direct.csv:2-7`). Its
49-59% wide-cell figures subtract separately timed components, including an
empty record assembly; they are neither integrated savings nor an upper bound
(`direct.R:63`, `common.R:115` in that probe). Public coverage is 197/200 on
the simulated PIT panel and 4/6 on each corpus panel for the two SMA definitions
(`results/gate_count.csv:38,62`); these are not all-row or real-data coverage.
Four additional relaxed cells have reason records (`results/gate_count_differing.csv:2-5`).

Earlier response probes are read evidence:
`C:/Users/maxth/ledgr-wt/fe-stages-probes/stages_response_probe.txt:4`,
`stages_response_source_probe.txt:1`, and
`stages_response_gate/gate_probe.txt:1`. The 192 whole-slice comparisons support
arithmetic reuse; they prove neither refusal ordering nor raw sharing. Historical
CHECK PASS and the full 14-cell gut total remain **unverified by rerun** here;
the saved response output reports ten corpus-only gut differences.

This synthesis ran only small synthetic probes, using the supplied installed
build. `C:/Users/maxth/ledgr-wt/fe-stages-synthesis-out/synthesis_probe.R:1`
and `synthesis_probe.out` record the full engine digest beginning
`bc6a3ea254d0a37b`, matching bodies/formals for all 215 top-level functions in
the eleven inspected source files, the certification counterexamples below,
and both `runSD(1)` refusals. Locale/coercion/backend warnings occurred. No
timing run, permanent-oracle run, full suite, package check or private-data
access occurred. Implementation parity, speed and memory therefore remain
**unverified**, to be proved by the cut.

## Stage 2 rules

1. **Move adapter knowledge once.** `ledgr_feature_adapters()` returns fixed,
   ordered package-owned descriptions: `ledgr`, then `TTR`. The built-in entry
   replaces the separate built-in certification/dispatch bookkeeping; it must
   not wrap and retain a parallel branch. Describing adapters neither constructs
   indicators nor loads TTR merely to inspect a built-in. No discovery, mutable
   hooks, runtime registration or public schema. Catalogue rows keep their
   layout and order (`R/indicator-history.R:203`). Certification, calculator
   dispatch, source validation/inspection, parameter constructors and dependency
   provenance read these descriptions (`R/history-features.R:19,297`,
   `R/indicator.R:137`, `R/feature-inspection.R:295`,
   `R/feature-parameters.R:290`, `R/strategy-provenance.R:104`). Source values
   and refusals remain exactly `ledgr`, `TTR`, `custom`; inspection's unknown
   source still resolves to custom. This is the parent's Stage 2, not a second
   session indicator registry. If the `ledgr` entry cannot replace the built-in
   candidate list and segment dispatch without keeping a parallel branch, the
   registry holds `TTR` only and the built-in code stays as it is. The stage-2
   close review records which case held.
   [Indicator identity](../contracts.md#contract-context-indicator-computation).

2. **Descriptions contain the complete adapter contract.** Keep deterministic
   adapter/backend identity, package/version and applicable algorithm settings;
   exact input mapping and separately forwarded arguments; dependency-width,
   readiness and history-class rules; catalogue variants and allowed/neutral
   arguments; ordered canonical candidates; raw-call keys, invocation, output
   discovery, selection/derivation and numeric normalization. Data or named
   callbacks may carry these responsibilities; a selected-vector callback
   alone is insufficient. TTR's mappings, separate MFI/CMF volume argument and
   MACD histogram derivation stay (`R/indicator-ttr.R:317,718,806,855,888,969`).
   The `ledgr` entry retains existing kernels, including exact scalar-mean SMA
   semantics (`R/history-features.R:303`, `R/features-engine.R:273`). Keep the
   existing dependency-version JSON fields and missing-package behavior;
   diagnostic provenance does not become calculation identity.
   [TTR Adapter](../contracts.md#contract-context-ttr-adapter).

3. **Preserve certification, not just catalogue metadata.** Keep width
   discovery from params then ID, width order, SMA/EMA/RSI/returns order within
   each width, then TTR; ID substitution; canonical base/active identities;
   claimed/content contradiction checks; canonical function replacement; and
   the existing custom outcome. Content identity participates in contradiction
   detection; it does not newly authorize recognition without the current
   claimed-identity match (`R/history-features.R:23,41,59,96`). Each attempted
   TTR candidate still uses `ledgr_ind_ttr()` with its synthetic validation,
   catches construction errors and omits non-catalogue candidates
   (`R/history-features.R:123`, `R/indicator-ttr.R:250,868`). Neither metadata
   selection nor copying TTR's general validator is authorized. ROC3 with
   invalid `type` and MACD(100,3,2) built in a validation-suppressed local
   constructor remain hostile custom-certification witnesses, not valid
   public constructions. [Indicator identity](../contracts.md#contract-context-indicator-computation),
   [Strict Features](../contracts.md#contract-context-strict-features).

4. **Lazy construction is conditional and bounded.** First measure candidate
   construction, synthetic TTR validation, definition building and fingerprints
   separately, then the integrated certification call. Adopt in-order lazy
   construction only if the shared timing protocol resolves a saving; otherwise
   retain eager construction and no new exception. If adopted, record precisely
   the approved `ledgr_ind_sma(.Machine$integer.max)` difference: construction
   already succeeds; certification no longer refuses during unrelated EMA
   construction and may prepare an all-warmup result on a short history
   (`R/indicator-builtins.R:14,75`, `R/history-features.R:114`). This is not
   permission to suppress every later-candidate refusal. Construct eagerly
   exactly when certification discovers two widths (params and ID) and either
   is 0 or `.Machine$integer.max`. In every other case lazy in-order
   construction matches eager except for the approved single-width maximum
   SMA. Any further semantic difference fails the workstream;
   keep eager behavior there, or retain eager construction throughout. The
   exception changes neither constructor fingerprints nor short-slice guards.

## Stage 3 rules

5. **One preparer chooses per cell.** Add the deterministic calculator choice
   only inside `ledgr_history_compute_feature_series()`
   (`R/history-features.R:467`). Run, sweep, explicit precompute and
   experiment-derived pulse inspection reach it;
   the single-definition evidence entry and the causality probe keep general
   calculation (`R/backtest-runner.R:668`, `R/history-substrate.R:376`,
   `R/history-features.R:670,793`).
   Authorize the shortcut by the accepted parent's Stage 3 and equivalent
   semantics, not its filename. Keep certification before bounds/early return;
   empty bounds or no definitions return before gate construction
   (`R/history-features.R:475-489`). A custom-only preparation allocates no gate
   planes. No user option or clock-specific execution fork.
   [Feature Path](../contracts.md#contract-context-feature-path).

6. **Use the conservative gate only.** For each certified definition and
   instrument, at the actual bounds, cutoff and history policy, require a
   supported built-in/catalogue row, exactly one unchanged knowledge range,
   every calculation column expected at that range-end cutoff, every required
   raw field finite there, and no asserted terminal anywhere in prefix
   `1..calc_to`. Custom and unregistered forms fall through. Empty slices
   never enter. Expected/finite coverage proves identical required raw/treated
   input, one run and no carry/reason exceptions. Whole-prefix terminal
   exclusion implies no sticky barrier; do not scan sticky separately or demand
   an impossible sticky-only near miss (`R/history-substrate.R:1395,1426`).
   Keep the deliberate over-rejection of harmless second ranges/early terminals.
   Compute ranges once for preparation and reuse them for fallback. Reduce
   transient mask/finiteness work to instrument flags per distinct field set;
   retain no field-set-by-instrument-by-axis collection. Gate decisions are
   prepared once, with cheap rejection. [Strict Features](../contracts.md#contract-context-strict-features).

7. **Reuse arithmetic and preserve records/order.** Preserve certification,
   instrument, knowledge-range, definition, then causality order, interleaving
   direct and fallback cells (`R/history-features.R:475,495,521`). Do not batch
   all direct cells first. On an admitted cell call the same adapter segment
   calculation on the whole slice, with prefix-relative indices and canonical
   required-field order. Keep raw-call sharing over compatible outputs with
   exactly today's key: params excluding selected output, required fields,
   input-carry family, history class and segment endpoints; cache lifetime is
   one instrument/knowledge range (`R/history-features.R:62,307`). BBands'
   distinct carry families stay distinct even on equal finite inputs.

   Write the same typed axis-aligned values and bounds, warmup NAs, one segment
   start/end and its `stable_after`-th ready position, or `NA_integer_` if never
   ready. Short slices make no adapter call. Retain calculated counts from
   `ready & is.finite(value)`, not from admission alone. Empty carry/reason sets
   are justified only by rule 6 (`R/history-features.R:349,561,608`). In
   production treat inputs only for an instrument/range needing fallback;
   debug may also build oracle inputs. Fallback retains today's field union
   and complete custom callback frame, including non-required OHLCV columns
   and raw/treated choice (`R/history-features.R:173,249,362`). No new per-bar
   loop, row-frame accumulator or repeated per-cell plane scan. The retained
   instrument/range/definition order has a stated reason: canonical refusal
   precedence and adapter calls. Use typed indexed writes and boundary assembly
   under `inst/design/manual/optimization_coding_style.qmd:94,167,343`.

8. **Production checks stay; debug compares outcomes.** Keep substrate/input
   entry guards, feature-output validation and the sampled causality refutation
   in production. Preserve calculated-count tie-breaking, chosen instrument,
   definitions and sampled positions/order, including skipping definitions with
   no calculated cells (`R/history-features.R:670,699`). The refutation is not a
   proof. With debug on, every admitted cell also runs general calculation,
   using an independent preparation-local raw cache. Compare exact values,
   counts, bounds and all plane records on success; compare condition classes,
   message and all identifying payload fields on refusal. Exclude only call,
   trace and other diagnostic machinery, as the permanent runner does
   (`dev/feature_parity/runner.R:223`). Agreed refusal re-raises the product
   condition; success/refusal disagreement or any mismatch raises an internal
   classed error. Never silently fall back on disagreement. Test mismatches
   differing only in a condition field. One unexported flag defaults off,
   restores prior state on every exit, runs suite-on and parity-on/off, and is
   explicitly set in parity/timing workers. Debug changes assertions only and
   enters no identity. Reuse that flag at the lean switch; this cut does not
   extend lean-only assertion removal to current R/ (pulse-plumbing synthesis
   `rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md:84`).

9. **The shortcut must earn its cost and have an exit.** Measure incremental
   stage 3 against close-reviewed stage 2 through `dev/bench/timing/`, one cut
   protocol: 10 x 7,200 and both wide shapes, run and sweep, integrated records
   included; zero/low admission using hostile public fixtures and custom-only
   work; mixed admission using the public PIT panel; wide-cell peak R heap.
   Workers explicitly select debug off for production timings; debug-on cost
   is separately labelled. The cut fixes noise/size dispositions before results.
   Zero-admission feature time must remain within the stage-2 label-exchange
   range; otherwise simplify or drop the gate. Report low/mixed costs and
   memory, not just successful-cell savings. Retain the shortcut only if at
   least one wide fully admitted cell shows a feature-time saving outside the
   label-exchange range, no measured cell (zero, low or mixed admission,
   10 x 7,200) is slower than stage 2 beyond that range, and wide-cell peak R
   heap does not exceed stage 2's beyond the recorded memory noise. Otherwise
   simplify or drop the gate, or bring a named exception to the maintainer at
   close review. No retained shortcut without
   resolved net benefit and an explicit size disposition at close review.
   Remove or merge it when general-path simplification makes the predicate
   unnecessary, or measured saving falls inside that range on recorded target
   workloads. Add its oracle, predicate, registered differential and exit to
   `inst/design/ledgr_v0_2_2_spec_packet/history_representation_map.md:144`.

## Proof and oracle obligations

10. **Keep independent semantic oracles.** The stage-1-cleaned canonical R
    general path is normative; direct/general debug alone cannot detect a
    shared adapter defect. Run the permanent installed-pin differential against
    `d5b3a151`, both clocks and both debug settings, and direct-backend TTR
    parity including derived outputs. Retain exact values/NA placement, types,
    dimensions, names, planes, projections, history reads/reasons, canonical
    certification, callback frames, refusal classes/messages/identifying fields
    and first-refusal order, caller RNG and causality selection/order
    (`dev/feature_parity/README.md:51`, `runner.R:223,275`). Only the existing
    declared identity/representation exclusions and rule 4's conditional,
    explicitly keyed refusal exception may differ. Any separately authorized
    post-warmup-NA change keeps its own ledger entry if it lands first; this
    cut neither implements nor absorbs it (parent:216).

11. **Change mechanism observations narrowly.** Existing route and preparation
    hand-off counts assert work these stages may remove
    (`dev/feature_parity/runner.R:133,155`, `check.R:109,141`). Stage 2 removes
    no counted work. Its close runs the permanent checker with every existing
    expectation unchanged, and the counted seams keep their names and are
    reached by namespace lookup. Only stage 3 replaces mechanism expectations
    as below. The cut records
    that distinct test-change reason. Keep pin observations/semantic expected
    answers; replace only obsolete candidate mechanism expectations with
    independently observed actual gate choices, adapter/backend invocations,
    raw-cache hits and fallback treatment, against reviewed committed
    expectations. Observe execution seams, not a product-reported success flag;
    no production counters solely for tests. Keep causality/read-entry phase
    observations and field coverage where those paths remain unchanged. TTR
    synthetic validation is still required on attempted TTR candidates; stage
    2 is not a blanket call-count waiver. Account separately for debug shadow
    work. Retain missing-arm/case/component refusals, pin-self parity and all
    applicable fault controls; add controls for wrong admission, missing
    treatment/raw sharing and same-class wrong-payload refusal. Missing traces
    on refusing cases must still fail. Do not regenerate semantic expectations
    from the candidate to clear a failure. [Feature Path](../contracts.md#contract-context-feature-path),
    [Execution identity](../contracts.md#contract-execution-identity).

12. **Register witnesses at both workstream closes.** Stage 2 covers every
    catalogue row and hostile wrong widths, edited IDs, copied/forged functions,
    SMA carrying RSI's claim, carry contradictions, unregistered args/outputs,
    invalid ROC and MACD domains, maximum-width SMA and the extra-ID-width
    counterexamples (SMA3 renamed `sma_2147483647` and `sma_0`). Stage 3
    covers each gate rejection, terminal/sticky implication,
    empty/short/never-ready histories, empty bounds and zero definitions
    returning before any gate is constructed, later calculation starts,
    both carry families, all built-ins, every registered input/output/variant
    and `stable_after > requires_bars`. Include MACD histogram sharing, BBands
    sharing/separation, MFI/CMF volume, mixed admitted/fallback cells and
    admitted `runSD(n=1)` refusal. Competing errors in both definition orders
    and across instruments/ranges must preserve the first refusal. `ohlc`
    remains an unregistered fallback mapping witness, not a new catalogue row
    (`R/indicator-history.R:203`, `dev/feature_parity/corpus.R:196`). Cover run,
    implicit sweep, explicit precompute/reuse, pulse inspection and both
    clocks/settings. Verify
    preparation refusal before candidates/fold; durable run FAILED with no
    strategy/events/equity, sweep/precompute writing nothing
    ([Feature Path](../contracts.md#contract-context-feature-path)). Gut the
    full-coverage clause and retain complete output showing debug refuses;
    independently challenge gate decisions as well as comparing shared calls.
    Record production/debug/witness sizes separately and each rejected
    approach's consequential reason (`inst/design/rfc_cycle.md:297,304`).

## Proposed contract replacement

At implementation replace only the bullet at `inst/design/contracts.md:2752`
in [Feature Path And Intent Constructors](../contracts.md#contract-context-feature-path)
with this exact text; its other bullets remain binding:

> - Feature computation uses one common preparer for both execution clocks.
>   Within preparation, a deterministic predicate may select an equivalent
>   internal calculator for a certified definition/instrument cell. The general
>   R calculator remains the normative executable oracle. Registered
>   differential tests cover selection, exact values, all evidence records and
>   refusal outcomes/order; internal debug compares every admitted cell and
>   fails closed on disagreement. Production output validation and sampled
>   causality checks remain mandatory. There is no user-selectable calculation
>   mode or implicit reuse of calculated features across preparations. Raw-call
>   sharing is confined to compatible outputs within one instrument and
>   knowledge range of a preparation. Explicit `ledgr_precomputed_features`
>   payloads retain their ownership, causal-axis and current feature/engine
>   identity validation before reuse; a mismatch refuses before candidate
>   execution.

## Identity effects

13. **Keep logical identity; move the engine version in each stage.** Before
    refactoring pin emitted built-in/TTR function bodies, formals, captures,
    params (including `ttr_version`), IDs and declarations for concrete,
    parameterized and bundled forms (`R/indicator-ttr.R:288`,
    `R/indicator.R:278`, `R/features-engine.R:97`). Prove unchanged base and
    declared-session fingerprints, stored declarations, feature set/union,
    config, alias and feature-parameter hashes, and matching walk-forward
    candidate/experiment/session identities. Extend the helper census and
    replacement proofs to registry data/callbacks, gate, calculator and debug
    comparison helpers; bind every ledgr-owned semantic dependency or name its
    separate binding (`R/features-engine.R:1`, parent:430). Do not replace the
    census with recursive environment/session hashing. Debug state is excluded.

    Use the existing changed-engine identity check at each stage
    (`dev/feature_parity/identity_check.R:36`). Old explicit
    precompute refuses `ledgr_precomputed_engine_mismatch` before candidates;
    regenerate, without a compatibility reader (`R/precompute-features.R:154`).
    Ownership, axis, grid,
    fingerprint and alias checks remain. Durable sweeps keep the engine version
    they recorded. No store-schema change, logical-key change or refusal to read
    older stored results follows solely from this engine change. If closure
    identity cannot be preserved, stop with the concrete diff for maintainer
    disposition; no old hash is hard-coded. [Indicator identity](../contracts.md#contract-context-indicator-computation),
    [Strict Features](../contracts.md#contract-context-strict-features),
    [Execution identity](../contracts.md#contract-execution-identity).

## Corrections to seed v2

- **F1, lazy scope (v2:147).** It says lazy construction keeps every outcome
  except post-match construction refusals, but does not contain those refusals
  to the one approved exception. Executed counterexample: `ledgr_ind_sma(3L)`
  renamed to `sma_2147483647` refuses under eager construction, yet its first
  candidate certifies. Params and ID discover two widths
  (`R/history-features.R:99,104,114`); the later width overflows. Rule 4 requires
  eager preservation there and outside proven equivalence. The maximum-width
  exception promises certification/ordinary preparation, not a finite value
  before readiness; v2:337's "computes" is qualified accordingly.
- **F3, condition equality (v2:234).** Class and message alone omit identifying
  fields required by the accepted response:33 and parent:300. Rule 8 compares
  those fields too and rule 12 keeps complete range/order witnesses. Production
  treatment skipping in v2:223 does not apply to debug oracle work.
- **Parent Stage 2 completeness (v2:121).** Its short descriptor list leaves
  input/width/variant rules and output discovery implicit. Rule 2 makes those
  parent:331 responsibilities explicit without creating a larger registry API.
- **F6, checker scope (v2:283).** Do not retire whole mixed-purpose observations
  indiscriminately: keep unchanged causality/read phases and required TTR
  validation observations. Rule 11 changes only affected mechanisms, with
  independent observation and fault controls, preserving the semantic pin.
- **F7, family scope (v2:293).** There is no registered `ohlc` row among today's
  48 rows; rule 12 exercises that mapping through custom fallback. It does not
  imply admission or authorize a new row. Probe counts and historical CHECK
  PASS/gut claims retain the verification limits stated above.

All eight response findings remain accepted (response review:14). No accepted
direction is rejected. Metadata-only certification, removing synthetic TTR
validation, success-only debug and the relaxed gate remain rejected for their
documented recognition/refusal/evidence failures; no broader framework is needed.

## Open Questions Promoted To Spec-Cut

The four maintainer choices are resolved. The cut assigns concrete internal
callback/flag names and worker wiring, witness/observer locations, and pins its
timing noise and size dispositions before measurement. Stage 2's conditional
lazy/eager result is resolved by rule 4's measurement at that workstream's close,
not reopened as a product choice. Stage 3's measured retain/simplify/drop result
belongs to its own close under rule 9. No clean-machine rerun is required here;
the cut records its actual host, and an inconclusive record cannot establish a
saving. `tickets.yml` alone owns those tickets and sequencing
(`inst/design/rfc_cycle.md:167,284`).

## Future Obligations Recorded

The lean-core switch reuses this private debug mechanism with module-property
tests, suite-on and worker-explicit parity-on/off under pulse-plumbing R1.
The shortcut's removal/merge trigger in rule 9 remains an upkeep obligation.
Route accepted obligations to the RFC pipeline/decision bridge until tickets own
them (`inst/design/rfc_cycle.md:187`); this synthesis edits neither index.

The real-data count remains deferred, requiring the authorized private-data
executor and maintainer release of that deferral. It informs only possible later
looser-gate work; neither the count nor a looser gate gates this cut. TA-Lib,
matrix calls and public adapters remain possibilities, not new implementation
or RFC promises. Reconsideration requires its own authorized work.

## Explicitly not authorized

No second fold/runner engine, new execution-mode branch, public debug/performance
switch, compiled code, matrix entry point, adapter/backend addition, indicator
or catalogue expansion, cross-backend equivalence, relaxed gate or reconstructed
missing-edge reasons. No custom callback narrowing, changed carry/history/output
validation policy, post-warmup-NA implementation, sweep reuse/architecture change,
cross-preparation memo, precompute representation redesign, migration, old-format
reader or identity fallback. Snapshot creation/sealing/hash verification and
no-lookahead execution remain mandatory; interactive tools remain read-only.
The parent Section 4, AGENTS.md and the cited contract groups retain authority.
This document implements nothing, edits no prior artifact and substitutes for
neither independent final review nor either workstream close review.

<a id="ttr-degenerate-windows"></a>
## v0.3.0 amendment · Undefined TTR calculations

> **Superseded in part, 2026-12-22.** [Section 12](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
> withdraws the selected-output repairs and the fixed invalid CMF cell
> and zero-fill expectations. Keep the paired histories as dated evidence.
> Compare each with its own eligible TTR series and apply generic validity.

**Maintainer direction, 2026-12-22.** [Revision 45](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-45)
schedules a separate correctness cut for existing certified forms. Cut 24
stays closed. The repair remains open.

### Reproduce the change in fills

On [583d04b](https://github.com/blechturm/ledgr/commit/583d04bb927ce02f9f2ad59f6025f6a9f6129a9b)
with R 4.6.2 and TTR 0.24.4, start from the [adapter test fixture](../../../tests/testthat/test-context-ttr-adapter.R)
and make two synthetic histories. All bars are observed.

```r
a <- ttr_bars(80L)
a[41:60, c("open", "high", "low", "close")] <- a$close[40]
a$volume[41:60] <- 0
b <- a
set.seed(1)
b$volume[1:39] <- round(runif(39, 900, 1040), 4)
stopifnot(identical(a[40:80, ], b[40:80, ]))
```

Seal each history separately. Run certified CMF(20) with 10,000 cash,
zero costs and no output carry. Target one share only on bar 60 if
`isTRUE(cmf > 0)`, otherwise target zero. The first run exposed +0.008291
and bought on bar 61, then sold on bar 62. The second exposed −0.020433
and never traded. Both denominators are exactly zero in the declared
window. Residuals in rolling sums produced finite ratios. Test for the
same invalid calculation and zero fills in both runs. Allow the raw numerical artefacts to vary across platforms.

In separate runs on this fixture, 80 bars at price 100 caused RSI(14),
CCI(20) and Bollinger %B(20) to fail after warmup. Setting every volume
to zero did the same for CMF(20). On history `a` at bar 60, default CCI
instead reached 66.67 and EMA-centred %B exceeded eight trillion. Both
results reached the strategy.

### Repair the selected output

> **Superseded 2026-12-22.** [Provider values and generic validation](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#5-ttr-support-in-v030)
> replace the local repairs below. No later cut owes these repairs.

Determine whether a calculation is defined from its admitted inputs and
variant within the current segment. A finite upstream result can still
represent division by a mathematical zero.

| Output | Undefined case | Preserve |
| --- | --- | --- |
| RSI | Both smoothed gains and losses are zero. For SMA check the last `n` changes across `n + 1` closes. | One-sided moves and Wilder state after earlier movement. |
| CCI | Mean absolute deviation about the chosen centre is zero. Constant typical prices suffice for SMA. | An EMA centre can still differ from the flat price. |
| Bollinger %B | Band width is zero, including constant closes over the dispersion window with either centre. | Valid `dn`, `mavg` and `up` in the same call. |
| CMF | All volumes in the complete window are zero. | Individual zero-volume bars in a positive-volume window. |

For a proven undefined result after warmup, publish `NA_real_` before
generic validation. Require `ready = TRUE`, `calculation_valid = FALSE`
and `missing_reason = "calculation_non_finite"` in the existing evidence.
Preserve [warmup and strict validation](../contracts.md#contract-context-indicator-computation)
and [segment and carry rules](../contracts.md#contract-context-strict-features).
Unexpected post-warmup `NaN` and infinities still fail. Avoid blanket
coercion, arbitrary tolerances and neutral signals. Share the decision
between direct and cached TTR paths without changing other outputs or
introducing a per-bar R callback.

Exercise flat or zero-volume inputs from inception and after movement,
integer and fractional volume, near-flat valid prices, recovery, segment
restart and individual versus bundled outputs. Include both registered
smoothing variants where applicable. Check the validity evidence as well
as values. Use direct TTR parity for defined cells subject to the reviewed
[corrections](#indicator-numerics). Check undefined cells independently.
Converting upstream `NaN` to `NA` in a reference alone misses finite artefacts.

<a id="indicator-numerics"></a>
## v0.3.0 amendment · Bounded windows and numerical correctness

> **Amended 2026-12-22.** The [supersession table](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
> retains the native cases, returns control, parity, identity and MACD
> readiness. Exact independence applies to retained bounded forms.
> Treat the former TTR numerical targets below as historical proposals.

**Maintainer direction, 2026-12-22.** [Revision 46](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-46)
extends the [four TTR repairs](#ttr-degenerate-windows) to the findings
below. This is pending work under the existing [indicator contract](../contracts.md#contract-context-indicator-computation).
Keep the generic validator and shared preparation path.

### What the cut must demonstrate

For a bounded form, hold the last `requires_bars` admitted observations
fixed on the expected-session axis. With output carry off, changing or
removing earlier observations must give the same calculated value and
validity **exactly on the same runtime** once ready. Test warmup and
restarts separately. Apply this comparison to treated inputs where carry
is eligible and raw inputs where it is excluded. Appending future bars
tests a different property.

Use the mathematical specification to check the canonical scalar R
function, then compare the prepared built-in series with that reference.
An upstream call on an isolated window supplies a separate comparison
for adapters. Check domain and threshold cases independently. A tolerance
cannot guarantee that a strict comparison gives the same target.

### Paired runs to retain

> **Amended 2026-12-22.** Keep the witnesses. [Sections 5–6](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#5-ttr-support-in-v030)
> replace MFI 50 and range expectations, fixed provider ties, zeros and
> fills, and older-price independence for SMA MACD. Its width is a
> readiness minimum.

The following synthetic cases ran on [6a759f8](https://github.com/blechturm/ledgr/commit/6a759f8cacdff2830f79fddcac70af0a422803ce)
with R 4.6.2 and TTR 0.24.4. Use the same sealing, costs and one-bar
target rule as the [CMF case](#ttr-degenerate-windows), changing the
predicate as indicated. Check both the cell and the actual fills. Treat
the observed rounding errors as diagnostics. Assert the intended result.

- **Built-in RSI(14).** Construct the two close histories below. Set open
  equal to close, high and low one unit above and below, and volume to
  1,000. Only bar 39 changes. On bar 60, seven gains and seven matching
  losses imply exactly 50. The observed values straddled 50 and only A
  bought. Require zero fills in both runs for `RSI > 50`.

```r
set.seed(1)
a <- c(round(runif(39, 90, 110), 2),
       rep(c(100, 100.10), length.out = 21), rep(100, 20))
b <- a
a[39] <- 100.01
b[39] <- 100.04
stopifnot(identical(a[40:80], b[40:80]))
```

- **Built-in EMA(10).** Set closes 40–60 to 100. The weighted series
  returned 99.999999999999986, while the scalar recurrence returned 100.
  Require exactly 100 and no purchase for `close > EMA`. This discrepancy
  occurred within a single window.
- **TTR MFI(14).** Start from `ttr_bars(80L)`. Round volumes to integers.
  On bars 46–60 set open and close to 100, high to 101, low to 99 and
  volume to 1,000. For seeds 15 and 8 separately, set volumes 1–45 to
  `round(runif(45, 900, 1100))` after `set.seed(seed)`. The runs gave
  0 and 85.71. Both directional flows are zero. Preserve TTR's explicit
  result of 50 and require no fills for `MFI < 20`. Test one-sided flows,
  zero volume and the valid range [0, 100]. Clipping masks this defect.
- **TTR MACD signal with SMA smoothing.** Use `ttr_bars(80L)` and change
  only bar 40 by adding 10 to all four prices. With periods (26, 12, 9)
  the declared 20 bars were identical at bar 60. The signal alone gave
  4.712804 and 5.094597, changing fills for `signal < 5`. The two
  histories differ inside the true 34-bar window. Either support reversed
  periods using `max(nFast, nSlow) + nSig - 1` for the shared call or
  refuse them consistently before calculation. Resolve this in cut review.
  Cover short segments, all outputs, bundles and resolved sweep parameters.
  For supported periods vary only bars **outside the corrected window**
  when asserting equality.

### Repair and review boundaries

> **Amended 2026-12-22.** [Sections 7–9](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#7-identity)
> retain the native and identity work and withdraw the choice among
> local TTR recalculations. Keep the bans on silent widening and rounding.

- Replace the built-in RSI difference of cumulative sums with a
  window-local calculation. Decide and document the flat-window convention
  separately. Today both native paths return 100 when both gains and
  losses are zero. Keep native and TTR RSI semantics explicit.
- Make the scalar and series EMA agree in arithmetic order and preserve
  constant inputs in both. The ordered vector prototype needs measurement
  and boundary checks. Consolidate SMA on the existing strict window mean.
  The certified path already passed, while the constructor's `series_fn`
  drifted. Retain returns unchanged as a control.
- For the rolling study, generate the first 26 closes with
  `round(runif(26, 4.25, 5.75) * 20, 4)` after setting seed 2 or 1.
  Use `c(rep(c(99, 101), 16), 100, 100)` on bars 27–60.
  SMA(20) and runMean(20) must equal 100. The TTR SMA comparison `close > SMA`
  produced a round trip in one run and no fills in the other. Also test
  constant OHLC of 100 on bars 27–60 with seeds 18 and 1. Set the first
  26 highs and lows to 101% and 99% of close rounded to four decimals.
  Require zero for SMA-smoothed ATR(20) and all three outputs of
  SMA-based MACD(12, 26, 9).
  Preserve legitimate recursive state in the default variants.
- Compare isolated recalculation, stable rolling algorithms and selective
  recalculation under the [spike protocol](../spike_protocol.md). Require
  evidence of window independence even away from known singularities.
  Measure cost before choosing the implementation. Resolve or withdraw
  an unsupported bounded claim through review. Never silently widen a
  dependency, round signals or alter strategy comparisons.
- Check the [feature parity corpus](../../../dev/feature_parity/README.md)
  and engine identity. Record each approved correction to historical or
  direct-backend expectations with a witness and preserve unrelated checks.
  Apply the [numerical review rules](../manual/optimization_coding_style.md#rules)
  to subsequent optimizations.

<a id="indicator-coverage"></a>
## v0.3.1 amendment · TTR and talib coverage

> [Amendment, 2026-12-27](#adapter-extension-check) adds the indicator catalogue review.

> **Amended 2026-12-22.** [Sections 12 and 16](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
> govern the screen, adapter evidence and debug comparisons. Keep the
> C10 placement, optional dependencies and coverage sequence.

**Maintainer direction, 2026-12-22.** The [roadmap](../ledgr_roadmap.md#indicator-coverage)
schedules wider coverage for both backends. Cut 24 stays closed. This
amendment extends the adapter set and catalogue for a future cut only.
The [indicator contract](../contracts.md#contract-context-indicator-computation)
and [TTR rules](../contracts.md#contract-context-ttr-adapter) describe current
behaviour.

<a id="c10-indicators"></a>
### C10 case study · Certified adapters in core

The [maintainer decision](../ledgr_roadmap.md#c10-indicators) keeps the
adapters and their certification rules in ledgr. Upstream packages own
the indicator calculations. Core owns eligibility, readiness, history,
identity and replay. A user who installs neither optional dependency must
still be able to inspect and run built-ins.

Record the following comparison in the C10 boundary ADR.

- Count exported constructors and helpers separately from catalogue rows.
  Measure adapter code, tests, documentation and the CI cost of checking
  neither package, each alone and both together. Use the existing TTR
  implementation as the baseline. Label proposed talib costs as estimates.
- Trace the [private adapter list](../../../R/feature-adapters.R) through
  certification, parameter binding, segment dispatch, inspection and
  dependency provenance. A companion can build custom definitions with
  `ledgr_indicator()`. The public `ledgr_indicator_register()` stores
  instances and confers no backend certification. A companion must use
  public calls only. No new public registration API is planned.
- Check the [feature-engine identity](../../../R/features-engine.R) before
  and after a catalogue-only change. Compare built-in, TTR and talib
  definitions separately. Record any invalidation of unrelated prepared
  features and its cost before considering narrower dependencies. Preserve
  invalidation for every calculation change that affects a result.

Separate [research tools](../horizon.md#h120) can be explored independently.
The decision adds no package dependency or runtime change to Cut 24.

### One catalogue for calculation and reference

Extend the fixed adapter list with `talib` after `TTR`. Keep both in
`Suggests` and load each only when needed. Use `ledgr_ind_talib()` as the
proposed constructor for [issue #2](https://github.com/blechturm/ledgr/issues/2).
Return ordinary indicators through the existing preparation and segment
path. Preserve the strategy API, single fold and snapshot checks. Keep
registration private.

Group forms that share an input shape and calling convention. Consolidate
duplicated TTR rules into package-owned descriptions and reuse those fields
for talib. Key each form by backend, canonical function, selected output
and algorithm variant. Record required fields, parameter mapping, readiness,
dependency width, history class and input carry. Keep backend-specific
calls and derivations in their adapters. For example, TTR's volume argument
and derived MACD histogram still need their own handling.

Use those descriptions for validation, parameter sweeps, inspection,
test cases and searchable reference tables. Show a runnable example,
input fields, arguments, outputs, warmup, gap behaviour and certification
status. Canonicalise aliases before constructing IDs. Include the backend
version and calculation settings in feature identity. Share a raw call
only for compatible outputs on the same segment within one preparation.

### Decide support per form

- **Certified.** Infer declarations from the catalogue and reconstruct the
  canonical definition during certification. For talib, check the supported
  package version and map named arguments to `talib::lookback()`. Verify the
  first usable row per output against the backend. For SMA(20) a lookback
  of 19 on clean data means row 20. EMA(20) can share that boundary while
  depending on earlier history. For `VOLUME`, a call-level lookback of 19
  hides distinct first rows of 1 and 20.
- **Unregistered.** Allow compatible calls under the custom rules. Require
  explicit declarations where inference is unavailable and default to
  history-dependent behaviour. Preserve existing TTR validation.
- **Excluded.** Explain and refuse known incompatible or non-causal forms
  through the adapter, including attempts through an alias. A turning point
  identified using future prices cannot be traded at the earlier extreme.
  Leave [special cases](../horizon.md#h121) for separate consideration.

<a id="indicator-screen"></a>
### What the compatibility screen changes

> **Amended 2026-12-22.** [P1](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#6-other-changes-that-ship)
> brings item 1's TTR refusal into v0.3.0 for all argument forms of DPO,
> SAR and ZigZag, including aliases and fallback. Test talib separately.
> Items 2 and 3 stand with the revised references and retained regressions.

Use the [measured rows and review notes](../../../dev/spikes/indicator_compatibility/inventory.csv)
to select forms for the [two batches](../ledgr_roadmap.md#indicator-coverage).
The [upstream probe](../../../dev/spikes/indicator_compatibility/probe_findings.md)
supplies counterexamples. Only ledgr tests can certify a form.

1. Refuse the default TTR `DPO`, `SAR` and `ZigZag` through the adapter,
   including the unregistered fallback. Appending bars changed earlier
   outputs. TTR seeds SAR using the range dispersion of the entire input.
   Check the complete prefix, since a test of the last row can miss this.
   Test talib forms separately even where names match.
2. Retain the [v0.3.0 regressions](#indicator-numerics) during catalogue
   consolidation. Apply the same certification properties to built-ins
   and both optional backends.
3. Validate period restrictions (talib `FRAMA` needs even periods), minimum
   callable lengths and each output's own readiness. Test one- and two-row
   inputs in isolation before admitting those boundaries. Keep derived
   candles separate from executable prices. Use the confirmation bar for
   pivot signals. Leave [exceptional forms](../horizon.md#h121) outside the
   routine batches until their individual rules are settled.

<a id="indicator-certification"></a>
### v0.3.1 · Shared certification framework

> **Amended 2026-12-22.** Apply the [adapter property table](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes)
> and [debug obligations](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#16-later-obligations-and-handoffs).
> Keep all built-in properties. For adapters retain integration, validity
> and recovery checks. Drop mathematical guarantees, domain conventions
> and exceptional-value targets. Compare bounded forms to isolated windows
> and provider series to eligible segments. Only bounded adapters receive
> sampled isolated-window debug comparisons.

Generate deterministic cases for built-ins, TTR and talib from the existing
catalogue. For each function, variant and output record its domain, bounds,
exceptional cases, reference calculation and equivalence rule. Use those
descriptions for tests and reference documentation. Keep expectations
independent of the code being certified. Require each form to pass its
applicable checks before admission.

| Property | Evidence |
| --- | --- |
| Causality | Append observations and compare every earlier output and validity flag with the original prefix. The [sampled checks](../contracts.md#contract-context-feature-path) alone can miss revisions. |
| Bounded history | Hold the last `requires_bars` treated observations fixed and vary only older inputs. Compare the ready calculation and validity exactly with the isolated window on the same runtime, with output carry off. Include different prefixes that leave rolling residuals. |
| Recursive history | Test declared seeding and restart against a fresh segment. Allow earlier observations in the same segment to affect later values. |
| Domain and recovery | Exercise flat, nearly flat and zero-volume windows where relevant. Check first usable rows, gaps, carry evidence, recovery and short segments independently of backend parity. |
| Reference equivalence | Compare built-ins with the scalar R oracle and adapters with isolated backend calls under the reviewed conventions. Check scalar, series, cached and bundled outputs where applicable. |
| Mathematical properties | Test constant preservation, nonnegative range and dispersion, oscillator bounds, and scale invariance where defined. Express accuracy for scale tests separately from exact window independence. |
| Execution | Verify values, missingness and decision boundaries across runs, sweeps, explicit precompute and inspection after reopening. |

Check alias identity, contradictory declarations, version provenance and
missing optional packages. Preserve corrected behaviour through consolidation.
Record the inventory and reasons for deferrals alongside the generated reference.

Run the full property tests during certification and CI. In debug, extend
the existing sampled checks to compare bounded built-ins and registered
forms with isolated windows and their references. Keep production domain
checks, undefined-result handling and causality checks. Measure additional
production comparisons before deciding whether to enable them. Keep these
checks in preparation and preserve one fold.

<a id="adapter-extension-check"></a>
## Amendment · Adding an indicator through the catalogue, 2026-12-27

For the [first expansion](../ledgr_roadmap.md#indicator-coverage), trace
one TTR form and one talib form from the catalogue through common
preparation, recorded identity, recovery and generated reference tables.
Use independent provider results under each form's declared history rule.
Check that the built-in path still works without either optional package.

Keep backend dispatch in adapters. Adding an ordinary form must not add
a fold branch or a second readiness or recording path. Document the
specific missing capability before admitting an exceptional form.
This does not reopen Cut 24 or change the external indicator contract.

| Target | Addressed passage | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| This synthesis | v0.3.1 coverage, extension evidence | Amended | [Indicator catalogue review](#adapter-extension-check) |
| This synthesis | Provider-specific checks | Unchanged | [Certification as amended](#indicator-certification) |
