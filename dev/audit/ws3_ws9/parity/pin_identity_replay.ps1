# Usage: powershell -File pin_identity_replay.ps1 <pin-lib> <pin-source> <records> <current-lib> <fresh-out>
# Optional: -PinOnly|-FactsOnly -Workloads <ids> -RecordedLocations [-LocationBaseline <absent-location-probe.csv>]
param([Parameter(Mandatory=$true,Position=0)][string]$PinLibrary,
  [Parameter(Mandatory=$true,Position=1)][string]$PinSource,
  [Parameter(Mandatory=$true,Position=2)][string]$Records,
  [Parameter(Mandatory=$true,Position=3)][string]$CurrentLibrary,
  [Parameter(Mandatory=$true,Position=4)][string]$FreshOutput,
  [string]$Workloads='', [switch]$PinOnly, [switch]$RestartOnly, [switch]$CurrentOnly,
  [switch]$RecordedLocations, [switch]$FactsOnly, [string]$LocationBaseline='')
$ErrorActionPreference = 'Stop'
$taskRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../..')).Replace('\','/')
$taskOut = [IO.Path]::GetFullPath($FreshOutput).Replace('\','/')
if (-not $taskOut.StartsWith('E:/ledgr-tmp/pin-port-all/') -or (Test-Path -LiteralPath $taskOut)) { throw 'Output must be fresh in scratch.' }
$taskInputs = @($PinLibrary,$PinSource,$Records,$CurrentLibrary) | ForEach-Object { (Resolve-Path -LiteralPath $_).Path.Replace('\','/') }
New-Item -ItemType Directory -Path $taskOut | Out-Null
$taskPriorTemp = @($env:TMP,$env:TEMP,$env:TMPDIR)
$taskTemp = Join-Path $taskOut 'r-temp'
New-Item -ItemType Directory -Path $taskTemp | Out-Null
$env:TMP=$taskTemp; $env:TEMP=$taskTemp; $env:TMPDIR=$taskTemp
function Get-TaskInventory {
  foreach ($i in 0..2) {
    $taskInputRoot=$taskInputs[$i]
    Get-ChildItem -LiteralPath $taskInputRoot -Recurse -File -Force | ForEach-Object {
      [pscustomobject]@{input=$i;path=$_.FullName.Substring($taskInputRoot.Length).Replace('\','/');length=$_.Length;modified=$_.LastWriteTimeUtc.Ticks}
    }
  }
}
function Invoke-TaskR([string]$Script,[string[]]$Arguments) {
  & 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla (Join-Path $PSScriptRoot $Script) @Arguments
  if ($LASTEXITCODE -ne 0) { throw "R stage failed: $Script" }
}
try {
  $taskBefore=@(Get-TaskInventory)
  $taskBefore | Export-Csv -LiteralPath "$taskOut/readonly_before.csv" -NoTypeInformation
  & python -B (Join-Path $PSScriptRoot 'pin_capture_priority_extract.py') $taskRoot "$taskOut/recipes"
  if ($LASTEXITCODE -ne 0) { throw 'Extraction failed.' }
  # Overflow recipes share the recording commit; reuse the prep-8 extractor for everything else.
  $taskGitDir=(Get-Content -Raw -LiteralPath (Join-Path $taskRoot '.git')).Trim().Substring(8)
  $taskOverflow=& git "--git-dir=$taskGitDir" show 'e3751521a8d7db72df459e2d94cd5017d1cbfa17:dev/lean_core/parity/loop_workloads_overflow.R'
  if ($LASTEXITCODE -ne 0) { throw 'Overflow extraction failed.' }
  [IO.File]::WriteAllLines("$taskOut/recipes/dev/lean_core/parity/loop_workloads_overflow.R",$taskOverflow,[Text.UTF8Encoding]::new($false))
  $taskInventory=Import-Csv -LiteralPath 'E:/ledgr-tmp/pin-port-all/prep8-complete/identity-analysis/changed_identity_inventory.csv'
  $taskIds=(@($taskInventory.workload | Sort-Object -Unique | Where-Object {$_ -notin @('fe_bar_native','fe_declared')}) -join ',')
  $taskPinIds="$taskIds,s5_restart_opening,s5_restart_plain"
  if ($Workloads) { $taskPinIds=$Workloads; $taskIds=$Workloads }
  if ($FactsOnly) {
    $taskFactArgs=@($taskInputs[0],$taskRoot,"$taskOut/recipes",$taskInputs[2],"$taskOut/old",'old',$taskPinIds)
    if ($RecordedLocations) { $taskFactArgs+= 'recorded-locations' }
    if ($LocationBaseline) { $taskFactArgs+= $LocationBaseline }
    Invoke-TaskR 'pin_owed_facts.R' $taskFactArgs
  } elseif (-not $RestartOnly -and -not $CurrentOnly) {
    $taskPinArgs=@($taskInputs[0],"$taskOut/recipes",$taskInputs[2],"$taskOut/old",'feasibility',$taskPinIds)
    if ($RecordedLocations) { $taskPinArgs+= 'recorded-locations' }
    if ($LocationBaseline) { $taskPinArgs+= $LocationBaseline }
    Invoke-TaskR 'pin_identity_replay_pin.R' $taskPinArgs
  }
  if (-not $PinOnly -and -not $RestartOnly -and -not $FactsOnly) {
    Invoke-TaskR 'pin_identity_replay_current.R' @($taskInputs[3],$taskRoot,$taskInputs[2],"$taskOut/new",$taskIds,"$taskOut/recipes")
  }
  if (-not $PinOnly -and -not $CurrentOnly -and -not $FactsOnly) {
    Invoke-TaskR 'pin_identity_replay_restart.R' @($taskInputs[3],"$taskOut/recipes",$taskInputs[2],"$taskOut/restart")
  }
} finally {
  $taskAfter=@(Get-TaskInventory)
  $taskAfter | Export-Csv -LiteralPath "$taskOut/readonly_after.csv" -NoTypeInformation
  $env:TMP=$taskPriorTemp[0]; $env:TEMP=$taskPriorTemp[1]; $env:TMPDIR=$taskPriorTemp[2]
  if (@(Compare-Object $taskBefore $taskAfter -Property input,path,length,modified -SyncWindow 0).Count) { throw 'Read-only inventory changed.' }
}
