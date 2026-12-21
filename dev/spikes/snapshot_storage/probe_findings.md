# Storage and data vintages | prerequisite probe, 2026-12-21

**Finding.** A month of new observations caused a second full snapshot to be
written. The largest local cost was keeping many development artifacts.
Neither measurement establishes that a new storage format is required for
v0.3.0. No RFC, implementation decision or retention authority follows.

## What was measured

Windows, R 4.6.1, DuckDB 2.0.1, installed ledgr Cut 50 (b9fa01ad, package
unchanged at dfe3d395), private adapter d51ebe6. Private inputs were read
in place. Only aggregate observations are reported. This is a local census,
not an estimate of a typical researcher's footprint.

- **Files.** Of 261.51 GiB in the guarded workspace, 224.84 GiB was under
  experiments, 14.38 GiB in the canonical database, 11.38 GiB in landing
  and Parquet combined and 10.90 GiB elsewhere. Full-file digests found
  55.41 GiB of extra identical copies within categories, including 36.80 GiB
  of experiment CSV and 14.27 GiB of experiment DuckDB. These include test
  artifacts. Equal bytes do not establish that a file can be discarded.
- **Lake.** Four builds used the same stock acquisition. One failed. The
  181,357,339 canonical bar rows represented 45,350,378 distinct tuples of
  instrument, date, timestamp, adjustment policy and numeric OHLCV. Repeated
  builds account for this overlap. Build provenance remains distinct.
- **Experiment stores.** Of 219 databases, three with write-ahead logs were
  skipped and two lacked a usable single sealed header. The remaining 214
  contained 1,112,162,128 bars across 15 recorded hash-rule/root pairs.
  Counting once per pair gives 43,729,747 bars. Historical headers were
  inventoried without certifying their contents. Even the 71 rule-5 stores
  required a rebuild under the current schema. Row counts, referenced data
  blocks and whole-file copies overlap and cannot be summed as savings.
- **Current controls.** Two fresh snapshots of the same qualified build
  started in January 2015. Through December 2025 the file was 208.76 MiB.
  Through January 30, 2026 it was 209.76 MiB. All 1,739,929 earlier bars
  matched on instrument, timestamp and OHLCV. The extension added 11,900
  bars. Both files together took 418.52 MiB. Building each took 57–60 s
  and forced verification about 1.1 s in single observations. The adapter
  materialises a window (ledgr.sharadar/R/ledgr-adapter.R:406-421).
  ledgr writes its rows and facts (R/snapshot_adapters.R:333-363).
- **Actual vendor revisions.** Between two September acquisitions, 364,198
  matching ticker/date keys changed some source field. Only 2,523 changed
  numeric OHLCV, including 230 with changed OHLC. There were 6,371 additions
  and 1,780 removals. Counting all second-vintage rows in groups touched by
  these key or numeric changes gives 36.96% by year versus 2.27% by ticker
  and year. These are row fractions, not compressed bytes. Tickers are
  source keys. This pair does not establish typical revision patterns or
  changes in canonical membership, actions or sealed facts.

## Future workflow, outside v0.3.0

Run [probe.R](probe.R) with an installed package. The same strategy bought
one share at 11 in the original and at 13 after a historical correction.
Final equity fell from 1,001 to 999. Adding one session brought it back to
1,001. One strategy source produced three snapshot and configuration hashes.
Reusing the old run ID on corrected data raised `ledgr_run_hash_mismatch`.
Repeating the original returned its unchanged result (R/config-hash.R:12-40,
R/run-registration.R:118-121). The probe uses complete synthetic snapshots.

A future comparison should resolve the latest eligible vintage once and pin
its verified identity. Preserve the old run and all data needed to read it.
First hold the recipe, history start, scoring interval and execution boundary
fixed. Report incompatible inputs and the first changed decision, fill or
mark. Then measure any extension separately. Today's public run normally
ends at the snapshot end (R/backtest.R:90-95,175-185). Reselecting a sweep
winner is a third question. Revised history alone cannot establish what a
researcher knew at the original date. Test this across several real updates
before choosing partitioning or retention rules.
