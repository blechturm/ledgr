# Native windows · WS92

Compare the [WS91 base](../ldg3386/COMMANDS.md) at 24299fa7 with that
tree plus R/features-engine.R and R/indicator-builtins.R. Windows x64,
R 4.6.1, DuckDB 2.0.1, TTR 0.24.4. SHA-256 of the installed sources, in order

```text
562d42226ca02eea7e6b29e3c98d1fd9697f1076e027cc6514907398296262b0
ce85d791a3e8acb0c357d242ecea70487926e6c715a26fde18b01add354f55dd
```

## Decision and numerical evidence

[Permanent cases](../../../../tests/testthat/test-context-strict-features.R)
failed before the fixes. On both clocks the two bar-39 histories now give
RSI(14) exactly 50. Neither buys. EMA(10) stays at 100 and 100.10 without
a purchase. A move of 0.00000001 above the previous constant produces a
buy and sale. SMA(20) keeps the integer tie. For seed 37, this runtime
read 100.04000000000001 and averaged 100.03999999999999, producing a
round trip. The test takes its expectation from the stored doubles.

Debug on, ten topic files passed 1,567 checks. After adding the longer
prefix, deletion and suffix cases the strict-feature topic passed 215
checks, including 24 new ones. Neither run had warnings, errors or skips.
With the two original regression cases isolated in testthat, restoring
one implementation at a time from the base namespace in scratch produced
the following failed expectations. Restore the removed rolling helper
in the archived functions' environment for RSI and SMA.

| Reversion | Short windows | Sealed decision case |
| --- | ---: | ---: |
| None | 0 | 0 |
| RSI series | 1 | 14 |
| EMA series | 5 | 18 |
| SMA constructor | 6 | 2 |

The strict mean uses the existing per-window R slice to preserve the
runtime's corrected mean. RSI now pays for two such means. EMA advances
all windows at each offset, without a window matrix or per-bar callback.
Matched timing and memory remain with WS95.

## Full precision comparison

Use [the same commands and fixtures](../ldg3386/COMMANDS.md) with debug
off, arm ws92, and the candidate library. Compare against LDG-3386 with
`check.R --pair=current`. [The 165 differences](delta.csv) retain both
values. Exit 1 is intentional. Both runs contain 694 cases, 12,051 rows
and 47 refusals. The existing provider warnings remain. No baseline file
or tolerance changed.

- The 31 route differences are also reported against the frozen structure.
  Across 414 RSI segment calls with a complete window the strict mean count
  increased by exactly two per call. Every other route field matched.
- Forty compute cases containing native EMA changed values, projections and
  reads together. Two individual EMA reads changed. The end-to-end fixtures
  include native EMA and SMA. Ten histories and two precomputes changed
  with calculation values or identity. No difference in validity planes,
  refusals, calculated counts, sweep tables, callbacks or causality.
- As an independent arithmetic check, wrap the three series helpers in a
  scratch runner after route instrumentation. For every segment, compare
  the whole vector with leading missing values followed by the corresponding
  constructor's scalar function on each exact slice. Count eligible RSI
  calls per case outside the quiet and shadow regions. This checked 18,474
  EMA, 15,837 RSI and 50,734 mean windows including gains and losses.
  No difference. Both candidate observation files had SHA-256
  `ff1f0274b5deafa2434f6276bf43c45ad5e2e03c0262942650e49adcd5228a3`.

## Identity

Run [aliases.R](aliases.R) in fresh processes from this directory with
debug on. B and C denote installed libraries, S a scratch directory.

```text
Rscript --vanilla aliases.R B S/base.csv
Rscript --vanilla aliases.R C S/candidate.csv S/base.csv
```

[Base](base.csv) and [candidate](candidate.csv) retain the engine,
fingerprints, snapshot and committed config hashes for each alias.
Only the three corrected definitions change both fingerprints and their
configs. Returns and custom ema_7 retain theirs. All snapshot hashes
match. The engine moves from 16dd14da to e8677360. Reusing the unmodified
WS91 returns payloads now refuses before entry on both clocks. Fresh reuse
still agrees. Both builds use format 131.

`identity.R --save-store=1` then `emitted_pin.R` against the historical
pin reports [12 differences](emitted.csv) out of 134. Each corrected form
changes its base and active fingerprint. SMA changes its series body and
capture digest. EMA changes its scalar body and capture digest. EMA and
RSI add calculation revision 1 to params. No change to a provider or
returns emission. The historical pin stays intact. The census replacement
proof passed for 161 bound and 166 excluded helpers after removing the
unused cumulative mean. All 385 calculated-count cells matched.
