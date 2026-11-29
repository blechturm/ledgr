# Runs driver.R on the P-cores (affinity 0xFFFF; every worker and daemon
# inherits the mask) from a neutral working directory, never a ledgr source
# tree (2026-11-29 finding: sweep workers load_all() a source-tree cwd).
param([string]$Wd, [string]$Log, [Parameter(ValueFromRemainingArguments = $true)][string[]]$RArgs)
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF
Set-Location $Wd
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" @RArgs *> $Log
exit $LASTEXITCODE
