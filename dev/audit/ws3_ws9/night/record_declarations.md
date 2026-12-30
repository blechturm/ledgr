## A. Baseline calibration on 1c07054f8
Prepared by the WS3/WS9 technical owner (an agent session). Max Thomasberger is the maintainer and acceptance signer at the WS3/WS9 close.
Claim: A measures the same-build noise of the registered Cut 43 cells on accepted baseline `1c07054f8` on this host.
Reuse: across candidate commits for later gates against that unchanged base; A supplies noise and the screen, never the denominator. A candidate change cannot void A because no candidate code enters A; use for B still requires matched baseline, protocol, inputs, work and comparable host/runtime conditions.
Establish applicability before exclusive machine time; capture before the runner using its resolved R, toolchain, dependency search path and registry. No reuse or machine booking is granted here.
References: runner files are under `dev/bench/timing/`; protocol is `dev/bench/timing/protocols/cut43-diagnostic-records-1/`; driver means the working copy of the calibration driver on the operator's scratch volume, committed in redacted form as `dev/audit/ws3_ws9/cut43_gate/run-aa.ps1`.
Declared invalidation set:

- Base source commit (both A arms `1c07054f8`) and `R`/`src` trees, `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` resolves full commits and adds `inst`, `.Rbuildignore` and `.gitattributes` identities.
- Six harness files: `protocol.R:14`, frozen at `runner.R:149-159`, checked at `check.R:79-86`.
- Four protocol files, strategy, wrapper, cells, requests and clocks: `protocol.R:9`, frozen at `runner.R:153-157`; protocol `workloads.R:1-82,140-165` defines strategy, wrapper and requests.
- Driver, `gates.R`, `record_labels.R` and any other consumed helper/resource/fixture outside the frozen bundle: owner retains each named file and its SHA-256 (`Get-FileHash -Algorithm SHA256 <file>`) with the close evidence; no unlisted dependency is cleared.
- Registry bytes and stores' sealed roots: `declare.R` saves registry SHA-256 and store size/time; protocol `workloads.R:15-32` verifies sealed roots; `protocol.md:188-195` defines the registry.
- R, compiler's own --version output, CC/CFLAGS/CXX/CXXFLAGS, user Makevars presence/hashes, library inventory and loaded namespace versions and paths are recorded by `declare.R`. It reads base DESCRIPTION Imports via git show and records which of the two allowed libraries supplied each import. Packages loaded from R's own library are identified by the R version together with their recorded package versions.
- Host, power and affinity: `declare.R` records hostname and driver-sampled strings; `runner.R:179-181,200-202`, `measure.R:32-39` sample controls; `run-aa.ps1:168-171` sets High performance and `0xFFFF`.
- Threads/debug: `run-aa.ps1:144-145` sets debug 0 and OMP/OpenBLAS/MKL threads 1; `declare.R` observes these variables and DuckDB's in-memory effective threads; protocol `workloads.R:117,126-127,172,202` sets debug false and serial sweep.
- Archive attributes: `declare.R` records every committed `.gitattributes` blob for each arm and the paths, presence and SHA-256 of local, global and system attribute files, when Git reports those paths. Different versions of a direct import in the two allowed libraries cause capture to refuse by package name.

Limits for the maintainer, applying to both records:
Max Thomasberger's Seventeenth message, section 4 (2026-12-30), verbatim:
> I explicitly accept the disclosed limitation that the frozen harness does not record a digest of the compiled native binary actually loaded, specifically for the fixed-baseline A/A calibration on `1c07054f8`.
>
> Retain all other applicable provenance, environment, source identity, dependency, input, protocol and D5 requirements.
>
> Record the limitation explicitly. This acceptance does not establish binary identity or grant general evidence reuse across other builds.
>
> Complete the outstanding declaration corrections and independent confirmation before measurement.
For B, acceptance of the native-binary limit remains requested. The decision applies only to A.
The native binary loaded in the window is not hashed; anything set inside a slot process after launch is unobserved by pre-window capture, including subsequent dependency/control changes. Store physical layout is identified only by size and modification time; sealed roots are verified by the workload.
The runner exports Git archives (`runner.R:121`, install at :124; overlay archive at :138): stored tree IDs bind commit contents, not delivered archive contents. The precheck uses `git -C <checkout>` like the runner, records the checkout, Git executable and version, exports both ZIP archives, records tree and archive file counts and refuses any path difference. Window capture skips export, verifies those Git inputs, commits and attribute identities against the precheck CSV and records its SHA-256. For export-subst review, capture records whether each tree contains the literal `$Format:` marker and records matching attribute lines from the tree and available local, global and system files. R CMD config reports configured flags; Makevars may override them.
Reproduce with declared dependencies and registered host settings. Run `powershell -NoProfile -ExecutionPolicy Bypass -File <working-calibration-driver> 1c07054f8 <clean-baseline-checkout> <registry.csv> <declaration-checkout> -Precheck` in shared mode. Read `aa-precheck.csv`, then run `powershell -NoProfile -ExecutionPolicy Bypass -File <working-calibration-driver> 1c07054f8 <clean-baseline-checkout> <registry.csv> <declaration-checkout> -PrecheckSha256 <reviewed-sha256>` in the booked window.
Capture: `Rscript --vanilla dev/audit/ws3_ws9/night/declare.R <dependency-library> <registry.csv> <checkout> <base> <candidate> <output.csv> <power-plan> <affinity> <label> <out> <mode> [precheck.csv]`. Both A commits are `1c07054f8`. Use `precheck` before the window, then `window` with the precheck CSV and the exact runner command in `LEDGR_DECLARE_COMMAND`.
The CSV holds store paths, command paths and the host name (also loaded-library/configuration paths); screen it for those details and attempt paths before any extract is committed. Keep dependencies unchanged through the window. The owner holds the label directory exclusively and verifies the runner reserved the captured attempt folder; capture predicts the next number using the runner's rule, without reserving it.
The capture stores `cli_label=cut64-base-aa`, `out` and `out_basename=aa`. At runner.R:168 the attempt's `session.csv` records `label=aa` and `attempt=1`. It has no keys for the CLI label or output path.
After the runner exit guards and before the first checker, the driver checks the full launch command, CLI label, output folder and attempt against the capture and actual session.
```powershell
$cap = @{}; Import-Csv "$records/aa-declaration.csv" | ForEach-Object { $cap[$_.name] = $_.value }
$sessionFile = Get-Item -LiteralPath "$out/attempt-1/session.csv"
$session = @{}; Import-Csv -LiteralPath $sessionFile.FullName | ForEach-Object { $session[$_.key] = $_.value }
$cliLabel = ($runnerArgs | Where-Object { $_ -clike '--label=*' }) -join ' '
if ($cap.command -cne (Quote-Arguments (@($r) + $runnerArgs))) { throw 'Captured command differs.' }
if ([IO.Path]::GetFullPath($cap.out) -ne $sessionFile.Directory.Parent.FullName -or [IO.Path]::GetFullPath($cap.attempt) -ne $sessionFile.Directory.FullName -or
    $cap.out_basename -cne $sessionFile.Directory.Parent.Name -or $cap.out_basename -cne $session.label -or $sessionFile.Directory.Name -cne "attempt-$($session.attempt)" -or
    $cliLabel -cne "--label=$($cap.cli_label)") { throw 'Declaration does not match the calibration attempt.' }
```
Checkers: `check.R --protocol=<protocol> --record=<attempt> --aa` checks frozen text, plan, slot completeness/order, arm path/stamp, host controls and work equality; it neither recomputes product IDs nor validates the capture CSV. `dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R` checks sidecars, measures, foreign R, base SHA, labels, requests/counts and noise screens. `dev/audit/ws3_ws9/cut43_gate/record_labels.R` prints mismatch without a failing exit status.
`run-aa.ps1:227-238` runs the three checkers and reports each refusal. A's label check compares all slots and arms with its own per-cell labels. A later gate compares with A instead. Keep printed misses distinct from maintainer decisions.
At the WS3/WS9 workstream close, this technical owner writes A's disposition into existing `release_evidence`, choosing `reuse`, `rerun` or `not_applicable` with a reason and dependency/checker comparison; Max Thomasberger accepts it. G9 still validates committed records. An undeclared dependency means rerun; if applicability cannot be established, repeat A as applicable: estimated 70 machine minutes.

Before calibration:
- Max Thomasberger accepted all four points specifically for the fixed-baseline A/A calibration on `1c07054f8` (`origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`, Twentieth message, §1 “Calibration adequacy”). None of these acceptances applies to the gate window in B.
- Checker wiring accepted. “Retain all three post-run checks and their failure propagation.” The outstanding driver correction and independent confirmation still apply before measurement.
- Dependency evidence accepted. “Accept the pre-window dependency versions and resolved library locations, with the disclosed limitation that actual loading inside every timed process is not independently observed.” The resolved launch uses the driver's dependency library and R's own library, which supplies codetools.
- Archive evidence accepted. “Accept the pre-window archive-against-tree verification, recorded Git and attribute identities and associated checks, with the disclosed limitation that the frozen runner's own archive contents are not independently observed.” The technical owner reviews the archive and substitution evidence before the window.
- Bound on all four, in his words: "They do not establish independently verified binary identity or general applicability to other comparisons."
- Capture placement accepted. “Accept declaration capture inside the exclusive period before installation and outside the measured slots.”
- Operating requirement. “Dependencies, libraries, Git configuration, relevant attributes and other controlled inputs must remain unchanged throughout the window.”
- Signer is Max Thomasberger. The technical owner prepares both records and writes their close dispositions.
- Clean baseline checkout is checked by the driver against 1c07054f8.
- Resolved launch command is captured before the start. The coordinator verifies it against the actual launch and attempt.
- Registered host is checked by the coordinator. The driver sets the plan and affinity and the capture records host and controls.
- Inputs are supplied by the coordinator. Capture records registry and store identities and the workload verifies sealed roots.
- Frozen checkers are verified by the technical owner using the frozen bundle and pinned external checker copies.
- M1 hand-back is confirmed by the coordinator before the window.
- Availability after audio work is confirmed by the maintainer's evening message, subject to coordination. The coordinator confirms the slot.
- Isolation is checked by the driver at launch and by the harness during the run. The coordinator keeps the full window exclusive.
- Restoration is handled in the driver's finally block. The coordinator verifies the original power plan and affinity were restored.

## B. Later Cut 43 gate window
Prepared by the WS3/WS9 technical owner (an agent session). Max Thomasberger is the maintainer and acceptance signer at the WS3/WS9 close.
Claim: B measures the registered Cut 43 validation and read gates for base `1c07054f8` against the candidate actually measured, using A's applicable noise screen.
Reuse: from the measured candidate commit to a later commit only under the full path review below and the accepted close disposition; the base remains fixed. Establish applicability before booking exclusive machine time.
Declared invalidation set:

- Base and measured candidate commits, `R`/`src` trees and `DESCRIPTION`/`NAMESPACE` blobs: `runner.R:68-69,166,175-178`; `declare.R` adds both `inst`, `.Rbuildignore` and `.gitattributes` identities and local archive attributes.
- Six harness files (`protocol.R:14`, `runner.R:149-159`, `check.R:79-86`) and four protocol files including strategy, wrapper, requests, cells and clocks (`protocol.R:9`, `runner.R:153-157`, protocol `workloads.R:1-82,140-165`).
- Driver, external checkers and any consumed helper/resource/fixture: same named-file retention and SHA-256 requirement as A, recorded by the owner at close.
- Registry bytes and stores' sealed roots: `declare.R` records registry SHA-256 and store size/time; protocol `workloads.R:15-32` verifies roots; `protocol.md:188-195` defines registry rows. A must remain applicable.
- R, compiler output/configured flags, user Makevars presence/hashes and actual loaded dependency versions/paths: `declare.R`, using base DESCRIPTION Imports and the declared search path; R/base Imports lookup also at `runner.R:180,182-183`.
- Host, power/affinity, observed thread/debug variables and effective pre-window DuckDB threads: `declare.R`, `runner.R:179-181,200-202`, `measure.R:32-39`; preserve `run-aa.ps1:144-145,168-171` and protocol `workloads.R:117,126-127,172,202`. The limits are listed once under A.

For later-commit use, list every changed path, with both sides of renames, using this exact command with resolved commits and Git directory:
```powershell
git --git-dir=$GitDir diff --name-status -M $Measured $Later --
```
Check every old and new path reported, including dev/, .Rbuildignore, .gitattributes and paths .Rbuildignore matches. Drop none. Every path voids B unless cleared by name with a reason in the close disposition (for example a help page no measured code reads). No class is exempt. An undeclared dependency means rerun. Also compare environment, inputs and local attributes even if no source paths changed.
Reproduce: `Rscript --vanilla dev/bench/timing/runner.R --protocol=dev/bench/timing/protocols/cut43-diagnostic-records-1 --base=1c07054f8 --candidate=<measured-full-SHA> --label=<gate-label> --out=<new-label-folder>` with A's driver controls and resolved CUT43_INPUTS/CUT43_OBSERVATIONS. Capture first with the actual candidate, label, out and resolved launch string; retain and check its matching attempt folder.
Checkers: `check.R --protocol=<protocol> --record=<attempt>` checks record/arm/host/order/work integrity and protocol sentinels; `gates.R <attempt> <observations> <A-attempt> <A-observations>` adds both windows' sidecar/measure/request/count checks, host rule, A/A screen and substantive gate verdicts; `record_labels.R` compares to A with the fail-on-mismatch handling above.
At the WS3/WS9 workstream close, this technical owner writes B's disposition into existing `release_evidence`, choosing `reuse`, `rerun` or `not_applicable` with a reason, all named path clearances and other dependency/checker comparisons; Max Thomasberger accepts it. G9 remains required. If reuse cannot be established, repeat B as applicable: estimated 70 machine minutes; repeat A separately only if its own applicability fails.
Could not determine publicly: the future candidate, resolved local registry/library/launch, future captured environment or eventual close disposition.
