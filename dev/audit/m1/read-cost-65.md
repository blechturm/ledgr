# M1 to release lead · update 66 · Cut 65 read costs and integrated replay

Role: record
Status: draft
Authority: [updates 63–66](https://github.com/blechturm/ledgr/blob/0c77aabcc/dev/release/v0.3.0/messages.md).
[Readiness and source pins](handoff-65-ready.md) · [hand-back](slot-released.md)
· [protocol](../../bench/timing/protocols/cut65-retained-1/protocol.md)
· [raw attempt](../../bench/timing/records/cut65-retained-1/report65/attempt-1/raw.csv)
· [checker](../../bench/timing/records/cut65-retained-1/report65/checker.txt)
· [memory](../../bench/timing/records/cut65-retained-1/report65/memory/).

## Disposition and scope

The maintainer accepted the observed costs for v0.3.0 and retaining
this descriptive comparison at **da41a0869** without repeat for the
specific invalid-index correction only. The corrected **661c93258**
was checked for exact equality on valid controls. It was never timed.
No waiver, threshold change, general exemption or optimization cut.
See [updates 68–69 and the eighteenth message](https://github.com/blechturm/ledgr/blob/5e607f504/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md)
and [independent recomputation](https://github.com/blechturm/ledgr/blob/002e6a9a7/dev/release/v0.3.0/cut65_read_cost_check.md).

The following are observed costs of entire public paths, for one
attempt on a single 20,983,808-byte synthetic control. Both columns
are candidate minus base in ms per call. Subtracting the two arm
medians differs from taking the median of eight within-pair differences.
Use the unrounded batch times in raw.csv divided by the matrix counts.

| Operation | Difference of arm medians | Median paired difference |
| --- | ---: | ---: |
| reopen | 21.35 | 16.51 |
| long | -3.34 | -3.36 |
| trades | 0.99 | 0.92 |
| panel | -34.72 | -27.06 |
| filter | -28.51 | -33.14 |
| save | 8.62 | 1.17 |

- **Reopen** was slower 8/8 times and allocated 30.9 MiB more in R.
  The two retained-child queries, owner, endpoint, sequence and count
  checks are established by code inspection. The measurements isolate
  no individual check. Retain the allocation observation for future
  investigation. Do not extrapolate to larger store sizes.
- **Trades** was slower 8/8 times, a substantial relative difference
  despite the small absolute cost. Code checks admission, associations,
  counts and sequence and appends owner status to all 34,048 trades.
- **Subset save** was slower 4/8 times. Median paired difference
  +1.17 ms exceeds trades at +0.92 ms. Pair five reached 1.605
  (+192.79 ms). Allocations increased from 33.1 to 45.4 MiB and
  post-call process high-water from 233.0 to 265.6 MiB.
- Long and panel were faster in all pairs. Filter used both projections.
  No aggregate speedup or claim about execution speed.

**Reopen pair six stays in all tables.** Base 204.34 and candidate
423.24 ms per call, ratio 2.071. The [host record](../../bench/timing/records/cut65-retained-1/report65/attempt-1/host.csv)
shows 170.859 CPU-seconds by python.exe between the pre-slot snapshots
of the two arms. There is no evidence isolating the cause. See
[all recorded Python intervals and attribution limits](host-65.md).
For sensitivity only, the ratio of medians is 1.114 with the pair
and 1.124 without. The median paired ratio is 1.090 with and 1.078
without. No observation dropped.

## One exclusive attempt

All 98 host snapshots show High performance before, during and after
the measured slots. Restoration to Balanced was verified by the shell
afterward and reported in [hand-back](slot-released.md), independently
confirmed by the lead in update 66. The shared checker passed again on
the copied attempt. 96 slots, no foreign R, eight alternating pairs
per cell. The harness mode gate, numeric placeholder 1000 following
Cut 57 and CHECK PASS are mechanical. This descriptive protocol sets
no performance threshold. The [pre-run comparisons](handoff-65-ready.md)
were reported separately and corroborated by identical post-clock work
digests within each cell. The committed attempt holds no standalone
pre-run comparison log. Same fresh closed control as in readiness.
The public DONE status is verified then removed for trade equality.
The subset comparison ignores its destination creation time.
Different mixed populations are outside this comparison.

Time in ms per call, min / median / max of eight batch averages. Ratio is
median candidate divided by median base. Paired range reports min /
median / max of the eight individual candidate-to-base ratios. Keep all
observations. 36 base and 38 candidate batches were shorter than the
manual's approximate three-second target. Treat small differences with
caution, especially save and filter.

| Operation | Calls per batch | Cut 64 | Cut 65 | Ratio | Paired range | Slower |
| --- | ---: | --- | --- | ---: | --- | ---: |
| reopen | 12 | 182.00 / 187.98 / 204.34 | 196.46 / 209.32 / 423.24 | 1.114 | 1.043 / 1.090 / 2.071 | 8/8 |
| long | 240 | 11.58 / 12.28 / 13.63 | 8.53 / 8.94 / 9.52 | 0.728 | 0.698 / 0.726 / 0.774 | 0/8 |
| trades | 480 | 2.45 / 2.59 / 2.68 | 3.19 / 3.57 / 3.82 | 1.382 | 1.299 / 1.349 / 1.461 | 8/8 |
| panel | 12 | 423.62 / 446.09 / 477.53 | 399.00 / 411.36 / 444.97 | 0.922 | 0.886 / 0.939 / 0.987 | 0/8 |
| filter | 4 | 579.20 / 610.26 / 655.66 | 545.22 / 581.76 / 611.33 | 0.953 | 0.869 / 0.947 / 1.044 | 1/8 |
| save | 8 | 307.26 / 322.84 / 346.03 | 308.33 / 331.46 / 511.71 | 1.027 | 0.958 / 1.004 / 1.605 | 4/8 |

Allocation counts and MiB each show base / candidate. Each peak column
shows process high-water MiB before / after one call. Fresh process per
cell and arm, outside paired timing. One observation only. Rprofmem
omits native allocations and new-page markers. High-water includes
store setup and opening and cannot identify call-local peak use.

| Operation | R allocations | R MiB | Cut 64 peak | Cut 65 peak |
| --- | ---: | ---: | ---: | ---: |
| reopen | 5007/5314 | 16.9 / 47.8 | 207.5 / 217.1 | 225.5 / 253.0 |
| long | 303/458 | 20.9 / 22.4 | 206.3 / 215.8 | 224.6 / 224.6 |
| trades | 352/537 | 5.9 / 6.8 | 207.6 / 207.8 | 223.3 / 223.3 |
| panel | 10193/7547 | 988.9 / 981.2 | 207.6 / 309.8 | 219.1 / 297.7 |
| filter | 14944/12316 | 1113.7 / 1081.7 | 207.6 / 324.3 | 216.2 / 299.7 |
| save | 5959/6147 | 33.1 / 45.4 | 207.6 / 233.0 | 226.6 / 265.6 |

## Correctness

After update 66, [exports-matched.R](exports-matched.R) passed on the
two fresh installed arms, including the serial versus two-worker exact
comparisons and base versus candidate. The changed mixed default now
refuses wide export, the completed pool warns on two exclusions, and
named stopped trades carry INCOMPLETE. The copied saved results,
eligible metrics, diagnostic inputs and results, Q6 promotion retry
and objective conclusions agreed on like evidence. Another 541 debug
candidate-evidence assertions passed. Together with readiness this is
4,727 assertions in 14 distinct topics on the reconciled build, no
warnings, failures, errors or skips. Correctness evidence is separate from the timing record.
[Close recheck](close-review-65.md) passed after the later correction.
Combined qualification remains with the release lead.
