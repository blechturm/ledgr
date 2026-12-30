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

## First correction round
Reproduced original false-marker walk PASS (and agreeing false markers selecting base), changed Sharpe/extra parameter/renamed column PASS, instrument/date/both input PASS with unchanged work; old READINESS PASS omitted the full limitation.
Provisioning command: `Rscript --vanilla dev/audit/ws3_ws9/tools/cut56_manifest.R <library> <commit> <new.csv>`; standalone preflight: `Rscript --vanilla dev/audit/ws3_ws9/tools/cut56_preflight.R <library> <protocol-folder>`. All installed files, including loader/rdb/rdx/DLL, bind the pinned root; both cells independently probe label form outside clocks.
Single false, two agreeing false and conflicting markers refuse in both cells; changed loader/index/DESCRIPTION also refuse in both; independent wrong-marker label probe and three malformed label neighbours refuse.
Whole-result schema/values/attributes now match the frozen base: only named timing values, time/PID-generated sweep_id and exact attributed label/snapshot/feature-code provenance differences normalize (protocol.md explains each); no other deterministic difference found. Sharpe/extra parameter/renamed column each refuse at three positions/columns.
Common work now binds actual bars/instruments/dates plus grids, parameters, input seeds and windows. Instrument/date/seed neighbours change fingerprints and refuse both the frozen-input check and cross-arm string equality, in both cells.
Full maintainer sentence is quoted; `Rscript --vanilla dev/audit/ws3_ws9/tools/cut56_summary.R <sidecar-directory>` prints PASS (workload checks only) beside it. Omitted prefix, truncation and missing limitation all refuse.
Clean wall/warm seconds (sizing only): base sweep 22.000/20.257, walk 51.707/50.303; candidate sweep 15.498/13.442, walk 39.282/37.236. Work strings equal across arms for each cell, including input hashes. PASS: this fixture primarily qualifies assembly and has limited independent economic assurance because no candidate closes a trade.
Evidence: `E:/ledgr-tmp/night-prep/32/correction1/` capture/false/clean/identity/witness scripts and logs, native RDSs, provisioning manifests, 40 corrected-refusal rows and clean sidecars. One own R at a time; each launch bounded to five minutes. Earlier sizing/source-ledger descriptions are superseded where this section changes plumbing/checks.
Registration remains blocked on review and trusted provisioning of the final gate installs: supplied-install manifests captured now cannot retrospectively attest original provisioning; fresh runner installs must match frozen bytes or refuse. Four protocol files retained; added checks expand workloads.R beyond the original sizing range. Historical expectations/matrix/thresholds/1.000 bounds, shared harness, product and night sheets unchanged; no commit.

## Second correction round
Reproduced wrong-loaded-namespace PASS, duplicate-sidecar overcount, missing/malformed sweep_id PASS and actual walk source_text change with the old common string; confirmed the runner freshly installs both arms every window.
Two fresh 5bec69a3 installs: 1,484 files byte-identical; differing: DESCRIPTION, help/ledgr.rdb, help/ledgr.rdx, help/paths.rds, libs/x64/ledgr.dll, Meta/package.rds, R/ledgr.rdb. Full inventory/SHA-256 pairs: round2/installed-comparison.csv.
A third construction install also varied R/ledgr.rdx; exclude that and the six binary/path artifacts above, normalize only DESCRIPTION Built timestamp (text LF), hash everything else. This is stable-file verification, not full binary-code attestation; retain the label probe.
New single command: `Rscript --vanilla dev/audit/ws3_ws9/tools/cut56_manifest.R <git-dir> <commit> <new-library> <new-record-dir> <protocol>` resolves Git, archives, installs and writes manifest/provision CSVs with archive SHA-256 and exact R/src/DESCRIPTION/NAMESPACE Git hashes; no existing-library capture or bare commit assertion. Fresh installs allow fifteen minutes each.
Standalone preflight checks loaded versus requested namespace paths; both fresh candidate installs pass one construction manifest, and the other build refuses it. Missing construction format/R/NAMESPACE, wrong paths and exact source-proof mismatches refuse.
Bind all sealed instrument fields, explicitly mapping historical meta_json and five candidate provenance fields to the common typed-missing union. source_text/provider/source_priority changes alter work and refuse; unexpected stored schemas refuse.
Duplicate canonical sidecar paths and duplicate pid/kind/build rows refuse (two/three/four copies); sweep_id must be one nonmissing character value matching sweep_ plus 16 lowercase hex digits (missing/bad/vector cases refuse).
Clean wall/warm seconds, sizing only: base sweep 21.472/20.089, walk 52.983/51.290; candidate sweep 16.088/14.598, walk 43.572/41.861. Both common strings match. PASS (workload checks only): limited independent economic assurance because no candidate closes a trade; full maintainer limitation remains beside the summary verdict.
Evidence: E:/ledgr-tmp/night-prep/32/round2/ retains archives, install logs, per-file inventory, construction manifests/source hashes, old selection records, clean sidecars and witness scripts/results. Registration awaits independent confirmation; prior manifest instructions are superseded. Two provenance attributions, historical expectations, matrix, thresholds/1.000 bounds and shared harness unchanged; no commit.

## Third correction round
Reproduced the old receipt in a scratch clone with local export-ignore omitting R/csv-utils.R. The fixed command named the omission and refused before installing.
Extra R/extra.R refused both as a ZIP member and after extraction. The pinned tree has no export-subst placeholder, so the content witness used a same-length edit to R/csv-utils.R in the ZIP and the blob check named and refused it.
Blob verification accepts the Windows CRLF export conversion without editing installation input. ZIP SHA-256 is informational because timestamps vary. The protocol records the maintainer's exact provenance pins.
Both round-two installs and a clean install through the fixed command passed the same manifest. Scratch evidence is under E:/ledgr-tmp/night-prep/32/round3/.

## Maintainer closure
The Twentieth message, section 4, accepted provisioning plus the calibration archive precheck on both builds before measurement. The protocol records the command, single-row base-reference registry, verified refusals, manifest coverage, label probes and exact build pins.
The frozen runner exports and installs separately. Its installation is unobserved by provisioning and the archive precheck. The protocol records that limit, the CRLF fallback's binary and mixed-ending cases, and the skipped ZIP directory entries.
