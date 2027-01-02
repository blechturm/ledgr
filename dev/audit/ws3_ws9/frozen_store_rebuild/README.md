# Rebuild of the sealed long-window store on the frozen product, 2027-01-02

Role: evidence record, aggregates only. No window dates, content digests, snapshot
identities, private paths or vendor rows are in this folder.

## Result

One run, every check passed. The store is a new folder named for the frozen commit; nothing
was replaced or overwritten. The canonical vendor lake is opened read-only and was unchanged.

| Check | Result |
| --- | --- |
| Build and seal | `SEALED`, hash rule 6, store schema 137, lake unchanged, 5,481,906 bars, 1,166 instruments, four fact families, no off-session bar |
| Cost of the build | 67.1 s; process peak 5,229 MiB; store 595.8 MiB |
| Verify-reopen in a fresh process | Same hash; 4.6 s; process peak 1,200 MiB |
| Lineage read back | Membership sealed (580 sets, 290,811 member rows); sessions sealed (10,473 rows, 7,213 open) |
| Content against the v0.2.2 reference file | `CONTENT_EQUAL`, 25 of 25 keys; the four identifier-derived values differ, reported and not judged, as in every v0.3.0 build |
| Content against the store built by `ebc9cb24a` | `CONTENT_EQUAL`, 25 of 25 keys; the four identifier-derived values equal |
| Snapshot root against both stores built by `ebc9cb24a` | Equal (twice); universe equal; snapshot id differs, as for every fresh build |

Aggregates: [build.csv](build.csv) (without its two window rows), [verify.csv](verify.csv),
[checks.txt](checks.txt).

## Build under test

- ledgr 0.3.0 installed from a `git archive` of
  `e913cfc86ab01cc5eb8657063c5357e93229a2c4` (the frozen product, release update 144) into a
  new library; that library's `SOURCE_COMMIT.txt` holds the commit and the driver checks it
  before the build.
- `ledgr.universe` and `ledgr.sharadar` 0.0.0.9000 from the private port branch at `638bb49`,
  installed against that ledgr into a second new library.
- Windows, R 4.6.1, debug off, shared mode (no exclusive window; timings are descriptive).

## Commands

`<root>` is the guarded private data root, `<research>` the private adapter checkout,
`<window>` the two dates of the long window (read by the driver from the earlier build's
record, not typed).

```
Rscript --vanilla install_from_archive.R <ledgr repository> e913cfc86ab01cc5eb8657063c5357e93229a2c4 <ledgr library> <work folder>
Rscript --vanilla install_adapter.R <ledgr library> <research>/packages <adapter library>
SHARADAR_DATA_ROOT=<root> TMPDIR=<root>/tmp Rscript <research>/experiments/ledgr-v0.3.0-long-window/run.R \
  <ledgr library> <adapter library> <new store folder below the root> <result folder> <window> sharadar-e913cfc8-long
Rscript --vanilla <research>/experiments/ledgr-v0.3.0-long-window/check.R reference_v022_long_content.csv <result folder>/content_sharadar-e913cfc8-long.csv
Rscript --vanilla <research>/experiments/ledgr-v0.3.0-long-window/check.R <ebc9cb24 content file> <result folder>/content_sharadar-e913cfc8-long.csv
Rscript --vanilla state_compare.R <ebc9cb24 store>/build-state.json <new store folder>/build-state.json
```

`run.R` runs three fresh processes: build and seal, verify-reopen with the lineage reads, and
the content digests. It refuses an existing work folder. Build started 14:18:33 and the three
stages ended 14:19:50.

## Standing of the earlier stores

The stores built by `ebc9cb24a` (same `R/`, `src/`, `NAMESPACE` and `DESCRIPTION` objects as
the frozen commit) stay as the comparison. The store of this record names the frozen commit.
