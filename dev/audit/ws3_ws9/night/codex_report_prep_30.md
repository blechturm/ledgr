# Verified-opening preparation 30 closing report
2026-12-30; preparation on a shared host, never measurement or registration.

1. Done: the pair checker now binds each session to its own directory ordinal; all other checks remain.
   Before fixing, real shared-checker-valid calibration 1/comparison 2 refused (exit 2); matching ordinals passed.
   `measure/verified-open-pairs-selftest.R` exercises the real shared checker, redirecting only the unregistered draft path.
   After fixing: matching/separate ordinals pass (0); wrong ordinal, other protocol, other build, other work, missing calibration and unapproved comparison refuse (2); tiny noise 5.1 ms misses (1).
   Local evidence: `E:/ledgr-tmp/night-prep/30/pairs-before-replay/` and `pairs-after/`; synthetic records confer no approval.
2. Done: `measure/verified-open-inputs.R` (87 lines) builds all three fixtures using exported ledgr APIs and DBI, copying the historical recipes without sourcing history.
   Final registry: `E:/ledgr-tmp/night-prep/30/inputs.csv`, ASCII without BOM; six rows, required seven workload columns plus writer build, live counts and build seconds.
   Stores: `base-final/` (be7c1d873846ff886f0a34719b5d038ce62e952c, schema 134), `candidate-qualified/` (5bec69a3e7e5846789bbb221d46d12dae865450d, schema 137), below that local root.
   Both arms: tiny_bars 128 bars/2 instruments; tiny_facts 128/2 plus 88 sessions/1 family; large_facts 2/1 plus 800000 lifetime rows/1 family. Every store was sealed and force-verified; registry carries each root.
   The local `README.md` describes roots, counts, recipes and excluded trials (re-keying constructor trial, active-file parse error, schema assertion, BOM import); no trial store enters the final registry.
3. Done for public inputs: six fresh `run_workloads.R --one` calls, one per cell/arm; `public/readiness.csv`, `public/labels.csv` and per-slot sidecars retain results.
   All three labels equal across arms: `tiny_bars:tiny_bars`, `tiny_facts:tiny_facts`, `large_facts:large_facts`. No private cell was run.
4. Sizing only, seconds below are cold open / whole workload call (call excludes package/process startup), single shared-host observations:

| Cell | Base | Candidate |
| --- | ---: | ---: |
| tiny_bars | 0.177 / 0.3 | 0.212 / 0.3 |
| tiny_facts | 0.214 / 0.4 | 0.161 / 0.3 |
| large_facts | 0.901 / 1.1 | 1.613 / 1.8 |
| sharadar_default, sharadar_one, sharadar_four (each) | unknown | unknown |

Six cells x 12 pairs x 2 arms = 144 launches/window, 288 for calibration plus comparison; 72 public/72 private per window.
Public cold sums: base 1.292, candidate 1.986. Let B/C be each arm's sum of the three UNKNOWN private cold costs.
Calibration: 24*(1.292+B) = 31.008+24B seconds; comparison: 12*(1.292+1.986+B+C) = 39.336+12B+12C.
Combined cold subtotal = 70.344+36B+12C seconds. Rounded whole-call public subtotals are about 43.2 / 50.4 / 93.6 seconds (calibration/comparison/both).
Add private call overhead and all process/library/host/sidecar/checker overhead, also unmeasured; these subtotals cannot confirm the booked 27+27 minutes or any performance gate.

Operator commands, from this checkout, AFTER independently rebuilding/qualifying both private stores and merging their schema 134/137 sharadar rows into the named registry (one common source digest):
```powershell
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$libs = [ordered]@{base='E:/ledgr-tmp/night-prep/libs/lib-be7c1d87'; candidate='../ws3-ws9-env/lib-5bec69a3'}
$env:CUT33_INPUTS = 'E:/ledgr-tmp/night-prep/30/inputs-private-qualified.csv'
foreach ($arm in $libs.Keys) {
  foreach ($cell in @('sharadar_default','sharadar_one','sharadar_four')) {
    $env:CUT33_OBSERVATIONS = "E:/ledgr-tmp/night-prep/30/private-$arm-$cell"
    New-Item -ItemType Directory -Path $env:CUT33_OBSERVATIONS -ErrorAction Stop | Out-Null
    & $r --vanilla dev/audit/ws3_ws9/tools/run_workloads.R --one $libs[$arm] . dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1 $cell "--slot=$arm-$cell" "--cell=$cell" "--arm=$arm"
  }
}
```
Each of these six calls must print `READINESS ok | <call seconds> | sharadar:<shared source> | cold | cold=<open seconds>`; sidecars must record effective default/1/4 threads respectively and positive peak bytes. Errors print `READINESS error` even with exit 0; compare all three private labels explicitly before proceeding.

Registration remains blocked: the folder is still a draft, its four files and corrected companion must be accepted/committed at the harness revision; retained-candidate and private-input qualification, fixed DuckDB 2.0.1/host qualification, actual per-label approved attempt paths and valid full calibration with both tiny noises <=5 ms remain owed. Growth's 1.10 gate remains separate.
Verification: nine planted post-fix cases; six public calls/labels; read-only cross-arm large-fact counts, 8-byte literal IDs, intervals and missing knowledge agree; DuckDB 2.0.1; source/format scope checks. No package suite/check (package sources unchanged); runner clocks use as.numeric as required.
One owned R process at a time, five-minute guard on every substantive invocation; no private data, installs, library patches, host mutations, night-sheet edits, commit, push or Git configuration change.
