# Cut 52 · Focused memory diagnostics

**Both [registered misses](README.md#paired-h1-resource-check--fail) remain open.**
The strongest explanation for the sweep difference is whether sampling
caught a short overlap. The run has a second issue. The original candidate
spent longer at elevated memory late in both observation pairs. There is
no evidence here for a new history-sized copy or a larger validation plan.
The reason for the different memory level going into validation remains open.

These are unscored observations of W1 on Windows. Base is `19c05266`,
candidate is `22613550`, current is the admission correction `e4c46f11`.
Current uses the candidate's sealed input and has one primary observation
per workload. It is a spot check. No launcher, gate collector, timing
comparison, waiver or modification to the registered records. The original
run and sweep private commit increases were 13.21% and 13.92% against a
10% limit. See [earlier attribution](memory-diagnosis.md).

## Two workers

The peak occurred during history transfer in all five observations. MiB of
private commit below. The parent and workers are from the same observation,
with workers ordered by size. The last column is the median sum while both
workers were inside their folds.

| Build and order | Peak | Parent | Workers | Time at or above 4 GiB | Both folding |
| --- | ---: | ---: | ---: | ---: | ---: |
| Base A | 4218 | 2429 | 1127 + 662 | 44 ms | 2538 |
| Candidate A | 4227 | 2438 | 1127 + 662 | 72 ms | 2544 |
| Candidate B | 4223 | 2434 | 1127 + 662 | 50 ms | 2541 |
| Base B | 4226 | 2437 | 1127 + 662 | 93 ms | 2542 |
| Current | 4219 | 2430 | 1127 + 662 | 66 ms | 2540 |

The second mirai submission had returned by the sampled maximum. All
observations at or above 4 GiB preceded the first worker's entry to history
preparation by timestamp. One peak was within 1 ms of entry, so the exact
boundary is uncertain. The duration ordering reverses between A and B.
The transfer window runs from the parent's staging call through the last
worker's stage exit. The baseline can return after enqueueing. The candidate
waits for both confirmations before dispatch. Keep that check.
See `R/sweep.R:352-366`, `R/parallel-workers.R:402-427` and
`R/history-substrate.R:158-194`.

Staged object sizes were 494,773,720 / 494,773,872 / 494,800,432 bytes.
Even the current increase over base is only 26,712 bytes. These are object
sizes, not measured wire traffic or attainable savings. The original 11.105%
extra-copy estimate still calls for a maintainer decision. Keep the mori
and mirai comparison in [WS9b](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#remaining-order).
The absolute cost matters even if it predates the cut.

## Single run

Private MiB. Open includes verified snapshot opening before `ledgr_run()`.
Entry is the last sample before whole-run evidence validation. The final
query inside that check coincided with the maximum **inside** `ledgr_run()`
in all five primary observations. OS high is Windows' process high-water
counter, including opening. Late time counts samples from validation entry
until run return at or above 1,400 MiB. This descriptive level separates
the late rise from the preceding fold in these traces.

| Build and order | Open peak | Entry | Final query peak | Query duration | OS high | Late time |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Base A | 1670 | 1239 | 1545 | 147 ms | 1670 | 132 ms |
| Candidate A | 1703 | 1279 | 1692 | 165 ms | 1715 | 393 ms |
| Candidate B | 1664 | 1283 | 1688 | 153 ms | 1689 | 344 ms |
| Base B | 1692 | 1240 | 1652 | 144 ms | 1708 | 225 ms |
| Current | 1672 | 1301 | 1724 | 148 ms | 1724 | 242 ms |

The original candidate arrived about 40–43 MiB higher and spent 119–261 ms
longer above that level. In A the query rise was also larger. In B it was
slightly smaller. High-water ordering reversed between pairs. A sampler can
therefore see a bigger difference late in the run than exists between the
highest points of the processes. A single current observation cannot show
that the change in duration has gone away.

This query checks membership, decision placement, sequence and omitted
holds against sealed closes before transaction commit. It precedes run
finalization. The validation path is unchanged between the builds
(`R/fold-loop.R:894-915`, `R/output-handler.R:162-166`,
`R/diagnostic-decoder.R:340-342,468-518`).

**Separate attribution probes.** Each profiler changes the workload a
little. Compare counters within a probe and avoid adding them together.

- Rprofmem recorded 0.551 MiB of sized R allocations on each original
  build over the entire validation. New-page markers have no size.
  Independent Rprof samples during validation showed 749–753 / 747–752 /
  707–710 MiB in R vectors and nodes for base / candidate / current.
  These measure neither reachable objects alone nor all native memory.
- DuckDB reported 146.2 MiB in memory tags before and after the final
  query on each build. Its peak buffer memory was 503.0 / 500.9 / 502.5
  MiB, with 11,296,226 rows scanned and zero spill each. Windows private
  commit at query entry was 1189 / 1476 / 1444 MiB and peaked during
  that query at 1443 / 1708 / 1685 MiB. The larger differences at entry
  in this instrumented set illustrate variability. The in-query rises
  were similar. DuckDB's temporary work explains why this is an expensive
  point. Its buffer counters do not explain all process memory or identify
  which allocator retained pages going in.

## Clock sensitivity and next decision

Hold the observed trace fixed and shift a 320 ms clock in 1 ms steps.
Base sweep A alone reports peaks from 3269 to 4218 MiB. Only 14–29% of
offsets across the five sweeps catch 4 GiB. Base run A ranges from 1250
to 1670 MiB. The effect persists at 301 and 345 ms, the ends of the
original effective interval range. This illustrates sampling sensitivity.
It does not reconstruct the original trials or estimate a pass probability.

Recommend agreeing on the measurement method **before** any new scored
comparison. Keep the 10% limit, record process high-water counters and
capture concurrent private commit fast enough to resolve these overlaps.
Preserve full descendant coverage for any formal protocol. Do not sum
independent peaks. Keep the original result visible and require an explicit
disposition under [the release contract](../../../inst/design/contracts.md#contract-verification-release-gates)
before closing. If the run's elevated late footprint persists, follow
memory release from fold publication through commit. Avoid forced collection,
weaker verification, or a new transport on this evidence.

## Private reproduction

Follow the [private layout](memory-diagnosis.md#private-reproduction).
Windows x64, R 4.6.1, DuckDB 2.0.1, debug off, inherited mask 0xFFFF,
ambient power plan and host load. Use absolute paths throughout. D is the
original private WS90 root. B is this directory. P is a fresh private
directory outside Git. Put the installed current package and matching
`LEDGR_INSTALLED_FROM_COMMIT` in P/current/lib and the candidate adapter
packages in P/current/ext. Keep every trace, SQL plan, log and store private.

Run `python B/memory-sample.py Rscript.exe D P STAGE LABEL ARMS...`
for each row below. Use the full path of the R executable. Set the
environment variable `LEDGR_MEMORY_DETAIL` only for the indicated probes.

| Detail | Stage | Label | Arms in order |
| --- | --- | --- | --- |
| unset | run | a | base final |
| unset | sweep | a | base final |
| unset | sweep | b | final base |
| unset | run | b | final base |
| unset | run | follow | current |
| unset | sweep | follow | current |
| 1 | run | detail | base final |
| heap | run | heap | final base current |
| sql | run | native | base final current |

Run `Rscript.exe --vanilla B/memory-windows.R P` for aggregate tables.
All 18 completed observations matched the appropriate original summary,
including run fill and equity hashes or sweep equities and trade counts.
Elapsed time and power annotations are excluded. Current checks its own
commit separately and reports its own staged bytes. An initial scratch
profiler setup failed on the order of DuckDB's JSON settings and is excluded.

Process-local probes timestamp the unmodified private worker's workload on
fresh store copies. The sweep adds a registration round before staging.
Windows process handles sample only the identified R processes after
registration. Across the ten primary traces median intervals were 5.5 ms,
maximum gap 12.5 ms and maximum within-tick span 2.9 ms. Durations and
clock shifts use the last observed value until the next sample. Transfer
and shared fold windows require all three processes. Startup before
registration and other descendants are outside this diagnostic. Tracing,
scheduling and memory recycling can affect peaks. No diagnostic threshold
in this note is a release criterion.
