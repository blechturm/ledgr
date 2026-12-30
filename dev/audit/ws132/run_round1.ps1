param(
  [Parameter(Mandatory=$true)][string]$Script,
  [Parameter(ValueFromRemainingArguments=$true)][string[]]$ScriptArguments
)
$taskTemp = 'E:/ledgr-tmp/ws132/round1-temp'
[System.IO.Directory]::CreateDirectory($taskTemp) > $null
$env:TMPDIR = $taskTemp
$env:TMP = $taskTemp
$env:TEMP = $taskTemp
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' $Script @ScriptArguments
exit $LASTEXITCODE
