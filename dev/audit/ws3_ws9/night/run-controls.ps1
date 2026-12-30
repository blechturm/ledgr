# One 15-minute synthetic-controls slot. The host screen covers R, the editor
# kernel, Quarto and containers only. Exclusivity otherwise rests on the
# release coordinator's numbered update. Use sibling record folders under one
# private parent in E:/ledgr-tmp. Any sibling controls-status.json bars a retry.
param(
    [Parameter(Mandatory=$true)][string]$Source, [Parameter(Mandatory=$true)][string]$Record,
    [string]$Python, [switch]$DryRun, [switch]$Test, [string]$TestPlanFile, [string]$TestFault, [int]$TestWorkMs = 870000
)
$clock = [Diagnostics.Stopwatch]::StartNew()
$started = [datetime]::UtcNow
$workEnd = if ($Test) { $TestWorkMs } else { 870000 }
$deadline = $workEnd + 30000
$ErrorActionPreference = 'Stop'
$files = @('common.R', 'h1/h1_worker.R', 'h1/rev2/winjob.py', 'h1/rev2/worker.R', 'h1/rev2/fixture.R',
    'h1/rev3/native.py', 'h1/rev3/check.py', 'h1/rev3/qualify.py', 'h1/rev3/children.py', 'h1/rev3/duck.R', 'h1/observer_probe/load.R')
function Time-Left($end) { [int][Math]::Max(0, $end - $clock.ElapsedMilliseconds) }
function Invoke-Checked($exe, $arguments, $end) {
    if (!(Time-Left $end)) { throw 'Command deadline reached.' }
    $process = Start-Process $exe $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput "$temp/native.out" -RedirectStandardError "$temp/native.err"
    try { $null = $process.Handle
        if (!$process.WaitForExit((Time-Left $end))) { $process.Kill(); throw "Command timed out: $exe" }
        if ($process.ExitCode -ne 0) { throw "$exe exited $($process.ExitCode): $(Get-Content -Raw -LiteralPath "$temp/native.err")" }
        [string](Get-Content -Raw -LiteralPath "$temp/native.out")
    } finally { $process.Dispose() }
}
function Read-Plan($end) {
    $value = if ($Test) { Get-Content -Raw -LiteralPath $TestPlanFile } else { Invoke-Checked powercfg.exe '/getactivescheme' $end }
    [guid][regex]::Match($value, '(?i)[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
}
function Write-Plan($plan, $end, [switch]$Restore) {
    if (!$Test) { Invoke-Checked powercfg.exe "/setactive $plan" $end | Out-Null; return }
    if ($Restore -and $TestFault -eq 'plan') { throw 'Injected plan write failure.' }
    if (!($Restore -and $TestFault -eq 'mismatch')) { Set-Content -LiteralPath $TestPlanFile -Value $plan }
}
function Find-ControlsProcesses {
    # The test fixture uses a dedicated worker executable.
    $names = if ($Test) { @('controls-stub-worker') } else { @('R', 'Rscript', 'Rterm', 'python') }
    Get-Process -Name $names -ErrorAction SilentlyContinue | Where-Object { !$_.HasExited -and ($_.ProcessName -ne 'python' -or $_.StartTime.ToUniversalTime() -ge $started) }
}
function Save-Status { $status | ConvertTo-Json | Set-Content -LiteralPath $statusPath -Encoding UTF8 }
$status = [ordered]@{ stage='started'; started_utc=$started.ToString('o'); qualification_utc=$null; test_mode=[bool]$Test
    finished_utc=$null; exit_code=$null; driver_exit_code=$null; plan_before=$null; plan_after=$null; tree_stopped=$null
    python_executable=$null; python_version=$null; python_bits=$null }
$failure = @(); $restoreFailed = $false
try {
    if ($Test -ne [bool]$TestPlanFile) { throw 'Test mode requires a plan state file.' }
    # Validate the private record location before creating anything.
    if ($Record -notmatch '^[Ee]:[/\\]' -or $Record.Substring(2) -match '[:]|[. ](?:[/\\]|$)') { throw 'Absolute private record path required.' }
    $Record = [IO.Path]::GetFullPath($Record).TrimEnd('\')
    if (!$Record.StartsWith('E:\ledgr-tmp\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Record is outside the private root.' }
    $testRoot = 'E:\ledgr-tmp\night-prep\controls-test'
    $inTestFolder = $Record.StartsWith("$testRoot\", [StringComparison]::OrdinalIgnoreCase)
    if ([bool]$Test -ne $inTestFolder -or $Record -eq $testRoot) { throw 'Record location does not match test mode.' }
    for ($dir = [IO.DirectoryInfo]$Record; $dir; $dir = $dir.Parent) {
        if (($dir.Exists -and ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) -or (Test-Path -LiteralPath "$($dir.FullName)/.git") -or
            ((Test-Path -LiteralPath "$($dir.FullName)/HEAD") -and (Test-Path -LiteralPath "$($dir.FullName)/objects") -and (Test-Path -LiteralPath "$($dir.FullName)/refs"))) { throw 'Record path crosses a repository or reparse point.' }
    }
    if (Test-Path -LiteralPath $Record) { throw 'Record already exists.' }
    $siblingStatus = { Get-ChildItem -LiteralPath (Split-Path $Record) -Directory -Force | Where-Object {
        $_.FullName -ne $Record -and (Test-Path -LiteralPath "$($_.FullName)/controls-status.json")
    } }
    if ((Test-Path -LiteralPath (Split-Path $Record)) -and (& $siblingStatus)) { throw 'Sibling controls record exists.' }
    if ($DryRun) { "$(if ($Test) { 'TEST_MODE_ONLY ' })DRY_RUN"; exit 0 }
    # Reserve the record and check interpreter identity and host activity.
    New-Item -ItemType Directory -Path $Record | Out-Null
    $statusPath = "$Record/controls-status.json"
    Save-Status
    $temp = [IO.Directory]::CreateDirectory("$Record/tmp").FullName
    if (& $siblingStatus) { throw 'Sibling controls record exists.' }
    if (!$Python) { $Python = (Get-Command python -CommandType Application | Select-Object -First 1 -ExpandProperty Source) }
    $probe = Invoke-Checked $Python '-I -c "import sys,struct; print(sys.executable); print(sys.version.split()[0]); print(8*struct.calcsize(chr(80)))"' $workEnd
    $status.python_executable, $status.python_version, $status.python_bits = $probe.TrimEnd() -split '\r?\n'
    Save-Status
    if ($status.python_version -cne '3.13.2' -or $status.python_bits -ne '64') { throw 'Requires 64-bit Python 3.13.2.' }
    if (!$Test -and (Get-Process | Where-Object ProcessName -Match '^(Rscript|Rterm|R|Rgui|ark|quarto|deno)$')) { throw 'Host process screen refused.' }
    if (!$Test -and (Invoke-Checked docker.exe 'ps -q' $workEnd).Trim()) { throw 'A container is running.' }
    # Freeze and hash the exact inputs used by the qualification.
    $frozen = "$Record/source"
    foreach ($name in $files) {
        if (!(Time-Left $workEnd)) { throw 'Setup deadline reached.' }
        $target = Join-Path $frozen $name
        [IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
        Copy-Item -LiteralPath (Join-Path $Source $name) -Destination $target
        "$name, $((Get-FileHash -LiteralPath $target).Hash)" | Add-Content -LiteralPath "$Record/source-hashes.log" -Encoding ASCII
    }
    $env:H1_OBSERVER = "$frozen/h1/rev3"
    $env:TMPDIR = $env:TEMP = $env:TMP = $temp
    $env:LC_ALL = 'English_United States.utf8'
    $env:PYTHONDONTWRITEBYTECODE = '1'
    # Save the host settings, then launch with the remaining work time.
    $self = [Diagnostics.Process]::GetCurrentProcess()
    if (!$Test) { $oldAffinity = $self.ProcessorAffinity }
    $status.plan_before = Read-Plan $workEnd
    Save-Status
    $restore = $true
    Write-Plan '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' $workEnd
    if (!$Test) { $self.ProcessorAffinity = [IntPtr]0xFFFF }
    if (!(Time-Left $workEnd)) { throw 'Setup deadline reached.' }
    $arguments = "-B `"$env:H1_OBSERVER/qualify.py`" `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`""
    $status.qualification_utc = [datetime]::UtcNow.ToString('o')
    $child = Start-Process -FilePath $status.python_executable -ArgumentList $arguments -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput "$Record/qualification.out" -RedirectStandardError "$Record/qualification.err"
    $null = $child.Handle
    if ($child.WaitForExit((Time-Left $workEnd))) { $status.exit_code = $child.ExitCode }
    else { $status.stage = 'timed_out'; $status.exit_code = -2
        Save-Status }
} catch { $failure += $_ } finally {
    # Reap the qualification, then check for workers even after a normal exit.
    try { if ($child) {
            $status.tree_stopped = $false
            if (!$child.HasExited) {
                try { Invoke-Checked taskkill.exe "/T /F /PID $($child.Id)" ($deadline - 25000) | Out-Null }
                catch { $failure += $_ }
                $null = $child.WaitForExit([Math]::Min(500, (Time-Left ($deadline - 20000))))
            }
            $left = @(Find-ControlsProcesses)
            if (!$child.HasExited -and $child.Id -notin $left.Id) { $left += $child }
            if ($left -and $status.stage -ne 'timed_out') { $failure += 'Qualification left workers.' }
            foreach ($worker in $left) {
                if ($worker.HasExited) { continue }
                try { Stop-Process -Id $worker.Id -Force } catch { $failure += $_ }
                $null = $worker.WaitForExit((Time-Left ($deadline - 20000)))
            }
            $status.tree_stopped = !(Find-ControlsProcesses) -and $child.HasExited
    } } catch { $failure += $_ } finally {
        # Restore the plan first, then affinity, and verify the active plan.
        if ($restore) {
            try { Write-Plan $status.plan_before ($deadline - 10000) -Restore } catch { $failure += $_; $restoreFailed = $true }
            try { if (!$Test) { $self.ProcessorAffinity = $oldAffinity } elseif ($TestFault -eq 'affinity') { throw 'Injected affinity restore failure.' } } catch { $failure += $_; $restoreFailed = $true }
            try { $status.plan_after = Read-Plan ($deadline - 1000); if ($status.plan_after -ne $status.plan_before) { throw 'Restored plan differs.' } } catch { $failure += $_; $restoreFailed = $true }
        }
    }
}
# Finalize the record and print only fixed console labels.
try { if ($statusPath) {
        if ($status.stage -eq 'started') { $status.stage = 'finished' }
        $status.driver_exit_code = if ($failure -or $status.tree_stopped -eq $false -or $status.exit_code -ne 0) { 2 } else { 0 }
        $status.finished_utc = [datetime]::UtcNow.ToString('o')
        if ($failure) { $failure | Out-File -LiteralPath "$Record/driver.log" -Encoding UTF8 }
        Save-Status
} } catch { $failure += $_ }
$outcome = if ($restoreFailed) { 'CONTROLS_RESTORE_FAILED' }
    elseif ($status.tree_stopped -eq $false) { 'CONTROLS_TREE_REMAINS' }
    elseif ($status.stage -eq 'timed_out') { 'CONTROLS_TIMEOUT' }
    elseif ($failure) { 'CONTROLS_FAILED' }
    elseif ($status.exit_code -ne 0) { 'CONTROLS_NOT_PASSED' }
if ($Test) { "TEST_MODE_ONLY $(if ($outcome) { $outcome } else { 'PASSED' })" }
elseif ($outcome) { $outcome }
else { 'PLAN_RESTORED', 'CONTROLS_COMPLETED' }
exit $(if ($outcome) { 2 } else { 0 })
