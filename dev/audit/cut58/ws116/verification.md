# Recorded feature preparation

- The [current format topic](../../../../tests/testthat/test-persistence-current-format.R)
  exercises all five statuses with no declarations and with complete, absent,
  partial and contradictory evidence, including CREATED with committed rows.
- The [native run parameter topic](../../../../tests/testthat/test-native-run-parameters.R)
  reads concrete definitions on both clocks and from a promoted candidate and
  walk-forward test. It checks refusal after changing the indicator binding
  and after removing its owner.
- The [run discovery topic](../../../../tests/testthat/test-persistence-run-discovery.R)
  checks the navigation hint. The reader traverses the bound config and
  parameter owners once, joins by definition ID and publishes one tibble. Its
  per-definition operations traverse recorded definitions, independent of bars,
  history facts, events and candidates.
- [The verified-copy probe](preparation-copy.R) exercised all three answers in
  a fresh process with no TTR installed. [Recorded output](preparation-copy.txt).

`SUITE files=4 tests=779 failed=0 errors=0 skipped=0 warnings=0`

Source build and installed-package checks passed for code, namespace, help,
examples and vignette R code. The package check recorded two warnings about
absent `inst/doc` outputs because the source build omitted vignette rendering.
The test suite uses the Cut 58 wrapper.

The first full wrapper run showed failures in fresh processes without
installed ledgr and in tests expecting native UTF-8. The rerun used the
checked candidate in the track library and the Windows locale
`English_United States.utf8`. The same wrapper passed all four affected
topics under that setup.

`SUITE files=4 tests=1125 failed=0 errors=0 skipped=0 warnings=0`

Full debug-on wrapper run with the repaired track environment

`SUITE files=86 tests=15494 failed=0 errors=0 skipped=1 warnings=0`

Log: `E:/ledgr-tmp/c58/t2/logs/suite-20261227-162138.log`.
The development load skips the installed-parent sweep regression.
