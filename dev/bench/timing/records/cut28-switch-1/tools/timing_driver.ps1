# Draft driver for LDG-3292 item 9 step 2 (not yet run). One PowerShell call:
# affinity first, then the three records back to back, then the checker.
$ErrorActionPreference = "Continue"
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF
$rs = "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe"
$main = "C:\Users\maxth\ledgr-wt\cut28-switch"
$side = "C:\Users\maxth\ledgr-wt\cut28-switch-1-lean"
$proto = "dev/bench/timing/protocols/cut28-switch-1"
$rec = "$main\dev\bench\timing\records\cut28-switch-1"
$ov = "dev/bench/v0_2_3_lean_tuning_profile/descriptors.R,dev/spikes/r_floor/fixture.R"
$crossover = "run_10x7200,fold_10x7200,run_20x23400,fold_20x23400,run_500x1260,fold_500x1260,run_1166x252,fold_1166x252"
powercfg /getactivescheme
(Get-Date).ToUniversalTime().ToString("o")
Set-Location $main
& $rs dev/bench/timing/runner.R --protocol=$proto --base=7f65733f --candidate=aeeb87d7 --candidate-overlay=$ov --label=pin-switched
"pin-switched exit $LASTEXITCODE"
Set-Location $side
& $rs dev/bench/timing/runner.R --protocol=$proto --base=aeeb87d7 --candidate=7f65733f "--candidate-overlay=dev/lean_core,$ov" --label=lean-switched "--out=$rec\lean-switched"
"lean-switched exit $LASTEXITCODE"
Set-Location $main
& $rs dev/bench/timing/runner.R --protocol=$proto --base=7539be45 --candidate=aeeb87d7 --candidate-overlay=$ov --label=v022-switched --cells=$crossover
"v022-switched exit $LASTEXITCODE"
foreach ($l in "pin-switched", "lean-switched", "v022-switched") {
  & $rs dev/bench/timing/check.R --protocol=$proto --record=$rec\$l\attempt-1
  "check $l exit $LASTEXITCODE"
}
(Get-Date).ToUniversalTime().ToString("o")
