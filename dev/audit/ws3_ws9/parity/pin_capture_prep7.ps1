# Usage: ./dev/audit/ws3_ws9/parity/pin_capture_prep7.ps1 <pin-lib> <pin-source> <records> <current-lib> <prep6-capture> <fresh-out>
# One child R process at a time; the supervisor is PowerShell. All temporary
# stores and R session temporary directories live beneath the fresh output.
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
  throw 'Output must be fresh and beneath the task scratch root.'
}
$taskRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../..')).Replace('\','/')
$taskInputs = @($PinLibrary, $PinSource, $Records, $CurrentLibrary, $CurrentCapture) | ForEach-Object {
  (Resolve-Path -LiteralPath $_).Path.Replace('\','/')
}
New-Item -ItemType Directory -Path $taskOut | Out-Null
$taskPriorTemp = @($env:TMP, $env:TEMP, $env:TMPDIR)
$taskTemp = Join-Path $taskOut 'r-temp'
New-Item -ItemType Directory -Path $taskTemp | Out-Null
$env:TMP = $taskTemp
$env:TEMP = $taskTemp
$env:TMPDIR = $taskTemp
function Invoke-TaskR([string]$Script, [string[]]$Arguments) {
  & $taskRscript --vanilla (Join-Path $PSScriptRoot $Script) @Arguments
  if ($LASTEXITCODE -ne 0) { throw "R stage failed: $Script" }
}
function Invoke-TaskPython([string[]]$Arguments) {
  & python -B (Join-Path $PSScriptRoot 'pin_capture_analysis.py') @Arguments
  if ($LASTEXITCODE -ne 0) { throw 'Analysis stage failed.' }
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
  $taskAll = 'fe_bar_native,fe_declared,s5_workers_sizing,s2_sizing_sweep,s3_missing_sweep,s5_workers_missing,witness_backstop_sweep,witness_caught_backstop_sweep,witness_caught_rethrow_sweep,witness_sweep_workers'
  $taskEligible = 's2_sizing_sweep,s3_missing_sweep,witness_backstop_sweep,witness_caught_backstop_sweep,witness_caught_rethrow_sweep'
  Invoke-TaskR 'pin_capture_probe.R' @($taskInputs[0], $taskInputs[1], $taskInputs[2], "$taskOut/feasibility", 'feasibility', $taskAll)
  Invoke-TaskR 'pin_capture_probe.R' @($taskInputs[0], $taskInputs[1], $taskInputs[2], "$taskOut/capture", 'capture', $taskEligible, "$taskOut/feasibility")
  Invoke-TaskPython @('inputs', $taskInputs[4], "$taskOut/inputs")
  Invoke-TaskR 'pin_capture_identity.R' @($taskInputs[0], "$taskOut/inputs/identity_inputs.json", $taskInputs[1], "$taskOut/identity-old", 'old')
  Invoke-TaskR 'pin_capture_identity.R' @($taskInputs[3], "$taskOut/inputs/identity_inputs.json", $taskInputs[1], "$taskOut/identity-new", 'new')
  Invoke-TaskPython @('compare', "$taskOut/capture", $taskInputs[4], "$taskOut/analysis")
  $taskAfter = @(Get-TaskInventory)
  $taskAfter | Export-Csv -LiteralPath (Join-Path $taskOut 'readonly_after.csv') -NoTypeInformation
  $taskChanges = @(Compare-Object $taskBefore $taskAfter -Property input,path,length,modified)
  if ($taskChanges.Count -ne 0) { throw 'A read-only input inventory changed.' }
  Invoke-TaskR 'pin_capture_report.R' @($taskRoot, $taskOut)
} finally {
  $env:TMP = $taskPriorTemp[0]
  $env:TEMP = $taskPriorTemp[1]
  $env:TMPDIR = $taskPriorTemp[2]
}
