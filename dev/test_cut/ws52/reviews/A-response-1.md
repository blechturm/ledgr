# Bundle A response to review round 1 (WS52 / LDG-3297)

Paths are relative to the worktree. Mapping rows are given as `<topic>.csv:<line>` (the line in
`dev/test_cut/ws52/mapping/`, header = line 1), as in the review.

## Findings

Summary: 8 fixed (A1, A5, A9, A10, A11, A13, A14, A15; A15 in part), 7 retained (A2, A3, A4, A6, A7,
A8, A12), none disputed outright; the walk-forward lookahead part of A9 is disputed (Decision 2).

- A1 fixed. `surface_execute()` now seeds the caller with `withr::local_seed(..., .rng_kind =
  "Mersenne-Twister", .rng_normal_kind = "Inversion", .rng_sample_kind = "Rejection")`, the kinds the
  pin recorded, which also restores the caller's own kind and state on exit
  (tests/testthat/test-fold-pulse-seeds.R:38). The sweep's caller seeding does the same
  (test-fold-sweeps-and-walk-forward.R:68). Checked: with `RNGkind("L'Ecuyer-CMRG", "Box-Muller",
  "Rounding")` set before `test_file()`, all nine pulse-seed and all nine sweep blocks pass and the
  caller's kind is unchanged afterwards (ws52-out/a/fix1/kind_check.R).
- A2 retained. entry.csv:20 (old test-experiment-run.R:132), pulse-seeds.csv:3 (old
  test-pulse-seed-v2.R:275) and pulse-seeds.csv:7 (:436) are now partial retains naming the gap:
  ctx$pulse_seed is read only on pulses 2, 3, 8, 9 and 14, ctx$seed not at all, and the one-worker
  sweep's and promotion's seeds only through outputs. LCL-0600/0601 scope and the two titles now
  say "on the pulses whose intents record it" (tests/claims.yml LCL-0600/0601;
  test-fold-pulse-seeds.R:87, :93).
- A3 retained. entry.csv:21/22 (old test-experiment-run.R:163/240) and pulse-seeds.csv:4/8 (old
  test-pulse-seed-v2.R:293/494) are partial retains: the restarted run's pulse-seed vector and
  pulse-seeded sample() results are not read; LTB-0626 sees one binary draw on day 3.
- A4 retained. sweeps-and-walk-forward.csv:4 (old test-research-cycle-scale.R:151) and :12 (old
  test-sweep.R:46) are partial retains with the gaps the review names (only
  final_pulse_no_execution reached; events() erases the class, typed_events() shape, metadata
  absence, pre-flush visibility, opening before init and a nonzero fee unasserted). LCL-0621's scope
  and LTB-0621's title are narrowed to the recorded diagnostic rows
  (test-fold-sweeps-and-walk-forward.R:125).
- A5 fixed. LTB-0603 reads the stored `config_json` through `ledgr_run_info()` and extracts the
  engine members as the extractor read the pin's (test-fold-pulse-seeds.R:50, :108-123); LTB-0619
  does the same for `availability.execution_timing_version` (test-fold-execution-timing.R:64,
  :117-130). entry.csv:18 and pulse-seeds.csv:9 now name the stored configuration.
- A6 retained. pulse-seeds.csv:10 (old test-pulse-seed-v2.R:644) is a partial retain: refusal
  before any snapshot hold or ledgr_run invocation, the candidate and reproduction-key markers, the
  promotion-context markers and the promoted configuration's markers are not observed.
- A7 retained. execution-timing.csv:2 (old test-availability-execution-timing.R:108) retains the
  stored-run readers (recording_pulse_ts_utc not persisted, event reconstruction, reopened fills
  without callback execution, timing disclosure); entry.csv:24 (old test-experiment-run.R:351)
  retains the ledgr_state_reconstruct() positions and cash.
- A8 retained. pulse-seeds.csv:23 (old test-rng-isolation.R:627) retains the absent-seed and
  non-default-kind caller states; pulse-seeds.csv:27 (old test-rng.R:109) retains absent-seed
  success, sweep restoration and ambient independence, and failure/interrupt restore with the FAILED
  status, noting that test-rng-isolation.R:437 never asserts run status.
- A9 fixed, one part disputed. Every run bundle A compares with the pin now has both checkers:
  - surface_seeded (owned here, decision 2 and 5): invariant LTB-0605, lookahead LTB-0629
    (test-fold-pulse-seeds.R:140, :227); the unseeded surface run in the same two blocks (the
    lookahead under the caller's recorded seed, since an unseeded run restores the caller's stream);
  - opening run: invariant LTB-0612 (all rules), lookahead LTB-0627 (test-fold-entry.R:257, :265);
  - declared-session run: invariant LTB-0618, lookahead LTB-0630 (test-fold-execution-timing.R:101,
    :111; the cutoff is a bar time, since a session-opening fill prices at its session's bar);
  - restart: invariant LTB-0628 on the completed rerun, lookahead in LTB-0629
    (test-fold-pulse-seeds.R:218, :227);
  - promoted candidate a: invariant LTB-0631 (fast) and lookahead LTB-0632, the latter on the
    surface witness under candidate a's recorded execution seed
    (test-fold-sweeps-and-walk-forward.R:162, :172);
  - walk-forward test runs: invariant LTB-0633 on each test run from its configured (carried)
    opening cash (test-fold-sweeps-and-walk-forward.R:278).
  Tables are materialised before every handle closes (`restart_rerun()`, `surface_sweep_execute()`,
  `walk_forward()`). Scenarios built in the files run uncached through `def =`. Needing no
  checker, with the reason in a comment: the zero-pulse fold (no pulse to choose a cutoff from), the
  refusals (no run), the sweep candidates and the spot_fifo sweep (a sweep publishes no run tables
  and a durable spot_fifo run is refused; candidate a is checked through its promoted run).
  Disputed: a lookahead check of the walk-forward session. The shared checker reruns a scenario
  with `ledgr_run(def$experiment(snapshot), run_id, seed)`; a carried walk-forward test run has a
  window and a carried opening and is not expressible as such a scenario, so the shared checker
  cannot run it, and a second, session-level checker would be a new helper outside my section. See
  Decisions.
- A10 fixed. Recorded from the pin (decision 1): case files dev/test_cut/pin_refusals/fold-entry.R,
  fold-pulse-seeds.R, fold-execution-timing.R, fold-sweeps-and-walk-forward.R, their digests, the
  `write(pin_refusals(...), "refusals.csv")` lines in tools/pin-reference/fold-*.R, and
  fixtures/fold-*/refusals.csv. The blocks assert class chain and message exactly with
  `ledgr_test_expect_refusal()`: unsupported model (test-fold-entry.R:164), run_id and params
  (:321-322), tamper (:344), seed rule (test-fold-pulse-seeds.R:136), timing version
  (test-fold-execution-timing.R:129), candidate seed marker (test-fold-sweeps-and-walk-forward.R:147).
  The product matches the pin's record in all ten. Retired controls: the refusal is newer than the
  pin, which accepted 31 of the 50 cases and refused 19 with other conditions; the block keeps the
  contracted classes and the key named, entry.csv:4 keeps the old block for its message, and the 19
  differing records are listed under Decisions.
- A11 fixed. LTB-0613 now passes every key with its value and with NULL at each of the five
  entries, 50 cases (test-fold-entry.R:297); entry.csv:4 updated.
- A12 retained. entry.csv:11 (old test-execution-spec.R:742) is a partial retain: the returned lot
  book and next_event_seq stay with the old block, as :584's direct batch witnesses do.
- A13 fixed. Invariant claims LCL-0605, 0612, 0618 (and new 0628, 0631, 0633) use
  contract-execution-accounting-events; LCL-0610 uses contract-execution-fold-core; LCL-0620 and
  LCL-0624 no longer claim one fold or one kernel (the structural detectors stay retained:
  entry.csv:10 and :14). LTB-0614 now counts fold entries and expects zero
  (test-fold-entry.R:103, :320-324); LTB-0609 and LTB-0613 use the same counter.
- A14 fixed. entry.csv:17 and :32 now name the preparation obligations (feature functions evaluated
  once per run; bar-native coverage from the executable boundary) and their later owner, the
  preparation topic; sweeps-and-walk-forward.csv:10 and :20 name promotion's risk (and cost)
  propagation as this topic's own obligation. All four rows stay retained.
- A15 fixed in part. The zero-pulse source run now stops at the fold envelope once the spec is
  captured (test-fold-entry.R:179), and the two selector refusals share one plain slice-4 snapshot
  (`slice4_shared()`, test-fold-entry.R:49). Every added lookahead and every block needing a second
  durable execution is in the review profile; the only added fast block (LTB-0631) reads the
  promoted run the sweep block already made. The remaining cost is named under Decisions.

## Fast-profile time per file (local, block sums, review blocks excluded)

Installed build (cut29-lib), `testthat::test_file()`, one fresh process per file and mode, measured
after the fault preview on a host other bundles were also using (ws52-out/a/fix1/runfile2.R,
timing_*.txt). Descriptive, not gate records.

| File | Fast d0 | Fast d1 | Review d0 | Review d1 |
| --- | ---: | ---: | ---: | ---: |
| test-fold-entry.R | 5.46 | 5.53 | 2.08 | 2.11 |
| test-fold-execution-timing.R | 2.33 | 2.29 | 2.38 | 2.36 |
| test-fold-pulse-seeds.R | 2.89 | 3.00 | 7.69 | 7.81 |
| test-fold-sweeps-and-walk-forward.R | 3.19 | 3.20 | 4.40 | 4.46 |
| Bundle A | 13.87 | 14.02 | 16.55 | 16.74 |

All 34 blocks (26 fast, 8 review) pass with `LEDGR_INTERNAL_DEBUG` 0 and 1.

## Fault preview

Rerun of the brief's command on the four files, clean first (ws52-out/a/fix1/faults): the clean
case passes all 34 blocks in d0/b65536, d1/b65536, d0/b8 and d1/b1. Detections are unchanged in
count per topic (entry 13, execution-timing 8, pulse-seeds 14, sweeps-and-walk-forward 11 of their
previewed faults); both owned missed faults are still detected by their declared blocks
(zero_pulse_align by LTB-0610, compiled_dispatch_skipped by LTB-0606). The new checker blocks add
detections (LTB-0627 to 0633); LTB-0610 no longer fails under faults past fold entry (its source run
now stops there), which LTB-0611/0612 still detect. dev/test_cut/ws52/preview/*.csv are rebuilt
from this run, the mapping CSVs from ws52-out/a/fix1/mapping_spec.R.

## Decisions

1. **Retired run controls: the pin's records differ from the product** (decision 1). The
   retired-control refusal is newer than the pin. Of the 50 recorded cases
   (fixtures/fold-entry/refusals.csv, rows `retired_*`), the pin accepted 31 (class `none`) and
   refused 19 with other conditions. The product refuses all 50 with
   `ledgr_retired_control/ledgr_invalid_args/rlang_error/error/condition`. Both texts, grouped
   (full comparison: ws52-out/a/fix1/product_vs_pin_fold-entry.csv):
   - `retired_<key>_experiment_value|null` for event_mode, db_live, checkpoint_every and
     telemetry_stride (8 cases). Pin: `simpleError/error/condition`, "unused argument (<key> =
     <value>)", for example "unused argument (event_mode = \"buffered\")". Product: "`<key>` is
     retired and no longer accepted (supplied to ledgr_experiment()); ledgr runs one execution and
     write path. Remove it."
   - `retired_<key>_walk_forward_argument_value|null` for all five keys (10 cases). Pin:
     `ledgr_invalid_args/rlang_error/error/condition`, "`...` is reserved for future walk-forward
     options." Product: "`<key>` is retired and no longer accepted (supplied to
     ledgr_walk_forward()); ledgr runs one execution and write path. Remove it."
   - `retired_execution_mode_experiment_null` (1 case). Pin:
     `ledgr_invalid_experiment/rlang_error/error/condition`, "`execution_mode` must be a non-empty
     character scalar." Product: as the first group, with `execution_mode`.
   - The 31 accepted cases (the run, sweep and walk-forward control entries, and
     `execution_mode = "audit_log"` at ledgr_experiment()): pin `none`; product as above, with
     "(in the experiment control)" or "(supplied to ledgr_experiment())".
   LTB-0613 asserts the contracted classes and the key named; the old block (entry.csv:4) keeps the
   message. Needed: either accept these as differences (and name a source for the literal, for
   example contracts.md), or leave the retain in place.
2. **No lookahead check of a walk-forward session.** The shared lookahead checker reruns a
   scenario through `ledgr_run()`; a carried walk-forward test run has a window and a carried
   opening and cannot be expressed that way. LTB-0633 applies the invariant checker to each test
   run, but halving later bars of the session is not checked anywhere. Options: extend the shared
   helper with a session form of the checker (integrator), or record an exception for
   walk-forward sessions.
3. **Remaining fast-lane cost.** Bundle A's fast blocks still sum to about 13.9 s (debug 0) and 14.0 s (debug 1), far above the
   brief's aim of about 1 s per file (and above the whole layer's 10 s with accounting's 4.5 s).
   The cost is the recorded runs themselves (about 0.5 s per small durable run plus 0.2 s per
   snapshot on this host), not repeated setup: each scenario now runs once per file. Named
   candidates for the review profile, with their approximate fast cost: the opening reference and
   invariant (LTB-0611/0612, about 1.7 s), the spot_fifo multi-lot sweep (LTB-0624, about 1.2 s),
   the corporate-action kind refusal (LTB-0607, about 0.7 s), the zero-pulse fold (LTB-0610, about
   0.7 s), the unseeded surface run (LTB-0601, about 1.1 s, with its share of LTB-0602/0603/0605).
   Moving any of them trades a fast check of a contract rule for time, which the brief says not to
   do silently; I have not moved them. Needed: a disposition naming the accepted cost or the blocks
   to move.

## A9/AR1/AR2 (round 2)

Responds to reviews/A-rereview-1.md, on branch ws52-a-fix2 (merged head 313ef23c). A15 is with the
maintainer; no blocks were moved for it.

- A9 fixed. Both executions are now replayed by the shared lookahead checker through the helper's
  `execute` form:
  - Restart. `restart_def$execute` (tests/testthat/test-fold-pulse-seeds.R:178) runs the recorded
    sequence: a first attempt with `ledgr.s5_fail` set, which fails on day 5, then a fresh rerun
    under the same run ID. It returns the rerun's four tables and both statuses. LTB-0626 and
    LTB-0628 read that execution (`restart_rerun()` now calls `ledgr_test_scenario_run(restart_def)`).
    LTB-0629 passes `def = restart_def` (:234), so the unchanged and the halved snapshot each go
    through the failing attempt and the rerun. The cutoff is day 6, after the failure, so the
    restarted stream up to it is compared.
  - Carried walk-forward. `walk_forward_def` (test-fold-sweeps-and-walk-forward.R:229) is a
    witness_daily scenario whose `execute` runs the whole session and returns the two test runs'
    tables bound in window order with `fold_seq`, plus the folds, scores and per-run tables that
    LTB-0625 and LTB-0633 read. The new review block LTB-0634 (LCL-0634, :312) applies the shared
    checker with a cutoff of 2021-01-14, inside the carried second test window. Before that cutoff
    lie both training windows (so both selections), the whole first test run and the carried
    opening of the second, so none of them may change. The halved bars reach the session.
  - The session's run and event IDs carry the session ID, which differs between the unchanged and
    the halved session (observed: different `wf_<12 hex>` prefixes, same fold suffixes). They
    identify runs and decide nothing, so the bound tables drop `run_id` and `event_id` (comment at
    :252). The cutoff stays meaningful for the carried window, and no exception is needed.
- AR1 fixed. tests/claims.yml:5098 now says "seeded once per fold". LCL-0629's scope names the
  restart sequence, and LCL-0634 is added.
- AR2 fixed. The case files now build the tested workloads:
  - dev/test_cut/pin_refusals/fold-pulse-seeds.R: the surface witness with its SMA features and
    declared state, run lw-surface-seeded, seed 5, after the caller's `set.seed(20261110)`.
  - fold-execution-timing.R: the declared-session plan strategy.
  - fold-sweeps-and-walk-forward.R: the surface sweep over k = 1 and 2, master seed 17, the tested
    retention, after `set.seed(8)`; promoted as promoted-old and promoted-missing.

  I recaptured all three on the pin (capture.R, normalised digests), re-extracted them with
  `--refusals`, and updated the three PROVENANCE.md tables. The recorded classes and messages are
  unchanged, so the refusals.csv files are byte-identical, and the product still matches them.

Checks:
- All four files pass with `LEDGR_INTERNAL_DEBUG` 0 and 1 (35 blocks: 26 fast, 9 review).
- Fast sums (debug 0 / debug 1, seconds): pulse-seeds 2.89 / 2.82, sweeps 3.06 / 3.05, entry
  5.29 / 5.28, execution-timing 2.21 / 2.23. Review sums: pulse-seeds 8.4 / 9.0, sweeps 9.1 / 9.3.
- tools/generate-claims-index.R passes.
- Fault preview rerun on all four files, clean first (ws52-out/a/fix2/faults). Clean passes all 35
  blocks in d0/b65536, d1/b65536, d0/b8 and d1/b1. Detections per topic are unchanged (13, 8, 14,
  11). LTB-0634 and the replayed restart blocks join the detectors of drop_hold and others. The
  preview and mapping CSVs are rebuilt; walk-forward-folds.R:292 now maps to LTB-0625, 0633 and 0634.

Decision 2 above (no walk-forward lookahead) is settled by this round. Decisions 1 (retired-control
literals) and 3 (fast-lane cost) remain with the maintainer.
