#!/bin/sh
# HISTORICAL: ran 2026-11-29 21:35 to 2026-11-30 05:11 (run 1, first pass) with the jobs.txt of that plan;
# kept as the record of what ran. Current runs use run_driver.sh (clean phase gated by check_clean.R).
# Cut 29 run 1: every job of run1/jobs.txt, 8 at a time, then the summary.
cd C:/Users/maxth/ledgr-wt/cut29-scratch
date > run1/started.txt
xargs -P 8 -d '\n' -I{} sh -c '{}' < run1/jobs.txt
date > run1/finished.txt
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut/summary.R --runs=C:/Users/maxth/ledgr-wt/cut29-scratch/run1 --faults=C:/Users/maxth/ledgr-wt/cut29-scratch/faults --out=C:/Users/maxth/ledgr-wt/cut29-scratch/run1_summary > run1_summary.log 2>&1
echo RUN1_DONE
