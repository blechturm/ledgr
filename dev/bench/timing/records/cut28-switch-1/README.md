# cut28-switch-1: the switch's timing and subtraction records

LDG-3292 item 9 (amendment_ws49e (3), amendment_ws49f (2), amendment_ws49g).
Records, not a gate (macro plan rule 16); WS14 input.

**The answer.** The switched candidate is 1.4 to 7.9 times faster than the
pin on every shape, and 2.8 to 5.7 times faster than v0.2.2 on the four
crossover shapes. Against the lean core it was meant to equal, it lands close:
- on the long narrow crossover shapes (10x7200, 20x23400) it is 2 to 4
  percent slower than lean, and on facts_10x7200 1 to 2 percent slower (the
  per-pulse additions of the switch cost audit fit this);
- on the wide shapes (500x1260, 1166x252) and slice 2 it is 1 to 14 percent
  faster.

Every record is valid (check.R PASS), and every arm returned the same work
string in every cell. The dense peer lane does not run on the current tree
(see below).

Timings are of the switched candidate `aeeb87d7`. The hot-path scan is of the
final `R/` at `199e0751` (contains the close-review C1 fix `b2949cae`, which
changes `ctx$hold()`'s fast-path placement and no work).

## Medians and ratios

Eight alternating fresh-process pairs per cell, High performance plan
(`8c5e7fda-...`, recorded per slot), affinity 0xFFFF set in the launching
PowerShell. The window ran 2026-11-29 07:29:53Z to 10:34:42Z
(`tools/timing_driver.ps1`). Seconds; ratio = switched / other arm (below 1 means
the switched arm is faster). The switched arm's median is taken from the same
record as the arm it is compared with.

| shape | clock | v0.2.2 | switched | sw/v0.2.2 | pin | switched | sw/pin | lean | switched | sw/lean |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 10x7200 | run | 9.590 | 3.476 | 0.362 | 21.214 | 3.462 | 0.163 | 3.315 | 3.459 | 1.044 |
| 10x7200 | fold | 8.195 | 2.580 | 0.315 | 20.335 | 2.604 | 0.128 | 2.519 | 2.578 | 1.023 |
| 20x23400 | run | 38.822 | 11.153 | 0.287 | 76.940 | 11.102 | 0.144 | 10.662 | 11.100 | 1.041 |
| 20x23400 | fold | 34.160 | 9.723 | 0.285 | 75.808 | 9.613 | 0.127 | 9.203 | 9.610 | 1.044 |
| 500x1260 | run | 17.961 | 3.690 | 0.205 | 8.352 | 3.689 | 0.442 | 3.721 | 3.693 | 0.993 |
| 500x1260 | fold | 13.114 | 2.286 | 0.174 | 6.884 | 2.313 | 0.336 | 2.452 | 2.370 | 0.966 |
| 1166x252 | run | 9.178 | 2.569 | 0.280 | 3.712 | 2.589 | 0.698 | 2.733 | 2.555 | 0.935 |
| 1166x252 | fold | 5.750 | 1.115 | 0.194 | 2.252 | 1.091 | 0.484 | 1.239 | 1.065 | 0.859 |
| slice2_10x7200 | run | - | - | - | 28.096 | 5.471 | 0.195 | 5.534 | 5.462 | 0.987 |
| slice2_10x7200 | fold | - | - | - | 26.959 | 4.636 | 0.172 | 4.769 | 4.606 | 0.966 |
| facts_10x7200 | run | - | - | - | 20.904 | 6.764 | 0.324 | 6.545 | 6.668 | 1.019 |
| facts_10x7200 | fold | - | - | - | 20.060 | 5.792 | 0.289 | 5.672 | 5.710 | 1.007 |

- Records: `pin-switched/attempt-1` (base pin `7f65733f`), `lean-switched/attempt-1`
  (base switched, candidate `7f65733f` plus `dev/lean_core` at `0277f184`,
  run from the harness commit `99fba92a` on branch `cut28-switch-1-lean`;
  check.R's ratio there is lean / switched, inverted above),
  `v022-switched/attempt-1` (base `7539be45`, the eight crossover cells).
- v0.2.2 does not run slice2 or facts (protocol.md, work-string exceptions).
- The `1166x252` cells and the switched fold of `500x1260` last under 3 s; their
  ratios carry the larger short-cell noise (protocol.md).
- Before the window, an untimed smoke found the accepted fee split moving 2,757
  slice-2 leg fees by at most 1 ulp. The leg fee left the per-row digest
  (`8ad6641f`, before any record), and the smoke then matched in every arm.

## Dense peer cells (amendment_ws49g): not run

`dev/bench/peer_benchmark/dense/run_timing.ps1` on the switched candidate
(`dense/switched-aeeb87d7/`) stopped in its first worker (12x90, repetition
1): `ledgr_invalid_strategy_state`, "Unknown declared strategy-state field
`usable`". The lane's `timing.R` builds its experiment without
`asset_state = list(above = FALSE, usable = FALSE)`, which `dense_transition`
(`recipes.R`) reads through `ctx$state`. It also reads a `strategy_state`
table that v0.2.3 removed. So the lane is stale against declared strategy state:
- it cannot run on the switched candidate or on the pin, which both have
  declared state;
- it cannot run on v0.2.2, whose context has no `ctx$fast` or
  `ledgr_strategy_result()`.

Per the brief the recipe was not patched; the pin and v0.2.2 runs were
skipped as they would fail the same way. The lean arm has no public-API arm
here. The lane needs its own repair before it can supply these cells.

## Per-stage profile (synthetic)

Method: one fresh process per arm and shape, the cut28-switch-1 crossover
workload, `Rprof` over snapshot creation through result reading
(`tools/profile.R`), attributed by call stack (`tools/attribute.R`).
- Windows Rprof samples at the system timer (about 15.6 ms), so stage seconds
  are sample shares scaled to the profiled wall time.
- Profiling inflates the wall time (switched 500x1260 run 6.7 s profiled against
  3.7 s timed), so read the shares, not the absolute seconds.
- Store writes are samples whose innermost ledgr function is calling DBI or
  duckdb. The fold stages are the switched fold's `p1_value` ... `e_advance`
  closures plus the post-loop `loop_publish`.
- The pin and v0.2.2 folds have no such closures, so their fold is reported
  whole.

Full table: `profile/profile.csv`. Raw Rprof files are kept locally, not
committed.

Switched arm, seconds of the profiled run:

| stage | 500x1260 | 10x7200 |
| --- | ---: | ---: |
| snapshot create and seal | 3.32 | 0.48 |
| snapshot open and verify | 1.09 | 0.16 |
| features (setup and fold) | 1.45 | 0.44 |
| store writes (setup, fold, post-loop, finalisation) | 3.21 | 0.90 |
| post-loop record expansion (no store) | 0.55 | 0.28 |
| P1 | 0.05 | 0.06 |
| P2 (incl. strategy) | 0.41 | 1.07 |
| P3 | 0.28 | 0.56 |
| P4 | 0.42 | 0.90 |
| P5 | 0.09 | 0.33 |
| E and other fold | 0.03 | 0.05 |
| run setup, finalisation, other | 0.25 | 0.23 |
| result reading | 0.79 | 0.59 |

The pin and v0.2.2, whole-fold attribution:
- **Pin:** the fold is 38.5 s of a 39.4 s run on 10x7200 and 12.6 of 15.0 s
  on 500x1260. Store writes inside the fold are 2.0 s on 500x1260; features
  in setup 1.3 s.
- **v0.2.2:** the fold is 14.8 of 16.6 s on 10x7200 and 25.7 of 35.3 s on
  500x1260. v0.2.2 also spends 7.5 s in finalisation and 7.6 s in result
  reading on 500x1260, which is the per-fill replay the later cuts removed.

**Against the real-data profile** (ledgr-research `8d65a09`): that single run's
remaining 43 s is mostly snapshot verify at 10 s, store writes at 12 s, P1 at
9 s and features at 7 s, with P2-P5 plus E under 3 s.
- On the wide synthetic shape (500x1260) the split is the same in kind. Store
  writes are the largest run cost (3.2 s), then features (1.5 s); P2-P5 plus E
  is about 1.2 s, and snapshot work (create 3.3 s, verify 1.1 s) sits outside
  the run.
- P1 differs: it is near zero here (0.05 s) because the synthetic basket has no
  corporate actions or marks, while it is 9 s on real data.
- On the long narrow shape (10x7200) the split is different: the per-pulse
  stages P2-P5 dominate (2.9 s of the 4.8 s run), with store writes 0.9 s and
  features 0.4 s.

## Lines across the switch

`git diff --no-renames --numstat pre-lean-core..HEAD -- R src tests dev/lean_core`
at `33ddb8b7`, whose `R/` is `aeeb87d7`'s (full list: `lines_numstat.txt`). The
later C1 fix `b2949cae` adds 13 and removes 7 lines in `R/` (fold-loop.R,
pulse-context.R) and 66 lines of tests.

| area | files | added | removed |
| --- | ---: | ---: | ---: |
| `R/` (production) | 48 | 3,337 | 3,961 |
| `src/` | 0 | 0 | 0 |
| `tests/` | 95 | 7,311 | 5,349 |
| `dev/lean_core/` top level (lean sources deleted) | 11 | 31 | 4,292 |
| `dev/lean_core/parity/` code | 62 | 7,645 | 629 |
| `dev/lean_core/parity/evidence/` | 329 | 39,016 | 0 |

Production `R/` is 624 lines smaller. The lean sources moved into `R/` and
the old fold went. The evidence lines are mostly CSV (34,720) and logs
(3,525).

## Hot-path scan

`tools/scan_cut28.R` runs `dev/bench/v0_2_3_hot_path_scan/scan.R`'s walk on
the final `R/` without `--write`, in two passes (`scan_cut28.csv`, column
`pass`):
- **`committed_roots`:** the scan as committed. 8 of its 42 roots no longer
  exist: the old `ledgr_fold_stage_*` stages, the scheduled-skip helpers and
  `ledgr_fold_apply_stop`. So it reaches only the strategy-helper and context
  paths: 85 rows, 117 calls, against the committed `scan.csv`'s 173 rows and
  251 calls.
- **`with_fold_roots`:** adds the switched fold's per-pulse closures
  (`ledgr_fold_envelope_plain/p1_value` ... `e_advance`) as roots. 154 rows
  and 217 calls; 83 rows differ from `scan.csv`.

The rows that sit in the fold's own per-pulse closures, with their reasons:

| row | reason |
| --- | --- |
| `p2_decide` `setNames` | needed per pulse today, but overhead: switch cost audit A1/A2 (the risk-step validators run every pulse; the guard restore is routed to the product cleanup cut, amendment_ws49f (1)) |
| `p3_plan` `all.equal` | failure path: only when the exact cash comparison fails |
| `p3_plan` `canonical_json` | failure path: the affordability-stop detail |
| `p4_apply` `match` | needed only on marked runs (`clean_k` non-empty) |
| `p5_commit` `all.equal` | failure path: only when the exact cash comparison fails |

The remaining rows are reached through the statically followed edges. They are
the strategy-helper verbs (`ledgr_target_*`, `ledgr_select_*`,
`ledgr_weights`, `ledgr_signal*`), which cost only when a strategy calls them,
and refusal and formatting paths. Some are setup-time functions the static
walk reaches without their running per pulse, such as schedule compilation,
feature declaration and the history request planning. The scan is a floor of
calls, not a cost (scan.R's README). Its measured per-pulse cost is the
profile above: P2-P5 plus E are 1.2 s on 500x1260 and 2.9 s on 10x7200 under
Rprof.

## Files

- `pin-switched/`, `lean-switched/`, `v022-switched/`: harness records (check
  with `dev/bench/timing/check.R --protocol=dev/bench/timing/protocols/cut28-switch-1
  --record=<dir>/attempt-1`).
- `profile/profile.csv`, `scan_cut28.csv`, `lines_numstat.txt`.
- `dense/switched-aeeb87d7/`: the stopped dense lane attempt.
- `tools/`: the smoke, profile, attribution, scan and driver scripts as run
  (their absolute paths point at the local `C:/Users/maxth/ledgr-wt/cut28-arms/`
  working area).
