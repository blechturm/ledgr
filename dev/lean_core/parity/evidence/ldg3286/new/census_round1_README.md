# LDG-3286 correction round 2: the census completeness gaps

The supplement review (`C:/Users/maxth/ledgr-wt/supp-review-out/supplement_review.md`,
"Parsing test blocks and helper bodies") found that the census is not a
completeness proof. It missed plan=change as a subject family, it found some
subjects only when they were called, and it ignored top-level scan constants.
This round closes those three gaps. Nothing in R/, tests/, `supplement.R`,
`inventory.csv` or the existing CSV files changed.

## Files

| File | What it is |
| --- | --- |
| `census_round1.R` | The scan. Writes `census_round1.csv` (one row per unit with a hit) and `census_round1_pairs.csv` (one row per unit, subject and spelling). |
| `build_round2.R` | The decisions. Writes `census_round1_dispositions.csv` (the columns of `census_dispositions.csv`; decision is `no_change`, `covered` or `new_row`) and `new_rows_round2.csv` (the columns of `new_rows.csv`). |
| `probes_round2/` | `census_controls.R`, `ltb0015_probe.R` and `ws4a_rows_probe.R`, each with its `.txt` output. Each asserts its outcomes and exits non-zero on failure. They use the installed pin `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`, or only parse sources. |

```
Rscript dev/lean_core/parity/evidence/ldg3286/new/census_round1.R --tree=<repo> --evidence=<repo>/dev/lean_core/parity/evidence --out=<repo>/dev/lean_core/parity/evidence/ldg3286/new
Rscript dev/lean_core/parity/evidence/ldg3286/new/build_round2.R <repo>/dev/lean_core/parity/evidence/ldg3286
Rscript dev/lean_core/parity/evidence/ldg3286/new/probes_round2/census_controls.R <repo>
```

## Method

- **Subjects.** Every function whose LDG-3285 plan is not `unchanged`. This
  adds the 30 `change` functions as a family. census3286.R already matched
  the other plans by name, and five change functions by literal pattern.
  `delete`, `merged_into` and `keep_inert` are scanned too, because the new
  unit kinds below need them. The 29 R/ files the switch edits are subjects
  as file-name strings (`by_file_package.csv`).
- **Spellings,** from parse tokens:
  - a call, `f(` or `ledgr:::f(`;
  - a value, `ledgr:::f`, `ledgr::f`, a bare symbol or `x$f`;
  - an argument name, for example in `local_mocked_bindings(f = ...)`;
  - a name inside a string, tagged by its enclosing call: `get()`,
    `getFromNamespace()`, a mock, or another call such as a scan constant's
    `c()`.

  Each hit records its enclosing call, so `body()`, `deparse()`, `formals()`
  and `ledgr_test_body_occurrences()` scans are visible. Comments are not
  hits.
- **Units:** test blocks, top-level helpers, top-level non-function
  assignments (constants) and other top-level code. tests/testthat,
  tests/testthat/fixtures and tests/*.R are scanned: 2,079 units.
- **Inheritance.** A unit inherits every subject of a helper or constant it
  names, whether by call, as a value or in a string, up to a fixed point.
  Direct and inherited hits are kept apart.
- **"Already reached".** For each (unit, subject) pair the scan records
  whether census3286.R's own patterns reached it. If they did not, it checks
  whether an inventory row names the subject: the unit's own row, or for a
  helper or constant, the rows of the blocks that use it. It also checks the
  unit's census disposition. Pairs that none of these cover are "new".
- **Triage of new pairs** (`triage` column):
  - `rc_family_in_census`: 19 change functions change only by losing
    retired controls (switch_list.csv: "a function that carries a retired
    control"). If the unit names a retired control, census.csv already
    holds it under retired_control, and that decision covers the change.
  - `rc_rule_plain_use`: the unit uses the function plainly: neither it nor
    its helpers name a retired control, and the unit's own text scans or mocks
    no body, pins no hash literal and makes no print or column-shape assertion
    on an experiment, run info, run list or comparison. No change (rule RC in
    the dispositions).

    Limits (supplement re-review 1, N3): only the retired-control flag
    propagates through helpers. The shape, hash and scan/mock flags read the
    unit's own text, and helpers are not checked for shape or hash. A helper
    that asserts an exact print shape is therefore not routed to reading. A
    wrong no_change of that kind fails loudly in LDG-3291's suite runs; it
    cannot pass silently, because the oracle still asserts the old shape.
    The rule is a triage, not a completeness proof. The review found no wrong
    decision in its samples.

    `ledgr_output_handler` also changes under LR-15 (the write validator runs
    in debug only). Its 18 rule units were re-read for an expected validation
    refusal on a handler write, and none has one. The single expect_error
    among them is a sweep summary's own refusal on unsorted events, so their
    decisions stand. Its plan authority now names LR-15 (ldg3285
    switch_list.csv).
  - `read`: everything else. Each of these units was read with its subject's
    code (R/, and dev/lean_core where the subject moves) and decided by hand
    in `build_round2.R`.

## Counts

| | Units |
| --- | ---: |
| scanned | 2,079 |
| with a subject hit | 864 |
| every pair reached by census3286.R | 120 |
| every new pair covered by a row or disposition | 33 |
| with a new pair | 711 (639 blocks, 13 constants, 59 helpers) |
| of which neither census.csv nor gap_census.csv listed the unit | 480 |

New pairs: 889. 847 of them are change-family pairs, 654 of those with
`ledgr_experiment`. The rest: 27 deleted, 4 replaced, 1 merge owner, 3 kept
inert and 7 source-file pairs, almost all from the WS4a scan constants.

Decisions on the 711 units:

| Decision | Units | How |
| --- | ---: | --- |
| no_change, rule RC | 451 | `rc_rule_plain_use`: 405 blocks, 46 helpers |
| no_change or covered, retired control already in census | 123 | `rc_family_in_census` |
| covered by an existing row, read | 41 | `read` |
| no_change, read | 90 | `read` |
| new_row | 6 | R231 to R233 |

## The three named blocks

- **LTB-0015** (test-execution-spec.R:936): no change. Both mocked functions
  stay on the run and sweep paths. `ledgr_execution_spec` is change (A H6,
  A H8). `ledgr_execute_fold` is unchanged: it is the wrapper whose
  `ledgr_fold_envelope` binding the lean envelope replaces. Their callers
  `ledgr_run_fold_impl` and `ledgr_sweep_candidate_execution` keep their
  bodies apart from retired controls, and the LDG-3285 baseline marks all
  four reached in production after the switch. The mocks pass through, so
  the dropped fields do not matter. A mock that fired zero times would fail
  the block, not pass it. Probe `ltb0015_probe.txt`: 2 and 2 on the pin; an
  off-path control counts 0.
- **LTB-0021** (test-accounting-core-consolidation.R:157): no change. Both
  sides of chunked == whole call the changed `ledgr_accounting_fills_from_replay`,
  so the fee split changes them alike. With fee = 0 the block does not
  witness the split; R227 does.
- **LTB-0485** (test-setwise-scale-repairs.R:107): no change. The retired-control
  edit of `ledgr_run_store_fetch` removes only the execution_mode lines; the
  one `ledgr_run_store_equity_stats` call stays, so the count stays 1 and a
  second call would still fail it.

## The scan constants

All 21 constants with hits are in test-ws4a-carrier.R. This round checked
each one separately; R131, R135, R150 and R215 are not taken as proof:
- covered by the rows of the blocks that read them: R131 (D3), R151 (D8),
  R158 and R159 (D1 publication, D3 3167), R160 (D6), R171 (D10) and
  R215/R131/R135 (`ws4a_kernel_names`);
- two need rows: `ws4a_d11_sources` (R232) and `ws4a_d2_examined` (R233).

## New rows (`new_rows_round2.csv`)

- **R231** (b), WS4a D9: the publication list-staging scan gains the
  terminal transfer, `ledgr_facts_emit` and the `loop_publish` closure, as
  R158 does for D1. Unchanged, D9 stays true but no longer reaches
  publication. On the candidate the scan finds 8 batch-level hits that need
  approved exceptions, and it catches the injected per-fill list. Cut 28 gate.
- **R232** (b), WS4a D11 and `ws4a_d11_sources`: the three
  `ledgr_carrier_settlement_install` sources are re-derived on the switched
  function, where LR-18 (F4) moves the shape check to debug. R133 calls
  these entries unchanged, but it was written before F4. An injection into
  the changed function is added as a witness. Demonstrated on today's R/:
  a debug wrap keeps the sources, dropping the `as.numeric()` coercion
  breaks the exactness check, and the witness is caught. The switched
  entries are a Cut 28 gate.
- **R233** (b), WS4a D2 and `ws4a_d2_examined`: the static scan keeps its
  three kept members (`ledgr_output_handler`, `ledgr_output_sink_memory` and
  `ledgr_columnar_diagnostic_writer`, the last changed by B H5) beside
  R170's lean retarget, and adds an injection into the writer. Demonstrated
  on today's R/. The switched writer body is a Cut 28 gate.

## Implementer checks (not maintainer questions)

The Cut 28 edits must leave the following, or the named block fails loudly:
- the staging statements in `ledgr_output_handler` (LTB-0188);
- the one `ledgr_compile_strategy_schedule` call in `ledgr_run_fold_impl`
  and in `ledgr_sweep_candidate_execution` (LTB-0504, LTB-0508);
- the `rm(payload)`/gc statement in `ledgr_sweep_impl` (LTB-0393);
- the equity-stats call in `ledgr_run_store_fetch` (LTB-0485).

LTB-0131 counts store connections across `ledgr_run`. It names no changed
function, but A H4's preparation could change the count. The debug-on and
debug-off suite runs (LDG-3291) check it.

## Questions for the maintainer

1. **R231:** extend D9 to the terminal transfer and approve its 8
   batch-level exceptions (or ask for code changes)? The alternative keeps
   D9 on its five functions and records that its claim no longer covers
   publication.
2. **R233:** confirm that R170's retarget keeps D2's three kept members.
