# Follow-up · What made the native writer slow?

2026-12-22 · Nonbinding exploratory observations after the
[reviewed run](README.md) at `c4393f9c`. Same Windows R 4.6.1 and package
library as the [profile](cost.md). No change to either frozen writer.
These in-memory trials used hand-built inputs, outside the provider-derived
evidence and the Spike 3 verdict. No implementation or speed gate is proposed.

The [prototype](../parameter_identity/encoding.R#L3-L8) converts each
string to UTF-8, writes its length and concatenates its bytes separately.
In one session the 100 identifiers alone took 396 µs of a 563 µs median
for the whole synthetic slice. These are separate microbenchmarks.
A single string took 4.45 µs on that path versus 10.65 µs batched.

## Two exploratory runs

Each row reports median microseconds to **encode only** the same shape,
including R-level preparation. Each variant has its own baseline. Model
the [slice](writers.R#L5-L10) with `I001` through `I100` or `I1000`,
cash 1e6, EOD, 1L seed, next_open, strategy quantity 11L and empty features.
Use the first 38 lines of [profile.R](profile.R) for six alternating warm
batches. Override only the string and name loops of a private native writer.
Below 16 entries retain the scalar loop. This cutoff was convenient, untuned.

| Layout | IDs | Calls per batch | Original | Variant | Counted B per call, original → variant |
| --- | ---: | ---: | ---: | ---: | ---: |
| Interleave | 100 | 220 | 669 | 226 | 4,512 → 21,752 |
| Interleave | 1,000 | 50 | 4,169 | 388 | 40,520 → 205,384 |
| Lengths first | 100 | 180 | 618 | 189 | 4,512 → 5,856 |
| Lengths first | 1,000 | 42 | 4,013 | 242 | 40,520 → 52,672 |

Both variants convert the vector to UTF-8 once, compute byte counts with
`nchar`, use −1 for missing, join nonmissing bytes in order and write all
lengths together as big-endian four-byte integers. Interleaving scatters
the lengths into a preallocated raw vector and fills the remaining slots.
It matched original bytes on the three tested universe widths (1, 100,
1,000) and a named mixed vector with missing, empty and Unicode entries.
At width one the scalar fallback took 190 µs versus 176 µs for the original.
The lengths-first layout concatenates both blocks. It changes the format.
The exploratory short-vector fallback must not silently become a format
rule. Choose one unambiguous layout independent of optimization thresholds.

Typed JSON medians in the two runs were about 68–70 µs at 100 and
77–80 µs at 1,000. The native speedup is relative to the original R loop.
Allocation counts can miss small and library allocations. No cross-runtime
or general fidelity check ran on the variants. No end-to-end conclusion,
cache design or compositional hash policy follows. The useful inference
for the RFC is that long string vectors merit a bulk write before considering
new dependencies, compilation or caching.
