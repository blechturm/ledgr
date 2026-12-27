# Restore this private launching process's affinity even on failure.
param([string]$Rscript, [string]$InputCSV, [string]$OutputDir)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $OutputDir) { throw 'Use an empty new output path' }
New-Item -ItemType Directory -Path $OutputDir | Out-Null
$self = Get-Process -Id $PID
$original = $self.ProcessorAffinity
try {
    if (($original.ToInt64() -band 65535) -ne 65535) { throw 'Required logical processors unavailable' }
    $self.ProcessorAffinity = [IntPtr]65535
    for ($i=1; $i -le 24; $i++) {
        $fixture = @('tiny_bars','tiny_facts','tiny_facts','tiny_bars')[($i-1)%4]
        & $Rscript --vanilla "$PSScriptRoot/baseline.R" $InputCSV $fixture $i $OutputDir
        if ($LASTEXITCODE) {throw "Isolated component failure $i"}
    }
} finally {
    $self.ProcessorAffinity = $original
}
