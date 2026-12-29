# Private adapter revalidation after Cuts 64, 69 and 70

Role: preparation plan, WS3/WS9, 2026-12-29. Nothing here is an
authoritative measurement. Private rows, paths and identifiers stay under
the private root; only the aggregates named below cross into this
repository.

## Answer

The adapter itself needs no change for any of the three cuts. What has to
be redone is mechanical: reinstall it against the joint candidate, rerun its
own checks, and rebuild every private store, because Cut 64 changes the
store format and a store sealed by an earlier build is refused. All of it
is daytime work on a shared machine: about 25 minutes of R time in total,
with one step that needs a short machine slot (the long-window build, about
5 GiB).

## What each cut does to the adapter

| Cut | Effect on the adapter | Evidence so far |
| --- | --- | --- |
| 69 (membership ties) | None. The vendor data has no two lists with the same effective and knowledge time that disagree | Long-window rebuild on the Cut 69 build (`40343f75`): sealed with no refusal; snapshot hash and all 29 content digests equal the store built before the rule. Private suite on that build: 323 tests, 1,451 expectations pass, none fail, the one known erroring test (no adapter code) |
| 70 (shared settings) | None expected. The adapter calls exported functions with a path or a handle, so ledgr opens and pins its own connections | Not yet run on a build with Cut 70. Step 2 below is the check |
| 64 (format, admissibility, member digest) | Every store is rebuilt. The adapter's code is unaffected: it writes no run table. Snapshot roots should not move, because Cut 64 changes run evidence, not snapshot rules | Step 4 compares the roots |

## Steps, in order

Build under test: the joint Cut 64 candidate with WS126's marker, installed
once into its own library with `SOURCE_COMMIT.txt`. Each step is one fresh R
process through the guard
([tools/guarded_run.R](tools/guarded_run.R)), temporary files on `E:`.

| # | Step | Passes when | Size, measured or estimated |
| --- | --- | --- | --- |
| 1 | Install `ledgr.universe` and `ledgr.sharadar` against the candidate into a fresh library | Both install | Under 1 min |
| 2 | The private package suite | Same counts as on the release build: no failure, and only the known SHR-T185 error | Measured on the Cut 69 build: 6.0 min, 0.4 GiB |
| 3 | The one-month operator from the real lake, read-only, disposable store | Sealed; lineage read back; verify-reopen returns the same hash; both runs `DONE`; a reopened run returns identical equity rows | About 2 min (estimate; ran in preparation, not clocked) |
| 4 | Long-window build, verify-reopen and content check (1998-01-02 to 2026-09-04) | `SEALED`, lake unchanged; the same hash from a fresh process; all content digests equal the v0.2.2 reference file; the snapshot hash equal to the Cut 69 store's (`16834a41...`), since no snapshot rule changed. A difference is a finding to explain before the store is registered, never a number to refresh | Measured: build 79 s and 5.1 GiB; verify 5 s and 1.0 GiB; content under 10 s. **Needs a slot** |
| 5 | The dense input for the Cut 43 cells ([tools/cut43_dense_input.R](tools/cut43_dense_input.R)) | Sealed root equal to the recorded `4fae688d...` | Seconds |
| 6 | Registry rows | One row per store schema and fixture for the Cut 43 protocol and for the verified-opening protocol, written by the worker beside each store, appended to the local registries | No R time |
| 7 | The base arms' stores | The Cut 43 base arm (`a4813f38`, schema 136) keeps its existing stores and rows. The verified-opening base arm (`be7c1d87`) needs its own stores, built by that build from the same declared inputs, with equal roots where the rule is the same | About 3 min for the real store (estimate from step 4), plus the tiny and 800,000-fact fixtures of the Cut 57 recipe |
| 8 | The other private campaign inputs: the five-year 1,000-instrument store, the 26-fold walk-forward input and H1's retained inputs | Each sealed and verified by the candidate; H1's inputs as its registration names them | Not sized. They are built by the campaign's measurement scripts, which do not exist yet (item 2b of the preparation list) |

Steps 1 to 6 take about 12 minutes of R time. Step 7 adds about 5. Step 8
is sized when its scripts exist.

## What is reported

Per step: the build commit, pass or the finding, seconds and process peak.
For step 4 also the row counts by table (5,481,906 bars, 1,166 instruments,
580 member lists, 290,811 member rows, 57,593 dividends). No vendor row, no
identifier, no path.

## What can invalidate this plan

- A snapshot root that moves at step 4 or 5. Cut 64 is not supposed to
  change snapshot identity; a moved root goes to the coordinator before any
  store is registered.
- A change to the adapter's public calls in ledgr after the joint candidate
  is cut. Then steps 2 and 3 are rerun on the new commit.
- The SHR-T185 decision. It stays with the maintainer; this plan treats that
  test's error as known and does not count it.
