# LDG-3285: the surviving comparison population and the checker treatment

This fixes, before workstream 49 starts, what the O1 and O4 comparisons of
the switched package must produce and how `oracle_check.R --dispositions`
treats the approved retirements. LDG-3292 executes it. The dispositions are
in `dispositions.csv`; the full examined population is in `examined.csv`
(built and checked by `examined_build.R`).

## The record archive

Unchanged and checked in full: the 236 files and their digests in
`../ldg3282/oracle_records.csv`, and every table or case against
`../ldg3282/oracle_tables.csv`. A retired workload or case keeps its record,
and the record is still validated. Nothing under
`C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f` is changed.

## The surviving population

| Kind | Recorded | Retired | Surviving | Candidate output |
| --- | ---: | ---: | ---: | --- |
| Gate workloads | 235 | 2 | 233 | `gate/<workload>_lean.rds`, one file per workload |
| Gate tables | 3,585 | 32 | 3,553 | `(path, table)` inside that file |
| Cut18 cases | 145 | 8 | 137 | the list name `<family>\|<case>` in `cut18/cut18_lean_d0.rds` and `cut18_lean_d1.rds` |
| Cut18 outcomes | 290 | 16 | 274 | one per case and debug setting |

Retired workloads: `witness_checkpoint_control`, `witness_checkpoint_null`
(retarget to CW-8). Retired cases: the six `DBG|...` cases
(retire_harness_only), `R1|steps_param_reference` (retarget to CW-9) and
`R2|steps_foreign_resolver` (retarget to CW-13).

Every other recorded workload and case survives. 51 workloads and no case
are listed as compare_unchanged: their callable or harness subject changes,
but their output must still match. The other 182 workloads and 137 cases are
not affected (`examined.csv` gives each reason).

## The checker treatment

`oracle_check.R --dispositions=<csv>` (without the argument it is unchanged,
byte for byte; see README):

1. The archive is checked as before (missing, extra and corrupt records,
   record tables against the manifest).
2. The table is checked: the eight columns; kind in workload, case, fault;
   disposition in compare_unchanged, compare_under_difference, retarget,
   retire_harness_only; id, subject and authority on every row; a
   replacement witness on every retarget; no (kind, id) twice, and for a
   fault no (recorded_in, id) twice, because the planner and the gate both
   register `fill_price_ulp`. A workload id must be a recorded workload, a
   case id a recorded case. A fault id must be a name in its `recorded_in`
   file. Each failure is a FAIL row.
3. retarget and retire_harness_only take a workload or case out of the
   comparison. Its candidate output must be absent. A present output is an
   **extra retirement** and fails: the runner must not execute a retired
   callable, and a retirement whose output still exists is not needed.
   An absent one gives a RETIRED row naming the disposition and authority.
4. Every surviving workload and case is required **exactly once**. A missing
   one is an **unlisted omission** and fails ("candidate output missing", or
   "case only in the record"). These also fail: a candidate file
   `gate/<x>_lean.rds` for no recorded workload, a case in no record, and a
   path, table or case name given twice in a candidate output.
5. A compare_under_difference row is **unused** and fails unless some
   comparison of its workload or case is ACCEPTED through `--accepted`.
   compare_unchanged rows add no condition. Their outputs are compared like
   any surviving output.
6. Fault rows are checked for form only and reported as DISPOSITION rows.
   O6 (LDG-3292) runs them.

Value acceptances stay separate from retirements (Cut 28 decision 11). The
global enumerated differences (identity rule 6 and the store successor,
`feature_engine_version`, the reader fee split, Q3) go through `--accepted`
with LDG-3292's scoped diffs. They apply to compare_unchanged workloads like
any other. No disposition row can admit a changed table.

The checker never needs a pin output to stand in for a candidate. A retired
id must be absent. A surviving id must come from the candidate runner, and
the checker cannot prove where a surviving file came from. Its provenance is
the LDG-3292 positive runner's job: candidate origin and actual fold entry
in the parent and the workers.

## Replacement witnesses and Cut 28 deliverables

The `replacement_witness` and `notes` columns name these. "Exists" means a
witness in the tree today. The CW items are Cut 28 deliverables.

| Name | What | Owner |
| --- | --- | --- |
| CW-1 | capacity seam on the installed candidate: lowers the fold's fill-event limit and the retaining handler's room, as `hooks$capacity` and the pin's `init_buffers` seam did | LDG-3284 seed, LDG-3292 |
| CW-2 | committed-prefix observation on the installed candidate, read by `lw_prefix_reads` in place of `hooks$committed` | LDG-3284 seed, LDG-3292 |
| CW-3 | runner-side store, sink and hold detectors (replacing `lean_watch_backend`, `lean_watch_handler`, `hooks$hold_expansion`) with an in-pulse window | LDG-3292 O6 |
| CW-4 | batch-one and normal-bound proofs on the installed package | LDG-3292 |
| CW-5 | terminal-fault rollback witness with a runner-side append observer, with its control | LDG-3292 |
| CW-6 | worker observation on the installed candidate: origin, actual fold entry, debug mode, no persistent writes; channel faults keep their channel detector (re-review N2) | LDG-3292 positive runner |
| CW-7 | a reach marker for rehosted variants in place of `lean_entry$variant_reached` | LDG-3292 O6 |
| CW-8 | retired-control witness: `checkpoint_every` key (10000 and NULL) refused at entry through ledgr_run and ledgr_sweep | LDG-3289 |
| CW-9 | Q3 cases: `ledgr_invalid_risk_plan` at setup through ledgr_run and ledgr_sweep, and the precedence case | LDG-3288 |
| CW-10 | supplement row R230: `class(ctx$state)` on the shared-view path (read_fast_path retires harness-only, maintainer 2026-11-28) | LDG-3286 |
| CW-11 | `control_unreached` re-sited in a retained debug-only property check | LDG-3292 O6 |
| CW-12 | `reason_levels_swapped` rehosted on the package's reason levels | LDG-3292 O6 |
| CW-13 | a foreign-resolver case through the merged `ledgr_cost_model_resolve`, against the pin's `ledgr_plan_resolve` | LDG-3288 |

The surviving claims of retired or retargeted harness records:

| Claim | Witness |
| --- | --- |
| Caller RNG restored, seeded and unseeded, kind included (from the backstop rerun faults) | exists: `tests/testthat/test-rng-isolation.R`, `test-rng.R` [LTB-0268]; and the `rng_entry` and `rng_after` tables of the ten backstop workloads, which stay compare_unchanged |
| Rollback after a terminal fault | CW-5 |
| Exceptions: caught and rethrown strategy errors, caller handlers, the state refusal after P5 | the compare_unchanged records themselves (`witness_caught_rethrow*`, `witness_outer_handler`, `witness_state_refusal`) |
| The checkpoint_every refusal | CW-8 |
| Committed-prefix reads | CW-2 on the 29 prefix-observing workloads (10 of them also need CW-1) |
| No store access, sink call or hold expansion while pulses run | CW-3 |
| Worker origin, fold entry and record integrity | CW-6 |
| An unresolved risk parameter never reaches risk application | CW-9 |

If CW-1 or CW-2 is not provided, the affected compare_unchanged rows cannot
be compared. They then need a maintainer disposition before the frozen
final run (README Q1).
