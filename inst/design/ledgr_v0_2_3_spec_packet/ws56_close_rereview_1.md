PASS_WITH_PATCHES

Type 1 close re-review 1 of WS56 at `4a7517d6e543e8b160249bc9fde5bf9246180537`, limited to the two round-1 findings and `2d621b40..4a7517d6`. The direction and inputs remain suitable; no NEEDS_TYPE_2 concern. The test fix is accepted as-is. The remaining corrections are record text only; exact replacements follow.

1. **Correct the old expectation-count attribution.** In `dev/test_cut/evidence/ldg3311/close_record.md:23`, replace the paragraph beginning `The old expectation count` with:

   > The old expectation count is Cut 29's final close record
   > (dev/test_cut/evidence/ldg3299/README.md, Budgets; 20,544 expectations).
   > The WS52 close review, finding 2, corrected the earlier recorded 20,545
   > to 20,544 using the final debug-off censuses at d9dab692. The new count
   > is the per-test timing run of 2026-12-05
   > (dev/test_cut/evidence/ldg3311/timing/summary.txt) and the WS56 close
   > review's run at 2d621b40 (613 tests, 7,965 expectations, 4 disposition skips).

   WS52 did not recount 20,545 on its run: its table labels that count `Recorded` and 20,544 `Final`. The close budgets are LDG-3299's record, rather than LDG-3298's.

2. **Correct and identify the local coverage run.** At `close_record.md:43`, replace the coverage introduction through `least covered files:` with:

   > tools/check-coverage.R, local cov-fix run of 2026-12-04, recorded by
   > df7934b0 (the suite before the campaign-miss tests): 82.70 % total.
   > Source: C:/Users/maxth/ledgr-wt/cut30-ldg3306/coverage.html and the
   > LDG-3311 coverage-tool-fix evidence. The 15 least covered files:

   The saved HTML reports 82.70% and reproduces all 15 table entries after rounding. Its last-write time is 2026-12-04 18:08:57 UTC, the evidence bullet dates the fix 2026-12-04, and df7934b0 was committed that evening. The record's 2026-12-05 date is incorrect. The table itself is accepted as-is.

3. **Keep the separate CI record separate in the wording.** At `close_record.md:38`, replace the sentence beginning `Hosted CI job times` with:

   > Hosted CI job times are being recorded separately under LDG-3311.

   At `close_record.md:65`, replace the final paragraph with:

   > Final hosted coverage is being recorded separately with LDG-3311's
   > full-tier CI results; this record reports the local coverage run above.

   At this reviewed commit, LDG-3311 contains neither hosted job-time measurements nor final hosted coverage. The briefs explicitly assign those results to a separate record. This requests truthful wording, not another CI run or a wait for CI.

Accepted as-is: exactly the two requested message assertions are removed; their inputs and refusal-class assertions remain. The only other changes are the close record, its LDG-3311 evidence pointer and an exact copy of the prior review. Both saved sizing faults still reach their intended new tests and fail a class assertion. The size table reproduces from the named Git blobs, including its explicit historical 2d621b40 scope and byte convention. The metadata/control-plane/tool counts also reproduce. Timing CSVs agree with the saved raw RDS: 900.95 s off, 915.03 s on; median 1.03 s; slowest 20 total 186.52 s, 20.8%. Previously accepted work remains accepted; no product or test correction is requested.

Checked:

- The complete four-file correction diff, the prior findings, retained class assertions and saved targeted-fault outcomes.
- Named Git-blob size counts, Cut 29/WS52 expectation sources, timing CSVs/raw RDS, local coverage HTML and LDG-3311 pointers.
- `run_tests.R ... 0 test-strategy-outputs.R` and then debug `1`: each **24 tests, 238 expectations, 0 failed, 0 errors, 0 skipped** (23.0 s and 23.3 s). No whole-suite run, installation or product edit; only this report was written.
