# M1 to release lead · update 66 · Cut 65 read costs and integrated replay

Role: record
Status: draft
Authority: [updates 63–66](https://github.com/blechturm/ledgr/blob/0c77aabcc/dev/release/v0.3.0/messages.md).
[Readiness and source pins](handoff-65-ready.md) · [hand-back](slot-released.md)
· [protocol](../../bench/timing/protocols/cut65-retained-1/protocol.md)
· [raw attempt](../../bench/timing/records/cut65-retained-1/report65/attempt-1/raw.csv)
· [checker](../../bench/timing/records/cut65-retained-1/report65/checker.txt)
· [memory](../../bench/timing/records/cut65-retained-1/report65/memory/).

## For the maintainer

Flag **reopen and trades**. Both cost more in all eight pairs. Recommend
accepting the measured costs of fail-closed checks for v0.3.0 and retaining
the resource evidence for WS9. No timing waiver, new gate, automatic
repeat or optimization request. The lead owns the combined qualification.

- Reopen costs another 21.35 ms per warm read of the full sweep and
  allocates another 30.9 MiB in R. The OS observation also rose.
  The new checks cover 131,072 history and 34,048 trade rows. The
  candidate retains two child queries and validates the returned owners,
  endpoints, sequences and counts. This cost can matter to repeated
  saved-result inspection, particularly on larger stores. The worst pair
  exceeds twice baseline. It is included. The median paired ratio is
  1.090. No evidence here identifies the cause of the outlier.
- Trades cost another 0.99 ms for all 34,048 rows. The relative change
  is substantial even though absolute cost is small. This public path
  now checks admission, associations, counts and sequence and appends
  owner status. No measurement isolates which accounts for how much.
  A pooled analysis could otherwise include the stopped owner's only win.
- The other four need no separate decision in my assessment. Long and
  panel were faster in all pairs. The filter used both projections.
  Save took longer in half the pairs, with a higher allocation count
  and peak. Keep the memory increase visible. No aggregate speedup,
  extrapolation to other sizes or claim of improved execution speed.

## One exclusive attempt

Original Balanced plan restored. The shared checker passed again on
the copied attempt. 96 slots, no foreign R, eight alternating pairs
per cell, all work labels equal within cell. The 1000 field follows
the descriptive Cut 57 convention. It establishes no release threshold.
All six exact comparisons passed again before the runner. Same fresh
closed control as in readiness. The public DONE status is verified then
removed for trade equality. The subset comparison ignores its destination
creation time. Different mixed populations are outside this comparison.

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
warnings, failures, errors or skips. Separate independent close and
combined qualification still required.
