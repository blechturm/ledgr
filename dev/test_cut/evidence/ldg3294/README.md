# LDG-3294 records: scope inventory, counts and fault run 1

Cut 29, workstream 50. Everything here was measured on the release head
`126e4196`, installed from a `git archive` of that commit into
`C:/Users/maxth/ledgr-wt/cut29-lib` (`R CMD INSTALL`, R 4.6.1, `ledgr.rdb`
md5 `94f96564af693974ad17e4cb73803ebd`). Nothing under `R/`, `src/` or
`tests/` was changed. The tools are in `dev/test_cut/` and are not wired into
CI.

## Files

| File | What it holds |
| --- | --- |
| `inventory.csv` | one row per block (1,369): file, line, title, block id, profile, lines, registered claims, topic, how many scope functions it entered, envelope calls, worker starts, snapshot calls, the non-exported scope functions it names (`direct_fns`), class, local seconds |
| `helpers.csv` | every helper definition in `tests/testthat/helper-*.R`, with its lines and whether a fold-core block names it |
| `counts.csv` | the frozen baselines of decision 11 |
| `suite_totals.csv` | files, blocks and expectations of the complete suite, and the fast lane's blocks and assertions |
| `trace_blocks.csv`, `trace_hits.csv.gz` | the traced suite run: per block its status and time; per block and scope function the number of calls |
| `faults.csv`, `sites.csv` | the fault set and its text sites on `126e4196` |
| `selection.csv` | run 1's selection: per fault and condition, the test files it ran |
| `fault_outcomes.csv` | run 1, one row per fault run |
| `failing_blocks.csv` | run 1, every failing block of every fault run, with its class and message |
| `block_by_fault.csv` | run 1, per detecting block the faults it detects |
| `clean_runs.csv` | run 1's clean reference runs |
| `file_times.csv` | per file: local fast-lane and complete-suite seconds and blocks |
| `fast_population.csv` | every fast-lane block with its local seconds, largest first |
| `full_ranking.csv` | every block with its local complete-suite seconds, largest first |
| `local_times.csv` | the two local elapsed times and their host conditions |
| `snapshot_census.csv`, `snapshot_census.txt` | the snapshot census and its exact commands |
| `trace2_blocks.csv`, `trace2_hits.csv.gz` | the corrected traced run (tracers re-armed; see "Supplemental run") |
| `inventory_trace_corrected.csv` | the inventory rows whose trace columns the corrected run changes |
| `run1_combined/` | run 1 joined with its supplemental run: the outcome, failing-block, block-by-fault and clean-run tables, and both selections; the records LDG-3295 and run 2 use |

## How each record was made

All R ran from a neutral working directory under
`C:/Users/maxth/ledgr-wt/cut29-scratch/`, against the installed build, one
literal `Rscript` per step.

1. `faults.R --repo=<worktree> --commit=126e4196 --out=faults`: the fault set
   and sites (below).
2. `LEDGR_INTERNAL_DEBUG=0 trace.R --lib=cut29-lib --tests=<tests/testthat> --out=trace`:
   one traced run of the whole suite. 409 functions traced: every top-level
   function of the 26 scope files in `scope_files.csv`, plus the two snapshot
   builders and the worker start.
3. `inventory.R --lib=cut29-lib --repo=<worktree> --trace=trace --timing=<suite_d0 record> --out=inventory`:
   the inventory, helpers and counts. The timing column comes from
   `dev/spikes/cut29_probe/out/suite_d0_48a68e7c_tree.csv`, the full suite at
   debug off on the `48a68e7c` build, whose `R/` equals `126e4196` up to
   layout.
4. `plan_runs.R --trace=trace --faults=faults --runs=run1 ...`: the selection
   and `jobs.txt`, one fresh process per fault and condition, and one clean
   run per condition.
5. `run1_driver.sh`: the 132 jobs, 8 at a time, then `summary.R`. Run 1
   started 2026-11-29 21:35:32 and ended 2026-11-30 05:11:38 (+01:00).
6. `local_times.R --what=fast` and `--what=full`, through
   `dev/bench/v0_2_3_lean_tuning_profile/pcore.ps1` under the High
   performance plan (P-core affinity 0xFFFF): the local before-times.
7. `records.R --repo=<worktree> --trace=trace --times=times --out=<this folder>`:
   the census, times, populations and totals.

The inventory, counts, fault set, sites and selection were all written before
run 1 started: inventory files at 21:35:03, `faults.csv` and `sites.csv` at
21:14:19, `selection.csv` and `jobs.txt` at 21:35:15. The acceptance asks for
the inventory to be committed before run 1. It was not; it is committed here,
after run 1, with no change. The md5 sums at commit time are those of the
files as written then: `inventory.csv` `6cd5f6a12c091b6623abd4ab27f83592`,
`counts.csv` `74f083e04d17d1d237675e3155ef7ae0`, `helpers.csv`
`2aa96551deed7d3e2598d307d84883a2`, `faults.csv`
`e240d610e5acc3cc448400c40ca6c436`, `sites.csv`
`1d6395934b85cf7ecd7edd586c4a17e1`, `selection.csv`
`8e7383b02514db82f483259014d3a5aa`. The modification times are the only
evidence that they predate the run.

## The fold-core scope and the inventory

`scope_files.csv` lists the 26 `R/` files of the contract scope, each with its
stage: entry, preparation, E/P1-P5, carrier, accounting replay, publication
and finalisation. A block is:

- `fold_core` when it names a non-exported function of those files (a direct
  module or pre-entry refusal test), or sits in a fold-core topic file
  (`file_topics.csv`) and entered a scope function;
- `fold_reaching` when it entered a scope function but its subject is
  elsewhere (a possible detector, outside the fold baseline);
- `other` otherwise.

Result: 542 `fold_core`, 414 `fold_reaching`, 413 `other`. A mixed file's
unrelated blocks are the rows of that file whose class is not `fold_core`.
The traced envelope-entry list is a cross-check, not the definition: 199
`fold_core` blocks enter the fold envelope and 343 do not; 125
`fold_reaching` blocks enter it. Worker processes run untraced; a block
that starts workers shows `worker_starts > 0`.

Under `trace()`, 39 blocks fail and 3 skip. This is expected: `trace()`
rewrites the bodies of the traced functions, and those blocks inspect
function bodies or compare closures. Their trace rows are still recorded.
The untraced clean runs of run 1 pass.

`inventory.csv`'s `snapshot_builds` sums calls of `ledgr_snapshot_from_df`
and `ledgr_snapshot_seal`. `from_df` calls `seal`, so a `from_df` build counts
twice there. The census below counts the two separately.

## Counts (decision 11)

Counting rule: physical lines, every line of the file (`wc -l` convention).

| Measure | Value |
| --- | --- |
| test R files (`tests/**/*.R`) | 92,357 |
| test metadata (`tests/*.yml`) | 5,062 |
| test-runner tools | 493 |
| maintained test source | 97,912 |
| `R/` | 66,661 |
| fixture data, bytes (non-R files under `tests/testthat/fixtures`) | 400,307 |
| test files with blocks | 236 |
| blocks | 1,369 |
| expectations (complete suite) | 24,699 |
| `fold_core` blocks / their lines | 542 / 35,715 |
| helper lines named by `fold_core` blocks (each helper once) | 2,176 |
| old fold layer (blocks + helpers) | 37,891 |

`dev/test_cut/` is reported apart (decision 2); see "Tool lines" below.

## The fault set

`faults.csv` has 130 rows for 129 faults. `fill_price_ulp` is registered in
both `loop_parity.R` and `plan_parity.R`; it is one fault, run once per
condition, with both registries kept in its row.

- 117 product faults: O6's CAUGHT product faults, item 6's registered
  product faults (translated from AST edits to text sites) and the four O8
  faults of `sites_o8.csv`.
- 1 value fault, `reason_levels_swapped`: it swaps two levels of
  `.ledgr_plan_reason_levels` and has no reach marker.
- 1 alias, `hold_target_changed`: O6 retargeted it to `hold_position` and
  `implicit_row_old_rule`, which are both in the set; it is not run
  separately.
- 4 controls: `control_unrelated`, `control_unreached`,
  `control_simple_unrelated_error` and `control_wrong_store_path`.
- 6 worker-channel controls (CW-6 of `oracle_workers_controls.R`). Their
  detector is the harness's worker channel, not a suite block, so they are
  listed and not run here.

All 132 sites anchor on `126e4196` (`sites.csv` status `ok`). Two O6 sites
moved with the formatting-lint repair and were re-anchored by hand:
`moves_lost_at_growth` and `record_lost_at_growth`.

Each fault runs in one fresh R process, under its registered debug setting
and publication bound(s). Before binding, the edit's target definition must
equal the installed binding. Edits inside the envelope recompile it.

## Run 1

Clean runs: five clean jobs reported no failing blocks (`clean_runs.csv`:
d0 b1, d0 b8, d0 b65536, d1 b1, d1 b65536); the three non-default-bound
references did not install their requested bound and do not yet qualify
those conditions (close review round 1, finding 2; see "Close review
corrections" below).

A block of a fault run is:

- `detected` when it passes clean, the fault's marker ran in the block or in
  its file's setup, and it fails by assertion or with the fault's
  registered signal;
- `wrong_signal` when it is reached and fails only with other errors;
- `unrelated` when it fails without reaching the fault, or fails clean too;
- `harness` when the run failed to install or aborted. No run did.

| Kind | Detected | Missed (reached, no detection) | Unreached |
| --- | --- | --- | --- |
| product, by fault | 79 | 35 | 3 |
| product, by run (122 product runs; 127 total fault runs) | 83 | 36 | 3 |
| value | 1 | 0 | 0 |
| controls | 3 | 0 | 1 |

523 blocks detect at least one fault. 23 faults (22 product and one control)
are detected by exactly one unique block.

Controls:

- `control_unreached` is unreached, as it should be.
- `control_unrelated` (21 blocks) and `control_simple_unrelated_error` (16
  blocks) raise an unrelated error inside the fold, and are classed
  `detected`. A sweep turns the error into a FAILED candidate, so the
  block's status assertion fails; 7 of the 37 messages even carry the
  control's own text. The rule that an assertion failure counts therefore
  over-credits these 32 blocks for faults that raise errors.
  `summary.R` now marks them `error_sensitive` in `failing_blocks.csv` and
  `block_by_fault.csv`. It also flags `weak_only` in `fault_outcomes.csv`: a
  fault whose every detection is by such a block without a signal match.
  Six product faults are `weak_only`. Read one by one, each detection is
  the fault's own symptom:
  - `store_execute`, `store_bind`, `store_query`, `store_append`: a leaked
    store connection;
  - `live_positions`: a diagnostics value difference;
  - `last_row_refusal`: a refusal-class difference.
  So no outcome changes. Run 2 must re-detect these with the same symptom.
- `control_wrong_store_path` opens a scratch store inside the fold. Item 6
  recorded it MISSED by output comparison and caught by the store-call
  detector. Here `test-connection-lifecycle.R`'s live-connection check
  detects it.

### Supplemental run: the tracer fault (2026-11-30)

The LDG-3295 Claude reviewer found that `test-strategy-sizing-evidence.R`
was never selected for `sizing_intent_dropped`. The cause was in `trace.R`:
`helper-rng-isolation.R:479` calls `trace()` and `untrace()` on
`ledgr_fold_envelope` and other sites, and `untrace()` also removed the
traced run's own tracer. From `test-rng.R` on (alphabetically), no file
recorded an envelope call: 44 of the 136 files that fold. The fault runs
themselves were unaffected (the mutated binding survives the helper's
`untrace()`), but plan_runs.R selects envelope-hosted faults by envelope
entry, so those files were never run against them.

`trace.R` now re-arms any lost tracer at every file and block start (6
re-arms in the corrected run). The corrected trace (`trace2_blocks.csv`,
`trace2_hits.csv.gz`) gains 649 block-function pairs and loses none: all
136 folding files enter the envelope. No block changes class and no
frozen count changes; the corrected cross-check columns are in
`inventory_trace_corrected.csv` (457 rows), beside the frozen inventory.
As observed hits: 275 `fold_core` blocks enter the envelope and 267 show no
entry; 246 `fold_reaching` blocks enter it. These are observed-hit counts,
not a complete entry partition: a block that installs its own tracer on a
traced function replaces this run's tracer for the rest of that block
(`test-rng-isolation.R:869` runs folds inside `ledgr_rng_with_tracer()` and
records no envelope call).

`plan_runs.R --minus=<run 1 selection>` then planned only the files each
fault and condition adds (59 fault runs and 5 clean runs, 49 files each;
`run1_combined/selection_added.csv`), run by `run1b_driver.sh` on
2026-11-30 06:46 to 08:27. `combine.R` joined both runs per fault and
condition, and `summary.R` classified the result (`run1_combined/`). The
first-pass records above stay as they were.

Combined result: all five clean conditions pass (1,335, 1,385, 970, 970
and 1,376 block rows). Product faults, by fault: 83 detected, 31 missed, 3
unreached. Newly detected: `hold_in_loop`, `sizing_intent_dropped`,
`terminal_stop_counts_pulse` and `valuation_stop_counts_pulse`. 542 blocks
detect a fault (61 error-sensitive); 21 faults are detected by exactly one
block. Of the three new `weak_only` faults,
`terminal_stop_counts_pulse` and `valuation_stop_counts_pulse` are detected
by a value assertion in `test-ws4a-carrier.R` (a processed count of 1
against 0), which is their own symptom. hold_in_loop fails the D2 test's
injected-corruption control: its violation list has length zero. This does
not establish an empty staging record; its phase-ownership detection
remains unqualified. `live_positions` is no longer `weak_only`. LDG-3295
and run 2 use `run1_combined/`.

### Close review corrections (WS50 close review round 1, 2026-11-30)

The Type 1 close review (`ws50_close_review_round1.md` in the packet)
returned CHANGES_REQUIRED with twelve findings. Corrections:

- **Bounded clean references (finding 2).**
  - `fault_run.R` now installs the condition for clean runs too. Before,
    the d0 b1, d0 b8 and d1 b1 clean runs never installed their bound.
  - Rerun with the bound installed, they fail on five blocks that assume
    the default bound. These are listed with reasons in
    `../../clean_exclusions.csv`, one row per block and named bound (5 at
    bound 1, 2 at bound 8). The clean gate `check_clean.R` passes them and
    nothing else; it never excuses a default-bound failure.
  - The planner writes the clean jobs and the fault jobs as separate lists.
    `run_driver.sh` runs the clean jobs and stops unless `check_clean.R`
    accepts them; only then does it run the fault jobs, then the summary.
    For a supplemental plan it takes the earlier runs dir, joins the two
    with `combine.R`, and summarises the joined folder (re-review 2, B1).
    `run1_driver.sh` and `run1b_driver.sh` are marked historical: the
    record of what ran, not the current procedure.
- **Setup reach (finding 3).** `fault_run.R` keeps a file's setup reach for
  every later block. `summary.R` rebuilds it for the earlier records as a
  running OR within each run and file.
- **Fail-closed tools (findings 4 and 5).**
  - `summary.R` credits nothing from a run that aborted, failed to install,
    lacks an expected block or has fewer block rows than its metadata.
  - `summary.R` refuses a clean reference that did not run ok, is shorter
    than its metadata, or lacks a file its condition's faults select.
  - `combine.R` refuses a missing metadata or raw record, and a raw record
    whose row count differs from its metadata.
  - Condition identity (re-review 2, B2): every metadata row must carry
    the fault, debug and bound of the record it is filed as, and its raw
    rows must be that fault's. `combine.R` refuses a mismatched portion;
    `summary.R` refuses a mismatched clean reference and gives a
    mismatched fault run no credit (harness).
  - `dispose.R` and `claims_disposition.R` refuse, writing nothing, a lost
    last detector, a dangling or cyclic merge, or an undecided or unknown
    decision.
  - `negative_cases.R` demonstrates each refusal, the bound-specific
    exclusions, setup reach in a second block, a valid two-portion
    combination and the driver on a supplemental plan
    (`negative_cases.csv`: 22 cases, all pass).
  - Rerun through the stricter `combine.R` and `summary.R` (as of
    re-review 2), run 1 and its supplemental run, with the bounded clean
    references, reproduce `run1_corrected/` byte for byte (all four
    summary tables, checked with `cmp`).
- **The corrected run 1** (`run1_corrected/`) is the combined run with the
  three bounded clean references (`bounded_clean_*`). Product faults, by
  fault: 80 detected, 34 missed, 3 unreached.
  - `expand_extra`, `expand_whole` (d0 b1) and `hold_in_loop` (d0 b8)
    become missed: their only detections were by blocks that fail clean
    at that bound.
  - 25 faults are detected by exactly one distinct block.
  - The accepted disposition passes `dispose.R`'s checks against it: no
    fault loses its last detector. One accepted keep loses its basis:
    `test-ws4a-carrier.R:3648` (the D2 block) was kept only as
    `hold_in_loop`'s sole detector; both reviewers would delete it.
  - LDG-3296 to LDG-3298 and run 2 use `run1_corrected/`;
    `run1_combined/` stays as recorded.
- **Census (findings 6 and 7).** `inventory.R` now takes internal scope names
  from every definition in the scope files, counts helpers transitively and
  includes `tools/check-heavy-protocol.R` and `tools/check-coverage.R`. The
  frozen records stay; the corrected ones sit beside them:
  - `counts_corrected.csv`: maintained test source 98,037; `fold_core`
    blocks 544; old fold layer 39,004, with helpers 3,251;
  - `inventory_census_corrected.csv`: 28 rows, of which 2 change class, both
    from other to `fold_core`;
  - `helpers_corrected.csv`;
  - `selection_gap.csv`: 34 `fold_core` rows in 19 files that enter no
    fault's host function and were in no fault selection.
- **Registered conditions (finding 1).** Settled by the maintainer's
  disposition of 2026-11-30, recorded in LDG-3294's evidence; no
  supplemental run.
- **Records and text (findings 8, 9, 10, 11, 12).**
  - `hold_in_loop`'s credit is unqualified, and is now missed.
  - LCL-0065 names its carrier.
  - The detecting pin cases are appended to `suite_disposition_29.md`.
  - `dispose.R`'s header holds the exact recipe that reproduces the accepted
    table: `--corrected` overlays the corrected trace columns.
  - The first-pass counts above are corrected.

Missed and unreached faults are findings about the current suite. O6 caught
each of them on its own parity workloads (`s4_*`, `witness_*`, `s3_*` in
`o6/faults.csv`), by exact comparison with the pin. No suite block makes
that comparison on those shapes. The three unreached faults
(`capture_lost_at_growth`, `moves_lost_at_growth`, `record_lost_at_growth`)
need buffer growth, which no suite workload causes. The rebuild's reference
layer is where these belong; LDG-3295's reviewers say where.

## Times

Local before-times on the installed release head, debug off, High
performance plan, P-core affinity (`local_times.csv`):

- ordinary fast lane: 278.8 s, 647 blocks, none failing;
- complete suite: 1,559.4 s, 1,369 blocks, none failing.

The registered local reference for the fast lane (`tests/test-gates.yml`,
workstream 19) is about 79.5 s.

Another R process (a research dashboard server, idle) was running on the
host during both. Hosted: the ordinary fast lane on GitHub run 46294229844
at `48a68e7c` took 417.3 s for 647 blocks, against the 112 s bound
(`dev/spikes/cut29_probe/out/ci_fast_run1_summary_46294229844.csv`). Local
and hosted clocks are not interchangeable.

`fast_population.csv` is the fast lane alone, measured by its own run;
`full_ranking.csv` ranks the complete suite. In the fast lane, 45 blocks
take more than 2 s each: 142.4 s of the 275.4 s spent inside blocks. Five
files carry 124.7 s:

| File | Fast-lane seconds |
| --- | --- |
| `test-pulse-seed-v2.R` | 37.5 |
| `test-pit-consistency.R` | 33.2 |
| `test-rng-isolation.R` | 27.8 |
| `test-fold-probe-helper.R` | 14.5 |
| `test-position-facts-context.R` | 11.7 |

## Snapshot census

- Textual mentions of the snapshot builders: 564, in 154 files.
- Call sites: 535, in 150 files (452 `from_df`, 27 `seal`).
- Observed in the traced run, setup included: 952 `from_df` calls and 964
  seal calls, in 175 files.

The exact commands are in `snapshot_census.txt`. No
suite-time saving is inferred by multiplying these counts by a per-build
cost.

## Tool lines

Physical lines on this commit, reported apart from the cut's budgets
(decision 2):

| Part | Files | Lines |
| --- | --- | --- |
| runner | `fault_run.R`, `plan_runs.R`, `run1_driver.sh`, `run1b_driver.sh`, `combine.R` | see below |
| site re-anchoring | `faults.R` | |
| inventory and trace | `trace.R`, `inventory.R`, `scope_files.csv`, `file_topics.csv` | |
| summary and records | `summary.R`, `records.R` | |
| local times | `local_times.R`, `times_driver.sh` | |
| review brief and disposition draft | `review_brief.md`, `dispose.R` | |

At the first commit (c5472752) these were 1,130 lines. The current count
is `wc -l` over the files of `dev/test_cut/` (not this folder) and is
reported with the workstream's close.

The records in this folder are data and are not counted.
