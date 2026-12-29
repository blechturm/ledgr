# Probe findings: where work runs between R and DuckDB

Role: record, executed probe before the [C3 seed](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed.md).
Status: exploratory. Binds nothing. 2026-12-28.

**What ran.** Installed builds only, one fresh R process per cell, serially.
Release `4bbd890d` and tag `v0.2.2` (`7539be45`), each installed from
`git archive` into its own library. Windows x64, i9-12900K, R 4.6.1,
DuckDB 2.0.1, DBI 1.3.0. Balanced power plan, no affinity, other agents
active on the host. These are leads. None is a gate record or a claim.

| Script | Question | Evidence |
| --- | --- | --- |
| [probe.R](probe.R), [run.R](run.R), [collate.R](collate.R) | What crosses the boundary in one public research session, and what does it cost? | `observations/summary_*.csv`, raw `*_steps.csv` and `*_calls.csv` |
| [append.R](append.R) | Does a small write cost what it costs because of DuckDB, or because of the route? | `observations/append.csv` |
| [retrieval.R](retrieval.R) | What does a large relation cost in memory when a small answer is wanted? | `observations/retrieval.csv` |
| [semantics.R](semantics.R) | Where do plain R and DuckDB answer the same question differently? | `observations/semantics.csv` |
| [tie.R](tie.R) | Does one tie order the same way everywhere in the package? | `observations/tie_*.csv` |

Rerun everything: `Rscript dev/spikes/persisted_data_placement/run.R <out dir> <library> <library>`,
then the three scripts without a ledgr arm with `<out dir>` as their one argument.

## 1. A determinism defect, found on the way

One sealed snapshot, two complete membership sets with equal effective and
knowledge time, different sources, caller-supplied set IDs `set_a` and `Set_B`.

| Release build | `LC_COLLATE = C` | `English_United States.utf8` |
| --- | --- | --- |
| `ledgr_facts_resolve()` members | AAA | BBB CCC DDD |
| Committed run | trades AAA | refuses, `ledgr_diagnostic_corrupt` |
| One-candidate sweep, final equity | 1,000,002.82 | 1,000,008.70 |

The snapshot hash is the same in both columns. The fold and the resolver
break the tie with locale `order()` ([provider](../../../R/availability-provider.R#L79-L83),
[prepared plan](../../../R/availability-provider-prepared.R#L59)). The history
substrate uses radix order. The SQL validation of the stored trace uses byte
order. The committed run fails closed because R and SQL disagree. The sweep
has no such check and returns different economics by locale. With the set
IDs ledgr generates itself both collations agree. v0.2.2 already shows the
resolver difference. Reported to the maintainer on discovery; not ours to fix.

## 2. Short books pay a fixed database cost; the fold is not the problem

Same public script, same rule, same fills (121 at 12 x 90, 8,150 at 100 x 756).
Uninstrumented seconds, median of four warm books in one process.

| Step | 12 x 90 release | 12 x 90 v0.2.2 | 100 x 756 release | 100 x 756 v0.2.2 |
| --- | ---: | ---: | ---: | ---: |
| Committed run | 0.665 | 0.331 | 1.833 | 2.722 |
| Read fills | 0.084 | 0.082 | 0.134 | 0.443 |
| `summary()` printed | 0.252 | 0.182 | 0.358 | 0.660 |
| Reopen a run | 0.111 | 0.036 | 0.135 | 0.048 |
| Sweep, 10 candidates (one observation) | 0.547 | 1.332 | 4.26 | 20.73 |

Instrumented split of one warm run (wrappers add time; read shares, not walls):

| Per warm run | 12 x 90 release | 12 x 90 v0.2.2 | 100 x 756 release | 100 x 756 v0.2.2 |
| --- | ---: | ---: | ---: | ---: |
| R work inside the run's transactions | 0.07 s | 0.09 s | 0.35 s | 1.97 s |
| `dbAppendTable` calls | 18, 0.22 s | 2, 0.02 s | 18, 0.25 s | 2, 0.03 s |
| Store marker reads | 18, 0.03 s | 1, under other reads | 18, 0.04 s | 1, under other reads |
| Diagnostic records and validation | 0.11 s | none | 0.15 s | none |
| Other reads | 22, 0.12 s | 16, 0.12 s | 22, 0.18 s | 16, 0.19 s |
| Checkpoint | 0.04 s | 0.02 s | 0.06 s | 0.03 s |

- The release fold is several times faster. The fixed work around it grew,
  so a 90-bar book is about twice as slow and a 756-bar book is faster.
- The 18 appends carry 1 to 149 rows each. Their cost does not follow rows.
- The marker count of 18 matches M1's count on a different fixture.
- Every public call opens its own connection. Reading 121 fills sends those
  121 rows back into DuckDB as a temporary table and reads them out again.
- The two builds store different evidence. The difference is not "the cost
  of durability" and no saving follows from a phase total.

## 3. The cost of a small write belongs to the route

| Append into an existing table, one transaction | 1 row | 100 rows | 10,000 rows |
| --- | ---: | ---: | ---: |
| `DBI::dbAppendTable` | 7.0 ms | 7.4 ms | 9.2 ms |
| Register the frame, `INSERT ... SELECT` | 3.0 ms | 2.7 ms | 3.7 ms |
| Prepared `INSERT`, bound columns | 1.1 ms | 23.1 ms | 2,310 ms |

An ordered read of the same rows: 2.0 to 3.3 ms. `SELECT 1`: 0.7 ms. Open,
one query, close with shutdown: 68 ms. Inside ledgr one append showed 13 to
18 ms under instrumentation: the qualified table name adds two `DESCRIBE`
queries before the insert.

## 4. Fetching in chunks does not bound process memory

Bar-shaped rows, 50 instruments, shuffled insertion. Peak working set, MiB.
A process that only counts rows peaks at 104.

| Route, one thread | 0.5 M rows | 1 M rows | 2 M rows |
| --- | ---: | ---: | ---: |
| Whole ordered result into R | 226 | 313 | 516 |
| Ordered, 10,000-row chunks, each discarded | 225 | 314 | 517 |
| Unordered, same chunks | 205 | 267 | 416 |
| Ordered reduction in SQL, one row out | 150 | 193 | 278 |
| The same reduction, default threads | 170 | 241 | 360 |

The driver holds the whole result before the first chunk arrives. Chunking
bounds the R heap only. The sort adds about 50 MiB per million rows.
Reducing in the engine halves the growth; more threads cost memory and save
time (0.54 s against 0.09 s at 2 M). The old "about 125 MB per million bars"
is the right order of magnitude today.

## 5. Where R and DuckDB answer differently

| Question | R | DuckDB 2.0.1 |
| --- | --- | --- |
| Order of text keys | `sort()` follows the locale; `method = "radix"` is byte order | `ORDER BY` is byte order (matches radix on the 19 test IDs) |
| Row order among tied sort keys | stable | differs between 1 thread and each of three 8-thread repeats |
| Row order with no `ORDER BY` | n/a | insertion order while `preserve_insertion_order` is on; otherwise varies |
| `sum()` of 2 M doubles | long-double accumulator | equals a plain left-to-right loop at 1 thread; different bits at 2 and at each 8-thread repeat; grouped sums differ in all 50 groups |
| An order-fixed sum | plain loop | `sum(v ORDER BY i)` equals the loop at 1 and 8 threads; `fsum()` was stable |
| NaN | missing under `is.na()`, dropped by `na.rm` | a value: `max()` returns NaN, `NaN = NaN` is true, sorts before NULL |
| Sub-microsecond time | kept in the double | truncated by `TIMESTAMP` |
| `count(*)`, `sum(INTEGER)` | integer | numeric; a BIGINT above 2^53 loses digits |
| `0.1 + 0.2 = 0.3` | false | true: the literals are DECIMAL |

## Corrections after the response (2026-12-28)

The observations above stay as recorded. Three readings of them were wrong
or too strong. See the [response](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_response.md)
and its [probe](response/probe_findings.md), which I reran.

- **Section 1 understates the defect.** With one member per tied set the
  committed run does not refuse. The strategy is called on BBB and the
  decoded record shows AAA at AAA's prices. My fixture refused only because
  its sets had different widths. "Four orderings" should read: two R sites
  by locale, admission by radix, SQL by its default.
- **Section 4 claims too much.** The driver holds the whole result as an R
  data frame before the first fetch, so chunking does not bound the R heap
  either; it bounds the returned chunk. The reduction arm projects fewer
  columns and does different work, so "halves the growth", the per-million
  slopes and the sort share are not supported. Keep the peaks as warnings.
- **Section 5, the order-fixed sum.** `sum(v ORDER BY i)` equals a plain
  loop. It does not equal R's `sum()`. A fixed order does not make a SQL
  sum a substitute for an R reduction.

Section 3 times the append call between begin and commit on a toy table. It
shows no net saving for a durable publication.

## What the seed may consume

- Sections 1 and 5 are executed counterexamples to "an ordered read is an
  ordered read" and "a sum is a sum".
- Sections 2 and 3: on small operations the number and route of crossings
  decides the cost, not which side computes.
- Section 4: at scale, what crosses decides the peak, and chunking the fetch
  is no bound.

## What stays open

- Every time above needs a paired record on the registered host before it
  supports a decision. Under 30 ms this host has not resolved differences
  (Cut 57 calibration).
- The Linux and DuckDB 2.0.0 behaviour of sections 4 and 5.
- Whether a caller's `default_collation` reaches ledgr's bare `ORDER BY` reads.
- The retrieval peak of ledgr's own readers on a large ledger. Section 4
  shows the mechanism, not a ledgr reader.
