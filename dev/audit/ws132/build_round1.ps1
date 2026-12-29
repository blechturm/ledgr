param([Parameter(Mandatory=$true)][string]$GitExecutable)
$ErrorActionPreference = 'Stop'
$checkout = (Get-Location).Path
$commit = & $GitExecutable -c safe.directory=* rev-parse HEAD
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$short = $commit.Substring(0,8)
$work = "E:/ledgr-tmp/ws132/round1-build-$short-$(Get-Date -Format yyyyMMdd-HHmmss)"
$sourceCopy = Join-Path $work 'committed'
$library = Join-Path (Split-Path $checkout) "ws3-ws9-env/lib-$short"
if ((Test-Path -LiteralPath $library) -and @(Get-ChildItem -LiteralPath $library -Force).Count) {
  throw 'The target library is not empty; use a fresh target.'
}
[System.IO.Directory]::CreateDirectory($sourceCopy) > $null
[System.IO.Directory]::CreateDirectory($library) > $null
$archive = Join-Path $work 'committed.tar'
& $GitExecutable -c safe.directory=* archive --format=tar "--output=$archive" $commit
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& 'C:/Windows/System32/tar.exe' -xf $archive -C $sourceCopy
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$taskTemp = 'E:/ledgr-tmp/ws132/round1-temp'
[System.IO.Directory]::CreateDirectory($taskTemp) > $null
$env:TMPDIR = $taskTemp
$env:TMP = $taskTemp
$env:TEMP = $taskTemp
Push-Location $work
try {
  & 'C:/Program Files/R/R-4.6.1/bin/x64/R.exe' CMD build --no-build-vignettes --no-manual $sourceCopy
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  $tarball = @(Get-ChildItem -LiteralPath $work -Filter 'ledgr_*.tar.gz')
  if ($tarball.Count -ne 1) { throw 'Expected one package tarball.' }
  & 'C:/Program Files/R/R-4.6.1/bin/x64/R.exe' CMD INSTALL "--library=$library" $tarball[0].FullName
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  [System.IO.File]::WriteAllText((Join-Path $library 'SOURCE_COMMIT.txt'), "$commit`n", [System.Text.UTF8Encoding]::new($false))
  Write-Output "Built committed state $commit into lib-$short."
} finally {
  Pop-Location
}
