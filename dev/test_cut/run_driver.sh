#!/bin/sh
# Cut 29: the current fault-run driver (run 2, or any rerun), two phases.
#   sh run_driver.sh <runs dir> <faults dir> <summary out dir> [<earlier runs dir>]
# 1. The clean jobs of <runs>/jobs_clean.txt (plan_runs.R), 8 at a time.
# 2. check_clean.R must accept them (status ok, bound installed, only listed exclusions failing);
#    otherwise the driver stops and no fault job starts.
# 3. The fault jobs of <runs>/jobs_faults.txt, 8 at a time.
# 4. A supplemental run (plan_runs.R --minus, so <runs>/selection_added.csv exists) needs the
#    earlier runs dir: combine.R joins the earlier records with these into <runs>/combined, and
#    summary.R reads that. An ordinary run is summarised from <runs> directly. A supplemental plan
#    without the earlier dir, or an earlier dir without a supplemental plan, refuses before any job.
# 5. summary.R (which fails closed on incomplete, unqualified or mismatched records).
# Any failing step stops the driver with a nonzero exit.
set -e
runs="$1"; faults="$2"; out="$3"; earlier="${4:-}"
rscript="C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
here="$(cd "$(dirname "$0")" && pwd -W)"
if [ -f "$runs/selection_added.csv" ] && [ -z "$earlier" ]; then echo "SUPPLEMENTAL_PLAN_NEEDS_EARLIER_RUNS"; exit 1; fi
if [ ! -f "$runs/selection_added.csv" ] && [ -n "$earlier" ]; then echo "EARLIER_RUNS_GIVEN_BUT_NO_SUPPLEMENTAL_PLAN"; exit 1; fi
cd "$runs"
date > started.txt
xargs -P 8 -d '\n' -I{} sh -c '{}' < jobs_clean.txt
"$rscript" "$here/check_clean.R" --runs="$runs" > check_clean.log 2>&1 || { cat check_clean.log; echo CLEAN_GATE_FAILED; exit 1; }
xargs -P 8 -d '\n' -I{} sh -c '{}' < jobs_faults.txt
date > finished.txt
summarise="$runs"
if [ -n "$earlier" ]; then
  summarise="$runs/combined"
  "$rscript" "$here/combine.R" --a="$earlier" --b="$runs" --selection="$runs/selection.csv" --added="$runs/selection_added.csv" --out="$summarise" > combine.log 2>&1 || { cat combine.log; echo COMBINE_FAILED; exit 1; }
fi
"$rscript" "$here/summary.R" --runs="$summarise" --faults="$faults" --out="$out" > summary.log 2>&1 || { cat summary.log; echo SUMMARY_FAILED; exit 1; }
echo RUN_DONE
