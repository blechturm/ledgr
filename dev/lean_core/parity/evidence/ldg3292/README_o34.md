# LDG-3292 part 2: O3, O4 and the installed-package proof (19.12)

Brief: `cut28-scratch/ldg3292_o34_brief.md`. Authority: LDG-3288 acceptance
items 5 (O4) and 6 (O3), LDG-3287's last acceptance item and LDG-3292's
installed-package proof (interface Section 19.12).

Candidate: an installed build of `cut28-switch` at 6ea0f21c (R/ as of
89900748, the envelope compiled for a local frame below the namespace),
library `C:/Users/maxth/ledgr-wt/cut28-lib-o34`, installed from a
`git archive` of that commit. A first build at 434a6dbe gave the same O3 and
O4 results (R/lot-accounting.R, R/terminal-outcomes.R and the risk, cost,
target, sizing, state and planner owners are unchanged between the two).
Pin: library `pin-lib-7f65733f`, records `pin-outcomes-7f65733f` and
`pin-outcomes-7f65733f-fifo` (read only).

## O4: the cut18 witnesses (`o4/`)

`cut18_witness.R` calls the merged package functions (name map
`ldg3287/name_map.csv`) in the fold's form (the arguments R/fold-loop.R and
R/fold-plan.R pass) and dumps `cut18/cut18_lean_d<0|1>.rds`, one process per
debug mode with the mode observed in the namespace. It also calls each case
in the package form (the pin call's arguments) and reports both against the
record. `o34_cut18_check.R` runs `oracle_check.R` (working-tree copy with
O1's scoped-acceptance extension, sha256 52c93c9b..., inactive without
`--accepted`) on the cut18 record alone, with the disposition table's case and
fault rows.

Result, debug off and on alike: 137 surviving cases; 132 identical, 5 differ;
16 retired rows (the six DBG cases and the two retargets, in each mode);
manifest missing 0, unlisted 0. ORACLE CHECK FAIL on the 5 (10 rows),
`differences.csv`:
- R1 max_weight_equity_negative, max_weight_equity_na,
  max_weight_price_zero_on_target, order_max_weight_first_bad_price: class,
  message, payload and parent identical; only the condition's `call` differs
  (pin `ledgr_risk_context_equity` / `ledgr_apply_risk_step_max_weight`,
  candidate `ledgr_apply_risk_plan`): the raising helpers were merged into
  the one risk application.
- R1 steps_unsupported_type: the pin record is lean_risk_steps' decline
  (NULL) of a step type setup never admits; the merged
  ledgr_risk_compile_steps() has no decline and returns
  list(list(long_only = FALSE, max_weight = numeric(0))). The case is not in
  dispositions.csv (its siblings steps_param_reference and
  steps_foreign_resolver are retargeted).
No authority covers either difference; no acceptance was added. They need a
maintainer disposition (accept the `call` field as a merge consequence, or
keep the helper's call; retire or retarget steps_unsupported_type).

Not run here: the cut18 registered faults (kept as the fault registry in
cut18_witness.R; O6 rehosts them) and the retarget witnesses CW-9 (Q3,
through ledgr_run/ledgr_sweep) and CW-13 (foreign resolver), which
dispositions.csv assigns to LDG-3288.

## O3: the FIFO corpus (`o3/`)

The pin's live parts were captured first on the pin library in their own
process (`fifo_pin_capture.R`): the generated kernel streams
(`fifo_streams.R`), the simple-path cases (`fifo_simple_cases.R`), and the
new caller streams (`fifo_caller_streams.R`): 23 opening-import cases
(ledgr_lot_book_from_opening) and 17 terminal-disposition streams
(ledgr_disposition_post with kernel fills between posts; 180 steps, 20
refusals). Capture: `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live/fifo_pin_live.rds`,
sha256 0ed2253bd3d9209fbcc8a180ab475d257597b991bb8e21fff9f87a5c0bcccf4b.

`fifo_check.R` then ran fifo_population.R, and fifo_parity.R and
fifo_simple_cases.R in each debug mode. CHECK PASSED (`fifo_check.log`):
- populations: the two test-suite captures identical, 145,679 calls (145,640
  lot calls, 39 input refusals), 60,470 distinct keys, 118 files;
- captured calls (`fifo_parity_debug<0|1>.csv`): A0 214, momentum 21,
  fill-heavy 1,249 and the suite's 145,620 compared calls (20 mocked, not
  compared) identical in both modes, with inputs kept, ownership and leg fees;
  37 of 37 compared refusals identical. By caller (`fifo_test_callers_*`):
  replay 102,898, opening import 411, terminal disposition 63, fold fills
  2,216, all identical;
- input refusals: 33 economic identical in both modes; the 6 shape-only ones
  identical with debug on (debug off accepts 5 of them, LR-18);
- kernel streams: 18 streams, 1,560 steps, identical in both modes;
- caller streams (`fifo_caller_streams_*`): every opening case and every
  disposition step (results, appended event rows, state, refusals) identical
  in both modes;
- simple cases: 21 of 21 on the expected path and identical, both modes;
- mutations of the installed R/lot-accounting.R source (shown to deparse as
  the installed functions, and to reproduce the package unmutated): all eight
  fail parity in both modes (five also break a caller stream); the two
  simple-path ones are reached with debug on; the control is not;
- static calls: the kernel calls only its own functions and the shared
  validators.
The CSVs and per-script logs in `o3/` are the first run's (434a6dbe build;
`fifo_check.log`). The second run, on the 6ea0f21c build
(`fifo_check_6ea0f21c.log`), used `--evidence=o3`, so its CSVs are shown
equal to these.

Observation: `ledgr_lot_dust_tolerance_rows()` and `ledgr_lot_add_realized()`
remain in R/lot-accounting.R with no caller in R/ (tests/testthat/
test-ws4a-carrier.R uses them); LDG-3288 says the dust helpers are deleted.

## 19.12: the installed-package proof (`s19_12/`)

`hashed_frame_witness.R` (rehosted) on the installed build, every part in
fresh processes; it accepts either compile form (the build's
`ledgr_fold_envelope_compile()` when present, else compile(env = the
namespace)).

A. `installed_envelope_probe.R`, one process per fault and debug mode, one
`ledgr_run()` of crossover_3x40 (`frame_checks.csv`, `probe_*.log`):
- bytecode: `ledgr_fold_envelope_code` is bytecode; its constant pool's first
  entry is identical() to `body(ledgr_fold_envelope_plain)`; its disassembly
  equals a fresh compile of that body in the package's form; a fresh compile
  of an edited body differs (control);
- no compilation: compiler::compile() and compiler::cmpfun() are traced
  before ledgr loads. At namespace load and during the fold there is no
  compile() call and no cmpfun() of the seat, the plain function or a
  function with its body, in either mode. The cmpfun() calls that do occur
  are JIT compilations of closures outside ledgr's envelope: three at load
  (closures of the observing session), and in the fold a compiler-internal
  helper, the traced ledgr_validate_execution_spec (the observer) and the
  witness's strategy function;
- dispatch and frame: debug off, the seat is entered once, the plain
  function never (a pass-through counter in its binding), and the body's
  first top-level call is made from a hashed environment whose parent is the
  seat's frame; debug on, the plain function is entered once and the body
  runs in its own unhashed call frame;
- the six-call scan of the plain body's top level is empty, and no namespace
  function mentions topLevelEnvironment (the development workaround is gone).
- Faults on the installed bindings, each caught by its check and only there:
  flag (seat ignores the debug flag: debug on fails plain_entries and
  frame_hashed), unhashed (debug off fails frame_hashed), stale_code
  (compiled code from an edited body: bytecode fails in both modes),
  compile_at_entry (the seat compiles at fold entry: debug off fails
  no_compile_at_load_or_fold), five top-level sys.call() spellings (scan
  fails in both modes); the nested_control fails nothing. The scan's own 174
  cases are as expected (`scan_cases.csv`).

B. `hashed_frame_adapter.R` (`adapter.csv`): with debug on, the installed
compiled body evaluated in its hashed frame (plain function replaced by a
refusal) gives tables identical to the plain function's on crossover_3x40,
s2_sizing_rebalance and s3_freeze_exit (16 tables each, one adapter entry per
fold). Its fault (`hashed_frame_adapter_fault.R`: the equity record one row
past its rows, in the compiled code only) is refused on each workload by the
retained equity-carrier assertion ("Invalid internal equity: `n` is not a
used-row count within the capacity."); with debug off the assertion does not
run and the run fails later on a production refusal ("Current equity
evidence contains an out-of-calendar pulse."). The pre-switch fault (the lean
context's `.safety_state`) was caught by the lean-versus-pin context
comparison, which the switch deleted, so the fault was replaced by one a
retained assertion owns.

C. Semantics (`semantics.csv`): 10 cases, 60 fields; 55 equal, and the 5
differences are the existing exclusions: the condition call of a top-level
stop() or rlang::abort() (4 cases) and caller inspection (1).

Result: `hashed-frame witness: PASS` (`witness.log`): 174 scan cases, 22
probe runs (11 faults x 2 modes) and 9 adapter rows as expected, semantics as
expected. The probe's per-run records are `probe_<fault>_debug<0|1>.rds`.

Limits: the frame observation reads the caller frame of the body's first
top-level call (ledgr_validate_execution_spec, traced); the plain-function
count is a pass-through binding, so the debug-on run executes the installed
plain function unmodified. The adapter's workloads come from
oracle_candidate.R (working-tree copy, sha256 e064a838..., with O1's
uncommitted observation-point edits), sourced with its arguments set by the
adapter.
