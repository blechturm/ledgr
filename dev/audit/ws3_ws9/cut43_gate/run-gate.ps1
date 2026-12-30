# Cut 43 gate window on the joint Cut 64 candidate (WS3/WS9). One window,
# one attempt, authorized by the maintainer for the night of 2026-12-29 on
# stated conditions. The registered protocol cut43-diagnostic-records-1,
# whole: base a4813f38 against the candidate, launched through the shared
# runner from a clean detached harness checkout at the candidate commit.
# Derived from this morning's baseline driver (run-baseline.ps1): the same
# environment, plan and affinity handling; the plan found at the start is
# restored in a finally block on every exit path. No retry of any kind.
#
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File run-gate.ps1 <candidate commit> <harness checkout> <input registry csv>
param(
    [Parameter(Mandatory = $true)][string]$Candidate,
    [Parameter(Mandatory = $true)][string]$Repo,
    [Parameter(Mandatory = $true)][string]$Inputs
)
$ErrorActionPreference = 'Stop'
$records = 'E:/ledgr-tmp/ws3-ws9-cut43-gate'
$aaRecord = 'E:/ledgr-tmp/ws3-ws9-cut43-baseline/aa/attempt-1'
$aaObs = 'E:/ledgr-tmp/ws3-ws9-cut43-baseline/aa-observations'
$timing = "$Repo/dev/bench/timing"
$protocol = "$timing/protocols/cut43-diagnostic-records-1"
$gates = "$Repo/dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R"
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$base = git -C $Repo rev-parse --verify 'a4813f38^{commit}'
if ($LASTEXITCODE -ne 0) { throw 'Base commit not found in the harness checkout.' }
$sha = git -C $Repo rev-parse --verify "$Candidate^{commit}"
if ($LASTEXITCODE -ne 0) { throw 'Candidate commit not found in the harness checkout.' }
if ((git -C $Repo rev-parse HEAD) -ne $sha) { throw 'The harness checkout is not at the candidate commit.' }
if (git -C $Repo status --porcelain) { throw 'Expected a clean harness checkout.' }
if (!(Test-Path -LiteralPath $Inputs)) { throw 'Input registry not found.' }
if (!(Test-Path -LiteralPath "$aaRecord/raw.csv")) { throw 'The baseline A/A record is not where it was.' }
$out = "$records/gate"
if (Test-Path -LiteralPath $out) { throw 'A gate record already exists; no retry without a disposition.' }

# Foreign work on the host: any R, the editor's R kernel, Quarto and running
# containers defer the window.
$foreign = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(Rscript|Rterm|R|Rgui|ark|quarto|deno)$' }
if ($foreign) { throw ('Foreign processes before the window: ' + (($foreign | ForEach-Object { $_.ProcessName + ':' + $_.Id }) -join ' ')) }
$containers = (docker ps -q 2>$null)
if ($containers) { throw 'A container is running; the host is not idle.' }

$obs = "$records/gate-observations"
$temp = "$records/gate-tmp"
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
"WINDOW_START $(Get-Date -Format o) plan_before=$oldPlan base=$base candidate=$sha"
$runnerExit = -1
try {
    powercfg.exe /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    if ($LASTEXITCODE -ne 0) { throw 'No registered timing power plan.' }
    $self.ProcessorAffinity = [IntPtr]0xFFFF
    $runnerArgs = @('--vanilla', "$timing/runner.R", "--protocol=$protocol", "--base=$base", "--candidate=$sha",
        '--label=cut64-candidate-gate', "--out=$out")
    $runner = Start-Process -FilePath $r -ArgumentList $runnerArgs -WindowStyle Hidden -Wait -PassThru `
        -RedirectStandardOutput "$temp/runner.out" -RedirectStandardError "$temp/runner.err"
    $runnerExit = $runner.ExitCode
    "RUNNER_EXIT $runnerExit"
} finally {
    $self.ProcessorAffinity = $oldAffinity
    powercfg.exe /setactive $oldPlan
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Original power plan could not be restored.' }
    "PLAN_RESTORED $oldPlan $(Get-Date -Format o)"
    "ACTIVE_PLAN_NOW " + (powercfg.exe /getactivescheme)
}
if ($runnerExit -ne 0) { "WINDOW_INVALID runner exit $runnerExit; no slot is retried"; exit 2 }
& $r --vanilla "$timing/check.R" "--protocol=$protocol" "--record=$out/attempt-1"
"SHARED_CHECKER_EXIT $LASTEXITCODE"
& $r --vanilla $gates "$out/attempt-1" $obs $aaRecord $aaObs
"CUT43_GATES_EXIT $LASTEXITCODE"
