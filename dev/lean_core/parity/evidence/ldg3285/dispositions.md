# LDG-3285: dispositions of retired harness cases

This covers LDG-3285's last two acceptance items (cut review 28 R4 and
re-review N2). It extends the LDG-3282 coverage matrix with a disposition
for every recorded workload, case and registered fault whose harness subject
or callable retires at the switch. It also fixes the surviving comparison
population and the checker treatment. LDG-3292 executes it. This directory's
README.md covers the deletion list and is written by another part of the
ticket. This file is the README for the dispositions.

## Files

- `dispositions.csv`: the affected records, one row each, with kind, id,
  recorded_in, subject, disposition, authority, replacement_witness and
  notes.
- `examined.csv`: all 519 examined records, with the reason for each one
  not affected. These are the 235 gate workloads and 145 cut18 cases of the
  manifest, plus 139 registered faults: 105 in loop_parity.R, 22 in
  cut18_witness.R, 9 in fifo_parity.R and 3 in plan_parity.R.
- `examined_build.R`: builds `examined.csv` from the manifest, the registry
  sources (parsed, not run) and `dispositions.csv`. It fails if a
  disposition names nothing in the population, or names it twice.
- `population.md`: the surviving population, the checker rules and the
  replacement witnesses (CW-1 to CW-13).
- `../../oracle_check.R --dispositions=<csv>`: the checker extension.
- `../../oracle_dispositions_controls.R`: its controls, with their results
  in `controls.csv` and `controls.log`.

## What was decided

| Kind | compare_unchanged | compare_under_difference | retarget | retire_harness_only | Not affected |
| --- | ---: | ---: | ---: | ---: | ---: |
| Workloads (235) | 51 | 0 | 2 | 0 | 182 |
| Cases (145) | 0 | 0 | 2 | 6 | 137 |
| Faults (139) | 20 | 0 | 24 | 12 | 83 |

- **The backstop workloads compare unchanged.** This covers witness_backstop,
  _sweep, _kind, the caught and rethrow ones, witness_outer_handler and the
  two s5_workers_backstop ones. coverage_matrix.md:81 said they would leave
  O1 as listed differences. Reading the harness shows otherwise. Since
  Cut 19 decision 6 no gate run marks these attempts: the frozen backstop
  path is empty for the eight history workloads. The s5 worker seam is
  guarded by `lw_lean_installed()`, so it is inert on the switched package.
  Each record is the pin's plain public run. Keeping them compared keeps
  their RNG and exception claims witnessed. This supersedes that line of
  the matrix for these ten workloads.
- **The checkpoint-control workloads are retargeted** to the LR-20 refusal
  witness (CW-8, LDG-3289). The switched package refuses the key, so the
  candidate cannot have the pin's tables.
- **The six DBG cases and the fault debug_payload_unchecked retire.** Their
  only subject is lean_debug_same, a class (b) comparator
  (`classify_debug_sites.csv`, the name map). The merged owners are compared
  with cut18_pin.rds field by field (O4), so no product claim is lost. None
  of this forces the comparator back into R/.
- **R1|steps_param_reference and R2|steps_foreign_resolver are
  retargeted.** Their callables are the re-test deleted by seed v2 4.3 with
  Q3, and lean_cost_steps, deleted in the name map. They go to the Q3 cases
  (CW-9) and a new foreign-resolver case (CW-13).
- **Capacity and committed-prefix workloads compare unchanged, but need
  seams.** There are 19 capacity and 29 prefix workloads, 10 of them both.
  They read `lean_entry$capacity` and `hooks$committed`, which retire. The
  records stay valid only if the installed candidate gets equivalent
  observation points (CW-1, CW-2). See Q1.
- **Worker channel faults are retargeted to the rehosted worker
  observation** (CW-6), keeping their channel detector (N2). The faults
  covering the backstop rerun and its RNG restore retire. Their surviving
  RNG claim is named in `population.md`: test-rng-isolation.R, test-rng.R
  and the backstop workloads' RNG tables.
- **The store, sink, hold, bound and rollback faults are retargeted** to
  runner-side detectors on the installed package (CW-3 to CW-5). The
  rollback claim keeps CW-5.
- **The planner faults are retargeted**, because plan.R's old P3 seat
  goes. fill_price_ulp and hold_target_changed go to existing gate
  variants; reason_levels_swapped goes to CW-12.

No row uses compare_under_difference. The checker supports it for
LDG-3292: a value difference beyond the global enumerated ones would need
its own row and authority.

## The checker extension

Without `--dispositions` the checker is unchanged. A rerun of the committed
full check, on the committed candidate outputs, gives a result file
byte-identical to `../ldg3282/check_full.csv` (sha256 5cefae88...b592f) and
the same printed summary as `check_full.log`. The rules with the argument
are in `population.md`. A retired output that is present fails as an extra
retirement. A surviving output that is missing fails as an unlisted
omission. Duplicated outputs, unknown ids, malformed rows and unused
compare_under_difference rows fail too. The archive is always checked in
full.

## How to rerun

```
Rscript dev/lean_core/parity/evidence/ldg3285/examined_build.R
Rscript dev/lean_core/parity/oracle_dispositions_controls.R --records=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --manifest=dev/lean_core/parity/evidence/ldg3282 --candidate=C:/Users/maxth/ledgr-wt/cut27-scratch/candidate-oracle --dispositions=dev/lean_core/parity/evidence/ldg3285/dispositions.csv --scratch=<empty scratch dir> --out=dev/lean_core/parity/evidence/ldg3285/controls.csv --baseline=dev/lean_core/parity/evidence/ldg3282/check_full.csv
```

On the switched package (LDG-3292), use:
`oracle_check.R --records=... --manifest=... --candidate=<candidate> --out=<csv> --accepted=<frozen acceptances> --dispositions=dev/lean_core/parity/evidence/ldg3285/dispositions.csv`

## Control results

The run was against the read-only records and the committed Cut 27
candidate outputs. All changes were made on scratch copies. Result:
CONTROLS PASS, 15 of 15 (`controls.csv`, `controls.log`). The stray
`[1] TRUE` in the log is a printed `file.copy` value.

| Scenario | Expected and observed |
| --- | --- |
| baseline (no `--dispositions`) | PASS; result file and summary byte-identical to `../ldg3282/check_full.*` |
| correct (retired outputs removed) | PASS: IDENTICAL 3,827 (3,553 gate tables and 274 cut18 outcomes), RETIRED 18, DISPOSITION 56 |
| full_candidate (retired outputs present) | FAIL, extra retirement (18 rows) |
| extra_retirement (a retirement for a present output) | FAIL |
| unlisted_omission (a workload) and unlisted_omission_case (a case) | FAIL |
| unused_disposition (compare_under_difference, identical output) | FAIL |
| used_difference (the same row, the table changed and accepted) | PASS, ACCEPTED 1 |
| unknown_id, unknown_fault, duplicate, bad_class, retarget_no_witness | FAIL, each with its message |
| duplicate_output (a case twice in a candidate file) | FAIL |
| unknown_output (a candidate file for no recorded workload) | FAIL |

## Questions for the maintainer

- **Q1 (capacity and prefix seams).** 19 workloads lower the fill-event
  limit through a harness seam. 29 observe the committed prefix through
  `hooks$committed`. The LDG-3284 design item does not list either seam.
  Either the seam seed adds them (CW-1, CW-2), or these records are
  retargeted to new production witnesses. Until one is chosen, they cannot
  be compared on the switched package. The same question applies to the
  in-pulse window needed by the store, sink and hold detectors (CW-3) and
  to the batch-bound seam (CW-4).
- **Q2 (in-pulse window).** Without hooks, what marks "while pulses run"
  for CW-3? Options: a seam from LDG-3284, or a window inferred on the
  runner side from the first and last strategy calls.
- **Q3 (DBG cases).** They retire here. The alternative is to keep a copy
  of lean_debug_same in parity tooling only and compare the DBG cases
  unchanged against it. The name map leaves this open.
- **Q4 (R1|steps_unsupported_type).** It records lean_risk_steps' decline
  for an unknown step type. lean_risk_steps merges into
  ledgr_apply_risk_plan. If the merged owner keeps no callable step
  compiler, this case also needs a retarget. It stays compare_unchanged
  here.
- **Q5 (restored coverage refusals).** compiled_selector_refused and
  walk_forward_refused are retargeted to an O1 differ detector, which
  assumes the refusal census keeps lean_not_covered as a product refusal.
  If the census deletes it as unreachable, they retire.

## Proof-check dispositions (Cut 28, LDG-3292 item 6)

`check_dispositions.csv` (same columns) retires three harness proof checks whose mechanism the switch deleted; `oracle_check.R` does not read it, because they are checks on preparation and dispatch internals, not recorded oracle outputs. Approved by the maintainer on 2026-11-28 (Cut 28 `amendment_ws49c` (B) and (C)).
