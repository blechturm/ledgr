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

## 2. The window

PowerShell, from the package root. Every step is one call.

```powershell
powercfg /getactivescheme                                    # expect Balanced
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c     # High performance
$env:R_LIBS = "<pinned DuckDB 2.0.0 library>"

# A/A: one build on both arms
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF; `
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/runner.R `
  --protocol=dev/bench/timing/protocols/ws3-integrated-1 `
  --base=<retained> --candidate=<retained> --label=aa-retained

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
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e     # back to Balanced
```

For the per-slot sidecar (both clocks, peak working set, store size) set
`$env:WS3_SIDECAR` to an existing empty directory before the runner call.

## 3. What each record is for

- **A/A.** Both arms install the same commit, so every ratio is noise. The
  checker reports it per cell. That spread is the size below which a ratio
  in the comparison says nothing.
- **Comparison.** Records, not a gate: every bound is 1000 and checks
  validity only. What the ratios show goes to the findings step.

A slot whose book filled nothing, or whose work string differs from the
other rows of its cell, fails the attempt. Nothing is retried. A second
attempt under a label needs a recorded disposition.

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
| A/A | 8 pairs x 2 slots x (191 to 232 s) = 51 to 62; 128 slots x 3 s process start = 6; two installs = 4 | **61 to 72** |
| Comparison | 8 pairs x (191 to 232 + 318 to 344 s) = 68 to 77; + 6; + 4 | **78 to 87** |

The campaign's first sitting assumed 19 and 75 minutes. With these it is
242 to 261 minutes, not 196, and the campaign total moves from 14.0 to
about 14.7 to 15.0 hours. The longest single slot is the 100-book cell:
87 to 112 s on the release build. If the sitting must shrink, the A/A can
run the four 12 x 90 cells alone (41 to 49 minutes); they carry the
short-book question.
