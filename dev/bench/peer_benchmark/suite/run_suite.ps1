param(
  [Parameter(Mandatory=$true)][string]$Out,
  [ValidateSet('qualify','measure')][string]$Mode='qualify',
  [ValidateSet('dense','scaling')][string]$Lane='dense',
  [string]$QualifyShape='12x90',
  [string]$Inputs='C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-inputs',
  [string]$Python='C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-python/Scripts/python.exe',
  [string]$Library='C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-r-library',
  [string]$ProductLibrary='C:/Users/maxth/AppData/Local/Temp/ledgr-ws3-library-891c23c8'
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'memory.ps1')
$Utf8=New-Object Text.UTF8Encoding($false)
$Rscript='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$Self=[Diagnostics.Process]::GetCurrentProcess()
$Self.ProcessorAffinity=[IntPtr]0xFFFF
$env:R_ENABLE_JIT='3'
$env:OMP_NUM_THREADS='1'
$env:OPENBLAS_NUM_THREADS='1'
$env:MKL_NUM_THREADS='1'
$env:NUMEXPR_NUM_THREADS='1'
$env:TZ='UTC'
$env:PYTHONHASHSEED='0'
$env:NUMBA_NUM_THREADS='1'
function Write-Json($Path,$Value) {
  [IO.File]::WriteAllText($Path,(ConvertTo-Json -InputObject $Value -Depth 12),$Utf8)
}
function Background-Load {
  $before=@{}
  Get-Process | Where-Object { $_.ProcessName -ne 'Idle' -and $null -ne $_.CPU } |
    ForEach-Object { $before[$_.Id]=$_.CPU }
  $watch=[Diagnostics.Stopwatch]::StartNew()
  Start-Sleep -Seconds 2
  $seconds=0.0
  Get-Process | Where-Object { $before.ContainsKey($_.Id) -and $null -ne $_.CPU } |
    ForEach-Object { $seconds += [Math]::Max(0,$_.CPU-$before[$_.Id]) }
  $seconds/$watch.Elapsed.TotalSeconds
}
function Assert-Host {
  $power=(powercfg /getactivescheme | Out-String).Trim()
  $other=@(Get-Process -Name R,Rscript,Rterm,Rgui,rsession -ErrorAction SilentlyContinue).Count
  if ($power -notmatch '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' -or $other -ne 0) {
    throw 'Host unavailable: High performance and no other R required.'
  }
  $power
}
if (Test-Path -LiteralPath $Out) { throw 'Output must be new; no automatic overwrite/retry.' }
[void](New-Item -ItemType Directory -Path $Out)
$engines=@('ledgr','quantstrat','pmwr','backtrader','bt','zipline','pybroker')
$shapes=if ($Mode -eq 'qualify') { @($QualifyShape) } else { @('500x1260') }
if ($Lane -eq 'scaling') { $shapes=@('10x7200','1166x252','20x23400','1166x7200') }
$assignments=@{
  '10x7200'=@('ledgr','pmwr','backtrader'); '1166x252'=@('ledgr','pmwr','pybroker');
  '20x23400'=@('ledgr','backtrader','pybroker'); '1166x7200'=@('ledgr','backtrader','pybroker')
}
$attempts=New-Object 'System.Collections.Generic.List[object]'
$batch=[Diagnostics.Stopwatch]::StartNew()
$budget=if ($Lane -eq 'dense') { 14400 } else { 36000 }
$repetitions=if ($Mode -eq 'qualify') { 1 } else { 5 }
$stopWindow=$false
$censored=@{}
foreach ($shape in $shapes) {
  $assigned=if ($assignments.ContainsKey($shape)) { $assignments[$shape] } else { $engines }
  $limit=if ($shape -eq '1166x7200') { 7200 } else { 1200 }
  $reps=if ($shape -eq '1166x7200') { 1 } else { $repetitions }
  for ($rep=1; $rep -le $reps; $rep++) {
    $offset=($rep-1)%$assigned.Count
    $order=@($assigned[$offset..($assigned.Count-1)])
    if ($offset -gt 0) { $order+=@($assigned[0..($offset-1)]) }
    if ($rep%2 -eq 0) { [array]::Reverse($order) }
    foreach ($engine in $order) {
      $id='{0}_{1}_{2:00}' -f $shape,$engine,$rep
      $directory=Join-Path $Out $id
      $a=[ordered]@{ id=$id; engine=$engine; shape=$shape; repetition=$rep;
        mode=$Mode; status='not_started'; directory=$directory; exit_code=-1;
        power_plan=''; affinity=0; background_before=0.0; background_after=0.0;
        elapsed_sec=0.0; source_product='891c23c8'; sampler_interval_ms=250 }
      if ($stopWindow -or $censored.ContainsKey($shape+':'+$engine) -or $batch.Elapsed.TotalSeconds -ge $budget) {
        $a.status='unrun_after_limit'
        $attempts.Add($a)
        continue
      }
      if ($Mode -eq 'measure') {
        $a.power_plan=Assert-Host
        $a.background_before=Background-Load
        if ($a.background_before -gt 1) { throw 'Host unavailable: background load exceeds one core.' }
      }
      $isR=$engine -in @('ledgr','pmwr','quantstrat')
      $start=New-Object Diagnostics.ProcessStartInfo
      $start.FileName=if ($isR) { $Rscript } else { $Python }
      $script=Join-Path $PSScriptRoot $(if ($isR) { 'run.R' } else { 'python/record_io.py' })
      $start.Arguments='"{0}" --engine={1} "--input={2}" "--out={3}"' -f $script,$engine,(Join-Path $Inputs ($shape+'.csv')),$directory
      if ($isR) {
        $lib=if ($engine -eq 'ledgr') { $ProductLibrary } else { $Library }
        $start.Arguments='--vanilla '+$start.Arguments+(' "--library={0}"' -f $lib)
      }
      if ($Mode -eq 'qualify') { $start.Arguments+= $(if ($isR) { ' --trace=true' } else { ' --trace' }) }
      $launch=([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()/1000).ToString('R',[Globalization.CultureInfo]::InvariantCulture)
      $start.Arguments+=' --launch='+$launch
      $start.UseShellExecute=$false
      $start.CreateNoWindow=$true
      $start.RedirectStandardOutput=$true
      $start.RedirectStandardError=$true
      $watch=[Diagnostics.Stopwatch]::StartNew()
      $process=[Diagnostics.Process]::Start($start)
      $a.affinity=$process.ProcessorAffinity.ToInt64()
      $stdout=$process.StandardOutput.ReadToEndAsync()
      $stderr=$process.StandardError.ReadToEndAsync()
      $samples=New-Object 'System.Collections.Generic.List[object]'
      while (-not $process.HasExited) {
        $phaseFile=Join-Path $directory 'phase.txt'
        $phase=if (Test-Path -LiteralPath $phaseFile) { ([string](Get-Content -LiteralPath $phaseFile -Raw)).Trim() } else { 'startup' }
        if ([string]::IsNullOrWhiteSpace($phase)) { $phase='transition_unobserved' }
        $tree=@(Get-TreeMemory $process.Id $phase)
        foreach ($sample in $tree) { $samples.Add($sample) }
        $treePrivate=($tree | Measure-Object private_bytes -Sum).Sum
        if ($watch.Elapsed.TotalSeconds -ge $limit -or $batch.Elapsed.TotalSeconds -ge $budget -or
            ($shape -eq '1166x7200' -and $treePrivate -gt 16GB)) {
          & taskkill /PID $process.Id /T /F | Out-Null
          $a.status='censored'
          break
        }
        Start-Sleep -Milliseconds 250
      }
      $process.WaitForExit()
      $a.exit_code=$process.ExitCode
      $a.elapsed_sec=$watch.Elapsed.TotalSeconds
      if ($a.status -eq 'not_started') { $a.status=if ($process.ExitCode -eq 0) { 'complete' } else { 'failed' } }
      [IO.File]::WriteAllText((Join-Path $Out ($id+'.stdout.txt')),$stdout.GetAwaiter().GetResult(),$Utf8)
      [IO.File]::WriteAllText((Join-Path $Out ($id+'.stderr.txt')),$stderr.GetAwaiter().GetResult(),$Utf8)
      $samples.ToArray() | Export-Csv -NoTypeInformation -Path (Join-Path $Out ($id+'.memory.csv'))
      @(Get-MemoryPhases $samples.ToArray()) | Export-Csv -NoTypeInformation -Path (Join-Path $Out ($id+'.phases.csv'))
      if ($Mode -eq 'measure') {
        $a.background_after=Background-Load
        $null=Assert-Host
        if ($a.affinity -ne 65535 -or $a.background_after -gt 1) { $a.status='host_invalid' }
      }
      $attempts.Add($a)
      Write-Json (Join-Path $Out 'attempts.json') @($attempts.ToArray())
      Write-Host $id $a.status $a.elapsed_sec
      if ($a.status -in @('failed','host_invalid')) { throw 'Native failure or invalid host: preserved attempt; stop for disposition.' }
      if ($a.status -eq 'censored') { $censored[$shape+':'+$engine]=$true }
    }
  }
}
Write-Json (Join-Path $Out 'attempts.json') @($attempts.ToArray())
Write-Json (Join-Path $Out 'session.json') @{ mode=$Mode; lane=$Lane; elapsed_sec=$batch.Elapsed.TotalSeconds;
  budget_sec=$budget; source_product='891c23c8'; repetitions=$repetitions; threads='OMP=1;OPENBLAS=1;MKL=1;NUMEXPR=1' }
