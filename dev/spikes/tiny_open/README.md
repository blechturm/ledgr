# WS113 · First and repeated verified opens

Role: record, non-binding diagnostic.
Status: accepted as diagnostic evidence. See the [cut disposition](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition).
Authority: [Question and stop rule](probe_findings.md).

**Partial recovery.** The correction beat the original build in all 24
batches. First-open recovery was substantial but mixed on bars (11/12
faster), so a consistent first-open improvement across both fixtures is
inconclusive under the charter. The correction still trails the baseline
on repeated verification. This exercise cannot adjudicate a cold gate.

## Results

Median milliseconds across 12 blocks. First measures one public open in
a new R session after loading ledgr. Batch measures the mean of the next
20 individually timed opens per session. Both exclude public close.
Changes are medians of within-block differences, so subtracting the
displayed build medians need not give the same numbers.

| Fixture and clock | Baseline | Original | Corrected | Corrected − original | Corrected − baseline | Slower than baseline |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Bars first | 101.0 | 153.6 | 109.0 | −39.6 | +12.6 | 8/12 |
| Sessions first | 105.0 | 159.6 | 116.1 | −43.0 | +13.9 | 8/12 |
| Bars batch | 66.1 | 94.6 | 80.7 | −14.4 | +15.3 | 12/12 |
| Sessions batch | 73.7 | 102.9 | 85.5 | −16.6 | +11.6 | 10/12 |

- Relative to baseline, the third through tenth sorted first-open changes
  span −31.9 to +22.4 ms on bars and −67.3 to +16.6 on sessions. The
  sessions median changes sign by build order. No precise first-use loss
  established. These are descriptive spreads, not confidence bounds.
- Both order splits retain a median batch loss, +13.7 / +15.6 ms on bars
  and +8.7 / +13.9 on sessions (corrected earlier / later). Including
  close and loop overhead leaves paired losses of +15.4 and +11.6 ms.
  This cost applies to forced reopens, not each strategy or pulse.
- [Calls](evidence/opens.csv), [quartiles](evidence/levels.csv) and
  [paired changes](evidence/changes.csv) retain all 72 processes and
  1,512 opens. Batch wall is repeated on each row of its process.

## Scope and reproduction

Windows R 4.6.1, DuckDB 2.0.1, debug off, High performance, launcher
affinity 0xFFFF, default connection settings. No host probes or traces
inside the timed workers. No OS cache flush. The original installed
`be7c1d87` and `e9b46a70` libraries and a fresh `5359b7d3` install
used the registered Cut 57 tiny stores, 128 bars without / with venue
sessions. Both rule 6 builds read the same files. No comparison to an
earlier timing window, inference about a large store or warm run, or
change to the [gate disposition](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#attempt-2-outcome).

Use absolute paths and `Rscript --vanilla`. [run.R](run.R) takes the
input CSV, three installed library directories in table order and a new
directory. To reproduce without private data, use [build-public.R](../../bench/cut57/build-public.R)
with each of the first two libraries, a new directory each and `tiny`,
then row-bind their inputs CSVs with one header. [analyse.R](analyse.R)
takes the resulting opens.csv and an existing output directory.

[check.R](check.R) takes the three libraries. It regenerates both summary
CSVs in scratch, rebuilds public fixtures, replays [measure.R](measure.R)
under [audit.R](audit.R) for each build and fixture, diffs identities and
call indices, requires 21 full hashes per process and checks package
scope. No timing equality expectation on fresh executions. In the
[probe](probe.R), appending `skip-repeat` after library, inputs and
`tiny_bars` failed on call two as intended. No product code added or
removed. Keep batch timing as a diagnostic only.
