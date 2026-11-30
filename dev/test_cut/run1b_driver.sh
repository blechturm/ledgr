#!/bin/sh
# HISTORICAL: ran 2026-11-30 06:46 to 08:27 (run 1, supplemental) with the jobs.txt of that plan and
# the combine.R of that commit; kept as the record of what ran. A current supplemental run uses
# run_driver.sh with the earlier runs dir as its fourth argument (it combines, then summarises).
# Cut 29 run 1, supplemental: the files the corrected trace adds (plan_runs.R --minus), 8 at a time;
# then run 1 and this run are combined (combine.R) and summarised (summary.R).
cd C:/Users/maxth/ledgr-wt/cut29-scratch
date > run1b/started.txt
xargs -P 8 -d '\n' -I{} sh -c '{}' < run1b/jobs.txt
date > run1b/finished.txt
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut/combine.R --a=C:/Users/maxth/ledgr-wt/cut29-scratch/run1 --b=C:/Users/maxth/ledgr-wt/cut29-scratch/run1b --selection=C:/Users/maxth/ledgr-wt/cut29-scratch/run1b/selection.csv --out=C:/Users/maxth/ledgr-wt/cut29-scratch/run1c > run1c_combine.log 2>&1
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut/summary.R --runs=C:/Users/maxth/ledgr-wt/cut29-scratch/run1c --faults=C:/Users/maxth/ledgr-wt/cut29-scratch/faults --out=C:/Users/maxth/ledgr-wt/cut29-scratch/run1c_summary > run1c_summary.log 2>&1
echo RUN1B_DONE
