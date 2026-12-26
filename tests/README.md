# ledgr tests

ledgr is the product; the tests are plain testthat. These rules come from the
accepted [plain-test-suite synthesis](../inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md),
Section 2. Code review checks them; no tool enforces them.

## Running the suite

In a fresh R session, from the package root:

```r
if (!nzchar(Sys.getenv("LEDGR_INTERNAL_DEBUG"))) {
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
}
testthat::test_local(".")
```

ledgr reads `LEDGR_INTERNAL_DEBUG` when it loads, so the variable must be set
before that; the lines above run the suite with the internal debug checks on,
as `R CMD check` does. To run with them off, set it to `"0"` first, in a
fresh session.

`R CMD check` runs the whole suite through `tests/testthat.R`. CI runs the
whole suite in every job; there are no profiles, lanes or file selections.

While editing an area, run its topic file or files with
`testthat::test_file()` or `devtools::test(filter = )`. Run the whole suite
before pushing. This is local iteration guidance only.

## Rules for a test file

- **One file per contract topic.** `test-<topic>.R`, named after its heading in
  [`contracts.md`](../inst/design/contracts.md). Plain `test_that()` blocks
  whose titles state the behaviour. No ticket or version in a file name, and
  no declarations, claims, IDs, profiles or other metadata.
- **A short header** names the `contracts.md#contract-...` rule groups the file
  covers and any independent reference it uses. A regression test carries a
  line on the defect it guards and its ticket, beside the test. A header
  establishes no coverage; only the tests do.
- **Readable together.** Setup and expectations sit next to each other. Use
  small inputs and expectations from independent arithmetic or frozen data;
  never compute an expectation with the code under test.
- **Run nothing outside `test_that()`.** Definitions only at file level: a run
  started there that fails aborts the file instead of failing a test, and the
  failure is then attributed to no test.
- **Helpers stay small.** A helper builds data, reads a fixture or manages a
  temporary resource. No reference engine, cache scheme, custom record format
  or general observer. Close connections, handles and workers on error too;
  write only to temporary locations; seed random inputs and restore state.
- **Compare values.** Numbers numerically, exactly where the contract requires
  it; justify any tolerance beside the assertion. Check names, types, order,
  empty shapes, typed missing values, UTC instants, and refusal classes with
  the message detail the contract requires. Do not compare `%.17g` text or
  `.rda` metadata.
- **Literal bytes only where contracted:** native parameter identity,
  durable native identity and snapshot identity
  (`contract-native-parameter-identity`, `contract-json-durable-bytes`,
  `contract-snapshot-identity-and-verification`). No incidental serialization
  or closure-source hashes; check identity sensitivity through results.
- **No reading product source.** Do not parse source, inspect function bodies,
  probe statements, take namespace censuses or rewrite functions to establish
  correctness. Calling internal producers directly is fine: test planner, lot
  and carrier properties there, and integration through run and sweep output.
  A promise only about where a statement sits is not tested; no general fold
  observer is added.
- **Mocks** may provoke a failure at an existing dependency boundary; they
  never supply the result being asserted. A missing boundary is reported to
  the maintainer, not built in a test.
- **Text pins** only where a contract requires them (for example
  `contract-documentation-terminal-disclosure`).
- **Skips.** `skip_if_not_installed()` for optional packages. `skip_on_cran()`
  only for a workload that is genuinely unsuitable there, with the reason
  beside it; using workers alone does not justify hiding core behaviour. No
  coverage-instrumentation or blanket platform skips. Skips are reported, and
  optional cases run in the CI jobs that have the optional packages.
- **No thresholds.** No test-time, size or coverage limits, confirmation
  clocks, completeness checkers or tests of the test suite. Times are
  recorded; the CRAN check time is checked before a CRAN submission. Existing
  product performance obligations are separate and stay.
- **A test that finds a product defect** keeps its contracted expectation. It
  is reported to the maintainer with the smallest reproducer. The author
  must not skip or weaken it to turn the suite green. Only an explicit
  maintainer disposition of that case permits a temporary skip naming the
  defect and receiving cut; record the owner and remaining gap in the ticket.

## Fixtures

Frozen reference values live under `testthat/fixtures/<topic>/`, each folder
with a `PROVENANCE.md`: the pin commit, exact inputs and seeds, projection,
digests and accepted differences, and the extraction command. Fixture values
are never regenerated from the current code. The extractor
(`dev/pin_reference/extract-pin-reference.R`) runs on demand and writes to a
temporary directory; a fixture update is a reviewed value diff with its
authority. Readers parse columns explicitly and distinguish a missing value
from a literal `"NA"` identifier.

## Elsewhere

- `tools/debug-comparison.R` runs the same workload with debug checks off and
  on in two fresh processes and fails on any difference in outputs or
  refusals. CI runs it on Linux and Windows. A topic that adds a run against a
  pin fixture adds that run to the comparison's workloads.
- `tools/check-coverage.R` reports coverage and the least covered files. The
  target is at least 80 %, reported on every coverage run; a drop below it or a
  large drop in one change is raised in review and does not fail the build.
- Cut 30 was the only full fault campaign. Afterwards, a reviewer who doubts a
  test plants a targeted fault in a scratch copy, as the Cut 30 cross-reviews
  did.
- `dev/fold_phase_check/` holds the fold stage-ownership check, run on demand
  at close reviews.
