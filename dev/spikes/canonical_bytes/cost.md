# Identity cost observations · Windows R 4.6.1

[Profile](profile.R) on the [evidence build](evidence/environment.csv#L2)
with debug enabled before package load. Reuse the synthetic
[Cut 43 broad fixture](../../bench/v0_2_3_cut43_diagnostic_records/run.R#L461-L473),
100 short identifiers × 500 pulses, with one constant position size per run.
One warm committed run through handle close took 605.6 ms. Constructing
a grid and sweeping eight different sizes on one worker took 989.1 ms.
Both started from the existing snapshot and experiment. These single
workflow observations give scale only. No cold, peer or release timing.

## Which calls recur?

A separate in-memory trace repeated those operations with fresh quantities.
Count the [config_hash entry](../../../R/config-hash.R#L1) and classify
[canonical cache lookups](../../../R/config-canonical-json.R#L107-L109)
by object shape. The table shows requests / distinct cache keys / hits.
Distinct keys are current cache behaviour, not semantic equivalence.

| Shape | Run | Grid and sweep |
| --- | ---: | ---: |
| Projected config | 1 / 1 / 0 | 0 / 0 / 0 |
| Stored config | 1 / 1 / 0 | 0 / 0 / 0 |
| Strategy list with qty | 2 / 1 / 1 | 24 / 8 / 16 |
| Empty list | 2 / 1 / 2 | 16 / 1 / 16 |
| Other | 19 / 6 / 18 | 81 / 34 / 56 |

One `config_hash()` call for the run, zero for the sweep. The trace
does not price unrelated payloads or direct uncached writes. Empty
lists are grouped by shape, with no assumption about their purpose.

## Matched writer observations

Six alternating warmed batches, 200 calls each for the slice, 500 for
each smaller payload. Times are min / median / max microseconds per
operation. Hashing includes encoding. Shared projection was 8.6 / 8.8 /
9.4 µs, seven observed allocations and 1,696 B. No cache in either arm.

| Payload and writer | Encode µs | With SHA-256 µs | Output B | Allocations / B |
| --- | ---: | ---: | ---: | ---: |
| Broad JSON | 59 / 68 / 73 | 69 / 96 / 152 | 1,289 | 1 / 1,344 |
| Broad native | 448 / 486 / 535 | 504 / 602 / 654 | 967 | 5 / 4,512 |
| Quantity JSON | 22 / 26 / 50 | 27 / 35 / 57 | 112 | 0 / 0 |
| Quantity native | 30 / 35 / 47 | 48 / 63 / 189 | 23 | 0 / 0 |
| Empty JSON | 5 / 11 / 20 | 10 / 11 / 12 | 52 | 0 / 0 |
| Empty native | 17 / 18 / 25 | 13 / 14 / 17 | 6 | 0 / 0 |

`Rprofmem` per-call averages over 50 operations were the same with and
without hashing. Zero means no counted allocation. Small R objects and
library allocations can escape it. Independent batches show timing noise.
JSON uses R tagging and the existing compiled formatter. The native
prototype loops in R over strings, including 100 instrument identifiers.

**Early stop.** The median gap for one slice including hashing was 0.506 ms,
about 0.084% of the observed run. Even charging every quantity and empty
request as an uncached encode plus hash gives a median gap of about
0.73 ms for the sweep (24 × 28.86 + 16 × 2.52 µs), about 0.074%.
This is a scale estimate for these shapes. It overcharges hits and includes
non-identity uses. It is neither a measured speedup nor a bound for all
JSON work. The [accepted clarification](charter_v2.md#L102-L112) stops
the 1,000-candidate extrapolation here.

**Review F1–F3.** This estimate prices just 40 of 121 sweep lookups.
The other 81 (34 keys), all direct uncached writes, different universes,
larger grids and cache resets remain unpriced. The actual workflow delta
is unknown. Debug can affect both counts and time. The [independent repeat](review.md)
confirmed the counts on the same shape. Neither observation estimates
production performance. [Later batching notes](serialization_notes.md)
address a string loop separately and do not revise these figures.
