# ledgr v0.2.3 Macro Plan

**Status:** Accepted by the maintainer on 2026-10-28 (revision 8, written by
Claude and amended by the maintainer). It is the within-release order for
uncut work. Revision 2 applies
the [Type 2 review](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/macro_plan_review.md) (RESTRUCTURE) as dispositioned in
the [response](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/macro_plan_response.md), the maintainer's scope answers of
2026-10-28 (Section 6) and the release-process proposal of the same day.
Revision 3 records the accepted typed-accounting synthesis of 2026-10-29 and
moves WS8 into one ordered cut with WS7 after execution-core consolidation.
Revision 4 records the maintainer's 2026-10-29 fold-carrier amendment: the
dense oracle now precedes a focused design and implementation of common typed
stage carriers, which precedes removal of the second execution path.
Revision 5 records the maintainer's 2026-10-31 performance-convergence
amendment: the post-consolidation peer record now leads to one bounded,
evidence-driven optimization cut when the finished core misses its targets.
Revision 6, accepted separately by the maintainer on 2026-10-31 before this
cut was drafted, records the peer-scaling amendment: warm
book lifecycle, real parameter grids, worker-level candidate batching and
feature preparation become named evidence instead of being hidden inside
setup or strategy time.
Revision 7 records the maintainer's 2026-11-01 WS4b decisions after Cut 5:
the implied bar-native pulse clock, strict dense coverage, removal of the
exported `ledgr_backtest()` constructor and one structured final-pulse
non-execution diagnostic, plus the Option B rule that a fixed basket is the
full-membership, always-tradable, never-stale case of the canonical substrate.
Revision 8 records the maintainer's 2026-11-02 entropy amendment: a hot-path
ban-list test that may only shrink (rule 17), and one holistic review of the
core and the test suite with two subtraction cuts (WS14a) between the
WS7/WS8 cut and the WS14 measurement.
Revision 9 records the maintainer's 2026-11-03 acceptance of the per-pulse
durable records synthesis: pulse-level resume is retired, the logical
decision trace stays exact with physical compression only by exact
reconstruction, and the work joins the ordered WS7/WS8 cut as WS15.
Revision 10 records the maintainer's 2026-11-03 acceptance of Cut 11:
workstreams 23, 24 and 25 own macro WS7, WS8 and WS15 in that order, with
LDG-3200 freezing the shared trace before any reader change. tickets.yml now
solely governs their implementation sequence.
Revision 11 records the maintainer's 2026-11-03 acceptance of the lean fold
core synthesis with its amendment: a lean core grows under `dev/lean_core/`
as WS16 after the WS7/WS8/WS15 cut, WS14a's product subtraction cut becomes
the atomic switch cut, and there is no cap.
Revision 12 records the Cut 12 routing (accepted 2026-11-06): workstreams 26, 27 and 28 own
WS16's first checkpoint (interface table and stage recorder, FIFO kernel,
memory preparation), measured from the d5b3a151 pin. The maintainer accepted
the cut on 2026-11-06.
Revision 13 records the
[lean core pulse plumbing synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md),
accepted by the maintainer on 2026-11-06 after the Type 1 final review
(PASS_AFTER_PATCHES, patches applied in 0f531a04): its Section 6 amends rules
15 and 16, WS16, WS14a and WS14 for the pending WS16 lean core only, with
local notices at each amended section.
Revision 14 records the maintainer's 2026-11-14 sequencing for WS16 (point 8
of the compact-state loop): R-floor stage 2b, then a lean-orchestration
simplification cut on `dev/lean_core/`, then slices 3-5 and the switch;
package simplification stays in WS14a after the switch, and the standing
instruction to remove work and abstractions before adding compiled kernels,
caches or fast paths.
Revision 15 records the maintainer's 2026-11-14 decision (Cut 18,
`amendment_lean_owned`): fold-only package checks and computations the lean
loop calls per pulse may be reimplemented in the lean core before the
switch, and the switch cut's resulting obligations are listed under WS14a,
"Lean core switch".
Revision 16 corrects that entry (maintainer, 2026-11-14, after workstream
36's close review round 1): the replaced package functions remain the
lean checks' fallback and differential oracle; a deletion-readiness audit
classifies each fallback dependency before the switch.
Revision 17 records the maintainer's 2026-11-27 direction on portfolio
transition policies: extend the existing U2 and U3 design scenarios and the
post-switch sweep-architecture seed's design inputs, without adding a
workstream or authorizing a learning framework or session API.
Revision 18 records the switch closed (Cut 28, workstreams 48 and 49): the
lean core is the package's one fold engine and the old fold is deleted. The
WS14a test cut is next, then the product cleanup cut, then WS14.
Revision 19 records the maintainer's 2026-12-02 routing of the test-lanes
RFC: the WS14a governance chore becomes a small governance cut that also
implements that RFC's accepted synthesis, after the product cleanup cut and
before WS14.
Revision 20 records the maintainer's 2026-12-02 decision on the size of the
suite after Cut 29: Cut 29 closes as ticketed, and a second test cut with a
keep-list (default delete) follows the product cleanup cut and precedes the
governance cut.
Inputs: the roadmap and the [inventory reconciliation](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/inventory_reconciliation.md).

**Release goal:** a coherent, readable path from declared features to
portfolio targets and inspectable results, on one consolidated and faster
execution core, with the debt deferred to this release paid and a release
process that certifies one candidate once.

This plan records dependency order and workstream boundaries. It does not
override contracts or accepted RFCs and authorizes no production change. Once
a cut is accepted, `tickets.yml` alone sequences it. Inventory IDs (C1, X3,
...) refer to the reconciliation.

## 1. Planning rules

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

1. **Two tracks.** Decided work is implemented now; the remaining RFCs run
   beside it. A design finishes before the code it governs, not before all
   code.
2. **Measure, cut, review, implement.** Each implementation workstream
   measures its baseline, writes its cut, gets a Codex cut review, then
   implements. Close reviews walk the seven optimization antipatterns and
   record an end-to-end timing.
3. **Hard edges are labelled.** Section 2 marks each edge as a technical
   prerequisite, a binding constraint, an evidence prerequisite or a
   preference. Only the first three block.
4. **Oracles before deletions.** Current native outputs are recorded before
   any handler or engine code changes. Dense-mode removal is checked against
   the peer suite's dense parity lane, those outputs and the frozen v0.2.2
   real-data reference.
5. **Identity is recorded per cut.** Each cut states its impact on snapshot
   content identity, run configuration identity and the store format
   fingerprint, and refuses incompatible artifacts when it lands. No reader
   keeps an old store usable. Development uses fresh fixtures; the private
   Sharadar lake is rebuilt once, at the final format/data freeze after the
   last identity-changing cut.
6. **Every cut is release-ready.** Each cut records its release-impact class
   (product tests, documentation, schema/identity, dependencies, performance
   records, none) and updates tests, examples, teaching and `NEWS.md` in the
   same cut.
7. **Teaching is acceptance.** The strategy API is accepted when its pattern
   article executes and every example passes the maintainer's cold read; a
   later cut that changes a taught behavior updates its example in the same
   cut.
8. **The release ends in promotion, not engineering.** A full release
   rehearsal runs before the final cut. The final cut contains only
   candidate preparation, certification and promotion; a product defect
   after certification rejects the candidate.
9. **CRAN is not assumed.** Work that only matters for the CRAN release
   (NEWS collapse, export-tiering timing) is conditional on v0.2.3 becoming
   that release (maintainer, 2026-10-28). Whether ledgr goes to CRAN at all
   is undecided (maintainer, 2026-11-26); CRAN-only work waits for that
   decision, and "after CRAN" below marks a sequence, not a commitment.
10. **Measure what is unknown, once.** Probes and spikes measure effects
    nobody knows yet. A cut cites an effect a spike already measured instead
    of measuring it again (maintainer, 2026-10-29, after cut 4).
11. **Measure while drafting the cut.** Before a cut is accepted it runs
    every oracle and checker it relies on against the unchanged base, on a
    later day than the recording when clocks can matter, and settles every
    surprise in the cut text, so implementation raises no new maintainer
    decision (maintainer, 2026-10-29, after cut 4).
12. **No separate A/A ticket.** An A/A timing run is needed only when the
    shared timing harness or the host changes; otherwise a gate's
    alternating pairs carry their own noise evidence (maintainer,
    2026-10-29, after cut 4).
13. **Proportional gates.** A timing gate covers the cells where the cut's
    changes carry real regression risk; an effect a spike already settled
    is cited, not gated (maintainer, 2026-10-29, after cut 4).
14. **No JSON on per-pulse or per-fill paths.** Fold, planning, accounting
    and reader hot paths carry typed vectors; canonical JSON is allowed only
    for identity hashing and cold, once-per-run records. A JSON encode or
    parse inside a loop over pulses, fills or events is a review finding
    (maintainer, 2026-10-30; `manual/optimization_coding_style.qmd`, Rules).
    Every cut touching those paths removes or routes the JSON it meets.
15. **Clarity is a design goal, reviewed like performance.** Representation
    changes follow the clarity rule in
    `manual/optimization_coding_style.qmd` (carrier contract, axis
    discipline, external-entry validation, debug assertions and contracted
    economic guards under R1-R5, readable canonical R, small
    explicit stages, commented indexing). The WS4a RFC includes the carrier
    contract table. The close reviews of WS4a, WS4b, WS7 and WS8 carry a
    cold-read item: a clean-context reviewer explains each changed stage
    from its code and the carrier contract alone, and a stage that cannot
    be explained is a finding (maintainer, 2026-10-30).
16. **Performance is checked at milestones, not gated per workstream.** The
    fold is rewritten across WS4a, WS4b, WS5 and WS7/WS8, so a timing or
    memory gate on one workstream measures a state the next one replaces.
    For the rest of v0.2.3, no workstream has a timing or memory gate; this
    replaces the timing parts of rules 2 and 13. Performance is checked
    against v0.2.2 after big milestones: after core unification (WS4b),
    after the WS7/WS8 cut, and at release certification, using the peer
    suite and the shared timing harness. A cut may still measure something
    to settle a design choice; that measurement is evidence, not a gate.
    Correctness oracles, cases and the real-data oracle run as before
    (maintainer, 2026-10-31, after workstream 12 timed twice). After the
    surviving core is measured, WS14 provides the one bounded response to a
    material miss; milestone deferral is not permission to ship an
    uninvestigated performance result. **WS16 is excepted (maintainer,
    2026-11-05):** speed and maintainability are the point of the lean
    core. WS16 uses frozen floor v1 and stage isolation under R11: each cut
    sets cost-above-floor budgets on both reference workloads, a pinned
    matched no-regression bar and a line budget; close reports all three,
    profile samples and subtraction; any miss is fixed or explicitly accepted.
17. **Hot-path bans are enforced by a test, not by prose.** Agents copy the
    nearest existing code more readily than they follow written rules, so
    one surviving instance of a banned pattern becomes the template for the
    next change. A test walks the call graph from the fold stage functions
    and fails on canonical JSON encode or parse, `match()`, `%in%`,
    `setdiff()`, `setNames()`, `unique()`, `data.frame()`,
    `as.data.frame()`, `rbind()` and `all.equal()` in any function reached
    per pulse or per fill. Current instances start in a recorded baseline
    that may only shrink; a new entry needs a stated reason accepted by the
    maintainer, such as the single `collapse::fmatch()` at the strategy
    target boundary (WS14, ID-matching amendment). The test lands in the
    next cut drafted after this amendment (WS6 or a chore cut), not inside
    the accepted Cut 7 (maintainer, 2026-11-02).
    **Amended (maintainer, 2026-11-02, later the same day): no enforcing
    test.** Cut 8 built the test and the maintainer withdrew it as tooling
    the WS14a test cleanup would remove again; the cut is not merged
    (branch `claude/rule17-banlist`). The bans stand and are enforced in
    review: close reviews walk the seven shapes, and code added to per-pulse
    paths may not add these calls. A one-off scan of today's instances
    (`dev/bench/v0_2_3_hot_path_scan/`, 267 calls in 186 function rows) is
    WS14a input. Read "rule-17 baseline" below as that scan, re-run by
    hand.

## 2. Dependency structure

```text
Phase A (now, parallel)
|-- A0 record current native outputs (before WS1)
|-- WS1 one output handler ................ first cut
|-- WS2 RNG reproducibility
|-- WS3 peer suite seed -> dense lane -> baseline timing on the current tree
|-- WS13 release-candidate CI RFC -> install floor -> CI jobs -> rehearsal
|-- WS9a memory and worker baselines; C3 placement RFC
|-- C4 pulse-seed counter (own Type 2 cut)
|-- RFC track: typed fold carrier, frame retirement, asset precision,
|   execution policy,
|   portfolio construction, docs roles, helper bundles, C9 mechanism,
|   typed-accounting boundary (field census, then focused RFC)
|-- WS11a H4 real-data audit; C10 census and coupling map
|-- WS5 preparation: spec cut, schema, selection, article drafts
`-- chores: roxygen pin, UX-brief reconcile, M8a, C12b,
    ledgr_utc() vectorisation (WS12)
                              |
Phase B   WS4a typed fold carrier -> WS4b minimal C1 consolidation
                              |
Phase C   WS5 runtime ---> WS6 frame retirement --.
          WS7 -> WS8 -> WS15 ordered cut ---------+--> J: disclosures,
          H10 settlement state                         pattern article,
                                                       cold read
                              |
Phase D   WS9b structural memory -> worker budgets -> H9 daemon reuse
          WS10 economics implementation (as each RFC is accepted)
          WS3 full suite timing after WS4b and WS8
          WS16 lean core under dev/lean_core/: skeleton, memory and kernel,
          then families
          completed hot-path cuts and WS16 -> WS14a holistic review -> switch
          cut (product subtraction) -> test cut (fold-core rebuild) ->
          product cleanup cut -> second test cut (keep-list) -> governance
          cut -> WS14 convergence
                              |
Phase E   WS11b C10 ADR, H1, C9   WS12 documentation and debt
          final format/data freeze -> one lake rebuild -> integrated record
          -> teaching editorial pass (after WS11b and WS14) -> rehearsal
          -> final cut: certify, promote
```

| Edge | Kind |
| --- | --- |
| A0 -> WS1 | evidence prerequisite |
| WS3 dense lane -> WS4a | evidence prerequisite: freeze both current modes before changing the common carrier |
| typed-fold-carrier RFC -> WS4a | binding constraint: the RFC fixes carrier authority, types, validation and allocation gates |
| WS1 -> WS4a | preference (less ownership conflict; the shared handler consumes the fold carrier) |
| WS4a -> WS4b | technical prerequisite: consolidate semantics only after both current modes produce the same typed contract |
| WS4b -> WS5 runtime | binding constraint: dense is frozen and synthesis D3 authorizes no new execution-mode branch |
| WS4b -> WS7/WS8 cut | binding constraint (roadmap: merge readers after one run shape) |
| accepted typed-accounting synthesis -> WS7/WS8 cut | binding constraint: the synthesis binds the authoritative fields, typed replay boundary and ordered workstreams |
| accepted per-pulse durable records synthesis -> WS15 | binding constraint: Sections 2-7 bind what runs store and how diagnostics read; one store version with WS7/WS8 |
| frozen full-trace baseline -> WS7, WS8 and WS15 | evidence prerequisite: record the canonical trace before any reader or writer in the cut changes |
| WS5 -> WS6 | technical prerequisite (synthesis D1 fixes the input layout) |
| WS5, WS6, WS7 -> J | evidence prerequisite for WS5 acceptance |
| WS9b budget decision -> H9 | technical prerequisite (inventory H9) |
| WS4b, WS5, WS6, WS7/WS8/WS15 and execution-sensitive WS10 cuts -> WS14 | evidence prerequisite: optimize the surviving core, not an intermediate representation |
| WS3 post-consolidation record -> WS14 | evidence prerequisite: the peer suite supplies the attribution and comparison |
| WS6 and the WS7/WS8/WS15 cut -> WS14a review | evidence prerequisite: review the surviving core once, not intermediate shapes |
| WS7/WS8/WS15 cut accepted -> WS16 | binding constraint: its close is the pinned reference build (lean-fold-core synthesis Q2) |
| WS16 families accepted, memory and worker evidence (WS9b) -> WS14a switch cut | binding constraint: lean-fold-core synthesis Section 5 switch gate |
| WS16 open -> execution-sensitive WS10 cuts | binding constraint: wait for the switch, or rebase and reprove the lean core after each accepted change |
| WS14a product subtraction cut -> WS14 checkpoint | evidence prerequisite: measure the core after deletion, so the optimization budget is not spent on waste |
| WS14a product subtraction cut -> test cut | binding constraint: each cut freezes the other side, so tests guard product deletions and the product guards test deletions |
| WS14a product cleanup cut -> second test cut | binding constraint: the cleanup runs against Cut 29's wider suite, and the keep-list is built on the product that survives it |
| WS14a second test cut -> governance cut | evidence prerequisite: the test rules and per-layer budgets are written from the suite that survives |
| R2 decision, WS11b and WS14 -> editorial pass -> rehearsal | evidence prerequisite: edit the documentation once, for the surviving API and core, before certification |
| WS14a product subtraction cut -> final format/data freeze | binding constraint (rule 5): deletions that change identity land before the freeze |
| each economics RFC -> its implementation | binding constraint |
| R2 -> M5, M7; H4 -> M5 | binding constraint |
| H4 -> C10 ADR -> C9 | binding constraint (inventory chain 2) |
| last identity-changing cut -> lake rebuild | binding constraint (rule 5) |

The critical path is A0 -> WS3 dense lane -> WS4a typed carrier -> WS4b one
execution path -> WS5 -> J. WS1 precedes WS4a by preference.

## 3. Workstreams

### WS1. One output handler (C6, R3; H6 measured after)

One handler behind a DuckDB or memory sink replaces the persistent and memory
handlers and their parity suite. R3's fold-phase obligations ride here.
- **Route:** direct tickets; the first cut. **Gate:** byte-identical outputs
  against A0; committed-run versus sweep gap re-measured (H6).

### WS2. RNG reproducibility (X1, absorbs H8)

Pin the RNG kind wherever ledgr seeds; restore the caller's RNG with
`seed = NULL`; widen preflight RNG detection; one documented recipe.
- **Route:** direct tickets. **Gate:** 1- versus 2-worker equivalence for a
  strategy seeded from `ctx$pulse_seed`; the NMOF `LSopt` probe reproduces.
- **Amendment (maintainer, 2026-10-29):** widening preflight RNG detection
  leaves WS2 and is parked in the horizon ("Ambient RNG detection for
  strategies"); cut 4 decision (11) records why (accepted as cut 3, renumbered).

### WS3. Peer benchmark suite (X4, full scope)

Suite seed (lanes, workload contracts, parity oracles, timing boundaries,
deletion witnesses for C1). Then: dense parity lane and a **baseline timing on
the current tree**; authoring lane; scaling geometry, whole-universe portfolio
and the point-in-time demonstration row. All lanes are timed again after WS4b
and WS8 so the release can see where it stands (maintainer, 2026-10-28). The
post-WS7/WS8 record includes warm result reads and full run-plus-results time,
so eliminating accounting representations is measured end to end.
- **Amendment (maintainer, 2026-10-31, observed scaling record):** add one
  ledgr parameter-grid lane on the same prepared experiment at 10, 100 and
  1,000 candidates, with 1, 2 and 4 workers where admissible. It separates
  preparation, warm book lifecycle, feature/indicator preparation, candidate
  engine, worker dispatch/collection and retained output. This complements,
  and is not pooled with, the report's repeated one-candidate session lane.
  The existing strategy-first engine remains authoritative; the RED
  pulse-first spike is not reopened.
- **Current status (2026-10-30):** Cut 2 is closed. The accepted dense oracle
  at `cbf25359` and the accepted current-tree descriptive record discharge
  C1's prerequisite. Full peer-lane replacement and post-WS4/WS8 reruns remain
  WS3 work; product deletion starts only in an accepted WS4 cut.
- **Route:** RFC, then direct tickets per lane. **Rule:** no public
  performance claim until the suite exists and its results are accepted.

### WS4. Typed carrier, then minimal execution-core consolidation (C1, M8b)

**WS4a, typed fold carrier.** Before deleting either current execution path,
replace their common hot-path list graph with fixed typed stage contracts. The
public strategy `ctx` and strategy return stay ordinary ergonomic R objects;
P2 normalizes the return once. The internal boundary uses a fixed fold state,
a fixed observation made of atomic vectors, indices and shared references, a
normalized decision, one columnar execution/economic-event batch, a bounded
columnar diagnostic batch, and small typed stop/status and timing results.
It does not preserve list-per-fill entries, wrap the same fills in a second
`accounting_events` list, or repeatedly recover vectors with `lapply()` or
`vapply()`. Validation belongs at carrier construction boundaries rather than
inside each field read. No persisted schema or public API changes here.

- **Route:** a bounded allocation/profile probe, then a focused Type 2 RFC and
  direct tickets. The current dense and availability paths both produce the
  carrier before either is removed. **Gate:** A0, the dense oracle and the
  v0.2.2 reference preserve exact economics and event order; registered
  list-versus-columnar clocks and allocation records cover no-fill,
  sparse-rebalance and wide all-fill shapes; mutations detect reintroduced
  list-per-fill and growing diagnostic-segment representations.
- **Amendment (maintainer, 2026-10-30, shape audit):** the carrier also
  covers four representations the text above does not name. Evidence:
  `dev/spikes/shape-audit/`.
  - **Lot state (F7).** Typed flat segments on the run axis, applied once
    per pulse. Today it is a named list per instrument, with two axis-wide
    name lookups and a copy of the instrument-length vectors on every fill;
    that is 19% of a canonical sweep and 28% of a durable run. Lots stay the
    only position authority (typed-accounting synthesis 3.2).
  - **The event-batch buffer (P18).** It writes by index. Today
    `ledgr_fill_row_buffer_add_many()` copies whole environment-held
    columns on every call.
  - **The strategy return is validated once per pulse (P10).** Today
    `ledgr_validate_post_risk_targets()` repeats the full validation, even
    with an empty risk plan.
  - **The memory sink's equity record (P17)** is typed, with no
    `as.POSIXct` per pulse.
- **Amendment (maintainer, 2026-10-30, typed-fold-carrier acceptance):** the
  [accepted synthesis](../rfc/rfc_typed_fold_carrier_v0_2_3_synthesis.md)
  binds the carrier; the cut follows its Sections 3-5. One fold-owned
  equity record replaces both the availability accumulator (P4, moved here
  from WS4b) and P17. Dense emits the carrier from the normalized decision
  onward; its observation and context path is not retyped. WS4a and WS4b
  are adjacent cuts.

**WS4b, one execution path.** With the carrier fixed, consolidate onto one
execution path on the availability core, settle the disclosed implied
calendar, decide the fate of `ledgr_backtest()`, and add the final-bar no-fill
disclosure (M8b). The carrier is the common contract against which the two
current producers are compared; WS4b does not redesign it.

- **Amendment (maintainer, 2026-11-01):** Cut 6 binds four product choices.
  A fixed-basket snapshot without declared sessions derives a run-local
  bar-native pulse clock from ordered distinct bar timestamps; it invents no
  venue open or close and next-pulse execution keeps the next bar timestamp.
  Such a snapshot remains strictly rectangular over the requested instruments
  and executable range, with any missing bar refusing before the fold; missing
  data policies require declared sessions. The exported `ledgr_backtest()`
  constructor is removed, while the existing run-result class and methods stay.
  The final pulse is observed and decided normally, but a target requiring a
  later pulse produces no fill or accounting event and records the structured
  `final_pulse_no_execution` diagnostic without a warning or refusal. Cut 6 is
  a decision-bearing Type 2 spec cut and introduces no public policy knob.
  A fixed basket is the full-membership, never-stale case of the canonical
  prepared execution substrate; it adopts the declared-session path's history,
  carry, affordability, supported-target, evidence, failure, context, equity
  and finiteness semantics. The cut records every resulting dense-output
  difference explicitly rather than retaining a dense compatibility profile.

- **Route:** direct tickets, Type 2 at cut. **Gate:** dense parity lane, A0
  and the v0.2.2 reference unchanged, or each difference decided.
- **Amendment (maintainer, 2026-10-30):** WS4b also owns the consolidated
  path's per-pulse floor. Its evidence adds a timing comparison against today's
  dense path on the no-fill, sparse-rebalance and wide all-fill shapes. Macro
  rule 16 supersedes the earlier instruction to bind per-workstream timing
  bounds: this is a descriptive post-unification milestone, not a ticket gate.
  Per-pulse state normalization and serialization
  (no per-instrument padding for undeclared asset state), the availability
  context refresh, per-pulse valuation and diagnostic flushing are in scope.
  Evidence: `dev/spikes/ws4a-carrier-probe/` (availability floor 6.6 s
  against dense 2.1 s); a same-strategy no-fill profile attributes about
  2.2 s of the difference to padded state JSON and 1.4 s to context refresh
  (`dev/spikes/pmwr-performance/`).
- **Amendment (maintainer, 2026-10-30, JSON audit):** "diagnostic flushing"
  includes the reconciliation's per-pulse `detail_json` encode
  (`R/fold-engine.R:1462-1483`; audit row H5). The `canonical_json()` cache,
  which serializes and SHA-256-hashes every argument to look itself up (H4),
  is retired in the cut that removes its last per-pulse caller (WS4b or
  WS5, whichever lands last). Retiring it earlier makes the remaining
  callers pay full encodes. Evidence: `dev/spikes/json-hot-path-audit/`.
- **Amendment (maintainer, 2026-10-30, shape audit):** per-pulse valuation
  includes two more items (evidence: `dev/spikes/shape-audit/`):
  - the stale-mark trace's `all.equal()` call per stale instrument
    (`R/fold-engine.R:1002-1007`, I3);
  - the equity-fact accumulator's list per pulse, unpacked with `vapply()`
  at finalisation (`R/fold-phase-contract.R:164-190`, P4). Moved to WS4a
  by the typed-fold-carrier acceptance (2026-10-30).
- **Milestone disposition (2026-11-01):** the final Cut 6 candidate improves
  all three declared-session cells and the bar-native wide cell against
  v0.2.2. Against the post-WS4a attribution base, however, all three
  bar-native cells are red: no-fill and sparse are about 2.7 times slower and
  wide is 1.588 times slower.
  The matched telemetry probe locates the difference in the fold loop rather
  than cold preparation or finalisation: the bar-native no-fill loop moves
  from about 1.27 seconds to 5.46 seconds while the declared-session loop
  improves from about 6.34 seconds to 5.31 seconds. Both arms are installed
  packages; bar-native preparation moves from 0.58 to 0.80 seconds. This is the measured
  semantic premium of routing fixed baskets through the canonical substrate,
  not authority to restore the deleted dense path. WS5 owns the already-bound
  eager context removal; WS14 must reproduce all three red bar-native cells and
  profile the surviving P1/P2 loop before choosing any further optimization.
- C4 (pulse seed) and H10 (settlement state) have their own cuts; H9 waits
  for WS9b's budget decision.

### WS5. Strategy authoring API (X3; accepted synthesis)

Implement the [accepted synthesis](../rfc/rfc_strategy_authoring_api_v0_2_3_synthesis.md).
The spec cut resolves its Section 6 and registers its Section 4 evidence in
Phase A; schema, selection and article drafts may start then. The runtime
(flat `ctx`, position facts, verbs, declared state, schedule predicate,
required capital and costs) follows WS4b. H3 is settled in this cut.
- **Acceptance:** at J, on the merged reader: rounding and refusal
  disclosures, the executed pattern article and the maintainer's cold read.
- **Amendment (maintainer, 2026-10-30):** declared state keeps D5's
  author-facing semantics, but its stored form is typed vectors along the
  decision axis, not list-per-ID canonical JSON written every pulse. This
  supersedes D5's "retain list-per-ID asset storage". The WS5 cut decides
  persistence and resume checkpoints under the pre-CRAN refusal policy.
  Evidence: `dev/spikes/pmwr-performance/` (named-list state is about 20% of
  a wide run).
- **Amendment (maintainer, 2026-10-30, JSON audit):** `intent_reason` is
  stored as a typed string column in the diagnostic batch, not encoded as
  `canonical_json(list(intent_reason = ...))` every decision pulse
  (`R/fold-engine.R:886`, audit row H6). `ledgr_run_explain()` reads that
  column instead of parsing JSON (`R/availability-results.R:85-94`, H13).
  Evidence: `dev/spikes/json-hot-path-audit/`.
- **Amendment (maintainer, 2026-10-30, shape audit):** the flat `ctx`
  replaces the eager per-pulse `ctx$vec` / `bar_index` construction and its
  name matching on both producers (`R/pulse-context.R:804-1005`, P9). That
  construction is about 19% of the dense no-fill floor, and the WS4b
  amendment covers only the availability context refresh. Evidence:
  `dev/spikes/shape-audit/`.
- **Amendment (maintainer, 2026-11-02, ID matching):** the WS14 ID-matching
  rule applies already to the code WS5 touches. The close reviews of its
  target and state workstreams check it there: no per-pulse ID matching
  inside the fold, and an identity fast path before one `fmatch()` at the
  strategy's target boundary.
- **Implementation close (2026-11-02):** Cut 7 completed workstreams 15-18
  through `34a06c6d`. The flat lazy context, canonical position facts, plain
  selection and strict weights, ctx-first targets, required investor inputs,
  typed declared state, sizing evidence and executed strategy teaching are
  implemented and independently reviewed. WS6 receives the accepted flat
  layout; WS7 receives the D8 diagnostic fields. Join J remains open until
  the merged WS7 reader consumes those fields.

### WS6. Context frame retirement (C2)

The accepted
[context-frame-retirement synthesis](../rfc/rfc_context_frame_retirement_v0_2_3_synthesis.md)
binds the flat primitive context and the two explicit current-pulse inspection
helpers. Accepted Cut 9 implements it after WS5 and before J: remove the four retained
frame/bar surfaces without aliases, stop P2 constructing frames, preserve the
test-only fixture adapter, and rebuild `ledgr_pulse_features()` and
`ledgr_pulse_wide()` over the frozen primitive lookup. No bars helper, frame
DSL, helper performance promise, hash, seal or durable context is added.

- **Implementation close (2026-11-03):** Cut 9 Workstream 20 implements the
  primitive lookup and on-demand inspection boundary; Workstream 21 migrates
  maintained consumers, contracts and teaching, restores the exact surface
  census and completes final verification. The decision bridge is removed;
  the external-helper and historical-panel owners remain open.
- **Bounded follow-up (2026-11-03):** completed Cut 10 keeps the two inspection
  contracts unchanged and replaces their avoidable general materialization
  work with direct typed output over the frozen lookup. Its independent review
  passed after bounded detector/evidence corrections. It adds no callback cost
  promise and does not reopen WS6 architecture.

### WS7. One result reader and print (C8)

Merge the three reader families behind one chunked, typed accounting projection
and one print path, as WS5's sibling after WS4b. The accepted
[typed-accounting synthesis](../rfc/rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md)
binds the authoritative fields and replay boundary. WS7 consumes WS4a's typed
execution/event carrier rather than defining another one. WS7 is the first
workstream of one cut with WS8: it leaves one typed replay projection, may
temporarily extract typed evidence from current JSON, and may not leave parsed
metadata as a second authority. Gate: every public table and print is
byte-identical or each difference is decided. M8a and C12b may land earlier on
the current path.
- **Amendment (maintainer, 2026-10-30, JSON audit):** terminal recovery
  rebuilds positions with one `ledgr_state_asof()` replay per pulse
  (`R/run-finalize.R:164-172`; audit row H10c), which is quadratic in pulses
  times events. WS7 replaces it with one replay scanned across the pulses,
  in addition to removing the JSON parse. Evidence:
  `dev/spikes/json-hot-path-audit/`.

### WS8. Typed P3-P5 execution batch (C7)

WS8 is the second workstream of the same ordered cut as WS7, still after WS4b.
It replaces the temporary extraction with direct typed publication on every
producer and durable write path, removes accounting-critical JSON, bumps the
store format to schema 125 with unconditional old-store refusal, and rebuilds
affected stores once after the cut. The compiled execution envelope is not
edited. Bounded no-fill, sparse-rebalance and wide all-fill comparisons remain
part of its evidence.
- **Gate:** the synthesis's Section 6 evidence, end-to-end runtime and an
  allocation gate named at the cut.
- **Amendment (maintainer, 2026-11-02, fill-heavy baseline):** the WS7/WS8
  cut takes `dev/bench/v0_2_3_fill_heavy_profile/` as its "before" for the
  wide all-fill cell. That cell is the published 500 x 1,260 benchmark
  workload with about 54 fills per pulse. At the Cut 7 head (`e04786ef`)
  `ledgr_run()` takes 9.7 s and the fills read 1.7 s, against 20.1 s and
  3.8 s at v0.2.2. Cut 7's timing gate measured no change because its cells
  have few or no fills. The profile names four costs that this cut already
  owns:
  - per-fill canonical JSON metadata in `ledgr_fill_event_payload()`, most of
    P apply's 2.2 s (WS8; rule 14);
  - DuckDB writes: the per-pulse `ledgr_store_append()` in P commit and the
    envelope flush, about 1.8 s together (WS8; the cut decides whether durable
    writes are batched);
  - the fills reader's FIFO replay, 1.7 s (WS7);
  - the quadratic terminal recovery above (WS7).

  The cut reruns the profile on its candidate and reports each of these
  stages next to the baseline, not only the end-to-end time.

### WS15. Per-pulse durable records (accepted synthesis)

The [accepted synthesis](../rfc/rfc_per_pulse_durable_records_v0_2_3_synthesis.md)
(maintainer, 2026-11-03) retires pulse-level resume and stores per-pulse
diagnostics compactly while every logical row stays exactly as today. WS15 is
the third reviewed workstream of the ordered WS7/WS8 cut and shares its one
store version and rebuild. The cut writer may move it into an adjacent
prerequisite cut with its own identity record, but not into WS14a, which
freezes behavior (synthesis Section 6).

- **Scope (synthesis Sections 2-5):** remove the `strategy_state` cursor
  table, its restore reader, intermediate checkpoints and the
  `ledgr.interrupt` option; keep completion-based publication recovery and
  run-level idempotence; a nonterminal run restarts at pulse 1.
  `ledgr_results(bt, "diagnostics")` and `ledgr_run_explain()` return exactly
  today's rows, rebuilt on read from stored evidence, sealed facts and
  identity-bound rules, never by running strategy code. A row is omitted
  physically only when its presence, fields and sequence position are rebuilt
  exactly. Retention is selected before rows are expanded. The fills reader's
  dependency on execution diagnostics is removed before clean-fill rows go.
- **Order inside the cut:** the frozen full-trace baseline (synthesis Section
  6, cut-entry gate) is recorded before WS7 changes any reader, so all three
  workstreams compare against one canonical record. WS15 builds on WS8's
  typed publication path; WS8's batching decision for P commit covers what
  WS15 leaves to write (today's per-pulse append there is the diagnostic
  flush).
- **Watch item:** strategies that size with helpers emit sizing evidence for
  each instrument on each decision pulse, and that evidence cannot be rebuilt
  (synthesis Section 3). Its storage must be compact, or the authoring style
  ledgr teaches keeps most of today's cost. The cut measures this case.
- **Before:** the 2026-11-03 profile of a hold-only 10 x 7,200 durable run at
  `ae289ce0`: staging and flushing trace rows cost about 360 to 460 us of a
  1.8 ms pulse, the resume cursor about 3 us (seed v1 Section 3). The cut
  reports per-function sample counts against it (benchmark methodology
  manual), plus stored rows and bytes, explanation latency and peak memory on
  quiet, fill-heavy and sweep workloads.
- **Gate:** synthesis Section 6: the field-by-field derivation map and frozen
  baselines at cut entry; at close, exact trace, explanation, summary,
  sequence and economic parity on the seven proof families, including the
  private Sharadar reference.

### WS9. Memory and worker budgets (C5, H9, H11; C3 RFC)

- **WS9a, now:** phase-level memory and worker baselines; the C3 placement RFC.
- **WS9b, after WS4b:** structural reduction, then the worker-budget decision
  (defaults Type 2 at cut), then H9 daemon reuse and bounded worker-level
  candidate batching in the existing strategy-first dispatcher. The batching
  decision uses a minimum-work threshold, preserves candidate isolation and
  failure semantics, and records dispatch savings against its additional
  live-state and worker RSS. Final memory evidence follows WS6 and H9. The
  typed-accounting work must also prove that shared result reconstruction is
  chunk-bounded and report its peak RSS. Evidence:
  `dev/spikes/pulse-first-batch/` (batching helped; pulse-first did not).
- **Lean core (2026-11-03).** WS9b measures parent and worker peak memory
  on the WS16 lean core before the switch, including whether sweep workers
  share prepared planes ([lean core skeleton RFC](../rfc/README.md#lean-core-skeleton),
  memory checkpoint).
- **LDG-3210, reserved for the later WS9b cut (maintainer, 2026-11-05).**
  Reduce cold full-trace diagnostic validation/decode memory and time without
  weakening exact corruption refusal or adding a second reader. The accepted
  WS25 exception is the measured input: private largest-workload peak rises
  from about 2.4 to 4.9 GiB against cut-entry base `0d6c0b11` (LDG-3200);
  the public dense cold read rises from 320 to 1,445 MiB and from 0.13 to
  1.52 seconds.
  `ledgr_run()` pays store-wide validation three times: registration and
  restart over an empty trace, then publication over the full trace; the first
  public read on the opened handle validates once more. The H1 private-commit
  peak rises inside registration and publication. The ID is routed here for
  the next WS9b cut and is not operative implementation authority before that
  cut is written and accepted.

### WS10. Economics (C11, C12a, U2, X2): design and implementation

The three RFCs run now in parallel with two local interfaces: precision feeds
step-based scaling; fill policy feeds execution-sensitive construction. U2 is
narrowed to what the strategy synthesis left open (current weights, bands,
separate capital, NMOF as reference estimator). Each implementation follows
its accepted RFC after WS4b, in its own cut (maintainer, 2026-10-28: in
scope). A cut that changes helper granularity, sizing or results updates the
affected taught examples and parity rows in the same cut.
While WS16 is open, an execution-sensitive WS10 cut waits for the switch, or
the lean core is rebased and reproved against it before WS16 continues
(lean-fold-core synthesis Section 6).

**Portfolio transition policies (maintainer, 2026-11-27; U2 design
scenario).** In addition to the existing Momento and NMOF cases, the
portfolio-construction RFC demonstrates full adjustment, partial adjustment,
no-trade bands and a parameterized state-dependent adjustment of a reference
allocation. A reference allocation is an estimator's or optimizer's desired
weights; a transition may use current weights, the reference, declared
parameters and causal market/portfolio inputs to produce intended weights.
Turnover- and cost-aware allocation, including solving allocation and
transition jointly, remain expressible. A learned policy is a future instance
of the same operation, not a new execution mechanism.

Use ordinary R composition, identified weight vectors and the existing
`ledgr_target_rebalance()` / `ledgr_target_adjust()` boundary. The RFC must
settle the current-weight denominator and cash treatment, instrument identity,
held nonmembers and omitted holdings, stale/frozen or unavailable marks,
reserved exposure and the interaction with sizing and rounding. An
intentional hold must not become an accidental liquidation or a risk refusal.
The decision schedule still owns when a strategy is called; an allocation
policy decides its intended change at that call. Hard risk constraints and
execution/affordability policy retain their existing owners. No mandatory
controller class, extra weights class, registry, strategy grammar stage or
execution path is authorized. The RFC settles the exact API and examples;
this input changes neither implementation order nor the WS16 switch rule.

### WS11. Surface and CRAN preparation (H4, H1, C10, C9, U3)

- **WS11a, now:** H4 real-data use audit (per-block decisions); C10 export
  census and coupling map; C9's mechanism as a small Type 2 decision; the
  helper-bundles RFC (U3, keeping R4's proof obligations).
  **Design input (maintainer, 2026-11-27):** include a reusable ordinary-R
  portfolio transition function with declared parameters alongside the
  existing substantial-estimator case. Exercise source/dependency capture,
  recursive preflight, strategy identity, recovery and parallel-worker
  reconstruction. No opaque model handle, mutable environment escape hatch,
  fitted-model lifecycle or new callback contract is implied.
- **WS11b, after J:** C10 ADR on the surviving API; H1 export repairs; C9
  tiering, its timing conditional on the CRAN release (rule 9).

### WS12. Documentation and debt (R2, M1, M5, M7, H5b, U1, M6)

Roxygen pin (H5b) and UX-brief reconcile (U1) now. R2 opens with the first
cut and precedes M5 and M7; M5 also waits for H4's decisions. M7: six plots,
each signed off. M1 audit after WS1 and WS4b. M6 NEWS collapse only for the
CRAN release.
- **`ledgr_utc()` vectorisation chore (maintainer, 2026-11-03).** The
  exported parser handles character input one element at a time: a
  `vapply()` over a closure that calls `grepl()`, `ledgr_iso_utc()` and
  `as.POSIXct()` for each value. One string costs about 230 us; 500 strings
  cost about 60 ms, against about 1.3 ms for one vectorised
  `as.POSIXct(format = )` over the same 500. A small chore cut rewrites the
  character branch as whole-vector passes: classify each element's accepted
  form with one regex per form, parse each form's subset once, and reject
  the first invalid value with the current condition class and message.
  Accepted inputs, errors and output stay unchanged. The existing tests are
  the oracle, plus one 500-element equality check against the current
  per-element results. No identity impact; the chore may land any time
  before the editorial pass. This is not hot-path work: per-pulse, per-fill
  and per-event code still never calls `ledgr_utc()` or any other POSIXct
  conversion (optimization manual, "No POSIXct in the hot loop").
  **Done in Cut 25 (LDG-3268, closed 2026-11-26).**
- **Post-warmup `NA` in indicator output (maintainer, 2026-11-04).** A
  custom indicator that returns `NA` after warmup behaves differently by
  path. Through `fn` alone the run continues, the strategy reads `NA` and
  history evidence reports `calculation_non_finite` (v0.2.2 Cut 16 decision
  21; registered test in `test-indicator-evidence.R`). The same values
  through `series_fn` refuse the run with `ledgr_invalid_feature_output`
  (`ledgr_normalize_feature_series_output()`), as the Indicator Computation
  rule group and `vignettes/custom-indicators.qmd` state. Claude confirmed
  both by probe in both modes on 2026-11-04; the observable-data RFC
  response (finding 4) surfaced it. The maintainer chose to accept
  post-warmup `NA` in both paths: `series_fn` output follows the `fn` path,
  `NaN` and infinite values still refuse in both, and the contract sentence
  and the vignette's three passages say so. A small chore cut owns it, with
  tests for both paths in both modes; registered tests are not weakened.
  Identity: none (fingerprints, config and store format unchanged); runs
  that refused now complete. One NEWS line. If it lands after the WS16
  reference pin, the lean core records it as a deliberate oracle
  difference in the rules ledger.
  **Done in Cut 25 (LDG-3269, closed 2026-11-26)**, TTR rows included; the
  engine version changes because the normaliser is bound (census row 89),
  so the identity note above is corrected: old precompute payloads refuse.
  Rules ledger LR-24; the feature oracle declares the 52 changed cases.
- **DuckDB version pin in the schema golden test (maintainer,
  2026-11-26).** LTB-0258 (`tests/testthat/test-schema-current.R`) requires
  the installed duckdb to equal the version stamped in
  `schema-current-golden.csv` and `schema-current-golden-rows.csv` (2.0.0).
  The test's real guard is the catalogue-row comparison that follows: under
  duckdb 2.0.1, on CRAN and on the maintainer's host since 2026-11-24, the
  rows are identical and only the two version checks fail (Cut 24, LDG-3261
  evidence). CRAN and the CI checks install the newest duckdb, so every
  duckdb patch release would fail ledgr's check until the fixtures are
  regenerated. A small chore cut removes the two exact-version expectations;
  the fixtures keep their `duckdb_version` column as a record of the
  version that generated them, and the schema-version checks and the row
  comparison stay unchanged. Reason for the registered-test change: the two
  checks assert the test environment, not product behavior. Witnesses: the
  test passes under duckdb 2.0.0 and 2.0.1, and still fails when one
  catalogue row is altered. The `DESCRIPTION` floor stays
  `duckdb (>= 2.0.0)`; no other minimum version changes. Identity: none.
  **Done in Cut 25 (LDG-3267, closed 2026-11-26).**
- **Per-instrument mask construction in feature preparation (maintainer,
  2026-11-26; Cut 24, LDG-3265 evidence).** `ledgr_history_feature_inputs()`
  builds the expected-session mask and the terminal planes one instrument
  and knowledge range at a time inside the preparation loop of
  `ledgr_history_compute_feature_series()`. On the 500 x 1,260 admission
  fixture it costs about 97 ms on ffe19415 in the fresh descriptive probe,
  with compute about 0.6 s (`dev/bench/v0_2_3_cut24_feature/probes_ldg3265/`;
  measured while stage 3 held it in a separate helper; stage 3 was dropped). It is an R-level loop over
  instruments on a preparation path (optimization coding style); the
  candidate is one panel-wide computation of the expected and terminal
  planes, read per instrument by index. Measure first, then a later
  feature-engine or optimization cut. Identity: the engine version changes
  (the function is hashed); prepared values do not.
- **WS4b close note, 2026-11-01:** refresh the `ledgr_pulse_snapshot()` help
  so its experiment form teaches both bar-native fixed baskets and declared
  sessions; only the snapshot-and-universe form lacks causal history.
- **Amendment (maintainer, 2026-11-02, editorial pass):** the documentation
  accumulated the same sediment as the core and the tests. On 2026-11-02 it
  held 26 vignettes and 2 articles (about 13,500 `.qmd` lines, each with a
  rendered `.md` twin) and 157 help pages for 180 exports. One focused
  editorial pass over the whole documentation runs at the end of the plan,
  after WS11b settles the surviving API and after WS14, before the release
  rehearsal, so every executed article runs against the final core. Its
  input is R2, widened into a rethink of the documentation approach: the R2
  Type 2 decision also decides which pages ledgr keeps at all, and moves
  background writing such as `why-r` and `who-ledgr-is-for` to the
  maintainer's blechturm.com, with the package linking to it rather than
  carrying it. The pass works deletion first, reads every kept page as a
  first-time learner, gives each kept page one role and keeps all code
  executed. Cuts before it still teach what they change (rule 7); the pass
  reorganizes and prunes rather than re-teaching each cut.
- **Dedicated teaching editorial pass (maintainer, 2026-11-27).** WS12 owns
  a continuous first-reader pass through Quickstart, Strategy Basics,
  Strategy Authoring Tools and their handoffs to Causal History, Minimum
  Variance and Survivorship Bias. Apply the existing late editorial timing
  above. Review each page for its teaching job, the order concepts appear,
  and consistency with the final public API. Reconcile outdated API examples
  in the [vignette styleguide](../vignette_styleguide.md) with the final
  contracts before applying its rules. Give each key concept one teaching
  home and link to it from later examples.
  - **Article routing (maintainer, 2026-11-28).** Take the agreed article
    roles and destinations into the existing
    [R2 decision](../rfc/README.md#documentation-roles-pin-reset). Give each
    page one teaching job. Place exact behavior in reference help before
    removing it from a tutorial, and preserve its detecting checks.
    - Move Why ledgr is built in R, Design Philosophy: From Research to
      Production and Who ledgr is for to the maintainer's blog. Keep a short
      statement of audience and supported uses on the pkgdown homepage and
      link to the published essays.
    - Build one learning path with the same small dataset and strategy.
      Quickstart runs one backtest and inspects its first fill. Strategy
      Basics edits that strategy and explains the context, parameters and
      desired holdings. Portfolio Targets takes over the sizing and intent
      material from Strategy Authoring Tools. Teach sweeps and promotion
      in the sweep guide after readers can inspect a single run.
    - Keep Minimum Variance focused on causal returns, optimizer weights and
      share targets. Introduce declarative scheduling there. Keep Survivorship
      Bias focused on the same strategy across two universes and one held
      index leaver. Teach strategy memory in an optional worked pattern after
      the first stateless strategy.
    - Put the TTR example in Indicators and the supported-function catalogue
      in help. Rename The Accounting Model to Reading a Run and bring in the
      target-to-next-open-fill example from How Targets Become Fills and one
      worked metric-convention comparison. Move exact execution rules and
      metric formulas and options into help. Retire the standalone TTR,
      execution semantics and metric conventions guides after their content
      has a home.
    - Replace the standalone Research Workflow guide with a short map on
      the article index linking single runs, code comparisons, sweeps and
      held-out evaluation. Keep task guides for data import, indicators
      and custom indicators, causal history, point-in-time inputs, sessions,
      corporate actions and adapter authoring, risk and costs, the experiment
      store, sweeps, selection integrity, walk-forward, look-ahead and
      reproducibility. Use task names readers can recognize in navigation.
  - In Portfolio Targets, use one starting book with cash, a holding
    to keep and holdings to resize or sell. Show the resulting share targets
    for a full rebalance, a rebalance around a named holding and an adjustment
    to selected positions. Hold the weights and `invest_fraction` fixed while
    comparing `total_equity` and `remaining_equity`. Show that a name in both
    `keep` and `weights` refuses, including a zero weight. Prefer a named
    `weights` intermediate in the first example. Teach index-leaver policy
    on the actual membership change in Survivorship Bias.
  - Teach the split-adjusted price and share model in Importing And Sealing
    Market Data. Replace the README's blanket split wording with a short
    statement that splits are represented through adjusted units, and that
    historical fills and positions are reported in those units. Show a
    2-for-1 split: 10 shares at the as-traded $100 become 20 shares at $50,
    with $1,000 of exposure in either representation. The adjusted history
    already shows $50 before the split, so a $75 minimum-price screen can
    make a different decision while split-adjusted returns remain comparable.
    Name the implications for whole-share sizing, per-share fees and
    reverse-split cash in lieu. Link to the [price-basis contract](../contracts.md#contract-availability-units-and-universe)
    and the [as-traded model in Horizon](../horizon.md#2026-10-20-data-raw-bars-with-point-in-time-adjustment).
  - Render and execute the changed articles on the final core and run the
    documentation contracts. Check site and installed vignette links, and
    redirect moved article URLs when their destinations are ready. In the
    maintainer's cold read, check that a reader can explain the first fill,
    predict which holdings are kept, resized or targeted to zero and why,
    explain the budget before seeing the output, and find the guide for
    importing their own data.

### WS13. Release-candidate certification (R1, M4)

The focused release-candidate RFC, seeded from the 2026-10-28 proposal: one
candidate = one commit SHA, one tarball hash, one declared toolchain; one
build fanning out to independent jobs (lint, Ubuntu current and minimum
dependencies, Windows/CRAN check, isolated-CRAN, coverage, documentation and
pkgdown, review profile, registered-record validation) ending in a candidate
certificate; promotion of that exact SHA to `main` and the tag without
rebuilding; site deployed from the built artifact.
- Registered-host timings and Sharadar real-data checks run locally when
  their declared invalidation set changes; CI validates their committed
  records, not their timings.
- M4 install-floor measurement comes first: it defines the
  minimum-dependency job.
- Process targets (certification critical path, release-day human time) are
  bound after the first rehearsal measures them.
- The playbook's release order is replaced once the RFC is accepted.

### WS16. Lean fold core (accepted synthesis)

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

The maintainer accepted the
[lean fold core synthesis](../rfc/rfc_lean_fold_core_v0_2_3_synthesis.md)
on 2026-11-03 with its acceptance amendment (A1 to A4, no cap); the
independent [final review](../rfc/rfc_lean_fold_core_v0_2_3_final_review.md)
passed after patch P1, which is applied. The current fold is replaced by a
lean core with the same public behavior, grown and proven family by family
against the current core and switched in one cut. The lean core preserves
public behavior except the explicit pulse-plumbing ledger differences.

- **Where.** `dev/lean_core/`, excluded from the package. Nothing in `R/`
  imports, calls, dispatches to or falls back to it before the switch.
- **When.** After the WS7/WS8/WS15 cut is accepted; its close is the pinned
  reference build. Lean-core evidence before that close is provisional.
- **Skeleton first (A1).** The skeleton and the first family are written by
  the maintainer or under a tight maintainer brief with line-by-line
  review, from the
  accepted [lean core skeleton synthesis](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md), before agents
  extend them.
- **Family order (synthesis Q1).** The first checkpoint is two workstreams:
  memory-bounded preparation, and the complete lean FIFO kernel (openings,
  dispositions, refusals). Failing either stops the work for maintainer
  disposition. Then P1 settlement, valuation and terminals; P2 authoring,
  state, sizing and risk; P3 restrictions, costs and affordability with
  P4/P5 publication; schedules and RNG; carry windows; sweep, workers and
  promotion.
- **Stage parity before end-to-end (maintainer, 2026-11-04; superseded for
  families after the first checkpoint by the family method below).** The lean
  core cannot run a strategy end to end until P1 to P3 exist, so earlier
  families are proven at their stage boundaries: each stage's inputs and
  outputs are recorded once from the pinned build and the lean stage must
  reproduce the outputs exactly from the same inputs. The first checkpoint
  builds that stage recorder under `dev/lean_core/`, observing `R/` from
  outside without changing it; later families reuse it. Public end-to-end
  parity starts with the P3 family and grows from there.
- **[Pulse plumbing](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
  (maintainer, 2026-11-06).** R1-R13 govern validation, ownership, compact
  publication and debug mode. Module tests cover the Section 4 property
  census; suite debug-on and parity debug-on/off, including workers, are
  mandatory. Floor v1 stays frozen until post-switch WS14. The switch owns
  this synthesis's Sections 4-7; the pin d5b3a151 is unchanged.
- **Extension architecture first (maintainer, 2026-11-04).** No lean-core
  code is written until the
  [core extension architecture RFC](../rfc/README.md#core-extension-architecture)
  is accepted; it decides how the core is later extended (OMS and order
  types, short selling, asset classes, accounting events). If it changes a
  structure the skeleton RFC binds, the skeleton synthesis is amended
  before coding. **Cleared 2026-11-04:** the
  [synthesis](../rfc/rfc_core_extension_architecture_v0_2_3_synthesis.md) was accepted and amended skeleton
  Section 2.1 and D1. Its Section 4 procedure, including the
  affected-owner check, applies at every family close.
- **Observable data guard (2026-11-04).** Acceptance of the
  [observable-data synthesis](../rfc/rfc_lean_core_observable_data_v0_2_3_synthesis.md)
  clears this RFC's hold on memory-preparation code and the interface
  table's preparation, P1 and P2-view rows. Install its Section 4 design
  amendments at acceptance before coding those interfaces. Its written
  guard and fifth scenario apply at every family close through the existing
  affected-owner procedure. No hold remains until the External Data RFC;
  that RFC owns the later data design after CRAN (undecided: rule 9). FIFO and the stage
  recorder were not held. Other WS16 prerequisites remain in force.
- **One family per cut (maintainer, 2026-11-04).** Each family after the
  first checkpoint is its own cut (measure, cut, Codex cut review,
  implement), so each closes with its own budgets and review before the
  next starts.
- **History-read kernels spike (maintainer, 2026-11-08).**
  `src/history_compact.cpp` (`ledgr_cpp_history_bar_compact`,
  `ledgr_cpp_history_gap_runs`, `ledgr_cpp_history_false_runs`) entered in
  v0.2.2 with LDG-3105 (`a22381d5`) to meet a 0.75 ms read gate; no
  maintainer decision chose compiled code for it. The maintainer prefers as
  little compiled code as possible. Before the P2 family is cut (P2 owns the
  strategy's history reads), a spike under the spike protocol writes the
  three in plain R (collapse allowed), proves them exact against the kernels
  on the registered history reads (the preparation fixture, the portable
  shapes and the H1 digest stream) and measures the per-read cost against the
  kernels at 500 x 252 and on the registered workloads. The maintainer then
  decides: plain R replaces the kernels and the C++ file is deleted, or the
  kernels stay as a recorded decision.
- **Family measurement approach (maintainer, 2026-11-08).** Cut 12 keeps its
  full measurement plan. Before the P1 family is cut, the maintainer
  revisits how each family close measures (A2/A4: per-family timing records,
  probes and repeats) to move faster through the remaining families.
  **Resolved** by the family method below.
- **Family method (accepted by the maintainer on 2026-11-08).** The first checkpoint (preparation and FIFO) took five days
  and produced no whole-run measurement; under stage parity before
  end-to-end the first one would come only after P1 to P3, weeks away. The
  tile design passed its RFC and was overturned only by a late measurement.
  Every family after the first checkpoint therefore works as follows, and
  this supersedes the clauses named in each point:
  1. **Swap into the pinned run.** The pinned loop calls each stage through
     a namespace binding (`ledgr_fold_stage_observe_settle`, `_decide`,
     `_plan`, `_apply`, `_commit` at `R/fold-engine.R`, pin d5b3a151). A
     lean family replaces its stage binding inside an otherwise pinned run,
     from `dev/lean_core/` only, as lean preparation does
     (`lean_prepare_install()`). Nothing in `R/` changes; this is a
     development harness, not a hybrid or fallback path, and the switch
     stays one atomic cut. A lean stage reads and writes the pin's fold
     state and stage groups unchanged; a representation change to fold
     state waits until every stage that reads or writes it is lean. The
     lean loop swaps in the same way (`ledgr_fold_envelope`, which holds
     the run loop). Its position is set by the per-stage profile (point 2),
     which reports each stage's time and the loop's own time per pulse: if
     the loop is a large share it comes early, keeping the pin's fold state
     and stage interfaces; if small, it comes after the stages, when it can
     also change the fold state. Either way A1 applies to it: the loop is
     written by the maintainer or under a tight maintainer brief.
     Supersedes "Stage parity before
     end-to-end" for these families; the stage recorder stays as a
     debugging tool.
  2. **Rough first, timed within hours.** A family starts with a rough lean
     stage, swapped in and timed on the reference workloads before it is
     hardened. If it does not pay, the maintainer hears before the
     hardening, not after. A per-stage profile of the pin on the reference
     workloads comes before the first family; the maintainer may order the
     P1-P3 families by measured stage cost instead of the fixed order above
     (the macro plan owns within-release order).
  3. **Gate: whole-run parity and a quick timing run.** A family closes
     when the pinned run with the lean stage is bit-identical to the pin
     (results, events, diagnostics) on the fixture, the portable shapes and
     the published workloads, with debug on and off, and a quick
     alternating timing run (about five pairs on the shared harness)
     reports the whole-run ratio and the stage's own microseconds per
     pulse. The line budget and the subtraction review stay. Private H1
     parity, memory runs and full timing records run only at milestones:
     the P3 family close and the switch cut. Supersedes A2/A4's per-family
     floor-v1 cost-above-floor budgets and probes ("Every family close"
     below) for these families; floor v1 stays as the reference figure.
  4. **RFC only on a trigger.** A family needs an RFC only if it (a) changes
     behavior relative to the pin or `contracts.md`, including a deliberate
     rules-ledger change; (b) changes a public API or a stored format;
     (c) adds compiled code, which also needs the maintainer's named
     decision; or (d) changes an accepted architecture boundary (the core
     extension architecture's fixed boundaries or owner map). Otherwise its
     design is a cut note.
  5. **Where design lives.** A family's cut note is its section of
     [`lean_core_interface.md`](lean_core_interface.md), committed with the
     code. It binds once its status line names the maintainer's acceptance
     and date, as Section 12.3 does for preparation. It may not contradict
     `contracts.md`, the pin or an accepted synthesis; a family that needs
     to goes to an RFC under point 4. The family's Codex review checks the
     code against its section. A section changes only by a newly accepted
     version of that section. Authority order: `contracts.md` and the pin
     for behavior; accepted syntheses for architecture; the interface
     document for each family's internals; `tickets.yml` for order, status
     and evidence. When the P1 family starts, the interface document's
     title and header drop "First Checkpoint".
  6. **Review and parallel work.** One Codex review per family at close, no
     per-ticket rounds; the third correction round still goes to the
     maintainer. Families that swap into different stages may be built at
     the same time in separate worktrees, each closing as its own cut. Only
     timing runs need the machine to themselves; long parity and memory
     runs overlap with other work.
  Unchanged: bit-identical parity against the pin, no second execution path
  in `R/`, the contracts, pulse plumbing's debug-on/off requirement, the
  rules ledger, escalation and the history-read kernels spike before P2.
- **Compact-state loop (accepted by the maintainer on 2026-11-09).** The
  first family showed the limit of point 1: lean P3 swapped into the pinned
  run cut P3 from 639 to 213 us per pulse on crossover 10 x 7,200
  (`dev/bench/timing/records/ws16-p3-1/p3-rough/`), yet that one stage
  alone is above the stretch objective for the whole pulse (WS14: 100-200 us
  per no-fill pulse; about 3x PMwR, PMwR 19 us there). The cost left is the
  pin's interfaces each swapped stage must speak: carriers, diagnostic
  segments, staging and per-pulse writer blocks. The R-floor spike
  (`dev/spikes/r_floor/`) reproduced the published runs bit for bit, full
  trace included, at 26 and 103 us per pulse (10 x 7,200; 500 x 1,260) in a
  compact-state shape. This supersedes point 1 and the loop clause of point
  2:
  1. The lean core is one loop with its own compact state: E and P1-P5 stay
     named functions with explicit inputs and outputs (skeleton synthesis
     Section 2), but pass integer positions and typed vectors and write by
     index into preallocated run-long state (positions, cash, the lot book,
     fills, equity, exception rows and per-pulse hold counts). The loop is
     written under A1: its design is an interface-document section the
     maintainer reviews before code.
  2. Coverage grows by feature, in slices, not by stage. A workload runs on
     the lean loop only if every feature it uses is covered; the lean core
     refuses an uncovered feature explicitly (inside `dev/lean_core/` only)
     and the harness runs that workload on the pin. Slices: (1) fixed basket,
     daily bars, no costs or risk, every pulse decided (the published
     crossover workloads); (2) costs, risk chain, sizing helpers; (3)
     schedules, declared sessions, stale and frozen marks, valuation
     policies; (4) membership universes, restrictions, terminal
     dispositions, corporate actions, opening imports; (5) sweeps and
     workers, compiled FIFO, restart and abort, walk-forward; then the
     switch cut.
  3. Each slice closes on point 3's gate over the workloads it covers
     (whole-run parity, debug on and off, registered mutations, a quick
     timing run) with one Codex review (point 6); the PMwR comparison starts
     with slice 1.
  4. Diagnostics: per pulse the loop records exception rows and one
     certified hold count; after the last pulse it rebuilds the hold rows in
     one pass (exact on six workloads, `dev/spikes/diagnostic_records/`) and
     writes the current store format once. No DuckDB write inside the loop.
     Whether the store keeps hold rows at all is the diagnostic-records
     amendment RFC's decision.
  5. Lean preparation (LDG-3216), the FIFO kernel (LDG-3213), lean P3's
     planner logic, the parity and timing harnesses and the recorder carry
     over. Points 3-6 and the "Unchanged" list above stay in force.
  6. **Between slices 1 and 2 (maintainer, 2026-11-12).** Slice 1 closed
     at about 0.18 of the pin on narrow long runs and 11-27x PMwR. Before
     slice 2: Cut 14 restructures the slice-1 loop into the named stage
     functions of point 1, with no behaviour change, and maps the whole
     run's cost against the R-floor stage-2 figures; then Cut 15 tunes the
     loop, scoped from that map, and a feature-engine RFC seed follows the
     map's feature numbers. Cut 15's measuring step starts with a
     skeleton-floor spike (maintainer, 2026-11-12): the lean skeleton (state
     containers, stage functions and hand-offs, recording, hooks) with each
     stage's work cut to the R-floor's, timed against the floor, and the
     suspect mechanisms (`<<-` column writes, list hand-offs, per-pulse hook
     calls) timed alone, so the skeleton's own cost is known before helpers
     or later slices build on it. Each slice claims only what its workloads need.
     Close reviews from Cut 14 on get one correction pass, with a further
     round only for a wrong answer on a covered workload (maintainer,
     2026-11-11).
  7. **Slice 2, then tuning (maintainer, 2026-11-13).** Cut 16 implements
     slice 2 (costs, the risk chain, sizing helpers) as one workstream,
     then tunes the loop as a second, by Cut 15's method: the cost map's
     lean arm rerun on the slice-2 code scopes the tuning, Cut 15's keep
     and stop rules apply, and a timing record closes the cut.
  8. **Measure, then simplify, then slices 3-5 (maintainer, 2026-11-14).**
     After Cut 16 closed and the spikes of 2026-11-14 (compiled FIFO and
     planner: `dev/spikes/lean_fifo_cpp`, `dev/spikes/lean_plan_cpp`; the
     ephemeral lane: `dev/spikes/ephemeral_lane`), the order is:
     a. R-floor stage 2b (`dev/spikes/r_floor/CHARTER_stage2b.md`): a
        guarantee-preserving plain-R reference on matched workloads, the
        implementation overhead ratio, and a three-way attribution
        (guarantee, package implementation, stage hand-offs).
     b. A lean-orchestration simplification cut on `dev/lean_core/` only,
        scoped from stage 2b's closeout and written after it, with no
        behaviour change and proven by the existing gate and variant driver.
        For each wrapper or intermediate representation it asks whether it
        owns an invariant, isolates a contract, or only forwards data, and
        removes the last kind. It precedes slices 3-5 so they build on the
        simplified shape and fit `loop.R`'s line budget.
     c. Slices 3-5, then the switch.
     Package code in `R/` is simplified after the switch, in WS14a as
     planned: the switch deletes the current fold, so the surviving core is
     reviewed once. The exception is a package function the lean loop keeps
     calling after the switch and whose cost is measured, which may get a
     focused cut before it (as Cut 17 did for the sizing helper). Standing
     instruction for this work: prefer removing unnecessary work and
     abstractions before introducing compiled kernels, caches or fast-path
     frameworks; compiled execution stays a WS14 decision through a focused
     Type 2 review.
- **Hashed-frame spike (maintainer, 2026-11-15).** Cut 19's close found
  that `lean_fold_envelope`'s frame binds about 140 names and that R
  searches a function frame one binding at a time for every name a pulse
  stage looks up, its own state and every base or package function it
  calls. Twelve empty bindings added to Cut 18's loop cost 12.4 us per pulse
  on 20 x 23,400, spread over every stage; Cut 19 holds its slice-3 state in
  one environment instead. A hashed environment finds a name in constant
  time (a scratch demo: 310 ns per call at no extra bindings, 2,220 at 140
  plain, 360 hashed at any count). Question: does running the envelope in a
  hashed environment remove a material share of the per-pulse cost, with
  identical results? Under the spike protocol, after Cut 19 closes and
  before slice 4 is cut: the smallest change on a copy of `dev/lean_core`
  (the envelope's setup and stage functions bound in a hashed environment,
  every stage byte-compiled as today; `on.exit` and the error and rollback
  paths unchanged); a runner timing each stage (P1-P5) and the pulse loop
  against the unchanged loop on the four comparison shapes, alternating
  arms; a diff checker showing every gate table identical with debug off
  and on on a gate subset, the frozen paths included; and a gut
  demonstration that the checker fails on a planted difference. It also
  reports what the change does to the tooling that parses the envelope
  (variant anchors, census and line counts). No product or lean-core change
  in the spike. The maintainer then decides: a tuning cut, folding it into
  the switch, or dropping it. Outcome (2026-11-16,
  `dev/spikes/hashed_frame/closeout.md`): green, 40-47 us per pulse saved
  (7-17 percent of the pulse loop on the four shapes), identical results on
  54 gate workloads with debug off and on.
- **Hashed-frame cut (maintainer, 2026-11-16).** A tuning cut on
  `dev/lean_core` only, after the optimization manual update and before
  slice 4 is cut, so slices 4-5 are written and timed on the hashed frame.
  The maintainer chose the spike's form: `loop.R` keeps the envelope as an
  ordinary function, its body compiled once at load and evaluated in a
  hashed environment whose parent is the call frame; with the lean debug
  flag on, the envelope runs as the plain function, so `debug()` and
  `debugonce()` step through it and every parity run exercises both forms
  (hashed with debug off, plain with debug on). The wrapper is defined in
  `loop.R` itself, with inline documentation of why it exists, what
  changes inside the body (`on.exit()` attaches to `eval()`; `missing()`,
  `sys.call()` and `parent.frame()` must not be used at its top level) and
  how to debug it. The cut updates the tooling that reads the envelope's
  body or identity (`loop_shortcuts.R`, `loop_workloads.R`, the frame
  census), adds a witness that `debugonce()` steps into the plain envelope,
  runs the full check set once on the final code and a timing record, and
  records the switch obligation: the body compiled at package install once
  the loop moves into `R/`. Measure, cut, Codex cut review, implement.
  Cut 20 (workstream 38) carried it, closed 2026-11-16 with the change kept
  (about 40 to 56 us per pulse saved; LDG-3242); its cut
  preparation found that only the variant edits naming the envelope and
  the frame census need the new name (`loop_shortcuts.R` and
  `loop_workloads.R` read the unchanged seat).
- **Order after Cut 20 (maintainer, 2026-11-16).** The cost map on Cut 20's
  code (`dev/bench/v0_2_3_lean_tuning_profile/results/cost_map_cut20`, at
  381c0d0c) shows the time outside the pulse loop unchanged since Cut 16
  (3.15 of 3.79 s on 500 x 1,260, 2.37 of 2.56 s on 1,166 x 252): the store
  write after the loop 0.6-1.3 s (the R floor's batched write took 0.08-0.10
  s; it wrote no per-holding trace), features 0.4-1.0 s, envelope setup and
  commit 0.3-0.9 s. The feature path is not code the switch rewrites; the
  store write's levers turned out to sit behind the pin's interfaces (item a). The order:
  a. **Store-write tuning cut** (closed without a cut; see below) on `dev/lean_core` (the write after the loop,
     `lean_loop_publish` and the record expansion), before slice 4, so
     slice 4's new record kinds (corporate-action events, terminal
     dispositions) extend the tuned writer. Measure (a drill splitting R
     row building from the DuckDB append), cut, Codex cut review, implement.
     Drill (2026-11-16, `results/store_drill_cut20`, 60d9ce97): on
     500 x 1,260 the write is about 1.37 s: appends 45 percent (mostly about
     630,000 implicit diagnostic rows), the diagnostic summary's read-back
     22 percent (`ledgr_diagnostic_summary_from_store` rebuilds the logical
     rows in SQL to count them), ledgr R about 25 percent. The cut's scope
     (maintainer, 2026-11-16) is what needs no stored-format change: the
     summary from the loop's own records, fewer and larger appends, the R
     side. **Moved to the switch (maintainer, 2026-11-16):** cut preparation
     found that these levers sit behind the pin's interfaces, not in
     lean-core code: the summary runs inside the package writer's
     `drain()` through a handler method that takes no row and keeps the
     connection private; the appends are bounded by the D3 batch bound and
     carry duckdb's per-call metadata queries; the fill-event and
     accounting work is package code. The lean-owned part
     (`lean_loop_expand`, `lean_loop_positions_at`) is about 7 percent of
     the write. They are switch obligation 7 below, and item a closes
     without a cut. **Parked as a separate RFC question, not blocking slice 4:** the
     implicit table's two indexes (`R/db-schema-current.R:346-347`; a probe
     put them at about 0.28 s of 0.66 s for 630,000 rows) and a more compact
     certified hold encoding (the durable-records synthesis, Section 3,
     allows absence as a hold assertion only within a valid encoding). Both
     change the stored format, so a schema version bump and an RFC.
  b. **Slice 4** (membership, terminals, corporate actions, imports), next:
     Cut 21 (workstreams 39 and 40), written on the probe
     (`dev/spikes/slice4_probe`). The maintainer chose (2026-11-16) one
     cut with two workstreams and to port every slice-4 feature, none left
     refused. The **feature-engine RFC seed** (owed since point 6) is
     drafted alongside it: the feature path is package code read by the
     loop only through the projection (`R/runtime-projection.R:10-36`), so
     it does not conflict with slice 4's `dev/lean_core` work. The seed
     keeps adapters pluggable (TTR now, TA-Lib later) and settles how sweeps
     prepare and reuse features across candidates.
  c. **Feature cut** implementing the accepted RFC, with its own oracle
     against the pin (as Cut 17), before slice 5. The maintainer chose
     (2026-11-16, seed Section 7) to run the seed's stage 1 (removals with
     the same values and no contract change, including the engine-version
     fix) as its own cut right after Cut 21, before the RFC's stages 2-3
     (an internal adapter registry; a plain-R path for simple instruments).
     Stage 1 is Cut 22 (workstream 41, LDG-3249 to LDG-3255), written on
     the measuring step `dev/spikes/feature_stage1_probe/`. Stages 2-3 are
     Cut 24 (closed 2026-11-26): stage 2, the adapter registry, shipped;
     stage 3, the gated direct path, was dropped at measurement (LDG-3265).
  d. **Slice 5** (sweeps and workers, restart, walk-forward) on the new
     feature path, since the sweep's feature preparation (precompute
     payload, per-instrument split and rebuild) is what the RFC may change.
  e. The switch.
  f. **Sweep-architecture RFC (maintainer, 2026-11-16).** After the switch
     makes the lean core the only engine, a seed on making large sweeps and
     simulations fast with every guarantee kept. Its design principle: pay
     for each guarantee once, at the narrowest point that still enforces it
     (preparation, promotion or the boundary), and not per pulse when that
     is not needed. Measure first, on a large sweep shape (thousands of
     candidates) and the WS14 checkpoint's phase clocks, before any design
     is chosen. Questions for the seed:
     - **Shared preparation:** a candidate pays only for what its
       parameters change; the prepared axis, marks, execution views and
       fact masks are shared, as features already are.
     - **Results:** metrics by default for a sweep, with a candidate's full
       durable record produced by an exact deterministic rerun at
       promotion. This must have a product reason, not a benchmark one
       (WS14: no public ephemeral mode merely to create a benchmark
       counterfactual).
     - **Batching:** N candidates through one loop over the shared pulse
       axis, with their state stored as arrays across candidates.
     - **Order:** workers after single-core speed; compiled kernels only by
       the maintainer's named decision.
     - **Future simulation use (maintainer, 2026-11-27; design input
       only):** consider repeated episodes and learning environments when
       evaluating reusable preparation, isolated mutable candidate state,
       worker reuse, batching and result retention. A sweep is not an
       interactive environment: independent resets, externally supplied
       actions and online policy updates would need their own design.
       Do not add these capabilities or change the registered load-test
       protocol for this scenario. Preserve one fold and the existing
       evidence/reconstruction guarantees; no new ephemeral public mode
       is implied. See the [parked session idea](../horizon.md#2026-11-27-execution-incremental-simulation-sessions).
     Route: rfc/README.md row `sweep-architecture`.
- **Optimization manual update (maintainer, 2026-11-15).** Right after the
  hashed-frame spike, one documentation pass brings
  `inst/design/manual/optimization_coding_style.qmd` (last changed
  2026-11-06) and, where a finding is about measuring,
  `benchmark_methodology.qmd` up to what the lean-core work found since,
  each rule with its evidence: frame size as a per-pulse cost (Cut 19's
  close and the spike's result), with an entry for the hashed-frame pattern
  the maintainer chose (2026-11-16: when to use it, its cost and saving, its
  debug-flag fallback to the plain frame, and what changes inside the
  evaluated body); byte compilation in timings (sourced lean
  code compiled before the clock, as the installed pin is); set-operation
  fast paths admitted only on plain character caller operands, ledgr's own
  universe trusted (workstream 35, Cut 17); the skeleton's own costs
  (`<<-` column writes, list hand-offs, per-pulse hook calls;
  `dev/spikes/skeleton_floor`, Cut 15); exact-by-construction replacements,
  a plain accept path with everything else delegated to the pin's function
  (Cut 18, lean_core_interface.md Section 19.10); run-level constants
  filled at publish rather than written per row (Cut 19); stage 2b's
  attribution of the remaining cost (`dev/spikes/r_floor/stage2b`); and the
  standing instruction to remove work before adding kernels, caches or fast
  paths. Rules only, with evidence links; no new measurement and no code
  change.
- **Every family close (A2, A4).** For the first checkpoint; families after
  it use the family method above. WS16 uses frozen floor v1 and stage
  isolation under R11: each cut sets cost-above-floor budgets on both
  reference workloads, a pinned matched no-regression bar and a line budget;
  close reports all three, profile samples and subtraction; any miss is fixed
  or explicitly accepted. A subtraction review comes first.
- **Rules ledger (A3).** Every ledgr rule a parity failure surfaces goes
  into the [rules ledger](lean_core_rules_ledger.md). Before the switch each
  entry is written into `contracts.md` or changed deliberately with a
  recorded oracle difference.
- **Escalation.** A family that cannot reach parity after two correction
  rounds goes to the maintainer, who may assign it option A: a
  release-ready change in the current core, after which the lean core is
  rebased. No hybrid or fallback path.
- **Switch.** WS14a's product subtraction cut becomes the switch cut
  (WS14a, "Lean core switch").

### WS14a. Holistic core and test-suite review, subtraction cuts

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

Each cut so far was reviewed on its own diff, and each fix added code: a
check, a normalizer, a cache guard. No review has asked what the whole core
no longer needs. WS14a does that once, after WS6 and the WS7/WS8 cut, when
the fold has reached its surviving v0.2.3 shape. It does not wait for WS10;
execution-sensitive economics cuts are held to rule 17 instead.

- **Review.** Two independent clean-context reviewers, one Claude and one
  Codex, each under a maintainer-written Type 2 brief, read the whole run
  path in one pass: entry (`ledgr_run()`, `ledgr_sweep()`, walk-forward),
  preparation, the fold stages, publication, finalisation and the result
  reader. Deletion comes first: what can be removed with every registered
  test, oracle and the v0.2.2 reference unchanged? The reviewers look for
  validation repeated after a trusted boundary, two representations of one
  concept, helpers that duplicate each other (starting from the census
  `helpers.csv`) and every remaining rule-17 baseline entry. The rule 15
  cold read extends to the whole fold: a stage the reviewer cannot explain
  from its code and the carrier contract is a finding. Each reviewer writes
  one findings file; the maintainer dispositions both together.
- **Unowned per-pulse costs (maintainer, 2026-11-02).** The fill-heavy
  profile (`dev/bench/v0_2_3_fill_heavy_profile/`) shows two costs that grew
  after v0.2.2 and that no workstream owns. Cuts 5 and 6 added them, and they
  stayed hidden behind larger per-fill gains:
  - `ledgr_carrier_problem()` validation, reached from every fold stage on
    every pulse (from LDG-3165);
  - E observe/settle, which grew from 0.08 s to 0.8 s per run.

  P decide also grew, from 1.2 s to 1.7 s. Its per-pulse frames belong to
  WS6, and the reviewers check what remains after WS6. The reviewers decide
  for each check whether it is validation repeated after a trusted boundary,
  which can then be done once at construction or in tests, or a guard that
  must stay per pulse. They also set a per-stage budget so that no stage can
  grow unnoticed inside a smaller total. The profile is rerun after the
  subtraction cut, and its per-stage table is part of that cut's evidence.
- **Measured per-pulse premium (2026-11-03), review input.** A hold-only
  10 x 7,200 durable run costs about 1.8 ms per pulse at the Cut 9 head
  (`ae289ce0`) against about 0.6 ms in v0.2.2. Profile samples scaled to wall
  time (v0.2.2 against head, us per pulse): carrier validation 0 against 380;
  decision-trace staging and flush 0 against 347 (WS15 owns it); availability
  provider view 1 against 312 (for a fixed basket without status or lifetime
  facts it recomputes the same answer every pulse, with ID matching and two
  ISO cutoff parses); availability pulse plan 0 against 135; context helper
  refresh 0 against 119; carrier packets and history bars 0 against 93.
  Timestamp parsing sits on 133 us of every pulse against the
  optimization manual's "No POSIXct in the hot loop". The published
  crossover workloads show the same premium end to end: 10 x 7,200 takes
  20.1 s against 9.9 s in v0.2.2, and a 20 x 23,400 analogue of the
  intraday-shaped cell 74.9 s against 42.4 s (1.77x, `0d6c0b11`), while the
  fill-heavy 500 x 1,260 cell runs about twice as fast as v0.2.2. The
  reviewers start from these buckets; the probes are scratch and are
  re-recorded by whichever cut relies on them.
- **Lean core switch (maintainer, 2026-11-03).** With WS16 open, the two
  holistic reviews read the integrated path including the lean core, before
  the switch. The product subtraction cut becomes the atomic switch cut: it
  moves the lean core into `R/`, deletes the current fold and FIFO kernel
  with no shim, and removes the temporary AGENTS.md note, with the test
  suite frozen. Its gate is the synthesis's Section 5: full public parity
  against the pinned reference, the proof families, the witnesses while
  both cores exist, parent and worker memory, and the private Sharadar
  reference. Structural tests that only detect old helper shapes may be
  remapped individually under synthesis Q3, each approved by the
  maintainer. The test cut follows as below.
  **Closed by Cut 28** (workstreams 48 and 49, LDG-3284 to LDG-3293): the
  switch, its gate and the obligations are recorded in
  [interface Section 19.16](lean_core_interface.md#1916-the-switch-cut-28).
  The test cut is next.
- **Switch obligations from lean-owned replacements (maintainer,
  2026-11-14; Cut 18 `amendment_lean_owned`; corrected after workstream 36's
  close review round 1).** Before the switch, the lean core owns fast paths
  for fold-only package functions it called on the pin: the strategy-target
  check at the lean strategy boundary, the sizing-evidence check, the risk
  plan with its post-risk and short-exposure checks, the cost-resolver call,
  and the state patch path. The package functions they replaced stay: each
  is the fallback for every input outside the fast path and for every
  refusal and error, and the differential oracle with debug on
  (`lean_core_interface.md` Section 19.10 lists each with its fallback
  calls). Cut 18 deletes and merges none of them. The intended post-switch
  architecture is one authoritative implementation per semantic rule, with
  optimised common paths and complete fallback behaviour. Before the
  switch:
  1. a deletion-readiness audit classifies every fallback dependency in
     Section 19.10, refusal and error paths included, not only successful
     execution, as one of: retain as an independent semantic owner; merge
     fast path and fallback into one implementation; replace with a
     lean-owned implementation after full parity proof; or delete because
     it is genuinely obsolete. Done: the
     [deletion-readiness seed v2](../rfc/rfc_lean_core_deletion_readiness_v0_2_3_seed_v2.md),
     accepted 2026-11-15, classifies them and binds the switch cut;
  2. the switch cut applies that classification; no function is deleted
     while a fallback, a refusal path or another caller still needs it
     (`ledgr_validate_strategy_targets()` also serves
     `ledgr_signal_strategy()` and the strategy contracts);
  3. a rule implemented twice without a classification in the audit is a
     switch blocker;
  4. (maintainer, 2026-11-15) the recorded pin outcomes that replace the
     in-loop oracle after the switch (deletion-readiness Q1) cover the
     lean fold core synthesis Section 5 parity families, not only the
     Cut 18 witness cases. They are recorded from the live pin while both
     cores exist;
  5. (maintainer, 2026-11-15) the setup refusal of an unresolved risk
     parameter (deletion-readiness Q3) is shown through `ledgr_run()` and
     `ledgr_sweep()`, one case each, plus one case where another input is
     also invalid, to fix the refusal precedence. It is recorded as a
     deliberate difference from the pin;
  6. (maintainer, 2026-11-16) the body of the lean envelope compiled at
     package install (Cut 20, Section 19.12);
  7. (maintainer, 2026-11-16) the store-write levers the drill found behind
     the pin's interfaces (`results/store_drill_cut20`; "Order after Cut
     20", item a): the diagnostic summary computed from the fold's own
     records and handed to the handler, in place of
     `ledgr_diagnostic_summary_from_store()`'s read-back, which stays as the
     test oracle (identical row and hash, sums in diagnostic sequence
     order); the append path (per-call metadata queries in duckdb's
     `dbAppendTable()`, the batch bound of the D3 synthesis); and the
     package R work in fill events and accounting rows. The parked
     stored-format RFC question (implicit-table indexes, compact hold
     encoding) is decided before or with this item. Moved out of the
     switch by the Cut 27 amendment below.

  Order (unchanged, revision 14, reconfirmed 2026-11-15): slices 3-5 port
  the remaining features against the live pin; then the full public parity
  gate; then the switch. Duplication between the lean fast paths and their
  package fallbacks stays until the switch, as the differential oracle.
- **Amendment (maintainer, 2026-11-27, Cut 27 decision 10 and
  amendment_fee_split).**
  - **A0 retires as an anchor.** The parity gate runs A0's eight workloads
    live against the pin. Cut 27's recorded pin outcomes (decision 7,
    LDG-3282: `dev/lean_core/parity/evidence/ldg3282`, records under
    `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f`) replace its records.
    The test cut's external anchors become those outcomes and the v0.2.2
    real-data reference. A0's retirement replaces its anchor role only, not
    unrelated negative proofs.
  - **Obligation 7 leaves the switch.** The store-write levers, with the
    parked stored-format question, move to their own cut after the switch,
    with their RFC.
  - **The compiled FIFO stays inert until WS14 (unchanged).** Its R
    wrappers and `spot_fifo.cpp` remain, and only the selector's two
    admission checks run (LR-25).
  - **The private Sharadar reference** runs at Cut 28's gate, by the
    maintainer.
  - **The deferred resource gates are not claimed by Cut 27.** WS9b's
    integrated parent, worker and resource evidence, the first
    checkpoint's residuals, and the D3 capacity, terminal, finalization and
    reader peaks are taken on the final switch candidate and the new pin
    before deletion is accepted (Cut 28). The earlier single-cell memory
    waiver is not generalized.
  - **One fee split (Cut 28).** The stored-run fills reader
    (`R/accounting-replay.R`) calls `ledgr_fill_leg_fees()`, the one
    implementation of the split rule that the fold uses. A witness compares
    a run's fold leg fees with its stored fills reader exactly. The
    LDG-3279 probe found that 34% of two-leg fills differ in the last bit,
    and 13 of 222 pure closes split differently. Stored readers' leg fees
    may change in the last bit; that is Cut 28's identity and release
    impact.
- **Amendment (maintainer, 2026-11-28, after the two holistic reviews and
  the inventory row review).** The reviews are in the packet:
  `holistic_review_codex.md` (A), `holistic_review_claude.md` (B), and
  `inventory_row_review.md` with re-reviews 1 and 2 (closed
  PASS_AFTER_PATCHES at `5dd9e3ae`).
  - **Decided.** Rules-ledger entry LR-29 is approved. Deletion-readiness
    [addendum 1](../rfc/rfc_lean_core_deletion_readiness_v0_2_3_addendum.md)
    is accepted: it classifies the eight rules implemented twice that the
    reviews found, so switch obligation 3 is met for them. Inventory row
    R135 takes option (a): D25 scans the whole fold kernel.
  - **The lot kernels merge in Cut 28** (addendum Section 3, option (b)).
    fifo.R's kernel becomes the package kernel under the package names.
    Opening import, replay and terminal dispositions move onto it, and the
    old body goes. That keeps contract-execution-fold-carrier's "one typed
    lot implementation" and rule 6 at every cut. The FIFO parity check is
    extended to the opening-import and terminal-disposition streams.
  - **Into Cut 28**, besides the addendum's eight classifications:
    - LR-29's debug-only kind check in lean P3, with
      `ledgr_fold_plan_event_kinds()` moved out of R/fold-engine.R;
    - the hydration helpers in the feature-engine fingerprint (A H1);
    - the deletion list redone, with debug comparators and the old P3 seat
      counted (B H2);
    - the runner's second preparation path deleted (A H4, B H7);
    - the bar-packet arm and read counter of the fold history service
      (A H5);
    - the dead execution-spec fields (A H6, B H6);
    - the duplicated risk-plan and spec validation (A H8);
    - the quadratic rejection buffer (A H9, B H4);
    - the terminal indexes, prepared once (A H10);
    - the diagnostic-writer buffers (B H5);
    - the stage headers, recording writes made through helper closures
      (B H12).
  - **A product cleanup cut after the test cut, before the WS14
    checkpoint.** The package-side items not tied to the switch:
    - the feature payload round trip (A H2);
    - the dead context accessors (A H3);
    - the membership guard's pairwise work (A H11);
    - the walk-forward score frames (A H12);
    - the second carry replay (A H13);
    - the per-row timestamp formatting (A H14);
    - the output handler's second append boundary and dead methods (B H8);
    - finalisation's re-reading and re-validation (B H9);
    - the shadowed names and design-history vocabulary (B H11, H13, H14).

    It follows the subtraction cut's rules below. It adds no behavior and
    changes no registered test, fixture or oracle. It records its removed
    line count and its identity impact under rule 5. A finding that turns
    out to need a behavior or contract change goes to its owner. WS14
    measures after it.
- **Old-code citations (maintainer, 2026-11-04).** Before the switch cut
  deletes the current fold, it tags the last commit with the old core as
  `pre-lean-core` and adds one sentence to `inst/design/README.md`: code
  citations in RFCs, packets and reviews dated before the switch refer to
  that tag. Historical artifacts stay where they are; nothing is archived.
  Living indexes such as `decisions.md` are repointed in the switch cut.
  The design manual (`inst/design/manual/`) is not repointed; it is
  rewritten against the new core after the switch, as its own
  documentation workstream.
- **Subtraction cut.** One cut implements the accepted deletions. It adds
  no behavior and changes no registered test, fixture or oracle. Its
  evidence is the removed line count, the rule-17 baseline after the cut
  (empty, or each remaining entry with an accepted reason) and its identity
  impact under rule 5. A finding that needs a behavior or contract change is
  routed to its owner, not done here.
  The switch's frozen-test rule permits only individually approved mechanical
  remaps and the semantic test dispositions explicitly authorized by pulse
  plumbing Sections 4 and 7, with unchanged fixtures and retained witness
  strength. Its enumerated behavior/identity/contract changes are an explicit
  exception to the subtraction cut's no-behavior rule. Historical test and
  evidence records are not rewritten.
- **Test suite (maintainer, 2026-11-02).** The suite grew the same way: on
  2026-11-02 it held 221 test files and 81,023 test lines against 65,287
  product lines, about 1,300 blocks and 10,500 expectations, and the
  ordinary fast lane ran about 211 s against its 112 s bound. Every ticket
  and review round added blocks and witnesses; none removed any. The same
  two reviewers also read the suite, organized by contract through the
  claims registry rather than by the workstream that added each block. A
  block is kept when it detects a registered claim or a registered mutation
  that no other kept block detects; otherwise it is a deletion candidate.
  The reviewers look in particular at tests of the build process rather
  than the product (for example the governance-report and ticket-evidence
  tests), tests that read or parse source text where a rule-17 detector or
  an executed vignette already covers the drift, documentation text checks
  that executed articles already gate, and files named after a workstream
  or version rather than a contract.
- **A0 no longer runs cleanly (finding, 2026-11-02).** The A0 output-freeze
  harness (`dev/bench/v0_2_3_output_freeze/`), one of the external anchors
  below, has been stale since Cut 7. Its `run_db_live` path calls the
  removed `ledgr_backtest()`. The `avail_incomplete` and `failures` fixtures
  call `ledgr_experiment()` without the now-required `opening`. The
  `dense_risk_features` strategy reads the retired `ctx$feature`, and
  `dense_dividend_state` returns an undeclared state field, so every run and
  sweep candidate of those two fails at its first pulse instead of the
  recorded DONE. Found by the withdrawn cut 8 runtime prototype. A0 is
  repaired, or explicitly retired as an anchor, before the test cut relies
  on it; the repair is a small chore cut of its own and re-records A0 only
  where an accepted change explains the difference.
- **Fold-core tests are rebuilt, not pruned (maintainer, 2026-11-02).** The
  tests of the fold core (entry, preparation, the E/P1-P5 stages, the
  carrier, accounting replay, publication and finalisation) are written
  again from the contracts; the rest of the suite is pruned as above. The
  new fold-core suite has three layers: reference runs on a small set of
  fixtures compared byte for byte with recorded results (the v0.2.2
  real-data reference, A0 and the dense oracle stay the external anchors;
  since the Cut 27 amendment above, Cut 27's recorded pin outcomes take A0's
  place);
  invariants checked on every such run (cash conservation, positions equal
  to their lots, fee reconciliation, and no lookahead: perturbing later bars
  changes no earlier decision); and one negative witness per registered
  claim, named for its contract. The first test file and the shared fixture
  helpers are written deliberately, by the maintainer or under a tight
  brief, before agents extend them, because later tests copy the first ones.
- **Self-documenting (maintainer, 2026-11-02).** A reader, human or agent,
  can tell from the suite alone what each test checks and why. One file per
  contract topic, named after it. Each block's title states the claim as a
  sentence, and the block declares its metadata in code at its head: claim
  ID, contract address, oracle kind (reference, invariant or negative
  witness), the mutants it is expected to detect and, where it guards a
  past defect, one line on that defect. Fixtures are few, named for what
  they contain and described where they are built. Test names and files
  carry no ticket, workstream or version IDs; history stays in git. A
  failing assertion says which contract rule broke. The in-file metadata is
  the single source: the contract-to-test-to-mutant index is generated from
  it and checked for drift, and it replaces the hand-maintained claims
  registry for the fold core rather than adding a second record. The pruned
  remainder of the suite adopts the same form wherever the test cut merges
  or rewrites a file.
- **Proof before retirement.** A recorded mutant set covers the fold core:
  the registered mutations plus a generated batch (for example off-by-one
  positions, a dropped fee, a flipped comparison, a missed carry). The old
  suite's detected set is recorded first. The rebuilt suite must detect
  every mutant the old one detects, or carry an accepted reason for each
  miss (such as an equivalent mutant). Only then are the old fold-core files
  retired and the claims registry remapped to the new blocks; that record is
  the stated reason AGENTS.md requires for the test change.
- **Order.** The product subtraction cut runs with the test suite frozen,
  so the old tests are the safety net for the deletions. The test cut
  follows with the product frozen: the fold-core rebuild with its mutant
  proof, and the subtraction of the rest, where each removed or merged
  block carries its stated reason in the ticket evidence. Both cuts precede
  the WS14 checkpoint, and so does the product cleanup cut after the test
  cut (amendment of 2026-11-28, "Lean core switch" above). The test cut's evidence is the mutant record, the
  removed and added block and line counts, every registered claim still
  detected and the fast-lane time against its bound.
- **Test rules in governance (maintainer, 2026-11-30; routed here).** The
  old suite grew without design: agents add a test per ticket because their
  workflow says so (AGENTS.md "Ticket Workflow" step 2: "Add or update tests
  for the acceptance criteria"), each written from inside that ticket. Cut 29
  found the result: about 98,000 test lines, much of them source-text,
  call-count, documentation-text, tombstone and paperwork checks, still
  missing a third of the registered faults. After the cleanup (the test cut
  and the product cleanup cut), one governance chore codifies the rules the
  test cut established, so later work keeps them:
  - test files by contract topic, never named after a ticket, workstream
    or version;
  - every block names the contract rule-group address or the defect it
    protects; the claims view requires it;
  - fixed oracle kinds: a literal value, the recorded pin, or the shared
    invariant checker; a comparison of two current paths or with copied
    old code is not sufficient alone;
  - a short list of what is not tested, each with its reason: source text
    outside the structural gates the contract names, call counts the
    contract does not state, documentation wording, retired names, helper
    shapes;
  - shared fixtures by default (one master per snapshot shape, decision 6
    of Cut 29); a block that builds its own states why;
  - line and fast-lane time budgets per layer recorded in
    `tests/test-gates.yml`; growth needs a stated reason;
  - the agent rule in AGENTS.md replacing step 2: add a test only for a
    contract rule or a found defect, and first extend the existing test of
    that rule.
  Enforcement stays light: the AGENTS.md rule, the required rule address in
  the claims view, and review; no new checker that polices tests (the
  withdrawn rule-17 prototype is the precedent). The homes are AGENTS.md,
  `tests/README.md`, `tests/test-gates.yml` and `rfc_cycle.md` where it
  describes ticket evidence. The chore drafts the text from Cut 29's
  accepted form and the maintainer accepts it; it changes no product code,
  test or oracle.
- **Test lanes (maintainer, 2026-12-02; routed here).** The fast lane is
  also CRAN's set and grew from 70.8 s to 306 s locally before Cut 29,
  because an undeclared block is fast and nothing bounds a change's cost.
  The [test-lanes RFC](../rfc/README.md#test-lanes) settles the design. The
  governance chore above becomes a small governance cut that also
  implements that RFC's accepted synthesis:
  - two memberships, `fast` and `review`; CRAN runs `fast`;
  - every block declares its profile; the existing scanner fails closed on
    a missing declaration instead of defaulting to `fast`; migration writes
    today's effective profile once;
  - fast admission and demotion name the failure condition or promise and,
    for a demotion, the surviving detector and the detection delay;
  - the ordinary and CRAN bounds frozen after Cut 29's authorized reset;
    the local reference run binding at every cut close and before a
    release; a raise needs a reasoned maintainer decision;
  - a non-gating per-change cost report in CI from the runner's census;
  - affected review blocks run before a change that adds review-only
    evidence, or touches behaviour only review blocks protect, is handed
    off; every cut close runs the whole review profile locally (decision
    M2, 2026-12-02), since no CI run executes review on cut work before the
    release tag.

  The fail-closed profile is a rule of the existing control plane and the
  cost report reads the existing census; neither is a new checker that
  polices tests. Order: after the product cleanup cut and the second test
  cut below, before WS14. If the
  synthesis is not accepted when the cut is drafted, the chore proceeds
  with the rules above and the lanes wait for their own cut.
- **Second test cut: keep-list (maintainer, 2026-12-02).** Cut 29 removed
  a third of the suite and the remainder is still about as large as the
  product. After LDG-3298 the suite holds 107 files, 59,397 lines and 821
  blocks against 66,290 lines in `R/`; the review profile takes 1,292 s
  locally. A scratch reading of run 2's records
  (`dev/test_cut/evidence/ldg3298/run2/`) against the surviving blocks,
  which the cut re-records before it relies on it:
  - 417 blocks detect at least one of the 118 distinct registered faults,
    and 39 of them (about 1,500 lines) detect all 118. The fold topic files
    hold 391 blocks and 15,476 lines;
  - the claims view holds 811 claims for 821 blocks, citing about 70
    contract rule groups. A claim per block makes "keep the detector of
    every claim" keep every block;
  - by text search, about 386 blocks (26,300 lines) call non-exported
    functions through `ledgr:::`, and about 52 blocks (5,600 lines) read
    source, documentation or design files as text.

  Cut 29's method kept a block unless its removal was argued, block by
  block and claim by claim (eleven bundles, 18 review verdicts, three
  correction rounds). Its cost grew with the number of blocks, and it has
  reached its floor. The second cut turns the burden round: a block stays
  only when it is on the keep-list.
  - **Cut 29 is not reopened.** LDG-3299 closes it as ticketed, with its
    timing records and bound reset. Where its decision-11 count leaves the
    maintained suite above `R/`, the maintainer's recorded exception may
    cite this cut as the reason.
  - **Measure once.** One instrumented run of the fast and review profiles
    on the frozen product records which product lines each block executes.
    It is a throwaway measurement: a results table, no new test, no new
    fault and no recurring gate. The cut's draft states its wall time
    before it runs.
  - **One confirmation fault run (maintainer, 2026-12-02).** Run 2's
    records select the fault cover but do not prove it. Run 2 executed
    about 700 blocks in one process per fault, on the product before the
    cleanup cut, and a block can owe a detection to a neighbour (F2's
    report: old LTB-0556 caught `reused_lookup` only through cross-run
    cache contamination). So after the keep-list is built and reviewed,
    the registered faults run once against the kept selection alone, under
    run 2's conditions, before any block is deleted. No fault is added and
    the run does not recur; the draft states its wall time. Kept blocks
    keep their setup, fixture and oracle. A fault the kept selection
    misses gets its run 2 detector back on the list, or an accepted reason.
  - **Faults after the product cleanup.** The faults are text edits at
    anchored sites in `R/`. `dev/test_cut/faults.R` re-anchors a site the
    cleanup moved; a layout change alone never retires a fault. A fault
    whose target code the cleanup deleted retires with that stated reason.
    The confirmation run uses the re-anchored set.
  - **The keep-list.** A block is kept when it is one of:
    1. the smallest set of blocks whose run 2 detections cover every
       registered fault, as confirmed by the run above;
    2. for each contract rule group, the cheapest blocks that detect its
       stated rules, by oracle kind (reference, invariant, negative
       witness). The draft lists each group's rules once from
       `contracts.md`; a rule without a kept detector is named as an
       accepted gap or gets a block;
    3. the end-to-end reference runs against the recorded pin outcomes,
       and the shared invariant and lookahead checkers;
    4. a block the maintainer names.

    The v0.2.2 real-data reference is the existing private protocol, not a
    package test; this cut does not touch it.
  - **Item 2 is the cut's judgement work.** Registered faults exist only
    for the fold core. Elsewhere (snapshot, persistence, identity, results
    and the rest) "detects a rule" can only mean that the block asserts
    it, as read. The work is bounded by the size of the contract, not by
    the number of blocks: one agent proposes the blocks per rule group,
    the other model reviews the proposal, and the maintainer receives the
    list of gaps.
  - **What goes with the blocks.** Deleting blocks alone leaves most of
    the lines. Removed with them: file-local helpers no kept block calls
    (about 10,000 lines of the test files sit outside blocks), shared
    helper functions no kept block names, and the pin fixtures, extractor
    topics and recorded refusal cases no kept block reads.
  - **Everything else is deleted, by class.** Each class carries one stated
    reason in the ticket evidence, which is the reason AGENTS.md requires
    for a test change; a deleted block needs no reason of its own. The
    classes named now: second and further detectors of one rule; blocks
    that call non-exported functions where a kept public-path block
    detects the same rule; and text checks of source, documentation or
    design files outside the structural gates the contract names.
  - **Unique coverage is the one per-block check.** A deletion candidate
    that alone executes some product lines is listed. For each, either the
    block is kept under item 2, or the lines are recorded as a product
    finding (code reached from no public entry) and routed to its owner;
    the product stays frozen in this cut.
  - **Claims.** The claims view shrinks to the kept blocks. Claims of
    deleted blocks retire with their class's reason; this replaces Cut 29's
    per-claim retirement argument for this cut only.
  - **Review.** The keep-list and the class reasons are reviewed once,
    before any deletion. Deleted blocks are not reviewed one by one.
  - **Expected size.** About 150 to 250 blocks and 12,000 to 18,000 lines
    under `tests/testthat`, helpers included, an estimate and not a gate.
    A keep-list well above that returns to the maintainer before deletion.
    The evidence counts by Cut 29's decision-11 rule (maintained test
    source wherever it lives, and fixture bytes), before and after, with
    files, blocks and claims, the fast and review times, the keep-list
    with the item that keeps each block, the class reasons, and the
    confirmation run's record with every retired fault's reason.
  - **Lane ceilings.** The test-lanes synthesis initializes its ceilings
    from the closed Cut 29 tree, and that stands. This cut records the new
    fast and review times; lowering a ceiling to them is a maintainer
    decision at its close.
  - **Order.** Cut 29 close, then the product cleanup cut, then this cut
    with the product frozen, then the governance cut, then WS14. The
    product cleanup keeps Cut 29's wider suite as its safety net, and this
    cut then also drops the tests of what the cleanup removed. The
    governance cut codifies the rules from this cut's accepted form as
    well as Cut 29's, and sets its per-layer budgets from this cut's
    closing counts.

### WS14. Performance convergence checkpoint

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core only,
> the pulse-plumbing amendment supersedes the addressed clauses below. Shipped
> behavior changes only at the switch; unrelated rules and historical
> rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) and the
> [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

After the execution paths, strategy context, context frames, accounting
readers and typed persistence have reached their surviving v0.2.3 shape and
the WS14a subtraction cut has landed, run
the shared timing harness and full peer suite as one attributed performance
checkpoint. Separate cold setup, warm no-fill pulse cost, strategy work,
warm book construction/finalisation/teardown, feature and indicator
preparation, candidate dispatch, marginal fill cost, durable publication and
result reads. Report ephemeral and durable ledgr separately and compare only
semantically qualified peer cells. Attribute the durable premium with internal
phase clocks; do not add a public full-output ephemeral mode merely to create
a benchmark counterfactual.

The provisional stretch objectives are 100-200 microseconds per ordinary
no-fill pulse, at most 10 microseconds of marginal work per fill, an ephemeral
array-friendly lane within about 3x PMwR, and a durable lane within about 2x
its matched ephemeral lane. These are design objectives, not claims or gates,
until the post-consolidation record fixes the exact workload boundaries and
noise protocol at the cut.

If the record misses a fixed target, one bounded optimization cut owns the
largest measured remaining costs. It may remove redundant validation after a
trusted carrier boundary, reuse flat contexts and buffers, prebind strategy
and feature access, precompute pulse invariants, fuse vector stages, avoid
unretained diagnostics, batch publication or keep measured state resident.
It may introduce a compiled kernel only when the profile shows that ordinary R
representation and allocation work is no longer the dominant cost. If meeting
an accepted target would require making compiled execution the default, WS14
returns that choice through a focused Type 2 decision before implementation;
the R implementation remains the executable oracle and no second semantics is
permitted. The cut may not otherwise create a second execution path, relax
point-in-time or accounting rules, or weaken evidence and reproducibility. If
the targets are met, it closes as a measurement and disposition record with no
product change.

WS3 reruns the affected peer cells after any product change. Release
certification records the final targets, results and any consciously accepted
semantic premium; it may not describe an uninvestigated miss as unavoidable.

**Sharadar stage profile (2026-11-29).** Use the Cut 28 H1 profile
(ledgr-research commit 8d65a09,
`experiments/v0_2_2-reference/data/h1_cut28/profile.csv`) to pick measurements
for the final checkpoint. One profiled monthly momentum run on the switched
core took 43.1 s end to end. Three costs account for about 26 s:

- Cold snapshot open and verification, 10.4 s. Separate DuckDB ordering and
  retrieval from encoding and hashing. Compare a fresh process with repeats on
  the same open snapshot to measure proof reuse. If a part-wise approach would
  change the guarantee of a verified open, route it through a focused design
  decision before implementation.
- P1 valuation and settlement, 9.1 s in the single run and 9.84 s of the
  slower worker's 14.53 s task in the corrected sweep profile
  (ledgr-research commit 2905c4a,
  `experiments/v0_2_2-reference/data/h1_cut28/profile_workers.csv`). Profile
  mark preparation, corporate actions and strategy-view construction
  separately. Measure these R changes against the same workload:
  - Prepare the plan's disposition eligibility once and consult the due-pulse
    index before entering disposition posting. The current per-pulse
    `any(disposition_eligible)` scans a fixed vector. On the 57,593-row
    Sharadar cash-dividend plan over 7,213 sessions, an all-false vector
    costs about 415 million flag inspections per worker.
  - Skip settlement installation when the plan returns the unchanged book.
    On cash-only postings, update cash and the event sequence directly.
    Preserve clock refusals, posting order and position-change records.
  - Build the full named strategy view only when a decision is due. Use
    prepared mark columns for valuation and scheduled-skip evidence.
  - Carry integer instrument positions and mark/restriction codes through
    P1 so provider and valuation outputs need one representation. Measure
    summing held positions directly in the existing run-axis order.
  Check exact marks, ledger, equity, stop conditions and diagnostic records
  on the single run and sweep. Consider a narrow compiled mark kernel if
  mark computation still dominates after these R changes.
- Feature and history preparation, about 6.5 s (4.17 s feature calculation and
  evidence, 2.35 s bar/history substrate). Attribute gap treatment, evidence
  construction and causality checks. Compare warm sweeps with and without
  reusing the output of `ledgr_precompute_features()`.

Recheck the attribution on a real-data minimum-variance run and include it
in the existing cold, warm and sweep comparisons before choosing the
bounded optimization work.

Publish the final peer benchmark on [blechturm.com](https://blechturm.com/)
alongside the v0.2.3 release, and feature it in the release announcement. Use
the final WS14 record after any affected peer cells have been rerun. Explain
which workloads are comparable, distinguish end-to-end and warm timings, and
link the methodology and reproducible records.

- **Amendment (maintainer, 2026-11-02, ID matching):** no per-pulse ID
  matching inside the fold. Internal reads use integer positions prepared once
  per run or candidate (the run axis and `context_pos`); `match()`,
  name-indexed `x[ids]`, `setNames()`, `setdiff()` and `unique()` on
  instrument IDs do not run per pulse. The one unavoidable boundary, the
  strategy's named target vector, first checks
  `identical(names(targets), axis_ids)` and skips matching when it holds;
  otherwise it matches once with `collapse::fmatch()`. Evidence: a local probe
  (500 IDs, collapse 2.1.8, 2026-11-02) measured per call base `match()` 8.5,
  `fmatch()` 2.5, name-indexed `x[ids]` 11.0 and a prepared integer read 3.0
  microseconds. The shape audit (`dev/spikes/shape-audit/`, P1, P9, P11, P12)
  counts about 25 name-indexed lookups per pulse, roughly 0.3-0.5 ms or a
  tenth of the post-WS4b no-fill loop. At the stretch target, 25 `fmatch()`
  calls alone would use a third to half of the pulse budget, so the rule is
  removal, with `fmatch()` only at the boundary.
- **Amendment (maintainer, 2026-11-03, quiet pulses and R options):** on most
  pulses of an ordinary strategy nothing changes: targets equal holdings and
  nothing fills. Today such a pulse still runs planning, applying, commit and
  per-pulse valuation. The checkpoint considers, alongside the options
  above:
  - exact quiet-pulse skipping: a pulse with unchanged targets, no fill and
    no event does no planning, apply or commit work beyond what its
    evidence requires;
  - valuation over a stretch without fills as one product of held
    quantities and the prepared price matrix, instead of per-pulse
    bookkeeping;
  - computing once per run what a fixed basket without status or lifetime
    facts would otherwise recompute every pulse (membership, availability
    views, masks);
  - a declared path-independent strategy form whose signals are computed
    over the whole run, which changes the strategy contract and needs its
    own RFC.

  The maintainer parked the first two on 2026-11-02 until the waste is gone;
  they are raised here, at the checkpoint, not in earlier cuts. Each option
  is evaluated by a bounded spike under `spike_protocol.md`, measure first:
  the first probe counts quiet pulses on the peer workloads and what each
  costs. The R implementation stays the oracle, and a compiled stage is
  considered only for a stage that still dominates after these R options.
- **Lean-core cap (maintainer, 2026-11-03): none.** v0.2.3 ships with the
  WS16 lean core however long it takes ("correct and fast" over an earlier
  release). The quality escalations stay: failing the memory or kernel
  prerequisite, or a third correction round on any workstream, stops that
  work for maintainer disposition. The re-estimate after the first memory
  and kernel checkpoint is a progress report, not a gate. With the lean
  core, the objectives above are aspirations measured on the switched core
  (lean-fold-core synthesis Section 7).
- **Amendment (maintainer, 2026-11-03, FIFO kernel and dependencies):** the
  R-floor and lean-FIFO spikes (`dev/spikes/r_floor/`,
  `dev/spikes/lean_fifo/`) show the one FIFO lot kernel is the largest cost
  of a lean fold on trading workloads. Book copies cost nothing measurable,
  so copy-on-modify stays; per-call validation, the dust helper and generic
  arithmetic are the cost. Decisions:
  - the lean core takes a lean R implementation of the same kernel,
    bit-identical to today's (2.2 to 2.5 times faster in the spike), with
    validation once at a trusted boundary (subject to R1-R5; contracted lot
    refusals stay), and keeps the lot book in a typed
    representation inside the fold, converting only at its edges;
  - no new dependency for compiled kernels. quickr matched bit for bit and
    was 5 to 6 times faster, but adds Fortran, a young build-time tool and
    cross-compiler exactness risk; it is parked on the horizon;
  - if WS14 still finds the FIFO kernel dominant after the R options, its
    compiled form is C++ through the existing cpp11 dependency, built with
    `-ffp-contract=off`, with the lean R kernel as its oracle and the Type 2
    decision this section already requires; that same change retires the
    opt-in `spot_fifo.cpp`, so ledgr keeps one R oracle and at most one
    compiled FIFO.
  - Rebaseline floor v1 here after switch, retaining its frozen WS16 record;
    compiled FIFO follows R12 and this section's existing Type 2 gate.
- **Measured history-read cost (2026-11-03), review input.** On a real
  context from `ledgr_pulse_snapshot()`, `ledgr_history_matrix()` costs
  about 240 us for a 5-session bar window over 10 instruments and 450 us
  for the same feature window; a 252-session feature window over 500
  instruments costs 12.6 ms, against 750 us for the same bar window
  (`dev/spikes/data_layout/q7_history_read.R`). A strategy reading one
  feature window per pulse pays more for that read than the whole lean
  pulse budget. The lean core replaces this path (lean core skeleton RFC,
  history admission); until the switch, the feature-window growth is a known
  cost of the current core.

## 4. Cut strategy

- First cut: WS1, after A0. WS2, C4 and the Phase A chores may form a second
  small cut.
- Each later workstream gets its own cut; a cut may split one when its
  evidence is independent. The accepted typed-accounting synthesis is the
  named exception: WS7 and WS8 are two reviewed workstreams in one ordered
  cut and one store rebuild. The accepted per-pulse durable records synthesis
  adds WS15 as a third reviewed workstream of that cut, sharing its store
  version; the cut writer may move WS15 into an adjacent prerequisite cut.
  Low-stakes choices are batched for the maintainer at acceptance.
- Completed Cut 11 is the named WS7 -> WS8 -> WS15 packet: workstreams 23-25
  and nine operative tickets across LDG-3200-LDG-3209, closed by the
  maintainer on 2026-11-05.
- WS4a and WS4b are separately reviewed workstreams. Their focused design
  decides whether they use adjacent cuts or one ordered packet; either way,
  WS4b cannot begin or inherit evidence until WS4a is accepted.
- RFC-track work needs no cut; its implementation does.
- The final cut is the release cut of rule 8.
- WS14a is one review round and two cuts (product subtraction with tests
  frozen, then the fold-core test rebuild and remaining test subtraction
  with product frozen), after the WS7/WS8 cut and before the WS14
  checkpoint. With WS16, the product cut is the lean core switch cut.
  Three cuts follow the test cut, in this order, before WS14: the product
  cleanup cut (2026-11-28), the second test cut with its keep-list
  (2026-12-02) and the governance cut (2026-11-30, 2026-12-02).
- WS16 runs as reviewed workstreams under `dev/lean_core/`, each cut on its
  own; none changes `R/` until the switch cut.
- Cut 12 is WS16's first checkpoint: workstreams 26-28 and
  LDG-3211-LDG-3217, accepted by the maintainer on 2026-11-06.
- WS14 is conditional on its checkpoint: one measurement/disposition cut,
  with at most one bounded product-optimization workstream before the final
  release rehearsal.

## 5. Explicit non-goals

Shorting and leverage; orders and the OMS (after PIT fundamentals); trained
model lifecycle; derivatives and FX; compiled-default changes; PIT
fundamentals (after CRAN, which is undecided: rule 9); public `ledgr.crypto2` (separate packet); a cash
default (demand-driven); a decision-graph recorder; state-storage redesign
without a measured case; telemetry redesign (H7); vectorbt or LEAN rows.

The 2026-11-27 transition-policy scenarios do not add RL algorithms, a torch
dependency, fitted-policy artifact support, interactive simulation sessions,
or an additional execution mode. These remain outside this release.

The compiled-default non-goal remains binding unless WS14's post-consolidation
profile triggers and the maintainer accepts the focused Type 2 escalation
defined there.

## 6. Maintainer decisions recorded in this revision

- **A.** Consolidation precedes the strategy API runtime (dense freeze and
  synthesis D3); preparation starts earlier.
- **B.** Inventory proposals accepted as proposed: C13 separate packet; M3
  keep path; H4 per-block decisions; H7 deferred; R4 absorbed by U3 with its
  obligations; D1 and D2 deferred, Q16/Q18 to execution policy.
- **Scope, 2026-10-28:** WS8 stays; economics implementation stays; the full
  peer suite stays, with timings after WS4b and WS8; CRAN-only chores are
  conditional on v0.2.3 becoming the CRAN release.
- **Typed accounting, 2026-10-29:** the maintainer accepted the focused
  synthesis after Type 2 response and Type 1 final review. One wide typed
  ledger, cash authority, lot-derived position authority, one validator and
  replay, the named `inline_summary()` exception and schema-125 refusal bind.
  WS7 then WS8 form one cut after WS4b with one rebuild; WS3 and WS9 verify the
  full-workflow runtime and bounded-memory claims.
- **Typed fold carrier, 2026-10-29:** the maintainer decided that the common
  P1-P5 representation must be typed and cleaned before the execution paths
  are consolidated, not after. The dense oracle is frozen first. WS4a then
  establishes one fixed state/decision/event/diagnostic contract for both
  existing modes; WS4b removes the redundant path against that contract.
  WS7 and WS8 consume the carrier but retain ownership of reader consolidation,
  typed durable storage, schema 125 and removal of accounting-critical JSON.
- **Performance convergence, 2026-10-31:** the maintainer made PMwR a serious
  performance constraint rather than a report-only peer. After the surviving
  v0.2.3 core is measured, WS14 owns one bounded response to the largest
  remaining costs while preserving one execution semantics and ledgr's
  point-in-time, accounting, evidence and reproducibility guarantees.
- **Peer scaling, 2026-10-31:** the observed suite distinguishes process-cold
  setup from the large warm lifecycle cost of every independent book. WS3 now
  measures actual parameter grids, WS9b owns bounded candidate batching, and
  WS14 attributes warm lifecycle and feature preparation explicitly. A
  compiled default remains out of scope unless a measured miss passes the
  named Type 2 escalation.
- **WS4b behavior, 2026-11-01:** the Cut 6 choices are the bar-native
  pulse clock, strict dense completeness, removal of `ledgr_backtest()` and
  structured final-pulse non-execution, plus the Option B rule that a fixed
  basket is the full-membership, always-tradable, never-stale case of the
  canonical substrate. They preserve one execution semantics and do not
  authorize an alternate dense policy or inferred venue clock.
- **Entropy, 2026-11-02:** cleanup rounds kept losing ground because agents
  copy the nearest existing pattern, and per-diff reviews add code but
  rarely remove a layer. Rule 17 enforces the hot-path bans with a
  shrink-only test from the next drafted cut; WS14a reviews the surviving
  core once for deletion and lands one subtraction cut before WS14 measures.
  The documentation gets one editorial pass at the end of the plan (WS12),
  fed by a widened R2 decision that moves background articles to
  blechturm.com. The test suite gets the same review and its own cut, run with the product
  frozen, after the product cut: the fold-core tests are rebuilt from the
  contracts and retire the old ones only after a mutant comparison shows
  the new suite detects everything the old one did; the rest is pruned.
- **Per-pulse durable records, 2026-11-03:** ledgr is a research
  backtester, so a run keeps what cannot be rebuilt and rebuilds the rest.
  The maintainer accepted the synthesis after a PASS final review:
  pulse-level resume is retired (a crash already restarted at pulse 1), the
  logical decision trace and every explanation stay exactly as today, rows
  are omitted physically only when rebuilt exactly, and no read executes
  strategy code. Routed as WS15 into the ordered WS7/WS8 cut.
- **Post-warmup `NA` in indicator output, 2026-11-04:** an indicator that
  is undefined at a cell says so with `NA`; ledgr discloses it with
  `calculation_non_finite` rather than refusing the run, so authors are not
  pushed toward sentinel values. `NaN` and infinite values still refuse.
  `series_fn` output follows the `fn` path. Routed as a WS12 chore cut.
- **Portfolio transition policies, 2026-11-27:** the maintainer directed
  U2 to cover state-dependent adjustment through the existing strategy
  grammar, U3 to exercise reusable transition functions, and the post-switch
  sweep seed to consider future repeated simulation. No new workstream,
  implementation ticket, model lifecycle or session API is authorized. The
  remaining research ideas stay in the horizon.
- **Test rules in governance, 2026-11-30:** the test suite grew without
  design because agents write a test per ticket. After the test cut and the
  product cleanup cut, one governance chore codifies the test cut's rules
  (topic files, a named rule per block, fixed oracle kinds, a not-tested
  list, shared fixtures, per-layer budgets, and an agent rule replacing
  "add tests for the acceptance criteria"). Routed in WS14a.
- **Test lanes, 2026-12-02:** the fast lane is also CRAN's set and grows
  with every feature. The test-lanes RFC (two memberships, explicit profile
  failing closed, a binding local ceiling frozen after Cut 29, a CI cost
  report) is implemented by the WS14a governance chore, which becomes a
  small governance cut after the product cleanup cut and before WS14.
  Routed in WS14a.
- **Second test cut, 2026-12-02:** Cut 29 took the suite from 96,764 to
  59,397 lines, and 39 of its 821 blocks detect every registered fault.
  Pruning block by block has reached its floor because each block carries
  its own claim. Cut 29 closes as ticketed. A second test cut, after the
  product cleanup cut and before the governance cut, measures per-block
  coverage once and keeps only a keep-list (the fault cover, the cheapest
  detectors per contract rule group, the end-to-end references and the
  maintainer's named blocks); the rest is deleted by class, and the claims
  view shrinks with it. One confirmation run of the registered faults on
  the kept selection, after the cleanup and before deletion, proves the
  cover; no fault is added. Routed in WS14a.

A, B and the scope answers were accepted with this plan on 2026-10-28. The
typed-accounting and typed-fold-carrier amendments were accepted on
2026-10-29; the performance-convergence and peer-scaling amendments were
accepted on 2026-10-31; the WS4b behavior amendment was accepted on
2026-11-01; the entropy amendment was accepted on 2026-11-02; the
per-pulse durable records routing was accepted on 2026-11-03; the test-lanes routing (revision 19) and the second test cut (revision 20) were directed by the maintainer on 2026-12-02.

## 7. Release definition of done

- Every accepted cut closed with its evidence in `tickets.yml`.
- One execution core, one output handler, one typed fold carrier, one result
  reader and one typed durable accounting batch.
- The strategy API implemented, its pattern article executed and cold-read.
- Economics RFCs accepted and implemented.
- RNG equivalence passing; memory and worker budgets set.
- Dense parity lane, A0 (since Cut 27: the recorded pin outcomes that
  replace it as an anchor) and the v0.2.2 reference reproduced or each
  difference decided; full peer suite timed after the consolidations; WS14's
  targets met or each remaining premium measured and consciously accepted;
  warm independent-book and actual parameter-grid scaling both recorded.
- WS14a review dispositioned and both cuts closed; the rule-17 baseline
  empty or each remaining entry carrying an accepted reason; the fold-core
  tests rebuilt, self-documenting, with a generated contract-to-test index
  and a mutant record showing no unexplained loss; every
  registered claim still detected and the fast lane within its bound.
- The second test cut closed: every kept block on the keep-list, every
  contract rule group with a kept detector or a named gap, and every
  registered fault detected by the kept selection in its confirmation run,
  or retired with its reason.
- The R2 documentation decision accepted and the editorial pass closed; the
  strategy-authoring teaching examples render and pass the cold read, and
  the background articles are moved to blechturm.com and linked.
- Debt M1, M5, H5b closed; plots signed off.
- Final format/data freeze, one lake rebuild, an integrated release record.
- A certified candidate promoted under the WS13 process.
