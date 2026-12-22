# Optimization Coding Style


**Status:** Maintainer coding-style article updated after v0.2.0.1
productionization (LDG-2732); rules revised 2026-10-30 after the v0.2.3
PMwR, JSON and shape audits and an external review; the hot-loop
POSIXct, kernel-to-context, boundary-helper and test-scaffolding rules
added 2026-11-03 after the WS20 timestamp re-parse; the lean-core rules
(remove before adding, frame size, the hashed-frame pattern,
plain-operand gates, exact-by-construction fast paths, lean-loop
mechanism prices) added 2026-11-16 from Cuts 15-19 and their spikes
(macro plan WS16, “Optimization manual update”).

**Authority:** Synthesis plus implementation trace. Binding rules remain
in the v0.1.8.9 spec (column-buffer write rule), `../contracts.md`, the
accepted RFC syntheses, and `../spike_protocol.md`. This article
collects the teachings of the optimization arc from v0.1.8.7 through the
2026-09 availability spikes into one coding style so that new fold,
ingest, and reader code does not reintroduce a shape the arc has already
measured and removed.

**Anchor scope:** `R/...:line` references resolve against branch
`v0.2.0.1` at commit `0f618fd`, after the three warm seams, finalization
repair, and grouped seal validators reached production code.

**Which part wins (2026-10-30):** the Rules, Scope Guards and Maintainer
Checklist are current; AGENTS.md makes them review criteria. Evidence
The Rules Rest On, the Implementation Trace and the Concrete Examples
are historical records of the v0.2.0.1 arc. Where a historical passage
disagrees with a Rule, the Rule wins.

**Amended 2026-11-06 (pulse plumbing):** the [pulse plumbing
synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
Section 6, accepted by the maintainer on 2026-11-06 after the Type 1
final review (PASS_AFTER_PATCHES, patches applied in 0f531a04), adds
lean-core text to the Rules, Sealed Snapshot Guarantee Graph, Scope
Guards and Maintainer Checklist for the pending WS16 lean core only; see
the local notices there and the [appended skeleton
amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing).

You are about to write or review code that touches bars, facts, pulses,
instruments, events, or diagnostics, and you need to know which shapes
the arc has shown to be expensive in R and what to write instead. By the
end you should be able to recognise the seven recurring anti-patterns on
sight, name the replacement for each, and know which measurement a claim
of “faster” needs before it is believed.

> [!WARNING]
>
> **Style, not a benchmark page**
>
> This article is internal maintainer prose. It creates no contract, no
> public API, and no speed claim. Where it cites numbers, they are the
> arc’s recorded measurements on registered public fixtures, quoted to
> show orders of magnitude, never as rankings.

## The Lesson In One Sentence

Every discontinuity the arc found was the same thing: R-level iteration
over a collection whose size grows with the data, doing per-element work
that R can do once for the whole vector. In the cases investigated,
architecture was not the problem; the event-sourced fold, the sealed
snapshot, and the sparse fact tables survived every spike. Future
architectural choices stay open to measurement. What changed was
representation and the placement of loops.

## Evidence The Rules Rest On

| finding | before | after | record |
|----|---:|---:|----|
| per-row `[[<-` into scale-growing column buffers | scale-growing write cost per fill | `collapse::setv` in place | v0.1.8.9 workstream A |
| per-iteration `format.POSIXlt` in the fold | common root of the v0.1.8.7 hot paths | vectorised timestamp handling | fold hot-path audit |
| diagnostics as one data frame per row, bound once at the end | 51.6 s and 786.5 MiB at 40 pulses; did not finish 757 pulses in 1,800 s | production typed blocks; reviewed spike median 24.93 s at 757 pulses | diagnostic-block spike and LDG-2724 |
| provider re-resolving facts from data frames per instrument and pulse | 396 s for 757 identical decision views; 82.7% of loop samples | production primitive planes and cursors; provider-only pass 0.2 s and 0.26% of profiled loop samples | provider spike and LDG-2722/2723 |
| O(n^2) membership conflict validator run at seal | 95.1% of the traced seal at 30,300 rows (about 1,200 s extrapolated from slices) | production grouped sweeps; 6,000 randomized equivalence comparisons passed; full-scale seal timing remains a Batch 8 measurement | sealing probe and LDG-2728/2729/2730 |
| per-bar timestamp loop in the ingest dry run | 17 s for 426,191 bars | vectorised call already exists: 0.02 s | sealing probe |
| one scalar `ledgr_utc(ctx$ts_utc)` re-parse per pulse, added by a review correction | about 0.3 s of a 9.8 s run (500 x 1,260), which cancelled the whole gain from retiring the context frames | numeric epoch passed from the decision packet: run 10.25 s to 9.31 s, decide-stage samples 123 to 75 | WS20 correction 5e21ba51, measured against cc73a9d8 with the fill-heavy probe (`../../../dev/bench/v0_2_3_fill_heavy_profile/`) |
| sizing helper’s set operations through base `setdiff()`, `union()`, `intersect()` | helper batches 5.09-7.13 s | match-based index logic on plain character operands, `collapse::fmatch()` from 32 IDs: helper 0.51-0.70 of the pin at 10 to 1,166 instruments | Cut 17, LDG-3233 (`../../../dev/bench/v0_2_3_helper/`, record `cut17-helper-1/ldg3233-close-6`) |
| package checks called per pulse by the lean loop (targets, sizing evidence, risk plan, cost resolver, state patch) | about 107 us per pulse on slice2_10x7200 (LDG-3234 `package_costs.csv`) | lean-owned plain accept paths, every other input delegated to the package function, with the cut’s hand-off removals: lean fold -2.0 to -10.2% on the five record shapes against Cut 16’s record | Cut 18, LDG-3235/3236 (record `cut18-loop-1/ws36-final`); `../ledgr_v0_2_3_spec_packet/lean_core_interface.md` Section 19.10 |
| twelve state variables added to the lean envelope’s frame, and five mark columns written per decision row on runs that never use them | pulse loop +3.7 to +3.9% on three shapes, 7 of 7 rounds slower | state in one environment, mark columns written only on marked runs and filled once at publish otherwise: +1.5% residual | Cut 19, LDG-3240 (`../../../dev/lean_core/parity/evidence/cut19/timing/`, `s3env/`) |
| the lean envelope’s ~140 bindings searched one by one on every name lookup in every stage | pulse loop 282 / 325 / 571 / 556 us per pulse | body evaluated in a hashed environment: 232 / 285 / 540 / 510, 40-47 us saved per pulse, results identical | hashed-frame spike (`../../../dev/spikes/hashed_frame/closeout.md`) |

After the production diagnostic block, the profiled 757-pulse spike
attributed 67.6% of captured in-loop samples to valuation, 20.7% to
residual fold work, and the remainder to diagnostics and persistence.
Valuation is therefore the next measured lane, not work authorized by
v0.2.0.1 and not a forecast of a future runtime.

The loop audit of 2026-09-15
(`../../../dev/spikes/snapshot-sealing/loop_audit.md`) recorded roughly
68 further HIGH and 90 MEDIUM sites of the same shapes across `R/`.
Those figures are a discovery estimate from a non-reconstructive read of
the source, useful for direction, not a census and not a claim an RFC
may cite as one.

## The Seven Shapes And Their Replacements

1.  **One-row frame per element, bound at the end.** A `data.frame()`
    per diagnostic, event, state row, or score, collected in a list and
    joined with `do.call(rbind, ...)`. Cost is dominated by per-frame
    allocation and attribute handling, not values. It becomes quadratic
    when the accumulated result is itself rebound on every iteration.
    Replace with typed column buffers written by index and manifested as
    one frame per chunk or at the persistence boundary, or with columns
    built by `rep()` and one constructor call.
2.  **Full-table subset inside a loop over ids.**
    `rows[rows$instrument_id == id, , drop = FALSE]` for every id, every
    pulse: O(instruments x rows) per pulse and, in the old provider,
    repeated once more per actionable target. Replace with one `split()`
    or `match()` at build time into instrument-indexed planes, and read
    by index at query time.
3.  **Per-element parsing or formatting where a vectorised call
    exists.** `vapply(x, ledgr_normalize_ts_utc, character(1))`,
    per-element `ledgr_fact_time()`, `ledgr_iso_utc()` in a loop. Every
    one of these functions is already vectorised; call it once on the
    column and mask the failures afterwards.
4.  **Per-row JSON on repetitive strings.** Provenance and metadata
    columns usually hold a handful of distinct strings. Validate, parse,
    or hash `unique(x)` and `match()` the result back; persist the two
    or three numeric fields that hot paths read as typed columns.
5.  **Work computed and discarded, or recomputed on every call.**
    Finalisation replaying every ledger event for values the fold
    already supplied; every `ledgr_facts_assert()` rehashing every
    family; validators that cannot fire on the rows they scan. Guard the
    computation on whether its result is read, and cache what identity
    already certifies.
6.  **Quadratic validators.** Nested pair loops over rows to find
    overlapping opposing assertions. Replace with a grouped, state-aware
    sweep: within each group (instrument and universe for membership;
    instrument, source, and precedence for status), sort by
    `effective_from`, keep a running maximum end per state, and flag a
    row whose start lies before the running maximum of any other state.
    Half-open intervals, open ends (`NA` as infinity), and the
    supersession exemption for status pairs are part of the semantics
    and must survive the rewrite. Set-backed membership rows may be
    excluded from the comparison only after a setwise check has
    confirmed that every persisted set row has `member = TRUE`, a valid
    header, and the snapshot invariants; the database does not enforce
    `set_id` implying `member = TRUE`.
7.  **Scalar writes into an environment-held vector.** A vector reached
    through an environment is copied in full by every base
    subassignment, whatever the syntax: `env$v[i] <- x`,
    `env[["v"]][i] <- x`, and the extract/mutate/reassign triple all
    cost the same. When the vector is a buffer sized by events or
    instruments times pulses, per-element writes make buffer
    construction quadratic in the rows written. Measured at 630,000
    elements, each base write costs about 1,620 microseconds against
    about 20 for `setv()`. Replace with a by-reference write through
    `collapse::setv()`, or move the buffer out of the environment. In
    the measured cases the environment was the discriminator, not the
    temporary name: a locally owned list with no other reference was
    modified in place, so `bars_mat$close[j, ] <- v` over such a list
    carried no penalty. R copies whenever another reference exists, so
    check with `tracemem()` rather than assume.

**Helper criterion.** A new internal helper exists because a reviewer
can name its contract or because it has a second caller. A test-only
seam needs a named testing contract and a real test caller. The
executable source detector applies the deliberately weaker floor—no
wholly uncalled private function—while review still asks whether a
one-caller extraction reduces risk or only adds surface.

## Rules

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

- **Prepare before the loop; read primitives inside it.** Anything that
  can be resolved from canonical inputs once per run (facts into segment
  tables, bars into matrices, ids into an index) is compiled before the
  fold. The pulse loop reads by index and advances cursors; it does not
  filter, sort, split, or subset a data frame. Canonical sparse tables
  remain the durable input; compiled planes are transient.

- **Data flows from the kernel to the context, never back** (maintainer,
  2026-11-03). The kernel never reads a value from what it hands the
  strategy (`ctx`, its views, its display fields). When the kernel needs
  a value, it takes it from the packet, the carrier or a prepared axis.
  The WS20 correction derived the pulse’s numeric cutoff from
  `ctx$ts_utc`, the strategy-facing ISO string, although the decision
  packet already held the epoch. This rule alone would have prevented
  the regression, whatever the type of the value.

- **Frames manifest at boundaries only.** Public results, persistence
  chunks, and inspection surfaces are data frames or tibbles. Inside the
  fold and inside compile steps, state lives in typed atomic vectors,
  matrices, or CSR-style flat segment vectors with offsets.

- **Write by index into preallocated typed buffers.** Atomic columns
  (numeric, integer, logical, character, epoch) use
  `collapse::setv(col, i, value, vind1 = TRUE)`. List columns need
  `xlist = TRUE`, or `setv()` treats the list as a set of columns and
  refuses the index:
  `collapse::setv(col, i, list(value), vind1 = TRUE,   xlist = TRUE)`
  (as in `R/fold-event-buffer.R:66`). The declared floor is
  `collapse (>= 2.1.8)` because 2.1.8 fixed the generational write
  barrier that made character and list `setv()` unsafe under 2.1.7; that
  bug is why earlier guidance sent character writes through base
  replacement, and that detour is what shape 7 describes. Never grow a
  vector or list by appending.

- **By-reference writes need exclusive ownership** (2026-10-30).
  `setv()` changes its target in place for every holder of a reference;
  a second reference does not preserve the old value (`copyv()` copies
  first). A buffer written by reference is owned by exactly one fold,
  candidate or writer, or has a documented shared-mutation contract.
  Values handed to a strategy (`ctx` views, `state_prev`), published
  results, retained diagnostic frames and inputs shared across
  candidates or workers must not change when execution advances or a
  buffer is reused: hand out a copy or a value that is never written
  again. Returning a carrier from a stage transfers ownership; the
  caller does not keep writing to what it passed in.

- **Advance, do not recompute.** Point-in-time state changes at known
  boundaries. Keep a cursor per instrument or per header over sorted
  boundary times; advance it for non-decreasing cutoffs and re-seek with
  `findInterval()` when a cutoff goes backwards, so answers never depend
  on query order.

- **Pay validation once and carry its guarantees forward.** Import,
  sealing, loading, and the execution-mode guard form a dependency
  chain. Once that chain has accepted a sealed snapshot, downstream code
  trusts the properties it established and validates only a new property
  introduced by its own transformation. It does not rescan bars for OHLC
  consistency, recheck referential integrity, or re-normalize timestamps
  merely because another function received them. A join, alignment, user
  callback, deserialization, or synthetic-row step may invalidate a
  guarantee; name that edge and check the changed property there rather
  than replaying every upstream validator. In the lean core, validate
  external data and user-code returns at entry as early as possible. In
  the lean core, trust ledgr’s internal transformations; their output
  guarantees are module-test properties and debug assertions under R1.
  Keep R3’s contracted economic refusals. Sealing and hash verification
  remain mandatory.

- **Boundary helpers stay at the boundary** (maintainer, 2026-11-03).
  Normalisers and validators written for untrusted input never run per
  pulse, fill or event on values a boundary already accepted. That
  covers `ledgr_utc()`, `ledgr_normalize_*()`, `*_problem()` checks,
  `match.arg()` and `stopifnot()`-style guards. Such a helper pays for
  type dispatch, regexes, NA scans and error construction. That is
  correct at ingest and pure overhead on trusted data: `ledgr_utc()`
  costs about 250 us on one trusted ISO string. The per-stage
  `ledgr_carrier_problem()` checks in the Cut 7 fill-heavy profile have
  the same shape.

- **Keep timestamps as timestamps.** POSIXct formatting is an
  external-boundary operation for display, serialization, or a contract
  that explicitly binds canonical text. Equality, ordering, grouping,
  alignment, and range checks on trusted snapshot timestamps use POSIXct
  or their numeric epochs. Never call `format.POSIXct()`,
  `ledgr_iso_utc()`, or `ledgr_normalize_ts_utc()` element by element
  over bars, facts, events, or instrument-by-pulse axes. If text is
  genuinely required, format the whole vector once and reuse it.

- **No POSIXct in the hot loop** (maintainer, 2026-11-03). Code that
  runs once per pulse, fill or event reads time only as a numeric epoch
  taken from a prepared run axis or packet. It never constructs,
  converts, parses or formats a POSIXct, POSIXlt or timestamp string: no
  `as.POSIXct()`, `ledgr_utc()`, `ledgr_iso_utc()`, `format()` or
  `strptime()`. That includes a single scalar once per pulse. R’s
  date-time conversions dispatch, check time zones and often round-trip
  through POSIXlt, so one character-to-POSIXct parse costs a few hundred
  microseconds. That is a per-pulse cost on the order of the whole frame
  build it replaced. Values the strategy sees as POSIXct or text are
  prepared once for the whole axis before the loop and indexed by
  position. Conversion back belongs to result readers and other
  boundaries.

- **Tests do not make the product compute things** (maintainer,
  2026-11-03). Tests pin behaviour and output, not private per-pulse
  fields the product does not consume. A hot-path field whose only
  reader is a test is test scaffolding that runs in production. The WS20
  correction’s `cutoff_num` existed because a review witness pinned it;
  nothing in `R/` read it, and computing it cost 0.3 s per run.

- **No JSON on per-pulse or per-fill paths** (maintainer, 2026-10-30).
  Fold, planning, accounting and reader hot paths carry typed vectors.
  Canonical JSON is allowed only for identity hashing and cold,
  once-per-run records. A JSON encode or parse inside a loop over
  pulses, fills or events is a review finding. Three measured cases led
  here: per-fill `meta_json` payloads, per-pulse strategy state, and
  per-pulse padding of an empty `asset_state` entry for every instrument
  on the availability path (`../../../dev/spikes/pmwr-performance/`,
  `../../../dev/spikes/ws4a-carrier-probe/`).

- **Base-R representations in the execution kernel** (maintainer,
  2026-10-30). The rule binds the internal execution kernel of fold,
  planning, accounting and reader paths: the code between the strategy
  and result boundaries that runs per pulse, fill, event or instrument.
  The kernel uses prevalidated positional representations:

  - typed atomic vectors, with times as numeric epochs;
  - matrices, as dense instrument x pulse planes within the memory
    budget;
  - flat segment vectors with offsets;
  - lists only as containers of typed columns, where each group of
    columns declares the axis it lives on (instrument, pulse, fill, lot
    segment).

  On data-scale kernel paths, repeated construction of data frames,
  per-element lists or S3 objects, generic dispatch, JSON and identifier
  matching need a stated reason; POSIXct conversion is not allowed at
  all (see “No POSIXct in the hot loop”). Address by position on a fixed
  run axis, with a membership mask where the universe changes.
  Sequential loops are allowed where the semantics are sequential (FIFO
  consumption within one instrument, ordered affordability, stateful
  transitions); vectorize across the independent dimension instead.
  Names, classes and frames are attached at the strategy and result
  boundaries; the public `ctx` and strategy return stay ergonomic R
  objects, normalized once, even though the strategy runs inside the
  pulse loop. Where a dense plane exceeds the memory budget, segments
  are the base-R form, not frames. `PMwR::btest` (preallocated matrices,
  one vector update per bar) and collapse (typed vectors, `setv()` by
  index) are the reference pattern
  (`../../../dev/spikes/pmwr-performance/`).

- **Clarity is a design goal of every representation change**
  (maintainer, 2026-10-30). Vectorized code is denser than a per-element
  loop, and positions fail silently where names fail loudly, so clarity
  is designed in rather than hoped for:

  1.  **One carrier contract.** Every typed column the fold carries is
      documented in one table (name, type, axis, unit, invariant). The
      constructor points to it.
  2.  **Axis discipline.** Inside loops, instruments are integer
      positions on one fixed run axis. ID-to-position and position-to-ID
      conversion happens only in a few named boundary helpers, never ad
      hoc mid-path.
  3.  **Validate at construction.** Constructors check lengths, axis and
      types once; consumers trust them. In the lean core, validate at
      external entry; internal constructors are tested per property and
      checked in debug; retain contracted economic guards.
  4.  **Canonical R stays readable.** It is the normative oracle, so it
      is the version people read: plain vector code over cleverness. A
      later compiled path may be dense; the R path stays explainable.
  5.  **Small stages with explicit inputs and outputs.** Each stage
      takes the carrier and returns it; no hidden mutation across
      stages.
  6.  **Explain the indexing.** Every non-obvious mask, offset or
      segment expression carries a one-line comment saying why.

- **Preserve future acceleration options.** Where it also improves
  clarity, testability or current R performance, separate numerical
  operations from economic policy. Keep inputs, outputs and state
  ownership explicit. Use typed representations and preserve
  deterministic operation order. For example, keep the rule that
  determines fill order separate from the arithmetic that consumes fills
  in that order. Avoid speculative wrappers, duplicate implementations
  and restrictions imposed solely by a prospective compiler.

- **Preserve the declared window.** For a bounded indicator, start with
  the admitted observations in one isolated window and the canonical R
  calculation. Vary earlier observations while keeping that window
  fixed. Compare the final value and validity exactly on the same
  runtime. Separately append later bars and check every earlier result.
  Recursive indicators need their own seed and restart checks.

- **Check arithmetic before timing it.** Subtracting two cumulative sums
  can leave rounding errors from bars outside the window. Expanding a
  recurrence into weights can change the order of arithmetic within it.
  Exercise a constant input, a genuine small change and an exact
  threshold tie. For example, an RSI of 50 must leave `RSI > 50` false.
  Check the actual decision as well as the value. Preserve domain rules
  and valid sibling outputs. A tolerance can help quantify drift but
  cannot excuse a changed decision. Use the [indicator review
  cases](../rfc/rfc_feature_engine_stages_v0_2_3_synthesis.md#indicator-numerics)
  when changing a rolling calculation.

- **Compute at the frequency of change** (maintainer, 2026-10-30).
  Compute an expensive value at the lowest frequency at which its inputs
  can change (per run, per pulse, per fill, per event) and carry it
  forward, rather than recomputing it at a higher frequency or in a
  second consumer. Prefer hoisting or incremental maintenance where
  lifetime, ownership and memory cost stay clear. Recomputing
  deliberately is acceptable, with a stated reason, when retaining the
  result costs more: a large plane kept alive across candidates or
  replicated to workers counts against the memory budget, as do
  temporary allocations and buffers. Caching is allowed; an expensive
  cache key is not. A memo whose key costs as much as the work is a
  finding (the `canonical_json()` cache hashed every argument with
  SHA-256 to skip an encode). Code DRY means one implementation per
  concept, not one generic helper for similar-looking code; the clarity
  rule wins over shared flags. Measured cases: timestamps re-validated
  per fill, positions recomputed from lots per fill, FIFO replayed in
  fold, finalisation and every reader, unchanged state re-encoded per
  pulse, terminal recovery replaying per pulse
  (`../../../dev/spikes/json-hot-path-audit/`). A value that is the same
  on every row of a run is filled once at publish, not written per row:
  Cut 19 first wrote five mark columns on every decision row of runs
  that have no marks; it now writes them only on marked runs and fills
  the constant values once at publish on the others (LDG-3240).

- **Preserve the production rule, move the loop to compile time.** When
  a resolver is replaced, resolve each segment once at build time with
  the exact production predicate (applicability, supersession,
  precedence, stable tie order), and prove parity by comparing full
  views arm-to-arm at shuffled cutoffs rather than by re-deriving the
  rule.

- **A fast path names its canonical path, its differential and its
  exit.** A second path that answers a question the code already answers
  (a same-clock cursor beside a two-clock resolver, a sparse or
  complete-set compiler beside the per-instrument compiler, a memo or
  overlay beside a whole-prefix primitive) ships only with two things: a
  registered differential test that compares its full output with the
  canonical path over the inputs where both apply, including the
  condition that selects the fast path; and a stated removal or merge
  condition, the measurement or simplification under which it goes away
  or folds into the canonical path. The differential compares error
  behaviour, missing values and ordering as well as successful values,
  and states its numeric comparison rule (exact or a named tolerance). A
  shared production predicate shows the paths agree; it does not show
  the predicate is right. A fast path without both is an unproven
  duplicate, not an optimization. The history system’s representations
  and paths, with their oracles and conditions, are listed in
  `../ledgr_v0_2_2_spec_packet/history_representation_map.md`; a change
  that adds a history fast path or representation adds its row there.

- **Make the identity boundary explicit.** Anything that participates in
  `config_hash`, snapshot hash, or run identity is off limits to an
  optimization. Each parity comparison writes down its own exclusions:
  only fields that legitimately differ between the compared arms (store
  path, creation time, a generated ID that differs by design). A field
  that should match, such as a run ID fixed on both arms, is compared.
  Pulse plumbing R8 explicitly authorizes mode removal and its
  configuration/store identity changes; no other identity or API change
  is implied.

- **Measure before and after with the arc’s clocks.** Wall around the
  measured call in a fresh process, externally sampled peak working set,
  profiler shares as a decomposition only, and cold versus warm clocks
  kept separate. On the recorded Windows host, `Rprof()` captured about
  64% of wall time at a 10 ms interval and about a third at 5 ms,
  because of the 15.6 ms timer; scale stage seconds by wall over sampled
  time per run, not by a constant. Cold and warm clocks follow
  `../spike_protocol.md` section 10. Small-fixture numbers never appear
  in a ranking, and no manual article, vignette, or release note turns
  them into a public claim.

- **Probe before prose.** A performance claim about package behaviour
  that no probe executed is returned. The order is smallest runnable
  fork, run it, let failures generate at most ten cases, then freeze
  expected answers.

- **In the lean core.** Pass immutable references/indexes and fresh
  computed values; do not copy N-wide packets or reuse computed-output
  buffers. Write compact records carrying P3 effects; expand bounded
  committed chunks under R7-R10 and freeze recorder captures.

- **Remove work before adding machinery** (maintainer, 2026-11-14, macro
  plan WS16 point 8). Before adding a compiled kernel, a cache or a
  fast-path framework, remove the work and the abstractions that are not
  needed. Stage 2b (`../../../dev/spikes/r_floor/stage2b/README.md`)
  shows why: a plain-R loop that keeps every guarantee ran at 108 and
  345 us per pulse where the lean loop took 286 and 611. The difference
  sat in the order planner, the declared-state update and the context
  build, call wrapper and stage hand-offs, not in any guarantee. Cut 18
  then removed hand-offs and moved checks with no behaviour change.
  Compiled execution stays a WS14 decision through a focused Type 2
  review.

- **Frame size is a per-pulse cost** (Cut 19, 2026-11-15). R keeps the
  variables of a function call in an unhashed list and searches it one
  binding at a time. Closures defined inside a function, like the lean
  loop’s stages inside `lean_fold_envelope`, search that frame for every
  name they use: their own state, and every base or package function
  they call before R reaches the hashed namespaces. A name bound early
  is found quickly. A name bound late, or not bound at all (`length`,
  `is.null`, every `ledgr_*` function), passes every binding. Each
  binding added to the envelope’s frame cost about 1 us per pulse spread
  over every stage (twelve `NULL` bindings: 12.4 us per pulse on 20 x
  23,400; 3.3 us when bound first, where only names outside the frame
  pass them;
  `../../../dev/lean_core/parity/evidence/cut19/s3env/stages.R`). The
  scratch demo `s3env/frame_demo.R` times a small closure that reads one
  frame variable and calls two base functions: about 310 ns per call
  with no extra bindings, 2,220 ns with 140, and 360 ns at any count
  when the frame is hashed. Keep the frame small. Group related state in
  one environment rather than adding bindings, as Cut 19 did for slice
  3, or use the hashed-frame pattern below.

- **The hashed-frame pattern** (maintainer, 2026-11-16; Cut 20,
  `dev/lean_core/loop.R`, interface Section 19.12). A large envelope
  whose stages run per pulse keeps its body as an ordinary function but
  runs it in a hashed environment (the compile call is shown without the
  `topLevelEnvironment` workaround below):

  ``` r
  lean_envelope_code <- compiler::compile(body(lean_fold_envelope_plain),
                                          env = environment(lean_fold_envelope_plain))
  lean_fold_envelope <- function(execution, output_handler) {
    if (.lean_debug) return(lean_fold_envelope_plain(execution, output_handler))
    eval(lean_envelope_code, new.env(hash = TRUE, parent = environment()))
  }
  ```

  The body is compiled once, so its stage functions stay byte-compiled.
  The parent is the call frame, so the arguments resolve as before. A
  lookup in the hashed environment costs the same at any number of
  bindings. In the spike (`../../../dev/spikes/hashed_frame/`), the
  pulse loop dropped by 40 to 47 us per pulse, 7 to 17% on the four
  comparison shapes, with identical results on 54 gate workloads with
  debug off and on.

  - Use it for a function whose frame holds many bindings and whose
    nested closures run per pulse, fill or event. A small function gains
    nothing.
  - Inside the evaluated body, `on.exit()` is registered on the eval
    context and runs when that context exits, normally or during
    unwinding; `return()` exits that eval context, and the wrapper
    returns its value. Do not use `missing()`, `sys.call()`,
    `sys.function()`, `match.call()`, `nargs()` or `parent.frame()`
    directly at the body’s top level. Ordinary calls and lexical `<<-`
    updates from nested stage closures retain their intended state
    semantics. A nested function still has its own function frame, but
    code inspecting its caller, including a helper called from the
    body’s top level, can observe the hashed environment and eval
    frames. Top-level `stop()` and `rlang::abort()` can consequently
    record a different condition call; rlang backtraces and caller
    environments are not identical. Audit any value that retains a call
    or environment before treating it as a compared or persisted result.
    A static scan for the six calls does not prove those indirect cases
    (`../../../dev/lean_core/parity/hashed_frame_witness.R`, part C,
    records the differences).
  - With the debug flag on, the envelope runs as the plain function.
    Then `debug()` and `debugonce()` step through it, and every parity
    run covers both forms: hashed with debug off, plain with debug on. A
    test-only adapter also runs the hashed body with the debug
    assertions on, since a fault only the hashed code has passes both
    normal modes (Cut 20 cut review R1). With debug off, the call stack
    shows two extra `eval()` lines; the stages and the envelope’s state
    stay reachable from `traceback()` and `recover()`
    (`../../../dev/spikes/hashed_frame/debug_probe.R`).
  - `compiler::compile()` called while `sys.source()` runs refuses a
    namespace above the target environment. Clear the
    `topLevelEnvironment` option for that call.
  - The wrapper keeps the seat’s name, so installs and identity checks
    are unchanged; tools that read the envelope’s body, or text edits to
    it, name the plain function.

- **Fast-path gates test plain character source operands** (Cut 17,
  2026-11-14). A fast path that replaces `setdiff()`, `union()`,
  `intersect()` or `match()` with index logic or `collapse::fmatch()`
  runs only when every operand it receives from a caller is a plain
  character vector: `is.character()` and no attributes. Test the source
  operand, not a value derived from it: a derived value can lose a
  matrix’s dimensions or hide a classed `names()`. Uniqueness comes from
  a check already made on that value (`anyDuplicated()` at entry).
  Everything else keeps the base operation, which dispatches through
  `mtfrm()` for classed objects. Strings marked `"bytes"` are plain, but
  `fmatch()` refuses them where `match()` accepts them. Ledgr’s own
  universe is trusted: it is not rescanned for encodings on every call;
  only caller operands are. Each of the close review’s three correction
  rounds found one more operand gated on a derived value
  (LDG-3232/3233).

- **Exact by construction: a plain accept path, the rest delegated**
  (Cut 18, 2026-11-14). A lean replacement for a package check accepts
  only the plain common input, returns the package function’s value
  there, and sends every other input to that package function. The
  package function keeps every refusal with its class, message, payload
  and precedence. Values that cannot change during the run (a universe
  predicate, a resolver’s identity, the state’s declared names) are
  evaluated once at setup. With debug on, every result is compared with
  the package function’s on every pulse. This is the general fast-path
  rule above, with the canonical path kept as the fallback;
  `../ledgr_v0_2_3_spec_packet/lean_core_interface.md` Section 19.10
  lists each replacement, its accept path and its fallback.

## Reference Costs

What common operations cost per call, measured 2026-11-03
(`../../../dev/bench/v0_2_3_r_cost_reference/`, which holds the full
tables of 138 operations and 53 base/collapse pairs). The scale to keep
in mind: at 1,260 pulses, 1 us per pulse costs 1.3 ms per run and 1 ms
per pulse costs 1.3 s. A full 500 x 1,260 fill-heavy run is about 7 ms
per pulse. The numbers are isolated warm-cache medians on the maintainer
host; read them as lower bounds and orders of magnitude.

| operation (500 instruments unless stated)                     | us per call |
|---------------------------------------------------------------|------------:|
| epoch compare `e1 <= e2`                                      |        0.08 |
| POSIXct compare `t1 <= t2`                                    |         6.9 |
| `as.numeric(<POSIXct>)`                                       |        0.41 |
| `format(<POSIXct>)`, one value                                |        13.6 |
| `ledgr_utc()` on one ISO string                               |         228 |
| `env[[id]]` in a hashed environment                           |        0.07 |
| `match(id, ids)`, one id                                      |         1.5 |
| `match(ids, ids)`, 500 ids                                    |         6.1 |
| `collapse::fmatch(ids, ids)`, 500 ids                         |         2.0 |
| `setdiff(ids, other)`                                         |        24.8 |
| empty closure call / create a closure                         | 0.05 / 0.02 |
| S3 dispatch via `UseMethod`                                   |         1.3 |
| `match.arg()` / `tryCatch()`                                  |   3.0 / 3.0 |
| `vapply()` or `lapply()` over 500 with a closure              |   about 150 |
| `for` loop with 500 scalar writes                             |          32 |
| `sort(ids)`, locale default                                   |         782 |
| `order(ids, method = "radix")`                                |          20 |
| `data.frame()` 500 x 9 / `tibble()` 500 x 9                   |   212 / 768 |
| `structure(<list>, class = "data.frame")` / `collapse::qDF()` |   2.1 / 1.7 |
| `df[rows, ]`, 54 of 500 rows                                  |          33 |
| `ledgr_canonical_json_encode()`, small fill record            |          21 |
| yyjsonr encode, small fill record                             |         2.0 |
| DuckDB `dbAppendTable()`, 54 or 500 rows                      | about 6,000 |
| DuckDB one-row parameterised insert                           |         884 |

**Base or collapse.** Every collapse call carries about 2 to 2.5 us of
fixed overhead (generic dispatch and argument handling), so the choice
depends on the operation:

- Use collapse for matching, sets, grouping, ordering and frames at any
  size: `fmatch()` (3 to 4x faster than `match()`), `%iin%` and `%!in%`
  (2 to 3x), `a[a %!iin% b]` for `setdiff()` of unique ids (4 to 6x),
  `fnunique()` (6 to 9x), `fsum(x, g)`, `fbetween()` and `fwithin()`
  (1.6 to 12x over `tapply()`, `rowsum()` and `ave()`), `qF()` (13x over
  `factor()`), `qDF()`, `ss()` and `rowbind()` (4 to 100x), and
  column-wise `fmax()` and `fcumsum()` on matrices (7 to 15x over
  `apply()`).
- Keep base for elementwise arithmetic and simple reductions on
  instrument-axis vectors: `sum()`, `max()`, `cumsum()`, a lag or a
  difference on 500 elements are 2 to 6x faster in base, and `x[lgl]` is
  faster in base at both 500 and 5,000. The two cross over around 5,000
  elements.
- In-place writes (`setv()`, `setop()`, `%+=%`) are at most 2.7x faster
  per call at these sizes; their reason is no allocation across pulses,
  not speed per call.
- Never order ids with the locale default. `order(ids)` and `sort(ids)`
  are 40 to 64x slower than `radixorder()` or `order(method = "radix")`
  and depend on the session locale.

**Lean-loop mechanisms.** What the loop’s own machinery costs, measured
2026-11-12 in the skeleton-floor spike
(`../../../dev/spikes/skeleton_floor/README.md`, compiled, P-cores), in
nanoseconds per operation, independent of vector length from 1,000 to
100,000 elements. The `<<-` prices were taken in the envelope’s frame of
that time, so they include its name lookups (see “Frame size is a
per-pulse cost”).

| mechanism | ns per operation |
|----|---:|
| local write | 50 |
| empty function call | 50 to 100 |
| `<<-` element or column write (does not copy) | 300 to 400 |
| `<<-` matrix-row write | 600 |
| list hand-off between stages | 400 |
| hook call | 400 |
| `tryCatch()` with a prebuilt handler / with none | 3,350 / 1,100 |
| `withCallingHandlers()`, same handler | 950 |
| one `tryCatch()` around a whole loop, per iteration | about 100 |
| `e$x[[j]] <- v` into a vector held in an environment (copies) | 1,400 / 18,000 / 118,000 at 1,000 / 10,000 / 100,000 |

The whole skeleton (state containers, stage functions, hand-offs,
recording, hooks) cost 26 to 63 us per pulse above the R floor, 12 to
19% of the lean loop at that time; running the body in one frame instead
of named stages saved 13 to 21 us, which is the price of the required
stage functions, not a proposal to drop them.

## Sealed Snapshot Guarantee Graph

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

The optimization rule is not “skip validation.” It is “do not pay twice
for the same established fact.” The snapshot contract already defines a
trust boundary: adapters normalize untrusted inputs, sealing validates
canonical tables and binds them to a hash, and loading plus the
execution-mode guard accepts that immutable artifact for a specific
consumer. Hot paths start after that boundary.

```mermaid
flowchart TD
  U[External or untrusted input]
  A[Adapter normalization and input validation]
  P[Canonical snapshot tables]
  S[Seal-time validation]
  H[Snapshot hash and SEALED status]
  G[Load and execution-mode guard]
  T[Trusted normalized primitives]
  C[Consumer transformation]
  D[Validate only the new derived property]

  U --> A --> P --> S --> H --> G --> T --> C --> D

  S --> R[Referential integrity]
  S --> W[Whole-second timestamps]
  S --> O[OHLC consistency]
  H --> I[Immutable hash-bound identity]
  G --> M[Mode-specific facts and membership accepted]

  R --> T
  W --> T
  O --> T
  I --> T
  M --> T
```

In the lean core, node D (“Validate only the new derived property”) is
“External entry check, R3 guard, or internal tests/debug”.

The graph is a dependency graph, not a claim that sealing proves every
useful property. A consumer may rely on a guarantee only when every
upstream edge was actually traversed. A raw data frame, an unsealed
table, a connection opened without the required verification, or values
returned by arbitrary user code do not inherit sealed-snapshot trust by
resemblance.

An internal helper that remains callable with arbitrary, unguarded
objects must still fail closed on impossible states such as aligned `NA`
timestamps. Trusting the sealed path removes repeated data-scale
normalization; it does not license turning a defensive validator into a
fail-open one. In the lean core, untrusted entry helpers fail closed;
trusted internal helpers need not retain production defensive assertions
under R1. Preserve sealing, hash verification and R3 refusals. Direct
epoch comparison is also stricter than whole-second string formatting
for sub-second values. That is harmless only after the seal’s sub-second
rejection has actually been traversed, or when the stricter behavior is
bound deliberately.

| guarantee available after the guarded sealed boundary | established by | downstream consequence |
|----|----|----|
| canonical snapshot identity is immutable and hash-bound | seal plus snapshot-hash verification | reuse the stored hash; do not rehash the run window |
| bar timestamps are non-missing POSIXct UTC whole seconds | `TIMESTAMP NOT NULL`, adapter normalization, seal sub-second rejection, and load guard | compare instants directly; do not format every timestamp back to ISO text |
| every bar instrument exists in the snapshot instrument table | seal referential-integrity check | do not repeat the same join-based existence scan in each feature or pulse |
| OHLC rows satisfy the canonical bounds | adapter and seal OHLC checks | indicators and the fold consume numeric columns without per-window OHLC revalidation |
| accepted availability facts satisfy their normalized structural rules | fact normalization, seal validation, and execution-mode guard | compile planes and cursors from the accepted facts; do not rerun pairwise family validators per view |
| artifact contents match the accepted sealed snapshot | hash verification where the workflow requires it | build transient matrices, vectors, and indexes as disposable representations outside identity |

Properties *not* implied by sealing remain the consumer’s
responsibility:

- SQL row order, unless the query has an explicit `ORDER BY`;
- a dense instrument-by-pulse rectangle;
- complete coverage of a requested scoring or warmup window;
- the absence of expected-session gaps in a sparse availability-aware
  run;
- feature stability or sufficient lookback for a particular definition;
- parity after a join, alignment, padding, imputation, or synthetic-row
  step; and
- validity of values produced by strategy or user feature code.

For example, a dense sweep must still prove that every selected
instrument has the same pulse axis. It should derive the reference axis
once and compare the trusted POSIXct or numeric epoch vectors.
Reformatting all 630,000 timestamps to strings does not strengthen the
coverage proof; it repeats normalization that the sealed boundary
already paid for. The reviewable setup/orchestration note in the active
v0.2.0.1 packet records that exact recurrence and keeps its performance
numbers non-binding until independent review.

For lean-core internal transformations this dependency declaration names
unit-test/debug guarantees, not additional runtime validators.

When adding a validator, write its dependency declaration before its
loop:

1.  Which upstream boundary established each input guarantee?
2.  Which transformation could have invalidated one of them?
3.  What new property does this validator establish?
4.  Which downstream callers may now rely on that property without
    checking it again?
5.  Is the proof vectorized or grouped over the complete collection
    rather than repeated per element, pulse, feature, or instrument?

This guarantee ledger belongs in design and review prose today. If the
same dependency is repeatedly rediscovered, promote it into a named
internal type, constructor, or guard whose output makes the trusted
state explicit; do not add a boolean flag that callers can assert
without traversing the boundary.

## Scope Guards

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

This style does not license a package-wide collapse rewrite, a second
execution engine, parallel pulse execution, durable expanded matrices,
or a change to availability policy, schema, or public API. It does not
turn cold-path data frames (configuration, printing, one-off readers
over small tables) into debt. It applies to code whose iteration count
grows with bars, fact rows, instruments x pulses, events, diagnostics,
or candidates, on ingest and seal, the fold, hydration, finalisation,
and result readers. Pulse plumbing R8 explicitly authorizes mode removal
and its configuration/store identity changes; no other identity or API
change is implied.

## Implementation Trace

### Data Structures

- **Typed column chunk (production).** An environment holding 22
  preallocated vectors of `chunk_rows` (default 4,096): character for
  ids, stages, reasons, and JSON; integer for sequences and ages;
  numeric for targets, quantities, and prices; POSIXct for timestamps. A
  fill index `n` and the closures `append`, `flush`, `drain`
  (`R/availability-diagnostic-writer.R:100-175`). `flush()` manifests
  one `data.frame` and hands it to `write_run_diagnostics()`, which
  still owns the transaction and the write-time
  `MAX(diagnostic_seq) + 1` renumbering.
- **Instrument key.** A stable-sorted character vector of every id any
  fact or the configured universe names, built with
  `ledgr_availability_stable_ids()` (`R/availability-provider.R:9-13`);
  all planes are indexed by position in it
  (`R/availability-provider-prepared.R:172-181`).
- **Membership plane (production).** Headers in the resolver’s
  processing order with eligibility times
  `max(effective_from, knowledge_time)`, per-header member index sets,
  an eligibility order and its sorted times for the advance-only cursor,
  and interval assertions as flat `start`, `end`, `member`,
  `instrument index` vectors
  (`R/availability-provider-prepared.R:23-96`).
- **Segment table (production).** For status and lifetime: per
  instrument, boundary times and resolved integer codes laid out as flat
  vectors with `off` and `cnt` per instrument (CSR), values resolved at
  compile time by the production rule; one cursor vector `cur` over all
  instruments (`R/availability-provider-prepared.R:98-165`).
- **Event buffer (v0.2.0.1; superseded).** At v0.2.0.1 the durable
  handler used `collapse::setv` for numeric, integer, and POSIXct fields
  and base replacement for character fields
  (`R/backtest-runner.R:379-394`), and the sweep memory handler’s
  character and list columns copied on write (`R/sweep.R:1576-1584`).
  The 2.1.8 floor and the v0.2.3 single output handler
  (`R/fold-event-buffer.R`) replaced both; the current rule is “Write by
  index into preallocated typed buffers”.

### Code Anchors

| boundary | anchor |
|----|----|
| column-buffer write rule | `../ledgr_v0_1_8_9_spec_packet/v0_1_8_9_spec.md` section 3.1 |
| diagnostic block constructor and typed writer | `R/availability-diagnostic-writer.R:42-175` |
| fold writer construction, per-pulse append, and final drain | `R/fold-engine.R:318-337`, `:1019` |
| production provider build boundary | `R/availability-provider.R:208-246` |
| retained public membership inspection resolver | `R/availability-provider.R:51-176` |
| prepared membership, segments, cursors, and provider | `R/availability-provider-prepared.R:23-323` |
| execution view per actionable target | `R/availability-economics.R:225-251` |
| valuation marks per instrument | `R/availability-economics.R:16-31` |
| grouped conflict sweeps and status hybrid | `R/availability-facts.R:1297-1476`; called at seal from `R/availability-persistence.R:432-450` |
| complete-set validation before membership bypass | `R/availability-persistence.R:193-303` |
| per-bar timestamp loop | `R/availability-ingest.R:200-206` |
| fact payload per row, repeated per assert | `R/availability-facts.R:775-800`, `:931-966` |
| availability equity-prefix merge and atomic commit | `R/run-finalize.R:236-422`, invoked at `:654` |

### Lookup And Dispatch Mechanisms

- **Cursor advance.** For a cutoff no earlier than the last one, each
  instrument’s `cur` moves forward while the next boundary is at or
  below the cutoff; the loop is vectorised over instruments and usually
  runs zero or one iteration per pulse
  (`R/availability-provider-prepared.R:132-148`).
- **Re-seek.** For a cutoff earlier than the last one, a single
  vectorised count of boundaries at or below the cutoff per CSR block (a
  cumulative sum over the flat vector and a difference at block edges)
  resets every cursor at once; headers use `findInterval()` over their
  sorted eligibility times.
- **Membership from the eligible set.** The last eligible complete
  header resets state; every eligible header at or after it contributes
  its set; interval assertions override per id with the last applicable
  one winning (`!duplicated(fromLast = TRUE)`), which is the production
  precedence.
- **Production dispatch.** `ledgr_availability_provider_build()` has one
  path: the prepared provider. The spike option, arm stamps, full
  data-frame provider, scalar diagnostic construction, and row-list
  writer do not ship.
- **Identity.** The production parity comparison excluded exactly the
  top-level creation time and the two embedded store locators. Run IDs,
  `archived_at_utc`, `config_hash`, and every other persisted field were
  compared. The optimized representations remain outside identity.

### Edge Cases

- `collapse::setv()` on character vectors under collapse 2.1.7 can skip
  the generational write barrier, so the arc kept character writes on
  base replacement. The floor is now 2.1.8, which fixed this: character
  and list columns use `setv()` (list columns with `xlist = TRUE`).
  Numeric, integer, and POSIXct writes were safe in both versions.
- `col[[i]] <- v; assign(name, col, envir)` on a character column copies
  the whole buffer when the vector is shared. Write environment-held
  buffers through `setv()` (shape 7), avoid extra references, and prefer
  block writes per pulse.
- Stable sort ties: the production lifetime resolver takes the last
  applicable row after `order(effective_from, knowledge_time)`, whose
  ties follow input row order, and the DuckDB read orders rows by
  `effective_from, knowledge_time, fact_id`. A compile step must rank
  rows by the same key plus original row index, or parity fails only on
  ties.
- A cutoff exactly at a boundary: effective and knowledge times are
  inclusive, `effective_to` is exclusive; segments start at
  `max(effective_from,   knowledge_time)` and end at `effective_to`.
- Fixed-universe configs (`universe_rule` NULL) return the configured
  ids in configured order, not stable order; membership-rule universes
  return stable-sorted members.
- Interrupted-then-resumed availability-aware runs merge the prior and
  current fold-supplied equity into one exact achieved prefix before the
  terminal status changes (`R/run-finalize.R:236-422`, `:654`). Dense
  runs retain full recomputation. Missing, duplicate, foreign, or
  conflicting rows fail before destructive replacement.
- `ledgr_facts()` refuses two membership families on one universe, so
  snapshot lists and interval assertions for the same universe cannot be
  mixed in one bundle.
- Parallel workers receive the source path and `.libPaths()` only; an
  option-selected seam is not propagated to `mirai` workers
  (`R/parallel-workers.R:289-308`).

### Hot And Cold Paths

| runs | shape to avoid | shape to use |
|----|----|----|
| once per snapshot (ingest, seal) | per-bar loops; per-row JSON; O(n^2) validators; per-assert rehash | vectorised column calls; `unique()` then `match()`; sort-and-sweep; cached family hashes |
| once per run (provider build, hydration) | per-instrument data-frame subsets and window frames | one `split()` or `match()` into planes; series functions on whole vectors |
| per pulse (fold) | per-instrument resolver calls; one-row frames; list appends; `execution_view()` per target | cursor reads; block writes into typed chunks; one `execution_view()` per pulse |
| per fill | character or list column copy | in-place typed writes; batch fills |
| per reopen (results, explain) | per-timestamp DB queries; per-event JSON replay | one query, `cumsum` and `findInterval` |
| per candidate or fold (sweep, walk-forward) | per-row tibbles and full-table filters | column-wise construction; `split()` once |

### Concrete Examples

Per-element timestamp handling versus the vectorised call it already
had:

``` r
# before: 426,191 iterations, about 17 s
for (i in seq_along(x)) out[[i]] <- tryCatch(ledgr_fact_time(x[i], "ts_utc", allow_missing = TRUE)[[1L]], error = function(e) NA)
# after: 0.02 s, valid only when x is already adapter-normalized
out <- ledgr_fact_time(x, "ts_utc", allow_missing = TRUE)
```

The two are not equivalent on arbitrary input. The loop turns each
failing element into `NA`. The vectorised call aborts the whole vector
on an unparseable string or a sub-second value (`ledgr_fact_time()`,
`R/availability-facts.R:1671-1697`). The rewrite is correct here because
adapter normalization already guarantees parseable whole-second values;
on untrusted input, find the failures explicitly before the vectorised
call rather than assuming the same per-element behaviour.

A quadratic validator versus a grouped, state-aware sweep (membership
shown; the same shape applies to status with one running maximum per
status value, grouped by instrument, source, and precedence, and with
superseded pairs exempted before the sweep):

``` r
# before: 459 million pair checks at 30,300 rows
for (i in seq_len(n - 1L)) for (j in seq.int(i + 1L, n)) if (same_scope(i, j) && opposing_state(i, j) && overlap(i, j)) abort()
# after: O(n log n); half-open [from, to), NA end = open; only opposing states conflict
o <- order(instrument_id, universe_id, effective_from)
from <- as.numeric(effective_from)[o]
end <- ifelse(is.na(effective_to), Inf, as.numeric(effective_to))[o]
state <- member[o]
scope_start <- c(TRUE,
  instrument_id[o][-1L] != instrument_id[o][-length(o)] |
    universe_id[o][-1L] != universe_id[o][-length(o)])
group <- cumsum(scope_start)
conflict <- unlist(lapply(split(seq_along(o), group), function(g) {
  prev_true <- c(-Inf, head(cummax(ifelse(state[g], end[g], -Inf)), -1L))
  prev_false <- c(-Inf, head(cummax(ifelse(!state[g], end[g], -Inf)), -1L))
  from[g] < ifelse(state[g], prev_false, prev_true)
}), use.names = FALSE)
if (any(conflict)) abort("Membership facts cannot assert incompatible overlapping states.")
```

Because rows are visited in start order, a row overlaps an earlier
opposing row exactly when its start lies before that row’s end, which is
the same half-open test the pairwise loop applied; equal starts and
nested intervals fall out of the running maximum. Set-backed rows enter
this sweep unless a prior setwise validation has confirmed their
persisted shape.

One diagnostic block per pulse versus one frame per instrument:

``` r
# before: for (id in context_ids) append_diagnostic(diag_row(...))   # 505 one-row frames per pulse
# after: writer$append_block(ts, context_ids, reason, reasons, target, ...)  # 22 vectors of length 505, one setv per column
```

## Maintainer Checklist

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

- Does any loop’s iteration count grow with bars, fact rows, instruments
  x pulses, events, diagnostics, or candidates? If so, what does one
  iteration do, and does a vectorised form exist?
- Which upstream boundary already validated these values, and is this
  code proving a new property or paying again for an old one?
- Is this an external-entry check, an R3 product refusal or a debug-only
  internal assertion, and which module tests cover its property?
- Is any POSIXct value being formatted merely to compare, order, group,
  join, or align it? If so, keep it as POSIXct or an epoch vector.
- Does any code that runs per pulse, fill or event touch POSIXct,
  POSIXlt or timestamp text, even once on a scalar? Which prepared epoch
  replaces it?
- Does kernel code read anything from `ctx` or another strategy-facing
  value? Which packet, carrier or axis field should it read instead?
- Does a per-pulse path call a normaliser or validator on values a
  boundary already accepted?
- Does the change add a private hot-path field? Which product code reads
  it, or is a test its only reader?
- Is state inside the fold held in typed vectors, matrices, or segment
  tables with cursors, and do frames appear only at boundaries?
- Are per-row writes by index into preallocated buffers, with no append?
- Who owns each buffer written by reference? Can a strategy, a published
  result, a retained diagnostic frame or another candidate still hold a
  reference to it?
- Does any JSON encode or parse run once per pulse, fill or event? If
  so, which typed vector replaces it?
- Inside the loop, does any data frame, per-element list, S3 object,
  POSIXct conversion or name match appear? Which position, mask or typed
  column replaces it?
- Could a clean-context reader explain each changed stage from its code
  and the carrier contract alone? Are ID/position conversions confined
  to the named boundary helpers, and is every non-obvious index
  expression commented?
- Is any value computed at a higher frequency than it changes, or
  computed again by a second consumer? Is a cache standing in for
  hoisting?
- Is any value computed on a hot path never read on the common branch?
- For a bounded feature, do the isolated window, scalar reference and
  prepared series agree across different earlier histories? Can rounding
  change a threshold comparison, the validity of a cell or a fill?
- Does the change add a second path to an answer the code already
  computes? Name its canonical path, its registered differential test
  and its removal or merge condition. Does it add an availability/dense
  branch? The codebase census check refuses a mode-branch site missing
  from its committed record.
- Does the change keep identity, schema, view shape, and reason
  vocabulary unchanged, and does the parity harness compare full outputs
  arm-to-arm with locators excluded explicitly?
- Which clock is the number: cold end to end, or warm iteration over a
  reused snapshot? Is the profiler share labelled as a decomposition?
- Lean core: could unneeded work or an abstraction be removed before
  this kernel, cache or fast path is added?
- Lean core: does the change add bindings to a large frame whose
  closures run per pulse? Can the state join an existing environment, or
  does the frame run hashed?
- Does a set-operation or `fmatch()` fast path gate on every caller
  operand being plain character (`is.character()`, no attributes),
  tested on the source operand rather than a derived one?
- Does a lean replacement accept only a plain input and send every other
  input, and every refusal, to the package function it replaces?
- Is a value that is the same on every row of a run written per row?

## Source Links

- `../ledgr_v0_1_8_9_spec_packet/v0_1_8_9_spec.md` (column-buffer write
  rule)
- `../audits/fold_path_hotpath_audit.md`
- `../collapse_optimization_map.md`
- `../rfc/rfc_collapse_primitive_internals_v0_1_9_synthesis.md`
- `../rfc/rfc_availability_hot_path_representation_v0_2_0_x_seed_v2.md`
  (section 8, proposed engineering rule)
- `../rfc/rfc_availability_hot_path_representation_v0_2_0_x_spike_charter_v2.md`
  and its evidence reviews
- `../rfc/rfc_availability_hot_path_representation_v0_2_0_x_provider_spike_charter_v2.md`
  and its evidence review
- `../../../dev/spikes/availability-hot-path-representation/spike_inventory.md`
- `../../../dev/spikes/availability-provider-preparation/spike_inventory.md`
- `../../../dev/spikes/snapshot-sealing/loop_audit.md`
- `../ledgr_v0_2_0_1_spec_packet/setup-orchestration-optimization-note.md`
- `../spike_protocol.md` (sections 1, 3, 4, 10)
- `../ledgr_v0_2_2_spec_packet/history_representation_map.md` (history
  representations, fast paths with their differential oracles and
  removal conditions, and the execution-mode branch census; Cut 16
  decision 17)
- `performance_arc_v0_1_8_x.qmd`, `benchmark_methodology.qmd`,
  `execution_fold_core.qmd`
- Lean-core findings (2026-11-16 update):
  `../../../dev/spikes/skeleton_floor/README.md`,
  `../../../dev/spikes/r_floor/stage2b/README.md`,
  `../../../dev/spikes/hashed_frame/closeout.md`,
  `../../../dev/lean_core/parity/evidence/cut19/` (`s3env/`, `timing/`),
  `../../../dev/bench/v0_2_3_helper/`,
  `../ledgr_v0_2_3_spec_packet/lean_core_interface.md` Sections
  19.10-19.11, and the LDG-3232/3233, LDG-3234/3235 and LDG-3240
  evidence in `../ledgr_v0_2_3_spec_packet/tickets.yml`

## Where Next

Read `performance_arc_v0_1_8_x.qmd` for the release-by-release record
and `benchmark_methodology.qmd` for what a benchmark row may claim. The
provider, diagnostic block, and conflict sweeps are now production code.
The next measured warm lane is valuation; the remaining ingest
observations and any broader loop cleanup stay profile-triggered rather
than becoming a census rewrite.
