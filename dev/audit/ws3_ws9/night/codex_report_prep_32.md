# Preparation 32: Cut 56 assembly recheck
Draft: `../protocol_draft/ws3-assembly-1/`, four files, workloads.R 123 lines; no registration or measurement result.
Read the brief, Fifteenth maintainer message section 4, decision paper/fields, Q6b and historical records first.
Warm clocks start before experiment construction on the verified snapshot: sweep includes grid/execution/results; walk includes grid/features, both folds, session publication and closing live test handles. Snapshot work, checks and sidecars are outside warm.
Build selection reads the loaded library's timing_arm.txt or SOURCE_COMMIT.txt; present markers must agree. Exact ed259ed0 uses the original sweep digest; exact 5bec69a3 uses the approved replacement; unknown builds refuse. Walk retains its historical digest on both.
All 1,000 positions match the digest-frozen base reference for position, row, strategy n, execution seed, exact equity and trades; only candidate IDs may change, pinned by the approved digest. Sidecars retain actual/expected digests and build. Common work hashes seeds/equity/trades/order, without labels.
Maintainer approval is limited to Cut 58 LDG-3437 labels, retaining historical baseline/oracle, walk oracle, common work, 1.000 bounds and refusal of further unexplained differences.
> this fixture primarily qualifies the assembly workload and provides limited independent economic assurance because none of its candidates closes a trade.

Untimed rehearsal via run_workloads.R --one, once per cell/arm; scratch `E:/ledgr-tmp/night-prep/32/`. A scratch copy changes only both readiness clock conversions to as.numeric(Sys.time()); the repository tool is unchanged. Own R processes ran serially with a five-minute kill deadline; other sessions were irrelevant.
| Arm | Cell | Readiness wall seconds | Warm seconds |
| --- | --- | ---: | ---: |
| ed259ed0 | sweep | 25.1 | 24.531 |
| 5bec69a3 | sweep | 17.6 | 16.871 |
| ed259ed0 | walk | 59.6 | 58.929 |
| 5bec69a3 | walk | 44.6 | 43.994 |
Wall is the workload-call interval, including snapshot and checks, excluding package load; sizing only, no paired ratio. Both arms return sweep common digest 2459d91be6c228d608bd29431e431710c6e8dbdffe71063689c280ae0f8509ea and unchanged walk digest 4d0359b96a84bce9044081a5068d05c0f31c1168bff196d6819eb1a5b319491f.
On scratch copies: changed equity, seed, two swapped candidates with equal equity, changed base label, unknown build at workload entry and historical sweep digest offered on candidate all refuse. Changed parameter, trade count and frozen reference also refuse. Native candidate RDS plus frozen base labels supply check copies; both unmodified digest checks pass first.
Evidence/rerun scripts: scratch `refusals.R`, `refusals.csv`, `rehearse.ps1`, per-arm/cell logs and sidecars, `verify.R`, `rehearsal-sidecars.csv`. Verification checks exact copied fixture/run (except cleanup), matrix/threshold bytes, four-file layout, 32 slots, digests and common work.

Future 32-slot window commands, written only; after approval, registration and unchanged four-file promotion to the path below, with committed harness/protocol inputs and qualified host/dependencies. This command pair is pinned to the rehearsed integrated build; a later candidate needs its exact mapping and qualification before registration.
```powershell
$protocol = 'dev/bench/timing/protocols/ws3-assembly-1'; $out = 'dev/bench/timing/records/ws3-assembly-1/ed259ed0-5bec69a3'
$env:WS3_SIDECAR = "$out/sidecar"; New-Item -ItemType Directory -Path $env:WS3_SIDECAR -ErrorAction Stop | Out-Null
$env:LEDGR_INTERNAL_DEBUG = '0'; $env:TZ = 'UTC'
$savedPlan = [regex]::Match((powercfg /getactivescheme), '[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}').Value; $process = [System.Diagnostics.Process]::GetCurrentProcess(); $savedAffinity = $process.ProcessorAffinity
try {
  powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c; $process.ProcessorAffinity = [IntPtr]0xFFFF
  & 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' dev/bench/timing/runner.R --protocol=$protocol --base=ed259ed09d3a11afc1d09ec6399ad7e741a5df32 --candidate=5bec69a3e7e5846789bbb221d46d12dae865450d --label=ed259ed0-5bec69a3
  if ($LASTEXITCODE -ne 0) { throw 'Window stopped; preserve attempt and obtain disposition, no retry.' }
  & 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' dev/bench/timing/check.R --protocol=$protocol --record="$out/attempt-1"
  if ($LASTEXITCODE -ne 0) { throw 'Checker refused or gate missed; return for disposition.' }
} finally { powercfg /setactive $savedPlan; $process.ProcessorAffinity = $savedAffinity }
```
Registration still needs independent review, committed/promoted inputs and final candidate/host/dependency qualification; rehearsal does not qualify the shared runner/checker or authorize a window. Later builds are intentionally unmapped. No unexplained result difference remains on the two rehearsed builds.
No product, historical, decision-paper or night-sheet edits; no install, registration, host-control change, branch/configuration change, commit or push.
