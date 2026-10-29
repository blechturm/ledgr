# Native speed diagnosis,2026-10-29

Source product891c23c8, common normalized500x1260 fixture. Full native outputs,
profiles and sealed snapshot are retained at the absolute directories below;
these compact CSVs are direct copies, not replacement timing samples.

- First fork exposing cached durable reuse: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-speed-diagnosis-20261029-1
- Fresh-ID profile and native controls: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-speed-diagnosis-20261029-fresh-1
- Independent scratch rerun/diff: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-speed-diagnosis-20261029-fresh-scratch

The completed diagnostic runner is archived at commit **7c6984e1**. Run the
commands below from that source checkout with the pinned Python environment;
the current maintained suite retains its lifecycle and financial corruption
checks. No compatibility adapter is restored on a current product.

Historical commands:

```powershell
& 'C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-python/Scripts/python.exe' 'C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/suite/python/diagnose.py' --out '<new-absolute-directory>'
& 'C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-python/Scripts/python.exe' 'C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/suite/python/diagnose.py' --out '<new-scratch-directory>' --check '<recorded-absolute-directory>'
```

Checker reexecutes all three native adapters, compares their financial.csv
controls exactly, and writes diff.csv. These deterministic controls must also
match the frozen headline native financial controls. The shared changed-fill
fork leaves equity unchanged and must be detected. The ledgr lifecycle fork
actually reopens diagnostic_fresh; the new fresh-book assertion rejects its
repeated native run ID despite unchanged financial outputs. Two distinct fresh
IDs each have1260 native state rows and equal snapshot/config identities.
Package scope is checked before and after each R probe. No R/src/namespace,
test, fixture or product behavior is changed. No helper is demoted/deleted.
The former durable warm fresh-execution claim is demoted to invalid cached
result access. The extra terminal replay inside the timed adapter is identified,
not silently removed. Original measured records stay untouched.

R profiles use20ms sampling and top-level elapsed timers; Python uses cProfile.
Profiling overhead and different CPU/elapsed clocks prohibit treating these
single profiles as replacement benchmark medians. Inclusive rows overlap.
The original1ms cached-result profile is not used for CPU-share estimates.
