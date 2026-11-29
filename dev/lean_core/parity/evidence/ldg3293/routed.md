# Cut 28 findings routed out of the cut

This is the close record's list of what Cut 28 found and did not fix,
grouped by route, with its authority where a maintainer decision set the
route. It merges the findings collected during workstream 49 with the
maintainer's item 8 dispositions (amendment_ws49j).

## To the product cleanup cut

1. The private runner accepts a supplied substrate that was prepared over a
   shorter range than the run (amendment_ws49 routing).
2. `ledgr_store_append()` loses the first error. After a constraint error,
   DuckDB's `dbAppendTable` cleanup (`rapi_unregister_df`) raises "Current
   transaction is aborted", and that replaces the error the user should
   see. Seen in item 6 `write_in_loop` with debug off
   (`ldg3292/i6/registered_faults_d0.csv`: `first_append_error` against
   `user_condition_message`). `mask_probe.R` here, run on the final build
   (`mask_probe_final2.log`), shows that a `dbExecute` refusal at the same
   point reports the original constraint error and keeps no ledger rows.
   Fix: keep the first error (amendment_ws49d (10)).
3. Per-pulse work added by the switch (`ldg3292/switch_cost_audit/`):
   - Restore the three risk-step guards at `R/fold-loop.R:465-469` (A1-A3):
     call the validators only when a guard fails, and move `setNames`
     inside the guard.
   - Drop the redundant `is.na(close)` in `R/risk-model.R` (A4).
   (amendment_ws49f (1))
4. Sweep workers can load a different ledgr than the parent.
   - `ledgr_parallel_ledgr_source_path()` falls back to `getwd()`. When the
     working directory is a ledgr source tree, workers `load_all()` that
     tree even though the parent attached an installed ledgr.
   - This invalidated the first H1 sweep stage (`e836cb7`), which was
     rerun from a neutral directory (`3abf009`). The Cut 26 probe saw the
     same gap in the harness.
   - Fix: workers load what the parent loaded, or refuse a mismatch.
     Measurement launchers refuse a source-tree working directory; the H1
     launchers already do (ledgr-research `be582db`).
5. Re-root the hot-path scan (`dev/bench/v0_2_3_hot_path_scan/scan.R`).
   - 8 of its 42 roots no longer exist, including the old fold stages, so
     as committed it reaches only the strategy helpers.
   - Item 9 added the switched fold's per-pulse closures as roots in a
     second pass (`scan_cut28.csv`). The fold's own per-pulse rows are
     dispositioned there; the other rows are dispositioned by group.
6. Three debug-only assertions are unreachable from input, and are
   witnessed only by state fixtures (item 10 README: the row 29 sizing skip
   on complete planes, the row 33 simple/general kernel disagreement, and
   the row 34 site 2 chunk rewrite). The cleanup cut decides whether they
   earn their place.
7. Shut DuckDB drivers down explicitly. Item 8 (G20) found that about half
   the drivers are finalized by garbage collection, the same on both arms.
   This is why item 6 saw `rapi_disconnect` and `rapi_shutdown` finalizers
   run during pulses (amendment_ws49j (6)).

## To the WS3 peer-suite repair (before any peer rerun or publication)

8. The dense peer lane (`dev/bench/peer_benchmark/dense/timing.R`) is stale
   against v0.2.3, so it could not run on any revision.
   - It builds its experiment without the `asset_state` that
     `dense_transition` reads.
   - It queries the removed `strategy_state` table.
   - The stopped attempt is in
     `dev/bench/timing/records/cut28-switch-1/dense/switched-aeeb87d7/`.

## To LDG-3210

9. The W3 preparation-peak miss on momentum 500 x 1,260 is accepted for
   that cell only (amendment_ws49j (1)).
   - Candidate 429.7 MiB against the pin's 415.4 MiB in one process
     (1.034), and 1.104 with two harness processes. The other cells were
     0.83 to 0.97 on 2,520 and 5,040 sessions.
   - The peak sits in the store-wide order validation before fold entry.
   - The earlier single-cell waiver is not generalized.
10. On momentum 5,040, the validation peak rises more on the candidate
    (1,426 MiB against 1,037) and so does the process peak with reads
    (2,096 against 1,829 MiB). These are recorded with no new bound
    (amendment_ws49j (5)).

## To WS9b

11. G7, retained views on the r1-r6 workload, cannot be measured on the
    switched package, because its harness binds pin internals
    (amendment_ws49j (4)).

## Input to the post-switch sweep-architecture RFC

12. The H1 transport ratio is about 0.126 (v0.2.2: 0.122). Shared memory
    for worker inputs (the `mori` package, with `mirai`) is named as a
    candidate design. Nothing is decided here (amendment_ws49j (2)).

## Recorded, no route

13. The observations without a criterion (G5, G6, G8, G9, G14, G16-G19)
    are recorded in `ldg3292/i8/` (amendment_ws49j (5)).
14. Other dev/bench timing protocol scripts (the `cut24-feature-1`
    `workloads.R` and its records) call `ledgr_history_substrate()` with a
    long bar frame, which is the private interface from before the switch.
    They are historical records and are not rerun.
15. Host drift, not product changes:
    - The user library's qlcal update on 2026-11-23 (0.1.3 to 0.1.4)
      changes the sessions family's provider version, and with it the
      snapshot hash. The O2 gate rebuilt with qlcal 0.1.3
      (`E:/ledgr-data/r-lib/cut28-qlcal-0.1.3`) and reproduced the
      reference hash exactly. Real-data reference reruns must pin qlcal.
    - qlcal 0.1.4 is a CRAN binary built under R 4.6.2. Renders on R 4.6.1
      print a version warning, so Cut 28 rendered with a source-built qlcal
      (`C:/Users/maxth/ledgr-wt/cut28-render-lib`).

## Fixed in the cut

16. The `corporate-action-cash.qmd` strict preset: the article and LTB-0037
    now show the contracted INCOMPLETE stop (amendment_ws49c (A),
    `7ce4e346`).
17. Close review round 1, C1: `ctx$hold()` reaches its one owner
    (amendment_ws49h, `b2949cae`, LTB-0570).

## Push note

The local branch `cut28-switch-1-lean` (`d043ac52`, `99fba92a`) holds the
harness commit for the lean-switched timing record. Push it with
`cut28-switch`, so that `check.R` can re-verify that record.
