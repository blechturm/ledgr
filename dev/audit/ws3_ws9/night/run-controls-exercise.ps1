param([string]$OutputFolder = 'E:/ledgr-tmp/night-prep/controls-test')
$ErrorActionPreference = 'Stop'
$testRoot = 'E:\ledgr-tmp\night-prep\controls-test'
$output = [IO.Path]::GetFullPath($OutputFolder).TrimEnd('\')
if ($output -ne $testRoot -and !$output.StartsWith("$testRoot\", [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Output folder must be in the test fixture root.'
}
for ($dir = [IO.DirectoryInfo]$output; $dir; $dir = $dir.Parent) {
    if ($dir.Exists -and ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Output crosses a reparse point.' }
}
$root = Join-Path $output ('exercise-' + [guid]::NewGuid().ToString('N'))
$driver = Join-Path $PSScriptRoot 'run-controls.ps1'
$stub = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'run-controls-stub.py')).Replace("`r`n", "`n")
$plan = '381b4222-f694-41f0-9685-ff5bb260df2e'
$high = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
$files = 'common.R','h1/h1_worker.R','h1/rev2/winjob.py','h1/rev2/worker.R','h1/rev2/fixture.R','h1/rev3/native.py',
    'h1/rev3/check.py','h1/rev3/children.py','h1/rev3/duck.R','h1/observer_probe/load.R'
$originalMode = $env:CONTROLS_WITNESS
try {
    foreach ($case in 'clean','exit1','left','orphan','hang','plan','activation','mismatch','affinity','interrupt','cleanup','earlier','deadline') {
        $source = "$root/$case/source"
        $record = "$root/$case/record"
        $state = "$testRoot/$([guid]::NewGuid()).plan"
        foreach ($name in $files) {
            $target = "$source/$name"
            [IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
            Set-Content -LiteralPath $target -Value '# stub' -Encoding ASCII
        }
        [IO.File]::WriteAllText("$source/h1/rev3/qualify.py", $stub)
        Set-Content -LiteralPath $state -Value $plan -Encoding ASCII
        $env:CONTROLS_WITNESS = if ($case -in 'exit1','left','orphan','hang') { $case } else { 'clean' }
        $extra = if ($case -in 'plan','activation','mismatch','affinity','interrupt','cleanup','earlier','deadline') { @('-TestFault', $case) }
        $workMs = if ($case -eq 'hang') { 4500 } else { 20000 }
        $label = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $driver -Source $source -Record $record -Test -TestPlanFile $state -TestWorkMs $workMs @extra
        $code = $LASTEXITCODE
        $status = Get-Content -Raw -LiteralPath "$record/controls-status.json" | ConvertFrom-Json
        "$case | $label | exit $code | $($status.stage)"
        $expected, $stage = switch ($case) {
            { $_ -in 'clean','orphan' } { 'PASSED', 'completed' }
            'exit1' { 'CONTROLS_NOT_PASSED', 'not_passed' }
            'left' { 'CONTROLS_TREE_REMAINS', 'failed' }
            { $_ -in 'hang','deadline' } { 'CONTROLS_TIMEOUT', 'timed_out' }
            { $_ -in 'plan','mismatch','affinity' } { 'CONTROLS_RESTORE_FAILED', 'restore_failed' }
            'interrupt' { 'CONTROLS_FAILED', 'started' }
            default { 'CONTROLS_FAILED', 'failed' }
        }
        $expectedCode = if ($expected -eq 'PASSED') { 0 } else { 2 }
        if ($case -eq 'orphan') {
            # Let the deliberately unrecognized ping finish before the next variant.
            Start-Sleep -Seconds 7
            if (!(Test-Path -LiteralPath "$record/tmp/ping-started") -or
                !(Get-Item -LiteralPath "$record/tmp/ping.log").Length) { throw 'Orphan ping did not run.' }
        } elseif ($label -ne "TEST_MODE_ONLY $expected" -or $code -ne $expectedCode -or $status.stage -ne $stage) {
            throw "$case produced an unexpected outcome. See $record."
        }
        $expectedPlan = if ($case -in 'plan','mismatch') { $high } else { $plan }
        if ((Get-Content -Raw -LiteralPath $state).Trim() -ne $expectedPlan) { throw "$case left an unexpected plan fixture value." }
        if ($case -in 'left','hang') {
            $log = Get-Content -Raw -LiteralPath "$record/driver.log"
            $rPid = (Get-Content -LiteralPath "$record/qualification.out")[1]
            if (!$status.tree_stopped -or $log -notmatch "Stopped owned process $rPid \(" -or $log -notmatch 'Stopped owned process \d+ \(ping\)') {
                throw "$case did not record stopping the R child and ping."
            }
        }
    }
} finally { $env:CONTROLS_WITNESS = $originalMode }
