REPEAT CLEAN

Detached integration `5bec69a3e`, store schema 137. The four topic files passed **1,580 expectations**, with **0 failures, 0 skips, 0 warnings and 0 errors** on the native Windows locale rerun.

| Topic file | Passed | Failed | Skipped | Warnings | Errors |
| --- | ---: | ---: | ---: | ---: | ---: |
| `test-result-reads-and-explanations.R` | 846 | 0 | 0 | 0 | 0 |
| `test-snapshot-identity-and-verification.R` | 351 | 0 | 0 | 0 | 0 |
| `test-snapshot-point-in-time-facts.R` | 257 | 0 | 0 | 0 | 0 |
| `test-context-inspection.R` | 126 | 0 | 0 | 0 | 0 |

The initial inherited-locale run also passed 1,580 expectations. It emitted four R startup locale warnings and seven encoding warnings in the reconciliation witness. Both runs are logged.

| Captures at 48, 80 and 120 columns | Byte-identical files | (a) Cut 64 | (b) Run-specific | (c) Unexplained |
| --- | ---: | ---: | ---: | ---: |
| Explanation, 22 cases | 3/3 | 0 | 0 | 0 |
| Snapshot, 7 cases | 3/3 | 0 | 0 | 0 |
| Pulse, 2 cases | 3/3 | 0 | 0 | 0 |

All 93 case-width outputs were regenerated from fresh stores using the original S3 capture scripts. The wrapper retained the committed case inventory, snapshot-path redaction and final-separator convention. `comparison.txt` records all nine byte checks. There are no differing lines.

The existing membership fixture produced one clean explanation row and called the R view’s membership proof once. With the whole-trace state marker held constant, changing one stored header digest made the same read refuse at that pulse with `ledgr_diagnostic_corrupt` in the reconstructing SQL. The topics also passed the incomplete-prefix withheld-rate assertions.

The Cut 58 replay reproduced 15 WS135 cases at both widths on each build. All six 80-column explanation gates passed on each build, with required evidence by line 4. The copied-store explanation also matched the author value without TTR. The four replay CSVs record the rows.

Commands from the worktree root follow. The runner invoked R 4.6.1 with `--vanilla` sequentially, set debug before loading ledgr, and set all three temp variables to `E:/ledgr-tmp/ws135-repeat`. It reused the q11 install from `ab5e0794`, which differs from this integration only in five design and audit files.

```powershell
$wt = '<home>/ledgr-wt/ws135-repeat'
$ev = "$wt/dev/audit/ws135/repeat_cut64"
$lib = '<home>/AppData/Local/R/win-library/4.6'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla "$ev/topics.R" E:/ledgr-tmp/q11/libC
& ([ScriptBlock]::Create((Get-Content -Raw -LiteralPath "$ev/run.ps1"))) -Dependencies $lib -Steps capture,proof,replay,topics
python "$ev/compare.py"
```

All requested repeat checks completed. Evidence is under `dev/audit/ws135/repeat_cut64/`. Wall time was about **10m 50s**.
