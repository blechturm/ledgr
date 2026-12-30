# Cut 65 read-cost record: independent recomputation (2026-12-30)

Role: record. Release lead. A fresh Codex session (Sol, medium), verbatim, local home prefix redacted. Subject: `plan/m1-v0.3.0` at `75021d7e5` (`dev/audit/m1/read-cost-65.md` and the record under `dev/bench/timing/records/cut65-retained-1/report65/`). Verdict HOLDS WITH LIMITS, three corrections for M1.

HOLDS WITH LIMITS

1. **Integrity.** All 96 slots succeeded and matched `plan.csv`, with six cells and eight pairs each. Base ran first in odd pairs, candidate first in even pairs. The pins were `1c07054f8` (accepted Cut 64 product) and `da41a0869` (Cut 65), with no overlay. All six frozen harness files were byte-identical to the shared files at `75021d7e5` and the recorded harness pin `14dfcff94`. All four protocol copies matched too. `checker.txt` records `CHECK PASS` with the report-only placeholder bound of 1000.
2. **Statistics.** The published timing and memory tables recompute at their stated precision. There were 36 base and 38 candidate batches under three seconds. The assessment correctly labels all six headline ratios as candidate median divided by base median. Reopen’s separately quoted 1.090 is correctly labeled the median of the eight paired ratios.

| Cell | Base median (ms) | Candidate median (ms) | Ratio of medians | Median paired ratio | Pairs slower of 8 |
|---|---:|---:|---:|---:|---:|
| Reopen | 187.98 | 209.32 | 1.114 | 1.090 | 8 |
| Long | 12.28 | 8.94 | 0.728 | 0.726 | 0 |
| Trades | 2.59 | 3.57 | 1.382 | 1.349 | 8 |
| Panel | 446.09 | 411.36 | 0.922 | 0.939 | 0 |
| Filter | 610.26 | 581.76 | 0.953 | 0.947 | 1 |
| Subset save | 322.84 | 331.46 | 1.027 | 1.004 | 4 |

In table order, median paired differences (candidate minus base, ms) were **+16.51, −3.36, +0.92, −27.06, −33.14, +1.17**. Paired ratio ranges were 1.043–2.071, 0.698–0.774, 1.299–1.461, 0.886–0.987, 0.869–1.044 and 0.958–1.605. All twelve arm min/max values match the assessment.
3. **Output equality.** `compare.R` uses `identical()` on one result per cell per arm, using private copies of the same closed, all-DONE control. It verifies all 34,048 candidate trade statuses are `DONE` before removing the column, and reopens the subset-save destination before excluding its creation timestamp. Readiness and hand-back report the pre-run passes. The committed attempt corroborates equality with identical post-clock work digests within each cell. It contains no standalone pre-run comparison log.
4. **Flagged cells.** Both were slower in 8/8 pairs. Reopen pair 6 was 204.34 → 423.24 ms/call (2.452 → 5.079 s/batch), a ratio of 2.071. The ratio of medians is **1.114 with it, 1.124 without**. The median paired ratio is **1.090 with it, 1.078 without**. The table retains it. A warm reopen calls `ledgr_sweep_open()` on the prepared format-137 control with 128 owners, 1,024 daily marks, 131,072 history rows and 34,048 trades. The committed files give no on-disk byte size. Reopen allocated 30.9 MiB more in R, and the post-call process high-water mark was 217.1 → 253.0 MiB. Trades exported all 34,048 rows.
5. **Unflagged cells.** None was slower in a majority. Save’s typical relative increase was smaller (+2.7% by arm medians, +0.4% by paired ratios), but its +1.17 ms median paired difference exceeded trades’ +0.92 ms, and one save pair reached 1.605 (+192.79 ms). Filter’s sole slower pair added 25.49 ms. Save rose from 5,959 to 6,147 R allocations, 33.1 to 45.4 MiB allocated, and 233.0 to 265.6 MiB post-call high-water.
6. **Strength of evidence.** One attempt on one control supports a descriptive release judgment. The two retained-child queries, owner/endpoint/sequence/count checks and trade status behavior come from code inspection. Timing measured the full paths and isolated neither individual check costs nor the outlier’s cause. Memory is one observation per arm and cell. The separate correctness total reconciles as 4,186 + 541 = 4,727 across 14 reported topics. The timing record does not verify that replay.
7. **Post-measurement edit.** `origin/fix/m1-ws127` resolves to `661c93258`, a descendant of the measured pin. Its production diff is inside the refusal at `da41a0869:R/sweep-persistence.R:454`, entered for a missing owner or nonconsecutive pulse indexes. Valid stores bypass that branch in timed reopen, in setup for the other cells, and in the untimed subset-save comparison. The edit leaves the timed valid-store path intact. The corrected pin has no measurement here.

**Numbered corrections**

1. **Wording.** Label +21.35 ms for reopen and +0.99 ms for trades as differences of arm medians. Call them observed costs of the measured paths. Attribute check coverage to the code.
2. **Substance.** `host.csv` shows High performance before, during and after the runner and zero foreign R observations, as does `raw.csv` for the slots. Balanced restoration is reported in `slot-released.md` only. Non-R activity was present, including 170.859 CPU-seconds for `python.exe` between the pre-slot snapshots for the two reopen pair-6 arms. That observation does not establish causation.
3. **Wording.** Qualify “outputs matched before timing” as a reported pre-run check corroborated by the committed post-clock digests. The harness’s `mode=gate` and `CHECK PASS` are mechanical. The protocol is descriptive and sets no release threshold.