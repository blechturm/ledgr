# Usage: powershell -File pin_capture_priority.ps1 <pin-lib> <pin-source> <records> <current-lib> <prep6-capture> <fresh-out>
# One parent R session at a time; only recorded recipes start their workers.
param(
  [Parameter(Mandatory=$true, Position=0)][string]$PinLibrary,
  [Parameter(Mandatory=$true, Position=1)][string]$PinSource,
  [Parameter(Mandatory=$true, Position=2)][string]$Records,
  [Parameter(Mandatory=$true, Position=3)][string]$CurrentLibrary,
  [Parameter(Mandatory=$true, Position=4)][string]$CurrentCapture,
  [Parameter(Mandatory=$true, Position=5)][string]$FreshOutput
)
$ErrorActionPreference = 'Stop'
$taskRscript = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$taskOut = [IO.Path]::GetFullPath($FreshOutput).Replace('\','/')
if (-not $taskOut.StartsWith('E:/ledgr-tmp/pin-port-all/') -or (Test-Path -LiteralPath $taskOut)) {
  throw 'Output must be fresh beneath the task scratch root.'
}
$taskRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../..')).Replace('\','/')
$taskInputs = @($PinLibrary, $PinSource, $Records, $CurrentLibrary, $CurrentCapture) | ForEach-Object {
  (Resolve-Path -LiteralPath $_).Path.Replace('\','/')
}
New-Item -ItemType Directory -Path $taskOut | Out-Null
$taskPriorTemp = @($env:TMP, $env:TEMP, $env:TMPDIR)
$taskTemp = Join-Path $taskOut 'r-temp'
New-Item -ItemType Directory -Path $taskTemp | Out-Null
$env:TMP = $taskTemp; $env:TEMP = $taskTemp; $env:TMPDIR = $taskTemp
function Invoke-TaskR([string]$Script, [string[]]$Arguments) {
  & $taskRscript --vanilla (Join-Path $PSScriptRoot $Script) @Arguments
  if ($LASTEXITCODE -ne 0) { throw "R stage failed: $Script" }
}
function Get-TaskInventory {
  $taskManifest = foreach ($i in 0..2) {
    $taskInputRoot = $taskInputs[$i]
    Get-ChildItem -LiteralPath $taskInputRoot -Recurse -File -Force | ForEach-Object {
      [pscustomobject]@{ input=$i; path=$_.FullName.Substring($taskInputRoot.Length).Replace('\','/');
        length=$_.Length; modified=$_.LastWriteTimeUtc.Ticks }
    }
  }
  $taskManifest | Sort-Object input,path
}
try {
  $taskBefore = @(Get-TaskInventory)
  $taskBefore | Export-Csv -LiteralPath (Join-Path $taskOut 'readonly_before.csv') -NoTypeInformation
  & python -B (Join-Path $PSScriptRoot 'pin_capture_priority_extract.py') $taskRoot "$taskOut/recipes"
  if ($LASTEXITCODE -ne 0) { throw 'Recipe extraction failed.' }
  $taskIds = 'fe_bar_native,fe_declared,s5_workers_sizing,s5_workers_missing,witness_sweep_workers'
  Invoke-TaskR 'pin_capture_priority_probe.R' @($taskInputs[0], "$taskOut/recipes", $taskInputs[2], "$taskOut/feasibility", 'feasibility', $taskIds)
  Invoke-TaskR 'pin_capture_priority_probe.R' @($taskInputs[0], "$taskOut/recipes", $taskInputs[2], "$taskOut/capture", 'capture', $taskIds, "$taskOut/feasibility")
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'pin_capture_priority_memory.ps1') $taskInputs[0] "$taskOut/recipes" $taskInputs[2] "$taskOut/memory"
  if ($LASTEXITCODE -ne 0) { throw 'External memory measurement failed.' }
  Invoke-TaskR 'pin_capture_priority_identity.R' @($taskInputs[0], "$taskOut/recipes", "$taskOut/identity-old", 'old')
  Invoke-TaskR 'pin_capture_priority_identity.R' @($taskInputs[3], "$taskOut/recipes", "$taskOut/identity-new", 'new')
  & python -B (Join-Path $PSScriptRoot 'pin_capture_priority_analysis.py') $taskRoot "$taskOut/capture" $taskInputs[4] "$taskOut/bounds"
  if ($LASTEXITCODE -ne 0) { throw 'Bound/discrete analysis failed.' }
  & python -B (Join-Path $PSScriptRoot 'pin_capture_priority_identity_compare.py') $taskRoot $taskInputs[4] "$taskOut/identity-old" "$taskOut/identity-new" "$taskOut/identity-analysis"
  if ($LASTEXITCODE -ne 0) { throw 'Identity comparison failed.' }
  $taskAfter = @(Get-TaskInventory)
  $taskAfter | Export-Csv -LiteralPath (Join-Path $taskOut 'readonly_after.csv') -NoTypeInformation
  if (@(Compare-Object $taskBefore $taskAfter -Property input,path,length,modified -SyncWindow 0).Count) {
    throw 'A read-only input inventory changed.'
  }
  Invoke-TaskR 'pin_capture_priority_report.R' @($taskRoot, $taskOut)
} finally {
  $env:TMP = $taskPriorTemp[0]; $env:TEMP = $taskPriorTemp[1]; $env:TMPDIR = $taskPriorTemp[2]
}
