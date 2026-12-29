# Usage: powershell -File pin_capture_priority_memory.ps1 <pin-lib> <recipes> <records> <fresh-out>
# External read-only process observation; one recorded recipe at a time.
param(
  [Parameter(Mandatory=$true, Position=0)][string]$PinLibrary,
  [Parameter(Mandatory=$true, Position=1)][string]$Recipes,
  [Parameter(Mandatory=$true, Position=2)][string]$Records,
  [Parameter(Mandatory=$true, Position=3)][string]$FreshOutput
)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $FreshOutput) { throw 'Output must be fresh.' }
$taskMemoryOut = [IO.Path]::GetFullPath($FreshOutput).Replace('\','/')
if (-not $taskMemoryOut.StartsWith('E:/ledgr-tmp/pin-port-all/')) { throw 'Use the scratch root.' }
New-Item -ItemType Directory -Path $taskMemoryOut | Out-Null
$taskPriorTemp = @($env:TMP,$env:TEMP,$env:TMPDIR)
$taskMemoryTemp = Join-Path $taskMemoryOut 'r-temp'
New-Item -ItemType Directory -Path $taskMemoryTemp | Out-Null
$env:TMP = $taskMemoryTemp; $env:TEMP = $taskMemoryTemp; $env:TMPDIR = $taskMemoryTemp
try {
# ToolHelp reads process IDs and parent IDs without the CIM service. The
# snapshot stays in memory; no unrelated process metadata is written.
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
public class PriorityMemory {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
  struct Entry {
    public uint size, uses, id;
    public UIntPtr heap;
    public uint module, threads, parent;
    public int priority;
    public uint flags;
    [MarshalAs(UnmanagedType.ByValTStr,SizeConst=260)] public string name;
  }
  [DllImport("kernel32.dll", SetLastError=true)] static extern IntPtr CreateToolhelp32Snapshot(uint flags,uint id);
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] static extern bool Process32FirstW(IntPtr snapshot,ref Entry entry);
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] static extern bool Process32NextW(IntPtr snapshot,ref Entry entry);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
  public static long[] Sample(int root) {
    var snap=CreateToolhelp32Snapshot(2,0);
    if(snap==new IntPtr(-1)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
    var entries=new List<Entry>();
    var e=new Entry(); e.size=(uint)Marshal.SizeOf(typeof(Entry));
    try { if(Process32FirstW(snap,ref e)) do { entries.Add(e); } while(Process32NextW(snap,ref e)); }
    finally { CloseHandle(snap); }
    var ids=new HashSet<uint>(); ids.Add((uint)root);
    bool changed=true;
    while(changed) { changed=false; foreach(var row in entries) if(ids.Contains(row.parent) && ids.Add(row.id)) changed=true; }
    long bytes=0,count=0;
    foreach(var row in entries) if(ids.Contains(row.id) &&
      (row.name.Equals("Rscript.exe",StringComparison.OrdinalIgnoreCase) ||
       row.name.Equals("Rterm.exe",StringComparison.OrdinalIgnoreCase) || row.name.Equals("R.exe",StringComparison.OrdinalIgnoreCase))) {
      try { using(var p=Process.GetProcessById((int)row.id)) { bytes+=p.WorkingSet64; count++; } }
      catch(ArgumentException) {} catch(InvalidOperationException) {}
    }
    return new long[]{bytes,count};
  }
}
'@
$taskMemoryRows = @()
foreach ($taskMemoryId in @('fe_bar_native','fe_declared','s5_workers_sizing')) {
  $taskStdout = Join-Path $taskMemoryOut "$taskMemoryId.stdout.txt"
  $taskStderr = Join-Path $taskMemoryOut "$taskMemoryId.stderr.txt"
  $taskScript = Join-Path $PSScriptRoot 'pin_capture_priority_probe.R'
  $taskArgValues = @('--vanilla',$taskScript,$PinLibrary,$Recipes,$Records,"$taskMemoryOut/$taskMemoryId",'feasibility',$taskMemoryId)
  $taskArgLine = ($taskArgValues | ForEach-Object { '"' + $_.Replace('"','\"') + '"' }) -join ' '
  $taskClock = [Diagnostics.Stopwatch]::StartNew()
  $taskProcess = Start-Process -FilePath 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' -ArgumentList $taskArgLine -PassThru -WindowStyle Hidden -RedirectStandardOutput $taskStdout -RedirectStandardError $taskStderr
  $taskHandle = $taskProcess.Handle
  $taskPeak = 0L; $taskMaxCount = 0L; $taskSamples = 0L
  try { while (-not $taskProcess.HasExited) {
    $taskSample = [PriorityMemory]::Sample($taskProcess.Id)
    $taskPeak = [Math]::Max($taskPeak,$taskSample[0])
    $taskMaxCount = [Math]::Max($taskMaxCount,$taskSample[1])
    $taskSamples++
    Start-Sleep -Milliseconds 100
    $taskProcess.Refresh()
  } } finally { $taskProcess.WaitForExit() }
  $taskClock.Stop()
  # Personal locators are never retained in logs, including a failed attempt.
  foreach ($taskLog in @($taskStdout,$taskStderr)) {
    $taskText = [IO.File]::ReadAllText($taskLog)
    $taskText = [regex]::Replace($taskText,'(?i)[a-z]:[/\\]+users[/\\]+[^/\\\s"'':;]+','<HOME>')
    [IO.File]::WriteAllText($taskLog,$taskText,[Text.UTF8Encoding]::new($false))
  }
  if ($null -eq $taskProcess.ExitCode -or $taskProcess.ExitCode -ne 0) { throw "Memory rerun failed or exit unavailable: $taskMemoryId" }
  $taskGate = Import-Csv -LiteralPath "$taskMemoryOut/$taskMemoryId/table_digests.csv"
  if (@($taskGate | Where-Object { $_.equal -ne 'TRUE' }).Count) { throw 'Memory rerun differs from recorded outcomes.' }
  if ($taskMaxCount -lt 3) { throw 'Observer did not witness the parent and two recipe workers.' }
  $taskMemoryRows += [pscustomobject]@{workload=$taskMemoryId; sampled_peak_r_tree_mib=$taskPeak/1MB;
    samples=$taskSamples; max_r_processes=$taskMaxCount; elapsed_process_minutes=$taskClock.Elapsed.TotalMinutes;
    outcome_tables=$taskGate.Count; interval_ms=100}
  $taskMemoryRows | Export-Csv -LiteralPath "$taskMemoryOut/process_memory.csv" -NoTypeInformation
  Write-Output "$taskMemoryId process-tree memory observed"
}
} finally {
  $env:TMP = $taskPriorTemp[0]; $env:TEMP = $taskPriorTemp[1]; $env:TMPDIR = $taskPriorTemp[2]
}
