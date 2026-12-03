#!/bin/sh
# Cut 29 LDG-3294: local before-times (fast lane, then complete suite) on the installed release head,
# High performance plan and P-core affinity; Balanced restored at the end.
mkdir -p C:/Users/maxth/ledgr-wt/cut29-scratch/times
cd C:/Users/maxth/ledgr-wt/cut29-scratch/times
powercfg //setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
export LEDGR_INTERNAL_DEBUG=0
powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/maxth/ledgr-wt/cut29-tests/dev/bench/v0_2_3_lean_tuning_profile/pcore.ps1 C:/Users/maxth/ledgr-wt/cut29-scratch/times/fast.log C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut/local_times.R --lib=C:/Users/maxth/ledgr-wt/cut29-lib --repo=C:/Users/maxth/ledgr-wt/cut29-tests --what=fast --out=C:/Users/maxth/ledgr-wt/cut29-scratch/times
powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/maxth/ledgr-wt/cut29-tests/dev/bench/v0_2_3_lean_tuning_profile/pcore.ps1 C:/Users/maxth/ledgr-wt/cut29-scratch/times/full.log C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut/local_times.R --lib=C:/Users/maxth/ledgr-wt/cut29-lib --repo=C:/Users/maxth/ledgr-wt/cut29-tests --what=full --out=C:/Users/maxth/ledgr-wt/cut29-scratch/times
powercfg //setactive 381b4222-f694-41f0-9685-ff5bb260df2e
echo TIMES_DONE
