# Final correctness batch on the patched build (LDG-3292 / LDG-3293)

Build: git archive of `bc3791bd` (contains the close review C1 fix `b2949cae`),
installed into `cut28-lib-final2`, driven by `final2_driver.sh` from a neutral
working directory (never a ledgr source tree; see the 2026-11-29 worker
source-path finding).

- LTB-0570: fails on the pre-fix build `aeeb87d7` (cut28-lib-final), passes on
  the patched build (`ltb0570_*.log`).
- Full suite on the installed build (`run_file.R`): 236 files, 1,369 blocks,
  0 failing with `LEDGR_INTERNAL_DEBUG=0` (3 skipped) and `=1` (1 skipped)
  (`final2_d0.csv`, `final2_d1.csv`, `*_summary.txt`).
- R CMD build (vignettes built) and R CMD check --no-manual --no-build-vignettes:
  Status: OK (`check6_check.log`).
- The O1/O4 reruns, switch_check and the installed probes on the same build are
  in `../o1_final2`, `../o4_final2`, `../switch_check_final2` and
  `../probes_final2` (commit `212d2d09`).
