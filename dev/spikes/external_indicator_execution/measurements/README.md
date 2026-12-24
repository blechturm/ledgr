# Scope and reproduction of the clocks

With the installed [probe versions](../probe_findings.md), microbenchmark
and LEDGR_INTERNAL_DEBUG=0, run `Rscript --vanilla cost.R TTR <scratch>`
from the parent directory and repeat with talib. One process per provider,
one warmup and four alternating pairs per cell. All times are elapsed
milliseconds. This is a local Windows development sample under uncontrolled
load. Timings and heap observations are excluded from deterministic diffs.

| Original sample, 252 rows, one instrument | TTR segment | TTR windows | talib segment | talib windows |
| --- | ---: | ---: | ---: | ---: |
| SMA(20) | 0.34 | 48.82 | 0.12 | 12.21 |
| MFI(14) | 1.83 | 165.87 | 0.48 | 33.71 |
| CMF(20) | 0.94 | 182.69 | 0.44 | 45.40 |
| CCI(20) | 1.35 | 145.35 | 0.35 | 42.55 |
| Bollinger outputs(20) | 0.72 | 106.41 | 0.19 | 19.51 |
| Cold through fills, SMA only | 870 | 964 | 976 | 960 |
| Warm through fills, SMA only | 542 | 637 | 533 | 611 |

**Calculation.** [TTR](TTR-phase.csv) and [talib](talib-phase.csv)
measure [execute](../core.R) on the same tick fixture. Include slicing,
argument mapping, calls, checks and aligned output. One call versus
233 for width 20 or 238 for width 15. One call yields all native band
outputs (four in TTR, three in talib). These counts describe the harness
alone. ledgr also recomputes full ranges and up to four sampled prefixes
for one instrument (R/history-features.R:572-575,621-650). Compare within provider. The
first harness carried source row labels into sliced frames and measured
2,846 ms median for TTR MFI windows. It was rejected as unrepresentative.
Restoring automatic row names matches R/history-features.R:197-202.
The providers were unchanged. Do not infer native arithmetic cost alone.

**Workflow.** [TTR](TTR-workflow.csv) and [talib](talib-workflow.csv)
use ledgr's actual scalar and series paths for SMA. Cold starts before
generating ticks and sealing. Warm reuses one unchanged snapshot after
checking its stored closes. Changing the facts requires resealing.
Both include definition and experiment setup, committed execution with
a distinct run ID, reading the value on each pulse, a flat target to
equalize work, fill retrieval and closing the run. Neither includes
process startup, library loading or snapshot teardown. Do not add a
phase clock to a workflow clock.

**Independent rerun.** [Original and review medians](../review.md)
and [raw review clocks](review/) preserve both four-pair samples.
Isolated SMA calls took longer in both calculation reruns. The warm
talib difference changed from +78 to −32 ms. Its original warm ranges
already overlapped, as did TTR's warm ranges on rerun. TTR's direction
repeated. Neither sample resolves workflow cost or scaling.

Peak R heap uses the sum of separate GC high-water marks after reset,
including live objects and excluding native allocations. Largest recorded
phase peaks were 58.1/85.7 MB for TTR and 56.7/85.1 MB for talib
(segment/window). Workflow maxima were 136.3/135.3 and 144.4/144.6 MB.
No RSS, scaling or speed certification claim.

## Reading the evidence

[Direct calls](../runner.R) use automatic frame labels. For each of
the two 252-bar histories, change or remove 37 or 41 older rows. Compare
only after a full new window. Widths 15 and 20 are coprime to both offsets.
The long tick SMA uses 41. Compare entire prefixes of 173 or 313 bars
against extensions. Compare selected endpoints to separate direct calls
on exactly one window. Exclude EMA/RSI from isolated recalculation.
Threshold flips require finite values on both sides. Integer tick counts
are exact for these fixtures. No production price is rounded.

[Sealed pairs](../sealed.R) use actual stored rows and custom definitions
with both carries disabled. Test one share at the chosen bar only for
MFI below 20 or above 80, CCI or CMF above zero or percent B above one.
The latter observes admission at the final bar, not a fill opportunity.
Check every MFI pulse from the volume gap through recovery against the
fresh segment. A refusal has no fill count. The successful gap comparison
does not certify declared sessions, lifetime boundaries or other backends.
