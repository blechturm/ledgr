## A. Baseline calibration on 1c07054f8
Owner and signer: the WS3/WS9 technical owner (the WS3/WS9 agent role).
Claim: A measures the same-build noise of the registered Cut 43 cells on accepted baseline `1c07054f8` on this host.
Reuse: across candidate commits for later gates against that unchanged base; A supplies noise and the screen, never the denominator. A candidate change cannot void A because no candidate code enters A; use for B still requires matched baseline, protocol, inputs, work and comparable host/runtime conditions.
Establish applicability before exclusive machine time; capture before the runner using its resolved R, toolchain, dependency search path and registry. No reuse or machine booking is granted here.
References: runner files are under `dev/bench/timing/`; protocol is `dev/bench/timing/protocols/cut43-diagnostic-records-1/`; driver is `E:/ledgr-tmp/ws3-ws9-cut64-base/run-aa.ps1`.
Declared invalidation set:

- Base source commit (both A arms `1c07054f8`) and `R`/`src` trees, `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` resolves full commits and adds `inst`, `.Rbuildignore` and `.gitattributes` identities.
- Six harness files: `protocol.R:14`, frozen at `runner.R:149-159`, checked at `check.R:79-86`.
- Four protocol files, strategy, wrapper, cells, requests and clocks: `protocol.R:9`, frozen at `runner.R:153-157`; protocol `workloads.R:1-82,140-165` defines strategy, wrapper and requests.
- Driver, `gates.R`, `record_labels.R` and any other consumed helper/resource/fixture outside the frozen bundle: owner retains each named file and its SHA-256 (`Get-FileHash -Algorithm SHA256 <file>`) with the close evidence; no unlisted dependency is cleared.
- Registry bytes and stores' sealed roots: `declare.R` saves registry SHA-256 and store size/time; protocol `workloads.R:15-32` verifies sealed roots; `protocol.md:188-195` defines the registry.
- R, compiler's own --version output, CC/CFLAGS/CXX/CXXFLAGS, user Makevars presence/hashes, library inventory and actually loaded namespace versions/paths: `declare.R` reads base DESCRIPTION Imports via git show, loads them using the declared library first and records any fallback locations; `runner.R:180,182-183` also records R and its base Imports lookup.
- Host, power and affinity: `declare.R` records hostname and driver-sampled strings; `runner.R:179-181,200-202`, `measure.R:32-39` sample controls; driver:59-61 sets High performance and `0xFFFF`.
- Threads/debug: driver:47-50 sets debug 0 and OMP/OpenBLAS/MKL threads 1; `declare.R` observes these variables and DuckDB's in-memory effective threads; protocol `workloads.R:117,126-127,172,202` sets debug false and serial sweep.
- Archive attributes: `declare.R` records each root `.gitattributes` blob or absence and Git-resolved local `info/attributes` presence/SHA-256, without refusing on their presence or contents.

Limits for the maintainer, applying to both records:
The independent checker finds the native-binary limit honest and acceptable for the fixed-baseline claim only if the maintainer accepts it explicitly; that acceptance is requested, not assumed.
The native binary loaded in the window is not hashed; anything set inside a slot process after launch is unobserved by pre-window capture, including subsequent dependency/control changes. Store physical layout is identified only by size and modification time; sealed roots are verified by the workload.
The runner exports Git archives (`runner.R:121`, install at :124; overlay archive at :138): stored tree IDs bind commit contents, not delivered archive contents. Commit or local attributes with export-ignore/export-subst can change the installed build unnoticed by the harness; recording attributes is evidence, not proof of their archive effects. R CMD config reports configured flags; Makevars may override them.
Reproduce: `powershell -NoProfile -ExecutionPolicy Bypass -File E:/ledgr-tmp/ws3-ws9-cut64-base/run-aa.ps1 1c07054f8 <clean-baseline-checkout> <registry.csv>`, with declared dependencies and registered host settings.
Capture: `Rscript --vanilla dev/audit/ws3_ws9/night/declare.R <dependency-library> <registry.csv> <git-directory> <base> <candidate> <output.csv> <exact-command> <power-plan> <affinity> <label> <out>`; both A commits are `1c07054f8`.
The CSV holds store paths, command paths and the host name (also loaded-library/configuration paths); screen it before any extract is committed. Keep dependencies unchanged through the window. The owner holds the label directory exclusively and verifies the runner reserved the captured attempt folder; capture predicts the next number using the runner's rule, without reserving it.
Add these three lines after driver:63, before its runner call at :64; substitute the reviewed declaration checkout outside the clean baseline checkout. The command records the executable and argument string passed to Start-Process.
```powershell
$DeclarationScript = '<declaration-checkout>/dev/audit/ws3_ws9/night/declare.R'; $GitDir = git -C $Repo rev-parse --absolute-git-dir
$exactCommand = '"' + $r + '" ' + ($runnerArgs -join ' '); $label = ($runnerArgs | Where-Object { $_ -like '--label=*' }) -replace '^--label=', ''
& $r --vanilla $DeclarationScript $env:R_LIBS_USER $Inputs $GitDir $sha $sha "$records/aa-declaration.csv" $exactCommand (powercfg.exe /getactivescheme) ([string]$self.ProcessorAffinity) $label $out; if ($LASTEXITCODE -ne 0) { throw 'Declaration capture failed.' }
```
Checkers: `check.R --protocol=<protocol> --record=<attempt> --aa` checks frozen text, plan, slot completeness/order, arm path/stamp, host controls and work equality; it neither recomputes product IDs nor validates the capture CSV. `dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R` checks sidecars, measures, foreign R, base SHA, labels, requests/counts and noise screens. `dev/audit/ws3_ws9/cut43_gate/record_labels.R` prints mismatch without a failing exit status.
Replace driver:76-79 with these exact lines; A's label check compares all slots/arms with its own per-cell labels. A later gate compares with A instead. Keep printed misses distinct from maintainer decisions.
```powershell
& $r --vanilla "$timing/check.R" "--protocol=$protocol" "--record=$out/attempt-1" --aa; if ($LASTEXITCODE -ne 0) { throw 'Shared checker failed.' }
& $r --vanilla $gates "$out/attempt-1" $obs; if ($LASTEXITCODE -ne 0) { throw 'Cut 43 gates failed.' }
$labels = & $r --vanilla '<declaration-checkout>/dev/audit/ws3_ws9/cut43_gate/record_labels.R' "$out/attempt-1/raw.csv" "$out/attempt-1/raw.csv" "$records/aa-labels.csv"; $labelExit = $LASTEXITCODE; $labels; if ($labelExit -ne 0 -or @($labels | Select-String 'LABELS_DIFFER').Count) { throw 'Work labels failed.' }
```
At the WS3/WS9 workstream close, this technical owner writes A's disposition into existing `release_evidence`, choosing `reuse`, `rerun` or `not_applicable` with a reason and dependency/checker comparison; the maintainer accepts it. G9 still validates committed records. An undeclared dependency means rerun; if applicability cannot be established, repeat A as applicable: estimated 70 machine minutes.

## B. Later Cut 43 gate window
Owner and signer: the WS3/WS9 technical owner (the WS3/WS9 agent role).
Claim: B measures the registered Cut 43 validation and read gates for base `1c07054f8` against the candidate actually measured, using A's applicable noise screen.
Reuse: from the measured candidate commit to a later commit only under the full path review below and the accepted close disposition; the base remains fixed. Establish applicability before booking exclusive machine time.
Declared invalidation set:

- Base and measured candidate commits, `R`/`src` trees and `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` adds both `inst`, `.Rbuildignore` and `.gitattributes` identities and local archive attributes.
- Six harness files (`protocol.R:14`, `runner.R:149-159`, `check.R:79-86`) and four protocol files including strategy, wrapper, requests, cells and clocks (`protocol.R:9`, `runner.R:153-157`, protocol `workloads.R:1-82,140-165`).
- Driver, external checkers and any consumed helper/resource/fixture: same named-file retention and SHA-256 requirement as A, recorded by the owner at close.
- Registry bytes and stores' sealed roots: `declare.R` records registry SHA-256 and store size/time; protocol `workloads.R:15-32` verifies roots; `protocol.md:188-195` defines registry rows. A must remain applicable.
- R, compiler output/configured flags, user Makevars presence/hashes and actual loaded dependency versions/paths: `declare.R`, using base DESCRIPTION Imports and the declared search path; R/base Imports lookup also at `runner.R:180,182-183`.
- Host, power/affinity, observed thread/debug variables and effective pre-window DuckDB threads: `declare.R`, `runner.R:179-181,200-202`, `measure.R:32-39`; preserve driver:47-50,59-61 and protocol `workloads.R:117,126-127,172,202`. The limits are listed once under A.

For later-commit use, list every changed path, with both sides of renames, using this exact command with resolved commits and Git directory:
```powershell
git --git-dir=$GitDir diff --name-status -M $Measured $Later --
```
Check every old and new path reported, including dev/, .Rbuildignore, .gitattributes and paths .Rbuildignore matches. Drop none. Every path voids B unless cleared by name with a reason in the close disposition (for example a help page no measured code reads). No class is exempt. An undeclared dependency means rerun. Also compare environment, inputs and local attributes even if no source paths changed.
Reproduce: `Rscript --vanilla dev/bench/timing/runner.R --protocol=dev/bench/timing/protocols/cut43-diagnostic-records-1 --base=1c07054f8 --candidate=<measured-full-SHA> --label=<gate-label> --out=<new-label-folder>` with A's driver controls and resolved CUT43_INPUTS/CUT43_OBSERVATIONS. Capture first with the actual candidate, label, out and resolved launch string; retain and check its matching attempt folder.
Checkers: `check.R --protocol=<protocol> --record=<attempt>` checks record/arm/host/order/work integrity and protocol sentinels; `gates.R <attempt> <observations> <A-attempt> <A-observations>` adds both windows' sidecar/measure/request/count checks, host rule, A/A screen and substantive gate verdicts; `record_labels.R` compares to A with the fail-on-mismatch handling above.
At the WS3/WS9 workstream close, this technical owner writes B's disposition into existing `release_evidence`, choosing `reuse`, `rerun` or `not_applicable` with a reason, all named path clearances and other dependency/checker comparisons; the maintainer accepts it. G9 remains required. If reuse cannot be established, repeat B as applicable: estimated 70 machine minutes; repeat A separately only if its own applicability fails.
Could not determine publicly: the future candidate, resolved local registry/library/launch, future captured environment or eventual close disposition.
Explicit maintainer acceptance of the stated limits and capture wiring is still requested; none is assumed here.
