param(
    [Parameter(Mandatory = $true)][string]$Rscript,
    [Parameter(Mandatory = $true)][string]$Library,
    [Parameter(Mandatory = $true)][string]$Scratch
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../../../../')).Path
$gitEntry = Get-Item -Force (Join-Path $root '.git')
$gitDir = $gitEntry.FullName
if (-not $gitEntry.PSIsContainer) {
    $gitDir = (Get-Content -LiteralPath $gitDir -TotalCount 1) -replace '^gitdir: ', ''
    if (-not [System.IO.Path]::IsPathRooted($gitDir)) {
        $gitDir = (Resolve-Path (Join-Path $root $gitDir)).Path
    }
}
$scope = @('R', 'src', 'tests', 'NAMESPACE', 'DESCRIPTION', 'man', 'inst/design')
function Get-ProtectedState {
    $options = @("--git-dir=$gitDir", "--work-tree=$root", '-c', 'core.autocrlf=true', '-c', 'core.excludesFile=')
    $status = & git @options status --porcelain --untracked-files=all -- @scope
    if ($LASTEXITCODE -ne 0) { throw 'Unable to read protected paths.' }
    $diff = & git @options diff --no-ext-diff --binary HEAD -- @scope
    if ($LASTEXITCODE -ne 0) { throw 'Unable to diff protected paths.' }
    return (@($status) + @($diff)) -join "`n"
}

$before = Get-ProtectedState
$env:LEDGR_INTERNAL_DEBUG = '1'
$env:LC_ALL = 'C'
$env:TMPDIR = (Resolve-Path $Scratch).Path
$env:TEMP = $env:TMPDIR
$env:TMP = $env:TMPDIR
$probe = Join-Path $PSScriptRoot 'probe.R'
$expected = Join-Path $PSScriptRoot 'observations.csv'
$actual = Join-Path $env:TMPDIR 'caller-review-actual.csv'
$control = Join-Path $env:TMPDIR 'caller-review-unpinned.csv'
& $Rscript --vanilla $probe $Library $actual
if ($LASTEXITCODE -ne 0) { throw 'Caller probe failed.' }
& git diff --no-index --ignore-cr-at-eol -- $expected $actual
if ($LASTEXITCODE -ne 0) { throw 'Caller observations differ from the record.' }

& $Rscript --vanilla $probe $Library $control unpin
if ($LASTEXITCODE -ne 0) { throw 'Unpinned control failed to run.' }
$changes = @(Compare-Object (Get-Content $actual) (Get-Content $control))
if ($changes.Count -ne 2 -or
    -not ($changes | Where-Object { $_.SideIndicator -eq '=>' -and
        $_.InputObject -eq '"between statements","pinned sibling, caller changed during list","probe_settings_changed|DESC/NULLS_LAST/"' })) {
    throw 'Removing the sibling pin did not produce the expected difference.'
}
if ((Get-ProtectedState) -cne $before) { throw 'The probe changed protected paths.' }
Write-Output 'Recorded observations reproduced. Removing the sibling pin caused the expected refusal.'
