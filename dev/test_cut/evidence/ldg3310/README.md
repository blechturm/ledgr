# LDG-3310: the fault campaign records (Cut 30)

Registered faults: dev/test_cut/evidence/ldg3294/ (faults.csv, sites.csv); library: run 2's installed build (ledgr-wt/run2-lib, product identical to every Cut 30 commit). Every job ran the complete tests/testthat file list (all_files.txt) in a fresh R process.

- `run3/`: run 3: the frozen WS55 tree 1e3ffbe4, all 127 jobs and 5 clean conditions. `summary/fault_outcomes.csv` holds the outcome per job; `summary.log` the totals; `check_clean.log` and `clean_*_meta.csv` the clean gate; `summary/block_by_fault.csv` and `summary/failing_blocks.csv` the detecting blocks (per-block job files were not kept).
- `run3b/`: rerun 3b: the 37 missed or unreached faults on 3e700923 (gap fixes merged). `summary/fault_outcomes.csv` holds the outcome per job; `summary.log` the totals; `check_clean.log` and `clean_*_meta.csv` the clean gate; `summary/block_by_fault.csv` and `summary/failing_blocks.csv` the detecting blocks (per-block job files were not kept).
- `run3c/`: confirmation 3c: the same faults on 125dd61e (miss bundles M1-M4 merged). `summary/fault_outcomes.csv` holds the outcome per job; `summary.log` the totals; `check_clean.log` and `clean_*_meta.csv` the clean gate; `summary/block_by_fault.csv` and `summary/failing_blocks.csv` the detecting blocks (per-block job files were not kept).
- `faults_rerun/`: the registrations of the 37 faults rerun in 3b and 3c (rows unchanged).

Outcome and dispositions: LDG-3310 evidence in tickets.yml. Run 3: 85 of 123 product jobs detected. After the gap fixes and the miss bundles, every product fault is detected except ten that the maintainer retired as unobservable (2026-12-05). The campaign tools that produced these records were deleted after filing (LDG-3311); git history and the tag pre-test-rebuild keep them.
