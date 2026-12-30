# A/A calibration on the accepted Cut 64 base, using cut43-diagnostic-records-1.
# Killing PowerShell or closing its window can leave the registered plan active with no automatic restore.
# Run powercfg.exe /setactive <saved-GUID> then powercfg.exe /getactivescheme and compare the GUID.
# Operator pre-flight
# [ ] Obtain numbered exclusive 70-minute clearance, M1 hand-back and maintainer disposition of corrections.
# [ ] Verify clean detached 1c07054f8, reviewed working driver and declaration checkout, frozen bundle and external checker hashes.
# [ ] Confirm registered host, R/toolchain, dependency libraries, archive attributes, registry and sealed inputs.
# [ ] Confirm all R processes including rsession variants, Quarto, deno and containers absent. Verify Docker query succeeded.
# [ ] Reserve output exclusively. Confirm no record, capture, scratch, labels or stale sidecars and sufficient temporary space.
# [ ] Save original GUID and affinity independently. Keep the manual restore command available outside the measurement console.
# [ ] Verify four arguments, space-free harness path, matching declaration/session identity and attempt-1 destination.
# [ ] Launch once. Verify restoration afterward. Any interruption, invalidity or screen failure returns to the maintainer without retry.
param(
    [Parameter(Mandatory=$true)][string]$Base, [Parameter(Mandatory=$true)][string]$Repo,
    [Parameter(Mandatory=$true)][string]$Inputs, [Parameter(Mandatory=$true)][string]$Declaration,
    [switch]$Test, [string]$TestPlanFile, [string]$TestR, [string]$TestRecord, [string]$TestFault
)
$ErrorActionPreference = 'Stop'
$accepted = '1c07054f87229dcc99bc8fdce5f94f2b55b6da3a'
$records = 'E:/ledgr-tmp/ws3-ws9-cut64-base'
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$status = [ordered]@{ stage="started"; test_mode=[bool]$Test; started_utc=[datetime]::UtcNow.ToString('o'); runner_started=$false
    runner_exit=$null; plan_before=$null; plan_after=$null; exit_code=$null; finished_utc=$null }
$errors = @()
$restoreErrors = @()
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
        if (!$p.WaitForExit(10000)) {
            $p.Kill()
            throw 'Plan write timeout.'
        }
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
function Invoke-R($arguments, $step) {
    $process = Start-R $arguments $step
    $null = $process.Handle
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) { throw "$step exited $($process.ExitCode)." }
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
    # Establish the accepted checkout and private record before any host changes.
    if ($Test) {
        if (!$TestPlanFile -or !$TestR -or $TestRecord -notmatch '^[Ee]:[/\\]' -or $TestRecord.Substring(2) -match '[:]|[. ](?:[/\\]|$)') { throw 'Test requires a plan file, a stub executable and an absolute record root.' }
        $records = [IO.Path]::GetFullPath($TestRecord).TrimEnd('\')
        if (!$records.StartsWith('E:\ledgr-tmp\night-prep\aa-test\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Test record is outside the test root.' }
        for ($dir = [IO.DirectoryInfo]$records; $dir; $dir = $dir.Parent) {
            if ($dir.Exists -and ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Test record crosses a reparse point.' }
        }
        Assert-TestPlan
        $r = (Get-Item -LiteralPath $TestR).FullName
        if ($r -ne "$testRoot\aa-stub.exe" -or (Get-FileHash -LiteralPath $r).Hash -ne '7CBE5355516B0A540E3DA4C1A544DCB526F618DA511DF5A7FBD16F0068B82C8E') { throw 'Expected the test stub.' }
    }
    $sha = Invoke-Checked git @('-C', $Repo, 'rev-parse', '--verify', "${Base}^{commit}")
    if ($sha -cne $accepted -or (Invoke-Checked git @('-C', $Repo, 'rev-parse', 'HEAD')) -cne $accepted) { throw 'Expected the accepted base.' }
    $null = & git -C $Repo symbolic-ref --quiet HEAD
    if ($LASTEXITCODE -ne 1 -or (Invoke-Checked git @('-C', $Repo, 'status', '--porcelain', '--untracked-files=all'))) { throw 'Expected a clean detached harness checkout.' }
    $timing = "$Repo/dev/bench/timing"
    $protocol = "$timing/protocols/cut43-diagnostic-records-1"
    $gates = "$Repo/dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R"
    $declare = "$Declaration/dev/audit/ws3_ws9/night/declare.R"
    $labelCheck = "$Declaration/dev/audit/ws3_ws9/cut43_gate/record_labels.R"
    foreach ($path in @($Inputs, $declare, $labelCheck)) { if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw 'Missing calibration input.' } }
    $out = "$records/aa"
    $obs = "$records/aa-observations"
    $temp = "$records/aa-tmp"
    $capture = "$records/aa-declaration.csv"
    foreach ($path in @($out, $capture, "$records/aa-labels.csv", "$records/aa-status.json")) {
        if (Test-Path -LiteralPath $path) { throw 'Calibration record or sidecar already exists.' }
    }
    foreach ($path in @($obs, $temp)) {
        if ((Test-Path -LiteralPath $path) -and (!(Test-Path -LiteralPath $path -PathType Container) -or (Get-ChildItem -LiteralPath $path -Force))) { throw 'Calibration scratch must be absent or empty.' }
    }
    if (!$Test -and (Get-Process | Where-Object ProcessName -Match '^(Rscript|Rterm|R|Rgui|rsession(?:-.*)?|ark|quarto|deno)$')) { throw 'Host process screen refused.' }
    if (!$Test -and (Invoke-Checked docker.exe @('ps', '-q'))) { throw 'A container is running.' }
    $oldPlan = Read-Plan
    $status.plan_before = $oldPlan
    $handRestore = "powercfg.exe /setactive $oldPlan then powercfg.exe /getactivescheme"
    if (!$Test) { Report "PLAN_SAVED $oldPlan RESTORE IT BY HAND: $handRestore" }
    $self = [Diagnostics.Process]::GetCurrentProcess()
    $oldAffinity = if ($Test) { '65535' } else { $self.ProcessorAffinity }
    [IO.Directory]::CreateDirectory($obs) | Out-Null
    [IO.Directory]::CreateDirectory($temp) | Out-Null
    $statusPath = "$records/aa-status.json"
    Save-Status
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
    # Capture precheck runs with the original host settings.
    $captureArgs = @('--vanilla', $declare, $env:R_LIBS_USER, $Inputs, $Repo, $sha, $sha)
    $runnerArgs = @('--vanilla', "$timing/runner.R", "--protocol=$protocol", "--base=$sha", "--candidate=$sha", '--label=cut64-base-aa', "--out=$out")
    $env:LEDGR_DECLARE_COMMAND = 'precheck'
    $precheck = "$temp/declaration-precheck.csv"
    Invoke-R ($captureArgs + @($precheck, "$oldPlan", "$oldAffinity", 'cut64-base-aa', $out, 'precheck')) 'precheck'
    $deadline = [datetime]::UtcNow.AddMinutes(70)
    # Capture runs a few seconds before the first slot, before arm installation.
    try {
        $registered = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
        Write-Plan $registered
        if ((Read-Plan) -ne $registered) { throw 'Activation failed.' }
        if (!$Test) { $self.ProcessorAffinity = [IntPtr]0xFFFF }
        $env:LEDGR_DECLARE_COMMAND = Quote-Arguments (@($r) + $runnerArgs)
        $affinity = if ($Test) { '65535' } else { $self.ProcessorAffinity }
        Invoke-R ($captureArgs + @($capture, $registered, "$affinity", 'cut64-base-aa', $out, 'window', $precheck)) 'capture'
        $runner = Start-R $runnerArgs 'runner'
        $status.runner_started = $true
        $null = $runner.Handle
        $runner.WaitForExit()
        $status.runner_exit = $runner.ExitCode
        if ($TestFault -eq 'deadline') { $deadline = [datetime]::MinValue }
    } catch { $errors += $_ } finally {
        try { Write-Plan $oldPlan -Restore } catch { $restoreErrors += $_ }
        try {
            if (!$Test) { $self.ProcessorAffinity = $oldAffinity }
            elseif ($TestFault -eq 'affinity') { throw 'Injected affinity restore failure.' }
        } catch {
            $affinityFailed = $true
            $restoreErrors += $_
        }
        try {
            $status.plan_after = Read-Plan
            if ($status.plan_after -ne $oldPlan) { throw 'Restored plan differs.' }
        } catch { $restoreErrors += $_ }
    }
    $timedOut = [datetime]::UtcNow -ge $deadline
    if ($timedOut) { $errors += 'Slot expired.' }
    if ($TestFault -eq 'cleanup') { throw 'Injected cleanup exception.' }
    if ($runner) { $runner.Dispose() }
} catch { $errors += $_ }
# Report restoration first, then whether calibration entered the runner.
$code = 2
if ($restoreErrors) {
    if ($Test) { Report 'RESTORATION_FAILED' } else { Report "RESTORATION_FAILED RESTORE IT BY HAND: $handRestore" }
    if ($affinityFailed) { Report 'AFFINITY_NOT_RESTORED' }
    $code = 3
}
if (!$Test -and !$restoreErrors -and $status.plan_after) { Report "PLAN_RESTORED $($status.plan_after)" }
if (!$status.runner_started) { Report 'WINDOW_NOT_RUN' }
elseif ($restoreErrors -or $errors -or $status.runner_exit -ne 0) { Report 'WINDOW_INVALID' }
elseif (!$restoreErrors) {
    # Match the declaration, exact launch label and persisted attempt before checking.
    $code = 7
    try {
        $cap = @{}
        Import-Csv -LiteralPath $capture | ForEach-Object { $cap[$_.name] = $_.value }
        $sessionFile = Get-Item -LiteralPath "$out/attempt-1/session.csv"
        $session = @{}
        Import-Csv -LiteralPath $sessionFile.FullName | ForEach-Object { $session[$_.key] = $_.value }
        $cliLabel = ($runnerArgs | Where-Object { $_ -clike '--label=*' }) -join ' '
        if ($cap.command -cne (Quote-Arguments (@($r) + $runnerArgs))) { throw 'Captured command differs.' }
        if ([IO.Path]::GetFullPath($cap.out) -ne $sessionFile.Directory.Parent.FullName -or [IO.Path]::GetFullPath($cap.attempt) -ne $sessionFile.Directory.FullName -or
            $cap.out_basename -cne $sessionFile.Directory.Parent.Name -or $cap.out_basename -cne $session.label -or $sessionFile.Directory.Name -cne "attempt-$($session.attempt)" -or
            $cliLabel -cne "--label=$($cap.cli_label)") { throw 'Declaration does not match the calibration attempt.' }
        $code = 4
        Invoke-R @('--vanilla', "$timing/check.R", "--protocol=$protocol", "--record=$out/attempt-1", '--aa') 'shared'
        $code = 5
        Invoke-R @('--vanilla', $gates, "$out/attempt-1", $obs) 'gates'
        $code = 6
        Invoke-R @('--vanilla', $labelCheck, "$out/attempt-1/raw.csv", "$out/attempt-1/raw.csv", "$records/aa-labels.csv") 'labels'
        if (Select-String -Quiet -LiteralPath "$temp/labels.out" -Pattern 'LABELS_DIFFER') { throw 'LABELS_DIFFER' }
        $code = 0
    } catch {
        $errors += $_
        Report "CALIBRATION_NOT_PASSED $(@{4='shared checker'; 5='gates'; 6='work labels'; 7='declaration identity'}[$code])"
    }
}
try { if ($statusPath) {
    $status.stage = if ($restoreErrors) { 'restore_failed' } elseif ($timedOut) { 'timed_out' }
        elseif (!$code) { 'completed' } elseif ($code -ge 4 -or $status.runner_exit -gt 0) { 'not_passed' } else { 'failed' }
    $status.exit_code = $code
    $status.finished_utc = [datetime]::UtcNow.ToString('o')
    if ($errors -or $restoreErrors) { ($restoreErrors + $errors) | Out-File -LiteralPath "$records/aa-driver.log" -Encoding UTF8 }
    Save-Status
} } catch {
    Report 'STATUS_WRITE_FAILED'
    if (!$code) { $code = 2 }
}
if (!$code) { Report 'CALIBRATION_COMPLETED' }
exit $code
