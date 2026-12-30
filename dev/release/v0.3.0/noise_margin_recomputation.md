# Noise margin: independent verification of the historical same-build ratios (2026-12-30)

Role: record. Release lead. A fresh Codex session, verbatim, local home prefix redacted. Verdict NOT VERIFIED for the
proposal as first written (one band of 0.98 to 1.02 and 0.97 to 1.03). Below: its report, then its cell-by-cell
recomputation of the same-build ratios from the source records named in the campaign reuse inventory.

## Report

NOT VERIFIED

**1. Source access.** I opened every repository file named in `dev/audit/ws3_ws9/night/reuse_inventory.md:305–684`. The [source ledger](/E:/ledgr-tmp/noise-margin-check/noise-margin-recomputation.md:12) gives each path and its access status.

- **305–507:** R01 Cut 12, R02 Cut 22, R03/R04 Cut 24, R05 Cut 52, R06/R06s/R07/R07s Cut 57, R08–R15 smoke attempts, R16–R18 WS2 attempts, and R19/R19s Cut 43 baseline.
- **508–560:** W WS1, C clock probe, S schema validation, H Cut 24 heap, 38 fact intervals, and D1 durable-run memory.
- **561–684:** 33a/33b cold, 33w warm and focused repeat, Cuts 34–36 including the stopped attempt, 39/39c, 40 and its rerun, 41/41p, original 43, 44, and the draft exercise.
- I also opened the Cut 33 cold raw slots, the Cut 39 control and Cut 41 protocol-1 logs, and the Cut 43 baseline and both gate sessions on `origin/audit/ws3-ws9-v0.3.0`. Gate session 1 was invalid, and session 2 was a valid different-build comparison. `cut43_gate/README.md:4–6`, `session_2/README.md:11–18,39–40`.

**2. Recomputation.** The [cell-by-cell results](/E:/ledgr-tmp/noise-margin-check/noise-margin-recomputation.md:66) cover all 339 inventory rows. I divided the candidate median by the base median and classified elapsed-time cells by the base median. There were 185 independently recomputed valid historical wall-time ratios and four published ratios from the original Cut 43 A/A.

**3. Observed maxima.**

- **At least 1.5 s:** Cut 52 `inspect_plain` was **2.01335%** from one, with medians **3.720847 / 3.645933 s** and ratio **0.97986651**. That rounds to 2.0% at one decimal and exceeds the strict 2.0% limit. `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv:32–605`, inventory line 366.
- **Under 1.5 s:** WS1 `walk_forward/sweep` was **7.50057%** from one, with medians **0.203395 / 0.188140 s** and ratio **0.92499431**. The 8% bound holds for the recoverable short-cell ratios. `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv:28–281`, inventory line 522.

**4. Proposed cells.** All three fall in the **≥1.5 s** class on the draft’s single-call sizing figures, shown as release / v0.2.2: `run_10x7200` **3.4 / 12.5 s**, `book_12x90_cold` **1.6 / 1.5 s** at the boundary, and `sweeps_12x90_n100` **31.6 / 33.0 s** for the full 99-call clock. The retained-build calibration is pending. `protocol_draft/aa_run_sheet.md:46–55`, `protocol_draft/README.md:80–93,105–115`.

**5. Margins.** **0.98–1.02 would have rejected 16 cells across seven valid historical records** (R01, R05, R06, R07, W, S, 33a), including the long Cut 52 cell. **0.97–1.03 could mask a certification-relevant difference.** Cut 52 `fold_schur` measured **1.006731** and failed its **1.004787** bound. The two valid Cut 43 history gate misses, **1.174** and **1.130**, sit outside the proposed band. `dev/bench/v0_2_3_cut52_helpers/README.md:2009–2033`, `cut43_gate/session_2/README.md:83–86`.

**Could not open:** Raw slots for Cut 33 warm and its focused repeat, Cuts 34–36 including the stopped attempt, Cuts 39–41, the original Cut 43 A/A, and Cut 44. Logs and aggregate files recover some medians. A median absolute paired difference alone leaves the A/A ratio unknown. `reuse_inventory.md:297–301,572–675`.
## Cell-by-cell recomputation

# Same-build timing verification

Inventory `origin/audit/ws3-ws9-campaign:dev/audit/ws3_ws9/night/reuse_inventory.md`, lines 293–684.
The Cut 43 gate files below come from `origin/audit/ws3-ws9-v0.3.0`. Reads used the existing local refs.

I used the median of each arm's successful slots or the recorded arm medians. The ratio is candidate divided by base. The duration class uses the base wall-time median. The maximum is the largest absolute deviation from one among valid historical wall-time rows with an available ratio.
Blank numeric fields indicate unavailable or inapplicable values. A/A median absolute paired differences cannot recover a ratio of arm medians. The source line range covers the selected rows, which can be interleaved with other cells.
- ≥1.5 s: 141 cells with ratios. Maximum observed deviation 2.013349% for R05 `inspect_plain`.
- <1.5 s: 48 cells with ratios. Maximum observed deviation 7.500569% for W `walk_forward/sweep`.
- The 0.98–1.02 band would reject 16 cells across 7 records (R01, R05, R06, R07, W, S, 33a).

## Source access

| Record | Inventory line | Opened source |
| --- | ---: | --- |
| R01 | 305 | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/session.csv` (yes) |
| R02 | 322 | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/session.csv` (yes) |
| R03 | 329 | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/session.csv` (yes) |
| R04 | 346 | `dev/bench/timing/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/session.csv` (yes) |
| R05 | 350 | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/session.csv` (yes) |
| R06 | 377 | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/session.csv` (yes) |
| R06s | 389 | `dev/bench/cut57/evidence/calibration-observations.csv` (yes) |
| R07 | 401 | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` (yes)<br>`dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/session.csv` (yes) |
| R07s | 413 | `dev/bench/cut57/evidence/calibration-2-observations.csv` (yes) |
| R08 | 425 | `dev/bench/timing/records/smoke-1/frozen-inputs-demo/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/frozen-inputs-demo/attempt-1/session.csv` (yes) |
| R09 | 428 | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/interrupt-demo/attempt-1/session.csv` (yes) |
| R10 | 431 | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-2/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/interrupt-demo/attempt-2/session.csv` (yes) |
| R11 | 434 | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-3/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/interrupt-demo/attempt-3/session.csv` (yes) |
| R12 | 437 | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/smoke-aa/attempt-1/session.csv` (yes) |
| R13 | 440 | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-2/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/smoke-aa/attempt-2/session.csv` (yes) |
| R14 | 443 | `dev/bench/timing/records/smoke-1/smoke-aa-r1/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/smoke-aa-r1/attempt-1/session.csv` (yes) |
| R15 | 446 | `dev/bench/timing/records/smoke-1/smoke-aa-r2/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/smoke-1/smoke-aa-r2/attempt-1/session.csv` (yes) |
| R16 | 449 | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv` (yes)<br>`dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/session.csv` (yes) |
| R17 | 460 | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` (yes)<br>`dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/session.csv` (yes) |
| R18 | 471 | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` (yes)<br>`dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/session.csv` (yes) |
| R19 | 482 | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_baseline/session.csv` (yes) |
| R19s | 493 | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` (yes) |
| W | 508 | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` (yes)<br>`dev/bench/v0_2_3_ws1_timing/records/base_aa/meta.csv` (yes) |
| C | 527 | `dev/bench/timing/records/clock-probe/results.csv` (yes)<br>`dev/bench/timing/records/clock-probe/README.md` (yes) |
| S | 532 | `dev/bench/v0_2_2_pre_cran_removal/schema_validation/aa.csv` (yes)<br>`dev/bench/v0_2_2_pre_cran_removal/schema_validation/README.md` (yes) |
| H | 536 | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` (yes)<br>`dev/bench/v0_2_3_cut24_feature/README.md` (yes) |
| 38 | 545 | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` (yes)<br>`dev/bench/v0_2_3_cut38_fact_intervals/evidence/README.md` (yes) |
| D1 | 556 | `dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv` (yes)<br>`dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/README.md` (yes) |
| 33a | 561 | `dev/bench/v0_2_3_cut33_snapshot/evidence/cold-attempt-1.csv` (yes)<br>`dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` (yes)<br>`<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` (yes)<br>`<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/session.csv` (yes) |
| 33b | 561 | `dev/bench/v0_2_3_cut33_snapshot/evidence/cold-attempt-2.csv` (yes)<br>`dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` (yes)<br>`<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/raw.csv` (yes)<br>`<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/session.csv` (yes) |
| 33w | 572 | `dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` (yes)<br>`dev/bench/v0_2_3_cut33_snapshot/evidence/final-reprofile.md` (yes) |
| 34 | 578 | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut34_publication/evidence/README.md` (yes) |
| 35 | 584 | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut35_p1_valuation/evidence/README.md` (yes) |
| 36 | 590 | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut36_feature_inputs/evidence/README.md` (yes) |
| 39 | 597 | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut39_quiet_pulses/evidence/README.md` (yes) |
| 39c | 608 | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/README.md` (yes)<br>`<home>/ledgr-wt/quiet-shared/control-aa.log` (yes) |
| 40 | 614 | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut40_removals/evidence/README.md` (yes) |
| 41 | 635 | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` (yes)<br>`dev/bench/v0_2_3_cut41_reading_removals/evidence/README.md` (yes) |
| 41p | 648 | `dev/bench/v0_2_3_cut41_reading_removals/evidence/README.md` (yes)<br>`dev/bench/timing/protocols/cut41-reading-removals-1/matrix.csv` (yes)<br>`<home>/ledgr-wt/quiet-shared/window41-aa.log` (yes) |
| 43 | 655 | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` (yes)<br>`dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R` (yes)<br>`dev/bench/timing/protocols/cut43-diagnostic-records-1/matrix.csv` (yes) |
| 44 | 670 | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` (yes)<br>`dev/bench/v0_2_3_cut44_precision/README.md` (yes)<br>`dev/bench/timing/protocols/cut44-precision-1/matrix.csv` (yes) |
| Exercise | 676 | `dev/audit/ws3_ws9/protocol_draft/README.md` (yes)<br>`dev/audit/ws3_ws9/protocol_draft/exercise_7539be45_duckdb2.0.0.csv` (yes)<br>`dev/audit/ws3_ws9/protocol_draft/exercise_4bbd890d_duckdb2.0.0.csv` (yes) |
| Cut43 gate session 1 | | `dev/audit/ws3_ws9/cut43_gate/raw.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/observations.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/driver_output.txt` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/README.md` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/read_cells_by_part.csv` (yes) |
| Cut43 gate session 2 preliminary | | `dev/audit/ws3_ws9/cut43_gate/session_2/prelim/raw.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/prelim/observations.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/prelim/session.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/prelim/driver_output.txt` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/README.md` (yes) |
| Cut43 gate session 2 | | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/window/observations.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/window/session.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/window/driver_output.txt` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/README.md` (yes)<br>`dev/audit/ws3_ws9/cut43_gate/session_2/window/read_cells_by_part.csv` (yes) |
| Cut43 gate calibration | | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_baseline/observations.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_baseline/session.csv` (yes)<br>`dev/audit/ws3_ws9/cut43_baseline/README.md` (yes) |
| Cut52 WS90 attempt 2 | | `dev/bench/timing/records/cut52-helpers-1/ws90-final/attempt-2/raw.csv` (yes)<br>`dev/bench/timing/records/cut52-helpers-1/ws90-final/attempt-2/verdicts.csv` (yes) |

The raw 33w and focused repeat windows, Cuts 34–36 and the stopped Cut 36 attempt, Cut 39 control, Cut 41 protocol 1, the original Cut 43 A/A, and Cut 44 were unavailable among the records read. The Cut 39 control and Cut 41 protocol 1 logs preserve both arm medians. Cut 44 preserves medians in the committed CSV. The original Cut 43 README preserves four published ratios and some base medians. The retained Cut 43 baseline (R19) is a separate, later window.

## Cell-by-cell results

| Record | Inventory line | Cell | Unit | Pairs | Base median | Candidate median | Candidate/base | Absolute deviation (%) | Duration class | Status | Source and lines |
| --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | --- | --- | --- |
| R01 | 306 | prep_5040 | seconds | 8 | 2.85057830811 | 2.89334642887 | 1.01500331376 | 1.50033137641 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 2–227 |
| R01 | 307 | r1_5040 | seconds | 8 | 0.187754511833 | 0.187122702599 | 0.996634918498 | 0.336508150164 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 4–229 |
| R01 | 308 | r2_5040 | seconds | 8 | 2.51080965996 | 2.51822125912 | 1.00295187615 | 0.295187615272 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 6–231 |
| R01 | 309 | r3_5040 | seconds | 8 | 1.28941690922 | 1.28010308743 | 0.992776718123 | 0.722328187727 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 8–233 |
| R01 | 310 | r4_5040 | seconds | 8 | 0.936473250389 | 0.931983947754 | 0.995206160311 | 0.479383968878 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 10–235 |
| R01 | 311 | r5_5040 | seconds | 8 | 0.0993012189865 | 0.103795886040 | 1.04526295950 | 4.52629594994 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 12–237 |
| R01 | 312 | r6_5040 | seconds | 8 | 0.175788640976 | 0.176543474197 | 1.00429398178 | 0.429398177974 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 14–239 |
| R01 | 313 | prep_h1 | seconds | 8 | 10.6290943623 | 10.7485615015 | 1.01123963483 | 1.12396348336 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 16–241 |
| R01 | 314 | r1_h1 | seconds | 8 | 0.489919662476 | 0.489150166512 | 0.998429342558 | 0.157065744241 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 18–243 |
| R01 | 315 | r2_h1 | seconds | 8 | 4.31233191490 | 4.29382812977 | 0.995709099972 | 0.429090002776 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 20–245 |
| R01 | 316 | r3_h1 | seconds | 8 | 2.02018868923 | 2.01625931263 | 0.998054945747 | 0.194505425316 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 22–247 |
| R01 | 317 | r4_h1 | seconds | 8 | 1.47097682953 | 1.47752070427 | 1.00444865929 | 0.444865929173 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 24–249 |
| R01 | 318 | r5_h1 | seconds | 8 | 0.170898914337 | 0.176464676857 | 1.03256757096 | 3.25675709610 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 26–251 |
| R01 | 319 | r6_h1 | seconds | 8 | 0.268877148628 | 0.261517882347 | 0.972629632832 | 2.73703671683 | <1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 28–253 |
| R01 | 320 | prep_i5 | seconds | 8 | 3.18420100212 | 3.18823659420 | 1.00126737982 | 0.126737981568 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 30–255 |
| R01 | 321 | prep_i20 | seconds | 8 | 2.08165931702 | 2.09626019001 | 1.00701405503 | 0.701405502529 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut12-prep-1/ldg3215-aa/attempt-1/raw.csv` 32–257 |
| R02 | 323 | run_10x7200 | seconds | 8 | 6.60320651531 | 6.61108648777 | 1.00119335545 | 0.119335544627 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 2–87 |
| R02 | 324 | sweep_10x7200 | seconds | 8 | 7.16294646263 | 7.12415540218 | 0.994584482706 | 0.541551729446 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 4–89 |
| R02 | 325 | run_500x1260 | seconds | 8 | 4.65257501602 | 4.65659701824 | 1.00086446800 | 0.0864468000259 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 6–91 |
| R02 | 326 | sweep_500x1260 | seconds | 8 | 5.19019591808 | 5.17403399944 | 0.996886067714 | 0.311393228603 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 8–93 |
| R02 | 327 | run_1166x252 | seconds | 8 | 4.16407704353 | 4.16265296936 | 0.999658009648 | 0.0341990351784 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 10–95 |
| R02 | 328 | sweep_1166x252 | seconds | 8 | 4.83144259453 | 4.84120357037 | 1.00202030256 | 0.202030255907 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut22-feature-1/aa-cut-base/attempt-1/raw.csv` 12–97 |
| R03 | 330 | run_10x7200 | seconds | 8 | 2.82466948032 | 2.82310402393 | 0.999445791304 | 0.0554208696375 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 2–227 |
| R03 | 331 | sweep_10x7200 | seconds | 8 | 3.11080956459 | 3.14431393147 | 1.01077030470 | 1.07703047001 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 4–229 |
| R03 | 332 | run_500x1260 | seconds | 8 | 5.72079253197 | 5.64983856678 | 0.987597179099 | 1.24028209012 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 6–231 |
| R03 | 333 | sweep_500x1260 | seconds | 8 | 6.83675301075 | 6.86732149124 | 1.00447119860 | 0.447119860021 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 8–233 |
| R03 | 334 | run_1166x252 | seconds | 8 | 5.89152705669 | 5.87619090080 | 0.997396913272 | 0.260308672842 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 10–235 |
| R03 | 335 | sweep_1166x252 | seconds | 8 | 5.96171903610 | 5.95345103741 | 0.998613151904 | 0.138684809621 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 12–237 |
| R03 | 336 | certify_run | seconds | 8 | 2.62832593918 | 2.62520849705 | 0.998813905808 | 0.118609419196 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 14–239 |
| R03 | 337 | certify_sweep | seconds | 8 | 2.94137811661 | 2.92375087738 | 0.994007149530 | 0.599285046957 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 16–241 |
| R03 | 338 | adm_custom_run | seconds | 8 | 5.59992599487 | 5.59816598892 | 0.999685709070 | 0.0314290930369 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 18–243 |
| R03 | 339 | adm_custom_sweep | seconds | 8 | 5.58988988400 | 5.56427109241 | 0.995416941637 | 0.458305836284 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 20–245 |
| R03 | 340 | adm_zero_run | seconds | 8 | 5.78091406822 | 5.78762650490 | 1.00116113760 | 0.116113759810 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 22–247 |
| R03 | 341 | adm_zero_sweep | seconds | 8 | 6.73057496548 | 6.73947060108 | 1.00132167544 | 0.132167543642 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 24–249 |
| R03 | 342 | adm_low_run | seconds | 8 | 5.78789401054 | 5.82147002220 | 1.00580107576 | 0.580107576202 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 26–251 |
| R03 | 343 | adm_low_sweep | seconds | 8 | 6.92667758465 | 6.89011251926 | 0.994721124964 | 0.527887503598 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 28–253 |
| R03 | 344 | adm_pit_run | seconds | 8 | 5.62014293671 | 5.61292648315 | 0.998715966189 | 0.128403381080 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 30–255 |
| R03 | 345 | adm_pit_sweep | seconds | 8 | 6.81187260151 | 6.73128008842 | 0.988168816741 | 1.18311832589 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut24-feature-1/aa-base/attempt-1/raw.csv` 32–257 |
| R04 | 347 | adm_custom_sweep | seconds | 8 | 5.63640451431 | 5.63817393780 | 1.00031392770 | 0.0313927696337 |  | Different builds | `dev/bench/timing/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/raw.csv` 2–45 |
| R04 | 348 | adm_zero_run | seconds | 8 | 5.88471055031 | 5.84275698662 | 0.992870751529 | 0.712924847051 |  | Different builds | `dev/bench/timing/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/raw.csv` 4–47 |
| R04 | 349 | adm_zero_sweep | seconds | 8 | 6.92918395996 | 6.93913638592 | 1.00143630563 | 0.143630563342 |  | Different builds | `dev/bench/timing/records/cut24-feature-1/ldg3265-xlib-aa/attempt-1/raw.csv` 6–49 |
| R05 | 351 | preflight_plain | seconds | 12 | 3.36199033260 | 3.37748289108 | 1.00460815081 | 0.460815081146 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 2–575 |
| R05 | 352 | construct_plain | seconds | 12 | 4.23297321796 | 4.16821527481 | 0.984701546686 | 1.52984533138 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 4–577 |
| R05 | 353 | run_plain | seconds | 12 | 3.32042944431 | 3.30857491493 | 0.996429820425 | 0.357017957454 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 6–579 |
| R05 | 354 | repeat_plain | seconds | 12 | 3.12852716446 | 3.13308334351 | 1.00145633354 | 0.145633354199 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 8–581 |
| R05 | 355 | run_signal | seconds | 12 | 3.76651060581 | 3.70740067959 | 0.984306449016 | 1.56935509839 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 10–583 |
| R05 | 356 | run_10x7200 | seconds | 12 | 2.82225048542 | 2.83754944801 | 1.00542083797 | 0.542083797031 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 12–585 |
| R05 | 357 | fold_10x7200 | seconds | 12 | 4.18709552288 | 4.19861388206 | 1.00275091866 | 0.275091865503 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 14–587 |
| R05 | 358 | run_500x1260 | seconds | 12 | 4.84573149681 | 4.86003887653 | 1.00295257377 | 0.295257377178 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 16–589 |
| R05 | 359 | fold_500x1260 | seconds | 12 | 2.80408287048 | 2.80863213539 | 1.00162237178 | 0.162237177643 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 18–591 |
| R05 | 360 | sweep1_plain | seconds | 12 | 3.36660146713 | 3.38307785988 | 1.00489407282 | 0.489407282294 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 20–593 |
| R05 | 361 | sweep2_plain | seconds | 12 | 4.40576267242 | 4.39710700512 | 0.998035375950 | 0.196462405004 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 22–595 |
| R05 | 362 | walk_plain | seconds | 12 | 3.09834671021 | 3.08720719814 | 0.996404691565 | 0.359530843510 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 24–597 |
| R05 | 363 | save_plain | seconds | 12 | 3.60584199429 | 3.62175679207 | 1.00441361485 | 0.441361485282 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 26–599 |
| R05 | 364 | select_plain | seconds | 12 | 5.44477748871 | 5.39943492413 | 0.991672283270 | 0.832771672981 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 28–601 |
| R05 | 365 | promote_plain | seconds | 12 | 3.46787250042 | 3.43434309959 | 0.990331420541 | 0.966857945944 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 30–603 |
| R05 | 366 | inspect_plain | seconds | 12 | 3.72084653378 | 3.64593291283 | 0.979866511486 | 2.01334885136 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 32–605 |
| R05 | 367 | trust_plain | seconds | 12 | 3.64696621895 | 3.65667796135 | 1.00266296473 | 0.266296472686 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 34–607 |
| R05 | 368 | repair_plain | seconds | 12 | 3.05968093872 | 3.07066810131 | 1.00359095043 | 0.359095043244 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 36–609 |
| R05 | 369 | run_transition | seconds | 12 | 3.05198156834 | 3.08488321304 | 1.01078042051 | 1.07804205137 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 38–611 |
| R05 | 370 | fold_transition | seconds | 12 | 2.92855906487 | 2.94400537014 | 1.00527437041 | 0.527437040976 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 40–613 |
| R05 | 371 | sweep1_transition | seconds | 12 | 3.01066863537 | 3.00438666344 | 0.997913429642 | 0.208657035771 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 42–615 |
| R05 | 372 | sweep2_transition | seconds | 12 | 3.28852343559 | 3.30659842491 | 1.00549638452 | 0.549638452420 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 44–617 |
| R05 | 373 | run_schur | seconds | 12 | 2.90157485008 | 2.92066121101 | 1.00657793161 | 0.657793161216 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 46–619 |
| R05 | 374 | fold_schur | seconds | 12 | 3.10410094261 | 3.10122108459 | 0.999072240861 | 0.0927759138704 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 48–621 |
| R05 | 375 | sweep1_schur | seconds | 12 | 3.19324243069 | 3.19042730331 | 0.999118411009 | 0.0881588991080 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 50–623 |
| R05 | 376 | sweep2_schur | seconds | 12 | 4.05082738400 | 4.01855182648 | 0.992032354268 | 0.796764573221 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut52-helpers-1/calibration/attempt-1/raw.csv` 52–625 |
| R06 | 378 | tiny_bars | seconds | 12 | 0.114006400108 | 0.119673967361 | 1.04971271128 | 4.97127112840 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 2–245 |
| R06 | 379 | tiny_facts | seconds | 12 | 0.118736505508 | 0.115383505821 | 0.971761004142 | 2.82389958576 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 4–247 |
| R06 | 380 | sharadar_default | seconds | 12 | 3.51741242409 | 3.51029205322 | 0.997975679276 | 0.202432072398 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 6–249 |
| R06 | 381 | sharadar_one | seconds | 12 | 5.90698552132 | 5.91978645325 | 1.00216708368 | 0.216708368157 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 8–251 |
| R06 | 382 | sharadar_four | seconds | 12 | 3.75722002983 | 3.74574315548 | 0.996945381356 | 0.305461864367 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 10–253 |
| R06 | 383 | dense_default | seconds | 12 | 0.136716485023 | 0.138400554657 | 1.01231797053 | 1.23179705300 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 12–255 |
| R06 | 384 | large_facts | seconds | 12 | 0.615050435066 | 0.622191071510 | 1.01160983886 | 1.16098388636 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 14–257 |
| R06 | 385 | warm_dense_run | seconds | 12 | 1.50069046021 | 1.50032842159 | 0.999758751973 | 0.0241248026802 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 16–259 |
| R06 | 386 | warm_dense_sweep | seconds | 12 | 2.15918850899 | 2.15756058693 | 0.999246049128 | 0.0753950871510 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 18–261 |
| R06 | 387 | warm_sharadar_run | seconds | 12 | 8.08421742916 | 8.07661199570 | 0.999059224528 | 0.0940775471552 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 20–263 |
| R06 | 388 | warm_sharadar_sweep | seconds | 12 | 8.34792697430 | 8.36980593204 | 1.00262088514 | 0.262088513900 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-1/raw.csv` 22–265 |
| R06s | 390 | tiny_bars peak bytes | bytes | 12 | 162965504 | 162988032 | 1.00013823784 | 0.0138237844495 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 2–245 |
| R06s | 391 | tiny_facts peak bytes | bytes | 12 | 164335616 | 163751936 | 0.996448244062 | 0.355175593829 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 4–247 |
| R06s | 392 | sharadar_default peak bytes | bytes | 12 | 1269811200 | 1274204160 | 1.00345953792 | 0.345953792186 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 6–249 |
| R06s | 393 | sharadar_one peak bytes | bytes | 12 | 1167745024 | 1173854208 | 1.00523160782 | 0.523160782058 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 8–251 |
| R06s | 394 | sharadar_four peak bytes | bytes | 12 | 1164476416 | 1163005952 | 0.998737231618 | 0.126276838225 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 10–253 |
| R06s | 395 | dense_default peak bytes | bytes | 12 | 222586880 | 222621696 | 1.00015641533 | 0.0156415328702 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 12–255 |
| R06s | 396 | large_facts peak bytes | bytes | 12 | 399181824 | 396611584 | 0.993561229882 | 0.643877011795 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 14–257 |
| R06s | 397 | warm_dense_run peak bytes | bytes | 12 | 363827200 | 364611584 | 1.00215592457 | 0.215592457079 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 16–259 |
| R06s | 398 | warm_dense_sweep peak bytes | bytes | 12 | 321744896 | 325177344 | 1.01066822828 | 1.06682282848 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 18–261 |
| R06s | 399 | warm_sharadar_run peak bytes | bytes | 12 | 1436407808 | 1436428288 | 1.00001425779 | 0.00142577893868 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 20–263 |
| R06s | 400 | warm_sharadar_sweep peak bytes | bytes | 12 | 1304350720 | 1302677504 | 0.998717203913 | 0.128279608724 |  | Recomputed | `dev/bench/cut57/evidence/calibration-observations.csv` 22–265 |
| R07 | 402 | tiny_bars | seconds | 12 | 0.111108064651 | 0.104437470436 | 0.939963005959 | 6.00369940410 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 2–245 |
| R07 | 403 | tiny_facts | seconds | 12 | 0.110154032707 | 0.110018134117 | 0.998766285839 | 0.123371416142 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 4–247 |
| R07 | 404 | sharadar_default | seconds | 12 | 3.41938388348 | 3.42716801167 | 1.00227647098 | 0.227647098260 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 6–249 |
| R07 | 405 | sharadar_one | seconds | 12 | 5.75465559959 | 5.77438294888 | 1.00342806775 | 0.342806775139 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 8–251 |
| R07 | 406 | sharadar_four | seconds | 12 | 3.68714749813 | 3.69486641884 | 1.00209346675 | 0.209346675489 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 10–253 |
| R07 | 407 | dense_default | seconds | 12 | 0.135366082191 | 0.140658497810 | 1.03909705839 | 3.90970583858 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 12–255 |
| R07 | 408 | large_facts | seconds | 12 | 0.599346995354 | 0.597966432571 | 0.997696555096 | 0.230344490419 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 14–257 |
| R07 | 409 | warm_dense_run | seconds | 12 | 1.44840908051 | 1.44758200645 | 0.999428977585 | 0.0571022414893 | <1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 16–259 |
| R07 | 410 | warm_dense_sweep | seconds | 12 | 2.11409294605 | 2.11824154854 | 1.00196235577 | 0.196235576747 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 18–261 |
| R07 | 411 | warm_sharadar_run | seconds | 12 | 7.81620800495 | 7.88063704967 | 1.00824300539 | 0.824300539119 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 20–263 |
| R07 | 412 | warm_sharadar_sweep | seconds | 12 | 8.11141538620 | 8.09288144112 | 0.997715078787 | 0.228492121303 | ≥1.5 s | Recomputed | `dev/bench/timing/records/cut57-snapshot/calibration/attempt-2/raw.csv` 22–265 |
| R07s | 414 | tiny_bars peak bytes | bytes | 12 | 161734656 | 162478080 | 1.00459656587 | 0.459656587145 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 2–245 |
| R07s | 415 | tiny_facts peak bytes | bytes | 12 | 163553280 | 163188736 | 0.997771099424 | 0.222890057601 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 4–247 |
| R07s | 416 | sharadar_default peak bytes | bytes | 12 | 1275346944 | 1274814464 | 0.999582482239 | 0.0417517760563 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 6–249 |
| R07s | 417 | sharadar_one peak bytes | bytes | 12 | 1167206400 | 1174278144 | 1.00605869193 | 0.605869193315 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 8–251 |
| R07s | 418 | sharadar_four peak bytes | bytes | 12 | 1186805760 | 1192040448 | 1.00441073693 | 0.441073693474 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 10–253 |
| R07s | 419 | dense_default peak bytes | bytes | 12 | 223500288 | 223381504 | 0.999468528649 | 0.0531471350945 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 12–255 |
| R07s | 420 | large_facts peak bytes | bytes | 12 | 394801152 | 396822528 | 1.00511998506 | 0.511998506023 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 14–257 |
| R07s | 421 | warm_dense_run peak bytes | bytes | 12 | 360693760 | 362252288 | 1.00432091756 | 0.432091755621 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 16–259 |
| R07s | 422 | warm_dense_sweep peak bytes | bytes | 12 | 321779712 | 321542144 | 0.999261706095 | 0.0738293904620 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 18–261 |
| R07s | 423 | warm_sharadar_run peak bytes | bytes | 12 | 1433735168 | 1434894336 | 1.00080849520 | 0.0808495199024 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 20–263 |
| R07s | 424 | warm_sharadar_sweep peak bytes | bytes | 12 | 1306720256 | 1307789312 | 1.00081812155 | 0.0818121549039 |  | Recomputed | `dev/bench/cut57/evidence/calibration-2-observations.csv` 22–265 |
| R08 | 426 | small_cold | seconds | 8 | 1.50617086887 | 1.48863399029 | 0.988356647344 | 1.16433526556 |  | Invalid harness test | `dev/bench/timing/records/smoke-1/frozen-inputs-demo/attempt-1/raw.csv` 2–31 |
| R08 | 427 | small_warm | seconds | 8 | 0.902597069740 | 0.886394023895 | 0.982048417408 | 1.79515825923 |  | Invalid harness test | `dev/bench/timing/records/smoke-1/frozen-inputs-demo/attempt-1/raw.csv` 4–33 |
| R09 | 429 | small_cold | seconds | 1/8 (1,1) | 1.51822090149 | 1.52290296555 | 1.00308391490 | 0.308391489789 |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-1/raw.csv` 2–3 |
| R09 | 430 | small_warm | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-1/raw.csv`  |
| R10 | 432 | small_cold | seconds | 1/8 (1,1) | 1.61073613167 | 1.60124087334 | 0.994105019348 | 0.589498065178 |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-2/raw.csv` 2–3 |
| R10 | 433 | small_warm | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-2/raw.csv`  |
| R11 | 435 | small_cold | seconds | 1/8 (1,1) | 1.54919886589 | 1.51197314262 | 0.975970984690 | 2.40290153099 |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-3/raw.csv` 2–3 |
| R11 | 436 | small_warm | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete harness test | `dev/bench/timing/records/smoke-1/interrupt-demo/attempt-3/raw.csv`  |
| R12 | 438 | small_cold | seconds | 8 | 1.54844343662 | 1.54018855095 | 0.994668913647 | 0.533108635310 |  | Superseded harness test | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-1/raw.csv` 2–31 |
| R12 | 439 | small_warm | seconds | 8 | 0.907179474831 | 0.939917922020 | 1.03608817009 | 3.60881700894 |  | Superseded harness test | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-1/raw.csv` 4–33 |
| R13 | 441 | small_cold | seconds | 8 | 1.54641544819 | 1.56033599377 | 1.00900181487 | 0.900181487084 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-2/raw.csv` 2–31 |
| R13 | 442 | small_warm | seconds | 8 | 0.917691469193 | 0.926763892174 | 1.00988613634 | 0.988613633866 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa/attempt-2/raw.csv` 4–33 |
| R14 | 444 | small_cold | seconds | 8 | 1.47034406662 | 1.46955609322 | 0.999464089106 | 0.0535910894477 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa-r1/attempt-1/raw.csv` 2–31 |
| R14 | 445 | small_warm | seconds | 8 | 0.868794918060 | 0.869759559631 | 1.00111032138 | 0.111032137849 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa-r1/attempt-1/raw.csv` 4–33 |
| R15 | 447 | small_cold | seconds | 8 | 1.49214005470 | 1.49582004547 | 1.00246625024 | 0.246625024027 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa-r2/attempt-1/raw.csv` 2–31 |
| R15 | 448 | small_warm | seconds | 8 | 0.876662492752 | 0.890658020973 | 1.01596455687 | 1.59645568698 |  | Complete harness test | `dev/bench/timing/records/smoke-1/smoke-aa-r2/attempt-1/raw.csv` 4–33 |
| R16 | 450 | dense_run_seeded | seconds | 0/8 (1,0) | 4.92450213432 |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv` 2–2 |
| R16 | 451 | dense_sweep_seeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 452 | dense_run_unseeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 453 | dense_sweep_unseeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 454 | timing_run_seeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 455 | timing_sweep_seeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 456 | timing_run_unseeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 457 | timing_sweep_unseeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 458 | stochastic_run_seeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R16 | 459 | stochastic_sweep_seeded | seconds | 0/8 (0,0) |  |  |  |  |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-1/raw.csv`  |
| R17 | 461 | dense_run_seeded | seconds | 3/8 (3,3) | 4.80989193916 | 4.86553001404 | 1.01156742721 | 1.15674272060 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 2–43 |
| R17 | 462 | dense_sweep_seeded | seconds | 3/8 (3,3) | 3.87664699554 | 3.88006305695 | 1.00088118970 | 0.0881189699576 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 4–45 |
| R17 | 463 | dense_run_unseeded | seconds | 3/8 (3,3) | 4.48952579498 | 4.49108219147 | 1.00034667280 | 0.0346672801416 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 6–47 |
| R17 | 464 | dense_sweep_unseeded | seconds | 3/8 (3,3) | 3.50765895844 | 3.50352191925 | 0.998820569721 | 0.117943027917 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 8–49 |
| R17 | 465 | timing_run_seeded | seconds | 3/8 (3,3) | 3.55535483360 | 3.56341814995 | 1.00226793575 | 0.226793575398 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 10–51 |
| R17 | 466 | timing_sweep_seeded | seconds | 3/8 (3,3) | 3.72354221344 | 3.74455404282 | 1.00564296795 | 0.564296795143 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 12–53 |
| R17 | 467 | timing_run_unseeded | seconds | 2/8 (2,2) | 3.45138299465 | 3.46450543404 | 1.00380208149 | 0.380208148583 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 14–35 |
| R17 | 468 | timing_sweep_unseeded | seconds | 2/8 (2,2) | 3.58863544464 | 3.60084855556 | 1.00340327434 | 0.340327433983 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 16–37 |
| R17 | 469 | stochastic_run_seeded | seconds | 2/8 (2,2) | 7.23791658878 | 7.27914452553 | 1.00569610554 | 0.569610553520 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 18–39 |
| R17 | 470 | stochastic_sweep_seeded | seconds | 2/8 (2,2) | 5.91535854340 | 5.92008209229 | 1.00079852284 | 0.0798522837544 |  | Incomplete attempt | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-2/raw.csv` 20–41 |
| R18 | 472 | dense_run_seeded | seconds | 8 | 4.83959889412 | 4.84337842464 | 1.00078095946 | 0.0780959457157 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 2–143 |
| R18 | 473 | dense_sweep_seeded | seconds | 8 | 3.87748098373 | 3.88066649437 | 1.00082154127 | 0.0821541265770 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 4–145 |
| R18 | 474 | dense_run_unseeded | seconds | 8 | 4.49956405163 | 4.49449813366 | 0.998874131380 | 0.112586861985 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 6–147 |
| R18 | 475 | dense_sweep_unseeded | seconds | 8 | 3.53372645378 | 3.53096902370 | 0.999219682080 | 0.0780317920095 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 8–149 |
| R18 | 476 | timing_run_seeded | seconds | 8 | 3.57109344006 | 3.57283449173 | 1.00048754022 | 0.0487540217895 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 10–151 |
| R18 | 477 | timing_sweep_seeded | seconds | 8 | 3.74294447899 | 3.73458802700 | 0.997767412251 | 0.223258774880 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 12–153 |
| R18 | 478 | timing_run_unseeded | seconds | 8 | 3.44076347351 | 3.45428240299 | 1.00392904935 | 0.392904934779 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 14–155 |
| R18 | 479 | timing_sweep_unseeded | seconds | 8 | 3.58201098442 | 3.58744394779 | 1.00151673554 | 0.151673554182 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 16–157 |
| R18 | 480 | stochastic_run_seeded | seconds | 8 | 7.24292850494 | 7.23701298237 | 0.999183269230 | 0.0816730770066 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 18–159 |
| R18 | 481 | stochastic_sweep_seeded | seconds | 8 | 5.88843250275 | 5.88859963417 | 1.00002838301 | 0.00283830075104 | ≥1.5 s | Recomputed | `dev/bench/timing/records/ws2-timing-1/base-aa/attempt-3/raw.csv` 20–161 |
| R19 | 483 | run_sharadar_long | seconds | 8 | 10.8810839653 | 10.9099379778 | 1.00265175901 | 0.265175901421 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 2–143 |
| R19 | 484 | run_sharadar_short | seconds | 8 | 7.40306460857 | 7.45659351349 | 1.00723064133 | 0.723064132830 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 4–145 |
| R19 | 485 | run_dense | seconds | 8 | 1.46208012104 | 1.46614491940 | 1.00278014747 | 0.278014747387 | <1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 6–147 |
| R19 | 486 | sweep_sharadar_short | seconds | 8 | 7.84082448483 | 7.82532143593 | 0.998022778226 | 0.197722177391 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 8–149 |
| R19 | 487 | sweep_dense | seconds | 8 | 2.15897393227 | 2.17557847500 | 1.00769094174 | 0.769094174046 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 10–151 |
| R19 | 488 | run_sharadar_long_unscheduled | seconds | 8 | 23.4532685280 | 23.4584555626 | 1.00022116468 | 0.0221164679061 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 12–153 |
| R19 | 489 | read_full_unscheduled | seconds | 8 | 2.96402895451 | 2.94606637955 | 0.993939811239 | 0.606018876148 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 14–155 |
| R19 | 490 | read_history_unscheduled | seconds | 8 | 3.26532709599 | 3.22756743431 | 0.988436177888 | 1.15638221117 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 16–157 |
| R19 | 491 | read_point_unscheduled | seconds | 8 | 1.41327702999 | 1.42996191978 | 1.01180581686 | 1.18058168634 | <1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 18–159 |
| R19 | 492 | read_full_scheduled | seconds | 8 | 0.734476923943 | 0.748349785805 | 1.01888808404 | 1.88880840363 | <1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/raw.csv` 20–161 |
| R19s | 494 | read_full_scheduled later_s | seconds | 8 | 0.392891883850 | 0.386958003044 | 0.984896911721 | 1.51030882792 | <1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 25–1691 |
| R19s | 495 | read_full_unscheduled later_s | seconds | 8 | 2.21504354477 | 2.20568990707 | 0.995777221754 | 0.422277824623 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 132–1611 |
| R19s | 496 | read_history_unscheduled later_s | seconds | 8 | 2.24564135075 | 2.24474453926 | 0.999600643493 | 0.0399356506769 | ≥1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 164–1643 |
| R19s | 497 | read_point_unscheduled later_s | seconds | 8 | 0.674933910370 | 0.679884791374 | 1.00733535673 | 0.733535673385 | <1.5 s | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 196–1675 |
| R19s | 498 | run_sharadar_long peak_bytes | bytes | 8 | 1242796032 | 1254782976 | 1.00964514183 | 0.964514183450 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 8–1508 |
| R19s | 499 | sweep_dense peak_bytes | bytes | 8 | 313841664 | 313878528 | 1.00011746050 | 0.0117460503906 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 15–1571 |
| R19s | 500 | read_full_scheduled peak_bytes | bytes | 8 | 1243815936 | 1247309824 | 1.00280900726 | 0.280900726456 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 29–1695 |
| R19s | 501 | run_sharadar_short peak_bytes | bytes | 8 | 1388034048 | 1388517376 | 1.00034821048 | 0.0348210478480 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 52–1522 |
| R19s | 502 | run_dense peak_bytes | bytes | 8 | 353816576 | 353396736 | 0.998813396465 | 0.118660353550 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 66–1536 |
| R19s | 503 | sweep_sharadar_short peak_bytes | bytes | 8 | 1313501184 | 1310265344 | 0.997536477287 | 0.246352271274 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 80–1550 |
| R19s | 504 | run_sharadar_long_unscheduled peak_bytes | bytes | 8 | 1593329664 | 1562863616 | 0.980879005338 | 1.91209946619 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 101–1585 |
| R19s | 505 | read_full_unscheduled peak_bytes | bytes | 8 | 3372638208 | 3372185600 | 0.999865800014 | 0.0134199985912 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 136–1615 |
| R19s | 506 | read_history_unscheduled peak_bytes | bytes | 8 | 1242404864 | 1248247808 | 1.00470293072 | 0.470293071873 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 168–1647 |
| R19s | 507 | read_point_unscheduled peak_bytes | bytes | 8 | 1236801536 | 1242124288 | 1.00430364278 | 0.430364277943 |  | Recomputed | `dev/audit/ws3_ws9/cut43_baseline/observations.csv` 200–1679 |
| W | 509 | dense_cost/run | seconds | 8 | 0.574301958084 | 0.561749935150 | 0.978143861853 | 2.18561381470 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 2–255 |
| W | 510 | dense_cost/sweep | seconds | 8 | 0.177528977394 | 0.180316925049 | 1.01570418360 | 1.57041835967 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 4–257 |
| W | 511 | dense_risk_features/run | seconds | 8 | 0.401098966599 | 0.409643411636 | 1.02130258552 | 2.13025855197 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 6–259 |
| W | 512 | dense_risk_features/sweep | seconds | 8 | 0.144811391830 | 0.143702864647 | 0.992345027767 | 0.765497223334 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 8–261 |
| W | 513 | dense_dividend_state/run | seconds | 8 | 0.421550512314 | 0.418739557266 | 0.993331866608 | 0.666813339208 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 10–263 |
| W | 514 | dense_dividend_state/sweep | seconds | 8 | 0.148468613625 | 0.142161488533 | 0.957518798502 | 4.24812014983 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 12–265 |
| W | 515 | avail_terminal_resume/run | seconds | 8 | 0.266939997673 | 0.265789508820 | 0.995690084425 | 0.430991557460 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 14–267 |
| W | 516 | avail_terminal_resume/sweep | seconds | 8 | 0.154093980789 | 0.155438423157 | 1.00872482079 | 0.872482079227 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 16–269 |
| W | 517 | avail_acquisition/run | seconds | 8 | 0.472235083580 | 0.477476358414 | 1.01109886795 | 1.10988679493 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 18–271 |
| W | 518 | avail_acquisition/sweep | seconds | 8 | 0.165865540504 | 0.166592001915 | 1.00437982120 | 0.437982119923 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 20–273 |
| W | 519 | avail_incomplete/run | seconds | 8 | 0.464776515961 | 0.454343438148 | 0.977552485003 | 2.24475149968 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 22–275 |
| W | 520 | avail_incomplete/sweep | seconds | 8 | 0.162840485573 | 0.165858030319 | 1.01853067888 | 1.85306788775 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 24–277 |
| W | 521 | walk_forward/run | seconds | 8 | 0.503037929535 | 0.513445973396 | 1.02069037591 | 2.06903759146 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 26–279 |
| W | 522 | walk_forward/sweep | seconds | 8 | 0.203395366669 | 0.188139557838 | 0.924994314865 | 7.50056851350 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 28–281 |
| W | 523 | timing_scale/run | seconds | 8 | 0.898400068283 | 0.902749419212 | 1.00484121839 | 0.484121838678 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 30–283 |
| W | 524 | timing_scale/sweep | seconds | 8 | 0.623794555664 | 0.625438451767 | 1.00263531653 | 0.263531652846 | <1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 32–285 |
| W | 525 | dense_scale_50x1260/run | seconds | 8 | 4.92432999611 | 4.89756202698 | 0.994564139862 | 0.543586013785 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 34–287 |
| W | 526 | dense_scale_50x1260/sweep | seconds | 8 | 3.86126863956 | 3.88703441620 | 1.00667287854 | 0.667287853795 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_ws1_timing/records/base_aa/raw.csv` 36–289 |
| C | 528 | dense_run_seeded wall | seconds | 8 | 4.77586650848 | 4.79574847221 | 1.00416300659 | 0.416300658625 | ≥1.5 s | Recomputed | `dev/bench/timing/records/clock-probe/results.csv` 2–31 |
| C | 529 | timing_sweep_unseeded wall | seconds | 8 | 0.615583181381 | 0.622837066650 | 1.01178376130 | 1.17837612991 | <1.5 s | Recomputed | `dev/bench/timing/records/clock-probe/results.csv` 4–33 |
| C | 530 | dense_run_seeded cpu | CPU seconds | 8 | 4.855 | 4.905 | 1.01029866117 | 1.02986611740 |  | Recomputed | `dev/bench/timing/records/clock-probe/results.csv` 2–31 |
| C | 531 | timing_sweep_unseeded cpu | CPU seconds | 8 | 0.62 | 0.610000000000 | 0.983870967742 | 1.61290322581 |  | Recomputed | `dev/bench/timing/records/clock-probe/results.csv` 4–33 |
| S | 533 | open_validate | seconds | 6 | 0.237251996994 | 0.239047527313 | 1.00756803037 | 0.756803037261 | <1.5 s | Recomputed | `dev/bench/v0_2_2_pre_cran_removal/schema_validation/aa.csv` 2–35 |
| S | 534 | db_init | seconds | 6 | 0.0650594234467 | 0.0639920234680 | 0.983593460838 | 1.64065391620 | <1.5 s | Recomputed | `dev/bench/v0_2_2_pre_cran_removal/schema_validation/aa.csv` 3–36 |
| S | 535 | small_snapshot | seconds | 6 | 0.205254435539 | 0.209617137909 | 1.02125509424 | 2.12550942357 | <1.5 s | Recomputed | `dev/bench/v0_2_2_pre_cran_removal/schema_validation/aa.csv` 4–37 |
| H | 537 | 500x1260/run/heap | bytes | 8 | 270628344 | 270628344 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 2–17 |
| H | 538 | 500x1260/run/heap_extra | bytes | 2 | 279016976 | 279017048 | 1.00000025805 | 0.0000258048814922 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 18–21 |
| H | 539 | 500x1260/sweep/heap | bytes | 8 | 288019360 | 288019360 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 22–37 |
| H | 540 | 500x1260/sweep/heap_extra | bytes | 2 | 288027520 | 288027520 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 38–41 |
| H | 541 | 1166x252/run/heap | bytes | 8 | 170175960 | 170175960 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 42–57 |
| H | 542 | 1166x252/run/heap_extra | bytes | 2 | 178564544 | 178564544 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 58–61 |
| H | 543 | 1166x252/sweep/heap | bytes | 8 | 190023912 | 190023912 | 1 | 0 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 62–77 |
| H | 544 | 1166x252/sweep/heap_extra | bytes | 2 | 198635824 | 198106392 | 0.997334660036 | 0.266533996405 |  | Recomputed | `dev/bench/v0_2_3_cut24_feature/records/aa-base-memory/memory_raw.csv` 78–81 |
| 38 | 546 | run_sharadar_long seconds | seconds | 12 | 16.9857064486 | 17.0466164351 | 1.00358595544 | 0.358595544321 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 2–113 |
| 38 | 547 | run_sharadar_short seconds | seconds | 12 | 9.11220443249 | 9.17598938942 | 1.00699994797 | 0.699994797139 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 4–115 |
| 38 | 548 | run_dense seconds | seconds | 12 | 1.74824500084 | 1.75083208084 | 1.00147981547 | 0.147981547242 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 6–117 |
| 38 | 549 | sweep_sharadar_short seconds | seconds | 12 | 9.46290111542 | 9.47624242306 | 1.00140985386 | 0.140985385743 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 8–119 |
| 38 | 550 | sweep_dense seconds | seconds | 12 | 2.26747953892 | 2.24423992634 | 0.989750905276 | 1.02490947241 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 10–121 |
| 38 | 551 | run_sharadar_long peak_bytes | bytes | 12 | 1997697024 | 2064486400 | 1.03343318591 | 3.34331859124 |  | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 2–113 |
| 38 | 552 | run_sharadar_short peak_bytes | bytes | 12 | 1858414592 | 1862451200 | 1.00217207076 | 0.217207076256 |  | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 4–115 |
| 38 | 553 | run_dense peak_bytes | bytes | 12 | 442820608 | 439556096 | 0.992627913107 | 0.737208689258 |  | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 6–117 |
| 38 | 554 | sweep_sharadar_short peak_bytes | bytes | 12 | 1432500224 | 1431801856 | 0.999512483148 | 0.0487516852214 |  | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 8–119 |
| 38 | 555 | sweep_dense peak_bytes | bytes | 12 | 309532672 | 308828160 | 0.997723949477 | 0.227605052303 |  | Recomputed | `dev/bench/v0_2_3_cut38_fact_intervals/evidence/paired-slots.csv` 10–121 |
| D1 | 557 | persistence off elapsed_s | seconds | 5 |  | 27 |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv` 2–11 |
| D1 | 558 | persistence on elapsed_s | seconds | 5 |  | 33.53 |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv` 14–23 |
| D1 | 559 | persistence off peak_rss_bytes | bytes | 5 |  | 1204015104 |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv` 2–11 |
| D1 | 560 | persistence on peak_rss_bytes | bytes | 5 |  | 1450119168 |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_2_durable_run_memory/evidence/current_tree_baseline/measurements.csv` 14–23 |
| 33a | 562 | tiny_bars (14.402509 ms noise) | seconds | 12 | 0.101091027260 | 0.0982909202576 | 0.972301132176 | 2.76988678240 | <1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 2–135 |
| 33a | 563 | tiny_facts (3.832102 ms noise) | seconds | 12 | 0.121010899544 | 0.119029641151 | 0.983627438522 | 1.63725614784 | <1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 4–137 |
| 33a | 564 | sharadar_default (52.716970 ms noise) | seconds | 12 | 9.87868547440 | 9.88227903843 | 1.00036376946 | 0.0363769455240 | ≥1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 6–139 |
| 33a | 565 | sharadar_one (88.585019 ms noise) | seconds | 12 | 10.1652904749 | 10.1336804628 | 0.996890397561 | 0.310960243906 | ≥1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 8–141 |
| 33a | 566 | sharadar_four (76.753855 ms noise) | seconds | 12 | 9.86728799343 | 9.84219241142 | 0.997456689009 | 0.254331099134 | ≥1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 10–143 |
| 33a | 567 | dense_default (2.761483 ms noise) | seconds | 12 | 0.171010971069 | 0.171278119087 | 1.00156216888 | 0.156216888433 | <1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-1/raw.csv` 12–145 |
| 33b | 568 | tiny_bars (2.663016 ms noise) | seconds | 12 | 0.0992094278336 | 0.0996035337448 | 1.00397246431 | 0.397246430970 | <1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/raw.csv` 2–91 |
| 33b | 569 | tiny_facts (2.321005 ms noise) | seconds | 12 | 0.119277477264 | 0.119982481003 | 1.00591061913 | 0.591061912586 | <1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/raw.csv` 4–93 |
| 33b | 570 | sharadar_default (39.858937 ms noise) | seconds | 12 | 9.78501844406 | 9.81299197674 | 1.00285881246 | 0.285881246281 | ≥1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/raw.csv` 6–95 |
| 33b | 571 | sharadar_one (26.849508 ms noise) | seconds | 12 | 10.0411781073 | 10.0483385324 | 1.00071310608 | 0.0713106082739 | ≥1.5 s | Recomputed | `<home>/ledgr-research/.scratch/ws14-cut33/f5930476-cold/aa/attempt-2/raw.csv` 8–97 |
| 33w | 573 | warm_dense_run (26.5 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` 255 |
| 33w | 574 | warm_dense_sweep (10.4 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` 256 |
| 33w | 575 | warm_sharadar_run (102.5 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` 257 |
| 33w | 576 | warm_sharadar_sweep (127.8 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut33_snapshot/evidence/README.md` 258 |
| 33w | 577 | warm_sharadar_run (82.9 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut33_snapshot/evidence/final-reprofile.md` 159-167 |
| 34 | 579 | run_sharadar_long (137.62283 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` 2 |
| 34 | 580 | run_sharadar_short (107.75018 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` 3 |
| 34 | 581 | run_dense (12.18104 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` 4 |
| 34 | 582 | sweep_sharadar_short (106.48596 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` 5 |
| 34 | 583 | sweep_dense (16.76261 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut34_publication/evidence/aggregates.csv` 6 |
| 35 | 585 | run_sharadar_long (57.11865 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` 2 |
| 35 | 586 | run_sharadar_short (141.23940 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` 3 |
| 35 | 587 | run_dense (12.61151 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` 4 |
| 35 | 588 | sweep_sharadar_short (103.06752 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` 5 |
| 35 | 589 | sweep_dense (11.11102 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut35_p1_valuation/evidence/aggregates.csv` 6 |
| 36 | 591 | run_sharadar_long (127.97654 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 2 |
| 36 | 592 | run_sharadar_short (53.83289 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 3 |
| 36 | 593 | run_dense (10.54263 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 4 |
| 36 | 594 | sweep_sharadar_short (72.25406 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 5 |
| 36 | 595 | sweep_dense (30.07162 ms noise) | seconds | 12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 6 |
| 36 | 596 | 11 slots before restart, allocation unknown | seconds | -/12 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut36_feature_inputs/evidence/aggregates.csv` 183-187 |
| 39 | 598 | run_sharadar_long | seconds | 12 | 16.497579 | 16.409414 | 0.994655882539 | 0.534411746111 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 2 |
| 39 | 599 | run_sharadar_long peak MiB | MiB | 12 | 1835.6855 | 1829.6367 | 0.996704882182 | 0.329511781838 |  | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 2 |
| 39 | 600 | run_sharadar_short | seconds | 12 | 8.750457 | 8.770654 | 1.00230810802 | 0.230810802224 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 3 |
| 39 | 601 | run_sharadar_short peak MiB | MiB | 12 | 1580.7188 | 1583.4746 | 1.00174338409 | 0.174338408577 |  | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 3 |
| 39 | 602 | run_dense | seconds | 12 | 1.733158 | 1.728585 | 0.997361463871 | 0.263853612885 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 4 |
| 39 | 603 | run_dense peak MiB | MiB | 12 | 410.8145 | 407.2461 | 0.991313841162 | 0.868615883811 |  | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 4 |
| 39 | 604 | sweep_sharadar_short | seconds | 12 | 9.519372 | 9.480539 | 0.995920634260 | 0.407936573967 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 5 |
| 39 | 605 | sweep_sharadar_short peak MiB | MiB | 12 | 1305.2227 | 1308.2500 | 1.00231937431 | 0.231937431061 |  | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 5 |
| 39 | 606 | sweep_dense | seconds | 12 | 2.229220 | 2.223747 | 0.997544881169 | 0.245511883080 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 6 |
| 39 | 607 | sweep_dense peak MiB | MiB | 12 | 294.9844 | 294.7734 | 0.999284707937 | 0.0715292062902 |  | Recomputed | `dev/bench/v0_2_3_cut39_quiet_pulses/evidence/aggregates.csv` 6 |
| 39c | 609 | run_sharadar_long (66.0 ms noise) | seconds | 12 | 13.860631 | 13.865667 | 1.00036333122 | 0.0363331222078 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/control-aa.log` 5 |
| 39c | 610 | run_sharadar_short (85.1 ms noise) | seconds | 12 | 8.441271 | 8.392906 | 0.994270412595 | 0.572958740455 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/control-aa.log` 6 |
| 39c | 611 | sweep_sharadar_short (61.2 ms noise) | seconds | 12 | 8.597190 | 8.595987 | 0.999860070558 | 0.0139929442062 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/control-aa.log` 8 |
| 39c | 612 | run_dense (16.0 ms noise) | seconds | 12 | 1.727077 | 1.718937 | 0.995286834345 | 0.471316565503 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/control-aa.log` 4 |
| 39c | 613 | sweep_dense (25.7 ms noise) | seconds | 12 | 2.217511 | 2.217613 | 1.00004599752 | 0.00459975170360 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/control-aa.log` 7 |
| 40 | 615 | run_dense | seconds | 12 | 1.727169 | 1.729800 | 1.00152330200 | 0.152330200461 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 2 |
| 40 | 616 | run_dense peak MiB | MiB | 12 | 404.1543 | 401.2891 | 0.992910628441 | 0.708937155933 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 2 |
| 40 | 617 | run_sharadar_long | seconds | 12 | 13.753047 | 13.748041 | 0.999636007933 | 0.0363992066631 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 3 |
| 40 | 618 | run_sharadar_long peak MiB | MiB | 12 | 1948.4043 | 1952.2168 | 1.00195672941 | 0.195672941186 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 3 |
| 40 | 619 | run_sharadar_short | seconds | 12 | 8.295216 | 8.309646 | 1.00173955687 | 0.173955687230 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 4 |
| 40 | 620 | run_sharadar_short peak MiB | MiB | 12 | 1658.6426 | 1665.1406 | 1.00391766135 | 0.391766134549 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 4 |
| 40 | 621 | sweep_dense | seconds | 12 | 2.208346 | 2.213200 | 1.00219802513 | 0.219802512831 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 5 |
| 40 | 622 | sweep_dense peak MiB | MiB | 12 | 295.5723 | 294.7754 | 0.997303874551 | 0.269612544883 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 5 |
| 40 | 623 | sweep_sharadar_short | seconds | 12 | 8.540501 | 8.574175 | 1.00394286003 | 0.394286002660 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 6 |
| 40 | 624 | sweep_sharadar_short peak MiB | MiB | 12 | 1244.4258 | 1241.6484 | 0.997768127276 | 0.223187272395 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 6 |
| 40 | 625 | run_dense | seconds | 12 | 1.715622 | 1.714524 | 0.999359998881 | 0.0640001119128 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 12 |
| 40 | 626 | run_dense peak MiB | MiB | 12 | 396.7812 | 406.8652 | 1.02541451057 | 2.54145105665 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 12 |
| 40 | 627 | run_sharadar_long | seconds | 12 | 13.695558 | 13.620414 | 0.994513257510 | 0.548674248979 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 13 |
| 40 | 628 | run_sharadar_long peak MiB | MiB | 12 | 1954.3555 | 1951.6875 | 0.998634844070 | 0.136515592992 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 13 |
| 40 | 629 | run_sharadar_short | seconds | 12 | 8.276333 | 8.278268 | 1.00023379920 | 0.0233799195852 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 14 |
| 40 | 630 | run_sharadar_short peak MiB | MiB | 12 | 1667.2031 | 1662.1738 | 0.996983390926 | 0.301660907420 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 14 |
| 40 | 631 | sweep_dense | seconds | 12 | 2.184003 | 2.185952 | 1.00089239804 | 0.0892398041578 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 15 |
| 40 | 632 | sweep_dense peak MiB | MiB | 12 | 294.2070 | 295.6055 | 1.00475345590 | 0.475345590010 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 15 |
| 40 | 633 | sweep_sharadar_short | seconds | 12 | 8.522059 | 8.555474 | 1.00392100078 | 0.392100078162 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 16 |
| 40 | 634 | sweep_sharadar_short peak MiB | MiB | 12 | 1242.2305 | 1242.6055 | 1.00030187634 | 0.0301876342595 |  | Recomputed | `dev/bench/v0_2_3_cut40_removals/evidence/aggregates.csv` 16 |
| 41 | 636 | run_sharadar_long | seconds | 12 | 12.8543175459 | 12.9163054228 | 1.00482233901 | 0.482233900561 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 2 |
| 41 | 637 | run_sharadar_long peak MiB | MiB | 12 | 1819.43554688 | 1822.99609375 | 1.00195695136 | 0.195695136391 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 2 |
| 41 | 638 | run_sharadar_short | seconds | 12 | 8.28356742859 | 8.26361942291 | 0.997591858116 | 0.240814188431 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 3 |
| 41 | 639 | run_sharadar_short peak MiB | MiB | 12 | 1637.88085938 | 1639.4375 | 1.00095039918 | 0.0950399179580 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 3 |
| 41 | 640 | run_dense | seconds | 12 | 1.74738645554 | 1.73643839359 | 0.993734607529 | 0.626539247135 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 4 |
| 41 | 641 | run_dense peak MiB | MiB | 12 | 418.310546875 | 406.078125 | 0.970757558072 | 2.92424419283 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 4 |
| 41 | 642 | sweep_sharadar_short | seconds | 12 | 8.33440303802 | 8.32260453701 | 0.998584361596 | 0.141563840396 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 5 |
| 41 | 643 | sweep_sharadar_short peak MiB | MiB | 12 | 1265.75 | 1269.14257812 | 1.00268029084 | 0.268029083547 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 5 |
| 41 | 644 | sweep_dense | seconds | 12 | 2.21334052086 | 2.20392847061 | 0.995747581469 | 0.425241853140 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 6 |
| 41 | 645 | sweep_dense peak MiB | MiB | 12 | 296.248046875 | 296.294921875 | 1.00015822889 | 0.0158228891277 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 6 |
| 41 | 646 | run_sharadar_long_unscheduled | seconds | 12 | 33.1836936474 | 33.0543235540 | 0.996101395622 | 0.389860437841 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 7 |
| 41 | 647 | run_sharadar_long_unscheduled peak MiB | MiB | 12 | 5503.84570312 | 5518.87304688 | 1.00273033522 | 0.273033521660 |  | Recomputed | `dev/bench/v0_2_3_cut41_reading_removals/evidence/aggregates.csv` 7 |
| 41p | 649 | run_sharadar_long | seconds | 12 | 12.869552 | 12.938933 | 1.00539109675 | 0.539109675302 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 4 |
| 41p | 650 | run_sharadar_short | seconds | 12 | 8.301827 | 8.278718 | 0.997216395861 | 0.278360413919 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 5 |
| 41p | 651 | run_dense | seconds | 12 | 1.721806 | 1.721824 | 1.00001045414 | 0.00104541394327 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 6 |
| 41p | 652 | sweep_sharadar_short | seconds | 12 | 8.336535 | 8.305169 | 0.996237525543 | 0.376247445731 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 7 |
| 41p | 653 | sweep_dense | seconds | 12 | 2.189150 | 2.190304 | 1.00052714524 | 0.0527145239020 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 8 |
| 41p | 654 | run_sharadar_long_unscheduled | seconds | 12 | 32.714880 | 32.965379 | 1.00765703558 | 0.765703557525 | ≥1.5 s | Recomputed | `<home>/ledgr-wt/quiet-shared/window41-aa.log` 9 |
| 43 | 656 | run_sharadar_long (54 ms noise) | seconds | 8 | 12.44 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 550 |
| 43 | 657 | run_sharadar_short (53 ms noise) | seconds | 8 | 8.16 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 551 |
| 43 | 658 | run_dense (10 ms noise) | seconds | 8 | 1.73 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 552 |
| 43 | 659 | sweep_sharadar_short (45 ms noise) | seconds | 8 | 7.79 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 553 |
| 43 | 660 | sweep_dense (10 ms noise) | seconds | 8 | 2.09 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 554 |
| 43 | 661 | run_sharadar_long_unscheduled (98 ms noise) | seconds | 8 | 31.30 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 555 |
| 43 | 662 | read_full_unscheduled first | seconds | 8 | 4.75 |  | 1.0040 | 0.4000 | ≥1.5 s | Published A/A ratio only | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 525, 541 |
| 43 | 663 | read_full_unscheduled later | seconds | 8 | 1.84 |  | 1.0003 | 0.0300 | ≥1.5 s | Published A/A ratio only | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 524, 539 |
| 43 | 664 | read_history_unscheduled first | seconds | 8 | 7.14 |  | 1.0009 | 0.0900 | ≥1.5 s | Published A/A ratio only | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 525, 542 |
| 43 | 665 | read_history_unscheduled later | seconds | 8 | 4.02 |  | 1.0155 | 1.5500 | ≥1.5 s | Published A/A ratio only | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 525, 540 |
| 43 | 666 | read_point_unscheduled first | seconds | 8 | 5.68 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 544 |
| 43 | 667 | read_point_unscheduled later | seconds | 8 | 2.53 |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 543 |
| 43 | 668 | read_full_scheduled first | seconds | 8 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 521-545 |
| 43 | 669 | read_full_scheduled later | seconds | 8 |  |  |  |  |  | A/A arm medians unavailable | `dev/bench/v0_2_3_cut43_diagnostic_records/README.md` 521-545 |
| 44 | 671 | run_rebalance_bars | seconds | 8 | 2.619964 | 2.601388 | 0.992909826242 | 0.709017375811 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` 2 |
| 44 | 672 | run_adjust_bars | seconds | 8 | 2.274975 | 2.295223 | 1.00890031759 | 0.890031758591 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` 3 |
| 44 | 673 | run_rebalance_sessions | seconds | 8 | 2.059978 | 2.054533 | 0.997356767888 | 0.264323211219 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` 4 |
| 44 | 674 | sweep_rebalance_bars | seconds | 8 | 3.292870 | 3.309239 | 1.00497104350 | 0.497104349701 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` 5 |
| 44 | 675 | run_rebalance_fractional | seconds | 8 | 2.611013 | 2.616903 | 1.00225582944 | 0.225582944244 | ≥1.5 s | Recomputed | `dev/bench/v0_2_3_cut44_precision/timing/record.csv` 6 |
| Exercise | 677 | run_10x7200 warm, 1 book | seconds | 0 | 12.5 | 3.4 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 95 |
| Exercise | 678 | run_1166x252 warm, 1 book | seconds | 0 | 12.5 | 2.5 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 96 |
| Exercise | 679 | run_500x1260 warm, 1 book | seconds | 0 | 23.9 | 3.3 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 97 |
| Exercise | 680 | run_20x23400 warm, 1 book | seconds | 0 | 45.4 | 11.2 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 98 |
| Exercise | 681 | book_12x90_cold cold | seconds | 0 | 1.5 | 1.6 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 99 |
| Exercise | 682 | books_12x90_n100 warm, 99 books | seconds | 0 | 58.8 | 87.3 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 100 |
| Exercise | 683 | sweeps_12x90_n100 warm, 99 sweeps | seconds | 0 | 33.0 | 31.6 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 101 |
| Exercise | 684 | grid_12x90_n100 first, 1 sweep of 100 | seconds | 0 | 14.7 | 5.6 |  |  |  | Single-call sizing on different builds | `dev/audit/ws3_ws9/protocol_draft/README.md` 102 |
| Cut43 gate session 1 |  | run_sharadar_long | seconds | 8 | 10.9239705801 | 10.9860949516 | 1.00568697719 | 0.568697719141 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 2–143 |
| Cut43 gate session 1 |  | run_sharadar_short | seconds | 8 | 7.48018538952 | 7.50712740421 | 1.00360178435 | 0.360178435309 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 4–145 |
| Cut43 gate session 1 |  | run_dense | seconds | 8 | 1.46251451969 | 1.47713899612 | 1.00999954273 | 0.999954272993 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 6–147 |
| Cut43 gate session 1 |  | sweep_sharadar_short | seconds | 8 | 7.92942261696 | 8.08468759060 | 1.01958086750 | 1.95808675033 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 8–149 |
| Cut43 gate session 1 |  | sweep_dense | seconds | 8 | 2.16772651672 | 2.16621649265 | 0.999303406560 | 0.0696593439758 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 10–151 |
| Cut43 gate session 1 |  | run_sharadar_long_unscheduled | seconds | 8 | 23.4994565248 | 23.7555249929 | 1.01089678256 | 1.08967825627 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 12–153 |
| Cut43 gate session 1 |  | read_full_unscheduled | seconds | 8 | 2.98535048962 | 3.00800800323 | 1.00758956568 | 0.758956567990 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 14–155 |
| Cut43 gate session 1 |  | read_history_unscheduled | seconds | 8 | 3.23494887352 | 3.66516494751 | 1.13299006903 | 13.2990069028 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 16–157 |
| Cut43 gate session 1 |  | read_point_unscheduled | seconds | 8 | 1.39057087898 | 1.57724606991 | 1.13424356410 | 13.4243564098 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 18–159 |
| Cut43 gate session 1 |  | read_full_scheduled | seconds | 8 | 0.742204070091 | 0.757009983063 | 1.01994857421 | 1.99485742104 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/raw.csv` 20–161 |
| Cut43 gate session 1 |  | read_full_unscheduled later_s | seconds | 8 | 2.24460363388 | 2.25873100758 | 1.00629392802 | 0.629392801568 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/read_cells_by_part.csv` 9 |
| Cut43 gate session 1 |  | read_history_unscheduled later_s | seconds | 8 | 2.23861849308 | 2.69702494144 | 1.20477202783 | 20.4772027829 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/read_cells_by_part.csv` 21 |
| Cut43 gate session 1 |  | read_point_unscheduled later_s | seconds | 8 | 0.677687704563 | 0.870849013329 | 1.28502997393 | 28.5029973932 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/read_cells_by_part.csv` 33 |
| Cut43 gate session 1 |  | read_full_scheduled later_s | seconds | 8 | 0.389622449875 | 0.396675586700 | 1.01810249083 | 1.81024908288 |  | Invalid A/B comparison (label defect) | `dev/audit/ws3_ws9/cut43_gate/read_cells_by_part.csv` 45 |
| Cut43 gate session 2 preliminary |  | run_sharadar_short | seconds | 8 | 7.48875558376 | 7.48341703415 | 0.999287124602 | 0.0712875397553 |  | A/B preliminary | `dev/audit/ws3_ws9/cut43_gate/session_2/prelim/raw.csv` 2–31 |
| Cut43 gate session 2 preliminary |  | read_point_unscheduled | seconds | 8 | 1.41125595570 | 1.61037206650 | 1.14109142285 | 14.1091422855 |  | A/B preliminary | `dev/audit/ws3_ws9/cut43_gate/session_2/prelim/raw.csv` 4–33 |
| Cut43 gate session 2 |  | run_sharadar_long | seconds | 8 | 10.9382464886 | 11.0078175068 | 1.00636034471 | 0.636034471263 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 2–143 |
| Cut43 gate session 2 |  | run_sharadar_short | seconds | 8 | 7.48643696308 | 7.46205294132 | 0.996742906956 | 0.325709304430 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 4–145 |
| Cut43 gate session 2 |  | run_dense | seconds | 8 | 1.48747754097 | 1.47806847095 | 0.993674479274 | 0.632552072606 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 6–147 |
| Cut43 gate session 2 |  | sweep_sharadar_short | seconds | 8 | 7.93702995777 | 8.04380559921 | 1.01345284596 | 1.34528459650 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 8–149 |
| Cut43 gate session 2 |  | sweep_dense | seconds | 8 | 2.20226049423 | 2.19490993023 | 0.996662264059 | 0.333773594098 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 10–151 |
| Cut43 gate session 2 |  | run_sharadar_long_unscheduled | seconds | 8 | 23.7690500021 | 23.9587795734 | 1.00798221096 | 0.798221095608 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 12–153 |
| Cut43 gate session 2 |  | read_full_unscheduled | seconds | 8 | 2.95890855789 | 2.99436056614 | 1.01198144774 | 1.19814477378 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 14–155 |
| Cut43 gate session 2 |  | read_history_unscheduled | seconds | 8 | 3.27665293217 | 3.70375514030 | 1.13034710022 | 13.0347100221 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 16–157 |
| Cut43 gate session 2 |  | read_point_unscheduled | seconds | 8 | 1.40230357647 | 1.61238193512 | 1.14980947220 | 14.9809472197 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 18–159 |
| Cut43 gate session 2 |  | read_full_scheduled | seconds | 8 | 0.754925131798 | 0.768461585045 | 1.01793085523 | 1.79308552291 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/raw.csv` 20–161 |
| Cut43 gate session 2 |  | read_full_unscheduled later_s | seconds | 8 | 2.21790957451 | 2.22969353199 | 1.00531309194 | 0.531309193883 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/read_cells_by_part.csv` 9 |
| Cut43 gate session 2 |  | read_history_unscheduled later_s | seconds | 8 | 2.30820250511 | 2.70916259289 | 1.17371096639 | 17.3710966385 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/read_cells_by_part.csv` 21 |
| Cut43 gate session 2 |  | read_point_unscheduled later_s | seconds | 8 | 0.684566974640 | 0.881596982479 | 1.28781699255 | 28.7816992549 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/read_cells_by_part.csv` 33 |
| Cut43 gate session 2 |  | read_full_scheduled later_s | seconds | 8 | 0.391528010368 | 0.403212666512 | 1.02984372978 | 2.98437297812 |  | Valid A/B comparison | `dev/audit/ws3_ws9/cut43_gate/session_2/window/read_cells_by_part.csv` 45 |
| Cut52 WS90 attempt 2 |  | fold_schur | seconds | 12 | 3.06500422955 | 3.08563327789 | 1.00673051220 | 0.673051219591 |  | A/B comparison: speed-certification failure | `dev/bench/timing/records/cut52-helpers-1/ws90-final/attempt-2/raw.csv` 48–621 |
