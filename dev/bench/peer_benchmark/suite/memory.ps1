param([ValidateSet('functions','witness','child')][string]$SamplerMode='functions', [string]$WitnessOut)
$ErrorActionPreference = 'Stop'
function Get-TreeMemory([int]$RootId, [string]$Phase) {
  $processRows = @(Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId)
  $ids = New-Object 'System.Collections.Generic.HashSet[int]'
  [void]$ids.Add($RootId)
  do {
    $count = $ids.Count
    foreach ($row in $processRows) {
      if ($ids.Contains([int]$row.ParentProcessId)) { [void]$ids.Add([int]$row.ProcessId) }
    }
  } while ($ids.Count -ne $count)
  $stamp = [DateTime]::UtcNow.ToString('o')
  foreach ($processId in $ids) {
    $p = Get-Process -Id $processId -ErrorAction SilentlyContinue
    if ($null -ne $p) {
      try { $affinity=$p.ProcessorAffinity.ToInt64() } catch { continue }
      [pscustomobject]@{ utc=$stamp; phase=$Phase; root_pid=$RootId; pid=$processId;
        working_set=[double]$p.WorkingSet64; private_bytes=[double]$p.PrivateMemorySize64;
        affinity=$affinity; cpu_sec=[double]$p.CPU }
    }
  }
}
function Get-MemoryPhases($Samples) {
  $trees = @($Samples | Group-Object utc | ForEach-Object {
    [pscustomobject]@{ utc=$_.Name; phase=$_.Group[0].phase;
      working_set=($_.Group | Measure-Object working_set -Sum).Sum;
      private_bytes=($_.Group | Measure-Object private_bytes -Sum).Sum;
      processes=$_.Count }
  })
  @($trees | Group-Object phase | ForEach-Object {
    [pscustomobject]@{ phase=$_.Name; samples=$_.Count;
      peak_working_set=($_.Group | Measure-Object working_set -Maximum).Maximum;
      peak_private_bytes=($_.Group | Measure-Object private_bytes -Maximum).Maximum;
      max_processes=($_.Group | Measure-Object processes -Maximum).Maximum }
  })
}
if ($SamplerMode -eq 'child') {
  $buffer = New-Object byte[] (128MB)
  for ($i=0; $i -lt $buffer.Length; $i+=4096) { $buffer[$i]=1 }
  [IO.File]::WriteAllText((Join-Path $WitnessOut 'allocated.txt'),[string]$PID)
  Start-Sleep -Seconds 4
  [GC]::KeepAlive($buffer)
}
if ($SamplerMode -eq 'witness') {
  [void](New-Item -ItemType Directory -Path $WitnessOut)
  $start = New-Object Diagnostics.ProcessStartInfo
  $start.FileName = 'C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe'
  $start.Arguments = '-NoProfile -File "{0}" -SamplerMode child -WitnessOut "{1}"' -f $PSCommandPath,$WitnessOut
  $start.UseShellExecute=$false
  $start.CreateNoWindow=$true
  $child = [Diagnostics.Process]::Start($start)
  $samples = New-Object 'System.Collections.Generic.List[object]'
  while (-not $child.HasExited) {
    foreach ($sample in @(Get-TreeMemory $PID 'witness')) { $samples.Add($sample) }
    Start-Sleep -Milliseconds 250
  }
  $all = @(Get-MemoryPhases $samples.ToArray())
  $gutted = @(Get-MemoryPhases @($samples | Where-Object pid -ne $child.Id))
  $detected = $all[0].peak_private_bytes-$gutted[0].peak_private_bytes -gt 100MB
  if (-not $detected -or $all[0].max_processes -lt 2) { throw 'Allocating descendant attribution witness failed' }
  $samples.ToArray() | Export-Csv -NoTypeInformation -Path (Join-Path $WitnessOut 'samples.csv')
  [pscustomobject]@{ child_pid=$child.Id; allocated_bytes=128MB;
    peak_with_child=$all[0].peak_private_bytes; peak_without_child=$gutted[0].peak_private_bytes;
    omitted_child_detected=$detected; interval_ms=250 } |
    Export-Csv -NoTypeInformation -Path (Join-Path $WitnessOut 'gut.csv')
  Write-Host 'PASS: real 128MiB descendant omitted by gut; attribution difference detected.'
}
