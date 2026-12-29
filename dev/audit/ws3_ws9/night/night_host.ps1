# Read-only extension to the shared host snapshot. No state-changing calls.
param([string]$ReportPath)
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot '../../../bench/timing/host.ps1')
$os = Get-CimInstance Win32_OperatingSystem
$drive = [System.IO.Path]::GetPathRoot([System.IO.Path]::GetFullPath($ReportPath)).TrimEnd('\')
$disk = Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DeviceID -eq $drive }
Add-Type -AssemblyName System.Windows.Forms
$mains = [System.Windows.Forms.SystemInformation]::PowerStatus.PowerLineStatus -eq 'Online'
'resource,{0},{1},{2}' -f ([double]$os.FreePhysicalMemory / 1048576).ToString('R', [cultureinfo]::InvariantCulture),
  ([double]$disk.FreeSpace / 1073741824).ToString('R', [cultureinfo]::InvariantCulture), ([int]$mains)
