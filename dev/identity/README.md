# Native identity writer qualification

Encoding rule 1, parameter rule 1 and candidate seed rule 1. Cut 54 WS96
working tree over `c5914141`. See the [contract](../../inst/design/contracts.md#contract-native-parameter-identity),
[constructor](../../R/parameter-value.R), [writer](../../R/identity-encoding.R)
and [topic](../../tests/testthat/test-native-parameter-identity.R).
Only private functions are exercised. No live caller, seed, store binding or
sealed snapshot changes here.

## Reference and replay

The topic builds XDR fields from literal type words, lengths, attribute
tags and payload bytes for all supported kinds and both seed layouts.
It checks base R's version 2 body after the header against these bytes.
The [qualification script](qualify.R) assembles the larger ordered value
and two seed lists directly in base R. It hashes the raw body without
serialization before comparing to the installed writer's calling convention.
The literals came from base R 4.6.1 on Windows independently of the product
writer. They were reproduced on both releases and platforms below. Do not
regenerate expectations from the constructor or writer.

| Input | SHA-256 of body |
| --- | --- |
| Indicator with nested list, factor, Date and UTC time | `8c50f8833f585f245a00b6dd7e1e20285e2284a8c6507eeb9e75e87b9a7f11fb` |
| Sweep, 42, NULL, NULL, bytes 0–31 and 32–63 | `889514273f8072cb51ebdcb01c5c7b88f26fa143e8d9667ade4ef77fae3f7f8e` |
| Walk-forward, 42, fold 3, train, same bytes | `9ae68d9cf72cb5f04034c934a198bbeff42404c0715a7fcbe55e0ac7a90e2196` |

Run each command with the indicated Rscript in a fresh UTF-8 session.
The second command switches to the C locale. The source root needs only
the two R modules and the script, with digest and rlang installed.

```sh
Rscript --vanilla /path/to/ledgr/dev/identity/qualify.R /path/to/ledgr utf8
Rscript --vanilla /path/to/ledgr/dev/identity/qualify.R /path/to/ledgr C
```

All eight runs passed with digest 0.6.39. Linux used offline containers
with the three files mounted read-only. Windows used native UCRT builds.
Each cell includes a debug-off elapsed observation in seconds for 1,000
constructions and fingerprints of the mixed record after the first check.
These single observations are context only. They do not measure a sweep.

| Platform | R | rlang | UTF-8 | C |
| --- | --- | --- | --- | --- |
| Windows | 4.6.0 | 1.3.0 | 0.140 | 0.210 |
| Windows | 4.6.1 | 1.3.0 | 0.130 | 0.180 |
| Linux, `causalstress-wp02-r46:20260728t070146z` | 4.6.0 | 1.2.0 | 0.137 | 0.151 |
| Linux, `ledgr-bench:dev5` | 4.6.1 | 1.3.0 | 0.136 | 0.159 |

The sweep, train and test seeds were 143987753, 451317150 and 1589150391.
Unmarked non-ASCII UTF-8 converged in a UTF-8 locale and refused in C.
The checks also cover grown vectors, declared Latin-1, attribute order,
an arithmetic missing value and ordering with non-ASCII and prefix keys.
LC_CTYPE and LC_COLLATE were both English_United States.utf8 on Windows
or en_US.UTF-8 on Linux for the first column and both C for the second.
The final run checks all 27 shared mappings and five refusals against
literal code points in the range 80–9f (hex) on every build.
The separate one-off Windows 4.6.1 bulk check used the
[original shape](../spikes/native_layout/probe.R#L13-L20)
with every non-ASCII value, level and repeated name alternately marked UTF-8
and unmarked via `rawToChar(charToRaw(s))`. The two base bodies differed.
All 1,000 strategy hashes matched after construction, using
[the same index rule](../spikes/native_layout/runner.R#L29-L30). This
isolates the encoding issue before the storage round trip in WS97.

## Detection and limits

With debug on, run the three test topics from the package root.

```r
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
testthat::test_local(".", filter = "native-parameter-identity|execution-and-feature-identity|verification-store-and-codebase-gates")
```

In a disposable environment removing only the canonical double NA assignment
made `list(k = NA_real_)` and `list(k = NA_real_ + 0)` compare equal as R
inputs but hash differently. The exact equality check detected the change.
Returning zero bytes from the writer under a stale process ID refused
before a seed was returned. The topic checks an unavailable interface
separately. Replacing radix ordering with default ordering in memory
returned a then B in English collation, failing the required B then a.
The final Windows 4.6.1 debug-on checks passed 256 native, 168 execution
identity and 42 store assertions. The installed package also passed 256
native assertions under UTF-8 and 255 under C (one encoding branch differs).
Admission visits heterogeneous child nodes once and handles
homogeneous leaves in bulk. No collection of pulses, bars or candidates
is traversed by these helpers. Later workstreams own all live routing,
persistence, rollback, replay, and integrated measurements.
