# Cut 3 review, round 1

**ACCEPT_AFTER_CHANGES.** Mode: Type 1 coverage, then Type 2 challenge. Reviewed
HEAD `96e29f4d58f866549e858396aa75ea1174d1bbab` plus the uncommitted cut-3
`tickets.yml` and packet README proposal (581 added lines). Earlier cuts,
workstreams and tickets are unchanged. This verdict neither accepts the cut
nor authorizes implementation.

Coverage is substantially right: six native peers, five lanes, disjoint
agreement, matched public clocks, one descendant sampler, generation reruns,
explicit-record HTML and report acceptance before retirement have owners.
Independent A0 and immutable `2499dc58`/`9137a722` remain protected. The seven
workstream boundaries are sensible; resolve these executable gaps first:

1. **P1 / Type 2: bind a viable scaling input rule.** `tickets.yml`
   `LDG-3144` fixes simulator shapes, one-share targets and cash `1e7`, but
   delegates transformations/affordability to implementation. Independently
   executed installed `891c23c8`'s public `ledgr_sim_bars(1166L,7200L,
   seed=20260530L,start="2020-01-01")`: 8,395,200 bars; maximum single open
   `1.184452e13`; maximum per-pulse sum of opens `7.287733e13`; 1,082,249
   opens exceed `1e7`. Reproduction: put `x$open` into a 7,200-row matrix and
   evaluate `max(m)`, `max(rowSums(m))`, `sum(m > 1e7)`. This violates the
   existing `dense/timing.R` preparation affordability envelope; it is not
   evidence of an actual native strategy shortfall. `R/sim-bars.R:51-60`
   also warrants OHLC validation as negative drift meets the fixed low floor.
   Specify the common minimal price transformation or capital rule now,
   before outcomes, preserving dimensions and rule meaning; require executed
   OHLC/positivity/affordability checks. A known fixture failure must not
   become a C1 shape loss or runtime censor. Authority: synthesis D3/D9,
   Section 5 scaling cut; `contract-strategy-outputs`.

2. **P1 / Type 1: own migration of every suite source.** `LDG-3150` and
   workstream 8 name authoring examples, while `LDG-3152` presumes the whole
   suite is ready for the WS5 generation. Current
   `dense/recipes.R::dense_transition` reads `ctx$vec`/`ctx$state_prev`, and
   `dense/timing.R` sources it; accepted strategy synthesis D1 removes public
   `ctx$vec`. Explicitly inventory and assign migration/qualification of
   dense, scaling/session, portfolio and PIT recipes plus experiment/timing
   setup consumers. Gate `LDG-3152` on that complete inventory and exact
   economic comparisons or owning-cut decisions. Preserve historical bodies
   on their pinned generation. Authority: peer synthesis D11 and Section 6.2;
   `contract-execution-fold-core`, `contract-strategy-outputs`.

3. **P2 / Type 2: substantiate the cumulative size estimate before acceptance.**
   `scope_and_budget` correctly counts the existing 795 R lines, but its 605
   added-line subtotal leaves no explicit allocation for fresh runners,
   peer-result extraction, scratch checkers/guts, readability counting and
   generation dispatch. The historical ledgr/PMwR recipe files alone total
   184 physical lines before their runner/bootstrap/checker; the proposed
   280 authoring lines must also cover seven quantstrat examples. This does
   not prove impossibility. Supply a file-level allocation covering every
   maintained helper/chunk and source-generation consumer, and the shared
   detector inventory within ten. Keep the 1,500-line stop; an infeasible
   estimate requires maintainer disposition, not packing or deferred surprise.
   Authority: synthesis D11/Amendment 1; spike protocol Sections 4-7.

Executed `dev/spikes/peer_suite_cut3/check.R`: exact scratch native diff PASS;
rank 139 fills/90 pulses, PIT four fills/22 pulses/117 diagnostics. The real
flat-target gut produces zero rank fills and fails as intended. Its limits
are accurately disclosed: no peer, monthly portfolio, survivor, minute,
sampler or performance qualification. No proposal, oracle or product edited.
