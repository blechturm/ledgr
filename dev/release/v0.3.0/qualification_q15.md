# Combined qualification q15 (2027-01-01): the release candidate

Role: record, release lead. Result: **passed**, with the Linux check on its
second start.

**Candidate.** `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` on
`integration/v0.3.0`: the lint cleanup (Cut 75) and the measured dependency
floors (Cut 73) on top of the accepted product of q13.

**Archive.** `ledgr_0.3.0.tar.gz`, built with vignettes, SHA-256
`21db2f952e45269b3dca11a6fbb85d84e4ba4b5869dd48dba037cca92c0156c7`.

| Step | Ended | Result |
| --- | --- | --- |
| `R CMD build` with vignettes | 02:51 | exit 0 |
| Install into a fresh library | 02:51 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 02:54 | DEBUG_COMPARISON_IDENTICAL: 12 workloads, 63 compared outputs |
| README example against the installed package | 02:54 | passed |
| Lint, blocking mode | 03:03 | 264 files, 0 findings |
| Windows `R CMD check --no-manual --no-build-vignettes`, R 4.6.1, debug on | 03:42 | **Status: OK**, no warnings or notes (39.4 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same archive, debug on | 03:03 | first start: **ERROR** after 5 s, see below |
| The same, second start | 04:53 | **Status: OK**, no warnings or notes (34.7 min) |
| Whole suite from source, debug on, Windows, candidate installed | 04:17 | exit 0, no failures (35.0 min) |

- **The first Linux start checked nothing.** It stopped at "checking package
  dependencies": that machine's libraries offered `cpp11` 0.5.4 and the
  candidate requires 0.5.5. The second start used the same archive, options and
  library, plus a separate folder holding only `cpp11` 0.5.5. No package file
  and no existing library changed. Both logs are kept.
- **The driver ended with exit 0 although that step had failed.** The step list
  in its log is the evidence, not its exit status.
- **One skip in the source run,** by design: the installed-parent regression of
  parallel sweeps runs only inside a package check.
- The checkout was clean before and after.

**Repeated audit scripts** on the installed candidate, as functional evidence
for the owed revalidations of Cuts 63, 65 and 68:

- The WS11b task scripts: all exit 0. Against the trial on `a919d16d1` only
  timestamps and random sweep ids differ.
- M1's 11 witness scripts, each with debug on and off: 22 of 22 exit 0.
- Not yet done: the line-by-line map from what those cuts owe to these scripts
  and the existing tests, and the regenerated WS11b export inventory.

**Note from the lint review.** A candidate extracted from a walk-forward
session saved by an older build reports the new feature engine version in its
derived reproduction key. The saved session and its selected keys do not change.

Checks ran partly side by side. Nothing here is timing evidence. Logs are under
`E:/ledgr-tmp/q15`, outside the repository.

**What this qualifies.** The integrated product at `ebc9cb24a` with current
dependencies. The minimum-version checks on the same archive passed afterwards
([record](qualification_q15_floors.md)). Neither record certifies the release or authorizes a
campaign night.
