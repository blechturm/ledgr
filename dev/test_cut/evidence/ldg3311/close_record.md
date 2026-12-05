# Cut 30 close record (LDG-3311)

The old suite is the tag `pre-test-rebuild` (aeedb37a, the Cut 29 close); the new
suite is `cut30-rebuild` at the WS56 close (2d621b40 plus the close-review fixes).
Times and coverage are records, not thresholds.

## Size

Counted from git blobs (blob bytes before checkout line-ending expansion,
physical lines of R files), `pre-test-rebuild` against 2d621b40, by the WS56
close review (ws56_close_review_round1.md, finding 2):

| | Old | New |
|---|---:|---:|
| Top-level topic test files | 84 | 77 |
| Top-level helper files | 22 | 2 |
| R files under `tests/` (recursive) | 109 | 80 |
| R test lines including helpers and entry points | 60,717 | 17,815 |
| Fixture files | 213 | 86 |
| Fixture bytes (blob bytes, provenance notes and R fixtures included) | 1,157,576 | 613,577 |
| Executed expectations, whole suite, debug off | 20,544 | 7,965 |

The old expectation count is Cut 29's final close record
(dev/test_cut/evidence/ldg3299/README.md, Budgets; 20,544 expectations).
The WS52 close review, finding 2, corrected the earlier recorded 20,545
to 20,544 using the final debug-off censuses at d9dab692. The new count
is the per-test timing run of 2026-12-05
(dev/test_cut/evidence/ldg3311/timing/summary.txt) and the WS56 close
review's run at 2d621b40 (613 tests, 7,965 expectations, 4 disposition skips).

Beyond the test files, the old suite had 12,549 lines of claims registry,
heavy-protocol, gate and index files, an 875-line control plane and 2,940 lines
of suite tools (dev/old-tests/tools); the new suite has tests/README.md, the
standard tests/testthat.R and two tools (tools/debug-comparison.R,
tools/check-coverage.R; 227 lines). All of the old is deleted.

## Time

Whole suite, quiet Windows host, R 4.6.1, installed frozen product
(dev/test_cut/evidence/ldg3311/timing/): debug off 901 s wall, debug on 915 s.
Median test 1.03 s; the slowest 20 tests take 20.8 % of the time. Hosted CI job times are being recorded separately under LDG-3311.

## Coverage

tools/check-coverage.R, local cov-fix run of 2026-12-04, recorded by
df7934b0 (the suite before the campaign-miss tests): 82.70 % total.
Source: C:/Users/maxth/ledgr-wt/cut30-ldg3306/coverage.html and the
LDG-3311 coverage-tool-fix evidence. The 15 least covered files:

| File | Coverage |
|---|---:|
| src/spot_fifo.cpp | 0.0 % (compiled code is not instrumented) |
| R/demo-strategies.R | 0.0 % (restored uninstrumented for the preflight test) |
| R/collapse-determinism.R | 0.0 % |
| R/ledgr-package.R | 0.0 % |
| R/compiled-spot-fifo.R | 26.5 % |
| R/feature-parameters.R | 51.8 % |
| R/fold-reconstruction.R | 57.6 % |
| R/indicator-bundle.R | 58.8 % |
| R/pulse-context.R | 59.1 % |
| R/sweep-filter.R | 60.6 % |
| R/sweep-persistence.R | 61.9 % |
| R/fold-carrier.R | 65.7 % |
| R/strategy-fn.R | 66.7 % |
| R/sweep-persistence-schema.R | 70.3 % |
| R/param-grid.R | 70.5 % |

Final hosted coverage is being recorded separately with LDG-3311's
full-tier CI results; this record reports the local coverage run above.
