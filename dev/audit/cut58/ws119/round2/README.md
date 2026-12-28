# WS119 correction round 2 (re-review 1 F5 and F6)

Re-review 1 (`inst/design/ledgr_v0_2_3_spec_packet/ws119_close_rereview_1.md`)
closed F1-F4 and returned CHANGES_REQUIRED on two new findings, each with an
exact patch. The orchestrator applied both patches verbatim (second
correction round of WS119).

- F5 (test witness memory): `tests/testthat/test-walk-forward-fold-lifecycle.R`
  counts assumed terminal outcomes with `> 0L, na.rm = TRUE` instead of
  matching against `seq_len(.Machine$integer.max)`. Topic file, debug on:
  `SUITE files=1 tests=465 failed=0 errors=0`
  (`E:/ledgr-tmp/c58/int/logs/suite-20261228-150020-walk_forward_fold_lifecycle.log`).
  The reviewer replayed the five round 1 product faults after this patch:
  6, 9, 4, 2 and 4 failures, zero errors.
- F6 (gallery gate): `gallery_replay.R` expects the sweep issue route
  whenever a candidate is not DONE or warned, and the review's valuation
  warning from the reviewed sweep's flags. Full rerun
  `gallery_replay.R <base> <cand> round2 <work> --previous=<dry-run candidate capture>`
  against `E:/ledgr-tmp/c58/int/lib`: 364 case-widths, 143 changed,
  0 unexplained, owners as in round 1; first screen candidate 29 of 29 PASS,
  base 2 of 26 (sweep, review), as in round 1
  ([first screen](gallery-first-screen.csv),
  [dispositions](gallery-dispositions.csv)). The reviewer's planted
  deletions of the issue route and of the review warning fail the patched
  gate (`E:/ledgr-tmp/c58/r1/ws119-rr1-gate-fixed.log`).
