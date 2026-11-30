#!/bin/sh
# Cut 29: the current fault-run driver (run 2, or any rerun), two phases.
#   sh run_driver.sh <runs dir> <faults dir> <summary out dir>
# 1. The clean jobs of <runs>/jobs_clean.txt (plan_runs.R), 8 at a time.
# 2. check_clean.R must accept them (status ok, bound installed, only listed exclusions failing);
#    otherwise the driver stops and no fault job starts.
# 3. The fault jobs of <runs>/jobs_faults.txt, 8 at a time.
# 4. summary.R (which fails closed on incomplete or unqualified records).
# A supplemental run (plan_runs.R --minus) is joined with combine.R --added=<runs>/selection_added.csv
# before summary.R; see evidence/ldg3294/README.md.
set -e
runs="$1"; faults="$2"; out="$3"
rscript="C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
here="C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut"
cd "$runs"
date > started.txt
xargs -P 8 -d '\n' -I{} sh -c '{}' < jobs_clean.txt
"$rscript" "$here/check_clean.R" --runs="$runs" > check_clean.log 2>&1 || { cat check_clean.log; echo CLEAN_GATE_FAILED; exit 1; }
xargs -P 8 -d '\n' -I{} sh -c '{}' < jobs_faults.txt
date > finished.txt
"$rscript" "$here/summary.R" --runs="$runs" --faults="$faults" --out="$out" > summary.log 2>&1 || { cat summary.log; echo SUMMARY_FAILED; exit 1; }
echo RUN_DONE
