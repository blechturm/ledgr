# What the measurements mean

Windows x64, R 4.6.1, DuckDB 2.0.1, checked Cut 54 installation df69f65b,
debug off, synthetic split-adjusted bars, deterministic strategies, UTC.
Observations only. No timing thresholds, no cache flush or interleaved pairs.
Decimal MB throughout. Raw CSVs contain seconds and bytes.

## Construction and storage

[Construction](build.csv) measures snapshot creation including sealing, then
a warm iteration on that verified snapshot through public run handle or
walk-forward result and closing the returned run handles. The total starts
before generating bars and ends after closing the store. It includes reopen
and, for sessions, saving the research copy of the admitted map. No package
load, separate inspection or prototype writes in these clocks. A changed
price history, universe or calendar needs a new snapshot.

| Fixture | Prepare s | Warm s | Total s | Closed MB |
| --- | ---: | ---: | ---: | ---: |
| 1,000 candidates, one fold | 0.27 | 20.47 | 20.92 | 14.69 |
| Same grid, two folds | 0.34 | 37.97 | 38.49 | 19.94 |
| 200 instruments x 1,000 pulses | 0.77 | 2.44 | 3.47 | 23.87 |
| 1,000 x 1,000 | 2.69 | 6.91 | 10.52 | 76.30 |
| 1 x 10,000 | 0.43 | 3.76 | 4.43 | 12.86 |

The grid crosses 500 strategy values with two feature periods. The strategy
ignores k, deliberately creating ties. Features were not precomputed.
[Grid publication](grid.csv) starts after resolution and reads no grid from
scores. A private hook observes the admitted map at R/walk-forward.R:190-193.
An in-process validator shim uses sweep role constraints for the session tag
(R/parameter-store.R:32-48). The actual writer, bindings and reader use the
new tag on copies. No file in the package changes. Bulk append in an extra
transaction costs 0.14 / 0.15 s plus checkpoint 0.03 / 0.02 s, with 0.70 MB
retained and ~42.5 MB summed heap maxima in either case. Process peaks
204 / 196 MB include setup. One and two folds both have 1,000 membership
rows, 2,000 roots, 4,000 nodes. Used blocks grew by 4 and 5 (1.05 and
1.31 MB). Closed file growth was 2.10 and 0 MB because of free pages.
Neither difference prices one more fold's grid. Batch sizes and value shapes
matter. No evidence yet on multi-session churn or atomic replacement.

[Layout](layout.csv) isolates logical rows in fresh DuckDB files, with and
without indexes. Compare current storage to normalizing completion, then
compare two key choices on the normalized data. Indexes include primary
keys and, for compact metrics, a unique evaluation ID. Scores had 18,018
rows but just six different completion strings. DuckDB can compress
repetitions and R already parses distinct strings (R/valuation-summary.R:505-536).

| Isolated shape | Indexed bytes | Without indexes | Read R object bytes |
| --- | ---: | ---: | ---: |
| Current score rows | 3,158,016 | 798,720 | 5,087,728 |
| One completion per evaluation, repeated natural key on metrics | 4,206,592 | 1,323,008 | 6,603,024 |
| Same, internal integer reference on metrics | 3,158,016 | 1,060,864 | 6,603,024 |
| Current 1,003 stored residuals | 798,720 | 536,576 | 342,120 |
| Typed cash side table and residuals | 1,323,008 | 798,720 | 220,104 |
| Typed fields in the residual table | 798,720 | 536,576 | 220,104 |

File extents are coarse, schema constraints incomplete and timings include
no production refusal checks. These are structural observations. Native
scores returned 40 columns vs 28, including the complete 20-field block.
The join checked every projected evaluation column and metric against
fixture values. IDs were all known empty. Both assumptions states occurred.
This does not test stopped IDs, fractional timestamps, absent completion,
all fault payloads or all data types. Typed diagnostics matched all seven
values on the stored rows. Sparse in the expanded trace does not mean
sparse on disk. Here 1,000 of 1,003 stored residuals were reconciliation.

## Reading

[Reads](reads.csv) uses one fresh R process per operation and fixture. Setup
starts after copying, includes verified open and handle or session header,
plus session open for comparison only. First call and median of calls 2-4
below exclude setup. Each timed call runs uninstrumented. Counters on all
four rows describe one extra call after timing. Handle entries are not
physical connections. Verification entries are not hash recomputations.
No observed read recomputed the root after setup. Session checks compare
the verified root to the stored session binding.

| Read | First / repeat ms | Work on the additional call |
| --- | ---: | --- |
| 200,000 decisions, overview | 300 / 101 | 7 handle entries, 1 store entry, 1 verification, 1 empty decode |
| Completion | 132 / 46 | 1 verification, 1 empty decode |
| Actions | 51 / 36 | 1 verification, no decode |
| Sizing | 48 / 41 | 1 verification, no decode |
| Valuation | 8 / <1 | Inapplicable here, no connection |
| A001 point, 200 / 1,000 instruments | 197 / 64 and 208 / 71 | 2 rows for 1 answer |
| A002 no action, 200 instruments | 268 / 94 | 1 row for 1 answer |
| A001 history, 200 / 1,000 | 213 / 102 and 226 / 111 | 1,167 rows for 1,000 answers |
| Full trace, 200 / 1,000 | 358 / 213 and 1,022 / 835 | 201,168 / 1,001,168 rows |
| Session before / after grid | 390 / 417 and 375 / 386 | 18,018 scores, 6 linked-run roots in both |
| Folds / scores by ID | 506 / 416 and 426 / 421 | Same 18,018 and 6 per call |
| Both by ID | 870 / 762 | 36,036 scores, 12 roots, two session checks |
| Explicit grid projection | 342 / 314 | 2,000 roots, no completion projection |
| Comparison from already opened object | 44 / 2 | 2,000 rows, 36 columns, no further reads |

Session setup after publication was 205 ms, large point setup 1,027 ms.
First call is not a cold disk read. No speedup claim from the before/after
difference. Overview times capture printed output. Focused calls exercise
current producers, not future dispatch. Comparison includes lookup of the
metric from the loaded header. Its first call includes R compilation.
The grid probe checks the session root, grid hash, train membership and
typed owners on a verified connection. It lacks the full future refusal
matrix. The 6.5 ms metrics-only SQL query and raw cash query bypass checks.
Neither is a safe reader benchmark.

[Parts](parts.csv) repeats with inclusive hooks in separate calls. The
fold reader spent 139 ms in linked-run checks and 5 ms projecting
completion in a 523 ms median call. Recomputing 2,002 seeds in isolation
took 197 ms. Do not subtract timings from different runs. Point terminal
evidence cost 20 ms within 115 ms. Results agreed between both by-ID readers
and open, and between point and filtered history. The store gate read 38
bindings (33 integer, five character). A typed temporary table with a key
and exclusive value columns plus a version query matched the current values.
Medians over 20 repeats were 2.2 ms current and 3.8 ms typed. This measures
a query shape only, with no catalog or damaged-store parity.

## Retained memory

Live R heap increase after collection with the answer held, median calls
2-4. The sum of Ncell and Vcell maxima above baseline (56 and 8 bytes)
is an upper estimate for R heap growth, not simultaneous peak memory.
Windows working set and private peaks in the CSV include setup, DuckDB,
and earlier calls. object.size overcounts shared empty lists.

| Instruments x pulses | Today MB | Wide MB | Nested MB | Narrow trace MB | Separate table MB |
| --- | ---: | ---: | ---: | ---: | ---: |
| 200 x 1,000 | 33.18 | 44.27 | 33.74 | 33.00 | 0.08 |
| 1,000 x 1,000 | 164.38 | 220.26 | 164.94 | 164.20 | 0.08 |
| 1 x 10,000 | 4.76 | 5.44 | 11.50 | 4.06 | 0.77 |

First compare current with wide, then compare the narrower alternatives.
Wide pays six doubles and one pointer per logical row. At a million
decisions the heap maxima estimate rose from 201 to 274 MB. Peak process
working sets around 804-806 MB were already dominated by other allocations.
Nested keeps seven named values per reconciliation in detail. It incurs
per-record R allocation and iteration, especially costly at 10,000 pulses.
Split preserves every sequence row and omits the seven payload columns.
The separate read uses a verified handle and keyed projection with time.
It took 42 / 32 / 37 ms on repeat in table order, with no logical decode.
All keys and seven values matched on the large fixture. The split and
separate figures come from independent calls. All trace projections still
pay today's decode, and the prototype separate read uses a shadow table.
These clocks do not measure a final native implementation.

## Fresh-directory replay

The [replay](replay/) rebuilt the inputs and ran cost.R end to end.
All 140 timing rows matched on operation, fixture, call index, output
counts and the additional call's work counters. Median retained MB matched
to two decimal places for all four full trace shapes on both the large and
single-name runs. The isolated file sizes repeated. Timing moved. The
large separate read took 43 ms, the point 85 ms, the explicit grid 258 ms,
one session open 427 ms, both by-ID readers 863 ms and the comparison
projection 3.8 ms. Linked checks took 113 ms, completion projection 3 ms
and the isolated seed calculation 152 ms. These are replay observations,
not a second independent review.
