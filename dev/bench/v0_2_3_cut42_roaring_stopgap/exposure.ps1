# Cut 42 exposure check (LDG-3338, decision (6)). Runs the registered
# unscheduled full-history cell of protocol cut41-reading-removals-1 in fresh
# processes, in the frozen order of exposure_plan.csv: arm "base" is the build
# without the setting, arm "candidate" the same build with it.
#
# It uses the shared harness's measure.R for each slot and not the timing
# runner, because the runner stops at the first dead slot. No timing is read.
# A slot that dies with the DuckDB Roaring error is recorded and the loop
# goes on. A slot with any other error, or without a row, stops the loop.
# Never retries a slot. Sets the timing power plan and affinity and restores
# both. Rows, logs and working stores stay under -Records (private).
param(
    [Parameter(Mandatory = $true)][string]$Harness,   # clean checkout holding dev/bench/timing and protocol 1
    [Parameter(Mandatory = $true)][string]$Plan,      # exposure_plan.csv
    [Parameter(Mandatory = $true)][string]$BaseLib,
    [Parameter(Mandatory = $true)][string]$CandLib,
    [Parameter(Mandatory = $true)][string]$Inputs,    # private input registry (CUT36_INPUTS)
    [Parameter(Mandatory = $true)][string]$Records,   # new, private output folder
    [string]$Rscript = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
)
$ErrorActionPreference = 'Stop'
$fault = 'Corrupted Roaring segment: invalid run bounds or ordering'
$cell = 'run_sharadar_long_unscheduled'
$timing = "$Harness/dev/bench/timing"
$protocol = "$timing/protocols/cut41-reading-removals-1"
if (git -C $Harness status --porcelain) { throw 'Expected a clean harness checkout.' }
if (Test-Path -LiteralPath $Records) { throw 'The records folder already exists.' }
foreach ($p in $Plan, $Inputs, "$BaseLib/ledgr", "$CandLib/ledgr", "$timing/measure.R", "$protocol/workloads.R") {
    if (!(Test-Path -LiteralPath $p)) { throw "Missing: $p" }
}
$slots = Import-Csv -LiteralPath $Plan
foreach ($leaf in 'rows', 'logs', 'work', 'observations', 'tmp') { [IO.Directory]::CreateDirectory("$Records/$leaf") | Out-Null }
$env:CUT36_INPUTS = $Inputs
$env:CUT36_OBSERVATIONS = "$Records/observations"
$env:TMPDIR = $env:TEMP = $env:TMP = "$Records/tmp"
$env:R_LIBS_USER = 'C:/Users/maxth/AppData/Local/R/win-library/4.6'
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
$result = 'EXPOSURE_COMPLETE'
try {
    powercfg.exe /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    if ($LASTEXITCODE -ne 0) { throw 'No registered timing power plan.' }
    $self.ProcessorAffinity = [IntPtr]0xFFFF
    "EXPOSURE_START $((Get-Date).ToUniversalTime().ToString('s'))Z slots=$($slots.Count) harness=$(git -C $Harness rev-parse HEAD)"
    foreach ($s in $slots) {
        $id = '{0:d3}' -f [int]$s.slot
        $lib = if ($s.arm -eq 'base') { $BaseLib } else { $CandLib }
        $work = "$Records/work/slot-$id"
        $row = "$Records/rows/slot-$id.csv"
        [IO.Directory]::CreateDirectory($work) | Out-Null
        $slotArgs = @('--no-init-file', "$timing/measure.R", "--protocol=$protocol", "--lib=$lib", "--slot=$($s.slot)",
            "--pair=$($s.pair)", "--arm=$($s.arm)", "--cell=$cell", "--out=$row", "--work=$work")
        $p = Start-Process -FilePath $Rscript -ArgumentList $slotArgs -WindowStyle Hidden -Wait -PassThru `
            -RedirectStandardOutput "$Records/logs/slot-$id.out" -RedirectStandardError "$Records/logs/slot-$id.err"
        if (!(Test-Path -LiteralPath $row)) { "SLOT $id $($s.arm) NO_ROW exit=$($p.ExitCode)"; $result = 'EXPOSURE_STOPPED_NO_ROW'; break }
        $r = Import-Csv -LiteralPath $row
        if ($r.outcome -eq 'ok') {
            "SLOT $id $($s.arm) ok"
            Remove-Item -LiteralPath $work -Recurse -Force -Confirm:$false
        } elseif ($r.error -and $r.error.Contains($fault)) {
            "SLOT $id $($s.arm) ROARING_FAULT"
        } else {
            "SLOT $id $($s.arm) OTHER_ERROR"
            $result = 'EXPOSURE_STOPPED_OTHER_ERROR'
            break
        }
    }
} finally {
    $self.ProcessorAffinity = $oldAffinity
    powercfg.exe /setactive $oldPlan
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Original power plan could not be restored.' }
    "PLAN_RESTORED $oldPlan"
}
"$result $((Get-Date).ToUniversalTime().ToString('s'))Z"
