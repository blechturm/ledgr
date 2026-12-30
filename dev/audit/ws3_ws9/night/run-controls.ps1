# Synthetic controls of the H1 revision 3 memory observer (WS3/WS9).
# One run inside the 15-minute exclusive slot the maintainer authorized on
# 2026-12-30. Synthetic fixtures only: no store, no vendor data, no real
# worker. Pattern of run-aa.ps1: host check first, registered plan and
# affinity set inside the try block only, both restored in finally on every
# exit path. Runs once: an existing record folder refuses it. No retry.
#
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File run-controls.ps1 <private source root> <record folder> [-DryRun]
# <private source root> is the folder that holds common.R and h1/.
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Record,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$python = (Get-Command python -ErrorAction Stop).Source
$files = @('common.R', 'h1/h1_worker.R', 'h1/rev2/winjob.py', 'h1/rev2/worker.R', 'h1/rev2/fixture.R',
    'h1/rev3/native.py', 'h1/rev3/check.py', 'h1/rev3/qualify.py', 'h1/rev3/children.py', 'h1/rev3/duck.R',
    'h1/observer_probe/load.R')
foreach ($p in $files) { if (!(Test-Path -LiteralPath (Join-Path $Source $p))) { throw "Missing source file: $p" } }
if (Test-Path -LiteralPath $Record) { throw 'A control record already exists; nothing is repeated without a disposition.' }

# Foreign work on the host defers the slot.
$foreign = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(Rscript|Rterm|R|Rgui|ark|quarto|deno)$' }
if ($foreign) { throw ('Foreign processes before the slot: ' + (($foreign | ForEach-Object { $_.ProcessName + ':' + $_.Id }) -join ' ')) }
$containers = (docker ps -q 2>$null)
if ($containers) { throw 'A container is running; the host is not idle.' }
$oldPlan = [regex]::Match((powercfg.exe /getactivescheme), '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
if (!$oldPlan) { throw 'Original host plan could not be determined.' }
$self = [System.Diagnostics.Process]::GetCurrentProcess()
$oldAffinity = $self.ProcessorAffinity
if ($DryRun) {
    "DRY_RUN host clear; plan_now=$oldPlan affinity_now=$oldAffinity python=$python files=$($files.Count); nothing changed, nothing run"
    exit 0
}

# Frozen copy of the sources, so the run does not read the working originals.
$frozen = "$Record/source"
foreach ($p in $files) {
    $t = Join-Path $frozen $p
    [IO.Directory]::CreateDirectory((Split-Path $t)) | Out-Null
    Copy-Item -LiteralPath (Join-Path $Source $p) -Destination $t
}
$files | ForEach-Object { Get-FileHash -LiteralPath (Join-Path $frozen $_) } | Out-File "$Record/source-hashes.log"
$temp = "$Record/tmp"
[IO.Directory]::CreateDirectory($temp) | Out-Null
$observer = "$frozen/h1/rev3"
$env:H1_OBSERVER = $observer
$env:TMPDIR = $env:TEMP = $env:TMP = $temp
$env:LC_ALL = 'English_United States.utf8'
$env:PYTHONDONTWRITEBYTECODE = '1'
"SLOT_START $(Get-Date -Format o) plan_before=$oldPlan"
$exit = -1
# If this process is killed, finally does not run: a detached watcher waits
# for this process to end and then sets the original plan again. Affinity
# belongs to this process and ends with it.
$watch = "Wait-Process -Id $PID -ErrorAction SilentlyContinue; powercfg.exe /setactive $oldPlan"
Start-Process -FilePath powershell.exe -ArgumentList @('-NoProfile', '-WindowStyle', 'Hidden', '-Command', $watch) -WindowStyle Hidden | Out-Null
try {
    powercfg.exe /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    if ($LASTEXITCODE -ne 0) { throw 'No registered timing power plan.' }
    $self.ProcessorAffinity = [IntPtr]0xFFFF
    $p = Start-Process -FilePath $python -ArgumentList @('-B', "$observer/qualify.py", "`"$r`"") -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput "$Record/qualification.out" -RedirectStandardError "$Record/qualification.err"
    if ($p.WaitForExit(13 * 60 * 1000)) { $exit = $p.ExitCode } else {
        taskkill.exe /T /F /PID $p.Id | Out-Null
        $exit = -2
        'CONTROLS_TIMEOUT after 13 minutes; process tree stopped'
    }
    "CONTROLS_EXIT $exit"
} finally {
    $self.ProcessorAffinity = $oldAffinity
    powercfg.exe /setactive $oldPlan
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Original power plan could not be restored.' }
    "PLAN_RESTORED $oldPlan $(Get-Date -Format o)"
    'ACTIVE_PLAN_NOW ' + (powercfg.exe /getactivescheme)
    $left = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(Rscript|Rterm|R)$' }
    'R_LEFT_AFTER ' + ($(if ($left) { ($left | ForEach-Object { $_.ProcessName + ':' + $_.Id }) -join ' ' } else { 'none' }))
}
if ($exit -ne 0) { "CONTROLS_NOT_PASSED exit $exit; no retry, the finding goes to the maintainer"; exit 2 }
'CONTROLS_COMPLETED; read the counts from qualification.out before reporting'
