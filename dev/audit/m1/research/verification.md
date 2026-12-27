# Cut 59 · research evidence verification

Windows 11 x64, R 4.6.1, ledgr 0.3.0, DuckDB 2.0.1, testthat 3.3.2.
Use independent libraries for git archives of d22beb29 and 6ddde56c,
with the target first in R_LIBS. Set LEDGR_INTERNAL_DEBUG before each
fresh R process, 0 for production or 1 for debug. The baseline and
candidate were installed via R CMD INSTALL --no-multiarch. Verified
the installed R functions and formals against source with the original
[audit helper](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/common.R).
The native sources and package metadata are unchanged.

## Before and after

1. From audit/m1-v0.3.0 at 00c8afd0 run
   `Rscript --vanilla dev/audit/m1/research.R --require-refusal`.
   Use the **research branch** root for the remaining commands.
2. Run `Rscript --vanilla dev/audit/m1/research/probe.R` against each
   installation. [Original identities](acceptance.md) were pinned at
   9377d8b3. Probe revision 3821755d additionally holds labels fixed on
   the negative-return panel. The valid inputs and product are unchanged.
   Use [conditions.R](conditions.R) against the repaired installation to
   verify primary and general refusal classes on additional malformed inputs.
3. For the two topic files run testthat::test_dir on tests/testthat with
   package = "ledgr", load_package = "installed" and
   filter = "^(return-panels-and-retained-evidence|business-objectives)$".
   Run the debug suite without a filter. Run
   `Rscript --vanilla tools/debug-comparison.R --lib=<candidate library>`.

**LDG-3440 confirmed and repaired.** All five diagnostics accepted the
swapped ID field on d22beb29. PBO and effective trials repeated the
contradiction. No wrong numeric reassignment was demonstrated. The new
explicit-selection expectation failed against that installation. The
return-panel topic passed on 033cc46a, then both topics passed together
on 6ddde56c. Both audit probes show refusal before subsetting. Correct
reversed and singleton controls preserve the selected identities and
statistics. The validator compares the unnamed ordered fields at entry.
No change to matrix, label, population or hash rules.

**LDG-3441 confirmed and repaired.** On d22beb29 a later hash alone
passed both construction and filtering. The two later-hash and two
missing-source expectations failed as intended. A splice made heavy
ineligible on DSR (0.9401962 to 0.05616789 at 0.5) and MinTRL
(8.662864 to Inf at 10). At 6ddde56c all four threshold paths reject
the splice, contradictory later source, missing, blank, numeric and empty
cases at construction. An intact foreign diagnostic still constructs and
then fails at the independent sweep boundary. Selection and promotion
refusals remain covered by test-business-objectives.R.

Both archived probes agreed across debug modes after the repair. The
original refusal witness passed. The valid panel hash and all 12
source, criterion and objective hashes match the pinned values in order.
Live and reopened sweeps matched on eligibility and observed values for
all four paths. The equal-label control still reverses eligibility when
*all* row hashes are replaced. That distinct case goes to the accepted
[direct-source RFC](https://github.com/blechturm/ledgr/blob/32b7fe38/inst/design/rfc/rfc_diagnostic_panel_source_v0_3_0_synthesis.md).
No diagnostic record, promotion identity, API, store or economic change.
Debug comparison matched 12 workloads and 63 outputs.

## Cost and scope

The entry points consume already materialized public research objects.
Neither is a store reader, fold or finalization step. The two checks
are linear in candidate count. The row check replaces unique extraction
and checks one scalar for blankness after establishing a nonempty vector
without missing entries. No candidate loop, recalculation of statistics,
new hash, I/O or extra matrix pass. No affected timing measurement found
in the M1 lifecycle or publication evidence. Those fixtures do not call
either entry. No integrated WS3/WS9 trigger, H110 benchmark or performance
claim. Repeat the correctness controls on the integrated Cut 58 build,
especially after candidate label and saved-sweep schema changes.

## Qualification

2026-12-27, Windows 11 build 26300, x86_64-w64-mingw32, R 4.6.1 UCRT,
UTF-8, ledgr 0.3.0, DBI 1.3.0, DuckDB 2.0.1, tibble 3.3.1, rlang 1.3.0,
testthat 3.3.2. Candidate 6ddde56c, registered at a85e3d1f from
d22beb29. Used temporary source, installation, build and check paths.
No generated databases or check products retained.

* Installed testthat suite with debug enabled before package load, 85
  topic files, exit 0. Both touched topics also passed with debug off.
* R CMD build with vignettes succeeded. R CMD check --no-manual
  --no-build-vignettes on ledgr_0.3.0.tar.gz returned Status OK.
  Tests reported 15,352 passes, zero failures, warnings or skips.
  Examples and vignette code passed. Rebuilding vignette outputs in check
  and manual generation were excluded by the standard flags.
* Only test comments changed after this candidate in package inputs.
  The two required regression annotations at 5315adb7 have identical
  parsed test expressions to 6ddde56c. No production difference.
  Conditions and revised equal-label probe passed on that installation.
* No independent release certification, Linux run, Cut 58 integration,
  timing gate waiver or H110 investigation claimed.
