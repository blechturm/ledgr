# Run sheet: A/A calibration, then the matched v0.2.2 comparison

Role: preparation record, 2026-12-28. How the first timing sitting of
campaign B would be run with the [draft protocol](ws3-integrated-1/protocol.md).
Nothing here has been run in the harness. A sitting is a heavy job: it is
booked through the release lead's machine queue, and it needs the retained
product.

## 1. Before the sitting

| Needed | State |
| --- | --- |
| The draft accepted and its four files moved, unchanged, to `dev/bench/timing/protocols/ws3-integrated-1/` | Awaits the maintainer |
| The retained commit | After Cuts 64, 65, 69 and 70 |
| The commit that holds the protocol checked out (the runner verifies its inputs against `HEAD`) | - |
| The pinned DuckDB 2.0.0 library | Present, [procedure](../tools/install_duckdb_pin.R) |
| A queue slot; no other R session on the host | Release lead |
| Both arms exercised untimed on their actual inputs, all eight work strings equal between arms and to the calibration record wherever one exists | Required before every window; stop on any difference. Reuse [label_check.R](../cut43_gate/label_check.R)'s comparison; see the [label defect](../cut43_gate/label_defect.md). No calibration record yet. |
| Manual idle check immediately before the window | Inspect the process list for every R/Rscript/Rterm/Rgui process and CPU activity; wait for other jobs to finish. Host annotations do not enforce idleness. |
| A/A noise margin | **OPEN: maintainer decision required before calibration can be relied on.** Not set by this preparation. |

Freeze both arms' effective DuckDB 2.0.0 and TTR 0.24.4 libraries. The
workload refuses other versions, debug on, a changed DuckDB default thread
count (24), or a thread environment other than the values below. Every
slot's sidecar must exist and agree with these values before reliance.
The debug flag is checked in the loaded namespace; startup environment
alone is insufficient. TTR's loaded version is checked after the clocks
so first-use loading remains inside the appropriate clock.

## 2. The window

PowerShell, from the package root. Every step is one call.

```powershell
powercfg /getactivescheme                                    # expect Balanced
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c     # High performance
$env:R_LIBS = "<pinned DuckDB 2.0.0 library>"
$env:LEDGR_INTERNAL_DEBUG = "0"  # before any ledgr load
$env:OMP_NUM_THREADS = "1"
$env:OPENBLAS_NUM_THREADS = "1"
$env:MKL_NUM_THREADS = "1"
$env:VECLIB_MAXIMUM_THREADS = "1"
$env:BLIS_NUM_THREADS = "1"
$env:WS3_SIDECAR = "<existing empty sidecar directory for this window>"

# A/A: one build on both arms
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF; `
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/runner.R `
  --protocol=dev/bench/timing/protocols/ws3-integrated-1 `
  --base=<retained> --candidate=<retained> --label=aa-retained `
  --cells=run_10x7200,book_12x90_cold,sweeps_12x90_n100

& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/check.R `
  --protocol=dev/bench/timing/protocols/ws3-integrated-1 `
  --record=dev/bench/timing/records/ws3-integrated-1/aa-retained/attempt-1 --aa

# The comparison: v0.2.2 against the retained build
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF; `
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/runner.R `
  --protocol=dev/bench/timing/protocols/ws3-integrated-1 `
  --base=7539be45 --candidate=<retained> --label=v022-retained

& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/check.R `
  --protocol=dev/bench/timing/protocols/ws3-integrated-1 `
  --record=dev/bench/timing/records/ws3-integrated-1/v022-retained/attempt-1

Remove-Item Env:R_LIBS
Remove-Item Env:WS3_SIDECAR
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e     # back to Balanced
```

Use a distinct existing empty sidecar directory for each runner call.
The sidecar records all clocks, peak working set, store size, input digest,
RNG kind, DuckDB/TTR versions, DuckDB threads, numeric-library thread
variables and debug off. Restore prior environment values after the sitting.

## 3. What each record is for

- **A/A.** Both arms install the same commit, so every ratio is noise. The
  checker reports it per cell. Its validity-only pass does not establish
  acceptable noise. Until the maintainer names a meaningful noise margin,
  no A/A record can support a "within margin" claim or reliance on ratios.
- **Comparison.** Records, not a gate: every bound is 1000 and checks
  validity only. What the ratios show goes to the findings step.

A slot whose book filled nothing, or whose work string differs from the
other rows of its cell, fails the attempt. Nothing is retried. A second
attempt under a label needs a recorded disposition.

Show both medians and both arm spreads, `(max - min)/median`, beside each
ratio. For each omitted A/A cell, reinstate calibration if its comparison
ratio is in [0.90, 1.10] or either arm's spread exceeds 5%. Low spread alone
cannot rule out stable arm bias. Examine `run_1166x252`'s spread closely
(its earlier exercise clock was below the manual's roughly 3-second target).
Keep the campaign's other reinstatement triggers, including the larger
matched grid if either sweep ratio exceeds 1.0; explain the repeated-book
regression before certification. Invalid records, unequal work/environment,
an unset margin or noise outside the declared margin block reliance.

## 4. How long

From the [exercise](README.md): one untimed call per cell, pinned DuckDB
2.0.0, shared host, Balanced plan. A window on the High performance plan
with pinned cores should be shorter; these are upper estimates.

| | Seconds for one slot of each of the eight cells, summed |
| --- | ---: |
| Release build | 191 to 232 |
| v0.2.2 | 318 to 344 |

| Window | Arithmetic | Minutes |
| --- | --- | ---: |
| A/A, approved three cells | 3 cells x 8 pairs x 2 arms = **48 slots** | No revised duration claimed |
| Comparison, all eight cells | 8 cells x 8 pairs x 2 arms = **128 slots** | Earlier sizing only: 78 to 87 |

Earlier eight-cell A/A duration and campaign-total estimates are superseded
by the approved three-cell subset. Revision 3 qualification seconds are
exercise metadata only and are not timing or sizing results.
