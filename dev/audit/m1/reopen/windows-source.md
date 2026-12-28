# Windows split-source repeat · disposition requested

Role: record
Status: draft
Authority: Reproduction and proposed scope only. No repair or test change.

The [WS13 record](https://github.com/blechturm/ledgr/blob/07836003/dev/audit/ws13_prep/certification.md)
reports two failures on [4168ab82](https://github.com/blechturm/ledgr/actions/runs/52371991864).
Reproduced both locally on R 4.6.1 UCRT, Windows 11 build 26300,
DuckDB 2.0.1, installed ledgr 0.3.0 at 8237bf58 with debug enabled.
[Source comparison](../common.R) passed. The two test files, source
binding, registration and run-store sources match 4168ab82. The WS122
change concerns walk-forward publication. This does not establish which
path spelling GitHub supplied. It establishes a sufficient cause.

## Reproduction

Use an NTFS volume with distinct short aliases. From the package root
put the verified candidate first in R_LIBS. Set LEDGR_INTERNAL_DEBUG=1
before calling Rscript. Run [the controls](windows-source.R) in a fresh
process. They create disposable stores and deliberately mark one attempt
unfinished. Run [the two unchanged test cases](windows-cases.R) in two
fresh processes, setting TMPDIR, TEMP and TMP to the same existing long
directory without spaces and then its utils::shortPathName() alias.
Use a new long directory name such as M1-Windows-Split-Sources-4168ab82.
Check the printed tempdir() and reporter output. The cases run to the
end of both reports even on a failed expectation.

- Long parent spelling passed both. Short spelling reproduced
  [lifecycle line 164](../../../../tests/testthat/test-persistence-run-lifecycle.R#L164)
  and [reconstruction line 419](../../../../tests/testthat/test-state-reconstruction.R#L419).
  Both expected ledgr_snapshot_source_unavailable and got ledgr_run_hash_mismatch.
- The independent control uses a short literal leaf base.db. With a
  surviving parent, the long and short keys agreed while the file existed.
  After moving the file, the whole-path key differed. Resolving the parent
  alone and appending the literal leaf still produced the recorded locator.

| Live repeat control | Observed outcome | Stored status |
|---|---|---|
| Existing file, long or short parent | success | DONE |
| Explicit path conflicts with config | ledgr_invalid_config | DONE |
| Identical file at new locator or unrelated absent locator | ledgr_run_hash_mismatch | DONE |
| Missing original, short parent | ledgr_run_hash_mismatch | DONE |
| Missing original, long parent | ledgr_snapshot_source_unavailable | DONE |
| Other sealed root with same ID at original path | ledgr_run_snapshot_mismatch | DONE |
| Unfinished, missing original, short parent | ledgr_run_hash_mismatch | RUNNING |
| Same attempt, long parent | ledgr_snapshot_source_unavailable | FAILED |
| Restored original, short parent | success | DONE |

The complete DONE header stayed identical. Public open of the recorded
DONE result succeeded with the file absent and with a different root on
disk. This limited check of the stored binding is intentional
[for DONE](../../../../R/run-store.R#L1104). INCOMPLETE open instead proves
the calendar. The unchanged lifecycle test exercises that distinction.
The short-parent error also prevents a matching unfinished live attempt
from recording its source failure. This is more than message wording.

## Decision for the release lead and maintainer

Recommend a separate, unnumbered Windows binding correction before
freeze. Coordinate with WS123 on fixtures and verification. WS123
derives a calendar from an already proven source. The defect arises
earlier, in repeat admission, including DONE and RUNNING. Neither
calendar reconstruction nor WS122 handles this path.

[Declared paths](../../../../R/snapshot-source.R#L84) use whole-path
normalizePath(mustWork = FALSE). The short parent survives in the key
after disappearance. [Exact repeat comparison](../../../../R/run-registration.R#L129)
then precedes the unfinished-attempt guard and [read-only attachment](../../../../R/snapshot-source.R#L147).
Preserve [the existing rule](../../../../inst/design/contracts.md#contract-persistence-run-lifecycle).

For a missing external file only, evaluate a local comparison using a
provably resolved existing parent and the unchanged literal leaf. Require
agreement of both explicit and configured declarations with the exact
recorded locator before availability handling. Continue attaching only
the bound path and proving snapshot ID, root, kind and config. Do not
change global database keys, infer an absent short leaf, fold case,
redirect to a moved copy, or treat all missing paths as matches.
Fail closed on unresolved or conflicting bindings. Check exact conditions
and full state with both alias spellings, alternate locator, substituted
root, restored file, unsupported aliases, unresolvable parent and
read-only reconstruction. Repeat unchanged CI tests and Windows CI.
No schema change indicated. No change authorized here.
