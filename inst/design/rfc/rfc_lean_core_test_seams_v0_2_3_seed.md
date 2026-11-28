# Lean Core Test Seams And The Package Debug Mode: Seed

- Author: Claude, 2026-11-28, at the maintainer's request.
- Status: draft seed, for its Type 2 review. Implements nothing.
- Required by: LDG-3284 (Cut 28, workstream 48); interface Section 19.14
  switch obligation 6; Cut 27 amendment_test_inventory (10); cut review 28
  findings R3 (R132's detector) and R7 (the package debug mechanism).
- Consumed by: LDG-3286 (the inventory supplement and its row
  reconciliation), LDG-3287 (the move, the installed body and the debug
  mechanism), LDG-3291 (the tests), LDG-3292 (the proof of the selected
  mode in parent and workers).
- Evidence: release/v0.2.3 at `a9ee8297` (Cut 28 accepted). Line numbers
  below are on that commit; function names are the reference.

## What this seed decides

1. The seam shape for every inventory row that needs a point inside a
   stage closure, its production cost and its debug/production split
   (Sections 3 to 5).
2. For each of the 29 distinct seamed rows, and for R132, the seam point,
   the remapped block in outline, the registered witness it must still
   reject, and the observation or injection it needs (Section 7).
3. R132's corrected detector for the merged lot kernel (Section 6).
4. How the installed package's internal debug mode is initialized and
   selected in parent and worker processes, how the suite runs with it on
   and off, and what proves the selected mode (Section 8).
5. What LDG-3286, LDG-3287 and LDG-3291 do with it (Section 9).

## What it does not decide

- The deletion and merge list and the name map (LDG-3285). New package
  names are written `ledgr_<concept>` where the map decides them.
- Any row's semantic oracle. Every row keeps its approved claim and
  oracle; this seed only says where the block observes or injects.
- The rebuild of LTB-0279 and `tools/check-fold-phase-contract.R` on the
  lean stages (LDG-3291, amendment_test_inventory (5)); the static halves
  of the rows below follow that rebuild.
- The install-time compilation itself and its fresh-process proof
  (LDG-3287, LDG-3292). Section 8 only fixes the debug flag those use.

## Evidence read

- `dev/lean_core/loop.R` (the envelope, its stage closures, the hooks
  object, the terminal transfer, the hashed seat), `fifo.R`, `plan.R`
  (`lean_plan_pulse`), `marks.R` (`lean_marks_clean`), `facts.R`
  (`lean_facts_accept`, `lean_facts_emit`), `checks.R`, `load.R`,
  `loop_harness.R`, `loop_workers.R`.
- `dev/lean_core/parity/evidence/ldg3280/cut28_design_item.md`,
  `census/inventory.csv` (all 30 rows below, full text),
  `remaps/helper-candidate.R`, `remaps/R087/gate.md`,
  `remaps/R147/finding.md`, `parity/remap_demo.R` (what a registered
  witness is: a mutation of the candidate's product code that the
  remapped block must fail on).
- `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` (Cut 28 entry,
  LDG-3284 to LDG-3292), `cut_review_28.md` R3 and R7.
- `inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md`
  Section 3 (R1 to R4, R13) and Section 4.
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
- Two probes, scripts kept in the session scratchpad (not evidence of
  record): `cost_probe.R` (flag reads and inert hook calls, base R only)
  and `onload_order.R` (where `loadNamespace` runs `.onLoad`).

## 1. The problem

The stages E and P1 to P5 are closures defined inside
`lean_fold_envelope_plain` (loop.R:185): `lean_p1_value` (:564),
`lean_p2_decide` (:636), `lean_p3_plan` (:801), `lean_p4_apply` (:858),
`lean_p5_commit` (:962), `lean_e_advance` (:1024), with the helpers
`lean_context` (:419), `grow` (:379), `run_loop` (:1034) and the terminal
transfer `lean_loop_publish` (:1109). A closure is created on each call of
the envelope, so `local_mocked_bindings()` cannot reach it.

Today the only way in is the harness hooks object: `lean_hooks` is read
once per fold (loop.R:188) from the inert default `lean_hooks_inert()`
(:49-56), and `loop_harness.R:194-222` swaps in a recording set. Its
twelve call points are loop.R:189, :192, :287, :289, :354, :365, :377,
:528, :1054, :1118, :1289 and :1391. They retire at the switch (Cut 27
decision 4; LDG-3287), and this seed must not reinstate them.

Every fold in the package enters through one function:
`ledgr_execute_fold()` calls `ledgr_fold_envelope()`
(R/fold-engine.R:1666-1668), and its only callers are the runner, pulse
inspection and the sweep candidate (R/backtest-runner.R:847,
R/pulse-snapshot.R:443, R/sweep.R:1827). After the switch the seat is the
lean one (loop.R:1467-1470). This single entry is what Section 4 uses.

## 2. Requirements

- **N1.** No test-only code in production: no hook object, no seam
  argument, no branch whose only purpose is a test (pulse plumbing R1:
  debug changes assertions only; R3 and R4 keep production to product
  refusals and no producer checks).
- **N2.** The harness hooks are not reinstated, under this or another
  name.
- **N3.** A seam that is not reached fails its block. No block may pass
  because its injection or observation silently never ran.
- **N4.** Observations copy what they read at the moment they read it
  (pulse plumbing R13); no live environment is kept as the record.
- **N5.** The seamed blocks run under both debug settings, and with debug
  off they run the hashed form production runs.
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
closures at their definition, optionally replaces one exact statement
inside a named closure, and installs a seat built from that copy in place
of `ledgr_fold_envelope` with `local_mocked_bindings()`, for the block's
duration only. Cost in production: none; nothing in `R/` knows about it.
It reaches every closure boundary, envelope state at those boundaries,
and, through exact statement replacement, any statement a row's witness
or mutant needs. This is the mechanism the parity variants already use
("A text edit to the plain function (a parity variant) is compiled with
it", loop.R:1454), and the suite already rebuilds bodies for its controls
(`ws4a_inject`, the `body<-` mutants of [WS4a F4.27] and [WS4a W1]).

## 4. Decision

Two shapes, both test-side, both with no production code:

- **S1, a package mock** (option c), wherever the row's point is a call
  from a stage to a package function and the row needs only that call's
  arguments, return value or a fault in it.
- **S2, the fold probe** (option d), wherever the row needs a closure
  boundary, envelope state, a stage local, a statement order, or a mutant
  inside a stage.

A row may use both (an S2 window and an S1 counter, for example). Options
(a) and (b) are rejected for the reasons in Section 3.

### 4.1 S1 rules

- The mock names the package function through the decision-3 name map.
  `local_mocked_bindings()` already fails when the binding does not exist,
  so a renamed or deleted function fails the block.
- Every S1 block asserts that its mock ran: an exact count where the
  claim gives one, otherwise at least once (N3). A wrapping mock calls the
  original and returns its value unchanged unless the row injects.
- Mocks do not reach sweep workers. Seamed sweep blocks run their
  candidates sequentially, as the pin's blocks already do.

### 4.2 S2: the fold probe

A new test helper file, `tests/testthat/helper-fold-probe.R` (a test
change beyond the LDG-3280 rows, so LDG-3286 rows it). Its interface, in
outline:

```r
rec <- ledgr_test_fold_probe(
  wrap = list(                       # closure name -> what to do at its boundary
    lean_p4_apply = list(observe = c("book", "cash", "nf"),   # copied at enter and exit/error
                         enter = function(ev) NULL,           # may abort (a fault)
                         exit = function(ev, value) value)),  # may return a changed value
  replace = list(                    # exact statement replacement inside a closure
    list(where = "lean_p5_commit",
         old = quote(expected <- if (is.null(batch)) cash else batch$expected_final_cash),
         new = quote(expected <- if (is.null(batch)) cash + 1 else batch$expected_final_cash))),
  mark = list(                       # record after one exact statement runs
    list(where = "lean_p3_plan",
         after = quote(next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L),
         observe = "next_col")))
# ... run the block's fold(s) ...
ledgr_test_probe_check(rec, fired = c("lean_p4_apply"), silent = character())
```

What the helper does:

1. Takes `body(ledgr_fold_envelope_plain)` from the namespace. For each
   `wrap` name it finds the assignment `name <- function(...)` among the
   body's top-level statements and inserts, right after it,
   `name <- WRAP("name", name, environment())`, where `WRAP` is the
   recorder's wrap function spliced into the body as a value, so the
   probed copy keeps the namespace as its environment. Callers find the
   closure by name in the envelope frame at call time (run_loop calls the
   stages by name, loop.R:1041-1049; P2 calls `lean_context` at :686), so
   they get the wrapper. The wrapper records an enter event, runs the
   closure, records an exit event with its value, or records an error
   event through `withCallingHandlers()` and lets the condition propagate
   unchanged.
2. Applies each `replace` and `mark` inside the named closure. `old` and
   `after` are a parsed statement, or a run of consecutive statements,
   compared with `identical()` on the language objects. Each must match
   exactly once in that closure; `mark` inserts a recorder call after the
   matched statement. This is the same discipline as `remap_demo.R`'s
   mutation.csv (an exact replacement that must occur once).
3. Builds the probed seat with the production seat's dispatch: with
   debug on it calls the probed plain function, with debug off it
   evaluates the probed body, compiled once, in
   `new.env(hash = TRUE, parent = environment())`, as loop.R:1467-1470
   does. So the seamed blocks run the hashed form in the debug-off suite
   (N5). Compiling costs about 0.35 s (19.12); the helper caches the
   compiled copy per probe specification within a test file.
4. Installs the seat with
   `local_mocked_bindings(ledgr_fold_envelope = seat, .package = "ledgr",
   .env = parent.frame())`, so it is undone when the block ends.
5. Each event records the closure name, the pulse `i` when the closure
   takes one, the phase (enter, exit, error, mark), an invocation number,
   and copies (`mget()`) of the declared `observe` names from the envelope
   frame or, for a mark, the closure's own frame. An environment-valued
   name is copied with `as.list()`; a name not bound at the event is an
   error (N4).

What makes it non-vacuous (N3):

- The helper refuses to build when a `wrap`, `replace` or `mark` names a
  closure that is not defined exactly once among the envelope body's
  top-level statements, or when an anchor does not match exactly once.
- The recorder counts seat entries. `ledgr_test_probe_check()` fails when
  the seat was never entered, when a closure listed in `fired` has no
  event, or when one listed in `silent` has any. Every S2 block calls it
  with every closure it wraps in one of the two lists.
- An injected fault uses a test-only condition class, and the block
  expects that class, so a fault that never fired cannot look like a pass.

What it does not prove. It runs a copy of the production body with
wrappers and the row's own changes. Its result is evidence about the
stage code, not about the seat: the seat's dispatch, frame type and
bytecode are proved by the installed-package proof (LDG-3287, LDG-3292).
Wrappers add one call frame per closure call. The stages do not inspect
their callers (19.12 forbids it at the body's top level; the closures do
not use it), and the exception diagnostic records only class and message
(loop.R:1383-1385), so the frame does not change any recorded result.

Debug comparators. Today, with debug on, P2 also calls `lean_context`
from the class (b) comparators (loop.R:666, :683). LDG-3288 deletes them
(`lean_loop_pin_ctx` goes), so after the switch `lean_context` runs once
per decided pulse in both settings. The rows that wrap it (R009, R140)
rely on that deletion; if a comparator survived, their counts would
differ by debug setting and `ledgr_test_probe_check()` exposes it.

Seam names. S2 addresses closures by their names inside the envelope.
LDG-3285's name map states each closure's final name (kept, or renamed),
and the helper's calls in the tests use those names. A rename the tests
miss fails at build (the closure is not found), not silently.

### 4.3 The production side

Nothing in `R/` exists for a test. Two production statements change only
because the hooks retire, and the probe then reaches them:

- `bound <- 65536L` replaces `bound <- as.integer(hooks$batch_rows())`
  (loop.R:1118). R010 and R090 lower it through S2's `replace`; LDG-3292's
  batch-one proofs reach it the same way or by their own disposition
  (LDG-3285).
- `capacity <- max_events` replaces `hooks$capacity(max_events)`
  (loop.R:354); `fn()` replaces `hooks$publish(fn)` (:1054); the other
  hook calls go with their purpose (LDG-3285 lists them).

## 5. The debug/production split of the seams

| | production (debug off) | debug on |
| --- | --- | --- |
| S1 | no code; the block's mock replaces a package binding for the block | the same |
| S2 | no code; the probed seat evaluates the probed compiled body in a hashed frame | the probed seat calls the probed plain function |
| assertions | off | on, in the probed copy too (it reads the same flag) |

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
A counter on a step function sees zero steps everywhere
(review_probe.txt:49, cut review R3), and the discarded-step mutant has no
effect on any value, so only an observation of the step's execution can
catch it.

Rejected: a production step function called per consuming row. It is a
helper kept for the old mock (LDG-3286 forbids it), and a closure call
per fill row costs about 0.2 us per row in the scan.

Decided: the block counts executions of the inline step with S2's `mark`,
applied to the two kernel functions as top-level package functions. The
helper offers the same `replace` and `mark` facilities for a top-level
function as for the envelope:

```r
rec <- ledgr_test_fn_probe(c("ledgr_lot_simple", "ledgr_lot_general"),   # name-map names
  mark = list(list(after = quote(comp <- (t - realized) - y))))           # matched once per function
```

It builds a probed copy of each named function, installs it with
`local_mocked_bindings()`, records one invocation per call and attributes
each mark to its invocation. `ledgr_lot_apply()` calls the two kernels by
name, so it calls the probed copies.

The remapped block:

- **Starting book**: unchanged (`ledgr_lot_book(2L)`, realized 5,
  compensation 1e-13).
- **No step on an opening**: `ledgr_lot_opening(start, c(1L, 2L),
  c(3, -1.5), c(10, -2))` (the merged signature is the lean one,
  fifo.R:105). Pass when at least one kernel invocation ran, every
  invocation has zero marks, and `realized_pnl` and `realized_comp` are
  `identical()` to the start.
- **M6**: a probed general kernel whose guard is removed (`replace` the
  guarded block `if (consuming[[k]]) { ... }` by its four statements), so
  an opening row takes the step and keeps it. The block must fail it
  (marks > 0, and the values change).
- **M6 discarded**: the guarded block replaced by
  `if (consuming[[k]]) { <step> } else { saved <- c(realized, comp);
  <step>; realized <- saved[[1L]]; comp <- saved[[2L]] }`. The values are
  unchanged; the block must fail it on the marks alone. The mark is
  placed after the mutation, so it matches both step copies; on the
  unmutated kernels the helper requires exactly one match per function.
- **One step per fill**: `ledgr_lot_fill(start, 1L, 1L, 1, 10)`. Pass when
  at least one invocation ran and every invocation has exactly one mark.
  This holds in both debug settings: with debug on, `ledgr_lot_apply()`
  runs the general kernel after a served simple block (fifo.R:190), and
  each of the two invocations takes one step.
- **Registered witness on the switched package**: the M6 and M6-discarded
  edits applied to the package's own general kernel (a mutation of the
  switched code, LDG-3291) fail the block; the mutated kernel's FIFO
  corpus is not the concern of this block.
- The `ledgr_lot_add_realized` mock is deleted. No step helper is kept.

R135 scans the same two kernel functions through the name map
(LDG-3286 lists them).

## 7. The rows

The design item has seven entries in its first table and 24 in its
second; R025 and R087 are in both, so there are 29 distinct rows. They
are exactly the 29 rows whose handling contains `a` in
`census/inventory.csv`. R132 (handling `d`) is the thirtieth entry here,
for the detector of Section 6. "Witness" is the registered witness: the
mutation of the switched product code the remapped block must fail on
(LDG-3291 demonstrates each). Where the inventory row names no witness,
the one given is this seed's proposal, marked "(proposed)", for LDG-3286
to confirm against the block.

### 7.1 Rows through a top-level lean function (S1)

For these seven, a mock of the package function suffices after the
switch. Each becomes a package function under the name map; each block
asserts its mock ran.

| row | block (file:line) | package function | S1 mock and remap | witness |
| --- | --- | --- | --- | --- |
| R020 | [LTB-0055] (test-corporate-action-recovery.R:153) | `ledgr_facts_accept` (facts.R:80) | wrapping mock records each committed DISPOSITION row per candidate; the handler-append half moves to it (D3-A R9); keep "failed candidate keeps no retained returns, sibling does" and "no rollback machinery" | (proposed) the terminal transfer run for a failed candidate (`lean_loop_publish` reached after an error), which hands the failed candidate's DISPOSITION row to its handler |
| R024 | [LTB-0554] (test-diagnostic-decoder.R:2) | `ledgr_marks_clean` (marks.R:191) | mock returns the real result with every element FALSE, so every decision cell and fill is explicit (P4 uses it at loop.R:866, :878); file census remapped (Cut 28 gate, as approved) | a decoder change that drops one logical row kind (the physical/decoded comparison fails) |
| R025 direct | [LTB-0556] (test-diagnostic-decoder.R:232) | `ledgr_marks_clean` | direct calls with the same exact (1e-12) and missing controls; no seam | the certification rule loosened to tolerance (`all.equal`) or NA kept as clean |
| R041 | next-open proposal (test-fill-model.R:191) | `ledgr_plan_pulse` (plan.R:149) | wrapping mock keeps the first non-empty returned `fill` and the `instrument_ids` argument; compare with `ledgr_test_next_open_fill` as now. The bar-projection half needs R040's S2 mark (LDG-3286 reconciles: the row is listed only in the first table) | a planner that crosses the instrument mapping (`pos` of another run position) |
| R042 | next-open planning (test-fill-model.R:249) | `ledgr_plan_pulse` | wrapping mock keeps `next_open` and the first non-empty `fill`; assert `next_open[fill$pos] == 101` and `fill$pos == match("AAA", instrument_ids)` | P3 passing the current open (`bars$open[, col]`) instead of the next one (loop.R:827) |
| R087 b | [LTB-0281] (test-risk-fold.R:161) | `ledgr_plan_pulse` | wrapping mock inside the running fold, last returned batch, the three frozen name lists unchanged (`remaps/R087/gate.md`; Cut 28 gate) | renaming one fill field in `lean_plan_groups` (as gate.md) |
| R089 | [LTB-0137] (test-risk-fold.R:312) | `ledgr_lot_fill` (merged kernel, fifo.R:109) | the block's mock unchanged in shape: abort when the row count first reaches two. P4 calls the kernel once per pulse with the whole batch (`lean_lot_fill_checked`, fifo.R:147-148), so the fault fires on that call; the bisection that follows (:123-142) re-raises the same condition, class kept | publishing the pulse's first fill before the candidate (the R162 "published" edit in P4) leaves a ledger row |

### 7.2 Rows that need a point inside a stage closure (S2, with S1 where noted)

Each block below calls `ledgr_test_probe_check()` with every wrapped
closure in `fired` or `silent`.

**R009** [LTB-0282] availability exception stages retain baseline labels
(test-availability-economics.R:938).
- Seam: S2 `wrap` of `lean_context` with an `enter` fault (test class).
  `live$cur_stage` is "valuation" from P1 (loop.R:567) until the strategy
  call (:689), and P2 builds the context at :686, so the exception row
  records "valuation". The state half keeps its S1 mock of
  `ledgr_strategy_state_apply_values`, which lean P5 calls for a plain
  list update (:1013) under "accounting" (:968).
- Remap: replace the `ledgr_update_pulse_context_helpers` mock (the lean
  fold calls it only from the debug comparator `lean_loop_pin_ctx`,
  :466, which the switch deletes) by the probe; stored stage labels
  unchanged.
- Witness: `live$cur_stage <- "strategy"` moved before the context build.

**R010** prepared valuation and linear event growth
(test-availability-economics.R:1003).
- Seam: S2 `replace` of `fcap <- 1024L` (loop.R:314) by `fcap <- 2L`, and
  `wrap` of the `grow` closure (:379), counting calls whose `x` is the
  fill record (`"evseq" %in% names(x)`). Five fills from capacity 2 grow
  twice (2 to 4 to 8).
- Remap: the handler-growth count becomes the fill-record growth count
  (the row's approved "equivalent observation"); `>= 2` kept; the
  handler-capacity mocks may stay but no longer carry the claim; status,
  stop reason, fills, marks and the LR-01 decision row unchanged.
- Witness: the doubling branch removed (`if (nf + n_fill > fcap) {...}` at
  :895-898 replaced by nothing; R then extends the vectors implicitly),
  which gives zero growths.

**R025 order half** [LTB-0556] (test-diagnostic-decoder.R:232).
- Seam: S1 wrapping mock of `ledgr_marks_clean` (called by P4 at
  loop.R:866) records "certified" and asserts the pulse's strategy call
  has happened (the block's own strategy sets the flag, as now); S1
  wrapping mock of `ledgr_fold_diagnostic_writer` whose returned writer's
  `append_block` and `append_implicit` record "expanded" and assert
  certified > 0. Assert every certification precedes the first expansion,
  and the certification count equals the pulse count.
- Remap: the `ledgr_diagnostic_clean_hold` and
  `ledgr_fold_staging_add_residual` mocks go (old fold only).
- Witness: certification moved into the terminal expansion (the
  `lean_marks_clean` call made from `lean_loop_expand`).
- Note: holistic B H5 stops the fold from building a writer only to read
  `can_encode` and `keep` (loop.R:274-277), so after LDG-3290 the writer
  constructor is called only by the terminal transfer.

**R040** the execution packet projects the next bar
(test-fill-model.R:109).
- Seam: S2 `mark` after `next_col <- ...` in `lean_p3_plan` (loop.R:812),
  observing `next_col`; S1 wrapping mock of `ledgr_plan_pulse` keeps
  `next_open` and `exec_ts`.
- Remap: for each pulse with a next bar, the five fields are read from the
  prepared planes at `next_col` (as approved) and compared with the next
  session's bars in run-axis order; `next_open` equals the open column;
  the reversed-mapping and corrupted-field controls unchanged; three
  projections expected, as now.
- Witness: `next_col` off by one (`pulse_cols[[i]]`).

**R046** [LTB-0302] pulse inspection is P1/P2-only
(test-history-integration.R:287).
- Seam: S2 `wrap` of `lean_p3_plan`, `lean_p4_apply`, `lean_p5_commit`
  with `enter` faults (test class), and of `lean_p1_value`,
  `lean_p2_decide` with no action. `ledgr_pulse_snapshot()` reaches the
  probed seat through `ledgr_execute_fold()` (R/pulse-snapshot.R:443).
- Remap: `fired = c(p1, p2)`, `silent = c(p3, p4, p5)`; the snapshot
  returns; the "no store rows" and inspection-caller halves unchanged.
- Witness: inspection that lets the loop continue past the capture
  signal (the signal caught inside P2), which enters P3.

**R086** same-pulse fills resolve before events (test-risk-fold.R:114).
- Seam: the block's own cost resolver (a plain function, so
  `lean_cost_steps()` returns NULL and the planner calls it,
  checks.R:108-112, plan.R:173-174) records "resolve"; S2 `wrap` of
  `lean_p4_apply` observing `nf` at exit records the pulse's fill records.
- Remap: per pulse, exactly one resolve precedes the pulse's P4 records
  (two records on the first pulse); the handler assertions (two rows, one
  block, event_seq 1:2) stay on the terminal transfer.
- Witness: a planner that resolves once per candidate row (two resolver
  calls in the pulse).

**R087 a** [LTB-0281] stage order (test-risk-fold.R:161).
- Seam: S2 `wrap` of the five stage closures and `lean_e_advance`, no
  action.
- Remap: the enter sequence is p1, p2, p3, p4, p5, e for each of the
  three pulses; the observe/decide/apply/commit packet field sets retire
  (c, approved).
- Witness: P4 and P5 swapped in `run_loop` (loop.R:1047-1048).

**R088** [LTB-0136] logical commitment per pulse (test-risk-fold.R:244).
- Seam: S2 `wrap` of `lean_p5_commit` observing `n_committed` at exit
  (written at loop.R:974). The terminal batch count is the block's own
  handler wrapper of `flush_pulse_events`, which the terminal transfer
  calls once per batch (facts.R:340; loop.R:1145 when there is no fill).
- Remap: committed counts after each P5 are c(2, 2, 2); one terminal
  batch; rows, blocks and the max_pulses half unchanged (LR-20 authority,
  as approved).
- Witness: `n_committed <<- nf` removed from P5 (the count stays 0 until
  the end).

**R090** [LTB-0280] handler faults preserve atomicity
(test-risk-fold.R:408).
- Seam: S2 `replace` of `bound <- 65536L` (Section 4.3) by `bound <- 1L`,
  so each fill row is its own terminal batch; the block's
  `ledgr_output_handler` factory mock (S1) faults `write_fill_events` or
  `record_accounting_fact` at the first or second call (facts.R:334,
  :337), now the first and a later batch of the terminal transfer.
- Remap: `execution_mode = "db_live"` dropped (LR-12, Cut 28 gate); assert
  the fault fired; zero ledger rows, the error diagnostic and the FAILED
  candidate with NA equity unchanged, on durable and memory paths and
  both snapshots.
- Witness: the terminal transfer run outside the handler's run
  transaction (`lean_loop_publish()` called after `run_transaction()`
  returns), which leaves the first batch's rows.

**R107** [LTB-0089] contexts expose only current features
(test-strategy-context-projection.R:54), **R108** [LTB-0091] authored
surface table (test-strategy-context-surface.R:172), **R109** [LTB-0119]
common eligibility planes (test-strategy-context-surface.R:308).
- Seam: S2 `wrap` of `lean_p2_decide`; at exit, when the value is not a
  skip or stop, keep `value$result$state_update` (returned at loop.R:790).
- Remap: the file helpers `strategy_context_projection_run` and
  `strategy_context_run_capture_updates` capture through the probe instead
  of wrapping `ledgr_fold_stage_decide`; fixtures, the expected vectors,
  the Rd table and `assert_surface` unchanged; the direct-context and
  `ledgr_pulse_snapshot` halves unchanged.
- Witnesses: R107, the context's feature accessor bound to the next
  pulse's projection column (`projection_idx[[i + 1L]]` in
  `lean_context`);
  R108, one documented context field dropped from `lean_context`; R109,
  `buyable` no longer following membership in the context's planes
  (proposed for R108 and R109).

**R113** [LTB-0505] skips bypass only decision and plan
(test-strategy-schedule.R:791).
- Seam: S2 `wrap` of the five stage closures; P2's exit value carries
  `skip` (loop.R:650-651); S1 wrapping mock of `ledgr_plan_pulse`; the
  history-view count through `ledgr_history_substrate_fold_reader` stays.
- Remap: P1, P4 and P5 enter on every pulse; the strategy is called and
  P2 returns without `skip` exactly on decision pulses; the planner is
  never called on a skip pulse. The lean core enters P2 and P3 on skip
  pulses too (empty actionable set), so the block counts the skip branch
  and the planner, not closure entries (as approved).
- Finding for LDG-3286: the fixture strategy holds, so the planner is
  never called on any pulse and its half is vacuous on this fixture. The
  reconciled row should add a decision-pulse trade to the fixture or
  observe P3's actionable set (an S2 `mark` after `actionable <- ...`,
  loop.R:808) instead.
- Witness: the skip branch's targets set to `pos + 1` (P3 then plans on
  a skip pulse), or the skip branch removed (the strategy is called on
  skip pulses).

**R140** [WS4a D5 D21] P2 isolation (test-ws4a-carrier.R:1355).
- Seam: S2 `wrap` of `lean_context`; at exit keep the context, and in the
  two leak runs return it with the leak added (the next bar as an
  `execution` field, or the next open as an unlabeled `extra` column),
  before the strategy sees it. S1 wrapping mock of `ledgr_plan_pulse`
  keeps P3's execution inputs (`next_open`, `exec_ts`).
- Remap: `ws4a_p2_leaks()` runs on the context the strategy received,
  against the next bar read from the prepared planes; the clean run finds
  nothing, the two leak runs are caught as now; P3's inputs carry no
  observation field. The static half follows the phase-checker rebuild
  (LDG-3291).
- Witness: `lean_context`'s bars taken at `col + 1L`.

**R141** [WS4a D4] one normalization per decided pulse
(test-ws4a-carrier.R:1414).
- Seam: S2 `wrap` of `lean_p2_decide` (the window and the decided-pulse
  count: exits without skip or stop); S1 counter on the merged
  `ledgr_validate_strategy_targets` (lean_targets is its first branch,
  deletion-readiness 4.1); the control as an S1 mock of the merged risk
  function (`lean_risk_targets`'s name-map name) that calls the validator
  again.
- Remap: count equals decided pulses on both runs; the control breaks it;
  static half retargeted to `lean_p2_decide`. The debug comparator that
  calls both implementations (loop.R:713-716) is class (b) and deleted,
  so the count is one per pulse in both debug settings.
- Witness: a second validator call after the risk plan in P2.

**R143** [WS4a O3.28] risk plan validated in E only
(test-ws4a-carrier.R:1493).
- Seam: S2 `wrap` of `lean_p2_decide` as the window; S1 counter on
  `ledgr_risk_validate_compiled_plan` (E calls it at loop.R:214).
- Remap: assert P2 fired and in-window calls are zero; the short-exposure
  half unchanged.
- Witness: a validator call inside P2.

**R147** [WS4a F4.27 empty plan], the skip half (test-ws4a-carrier.R:1765).
- Seam: S2 `wrap` of `lean_p5_commit` observing `hd_recon` row `i` and
  `cash` at exit, on a scheduled fixture with skip pulses (P2's skip exit
  marks them); the block's mutant is S2's `replace` of
  `expected <- if (is.null(batch)) cash else batch$expected_final_cash`
  (loop.R:980) with `cash + 1` on the skip branch.
- Remap: on every skip pulse the reconciliation's expected cash
  (`hd_recon[i, 6]`) is identical to the fold cash; the mutant run must
  fail the predicate or refuse at P5's reconciliation check (:990); either
  counts as caught, nothing else does. The empty-plan half is R194's (b).
  This is a runtime point, not a text anchor (N6).
- Witness: the same `+ 1` edit on the switched package.

**R151** [WS4a D8] effects computed once, in P3 (test-ws4a-carrier.R:1941).
- Seam: S2 `wrap` of `lean_p3_plan` as the window; S1 counter on
  `ledgr_fill_publication_deltas` (the planner calls it at plan.R:192);
  controls: S1 mock of the `ledgr_output_handler` factory whose
  `write_fill_events` recomputes the deltas (called by the terminal
  transfer, facts.R:334, outside every P3 window), and S1 mock of
  `ledgr_plan_pulse` that computes them a second time.
- Remap: fills > 0, outside calls 0, at most one call per P3, rows cover
  every fill, on the durable and memory paths; db_live dropped (LR-12);
  static region retargeted to the lean stages.
- Witness: a delta recomputation in P4 before the records (`fill$cash_delta`
  recomputed from qty, price and fee).

**R152** [WS4a 2.5] reused effects equal both formulas (test-ws4a-carrier.R:2020).
- Seam: S1 wrapping mock of `ledgr_plan_pulse`, keeping each non-empty
  `fill` (the planner's return is P3's batch, loop.R:825).
- Remap: oracle and the 1e-9 control unchanged; db_live run dropped.
- Witness: `ledgr_fill_publication_deltas` computing a sell's cash delta
  as `qty * price + fee`.

**R162** [WS4a C13b] a candidate error leaves state unchanged
(test-ws4a-carrier.R:2641).
- Seam: S1 mock of the merged `ledgr_lot_fill` setting the second row's
  fee to NaN on a multi-row batch (P4's kernel call, loop.R:887); S2
  `wrap` of `lean_p4_apply` observing `book`, `cash`, `pos`,
  `event_seq`, `nf`, `fl`, `hd_fill_start`, `hd_nfill`, `hd_nrej`, `rj`,
  `position_facts` and `last_executed` at enter and at error.
- Remap: the refusal is `ledgr_invalid_lot_fill` on the durable run and
  the memory sweep (db_live dropped); the enter and error snapshots are
  identical. The block's two mutants become S2 `replace` edits before
  `applied <- lean_lot_fill_checked(book, fill)`: "installed"
  (`book <<-` the first row's kernel result) and "published" (row one
  written into `fl` and `nf` advanced); each must change the snapshot.
- Witness: the "installed" edit on the switched package.

**R168** [WS4a W1] P4's write order (test-ws4a-carrier.R:3090).
- Seam: S2 `mark` after each of P4's install statements: the book
  (loop.R:888), the leg columns (:919-921), the sequence advance (:924),
  the positions (:926) and the cash (:928).
- Remap: the declared order becomes the lean one (book, rows with legs,
  sequence, positions, cash); the swapped-pair comparator controls
  unchanged; the two production mutants become S2 `replace` edits
  (sequence advanced before the rows; positions installed before the
  legs); the compiled-arm half dropped (LR-25). A mark moves with its
  statement, so a reordering edit changes the observed order.
- Carried to LDG-3286: the inventory row's open question (lean writes the
  leg columns before advancing `event_seq`, inside one function) still
  needs the maintainer's confirmation that this meets R9.
- Witness: positions installed before the legs.

**R171** [WS4a D10] one equity row per valued pulse
(test-ws4a-carrier.R:3469).
- Seam: S2 `wrap` of `lean_p1_value` observing `n_eq` at enter and exit;
  the block's twice and never controls as S2 `replace` edits of the
  equity block (loop.R:614-619): `n_eq + 2L`, and the block removed
  (replacing only the increment would write row 0 and fail on R's
  `[[0]]`, not on the detector).
- Remap: `n_eq` grows by one on every P1 exit without a stop and by none
  on a stop; the returned equity carrier (loop.R:1399-1401) has `n_eq`
  rows; the static ownership census is retargeted to the lean stages and
  the sinks (LDG-3291).
- Witness: the "twice" edit on the switched package.

**R172** [WS4a F4.49 O3.78] each stop applied once
(test-ws4a-carrier.R:3517).
- Seam: S2 `wrap` of the five stage closures observing `processed` at
  enter and exit; an application is an exit whose value has
  `stop = TRUE` (P1 :596, P2 :766, P3 :842); counted is that exit's
  `processed` change; stopped rows come from an S1 wrapping mock of
  `ledgr_fold_diagnostic_writer` counting `outcome == "stopped"` in
  `append_block`. The P3 stop is forced as in R191.
- Remap: the clean counter is exact, as now; the "twice" control is an S2
  `replace` doubling the P3 stop's `processed <<- processed + 1L`; the
  block requires the mutant's counter to differ from the clean one (the
  lean core has no stop-application function, so the old exact mutant
  counter has no counterpart; LDG-3286 confirms this is not a weakening);
  a full run applies none. The caller-scan half has no subject (no
  `ledgr_fold_apply_stop`) and is reconciled by LDG-3286.
- Witness: the doubling edit on the switched package.

**R191** helper `ws4a_3168_capture` (test-ws4a-carrier.R:3136).
- Seam: rebuilt on S2: `wrap` of `lean_p1_value` (equity rows, as R171),
  of the stage closures (stops, as R172) and of `lean_loop_publish` (the
  terminal transfer replaces per-pulse drains, D3-A); the writer mock of
  R172 for handed rows; the `stop_at` perturbation as an S1 mock of
  `ledgr_plan_pulse` that adds 1 to `expected_final_cash` when the most
  recent P3 enter event's `i` equals `stop_at` (P3 then stops at its
  reconciliation, loop.R:832-842); `mutate` becomes a list of S2
  `replace` edits.
- Witness: carried by its users (R171, R172 and the other blocks that use
  it); the helper is demonstrated through them.

**R132** [WS4a D7]: Section 6.

## 8. The package debug mode

### 8.1 What it controls

One flag, `.ledgr_debug` in the namespace (the name-map name of
`.lean_debug`). It does two things and nothing else:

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
- `.onLoad` (R/ledgr-package.R:71) reads the process environment variable
  `LEDGR_INTERNAL_DEBUG` once: unset or `"0"` gives FALSE, `"1"` gives
  TRUE, any other value stops the load with a classed error (a mistyped
  request must not silently run production). It assigns the flag in the
  namespace. `loadNamespace()` runs `.onLoad` before it seals the
  namespace (R 4.6.1: the `.onLoad` hook at line 303 of
  `deparse(loadNamespace)`, `sealNamespace(ns)` at line 422), so no
  `unlockBinding()` is needed; `pkgload::load_all()` runs `.onLoad` too.
- After load the flag is a locked binding: the mode is fixed for the
  process, and reading it costs what reading `.lean_debug` costs today
  (48 ns per `if`, against 64 ns for an environment-held flag).
- There is no setter, no R option and no stored control. The variable is
  internal and is documented for contributors (AGENTS.md, by LDG-3293),
  not for users.

### 8.3 Workers

`ledgr_parallel_ledgr_load_expr()` (R/parallel-workers.R:293-314) gains
the parent's mode as a substituted constant: the worker sets
`LEDGR_INTERNAL_DEBUG` to it before `library(ledgr)` or
`pkgload::load_all()`, and after loading compares the worker's flag
(`get(".ledgr_debug", envir = asNamespace("ledgr"))`, no `:::`) with it
and stops with a classed error on a mismatch, for example a daemon that
had ledgr loaded with the other mode. This is the explicit worker setting
pulse plumbing R1 requires; it runs once per worker setup.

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

Requesting a mode is not evidence. A proof observes three things:

1. **Value**: the namespace flag in the process, read with `get()`.
2. **Dispatch**: during one fold, a pass-through mock of
   `ledgr_fold_envelope_plain` is called once with debug on and never with
   it off (the seat calls it by name only in debug).
3. **Assertions ran**: one retained debug-only assertion, called directly
   on an input that it refuses and whose production branch accepts,
   refuses with its class in debug and returns in production. LDG-3285's
   classification picks the site; it must be a class (a) property check
   whose production branch returns normally on that input.

The suite helper checks 1 and 3 in the parent. The worker load expression
checks 1 in every worker (8.3). LDG-3292's proof checks all three in the
parent and in actual workers, including a debug-only assertion firing in
a worker's fold, as its acceptance requires.

## 9. What the consuming tickets do

- **LDG-3285**: states each stage closure's final name in the name map
  (S2 addresses closures by name) and the flag's name; picks the
  assertion site of 8.6 point 3; lists the retired hook calls and the two
  statements of Section 4.3.
- **LDG-3286**: writes each row of Section 7 into its reconciled
  inventory row with the seam point and witness named here; adds
  supplement rows for the new test infrastructure (the two helper files,
  `tests/testthat.R`'s default, R132's remap without
  `ledgr_lot_add_realized`); settles the findings marked here: R041's
  second-table dependency, R113's vacuous planner half, R168's R9
  question, R172's mutant counter and caller scan, and every "(proposed)"
  witness.
- **LDG-3287**: implements Section 8 (the flag, `.onLoad`, the worker load
  expression), the seat's dispatch on the flag, and Section 4.3; adds
  nothing for tests.
- **LDG-3291**: adds the two helpers, applies the reconciled rows through
  the name map, and for each seamed row demonstrates on the switched
  package that the block passes and fails on its witness (a mutation of
  the switched code); runs the full suite with the variable at 1 and at
  0, each run's log showing the observed mode.
- **LDG-3292**: the installed-package proof of Section 8.6 in parent and
  workers, beside the bytecode and frame-type proof of 19.12.

## 10. Questions for the maintainer

1. **The selection channel.** An environment variable read once at load
   (`LEDGR_INTERNAL_DEBUG`) is a process setting that any user could set,
   though it is not persisted, not documented for users and changes only
   assertions. The alternative, an R option read at load, does not reach
   R CMD check's test process or worker processes without extra plumbing.
   Is the variable, and its name, acceptable?
2. **The seam convention.** S2 means a seamed block runs a test-built copy
   of the envelope body (with its wrappers and the block's own edits),
   not the installed seat. The seat itself is proved separately. Is that
   acceptable as the suite's convention for stage-level claims, in place
   of any production hook?
