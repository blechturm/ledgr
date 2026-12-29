param([string]$GitExecutable, [string]$Mode = 'current', [string]$First = 'a')
$revisions = @{a='1c3181a4'; b='1c3181a4'; c='1c3181a4'; d='aed76acd'; e='aed76acd'; f='9c7558b5'; g='9c7558b5'; h='37665a94'}
$order = @('a','b','c','d','e','f','g','h')
foreach ($witness in $order[[array]::IndexOf($order, $First)..7]) {
  $revision = if ($Mode -eq 'before') { $revisions[$witness] } else { 'current' }
  & "$PSScriptRoot/run_round1.ps1" "$PSScriptRoot/witness_round1.R" $witness $revision $GitExecutable
  if ($Mode -eq 'before' -and $LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
