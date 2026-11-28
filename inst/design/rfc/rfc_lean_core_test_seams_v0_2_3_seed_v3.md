# Lean Core Test Seams And The Package Debug Mode: Seed v3

- Author: Claude, 2026-11-28, at the maintainer's request.
- Status: accepted by the maintainer on 2026-11-28 ('1: accepted'), after
  re-review 1 PASS_AFTER_PATCHES with its patches applied verbatim.
  Implements nothing; binds LDG-3291 and LDG-3287's debug mechanism.
  R168's R9 choice is decided (option B, Section 7.3).
- Required by: LDG-3284 (Cut 28, workstream 48); interface Section 19.14
  switch obligation 6; Cut 27 amendment_test_inventory (10); cut review 28
  findings R3 (R132's detector) and R7 (the package debug mechanism).
- Consumed by: LDG-3285 (names, dispositions), LDG-3286 (the inventory
  supplement and row reconciliation), LDG-3287 (the move, the installed
  body and the debug mechanism), LDG-3291 (the tests), LDG-3292 (the
  installed-package and worker proofs).
- Evidence: release/v0.2.3 at `a9ee8297` (Cut 28 accepted); the LDG-3285
  name map (`dev/lean_core/parity/evidence/ldg3285/list/name_map.csv`) and
  dispositions (`dispositions.md` Q1, Q2; `population.md` CW-1 to CW-4);
  the LDG-3286 row reconciliation
  (`dev/lean_core/parity/evidence/ldg3286/reconcile/reconcile.csv` and
  `README.md`), which was written against v1.
  `loop.R:N` citations are lines of `dev/lean_core/loop.R` at `a9ee8297`;
  names are written as they are after the switch, through the name map.
- Reviewed record: v1
  ([seed](rfc_lean_core_test_seams_v0_2_3_seed.md)), Type 2 review
  `C:/Users/maxth/ledgr-wt/seam-review-out/seam_seed_review.md`
  (CHANGES_REQUIRED, S1-S12, at `7269cc4e`), with its probes
  `review_probe.R`, `fold_probe.R`, `kernel_mutants.R`, `order_probe.R`
  and their `.txt` outputs in the same directory; v2
  ([seed v2](rfc_lean_core_test_seams_v0_2_3_seed_v2.md)), focused Type 2
  re-review 1
  `C:/Users/maxth/ledgr-wt/seam-review-out/rereview1/seam_seed_rereview_1.md`
  (PASS_AFTER_PATCHES, T1-T6, at `adbf6f56`), with its probes
  `hook_probe.R`, `debug_site_probe.R`, `r089_probe.R` and their `.txt`
  outputs in the same directory.
- Decided since v2: pulse plumbing R9's order inside P4 (option B),
  [Amendment: the order inside P4 (Cut 28, 2026-11-28)](rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md#amendment-the-order-inside-p4-cut-28-2026-11-28),
  accepted by the maintainer on 2026-11-28 ("agreed"); no code change.

## Changes from v2

Each re-review patch is applied verbatim; the one adaptation is noted.

- T1: the context builder is the package function
  `ledgr_pulse_context_build` (amendment_ws48), addressed by S1; R009 and
  R140 use S1 with an S2 `p2_decide` window; the R035/R107 and R043
  questions are recorded as settled (name-map bullet, Section 1, Section
  4.2, R009, R107-R109, R140, the reconciliation summary, "What it does
  not decide", Section 9).
- T2: Section 4.4 (b) keeps the original prefix-read boundaries (the
  reconciliation read immediately before `ledgr_fold_reconciliation_check`)
  and `lw_prefix_reads`' exact row population.
- T3: Section 4.4 (d)'s window closes after the pulse loop or when
  `run_loop` unwinds, never at `loop_publish` entry; holds are observed in
  `loop_expand`'s can_encode branch.
- T4: Section 4.4 (c) keeps the expansion-width and actual append-size
  detectors and rehosts expand_whole, expand_extra and
  nonfill_block_unsplit.
- T5: the reconciliation paragraph now names the final supplemented
  inventory and its Decisions; the R086, R162 and R172 bullets and R172's
  Section 7.2 sentence are replaced; Section 8.6 point 3 uses the class (a)
  guard in `ledgr_plan_result` with R199's pass-through counter; Section 9
  takes the LDG-3285 and LDG-3286 sentences. Adapted: T5's R168 bullet
  ("remains conditional on the maintainer's R9 choice") is superseded by
  the maintainer's option B decision and is written as decided, keeping
  T5's actual-state and comparator requirements.
- T6: R089 adds an S2 `p4_apply` window that freezes the actual handler's
  publication buffers at entry and in its error handler; its witness
  cell is replaced; it is listed under both shapes.
- R168 (maintainer decision, option B): Section 7.3's pending
  alternatives are replaced by option B's text (review round 1 S4, "If B
  is selected"), citing the R9 amendment; R168's remap and witness are
  written; the R9 question leaves Section 10 and "What it does not
  decide".

## Changes from v1

Each finding is applied with the reviewer's exact replacement text where
the review gives one; the text is adapted only to the name map's names.

- S1 (R132): the one-step-fill bullet and the mutation-order sentences are
  replaced verbatim (Section 6). The simple kernel declines this book, so
  only result-returning invocations take a step.
- S2 (R040, R087, R041): R040's and R087 b's remaps and R041's finding are
  replaced verbatim; both companion setups are new subjects for LDG-3286
  (Section 7).
- S3 (R162): the seam, remap and witness bullets are replaced verbatim;
  the helper gains named observation callbacks (Section 4.2 item 5).
- S4 (R168): the reviewer's "required under either choice" seam text is
  the R168 seam; v2 kept the two alternative texts in "Pending the
  maintainer's R9 choice" and asked the question (both replaced in v3 by
  the decision, option B).
- S5: Section 4.2's "What it does not prove" is replaced verbatim; the
  cache key now includes the source.
- S6: the reviewer's addition is inserted after the helper interface
  (Section 4.2), with an explicit envelope scope; R010 uses it.
- S7: item 5's copying sentences are replaced verbatim.
- S8 (R113, S1 rule): R113's finding and the S1 assertion rule are
  replaced verbatim; R113 keeps its hold fixture.
- S9 (R172): the remap bullet is replaced verbatim; the mutant has an
  exact oracle (2, 2, 4) and a separate duplicate-row control.
- S10: Section 4.3 is replaced verbatim, with `ledgr_facts_run_state` as
  the facts-state owner and `loop_publish` as the closure name.
- S11: Section 8.2's invalid-value and lifetime wording and Section 8.3's
  worker paragraph are replaced verbatim. v1's question 1 (the selection
  channel) is dropped: the review settles it ("no additional maintainer
  question about the selection channel is needed").
- S12 (R020): the observation and witness cells are replaced verbatim.
- Row audit: each row in Section 7 takes the audit's additional
  requirements (R025, R042, R046, R086, R089, R090, R140, R147, R151, R152,
  R171, R191).
- New (coordinator item 3): Section 4.4 settles the four observation
  points that replace retired harness hooks for LDG-3285 Q1, Q2 and CW-1
  to CW-4, with their owners.
- New (coordinator item 5): closure names follow the name map
  (`ledgr_fold_envelope_plain/<name without lean_>`, for example
  `p3_plan`, `loop_publish`); `lean_risk_steps` is
  `ledgr_risk_compile_steps`, its own package function, and
  `lean_risk_targets` merges into `ledgr_apply_risk_plan`. The
  maintainer's amendment_ws48 moves the context builder to the internal
  package function `ledgr_pulse_context_build`; it is not an envelope
  closure and uses S1.
- v1's question 2 (the S2 convention) is dropped: the review finds the
  S1/S2 division workable once S5's connection checks hold, and the
  maintainer's acceptance of this seed is that decision.

Reconciliation uses the final supplemented inventory and its README
Decisions, read with tickets.yml amendment_ws48 and the current name map.
The earlier reconcile/ and new/ component files remain evidence of the
questions they raised; their superseded questions are not current
decisions. Where target text still carries an earlier proposal, the
recorded decision and the accepted seam text govern its correction.
LDG-3286 updates the row generators, regenerates the final inventory and
registry artifacts, and records each consequential correction before
LDG-3291 consumes them.

- R086: the reconciliation's package-resolver choice wins; v2's
  restriction to pulses that plan fills wins over the reconciliation's
  unqualified per-pulse count. Deletion-readiness seed v2 Section 4.4
  deletes `lean_cost_steps` and the non-package-resolver branch, so v1's
  plain-function resolver has no route into the planner. R086 now uses
  the package resolver `ledgr_test_cost_resolver(0, 0)` and an S1 mock of
  the merged `ledgr_cost_model_resolve`, with the review's qualification
  to pulses that plan fills.
- R025 direct half: the reconciliation wins. The block builds its input
  without `ledgr_fold_diagnostic_segment()`, which the final list deletes.
- R143: the reconciliation wins. LDG-3290's A H8 moves the compiled-plan
  check into the spec validator, so the block also asserts at least one
  call outside P2 (S1 rule, Section 4.1).
- R162: the reconciliation's indexed rj addition and the review's
  handler-state observation both apply; the review wins over the
  reconciliation's lean-only snapshot. The snapshot includes `rj` with its used count after
  A H9 (reconciliation), and the handler buffers and the actual
  publication-first control (review S3).
- R020: the seed wins with the review's S12 text. Its terminal-delivery
  counter (exactly one DISPOSITION delivery, the sibling's) contains the
  reconciliation's "no DISPOSITION for the failed candidate" assertion and
  correlates run IDs.
- R040 and R087 b: the seed wins (review S2). The reconciliation keeps
  v1's three projections and an in-fold capture on the all-hold fixture;
  the reviewer's `fold_probe.R` shows a hold pulse reaches no projection
  and no planner call, so both need the companion setups. R087 b's
  witness takes the reconciliation's name `ledgr_plan_groups`.
- R041: both apply (both shapes; volume 100000 from the planes).
- R113: the seed wins with the review's S8 text, which contains the
  reconciliation's actionable-set mark and adds the populations and the
  empty-actionable planner control.
- R132: the seed wins (review S1). The reconciliation's one-step-fill text
  ("the general kernel also runs after the served simple block") is wrong
  for this starting book: the simple kernel declines it. Its handling
  `a,b` is kept.
- R168 follows the maintainer's R9 decision, option B (the R9 amendment
  "the order inside P4", 2026-11-28). The seed wins on actual first-change
  state observations and a rebuilt comparator; a marker-only predicate is
  not operative.
- R172 follows the final inventory's settlement of review S9: clean
  (2,2,2), processed mutant (2,2,4), a separate duplicate-row control and
  the rebuilt stage ownership check. The caller scan is replaced, not left
  as an open retirement question. The earlier product-side duplication may
  be an additional control only if it reaches the intended counter without
  an unrelated refusal.
- R035/R107 and R222-R225 follow amendment_ws48 and the final inventory:
  direct tests use `ledgr_pulse_context_build` and keep their fixtures.
  R043 and LCL-0276 retire whole. The earlier reconciliation's questions
  are historical, not current blockers. R009/R140 also use the package
  builder under S1.

## What this seed decides

1. The seam shape for every inventory row that needs a point inside a
   stage closure, its production cost and its debug/production split
   (Sections 3 to 5).
2. The observation points that replace the retired harness hooks for the
   capacity, committed-prefix, batch-bound and in-pulse-window proofs
   (Section 4.4).
3. For each of the 29 distinct seamed rows, and for R132, the seam point,
   the remapped block in outline, the registered witness it must still
   reject, and the observation or injection it needs (Section 7).
4. R132's corrected detector for the merged lot kernel (Section 6).
5. How the installed package's internal debug mode is initialized and
   selected in parent and worker processes, how the suite runs with it on
   and off, and what proves the selected mode (Section 8).
6. What LDG-3285, LDG-3286, LDG-3287, LDG-3291 and LDG-3292 do with it
   (Section 9).

## What it does not decide

- The deletion and merge list and the name map (LDG-3285); this seed uses
  the map's names.
- Any row's semantic oracle. Every row keeps its approved claim and
  oracle; this seed says where the block observes or injects. Where a row
  needs an added companion setup (R040, R087), LDG-3286 records and gets
  approval for it.
- R9's binding order for P4: decided by the maintainer (option B, the R9
  amendment "the order inside P4", 2026-11-28); this seed applies it.
- The implementation of the already decided context-builder move and R043
  retirement. Amendment_ws48, the name map and final inventory bind them;
  this seed preserves their direct fixtures and uses the decided package
  boundary.
- The rebuild of LTB-0279 and `tools/check-fold-phase-contract.R` on the
  lean stages (LDG-3291, amendment_test_inventory (5)); the static halves
  of the rows below follow that rebuild.
- The install-time compilation itself and its fresh-process proof
  (LDG-3287, LDG-3292). Section 8 only fixes the debug flag those use.

## Evidence read

- `dev/lean_core/loop.R` (the envelope, its stage closures, the hooks
  object, the terminal transfer, the hashed seat), `fifo.R`, `plan.R`
  (`lean_plan_pulse`), `marks.R` (`lean_marks_clean`), `facts.R`
  (`lean_facts_run_state`, `lean_facts_accept`, `lean_facts_capacity`,
  `lean_facts_emit`), `checks.R`, `load.R`, `loop_harness.R`,
  `loop_workers.R`, `parity/loop_workloads.R` (`lw_prefix_reads`,
  `witness_capacity`).
- `dev/lean_core/parity/evidence/ldg3280/cut28_design_item.md`,
  `census/inventory.csv` (all 30 rows below, full text),
  `remaps/helper-candidate.R`, `remaps/R087/gate.md`,
  `remaps/R147/finding.md`, `parity/remap_demo.R` (a registered witness is
  a mutation of the candidate's product code that the remapped block must
  fail on).
- `dev/lean_core/parity/evidence/ldg3285/`: `list/name_map.csv`,
  `dispositions.md`, `population.md`.
- `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` (Cut 28 entry,
  LDG-3284 to LDG-3292), `cut_review_28.md` R3 and R7.
- `inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md`
  Section 3 (R1 to R4, R9, R13) and Section 4.
- `lean_core_interface.md` Sections 19.12 and 19.14.
- `inst/design/manual/optimization_coding_style.qmd`, "The hashed-frame
  pattern" and the frame-size note above it (lines 400 to 449).
- `dev/spikes/explicit_state/README.md`.
- The test blocks of every row (files and lines in Section 7), and
  `tests/testthat/test-ws4a-carrier.R:408-447` ([WS4a D7]).
- `R/fold-engine.R:1666-1668` (`ledgr_execute_fold`), its three callers
  (`R/backtest-runner.R:847`, `R/pulse-snapshot.R:443`,
  `R/sweep.R:1827`), `R/parallel-workers.R:162-314` (worker setup and
  load expression), `R/ledgr-package.R:71` (the current `.onLoad`).
- v1's two probes (session scratchpad, not evidence of record):
  `cost_probe.R` (flag reads and inert hook calls, base R only) and
  `onload_order.R` (where `loadNamespace` runs `.onLoad`); and the
  reviewer's four probes listed in the header.

## 1. The problem

The stages E and P1 to P5 are closures defined inside the plain envelope
(`lean_fold_envelope_plain`, loop.R:185; after the switch
`ledgr_fold_envelope_plain`). Under the name map they are `p1_value`
(loop.R:564), `p2_decide` (:636), `p3_plan` (:801), `p4_apply` (:858),
`p5_commit` (:962) and `e_advance` (:1024), with the helpers `grow` (:379), `run_loop` (:1034), `loop_expand` (:1202)
and the terminal transfer `loop_publish` (:1109). The current
`lean_context` (:419) moves to the internal package function
`ledgr_pulse_context_build` under amendment_ws48; both the envelope and
rebuilt `ledgr_pulse_context()` call it. A closure is created on each
call of the envelope, so `local_mocked_bindings()` cannot reach it.

Today the only way in is the harness hooks object: `lean_hooks` is read
once per fold (loop.R:188) from the inert default `lean_hooks_inert()`
(:49-56), and `loop_harness.R:194-222` swaps in a recording set. Its call
points are loop.R:189, :192, :287, :289, :354, :365, :377, :528, :1054,
:1118, :1289 and :1391, and facts.R:62. They retire at the switch (Cut 27
decision 4; LDG-3287), and this seed must not reinstate them.

Every fold in the package enters through one function:
`ledgr_execute_fold()` calls `ledgr_fold_envelope()`
(R/fold-engine.R:1666-1668), and its only callers are the runner, pulse
inspection and the sweep candidate (R/backtest-runner.R:847,
R/pulse-snapshot.R:443, R/sweep.R:1827). After the switch the seat is the
lean one (loop.R:1467-1470). Section 4 uses this single entry.

## 2. Requirements

- **N1.** No test-only code in production: no hook object, no seam
  argument, no branch whose only purpose is a test (pulse plumbing R1:
  debug changes assertions only; R3 and R4 keep production to product
  refusals and no producer checks).
- **N2.** The harness hooks are not reinstated, under this or another
  name.
- **N3.** A seam that is not reached fails its block. No block may pass
  because its injection or observation silently never ran.
- **N4.** Observations are frozen when they are taken (pulse plumbing
  R13); no live environment is kept as the record.
- **N5.** The seamed blocks run under both debug settings, and with debug
  off they run the hashed form of the probed body.
- **N6.** A runtime point replaces a runtime point. Replacing a runtime
  check by a static text check is a weakening that needs its own approval
  (design item, last paragraph; `remaps/R147/finding.md`).

## 3. The options and their cost

Cost figures. `cost_probe.R` times byte-compiled closures in a hashed,
locked parent on this machine (not the timing-gate host protocol; the
numbers are indicative): a plain `if (flag)` read costs 48 ns per call
over an empty loop, an environment-held `if (state$debug)` read 64 ns, an
inert hook call with one argument 180 ns and with two arguments 224 ns.
For scale, the lean pulse loop costs about 286 us per pulse on 10x7200,
344 us on 20x23400 and 587 us on 500x1260 (explicit-state README, the
"as is" medians divided by pulses).

**(a) Named points through a hooks object that is inert in production.**
Entry and exit points on the six stage closures are twelve inert calls
per pulse, about 2.2 to 2.7 us per pulse, under 1% of the pulse loop.
In the plain form every extra binding in the envelope frame costs about
1 us per pulse more (coding style, line 405). The cost is small; the
objection is not the cost. It is a production object whose only purpose
is tests (N1), it is the shape of the hooks that retire (N2), and an inert
hook that a refactor stops calling fails nothing (N3) unless every block
counts its calls. A debug-only variant (`if (debug) hooks$p4(...)`) does
not help: it makes debug change more than assertions (R1), and the
debug-off suite run could not run the seamed blocks at all.

**(b) Stage closures promoted to package functions with explicit state.**
The explicit-state spike is red (`dev/spikes/explicit_state/README.md`):
one stage, P5, taking and returning its four state names already costs
1.18x, 1.40x and 1.05x the pulse loop on 10x7200, 20x23400 and 500x1260
(50, 138 and 32 us per pulse), and the cost grows with run length,
because the indexed write into a shared run-long record copies it on
every pulse. P1 (`eq`), P4 (`fl`, `hd_nrej`) and the decision records
write the same way. It would also undo the hashed-frame design, whose
gain is that the stages read run state from one hashed frame (19.12;
40 to 47 us per pulse). Rejected: it changes the engine for tests and
costs more than any other option.

**(c) Injection through package functions the stages already call.**
After the switch every top-level lean function is a package function
under its name-map name, so `local_mocked_bindings()` reaches it with no
production change (design item, first table; row review F10). Cost: none.
Reach: only points where a stage calls a package function, and only the
arguments and return value of that call. It cannot see envelope state
(`n_committed`, `book`, `cash`), a stage's locals (`next_col`), or the
order of statements inside a stage.

**(d) A probed copy of the plain envelope, built by the test.** The plain
function stays in the package for step-through debugging (19.12, switch
obligation). A test helper takes `ledgr_fold_envelope_plain`, wraps named
closures at their definition, optionally replaces exact statements, and
installs a seat built from that copy in place of `ledgr_fold_envelope`
with `local_mocked_bindings()`, for the block's duration only. Cost in
production: none; nothing in `R/` knows about it. It reaches every closure
boundary, envelope state at those boundaries, and, through exact
statement replacement, any statement a row's witness or mutant needs.
This is the mechanism the parity variants already use ("A text edit to
the plain function (a parity variant) is compiled with it", loop.R:1454),
and the suite already rebuilds bodies for its controls (`ws4a_inject`,
the `body<-` mutants of [WS4a F4.27] and [WS4a W1]). The reviewer's
`fold_probe.R` built such a copy over the real envelope: six no-action
runs matched the ordinary seat on status, processed and full_run,
economic and strategy state, next sequence, equity carrier and handler
events, in both debug settings.

## 4. Decision

Two shapes, both test-side, both with no production code:

- **S1, a package mock** (option c), wherever the row's point is a call
  from a stage to a package function and the row needs only that call's
  arguments, return value or a fault in it.
- **S2, the fold probe** (option d), wherever the row needs a closure
  boundary, envelope state, a stage local, a statement order, or a mutant
  inside the envelope. The same helper also builds a probed copy of a
  top-level package function (the top-level-function probe), used for
  R132 and for the capture's capacity (Section 4.4).

A row may use both (an S2 window and an S1 counter, for example). Options
(a) and (b) are rejected for the reasons in Section 3.

### 4.1 S1 rules

- The mock names the package function through the decision-3 name map.
  `local_mocked_bindings()` already fails when the binding does not exist,
  so a renamed or deleted function fails the block.
- A positive S1 observation must fire, with an exact count where
  contracted. A declared absence observation may have zero calls only
  when its enclosing window and required population were independently
  observed and a registered positive control makes that counter fire and
  fails the intended predicate. Unexpected silence fails. Wrapping mocks
  return the original value unless the row explicitly injects a change.
- Mocks do not reach sweep workers. Seamed sweep blocks run their
  candidates sequentially, as the pin's blocks already do.

### 4.2 S2: the fold probe

A new test helper file, `tests/testthat/helper-fold-probe.R` (a test
change beyond the LDG-3280 rows, so LDG-3286 rows it). Its interface, in
outline:

```r
rec <- ledgr_test_fold_probe(
  wrap = list(                       # closure name -> what to do at its boundary
    p4_apply = list(observe = c("book", "cash", "nf"),        # frozen at enter and exit/error
                    callbacks = list(handler = function(frame) ws4a_buffers(frame$output_handler)),
                    enter = function(ev) NULL,                # may abort (a fault)
                    exit = function(ev, value) value)),       # may return a changed value
  replace = list(                    # exact statement replacement in a scope
    list(where = "p5_commit",
         old = quote(expected <- if (is.null(batch)) cash else batch$expected_final_cash),
         new = quote(expected <- if (is.null(batch)) cash + 1 else batch$expected_final_cash)),
    list(where = "<envelope>", old = quote(fcap <- 1024L), new = quote(fcap <- 2L))),
  mark = list(                       # record after one exact statement runs
    list(where = "p3_plan",
         after = quote(next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L),
         observe = "next_col")),
  result = c("equity_facts", "next_event_seq"))   # copied fields of the seat's return value
# ... run the block's fold(s) ...
ledgr_test_probe_check(rec, fired = c("p4_apply"), silent = character())
```

What the helper does:

1. Takes `body(ledgr_fold_envelope_plain)` from the namespace. For each
   `wrap` name it finds the assignment `name <- function(...)` among the
   body's top-level statements and inserts, right after it,
   `name <- WRAP("name", name, environment())`, where `WRAP` is the
   recorder's wrap function spliced into the body as a value, so the
   probed copy keeps the namespace as its environment. Callers find the
   closure by name in the envelope frame at call time (`run_loop` calls
   the stages by name, loop.R:1041-1049), so
   they get the wrapper. The wrapper records an enter event, runs the
   closure, records an exit event with its value, or records an error
   event through `withCallingHandlers()` and lets the condition propagate
   unchanged.
2. Applies each `replace` and `mark` in its scope. `old` and `after` are a
   parsed statement, or a run of consecutive statements, compared with
   `identical()` on the language objects. Each must match exactly once in
   its scope; `mark` inserts a recorder call after the matched statement.
   This is the same discipline as `remap_demo.R`'s mutation.csv (an exact
   replacement that must occur once).
3. Builds the probed seat with the production seat's dispatch: with
   debug on it calls the probed plain function, with debug off it
   evaluates the probed body, compiled, in
   `new.env(hash = TRUE, parent = environment())`, as loop.R:1467-1470
   does (N5). Compiling costs about 0.35 s (19.12); the cache rule is in
   "What it does not prove" below.
4. Installs the seat with
   `local_mocked_bindings(ledgr_fold_envelope = seat, .package = "ledgr",
   .env = parent.frame())`, so it is undone when the block ends. The
   top-level-function probe installs its probed copies the same way under
   their own names.
5. Each event records the closure name, the pulse `i` when the closure
   takes one, the phase (enter, exit, error, mark), an invocation number,
   the frozen declared observations and the frozen results of the named
   observation callbacks. Resolve every declared name in its stated scope
   with inherits=FALSE and fail if it is absent. Freeze the observation
   immediately, preserving the types and attributes the row compares.
   Bare atomic vectors and lists without reference-valued descendants may
   use R value semantics; recursively snapshot declared environment
   contents or use a row-specific projection/deep-copy adapter for
   reference-bearing values. Do not retain live environments, function
   environments or external pointers as historical observations. A value
   unsupported by the declared snapshot adapter fails the helper. Boundary
   callbacks may inspect live values synchronously for injection or
   projection; only their frozen observation results enter the record. A
   helper control mutates nested source state after capture and proves
   the earlier observation unchanged.

An explicit envelope scope addresses top-level statements outside nested
function definitions; R010 uses it for fcap initialization. Named closure
scopes and top-level package-function scopes remain distinct. The helper
validates anchor multiplicity before execution, then each block
separately asserts the runtime count of every configured observation and
injection site, with expected zero allowed only for a declared negative
observation whose enclosing window actually ran and whose positive
control reaches the detector. Branch predicates identify the required
skip, stop, fill or decision population and require it to be nonempty.
Context-call counts use decided pulses after comparator retirement, not
merely fired>0. Record copied declared seat-result fields as well, so
R171/R191 can inspect the actual returned equity carrier. The helper's
own checks cover unknown scopes, missing/duplicate anchors, missing
marks, forced closure capture, error recording and restoration after
errors.

What makes it non-vacuous (N3), in addition:

- The helper refuses to build when a `wrap`, `replace` or `mark` names a
  scope that does not exist (a closure not defined exactly once among the
  envelope body's top-level statements), or when an anchor does not match
  exactly once.
- The recorder counts seat entries. `ledgr_test_probe_check()` fails when
  the seat was never entered, when a site listed in `fired` has no event,
  or when one listed in `silent` has any. Every S2 block calls it with
  every site it configures in one of the two lists, and asserts exact
  counts where the row has them.
- An injected fault uses a test-only condition class, and the block
  expects that class, so a fault that never fired cannot look like a pass.

What it does not prove. S2 tests a transformed copy of the current
namespace plain body. It does not execute or prove the installed seat or
installed bytecode. LDG-3287/3292 must establish that the installed
bytecode was built from that exact plain body, and separately prove
production dispatch, hashed frame and unwinding. Cache a probe only under
the current body, formals, namespace environment and complete probe
specification, including its recorder callbacks; any source or mutation
change invalidates it. Mutation demonstrations change the product body
before building the probe, and keep any compiled product artifact
coherent with that mutation when claiming installed-path coverage. A
mutant must reach its declared semantic detector; an anchor/build error
is not detection. No-action probes are compared with the unmocked seat on
the row's fixture, including its result/effects or condition
class/message and cleanup, in both modes. Probe wrappers preserve the
original closure's lexical environment, force the captured closure before
rebinding its name, forward arguments and return values, and let the
same error condition propagate through calling handlers. Audit indirect
caller inspection and retained environments as well as direct calls;
differences beyond the existing call/frame exclusions need their own
disposition. Neither this helper nor its compiler belongs in R/.

Debug comparators. The name map deletes `lean_loop_pin_ctx` and
`lean_loop_debug_ctx`. After that deletion the fold calls
`ledgr_pulse_context_build` once per decided pulse in both settings. R009
and R140 observe that package call through S1, correlated with the active
fold and P2 invocation; constructor calls outside that fold window are not
counted as fold context builds.

Seam names. S2 addresses retained closures by the name map's
`ledgr_fold_envelope_plain/<name>` names: `p1_value`, `p2_decide`,
`p3_plan`, `p4_apply`, `p5_commit`, `e_advance`, `grow`, `run_loop`,
`loop_expand` and `loop_publish`. The context builder is the package
function `ledgr_pulse_context_build`, addressed by S1. Anchors use the
switched code's spelling. A missing or renamed scope fails probe
construction.

### 4.3 The production side

Hook retirement preserves the inert defaults: in the envelope use
`capacity <- as.integer(max_events)`; in the facts-state owner
(`ledgr_facts_run_state`, facts.R:62 today) use
`facts_state$hmax <- facts_state$entry + as.integer(max_events)`; in
`loop_publish` use `bound <- 65536L`; in `run_loop` call `loop_publish()`
under its name-map name. There is no fn binding at that call site. Other
hooks retire under LDG-3285's explicit dispositions. R010 lowers the
envelope's fcap initialization; R090 lowers the terminal bound. No
production test control remains. LDG-3292 retargets each surviving
boundary proof to its actual owner: terminal bound through S2, capture
hmax through the top-level function probe, and fill capacity through the
envelope scope. Preserve each original boundary's population and refusal,
including entry rows in retaining handlers. For worker proofs the runner
explicitly installs and restores its test-side transformation in each
participating worker and observes the effective bound and actual fold
entry there; a parent mock or requested bound is not evidence. Approved
dispositions may replace obsolete mechanisms, not silently retire the
batch-one or capacity claims.

### 4.4 Observation points that replace the retired hooks (LDG-3285 Q1, Q2; CW-1 to CW-4)

None of these is a production branch. Each is a test-side transformation
of the installed candidate's own code, built after any product mutation,
and installed in every participating worker by the runner when a worker
runs the workload (Section 4.3).

| point | replaces | shape | how | proof owner |
| --- | --- | --- | --- | --- |
| (a) the capture's event capacity and the fold's fill-event limit (CW-1) | `lean_entry$capacity` through `hooks$capacity` (loop.R:354) and facts.R:62 (`hmax`) | S2 envelope scope plus top-level-function probe | lower both to the workload's limit `k`: the envelope statement `capacity <- as.integer(max_events)` (S2 `replace`, envelope scope) and `facts_state$hmax <- facts_state$entry + as.integer(max_events)` in `ledgr_facts_run_state` (top-level-function probe `replace`). Lowering both preserves the retaining handler's entry-row offset. `output_handler$init_buffers(max_events)` (loop.R:247) is not changed, as the lean arm never changed it. The block or workload asserts the refusal `ledgr_event_buffer_capacity_exceeded` (loop.R:969-971) or the capture's own refusal through `ledgr_facts_capacity` (facts.R:106-108) at its original pulse | LDG-3292 (`witness_capacity` and the 19 capacity workloads); LDG-3291 for the helper's own build checks |
| (b) the committed-prefix reads (CW-2) | `hooks$committed(reader)` (loop.R:365-377) read by `lw_prefix_reads` | S2 marks with a runner-side reader | Delete the unused in-envelope reader with its hook and move its reader body to parity tooling. Keep the strategy observation as a mark after `pulse_notes$sizing_skipped <- character()` in `p2_decide`, just before the strategy call. Take the reconciliation observation after the complete `recon <- c(...)` assignment at loop.R:983-989, immediately before `ledgr_fold_reconciliation_check`; do not take it at the earlier `n_committed <<- nf` assignment. The callback reads the active fold's `pre_events`, `facts_state`, `fl`, `ids`, `run_id` and `n_committed` synchronously. Preserve the deleted reader's retaining/draining count rule and its scratch-memory materialization through `ledgr_facts_rows`, `ledgr_facts_emit` and `ledgr_facts_emit_ca`. Emit exactly lw_prefix_reads' existing rows: strategy timestamp plus count and, only for a memory strategy read, the event-table digest; reconciliation timestamp `reconciliation`, count and empty digest. Freeze only those results. Assert the required read populations per workload and compare their ordered records unchanged. A control that refuses between commitment and reconciliation must produce no reconciliation read. | LDG-3292 (the 29 prefix-observing workloads; 10 also need (a)) |
| (c) the batch bound for batch-one and normal-bound proofs (CW-4) | `hooks$batch_rows()` (loop.R:1118) | S2 closure scope | Replace `bound <- 65536L` in `loop_publish` with the proof's bound, 1 for batch-one, and mark its effective value; the normal-bound arm makes no replacement and must observe 65536. Separately wrap every actual `loop_expand(a, b, ...)` invocation, including discarded extra expansions, and record its pulse interval and width `b - a + 1L`. Retain the batch-one maximum-range predicate of at most one pulse. Observe every completed nonempty durable `ledgr_store_append` through the runner-side backend wrapper, recording table and row count; require the existing maximum-append-row predicate against the effective bound. Observe memory event deliveries and both diagnostic append methods separately, with their actual delivered sizes. Do not substitute diagnostic counts for event deliveries, or requested bounds for actual sizes. Preserve the existing oversized-single-pulse, normal-bound, batch-one and failure-prefix populations. Rehost expand_whole, expand_extra and nonfill_block_unsplit at their product owners, prove each reached, and require its own range or append-size predicate to fail even when output tables remain identical. Parent and participating workers install and restore these observations locally; LDG-3292 records actual fold entry and effective bound in each. | LDG-3292 (CW-4, including workers); LDG-3291 for R090 |
| (d) the "while pulses run" window for the store, sink and hold detectors (CW-3) | `live$in_pulses` read by `lean_watch_backend`, `lean_watch_handler` and `hooks$hold_expansion` (loop.R:1036-1037, :1051, :1289) | S2 run-loop boundary and hold-branch observations, with runner-side detectors | Open the runner-owned window at `run_loop` entry. Close it on normal execution at a mark immediately after the complete `for (i in seq_len(n_pulse))` pulse-loop statement, before timing and terminal transfer. On an escaping error, close it when the original run_loop invocation has unwound, using test-side wrapper cleanup; a calling error handler records the condition but does not close the window before original cleanup. An error caught inside run_loop does not close it. Neither `loop_publish` entry nor a strategy boundary closes the window. Keep runner-side wrappers of the same DuckDB bridges, `ledgr_store_append` and output-handler methods as the retired detectors. Observe holds with an S2 mark after `hc <- which(hold)` inside `loop_expand`'s can_encode branch, recording invocation and length(hc), including zero, exactly where the old hold hook ran. Whole-closure expansion counts are separate observations for CW-4. Add a reached early-publication control: its sink/store/hold activity must be classified with the pulse window still open and rejected by the intended detector before any later duplicate-publication error is considered. Keep success, stop and escaping-error cleanup controls, and assert detector reach independently. All state and cleanup are test-side. `live$in_pulses` need not survive for these tests. | LDG-3292 (O6, CW-3) |

Owners after re-review 1: (b) stays with LDG-3292 and its 29-workload
population, including the 10 capacity workloads. (c) keeps LDG-3292 as
CW-4 owner and LDG-3291 as R090 owner; no product change is requested.
(d) keeps LDG-3292 (O6, CW-3); LDG-3285's disposition of hold_in_loop must
identify the actual hold-branch observation of (d) rather than treating
every expansion as a hold.

## 5. The debug/production split of the seams

| | production (debug off) | debug on |
| --- | --- | --- |
| S1 | no code; the block's mock replaces a package binding for the block | the same |
| S2 | no code; the probed seat evaluates the probed compiled body in a hashed frame | the probed seat calls the probed plain function |
| top-level-function probe | no code; the probed copy replaces the package binding for the block | the same |
| assertions | off | on, in the probed copies too (they read the same flag) |

Neither shape depends on the debug setting to exist, so every seamed
block runs in both suite runs.

## 6. R132's corrected detector

The block today (test-ws4a-carrier.R:408-447) counts calls of
`ledgr_lot_add_realized` (:412-418), builds a starting book with
`realized_pnl = 5` and `realized_comp = 1e-13` (:419-421), requires an
opening to take zero steps and leave both values unchanged (:422-428),
catches M6, an opening that takes a step and keeps it (:430-436, :441),
and M6 discarded, an opening that takes a step and throws the result away
(:437-440, :442), and requires a one-row fill to take exactly one step
(:444-446).

The merged kernel takes its compensated step inline: in the simple fill
kernel's scan (fifo.R:266-274, the step at :268-271) and, guarded by
`if (consuming[[k]])`, in the general kernel's scan (:422-432, the step at
:425-428). Openings reach only the general kernel (the simple kernel
returns NULL unless every row is a fill, :207), whose guard skips them.
The starting book has zero capacities, so the simple kernel also declines
the one-row fill (fifo.R:224-228) and `ledgr_lot_apply()` invokes the
general kernel (:187-193); the reviewer's `review_probe.R` records simple
NULL with 0 marks and general non-NULL with 1 mark, in both debug
settings. A counter on a step function sees zero steps everywhere
(review_probe.txt:49 of the cut review, R3), and the discarded-step
mutant has no effect on any value, so only an observation of the step's
execution can catch it.

Rejected: a production step function called per consuming row. It is a
helper kept for the old mock (LDG-3286 forbids it), and a closure call
per fill row costs about 0.2 us per row in the scan.

Decided: the block counts executions of the inline step with the
top-level-function probe's `mark`, applied to the two kernel functions:

```r
rec <- ledgr_test_fn_probe(c("ledgr_lot_simple", "ledgr_lot_general"),
  mark = list(list(after = quote(comp <- (t - realized) - y))))
```

It builds a probed copy of each named function, installs it with
`local_mocked_bindings()`, records one invocation per call with its return
kind (NULL or a result) and attributes each mark to its invocation.
`ledgr_lot_apply()` calls the two kernels by name, so it calls the probed
copies.

The remapped block:

- **Starting book**: unchanged (`ledgr_lot_book(2L)`, realized 5,
  compensation 1e-13, capacities as constructed).
- **No step on an opening**: `ledgr_lot_opening(start, c(1L, 2L),
  c(3, -1.5), c(10, -2))` (the merged signature is the lean one,
  fifo.R:105). Pass when at least one kernel invocation ran, every
  invocation has zero marks, and `realized_pnl` and `realized_comp` are
  `identical()` to the start.
- **The witnesses**: Validate the original general-kernel guard and its
  one step anchor before mutation. Apply each witness to that product body
  before adding observations. The clean and M6 bodies must contain one
  step anchor; M6-discarded must contain exactly two, one in each branch.
  Instrument both declared copies and attribute their executions to their
  invocation. Every other multiplicity is a helper error, not witness
  detection. Require the opening predicate itself to reject each witness
  after the kernels have actually run. No compatibility step helper
  remains.
  - M6: the guard removed (the guarded block `if (consuming[[k]]) { ... }`
    replaced by its four statements), so an opening row takes the step
    and keeps it; `kernel_mutants.R` records 2 marks and changed values.
  - M6 discarded: the guarded block replaced by
    `if (consuming[[k]]) { <step> } else { saved <- c(realized, comp);
    <step>; realized <- saved[[1L]]; comp <- saved[[2L]] }`;
    `kernel_mutants.R` records 2 marks and unchanged values, so only the
    marks reject it.
- **One step per fill**: call `ledgr_lot_fill(start, 1L, 1L, 1, 10)` with
  the unchanged starting book. Record kernel entry, return kind and step
  count separately. Require at least one non-NULL kernel result, exactly
  one step in each kernel invocation that returns a result, and zero steps
  in each invocation that returns NULL for this fixture. Here the simple
  kernel declines before its scan and the general kernel takes one step in
  both debug settings. Do not alter the book's initial capacities. Keep
  both exact opening-value assertions and both opening-step witnesses.
- **Registered witness on the switched package**: the M6 and M6-discarded
  edits applied to the package's own general kernel (a mutation of the
  switched code, LDG-3291) fail the block.
- The `ledgr_lot_add_realized` mock is deleted. No step helper is kept.

R135 scans the same two kernel functions through the name map
(LDG-3286 lists them).

## 7. The rows

The design item has seven entries in its first table and 24 in its
second; R025 and R087 are in both, so there are 29 distinct rows, exactly
the 29 rows whose handling contains `a` in `census/inventory.csv`. The
review's row audit confirms the set. R132 (handling `d`) is the thirtieth
entry here, for the detector of Section 6. R041 is listed under both
shapes (S1 here, and R040's S2 mark) without being counted twice, as is
R089 (its S1 injection and its S2 `p4_apply` buffer window). R009 and
R140 stay in Section 7.2 although their point is now an S1 package call
(`ledgr_pulse_context_build`), because they need an S2 `p2_decide` window.
"Witness" is the registered witness: the mutation of the switched product
code the remapped block must fail on (LDG-3291 demonstrates each). Where
the inventory row names no witness, the one given is this seed's
proposal, marked "(proposed)", for LDG-3286 to confirm against the block.

### 7.1 Rows through a top-level lean function (S1)

For these seven, a mock of the package function reaches the point after
the switch. Each becomes a package function under the name map; each
block asserts its mock ran (Section 4.1).

| row | block (file:line) | package function | S1 mock and remap | witness |
| --- | --- | --- | --- | --- |
| R020 | [LTB-0055] (test-corporate-action-recovery.R:153) | `ledgr_facts_accept` (facts.R:80) | Keep the two capture-acceptance observations, the failed-candidate refusal, sibling-only retained returns and the no-rollback assertion. Add an S1 wrapping mock of output_handler's append_event_rows that counts actual terminal DISPOSITION deliveries. On the original two-candidate fixture require two in-memory acceptances and exactly one terminal disposition delivery, belonging to the successful sibling; correlate run IDs from the capture and delivered rows. | Proposed witness: run the failed candidate's terminal transfer after the strategy error while still propagating that error. Require its failed-candidate terminal delivery to be observed and rejected by the new terminal counter. The capture mock alone is not claimed to catch this witness. |
| R024 | [LTB-0554] (test-diagnostic-decoder.R:2) | `ledgr_marks_clean` (marks.R:191) | mock returns the real result with every element FALSE, so every decision cell and fill is explicit (P4 uses it at loop.R:866 and :878); keep the compressed-versus-physical comparison, the later corruption controls and the approved file-census remap (Cut 28 gate) | (proposed) a decoder change that drops one logical row kind |
| R025 direct | [LTB-0556] (test-diagnostic-decoder.R:232) | `ledgr_marks_clean` | direct calls with the same exact (1e-12) and missing controls, on inputs built in the block (no `ledgr_fold_diagnostic_segment()`, which the final list deletes); no seam | (proposed) the certification rule loosened to a tolerance, or NA kept as clean |
| R041 | next-open proposal (test-fill-model.R:191) | `ledgr_plan_pulse` (plan.R:149) | wrapping mock keeps the first non-empty returned `fill` and the `instrument_ids` argument; compare with `ledgr_test_next_open_fill` as now. R041 also uses R040's S2 next_col observation on its own existing first-trade fixture. Capture all five projected fields there, keep the literal volume 100000, the seven exact fill/helper comparisons and every existing field/mapping control. List R041 under both shapes in the reconciliation, without counting it twice. | (proposed) a planner that crosses the instrument mapping |
| R042 | next-open planning (test-fill-model.R:249) | `ledgr_plan_pulse` | wrapping mock keeps `next_open`, the `instrument_ids` argument and the first non-empty `fill`; keep the ledger instrument, `fill$pos == match("AAA", ids)`, side 1, quantity 5, price 101 and `next_open[fill$pos] == 101` | P3 passing the current open (`bars$open[, col]`) instead of the next one (loop.R:827), which changes 101 to 100 on this fixture |
| R087 b | [LTB-0281] (test-risk-fold.R:161) | `ledgr_plan_pulse` | Keep the original all-hold three-pulse fold and its stage-order assertions. Add a companion fold through the same execution constructor that buys AAA on the first pulse and then holds. Wrap the package planner inside that fold, require its capture to fire, and apply the three unchanged frozen name lists to its returned batch. The reason for the companion setup is that the all-hold lean fold returns batch=NULL without calling the planner. LDG-3286 explicitly reconciles the existing gate's fixture restriction for this addition; no direct planner call stands in for a running fold. | renaming one fill field in `ledgr_plan_groups` (as gate.md) |
| R089 | [LTB-0137] (test-risk-fold.R:312) | `ledgr_lot_fill` (merged kernel, fifo.R:109) | Keep the second-row S1 lot-fill injection, its required reach and ledgr_test_fill_failure, FAILED with zero ledger rows, and all original failed/sibling sweep comparisons. Add an S2 p4_apply window that freezes the actual handler's publication buffers at entry and in its calling error handler, before unwind, rollback or candidate discard, using R162's reference-aware buffer adapter. Compare pending_fills, event columns/count and pending leg/inline state, not pending_event_count alone. Require unchanged publication buffers for the intended second-row fault on durable and sequential memory paths. This added observation is needed because the original final-result assertions cannot see a staged row discarded on failure; it changes no fixture or existing oracle. List R089 under both S1 and S2 without counting it twice. | Before candidate calculation, write row one through the actual output handler and then reach the intended second-row lot refusal. Require the new entry/error buffer comparison to reject that staged publication, including pending_fills; retain the final failure and sibling predicates. Demonstrate this detector on the switched package. Rollback, discard, an unrelated error or another row's detector is not credited as R089's witness detection. |

### 7.2 Rows that need a point inside a stage closure (S2, with S1 where noted)

Each block below calls `ledgr_test_probe_check()` with every configured
site in `fired` or `silent`, and asserts exact counts where it has them.

**R009** [LTB-0282] availability exception stages retain baseline labels
(test-availability-economics.R:938).
- Seam: S1 wrapping mock of `ledgr_pulse_context_build`, correlated with
  an S2 `p2_decide` window. On the selected fold's builder entry raise the
  existing test-only context fault. Preserve the accounting half's S1 mock
  of `ledgr_strategy_state_apply_values` for the full-list update in P5.
- Remap: the context fault still occurs before `live$cur_stage` becomes
  `strategy`, so its stored stage remains `valuation`; the state fault's
  stored stage remains `accounting`. Keep both test-only classes. Count
  builder calls in the active fold through the fault against reached
  decided pulses after comparator deletion. The deleted
  `ledgr_update_pulse_context_helpers` mock is replaced by this package
  mock, not a nested-closure probe.
- Witness: `live$cur_stage <- "strategy"` moved before the context build.

**R010** prepared valuation and linear event growth
(test-availability-economics.R:1003).
- Seam: S2 envelope-scope `replace` of `fcap <- 1024L` (loop.R:314) by
  `fcap <- 2L`, and `wrap` of `grow` (:379), counting calls whose `x` is
  the fill record (`"evseq" %in% names(x)`). Five fills from capacity 2
  grow twice (2 to 4 to 8).
- Remap: the handler-growth count becomes the fill-record growth count
  (the row's approved "equivalent observation"); `>= 2` kept; status, stop
  reason, fills, marks and the LR-01 decision row unchanged.
- Witness: the doubling branch removed (`if (nf + n_fill > fcap) {...}`,
  :895-898); R then extends the vectors implicitly and growth is zero.

**R025 order half** [LTB-0556] (test-diagnostic-decoder.R:232).
- Seam: S1 wrapping mock of `ledgr_marks_clean` (called by P4 at
  loop.R:866) records "certified" and asserts the pulse's strategy call
  has happened (the block's own strategy sets the flag, as now); S1
  wrapping mock of `ledgr_fold_diagnostic_writer` whose returned writer's
  `append_block` and `append_implicit` record "expanded".
- Remap: require positive certification and expansion counts; every
  certification precedes the first expansion; the certification count
  equals the pulse count. The `ledgr_diagnostic_clean_hold` and
  `ledgr_fold_staging_add_residual` mocks go (old fold only). After
  LDG-3290 (holistic B H5) the writer constructor is called only by the
  terminal transfer.
- Witness: certification moved into the terminal expansion.

**R040** the execution packet projects the next bar
(test-fill-model.R:109).
- Seam: S2 `mark` after `next_col <- ...` in `p3_plan` (loop.R:812),
  observing `next_col` and `i`; S1 wrapping mock of `ledgr_plan_pulse`
  keeps `next_open` and `exec_ts`. P3 computes `next_col` only when the
  actionable set is nonempty (:808-812); a hold pulse has no projection
  (`fold_probe.txt`: zero marks on hold, one on a single trade).
- Remap: Keep the original run and its first BBB trade. Its reached P3
  next_col mark is checked against the next session, in run-axis order,
  and against the planner's actual next_open and exec_ts. Keep the five
  field predicates and the reversed-mapping and corrupted-field controls.
  Add a separately identified companion run on the same bars whose BBB
  target increases on every pulse, so the three pulses with a next bar all
  reach P3's projection; require exactly three such captures there. The
  stated reason for this added setup is that lean does not construct an
  execution projection on hold pulses. LDG-3286 must record and obtain
  approval for this addition before LDG-3291 applies it; it is not a
  silent fixture replacement.
- Witness: `next_col` off by one (`pulse_cols[[i]]`).

**R046** [LTB-0302] pulse inspection is P1/P2-only
(test-history-integration.R:287).
- Seam: S2 `wrap` of `p3_plan`, `p4_apply`, `p5_commit` with `enter`
  faults (test class), and of `p1_value`, `p2_decide` with no action.
  `ledgr_pulse_snapshot()` reaches the probed seat through
  `ledgr_execute_fold()` (R/pulse-snapshot.R:443).
- Remap: require actual seat entry; `fired = c(p1_value, p2_decide)`,
  `silent = c(p3_plan, p4_apply, p5_commit)`; the capture signal
  propagates out of P2; store-row counts unchanged; the inspection-caller
  half unchanged.
- Witness: inspection that lets the loop continue past the capture signal
  (the signal caught inside P2); the mutant must reach P3 and fire its
  fault.

**R086** same-pulse fills resolve before events (test-risk-fold.R:114).
- Seam: S1 wrapping mock of the merged `ledgr_cost_model_resolve`
  (deletion-readiness seed v2 Section 4.4: one batch resolve per pulse,
  called by the planner), recording "resolve" with the P4 records seen so
  far; S2 `wrap` of `p4_apply` observing `nf` at exit records the pulse's
  fill records.
- Fixture: the block's plain wrapper resolver is replaced by its base,
  `ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0)`, a
  package resolver, so the resolved prices and fees are identical. The
  change is forced: seed v2 Section 4.4 deletes `lean_cost_steps` and the
  non-package-resolver branch (`ledgr_plan_resolve`), so a plain function
  has no route into the planner (LDG-3286 reconciliation; Cut 28 gate,
  since the merged resolver exists only after LDG-3288).
- Remap: qualified to pulses that plan fills: this fixture has one resolve
  in total, on the first pulse, which precedes that pulse's two P4
  records; no resolve is required on the later holds; the handler
  assertions (two rows, one block, event_seq 1:2) stay on the terminal
  transfer.
- Witness: a planner that resolves once per candidate row (two resolve
  calls), which violates the exact one-call assertion.

**R087 a** [LTB-0281] stage order (test-risk-fold.R:161).
- Seam: S2 `wrap` of the five stage closures and `e_advance`, no action.
- Remap: the enter sequence is p1_value, p2_decide, p3_plan, p4_apply,
  p5_commit, e_advance for each of the three pulses of the original
  all-hold fold; the observe/decide/apply/commit packet field sets retire
  (c, approved). The b part's companion fold is in Section 7.1.
- Witness: P4 and P5 swapped in `run_loop` (loop.R:1047-1048).

**R088** [LTB-0136] logical commitment per pulse (test-risk-fold.R:244).
- Seam: S2 `wrap` of `p5_commit` observing `n_committed` at exit (written
  at loop.R:974). The terminal batch count is the block's own handler
  wrapper of `flush_pulse_events`, which the terminal transfer calls once
  per batch (facts.R:340; loop.R:1145 when there is no fill).
- Remap: committed counts after each P5 are c(2, 2, 2) (reproduced by
  `fold_probe.txt` in both modes); one terminal flush; rows, blocks and
  the max_pulses final-fill half kept independently (LR-20 authority, as
  approved).
- Witness: `n_committed <<- nf` removed from P5.

**R090** [LTB-0280] handler faults preserve atomicity
(test-risk-fold.R:408).
- Seam: S2 `replace` of `bound <- 65536L` in `loop_publish` (Section 4.3)
  by `bound <- 1L`, so each fill row is its own terminal batch; the
  block's `ledgr_output_handler` factory mock (S1) faults
  `write_fill_events` or `record_accounting_fact` at the first or second
  call (facts.R:334, :337), now the first and a later batch.
- Remap: `execution_mode = "db_live"` dropped (LR-12, Cut 28 gate);
  require the fault to fire, and `fail_at = 2` to occur after a
  successful batch; zero ledger rows and the error diagnostic on the
  durable path, the FAILED candidate with NA equity on the memory path,
  on both snapshots.
- Witness: the terminal transfer run outside the handler's run
  transaction (`loop_publish()` called after `run_transaction()`
  returns). It is relevant to the durable zero-ledger predicate; memory
  has no promised private rollback.

**R107** [LTB-0089] contexts expose only current features
(test-strategy-context-projection.R:54), **R108** [LTB-0091] authored
surface table (test-strategy-context-surface.R:172), **R109** [LTB-0119]
common eligibility planes (test-strategy-context-surface.R:308).
- Seam: S2 `wrap` of `p2_decide`; at exit, when the value is not a skip
  or stop, keep a frozen copy of `value$result$state_update` (returned at
  loop.R:790).
- Remap: the file helpers `strategy_context_projection_run` and
  `strategy_context_run_capture_updates` capture through the probe instead
  of wrapping `ledgr_fold_stage_decide`; fixtures, the expected vectors,
  the Rd table and `assert_surface` unchanged; the direct-context and
  `ledgr_pulse_snapshot` halves unchanged. R107's direct-context half
  calls `ledgr_pulse_context_build` with the same projection, pulse index,
  feature IDs, alias map and filtered context inputs, preserving the
  original fixtures and oracles. This is settled by amendment_ws48 and
  final inventory R035/R107/R222-R225. The alias-map refusal remains
  witnessed at builder entry.
- Witnesses: R107 binds the feature accessor in `ledgr_pulse_context_build`
  to the next pulse's projection column; R108 drops one documented field
  from that builder's result; R109 stops following membership in the
  context's eligibility planes. Apply each mutation to its final product
  owner and retain the existing row-specific runtime predicates.

**R113** [LTB-0505] skips bypass only decision and plan
(test-strategy-schedule.R:791).
- Seam: S2 `wrap` of the five stage closures (P2's exit value carries
  `skip`, loop.R:650-651); S2 `mark` in `p3_plan` after
  `actionable <- which(abs(tq - pos) > act_tol)` (loop.R:808); S1 counter
  on `ledgr_plan_pulse`; the history-view count through
  `ledgr_history_substrate_fold_reader` stays.
- Remap: Keep the existing hold fixture. Mark P3 after actionable is
  computed, recording i and actionable for every pulse, and correlate it
  with P2's copied skip result. Assert P1/P4/P5 counts equal pulse_count;
  strategy, non-skip P2 exits and history-view counts equal
  decision_pulse_count; skip exits equal scheduled_skip_count. Require
  both decision and skip populations. Observe the planner with an
  explicitly silent S1 counter on the clean hold run, and require zero
  planner calls on every skip pulse. Keep both named skip mutations, and
  add a control that invokes the planner on a skip with an empty
  actionable set: it must fail the zero-call predicate even though
  actionable stays empty. The changed-target witness must reach its
  planner call, and removing the skip branch must fail the
  strategy/decision counts. No fixture replacement is needed.
- Witnesses: the skip branch's targets set to `pos + 1` (P3 then plans
  on a skip pulse); the skip branch removed (the strategy is called on
  skip pulses).

**R140** [WS4a D5 D21] P2 isolation (test-ws4a-carrier.R:1355).
- Seam: S1 wrapping mock of `ledgr_pulse_context_build`, correlated with
  an S2 `p2_decide` window and active fold/pulse. Freeze the declared
  context projection immediately under Section 4.2 item 5. In each leak
  control return the builder's real context with the original leak added
  before the strategy receives it. Read the next bar for the control from
  test-owned fixture planes in run-axis order; do not add next-bar inputs
  to the product builder. Keep the S1 planner capture of `next_open` and
  `exec_ts` where planning occurs.
- Remap: `ws4a_p2_leaks()` checks the frozen context actually delivered
  to the strategy against that pulse's next bar. Keep the clean run, both
  leak controls and the static no-history controls. Count exactly one fold
  builder call per decided pulse in both settings, excluding constructor
  calls outside the fold window. Planner inputs carry no observation
  field, and a planner call is not required on a hold.
- Witness: the package context builder supplies next-column bars instead
  of current-column bars.

**R141** [WS4a D4] one normalization per decided pulse
(test-ws4a-carrier.R:1414).
- Seam: S2 `wrap` of `p2_decide` (the window, and the decided-pulse
  count: exits without skip or stop); S1 counter on the merged
  `ledgr_validate_strategy_targets` (lean_targets is its first branch,
  deletion-readiness 4.1); the control as an S1 mock of
  `ledgr_apply_risk_plan` (into which `lean_risk_targets` merges) that
  calls the validator again. The step compiler `ledgr_risk_compile_steps`
  (from `lean_risk_steps`) runs once per run in E (loop.R:216) and is not
  involved.
- Remap: the count equals decided pulses exactly, on both runs; the
  control breaks it; the static half is retargeted to `p2_decide`. The
  debug comparator that calls both implementations (loop.R:713-716) is
  class (b) and deleted, so the count is one per pulse in both settings.
- Witness: a second validator call after the risk plan in P2.

**R143** [WS4a O3.28] risk plan validated in E only
(test-ws4a-carrier.R:1493).
- Seam: S2 `wrap` of `p2_decide` as the window; S1 counter on
  `ledgr_risk_validate_compiled_plan`. E calls it at loop.R:214 today;
  LDG-3290's A H8 moves the check into `ledgr_validate_execution_spec()`
  and removes E's direct call.
- Remap: the P2 window fires; in-window calls are zero (a declared
  absence with the witness below as its positive control); at least one
  call outside P2 (the spec validator's check before the stages), so the
  counter is shown to bind; checked on LDG-3290's code. The direct
  opening-short refusal unchanged.
- Witness: a validator call inside P2.

**R147** [WS4a F4.27 empty plan], the skip half (test-ws4a-carrier.R:1765).
- Seam: S2 `wrap` of `p5_commit` observing `hd_recon` row `i` and `cash`
  at exit, and of `p2_decide` for the skip population, on a scheduled
  fixture; the block's mutant is S2's `replace` of
  `expected <- if (is.null(batch)) cash else batch$expected_final_cash`
  (loop.R:980) with `cash + 1` on the NULL-batch branch.
- Remap: require at least one positively identified skip pulse with
  `batch = NULL`; on every such pulse the reconciliation's expected cash
  (`hd_recon[i, 6]`) is identical to the fold cash. The `+1` mutant must
  fail that predicate or raise the named reconciliation refusal (P5's
  check, :990), not an unrelated error. The empty-plan half is R194's (b).
  This is a runtime point, not a text anchor (N6).
- Witness: the same `+ 1` edit on the switched package.

**R151** [WS4a D8] effects computed once, in P3 (test-ws4a-carrier.R:1941).
- Seam: S2 `wrap` of `p3_plan` as the window; S1 counter on
  `ledgr_fill_publication_deltas` (the planner calls it at plan.R:192);
  controls: S1 mock of the `ledgr_output_handler` factory whose
  `write_fill_events` recomputes the deltas (called by the terminal
  transfer, facts.R:334, outside every P3 window), and S1 mock of
  `ledgr_plan_pulse` that computes them a second time.
- Remap: fills > 0, outside calls 0, at most one call per P3, rows cover
  every fill, on the durable and memory paths; db_live dropped (LR-12);
  the static arithmetic scan (test-ws4a-carrier.R:1922-1937 and the
  region list) retargeted to the lean stages. Both halves are kept and
  demonstrated.
- Witnesses: the terminal recomputation (runtime half); an inline
  delta recomputation in P4 (`fill$cash_delta` from qty, price and fee),
  caught by the retained static scan, not by the call counter.

**R152** [WS4a 2.5] reused effects equal both formulas (test-ws4a-carrier.R:2020).
- Seam: S1 wrapping mock of `ledgr_plan_pulse`, keeping each non-empty
  `fill` (the planner's return is P3's batch, loop.R:825).
- Remap: keep the nonempty capture-count assertion (more than five
  batches), a positive sell population, both bit-exact formulas and the
  1e-9 control; db_live run dropped.
- Witness: `ledgr_fill_publication_deltas` computing a sell's cash delta
  as `qty * price + fee`.

**R162** [WS4a C13b] a candidate error leaves state unchanged
(test-ws4a-carrier.R:2641).
- Seam, remap and witnesses: Inject NaN into row two of a multi-row call
  to the merged lot-fill owner, and require the injection to fire. At P4
  entry and its error handler, freeze both the listed lean-owned fields
  and the actual output handler's publication buffers and durable ledger
  population, using the existing ws4a_buffers observation remapped only
  where its representation changes. The helper permits named observation
  callbacks evaluated at the boundary; it records only their frozen
  results. Require ledgr_invalid_lot_fill and identical before/error
  snapshots on durable and sequential memory paths; drop only db_live
  under LR-12. Keep the install-first control. Keep the original
  publication-first control as an actual row-one handler write before
  candidate calculation, and add the fl/nf premature-write control for the
  new records. Each must run to the intended lot refusal and fail the
  appropriate unchanged-state predicate. An unrelated error or probe-build
  refusal is not detection.
- The lean-owned fields: `book`, `cash`, `pos`, `event_seq`, `nf`, `fl`,
  `hd_fill_start`, `hd_nfill`, `hd_nrej`, `rj` (with its used count once
  LDG-3290's A H9 makes it an indexed record), `position_facts` and
  `last_executed`, observed in `p4_apply`; the NaN is injected through an
  S1 mock of `ledgr_lot_fill` (P4's kernel call, loop.R:887); the three
  controls are S2 `replace` edits before
  `applied <- ledgr_lot_fill_checked(book, fill)`.

**R168** [WS4a W1] P4's write order (test-ws4a-carrier.R:3090).
- Seam (required under either R9 choice): At the boundaries around book
  installation, compact-row and leg writes, sequence advance, positions
  and cash installation, freeze the relevant actual state and record when
  each required change is first observed. Use the registered fixture's
  nonzero state changes. Mark labels identify observation sites; labels
  alone are not the order predicate. Keep the original early sequence and
  early positions controls, including an early positions assignment that
  leaves the later canonical assignment intact. Add moved-statement
  controls. Rebuild the comparator for the final field set and reject
  every swapped pair; explicitly reconcile the old handler-specific
  leg/no-leg branches. Build observations after the product mutation; do
  not move an observation with a mutant as evidence of a runtime state
  change.
- The sites in `p4_apply` today: the book (loop.R:888), the compact rows
  and leg columns (:902-921), the sequence advance (:924), the positions
  (:926) and the cash (:928); the compiled-arm half dropped (LR-25).
  `order_probe.txt` shows why marks alone are not enough: an early
  positions write leaves the marker trace unchanged while positions are
  already installed at the legs site.
- Remap and witness: under the decided R9 order, option B (Section 7.3).

**R171** [WS4a D10] one equity row per valued pulse
(test-ws4a-carrier.R:3469).
- Seam: S2 `wrap` of `p1_value` observing `n_eq` at enter and exit, with
  the valued and stop populations from its exit value; the seat result's
  `equity_facts` copied (Section 4.2); the twice and never controls as S2
  `replace` edits of the equity block (loop.R:614-619): `n_eq + 2L`, and
  the whole write block removed.
- Remap: `n_eq` grows by one on every P1 exit without a stop and by none
  on a stop, with both populations nonempty; the returned equity carrier
  (loop.R:1399-1401) has `n_eq` rows and the frozen prefix contents and
  counts hold; the static ownership controls are retargeted to the lean
  stages and the sinks (LDG-3291).
- Witness: the "twice" edit on the switched package.

**R172** [WS4a F4.49 O3.78] each stop applied once
(test-ws4a-carrier.R:3517).
- Seam: S2 `wrap` of the five stage closures observing `processed` at
  enter and exit; an application is an exit whose value has
  `stop = TRUE` (P1 :596, P2 :766, P3 :842); counted is that exit's
  `processed` change; stopped rows come from an S1 wrapping mock of
  `ledgr_fold_diagnostic_writer` counting `outcome == "stopped"` in
  `append_block` before forwarding. The P3 stop is forced as in R191.
- Remap: Keep the clean P3-stop fixture and its exact applications=2L,
  stopped_rows=2L, counted=2L oracle, with both run and sweep returning
  the intended incomplete result. The processed-increment mutation must
  yield exactly applications=2L, stopped_rows=2L, counted=4L; its reason
  is that lean records the stop row once independently of the scalar
  increment. Retain a separate duplicate-row control: duplicate the
  stopped rows at the terminal writer boundary, count them before
  forwarding, and require the stopped-row predicate to reject exactly four
  handed stopped rows while applications and counted remain two. Do not
  credit an unrelated writer/sequence failure. A full run has zero stop
  exits. Distinguish P1 uncounted valuation stops from P2/P3 counted
  stops. The deleted caller scan is replaced by the rebuilt stage
  ownership/write-set check, not a claim about a nonexistent function.
- LDG-3286's proposed product-side control (the stopped row added twice
  in `loop_expand`) may be kept beside the writer-boundary control if it
  reaches the stopped-row counter without an unrelated refusal. Its
  optional addition does not reopen the final inventory's settlement of
  the exact controls and replacement stage ownership check.
- Witness: the processed-increment edit (`processed <<- processed + 2L`
  at the P3 stop, loop.R:841) on the switched package.

**R191** helper `ws4a_3168_capture` (test-ws4a-carrier.R:3136).
- Seam: rebuilt on S2: `wrap` of `p1_value` (equity rows, as R171), of
  the stage closures (stops, as R172) and of `loop_publish` (the terminal
  transfer replaces per-pulse drains, D3-A); the seat result's
  `equity_facts`; the writer mock of R172 for handed rows; the `stop_at`
  perturbation as an S1 mock of `ledgr_plan_pulse` that adds 1 to
  `expected_final_cash` when the active fold's most recent `p3_plan` enter
  event has `i == stop_at` (P3 then stops at its reconciliation,
  loop.R:832-842), with the injection's reach asserted; `mutate` becomes a
  list of S2 `replace` edits.
- Witness: carried by its users (R171, R172 and the other blocks that use
  it), with their row-handing predicates.

**R132** [WS4a D7]: Section 6.

### 7.3 R168 under the decided R9 order (option B)

R9 as amended by D3-A ordered sequence advance before recording legs;
P4 writes the leg columns (loop.R:919-921) before advancing `event_seq`
(:924). The maintainer chose option B on 2026-11-28 ("agreed"):
[Amendment: the order inside P4 (Cut 28, 2026-11-28)](rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md#amendment-the-order-inside-p4-cut-28-2026-11-28)
replaces R9's first ordering sentences with exactly:

> Failed candidate calculation changes no handler state. P4 installs the
> successful book, reserves/writes compact owned rows including their leg
> columns, advances accepted sequence/time metadata and event sequence,
> then installs lot-derived positions and ordered cash, in that order.

The remainder of R9, including P5 commitment and leg visibility, is
unchanged. The code does not change. R168's finding reads (review round 1
S4, "If B is selected"):

> The maintainer's explicit pending-R9 amendment permits compact leg
> columns before sequence advance. R168 checks book/rows with legs,
> sequence, positions, cash through actual state observations. LDG-3286
> records this authority and the comparator remap before workstream 49.

Witness: positions installed before the legs (the early positions
assignment that leaves the canonical one intact).

## 8. The package debug mode

### 8.1 What it controls

One flag, `.ledgr_debug` in the namespace (the successor of `.lean_debug`;
LDG-3285 records it). It does two things and nothing else:

- every retained debug site (class (a) of LDG-3285; today for example
  loop.R:579, :754, :775, :993, fifo.R:76, :190, :313) runs its assertion;
- the seat calls `ledgr_fold_envelope_plain()` (the plain step-through
  path) instead of evaluating the compiled body in a hashed frame
  (loop.R:1468-1469).

Debug changes assertions and which form of the one body runs, never
arithmetic, ownership or publication (pulse plumbing R1). It is not part
of any identity, store, config or result. There is one engine in both
settings: the compiled body is compiled from the plain function's body.

### 8.2 How it is initialized

- `R/` defines `.ledgr_debug <- FALSE` at top level, so the installed
  default is production.
- Parse LEDGR_INTERNAL_DEBUG once per namespace load: unset or "0" is
  FALSE, "1" is TRUE, and every other value raises
  ledgr_invalid_internal_debug inside the parser/.onLoad, before any other
  .onLoad side effects. Direct parser tests assert that class. A fresh
  installed load must fail with the diagnostic naming the invalid setting;
  base loadNamespace wraps hook failures, so its outer error is not
  promised to retain the ledgr class. Assign the scalar to the existing
  namespace binding before sealing. Its value is fixed for that loaded
  namespace; later Sys.setenv calls do not change it. Explicit development
  unload/reload creates a new namespace lifetime. There is no runtime
  setter and no ledgr storage of this setting.
- `loadNamespace()` runs `.onLoad` before it seals the namespace (R 4.6.1:
  the `.onLoad` hook at line 303 of `deparse(loadNamespace)`,
  `sealNamespace(ns)` at line 422; the review reproduced this), so no
  `unlockBinding()` is needed; `pkgload::load_all()` runs `.onLoad` too.
- Reading the locked binding costs what reading `.lean_debug` costs today
  (48 ns per `if`, against 64 ns for an environment-held flag).
- The variable is internal and is documented for contributors (AGENTS.md,
  by LDG-3293), not for users.

### 8.3 Workers

`ledgr_parallel_ledgr_load_expr()` (R/parallel-workers.R:293-314) gains
the parent's mode. Substitute the parent's observed namespace scalar as a
logical constant, never the current environment-variable request. Before
library() or pkgload::load_all(), inspect any already-loaded ledgr
namespace. Refuse a different observed mode with
ledgr_internal_debug_mismatch; reuse a matching namespace after the
separate origin check. For an unloaded worker, set the variable to "1" or
"0", load the package, then compare its observed scalar to the parent
constant and refuse any mismatch. Keep the after-load check in all cases.
The installed proof includes clean workers, a preloaded mismatch and a
parent whose environment-variable request has changed since load, plus
the existing worker-fold assertion and dispatch proofs. Do not reset a
daemon's mode by a development reload.

This is the explicit worker setting pulse plumbing R1 requires; it runs
once per worker setup. The inspection reads the flag with
`get(".ledgr_debug", envir = asNamespace("ledgr"))` (no `:::`).

### 8.4 The three paths

| process | dispatch | assertions |
| --- | --- | --- |
| `LEDGR_INTERNAL_DEBUG` unset or 0 (users, examples, vignettes) | hashed frame, compiled body | off |
| `LEDGR_INTERNAL_DEBUG=1` | plain function (`debug()` on `ledgr_fold_envelope_plain` steps through it) | on |
| hashed-frame witness, in a debug-on process | the witness evaluates the installed compiled body in a hashed frame itself (19.12's test-only adapter) | on |

### 8.5 The suite with debug on and off

- `tests/testthat.R` (the R CMD check entry) sets the variable to `"1"`
  before `library(ledgr)` when it is unset, so check runs debug on, as
  AGENTS.md says the suite does.
- Local runs set it before the R process loads ledgr: one run with `1`
  and one with `0` (LDG-3291's two full-suite runs; parity's two arms).
  AGENTS.md's verification commands gain the variable (LDG-3293).
- A helper, `tests/testthat/helper-debug-mode.R`, runs first and records
  the observed mode in the run's output, and fails when the observed mode
  differs from the requested one.

### 8.6 What proves the selected mode

Requesting a mode is not evidence. A proof observes three things, beside
the separate positive fold-entry, frame and bytecode proof (LDG-3292):

1. **Value**: the namespace flag in the process, read with `get()`.
2. **Dispatch**: during one fold, a pass-through mock of
   `ledgr_fold_envelope_plain` is called once with debug on and never with
   it off (the seat calls it by name only in debug).
3. **Assertions ran and still refuse**: use the class (a) guard in
   `ledgr_plan_result` (current plan.R:146). Call
   `ledgr_plan_result(list(fill = list(), rejection = list()), character(), 0, 1L, integer(), 1L)`:
   require `ledgr_invalid_pulse_plan` with debug on and a returned plan
   with debug off. Do not call `ledgr_carrier_plan` directly as the
   mode-discriminating input, since that validator refuses in both modes.
   Also retain final inventory R199's pass-through S1 mock of
   `ledgr_carrier_plan` during a valid trading fold: require its in-fold
   call with debug on and zero such calls off, with the P3 planning
   population and fold entry independently proved. The invalid-input
   check proves the assertion's behavior; the pass-through counter proves
   that the fold reaches its guarded call. LDG-3292 retains the separate
   actual-worker fold assertion proof.

The suite helper checks 1 and 3 in the parent. The worker load expression
checks 1 in every worker (8.3). LDG-3292's proof checks all three in the
parent and in actual workers, including a debug-only assertion firing in
a worker's fold, as its acceptance requires.

## 9. What the consuming tickets do

- **LDG-3285**: the name map already states each closure's name
  (`ledgr_fold_envelope_plain/<name>`) and `ledgr_risk_compile_steps`;
  it adds `.ledgr_debug`, lists the in-envelope committed-prefix reader
  (loop.R:365-376) and the retired hook calls (including facts.R:62) with
  their dispositions, decides whether `live$in_pulses` stays, records the
  selected class (a) ledgr_plan_result guard of 8.6 point 3, and points the capacity, prefix, bound
  and window dispositions (Q1, Q2; CW-1 to CW-4) at Section 4.4.
- **LDG-3286**: writes each row of Section 7 into its reconciled
  inventory row with the seam point and witness named here; adds
  supplement rows for the new test infrastructure (the two helper files,
  the helper's own checks, `tests/testthat.R`'s default, R132's remap
  without `ledgr_lot_add_realized`); records and gets approval for the two
  companion setups (R040's increasing-target run, R087 b's first-pulse
  buy) with their stated reasons; lists R041 and R089 under both shapes;
  records R089's added publication-buffer observation and its reason;
  reconciles R168 under the maintainer's option B (the R9 amendment and
  the comparator remap, Section 7.3); confirms every "(proposed)"
  witness; replaces R172's caller scan by the rebuilt write-set check;
  updates the final inventory where this seed wins (R020, R040, R087 b,
  R113, R132, R172) and records R086's fixture change with its reason;
  applies the decided direct-context remaps for R035/R107/R222-R225 and
  records R009/R140 as S1 builder observations with S2 fold windows. R199
  records both the guarded refusal proof and its in-fold pass-through
  counter; R198 records the full Section 4.2 helper checks, including
  source-sensitive cache invalidation, frozen reference-bearing
  observations, per-site reach and the explicit R132 multiplicity
  exception. R172's settled exact controls and replacement ownership scan
  are propagated without an open maintainer question. LDG-3286 propagates
  the same R009/R140 seam text and the R107/R108 witness owners into its
  final rows; a historical source citation may still name lean_context,
  but an operative post-switch seam may not name /context.
- **LDG-3287**: implements Section 8 (the flag, `.onLoad` and its parser,
  the worker load expression), the seat's dispatch on the flag, and
  Section 4.3's four statements; deletes the hooks and the committed-prefix
  reader; moves the context builder to `ledgr_pulse_context_build`
  (amendment_ws48); keeps P4's order (option B, no code change); adds
  nothing for tests.
- **LDG-3291**: adds the two helpers with their own checks (Section 4.2),
  applies the reconciled rows through the name map, and for each seamed
  row demonstrates on the switched package that the block passes and fails
  on its witness (a mutation of the switched code), with no-action probes
  compared with the unmocked seat; owns R090's bound and the helper side of
  Section 4.4; runs the full suite with the variable at 1 and at 0, each
  run's log showing the observed mode.
- **LDG-3292**: proves that the installed bytecode was built from the
  installed plain body, and the seat's dispatch, frame and unwinding;
  runs Section 4.4's (a) to (d) on the installed candidate, in parent and
  workers, with the runner installing the transformation in each worker;
  and runs the proof of Section 8.6 in parent and workers, including the
  preloaded-mismatch and changed-request cases of 8.3.

## 10. Questions for the maintainer

None open. v2's only question (R9 and R168) was decided on 2026-11-28:
option B (Section 7.3). The seed itself awaits the maintainer's
acceptance.
