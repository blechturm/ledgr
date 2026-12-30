## A. Baseline calibration on 1c07054f8
Owner: WS3/WS9; revised declaration for owner review under D5 and the owner's decisions.
Claim: A measures the same-build noise of the registered Cut 43 cells on accepted baseline `1c07054f8` on this host.
Reuse: across candidate commits, for later gates against that unchanged base; A supplies noise and the screen, never the denominator. A candidate change cannot void A because no candidate code enters A.
Establish applicability before exclusive machine time; capture the declaration before starting the runner, using its R, toolchain, dependency library and input registry.
References: runner files are under `dev/bench/timing/`; protocol is `dev/bench/timing/protocols/cut43-diagnostic-records-1/`; driver is `E:/ledgr-tmp/ws3-ws9-cut64-base/run-aa.ps1`.
Declared invalidation set:

- Base source commit (both A arms `1c07054f8`) and `R`/`src` trees, `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` adds `inst` tree and `.Rbuildignore` blob and resolves full commits.
- Six harness files: `protocol.R:14`, frozen at `runner.R:149-159`, checked at `check.R:79-86`.
- Four protocol files, including strategy, wrapper, cells, requests and clocks: `protocol.R:9`, frozen at `runner.R:153-157`; protocol `workloads.R:1-82,140-165` defines the strategy, wrapper and requests.
- Registry bytes and stores' sealed roots: `declare.R` saves registry SHA-256 and each store's size/time; protocol `workloads.R:15-32` selects registry rows and verifies sealed roots; `protocol.md:188-195` defines the registry.
- R version, compiler version, CC/CFLAGS/CXX/CXXFLAGS and all package versions in the dependency library: `declare.R`; `runner.R:180,182-183` also records R and its lookup of base Imports.
- Host, power plan and affinity: `declare.R`; `runner.R:179-181,200-202` and `measure.R:32-39` record host characteristics and sampled controls; driver:59-61 sets High performance and `0xFFFF`.
- Thread/debug settings: driver:47-50 sets debug 0 and OMP/OpenBLAS/MKL threads 1; protocol `workloads.R:117,126-127,172,202` sets debug false and serial sweep.

Build identity is source commit, the runner's product tree/blob identities, toolchain and dependency-library versions, with the added identities above. Limits for both records: the loaded native binary cannot be hashed under the frozen harness; effective engine threads beyond driver settings are not observed; physical store layout is identified by size and modification time only. These are stated limits, not capture tasks.
Reproduce: `powershell -NoProfile -ExecutionPolicy Bypass -File E:/ledgr-tmp/ws3-ws9-cut64-base/run-aa.ps1 1c07054f8 <clean-baseline-checkout> <registry.csv>`, with declared dependencies and registered host settings.
Capture: `Rscript --vanilla dev/audit/ws3_ws9/night/declare.R <dependency-library> <registry.csv> <git-directory> <base> <candidate> <output.csv> <exact-command> <power-plan> <affinity>`; A uses `1c07054f8` for both commits. Keep the CSV local with the record and screen paths before committing; keep dependencies unchanged throughout the window.
Add these three lines after driver:63, before its runner call at :64; substitute the reviewed declaration checkout (outside the clean baseline checkout). `R_LIBS_USER` is the dependency library set by driver:44; the command string matches the executable and argument string passed to Start-Process.
```powershell
$DeclarationScript = '<declaration-checkout>/dev/audit/ws3_ws9/night/declare.R'; $GitDir = git -C $Repo rev-parse --absolute-git-dir
$exactCommand = '"' + $r + '" ' + ($runnerArgs -join ' ')
& $r --vanilla $DeclarationScript $env:R_LIBS_USER $Inputs $GitDir $sha $sha "$records/aa-declaration.csv" $exactCommand (powercfg.exe /getactivescheme) ([string]$self.ProcessorAffinity); if ($LASTEXITCODE -ne 0) { throw 'Declaration capture failed.' }
```
Checkers: `dev/bench/timing/check.R --protocol=<protocol> --record=<attempt> --aa` checks frozen files, plan, slot completeness/order, arm provenance, host controls and work equality; ratios describe noise. `dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R <attempt> <observations>` checks sidecars, positive measures, request/count equality, foreign R and noise screens. `dev/audit/ws3_ws9/cut43_gate/record_labels.R <raw.csv> <A-raw.csv> <labels.csv>` reports label mismatch; inspect `equal`/`LABELS_DIFFER`, since mismatch does not give a failing exit code.
At the WS3/WS9 close, name A in existing `release_evidence`, choose `reuse`, `rerun` or `not_applicable`, and give the reason and applicable dependency/checker comparison. G9 still validates committed records. If applicability cannot be established, require disposition and repeat A as applicable: estimated 70 machine minutes.

## B. Later Cut 43 gate window
Owner: WS3/WS9.
Claim: B measures the registered Cut 43 validation and read gates for base `1c07054f8` against the candidate actually measured, using A's applicable noise screen.
Reuse: from the measured candidate commit to a later commit only under the path rule below and a reasoned WS3/WS9 close; the base remains fixed. Establish applicability before booking exclusive machine time.
Declared invalidation set:

- Base and measured candidate source commits, `R`/`src` trees and `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` adds both `inst` trees and `.Rbuildignore` blobs.
- Harness files: six files in `protocol.R:14`, frozen at `runner.R:149-159`, checked at `check.R:79-86`.
- Protocol files, strategy, wrapper, requests, cells and clocks: four files in `protocol.R:9`, frozen at `runner.R:153-157`; protocol `workloads.R:1-82,140-165`.
- Registry bytes and stores' sealed roots: registry SHA-256 and store size/time in `declare.R`; root verification in protocol `workloads.R:15-32`, registry definition in `protocol.md:188-195`; A must remain applicable.
- R, compiler version and CC/CFLAGS/CXX/CXXFLAGS, dependency-library package versions: `declare.R`; R and base Imports lookup also at `runner.R:180,182-183`.
- Host, power plan and affinity: `declare.R`, `runner.R:179-181,200-202`, `measure.R:32-39`; preserve driver:59-61 controls.
- Threads/debug: preserve driver:47-50 settings and protocol `workloads.R:117,126-127,172,202`; the three limits stated under A apply to B too.

For later-commit use, list `git diff --name-only <measured-commit> <later-commit>`, then remove paths excluded from the built package by the measured commit's `.Rbuildignore`, including matches on ancestor directories. With `$GitDir`, `$Measured` and `$Later` set, this PowerShell command prints the remaining paths and always keeps `.Rbuildignore` itself:
```powershell
$ignore = @(git --git-dir=$GitDir show "${Measured}:.Rbuildignore" | Where-Object { $_ -ne '' }); git --git-dir=$GitDir diff --name-only $Measured $Later | Where-Object { $path = $_; $parts = $path -split '/'; $parents = @(1..$parts.Count | ForEach-Object { $parts[0..($_ - 1)] -join '/' }); $path -eq '.Rbuildignore' -or -not @($ignore | Where-Object { $parents -imatch $_ }).Count }
```
Every remaining path voids B unless the close disposition gives a reason for that path by name, for example a help page that no measured code reads. No path class is exempt automatically; a change to `.Rbuildignore` itself is in the set. Environment/input changes also require disposition, even with no remaining source paths.
Reproduce: `Rscript --vanilla dev/bench/timing/runner.R --protocol=dev/bench/timing/protocols/cut43-diagnostic-records-1 --base=1c07054f8 --candidate=<measured-full-SHA> --label=<gate-label> --out=<new-label-folder>` with A's driver controls and resolved CUT43_INPUTS/CUT43_OBSERVATIONS. Capture before this call as above, passing the measured candidate instead of the second `$sha` and a separate output CSV.
Checkers: `check.R --protocol=<protocol> --record=<attempt>` checks record/arm/host/order/work integrity and protocol sentinels; `gates.R <attempt> <observations> <A-attempt> <A-observations>` adds sidecar/measure/request/count checks, both windows' host rule, A/A screen and substantive gate verdicts; `record_labels.R` compares work labels to A as above. Keep misses distinct from maintainer decisions.
At the WS3/WS9 close, name B in existing `release_evidence`, choose `reuse`, `rerun` or `not_applicable` with a reason, retain the path list and each named exception, and compare the other declared identities and checker results. G9 remains required. If reuse cannot be established, B must be repeated as applicable: estimated 70 machine minutes; repeat A separately only if its own applicability fails.
Could not determine from public material: the future candidate, resolved local registry/dependency library and command, or future captured environment.
The eventual WS3/WS9 close disposition is not yet established; this declaration grants no reuse by itself.
