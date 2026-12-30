# A/A calibration on the accepted Cut 64 commit (WS3/WS9): a same-build
# record of the registered protocol cut43-diagnostic-records-1, both arms
# the new performance base, run from a clean detached harness checkout at
# that commit. Derived from run-baseline.ps1 (the calibration of 2026-12-29)
# and run-gate-2.ps1: the same environment, plan and affinity handling.
# Wired on 2026-12-30 to the record declaration
# (dev/audit/ws3_ws9/night/record_declarations.md, section A): the capture
# runs before the runner, and a failing checker or a label mismatch fails
# the driver. The plan found at the start is restored first, then the
# affinity, each on its own, on every exit path; the active plan is then
# compared with the saved one.
# Runs once: an existing record refuses it. Needs the release coordinator's
# numbered update for the slot; nothing here is started without it.
#
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File run-aa.ps1 <base commit> <harness checkout> <input registry csv> <declaration checkout>
param(
    [Parameter(Mandatory = $true)][string]$Base,
    [Parameter(Mandatory = $true)][string]$Repo,
    [Parameter(Mandatory = $true)][string]$Inputs,
    [Parameter(Mandatory = $true)][string]$Declaration
)
$ErrorActionPreference = 'Stop'
$records = 'E:/ledgr-tmp/ws3-ws9-cut64-base'
$timing = "$Repo/dev/bench/timing"
$protocol = "$timing/protocols/cut43-diagnostic-records-1"
$gates = "$Repo/dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R"
$declare = "$Declaration/dev/audit/ws3_ws9/night/declare.R"
$labelCheck = "$Declaration/dev/audit/ws3_ws9/cut43_gate/record_labels.R"
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$sha = git -C $Repo rev-parse --verify "$Base^{commit}"
if ($LASTEXITCODE -ne 0) { throw 'Base commit not found in the harness checkout.' }
if ((git -C $Repo rev-parse HEAD) -ne $sha) { throw 'The harness checkout is not at the base commit.' }
if (git -C $Repo status --porcelain) { throw 'Expected a clean harness checkout.' }
if (!(Test-Path -LiteralPath $Inputs)) { throw 'Input registry not found.' }
if (!(Test-Path -LiteralPath $declare)) { throw 'Declaration capture script not found.' }
if (!(Test-Path -LiteralPath $labelCheck)) { throw 'Label check script not found.' }
$out = "$records/aa"
if (Test-Path -LiteralPath $out) { throw 'An A/A record already exists; nothing is repeated without a disposition.' }
if (Test-Path -LiteralPath "$records/aa-declaration.csv") { throw 'A declaration capture already exists; nothing is repeated without a disposition.' }

# Foreign work on the host: any R, the editor's R kernel, Quarto and running
# containers defer the window.
$foreign = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(Rscript|Rterm|R|Rgui|ark|quarto|deno)$' }
if ($foreign) { throw ('Foreign processes before the window: ' + (($foreign | ForEach-Object { $_.ProcessName + ':' + $_.Id }) -join ' ')) }
$containers = (docker ps -q 2>$null)
if ($containers) { throw 'A container is running; the host is not idle.' }

$obs = "$records/aa-observations"
$temp = "$records/aa-tmp"
[IO.Directory]::CreateDirectory($obs) | Out-Null
[IO.Directory]::CreateDirectory($temp) | Out-Null
$env:CUT43_INPUTS = $Inputs
$env:CUT43_OBSERVATIONS = $obs
$env:TMPDIR = $env:TEMP = $env:TMP = $temp
$env:R_LIBS_USER = '<home>/AppData/Local/R/win-library/4.6'
$env:R_LIBS = ''
$env:LC_ALL = 'English_United States.utf8'
$env:LEDGR_INTERNAL_DEBUG = '0'
$env:OMP_NUM_THREADS = '1'
$env:OPENBLAS_NUM_THREADS = '1'
$env:MKL_NUM_THREADS = '1'
$env:PATH = 'C:/rtools45/usr/bin;C:/rtools45/x86_64-w64-mingw32.static.posix/bin;' + $env:PATH
$oldPlan = [regex]::Match((powercfg.exe /getactivescheme), '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
if (!$oldPlan) { throw 'Original host plan could not be determined.' }
$self = [System.Diagnostics.Process]::GetCurrentProcess()
$oldAffinity = $self.ProcessorAffinity
$gitDir = git -C $Repo rev-parse --absolute-git-dir
# The capture is tried once before anything on the host is changed, so that a
# capture that cannot run stops the driver before the window, not inside it.
$env:LEDGR_DECLARE_COMMAND = 'precheck'
& $r --vanilla $declare $env:R_LIBS_USER $Inputs $gitDir $sha $sha "$temp/declaration-precheck.csv" `
    (powercfg.exe /getactivescheme) ([string]$oldAffinity) 'cut64-base-aa' $out
if ($LASTEXITCODE -ne 0) { throw 'Declaration capture precheck failed; nothing was changed and no window was opened.' }
"WINDOW_START $(Get-Date -Format o) plan_before=$oldPlan commit=$sha"
$runnerExit = -1
$restored = $false
try {
    powercfg.exe /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    if ($LASTEXITCODE -ne 0) { throw 'No registered timing power plan.' }
    $self.ProcessorAffinity = [IntPtr]0xFFFF
    $runnerArgs = @('--vanilla', "$timing/runner.R", "--protocol=$protocol", "--base=$sha", "--candidate=$sha",
        '--label=cut64-base-aa', "--out=$out")
    # Declaration capture, before the runner (record_declarations.md, section A).
    $env:LEDGR_DECLARE_COMMAND = '"' + $r + '" ' + ($runnerArgs -join ' ')
    & $r --vanilla $declare $env:R_LIBS_USER $Inputs $gitDir $sha $sha "$records/aa-declaration.csv" `
        (powercfg.exe /getactivescheme) ([string]$self.ProcessorAffinity) 'cut64-base-aa' $out
    if ($LASTEXITCODE -ne 0) { throw 'Declaration capture failed.' }
    $runner = Start-Process -FilePath $r -ArgumentList $runnerArgs -WindowStyle Hidden -Wait -PassThru `
        -RedirectStandardOutput "$temp/runner.out" -RedirectStandardError "$temp/runner.err"
    $runnerExit = $runner.ExitCode
    "RUNNER_EXIT $runnerExit"
} finally {
    $planOk = $false
    try {
        powercfg.exe /setactive $oldPlan
        $planOk = ($LASTEXITCODE -eq 0)
    } catch { $planOk = $false }
    try { $self.ProcessorAffinity = $oldAffinity } catch { 'AFFINITY_NOT_RESTORED' }
    $now = [regex]::Match((powercfg.exe /getactivescheme), '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
    $restored = ($planOk -and ($now -eq $oldPlan))
    if ($restored) { "PLAN_RESTORED $oldPlan $(Get-Date -Format o)" }
    else { "PLAN_NOT_RESTORED saved=$oldPlan active=$now $(Get-Date -Format o) RESTORE IT BY HAND: powercfg /setactive $oldPlan" }
}
if (!$restored) { exit 3 }
if ($runnerExit -eq -1) { 'WINDOW_NOT_RUN the runner was not started; returns to the maintainer, no retry'; exit 2 }
if ($runnerExit -ne 0) { "WINDOW_INVALID runner exit $runnerExit; no slot is retried"; exit 2 }
& $r --vanilla "$timing/check.R" "--protocol=$protocol" "--record=$out/attempt-1" --aa
"SHARED_CHECKER_EXIT $LASTEXITCODE"
if ($LASTEXITCODE -ne 0) { 'CALIBRATION_NOT_PASSED shared checker; returns to the maintainer, no retry'; exit 4 }
& $r --vanilla $gates "$out/attempt-1" $obs
"CUT43_GATES_EXIT $LASTEXITCODE"
if ($LASTEXITCODE -ne 0) { 'CALIBRATION_NOT_PASSED calibration screens; returns to the maintainer, no retry'; exit 5 }
$labels = & $r --vanilla $labelCheck "$out/attempt-1/raw.csv" "$out/attempt-1/raw.csv" "$records/aa-labels.csv"
$labelExit = $LASTEXITCODE
$labels
if ($labelExit -ne 0 -or @($labels | Select-String 'LABELS_DIFFER').Count) { 'CALIBRATION_NOT_PASSED work labels; returns to the maintainer, no retry'; exit 6 }
'CALIBRATION_COMPLETED all three checks passed'
