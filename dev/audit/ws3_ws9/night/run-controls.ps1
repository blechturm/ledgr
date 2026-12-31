# One 15-minute slot. The host screen covers R, the editor kernel, Quarto and containers only.
# Exclusivity otherwise rests on the coordinator's numbered update. Use sibling records under
# one private parent in E:/ledgr-tmp. Any sibling controls-status.json bars a retry.
# Killing PowerShell or closing its window can leave the registered plan active with no automatic restore.
# Run powercfg.exe /setactive <saved-GUID> then powercfg.exe /getactivescheme and compare the GUID.
# Descendants were recorded every 50 ms. Now only the launched process handle is held during the run.
# A survivor outside the checked Python and R executable paths is undetected if its parent has ended
# (for example ping.exe below an ended R worker). The operator checks manually after the run.
param(
    [Parameter(Mandatory=$true)][string]$Source, [Parameter(Mandatory=$true)][string]$Record,
    [string]$Python, [switch]$DryRun, [switch]$Test, [string]$TestPlanFile, [string]$TestFault, [int]$TestWorkMs = 870000)
$clock = [Diagnostics.Stopwatch]::StartNew()
$workEnd = if ($Test) { $TestWorkMs } else { 870000 }
$deadline = $workEnd + 30000
$ErrorActionPreference = 'Stop'
$files = @('common.R', 'h1/h1_worker.R', 'h1/rev2/winjob.py', 'h1/rev2/worker.R', 'h1/rev2/fixture.R',
    'h1/rev3/native.py', 'h1/rev3/check.py', 'h1/rev3/qualify.py', 'h1/rev3/children.py', 'h1/rev3/duck.R', 'h1/observer_probe/load.R')
function Time-Left($end) { [int][Math]::Max(0, $end - $clock.ElapsedMilliseconds) }
function Invoke-Checked($exe, $arguments, $end) {
    $info = New-Object Diagnostics.ProcessStartInfo -Property @{ FileName=$exe; Arguments=$arguments
        UseShellExecute=$false; CreateNoWindow=$true; RedirectStandardOutput=$true; RedirectStandardError=$true }
    $process = [Diagnostics.Process]::Start($info)
    try {
        $allowance = if ($null -eq $end) { 10000 } else { Time-Left $end }
        if (!$process.WaitForExit($allowance)) { $process.Kill(); throw "Command timed out: $exe" }
        if ($process.ExitCode -ne 0) { throw "$exe exited $($process.ExitCode): $($process.StandardError.ReadToEnd())" }
        $process.StandardOutput.ReadToEnd()
    } finally { $process.Dispose() }
}
function Read-Plan($end) {
    $value = if ($Test) { Get-Content -Raw -LiteralPath $TestPlanFile } else { Invoke-Checked powercfg.exe '/getactivescheme' $end }
    [guid][regex]::Match($value, '(?i)[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
}
function Write-Plan($plan, [switch]$Restore) {
    if (!$Test) { $null = Invoke-Checked powercfg.exe "/setactive $plan" }
    elseif ($Restore -and $TestFault -eq 'plan') { throw 'Injected plan write failure.' }
    elseif (!$Restore -and $TestFault -eq 'activation') { return }
    elseif (!$Restore -or $TestFault -ne 'mismatch') { Set-Content -LiteralPath $TestPlanFile -Value $plan }
}
function Save-Status {
    $status | ConvertTo-Json | Set-Content -LiteralPath "$statusPath.tmp" -Encoding UTF8
    if ($TestFault -eq 'interrupt' -and $status.finished_utc) { throw 'Interrupted before replacement.' }
    if ([IO.File]::Exists($statusPath)) { [IO.File]::Replace("$statusPath.tmp", $statusPath, [NullString]::Value) }
    else { [IO.File]::Move("$statusPath.tmp", $statusPath) }
}
function Assert-TestPlan {
    $state = Get-Item -LiteralPath $TestPlanFile -Force
    if ($state.DirectoryName -ne $testRoot -or $state.Name -notmatch '^[\w-]+\.plan$' -or $state.LinkType -or
        (Get-Content -Raw -LiteralPath $state.FullName).Trim() -notmatch '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$') { throw 'Invalid plan fixture.' }
    for ($dir = $state.Directory; $dir; $dir = $dir.Parent) {
        if (($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) -or (Test-Path -LiteralPath "$($dir.FullName)/.git") -or
            (Test-Path -LiteralPath "$($dir.FullName)/HEAD")) { throw 'Unsafe state location.' }
    }
}
$status = [ordered]@{ stage='started'; started_utc=[datetime]::UtcNow.ToString('o'); qualification_utc=$null; test_mode=[bool]$Test
    finished_utc=$null; exit_code=$null; driver_exit_code=$null; plan_before=$null; plan_after=$null; tree_stopped=$null
    python_executable=$null; python_version=$null; python_bits=$null; python_sha256=$null; surviving_processes=@() }
$failure, $restoreErrors, $uncertain, $stops = @(), @(), @(), @()
try {
    if (!$Test -and ($PSBoundParameters.Keys -like 'Test*')) { throw 'Test arguments in real mode.' }
    if ($Record -notmatch '^[Ee]:[/\\]' -or $Record.Substring(2) -match '[:]|[. ](?:[/\\]|$)') { throw 'Absolute private record path required.' }
    $Record = [IO.Path]::GetFullPath($Record).TrimEnd('\')
    if (!$Record.StartsWith('E:\ledgr-tmp\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Record is outside the private root.' }
    $testRoot = 'E:\ledgr-tmp\night-prep\controls-test'
    if ([bool]$Test -ne $Record.StartsWith("$testRoot\", [StringComparison]::OrdinalIgnoreCase) -or $Record -eq $testRoot) { throw 'Record location does not match test mode.' }
    for ($dir = [IO.DirectoryInfo]$Record; $dir; $dir = $dir.Parent) {
        if (($dir.Exists -and ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) -or (Test-Path -LiteralPath "$($dir.FullName)/.git") -or
            ((Test-Path -LiteralPath "$($dir.FullName)/HEAD") -and (Test-Path -LiteralPath "$($dir.FullName)/objects") -and (Test-Path -LiteralPath "$($dir.FullName)/refs"))) { throw 'Record path crosses a repository or reparse point.' }
    }
    $scriptFile = Get-Item -LiteralPath "$Source/h1/rev3/qualify.py"
    $stubHash = '2CD979FEE704B3886209A4C52A4F10A5B6DD686E077E6C421A6418478576BCC8'
    if ($Test) { Assert-TestPlan }
    if ($Test -ne $scriptFile.FullName.StartsWith("$testRoot\", [StringComparison]::OrdinalIgnoreCase) -or
        $Test -ne ((Get-FileHash -LiteralPath $scriptFile.FullName).Hash -eq $stubHash)) { throw 'Wrong qualification fixture.' }
    if (Test-Path -LiteralPath $Record) { throw 'Record already exists.' }
    $siblingStatus = { Get-ChildItem -LiteralPath (Split-Path $Record) -Directory -Force | Where-Object {
        $_.FullName -ne $Record -and (Test-Path -LiteralPath "$($_.FullName)/controls-status.json")
    } }
    if ((Test-Path -LiteralPath (Split-Path $Record)) -and (& $siblingStatus)) { throw 'Sibling controls record exists.' }
    if ($DryRun) { "$(if ($Test) { 'TEST_MODE_ONLY ' })DRY_RUN"; exit 0 }
    $status.plan_before = Read-Plan $workEnd
    if (!$Test) { "PLAN_SAVED $($status.plan_before) powercfg.exe /setactive $($status.plan_before) then powercfg.exe /getactivescheme" }
    New-Item -ItemType Directory -Path $Record | Out-Null
    $statusPath = "$Record/controls-status.json"; Save-Status
    if (& $siblingStatus) { throw 'Sibling controls record exists.' }
    if (!$Python) { $Python = (Get-Command python -CommandType Application | Select-Object -First 1 -ExpandProperty Source) }
    $probe = Invoke-Checked $Python '-I -c "import sys,struct; print(sys.executable); print(sys.version.split()[0]); print(8*struct.calcsize(chr(80)))"' $workEnd
    $status.python_executable, $status.python_version, $status.python_bits = $probe.TrimEnd() -split '\r?\n'
    Save-Status
    if ($status.python_version -cne '3.13.2' -or $status.python_bits -ne '64') { throw 'Requires 64-bit Python 3.13.2.' }
    $status.python_sha256 = (Get-FileHash -LiteralPath $status.python_executable -Algorithm SHA256).Hash
    if (!$Test -and (Get-Process | Where-Object ProcessName -Match '^(Rscript|Rterm|R|Rgui|ark|quarto|deno)$')) { throw 'Host process screen refused.' }
    if (!$Test -and (Invoke-Checked docker.exe 'ps -q' $workEnd).Trim()) { throw 'A container is running.' }
    $frozen = "$Record/source"
    foreach ($name in $files) {
        if (!(Time-Left $workEnd)) { throw 'Setup deadline reached.' }
        $target = Join-Path $frozen $name
        [IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
        Copy-Item -LiteralPath (Join-Path $Source $name) -Destination $target
        $hash = (Get-FileHash -LiteralPath $target).Hash
        if ($name -eq 'h1/rev3/qualify.py' -and $Test -ne ($hash -eq $stubHash)) { throw 'Wrong frozen qualification.' }
        "$name, $hash" | Add-Content -LiteralPath "$Record/source-hashes.log" -Encoding ASCII
    }
    $env:H1_OBSERVER = "$frozen/h1/rev3"
    $env:TMPDIR = $env:TEMP = $env:TMP = [IO.Directory]::CreateDirectory("$Record/tmp").FullName
    $env:PYTHONDONTWRITEBYTECODE = '1'; $env:LC_ALL = 'English_United States.utf8'
    $self = [Diagnostics.Process]::GetCurrentProcess()
    if (!$Test) { $oldAffinity = $self.ProcessorAffinity }
    $switchAttempted = $true
    Write-Plan '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
    if ((Read-Plan $workEnd) -ne '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c') { throw 'Activation failed.' }
    if ($TestFault -eq 'earlier') { throw 'Injected launch exception.' }
    if (!$Test) { $self.ProcessorAffinity = [IntPtr]0xFFFF; $self.Refresh() }
    if (!$Test -and $self.ProcessorAffinity -ne [IntPtr]0xFFFF) { $restoreErrors += 'Set affinity differs.'; throw $restoreErrors[-1] }
    if (!(Time-Left $workEnd)) { throw 'Setup deadline reached.' }
    $rRoot = 'C:\Program Files\R\R-4.6.1\'
    $arguments = "-B `"$env:H1_OBSERVER/qualify.py`" `"$($rRoot.Replace('\', '/'))bin/x64/Rscript.exe`""
    $status.qualification_utc = [datetime]::UtcNow.ToString('o')
    $child = Start-Process -FilePath $status.python_executable -ArgumentList $arguments -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput "$Record/qualification.out" -RedirectStandardError "$Record/qualification.err"
    $null = $child.Handle
    $exited = $child.WaitForExit((Time-Left $workEnd))
    if ($TestFault -eq 'deadline') { $deadline = 0 }
    $status.exit_code = if ($exited) { $child.ExitCode } else { -2 }
} catch { $failure += $_ } finally {
    if ($switchAttempted) {
        try { Write-Plan $status.plan_before -Restore } catch { $restoreErrors += $_ }
        try {
            if (!$Test) { $self.ProcessorAffinity = $oldAffinity; $self.Refresh(); if ($self.ProcessorAffinity -ne $oldAffinity) { throw 'Restored affinity differs.' } }
            elseif ($TestFault -eq 'affinity') { throw 'Injected affinity failure.' }
        } catch { $restoreErrors += $_ }
        try { $status.plan_after = Read-Plan ($clock.ElapsedMilliseconds + 10000)
            if ($status.plan_after -ne $status.plan_before) { throw 'Restored plan differs.' }
        } catch { $restoreErrors += $_ }
    }
    if ($child) {
        $births, $pending, $workers = @{}, [Collections.Generic.Queue[int]]::new(), @($child)
        try { $births[$child.Id] = $child.StartTime.ToUniversalTime() } catch { $failure += $_ }
        try { $pending.Enqueue($child.Id)
            $rows = Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,CreationDate,Name,ExecutablePath |
                Group-Object ParentProcessId -AsHashTable -AsString
            while ($pending.Count) { $parentId = $pending.Dequeue()
                foreach ($row in $rows[[string]$parentId]) {
                    $id = [int]$row.ProcessId
                    if ($births.ContainsKey($id) -or $id -eq $child.Id) { continue }
                    if (!$row.CreationDate -or !$row.ExecutablePath -or !$births[$parentId]) { $uncertain += "Uncertain process $id (parent $parentId)."; continue }
                    $born = $row.CreationDate.ToUniversalTime()
                    if ($born -lt $births[$parentId]) { continue }
                    $births[$id] = $born; $pending.Enqueue($id)
                    if (!($worker = Get-Process -Id $id -ErrorAction SilentlyContinue)) { continue }
                    try { $null = $worker.Handle # Pin the PID before comparing CIM's microsecond timestamp.
                        if ([Math]::Abs($worker.StartTime.ToUniversalTime().Ticks - $births[$id].Ticks) -lt 10) { $workers += $worker; continue }
                    } catch { $uncertain += "Could not verify start time for process $id (parent $parentId)." }
                    $worker.Dispose()
                }
            }
        } catch { $failure += $_ }
        [array]::Reverse($workers); $status.tree_stopped = $true
        foreach ($worker in $workers) {
            try { if ($worker.HasExited) { continue }
                if ($status.exit_code -ne -2) { $leftWorkers = $true }
                $name = $worker.ProcessName; $worker.Kill()
                $stops += "Stopped owned process $($worker.Id) ($name)."
            } catch { $failure += $_ }
        }
        try { $stopEnd = [Math]::Min($deadline, $clock.ElapsedMilliseconds + 1000)
            foreach ($worker in $workers) { if (!$worker.HasExited -and !$worker.WaitForExit((Time-Left $stopEnd))) { $status.tree_stopped = $false } }
            if ($TestFault -eq 'cleanup') { throw 'Injected cleanup exception.' }
        } catch { $failure += $_ }
        try { $status.surviving_processes = @(foreach ($row in (Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,CreationDate,Name,ExecutablePath)) {
                $parentId = [int]$row.ParentProcessId
                if (!$row.CreationDate -or !$row.ExecutablePath) {
                    if ($births.ContainsKey($parentId)) { $uncertain += "Uncertain survivor $($row.ProcessId) (parent $parentId)." }; continue
                }
                $born = $row.CreationDate.ToUniversalTime()
                if ($row.ProcessId -eq $PID -or !$births[$child.Id] -or $born -lt $births[$child.Id]) { continue }
                if (($births[$parentId] -and $born -ge $births[$parentId]) -or $row.ExecutablePath -eq $status.python_executable -or
                    $row.ExecutablePath.StartsWith($rRoot, [StringComparison]::OrdinalIgnoreCase)) {
                    [ordered]@{ id=$row.ProcessId; parent_id=$parentId; creation_utc=$born.ToString('o'); executable_name=$row.Name }
                }
            })
            if ($status.surviving_processes.Count) { $status.tree_stopped = $false }
        } catch { $status.tree_stopped = $false; $failure += $_ }
        try { foreach ($worker in $workers) { $worker.Dispose() } } catch { $failure += $_ }
    }
}
try { if ($statusPath) {
        $status.stage = if ($restoreErrors) { 'restore_failed' } elseif ($failure -or $uncertain -or $leftWorkers -or $status.tree_stopped -eq $false) { 'failed' }
            elseif ($status.exit_code -eq -2 -or !(Time-Left $deadline)) { 'timed_out' }
            elseif ($status.exit_code -ne 0) { 'not_passed' } else { 'completed' }
        $status.driver_exit_code = if ($status.stage -eq 'completed') { 0 } else { 2 }
        $status.finished_utc = [datetime]::UtcNow.ToString('o')
        if ($failure -or $restoreErrors -or $uncertain -or $stops) { ($restoreErrors + $failure + $uncertain + $stops) | Out-File -LiteralPath "$Record/driver.log" -Encoding UTF8 }
        if ($status.surviving_processes.Count) { $status.surviving_processes | ForEach-Object { ConvertTo-Json -InputObject $_ -Compress } | Add-Content -LiteralPath "$Record/driver.log" -Encoding UTF8 }
        Save-Status
} } catch { $failure += $_ }
$outcome = if ($restoreErrors) { 'CONTROLS_RESTORE_FAILED' }
    elseif ($uncertain) { 'CONTROLS_TREE_UNCERTAIN' }
    elseif ($leftWorkers -or $status.tree_stopped -eq $false) { 'CONTROLS_TREE_REMAINS' }
    elseif ($status.stage -eq 'timed_out') { 'CONTROLS_TIMEOUT' }
    elseif ($failure) { 'CONTROLS_FAILED' }
    elseif ($status.exit_code -ne 0) { 'CONTROLS_NOT_PASSED' }
if ($Test) { "TEST_MODE_ONLY $(if ($outcome) { $outcome } else { 'PASSED' })" }
elseif ($outcome) { $outcome } else { 'PLAN_RESTORED', 'CONTROLS_COMPLETED' }
exit $(if ($outcome) { 2 } else { 0 })
