# Pre-C1 public-run runtime baseline

Status: candidate complete, independent clean-context Codex review pending.
Product **891c23c8**; executable protocol/runner **1cd474aa**; native oracle
freeze **2499dc58**. No product identity change or peer/speed claim.

| Workload | Clock | Median seconds | Min | Max |
| --- | --- | ---: | ---: | ---: |
| 12x90 | cold | 1.466 | 1.447 | 1.469 |
| 12x90 | warm | 0.470 | 0.470 | 0.490 |
| 500x1260 | cold | 28.893 | 28.826 | 29.053 |
| 500x1260 | warm | 25.510 | 25.230 | 25.890 |

Five isolated processes per shape, each cold then independently reset warm;
20 clocks total, all complete and valid, no retry or censored attempt.
Measured window: 325.5443 seconds, below the 5400-second limit. Each process
was below 1200 seconds. The tiny shape is a fixed-overhead diagnostic.

Headline clocks include public ledgr_run and materialized fills/equity/cash/
terminal asset holdings; cold also includes launch/import, raw input IO and
snapshot creation/sealing. Warm reuses the unchanged sealed native snapshot
and completed first-use work, with new experiment/opening/book and no
precomputed feature payload. Cleanup/control/record writing is untimed.
See [frozen protocol](../../dense/timing_protocol.md) for exact endpoints.

High performance, inherited parent and observed child masks 0xFFFF; no other
R session detected before/during/after any attempt. Background CPU samples
and thread/JIT settings are in [attempts.json](attempts.json). OMP/OPENBLAS/
MKL/NUMEXPR limits are 1; actual DuckDB threads are 16. Configured and observed
JIT are 3. Package installation/byte compilation is outside clocks. Cold is
process-cold, not a filesystem-cache-cold claim. Per-process environment,
installation and preparation transcripts are retained beside this file.

Exact native controls agree across cold/warm and every process: 109 fills,
7 terminal held IDs on 12x90; 67725 fills, 305 terminal held IDs on 500x1260.
All 12/500 terminal asset quantities, opening reset/state, terminal cash/equity
and native snapshot/config hashes are losslessly retained in
[record.rds](record.rds). [raw.csv](raw.csv) and [summary.csv](summary.csv)
are readable 17-digit timing views. The large row is timing-only, not full-path
parity. Small economics also match the frozen native transition oracle exactly.
Observed persisted strategy-state/equity row counts are 90/90 and 1260/1260
for every arm (preflight validation invocations excluded).

[Four timing guts](gut_results.csv) pass: missing cell, invalid affinity,
censored status and an asset-quantity change with equity/times unchanged are
all rejected. Together with the separate six native-oracle guts: ten detectors.
The full nine-arm native check also passed against a detached checkout of the
exact measured product revision; [result](oracle_check.txt),
[diff](oracle_differences.csv), [historical divergences](first_divergences.csv).
No oracle byte changed after 2499dc58. A0 remains independent.

Reproduce from the current checkout using run_timing.ps1 with a new -Out and
-Root path; it installs 891c23c8 into a fresh TEMP library. Existing record
validation does not rerun clocks:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/dense/timing_check.R --records=C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/records/20261028-pre-c1 --gut
```

No baseline ratio is interpreted until a receiving cut checks exact native
controls and declares each intended identity/semantic change. WS4/WS8 reruns,
WS5 recipe migration, six peers/five lanes, provisioning, Quarto report and
old-peer-driver retirement retain their accepted later routes. This record
establishes only ledgr's pre-change runtime baseline.
