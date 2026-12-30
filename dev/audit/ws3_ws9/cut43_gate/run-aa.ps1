# A/A calibration on the accepted Cut 64 base, using cut43-diagnostic-records-1.
# Killing PowerShell or closing its window can leave the registered plan active with no automatic restore.
# Run powercfg.exe /setactive <saved-GUID> then powercfg.exe /getactivescheme and compare the GUID.
# Operator pre-flight
# [ ] Obtain numbered exclusive 90-minute clearance, M1 hand-back and maintainer disposition of corrections.
# [ ] Verify clean detached 1c07054f8, reviewed working driver and declaration checkout, frozen bundle and external checker hashes.
# [ ] Run -Precheck in shared mode, read the CSV, then pass its SHA-256 via -PrecheckSha256.
# [ ] Launch once with idle host and fresh scratch. Verify restoration and return any invalidity to the maintainer.
# powershell -NoProfile -ExecutionPolicy Bypass -File run-aa.ps1 1c07054f8 "<checkout>" "<registry.csv>" "<declaration-checkout>" -Precheck
# powershell -NoProfile -ExecutionPolicy Bypass -File run-aa.ps1 1c07054f8 "<checkout>" "<registry.csv>" "<declaration-checkout>" -PrecheckSha256 "<reviewed-sha256>"
# Witnesses used stub executables and a plan state file, with sandbox restrictions lifted for stub process-tree stops, leaving the real runner, real plan change and real checkers unexercised by this driver.
# Descendants whose intermediate parent had already exited before the single enumeration are not detected, so the check is not an exhaustive process-tree detection.
param(
    [Parameter(Mandatory=$true)][string]$Base, [Parameter(Mandatory=$true)][string]$Repo,
    [Parameter(Mandatory=$true)][string]$Inputs, [Parameter(Mandatory=$true)][string]$Declaration,
    [switch]$Precheck, [string]$PrecheckSha256,
    [switch]$Test, [string]$TestPlanFile, [string]$TestR, [string]$TestRecord, [string]$TestFault
)
$ErrorActionPreference = 'Stop'
$slotMinutes, $captureMinutes, $runnerMinutes = 90, 2, 85
$accepted = '1c07054f87229dcc99bc8fdce5f94f2b55b6da3a'
$records = 'E:/ledgr-tmp/ws3-ws9-cut64-base'
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$status = [ordered]@{ stage="started"; test_mode=[bool]$Test; started_utc=[datetime]::UtcNow.ToString('o'); runner_started=$false
    runner_exit=$null; runner_descendants_remaining=@(); runner_descendants_enumerated=0; runner_enumeration_incomplete=$false
    runner_verification_incomplete=$false; plan_before=$null; plan_after=$null; exit_code=$null; finished_utc=$null }
$errors, $restoreErrors = @(), @()
function Report($label) { if ($Test) { "TEST_MODE_ONLY $label" } else { $label } }
function Invoke-Checked($exe, $arguments) {
    $application = (Get-Command $exe -CommandType Application | Select-Object -First 1).Source
    $ErrorActionPreference = 'Continue'
    $result = & $application @arguments 2>$null
    if ($LASTEXITCODE -ne 0) { throw "$exe exited $LASTEXITCODE." }
    $result
}
function Read-Plan {
    $value = if ($Test) { Get-Content -Raw -LiteralPath $TestPlanFile } else { Invoke-Checked powercfg.exe @('/getactivescheme') }
    [guid][regex]::Match(($value -join ' '), '(?i)[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value
}
function Write-Plan($plan, [switch]$Restore) {
    if (!$Test) {
        $p = Start-Process powercfg.exe "/setactive $plan" -PassThru -WindowStyle Hidden
        $null = $p.Handle
        if (!$p.WaitForExit(10000)) { $p.Kill(); throw 'Plan write timeout.' }
        if ($p.ExitCode -ne 0) { throw 'Plan write failed.' }
    }
    elseif (!$Restore -and $TestFault -eq 'activation') { return }
    elseif ($Restore -and $TestFault -eq 'plan') { throw 'Injected plan restore failure.' }
    elseif (!$Restore -or $TestFault -ne 'mismatch') { Set-Content -LiteralPath $TestPlanFile -Value $plan }
}
function Quote-Arguments($arguments) {
    ($arguments | ForEach-Object { '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"' }) -join ' '
}
function Start-R($arguments, $step) {
    $exe = if ($Test -and $TestFault -eq "launch-$step") { "$temp/missing.exe" } else { $r }
    Start-Process -FilePath $exe -ArgumentList (Quote-Arguments $arguments) -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput "$temp/$step.out" -RedirectStandardError "$temp/$step.err"
}
function Stop-RTree($process) {
    if ($TestFault -eq 'survivor') { $process.Kill(); $null = $process.WaitForExit(1000); return }
    $killer = Start-Process taskkill.exe "/F /T /PID $($process.Id)" -PassThru -WindowStyle Hidden
    $null = $killer.Handle
    if (!$killer.WaitForExit(10000) -or $killer.ExitCode -ne 0 -or !$process.WaitForExit(1000)) { throw 'Process tree stop failed.' }
}
function Invoke-R($arguments, $step, $clock, $limit) {
    $process = Start-R $arguments $step
    $null = $process.Handle
    $wait = if ($clock) { [int][Math]::Max(0, $limit - $clock.ElapsedMilliseconds) } else { -1 }
    if (!$process.WaitForExit($wait)) {
        Stop-RTree $process
        throw "$step deadline expired."
    }
    if ($process.ExitCode -ne 0) { throw "$step exited $($process.ExitCode)." }
}
function Read-Keys($path, $column) {
    $keys = @{}
    foreach ($row in (Import-Csv -LiteralPath $path)) {
        $key = $row.$column
        if (!$key -or $keys.ContainsKey($key)) { throw 'DUPLICATE_OR_EMPTY_CSV_KEY' }
        $keys[$key] = $row.value
    }
    $keys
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
try {
    $testRoot = 'E:\ledgr-tmp\night-prep\aa-test'
    if (!$Test -and ($PSBoundParameters.Keys -like 'Test*')) { throw 'Test arguments in real mode.' }
    if ($Test) {
        if (!$TestPlanFile -or !$TestR -or $TestRecord -notmatch '^[Ee]:[/\\]' -or $TestRecord.Substring(2) -match '[:]|[. ](?:[/\\]|$)') { throw 'Test requires a plan file, a stub executable and an absolute record root.' }
        $records = [IO.Path]::GetFullPath($TestRecord).TrimEnd('\')
        if (!$records.StartsWith('E:\ledgr-tmp\night-prep\aa-test\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Test record is outside the test root.' }
        for ($dir = [IO.DirectoryInfo]$records; $dir; $dir = $dir.Parent) {
            if ($dir.Exists -and ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Test record crosses a reparse point.' }
        }
        Assert-TestPlan
        $r = (Get-Item -LiteralPath $TestR).FullName
        if ($r -ne "$testRoot\aa-deadline-stub.exe" -or (Get-FileHash -LiteralPath $r).Hash -ne '3B7783F7826F6487F5040C91967015F5D42E83BED7DD56092FCF366DA2287FE3') { throw 'Expected the test stub.' }
    }
    $timing, $declare, $labelCheck = "$Repo/dev/bench/timing", "$Declaration/dev/audit/ws3_ws9/night/declare.R", "$Declaration/dev/audit/ws3_ws9/cut43_gate/record_labels.R"
    $protocol, $gateCheck = "$timing/protocols/cut43-diagnostic-records-1", "$Repo/dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R"
    foreach ($file in @($Inputs, $declare, $labelCheck, $gateCheck, "$timing/check.R")) {
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Required calibration file missing: $file" }
    }
    $sha = Invoke-Checked git @('-C', $Repo, 'rev-parse', '--verify', "${Base}^{commit}")
    if ($sha -cne $accepted -or (Invoke-Checked git @('-C', $Repo, 'rev-parse', 'HEAD')) -cne $accepted) { throw 'Expected the accepted base.' }
    $null = & git -C $Repo symbolic-ref --quiet HEAD
    if ($LASTEXITCODE -ne 1 -or (Invoke-Checked git @('-C', $Repo, 'status', '--porcelain', '--untracked-files=all'))) { throw 'Expected a clean detached harness checkout.' }
    $out, $obs, $temp = "$records/aa", "$records/aa-observations", "$records/aa-tmp"
    $capture, $precheckCsv = "$records/aa-declaration.csv", "$records/aa-precheck.csv"
    foreach ($path in @($out, $capture, "$records/aa-labels.csv", "$records/aa-status.json")) {
        if (Test-Path -LiteralPath $path) { throw 'Calibration record or sidecar already exists.' }
    }
    foreach ($path in @($obs, $temp)) {
        $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        if ($item -and (!$item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or (Get-ChildItem -LiteralPath $path -Force))) { throw 'Calibration scratch must be absent or an empty ordinary directory.' }
    }
    if (!$Precheck -and !$Test -and (Get-Process | Where-Object ProcessName -Match '^(Rscript|Rterm|R|Rgui|rsession(?:-.*)?|ark|quarto|deno)$')) { throw 'Host process screen refused.' }
    if (!$Precheck -and !$Test -and (Invoke-Checked docker.exe @('ps', '-q'))) { throw 'A container is running.' }
    if (!$Precheck) {
        $proof = [IO.File]::OpenRead($precheckCsv)
        if ((Get-FileHash -InputStream $proof).Hash -ne $PrecheckSha256) { throw 'Precheck digest mismatch.' }
    }
    $oldPlan, $self = (Read-Plan), [Diagnostics.Process]::GetCurrentProcess()
    $oldAffinity = if ($Test) { '65535' } else { $self.ProcessorAffinity }
    $env:CUT43_INPUTS, $env:CUT43_OBSERVATIONS = $Inputs, $obs
    $env:R_LIBS_USER = '<home>/AppData/Local/R/win-library/4.6'
    $env:R_LIBS, $env:LC_ALL, $env:LEDGR_INTERNAL_DEBUG = '', 'English_United States.utf8', '0'
    $env:OMP_NUM_THREADS = $env:OPENBLAS_NUM_THREADS = $env:MKL_NUM_THREADS = '1'
    $env:PATH = 'C:/rtools45/usr/bin;C:/rtools45/x86_64-w64-mingw32.static.posix/bin;' + $env:PATH
    $captureArgs = @('--vanilla', $declare, $env:R_LIBS_USER, $Inputs, $Repo, $sha, $sha)
    if ($Precheck) {
        [IO.Directory]::CreateDirectory($records) | Out-Null
        $temp, $env:LEDGR_DECLARE_COMMAND = $records, 'precheck'
        Invoke-R ($captureArgs + @($precheckCsv, "$oldPlan", "$oldAffinity", 'cut64-base-aa', $out, 'precheck')) 'precheck'
        Report "PRECHECK_SHA256 $((Get-FileHash -LiteralPath $precheckCsv).Hash)"
        exit 0
    }
    $slot = [Diagnostics.Stopwatch]::StartNew()
    $status.plan_before = $oldPlan
    $handRestore = "powercfg.exe /setactive $oldPlan then powercfg.exe /getactivescheme"
    if (!$Test) { Report "PLAN_SAVED $oldPlan RESTORE IT BY HAND: $handRestore" }
    foreach ($path in @($obs, $temp)) { [IO.Directory]::CreateDirectory($path) | Out-Null }
    $env:TMPDIR = $env:TEMP = $env:TMP = $temp
    $statusPath = "$records/aa-status.json"
    Save-Status
    $runnerArgs = @('--vanilla', "$timing/runner.R", "--protocol=$protocol", "--base=$sha", "--candidate=$sha", '--label=cut64-base-aa', "--out=$out")
    Get-CimInstance Win32_Process -Filter "ProcessId=$PID" | Out-Null
    $runnerLimit = if ($TestFault -in 'runner-timeout','survivor') { 2500 } elseif ($TestFault -eq 'deadline') { 0 } else { [Math]::Min($runnerMinutes, $slotMinutes) * 60000 }
    try {
        $registered = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
        Write-Plan $registered
        if ((Read-Plan) -ne $registered) { throw 'Activation failed.' }
        if (!$Test) { $self.ProcessorAffinity = [IntPtr]0xFFFF }
        $env:LEDGR_DECLARE_COMMAND = Quote-Arguments (@($r) + $runnerArgs)
        $affinity = if ($Test) { '65535' } else { $self.ProcessorAffinity }
        $captureClock = [Diagnostics.Stopwatch]::StartNew()
        $captureLimit = if ($TestFault -eq 'capture-timeout') { 1000 } else { $captureMinutes * 60000 }
        Invoke-R ($captureArgs + @($capture, $registered, "$affinity", 'cut64-base-aa', $out, 'window', $precheckCsv)) 'capture' $captureClock $captureLimit
        if ($captureClock.ElapsedMilliseconds -ge $captureLimit) { throw 'Capture deadline expired.' }
        if ($slot.ElapsedMilliseconds -ge $runnerLimit) { throw 'Runner launch deadline expired.' }
        $runner = Start-R $runnerArgs 'runner'
        $status.runner_started = $true
        $null = $runner.Handle
        $timedOut = !$runner.WaitForExit([int][Math]::Max(0, $runnerLimit - $slot.ElapsedMilliseconds))
        if ($timedOut) {
            $known = [Collections.Generic.List[object]]::new()
            try {
                if ($runner.HasExited) { throw 'Runner exited before timeout enumeration.' }
                if ($Test) { $enumerations++ }
                $rows = Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,CreationDate
                $root = $rows | Where-Object ProcessId -eq $runner.Id
                if (!$root.CreationDate -or [Math]::Abs($root.CreationDate.ToUniversalTime().Ticks - $runner.StartTime.ToUniversalTime().Ticks) -ge 10) {
                    throw 'Runner identity missing from timeout enumeration.'
                }
                $byParent = $rows | Group-Object ParentProcessId -AsHashTable
                $known.Add($root)
                for ($i = 0; $i -lt $known.Count; $i++) {
                    $parent = $known[$i]
                    foreach ($child in $byParent[$parent.ProcessId]) {
                        if ($child.ProcessId -eq $runner.Id) { continue }
                        if (!$child.CreationDate) { $status.runner_enumeration_incomplete = $true; continue }
                        if ($child.CreationDate -ge $parent.CreationDate) { $known.Add($child) }
                    }
                }
            } catch { $errors += $_; $status.runner_enumeration_incomplete = $true }
            $status.runner_descendants_enumerated = [Math]::Max(0, $known.Count - 1)
            if ($Test) { $status.runner_descendant_ids = @($known | Select-Object -Skip 1 -ExpandProperty ProcessId) }
            try {
                if ($runner.HasExited) { throw 'Runner exited before timeout tree stop.' }
                Stop-RTree $runner
                $stopSucceeded = $true
            } finally {
                $status.runner_descendants_remaining = @(foreach ($child in ($known | Select-Object -Skip 1)) {
                    $process = $null
                    try {
                        try { $process = [Diagnostics.Process]::GetProcessById($child.ProcessId) } catch [ArgumentException] { continue }
                        $birth = $child.CreationDate.ToUniversalTime()
                        if (!$process.HasExited -and [Math]::Abs($process.StartTime.ToUniversalTime().Ticks - $birth.Ticks) -lt 10) {
                            [pscustomobject]@{ Id = $child.ProcessId; CreationTimeUtc = $process.StartTime.ToUniversalTime().ToString('o') }
                        }
                    } catch { $errors += $_; $status.runner_verification_incomplete = $true }
                    finally { if ($process) { $process.Dispose() } }
                })
            }
        } else { $status.runner_exit = $runner.ExitCode }
    } catch { $errors += $_ } finally {
        try { Write-Plan $oldPlan -Restore } catch { $restoreErrors += $_ }
        try {
            if (!$Test) { $self.ProcessorAffinity = $oldAffinity }
            elseif ($TestFault -eq 'affinity') { throw 'Injected affinity restore failure.' }
            $restoredAffinity = if (!$Test) { $self.ProcessorAffinity } elseif ($TestFault -eq 'affinity-readback') { 0 } else { $oldAffinity }
            if ($restoredAffinity -ne $oldAffinity) { throw 'Restored affinity differs.' }
        } catch { $restoreErrors += "AFFINITY_NOT_RESTORED: $_" }
        try {
            $status.plan_after = Read-Plan
            if ($status.plan_after -ne $oldPlan) { throw 'Restored plan differs.' }
        } catch { $restoreErrors += $_ }
    }
    if ($TestFault -eq 'cleanup') { throw 'Injected cleanup exception.' }
    if ($runner) { $runner.Dispose() }
} catch { $errors += $_ }
$code = 2
if ($restoreErrors) {
    if ($Test) { Report 'RESTORATION_FAILED' } else { Report "RESTORATION_FAILED RESTORE IT BY HAND: $handRestore" }
    if ($restoreErrors -like 'AFFINITY_NOT_RESTORED:*') { Report 'AFFINITY_NOT_RESTORED' }
    $code = 3
}
if (!$Test -and !$restoreErrors -and $status.plan_after) { Report "PLAN_RESTORED $($status.plan_after)" }
if ($Test -and $status.runner_started) { Report "RUNNER_ENUMERATIONS $([int]$enumerations)" }
if (!$status.runner_started) { Report 'WINDOW_NOT_RUN' }
elseif ($timedOut) {
    $reason = if ($status.runner_descendants_remaining.Count) { 'RUNNER_DEADLINE_KNOWN_DESCENDANTS_REMAIN' }
        elseif (!$stopSucceeded -or $status.runner_enumeration_incomplete -or $status.runner_verification_incomplete) { 'RUNNER_DEADLINE_KNOWN_DESCENDANTS_UNCERTAIN' }
        else { 'RUNNER_DEADLINE_KNOWN_DESCENDANTS_GONE' }
    Report "RUNNER_DESCENDANTS_REMAINING $($status.runner_descendants_remaining.Count)"
    Report "WINDOW_INVALID $reason RETURN_TO_MAINTAINER_NO_RETRY"
}
elseif ($restoreErrors -or $errors -or $status.runner_exit -ne 0) { Report 'WINDOW_INVALID' }
elseif (!$restoreErrors) {
    $code = 7
    try {
        $cap = Read-Keys $capture 'name'
        $sessionFile = Get-Item -LiteralPath "$out/attempt-1/session.csv"
        $session = Read-Keys $sessionFile.FullName 'key'
        $cliLabel = ($runnerArgs | Where-Object { $_ -clike '--label=*' }) -join ' '
        if ($cap.command -cne (Quote-Arguments (@($r) + $runnerArgs))) { throw 'Captured command differs.' }
        if ([IO.Path]::GetFullPath($cap.out) -ne $sessionFile.Directory.Parent.FullName -or [IO.Path]::GetFullPath($cap.attempt) -ne $sessionFile.Directory.FullName -or
            $cap.out_basename -cne $sessionFile.Directory.Parent.Name -or $cap.out_basename -cne $session.label -or $sessionFile.Directory.Name -cne "attempt-$($session.attempt)" -or
            $cliLabel -cne "--label=$($cap.cli_label)") { throw 'Declaration does not match the calibration attempt.' }
        $code = 4; Invoke-R @('--vanilla', "$timing/check.R", "--protocol=$protocol", "--record=$out/attempt-1", '--aa') 'shared'
        $code = 5; Invoke-R @('--vanilla', $gateCheck, "$out/attempt-1", $obs) 'gates'
        $code = 6; Invoke-R @('--vanilla', $labelCheck, "$out/attempt-1/raw.csv", "$out/attempt-1/raw.csv", "$records/aa-labels.csv") 'labels'
        if (Select-String -Quiet -LiteralPath "$temp/labels.out" -Pattern 'LABELS_DIFFER') { throw 'LABELS_DIFFER' }
        $code = 0
    } catch {
        $errors += $_
        if ($_.Exception.Message -eq 'DUPLICATE_OR_EMPTY_CSV_KEY') { Report 'DUPLICATE_OR_EMPTY_CSV_KEY' }
        Report "CALIBRATION_NOT_PASSED $(@{4='shared checker'; 5='gates'; 6='work labels'; 7='declaration identity'}[$code])"
    }
}
try { if ($statusPath) {
    $status.stage = if ($restoreErrors) { 'restore_failed' } elseif ($timedOut) { 'timed_out' }
        elseif (!$code) { 'completed' } elseif ($code -ge 4 -or $status.runner_exit -gt 0) { 'not_passed' } else { 'failed' }
    $status.exit_code, $status.finished_utc = $code, [datetime]::UtcNow.ToString('o')
    if ($errors -or $restoreErrors) { ($restoreErrors + $errors) | Out-File -LiteralPath "$records/aa-driver.log" -Encoding UTF8 }
    if ($timedOut) {
        [pscustomobject]$status | Select-Object runner_descendants_enumerated, runner_descendants_remaining, runner_enumeration_incomplete, runner_verification_incomplete |
            ConvertTo-Json | Out-File -LiteralPath "$records/aa-driver.log" -Encoding UTF8 -Append
    }
    Save-Status
} } catch { Report 'STATUS_WRITE_FAILED'; if (!$code) { $code = 2 } }
if ($proof) { $proof.Dispose() }
if (!$code) { Report 'CALIBRATION_COMPLETED' }
exit $code
