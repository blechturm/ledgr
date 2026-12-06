PASS

Type 1 re-review 1, LDG-3305, 8342059c..4fcd40e4. Accept the reviewed fixes as-is. No surviving counterexample or new issue found within the requested scope. The worktree and frozen installed product were left unchanged.

Round 1's exact probes A-D were rerun on a temporary copy of tests/, in a fresh process for each probe and debug mode, using only cut30-shared/lib. Each now fails the intended test in both modes:

| Probe | Failure in the fixed tests | Debug 0 / 1 |
| --- | --- | --- |
| A: discard supplied corporate-action policies | test-config-policies.R:131 rejects the reopened run's default-only block instead of the supplied ordered map; hash sensitivity also fails | 1 failing test / 1 |
| B: delay missing-clock and missing-entitlement schedules one pulse | test-snapshot-point-in-time-facts.R:297 and :324 reject successful completion through the due pulse | 2 failing tests / 2 |
| C: insert a JSON space when trading-status rows exist | test-snapshot-identity-and-verification.R:204 and :236 reject both changed all-family roots | 1 failing test / 1 |
| D: replace saved extra values with "lost" | test-snapshot-bar-validation.R:372 rejects the numeric value, "0001" and literal "NA" | 1 failing test / 1 |

B also produces secondary errors when later assertions inspect the absent condition; the refusal-class expectations fail first.

Accept as-is: persisted policy values and default identity checked through real runs; successful preceding windows and refusals at the due pulse, including the carried-chain windows; the two all-family roots and 10,001-lifetime-fact root, asserted as literal SHA-256 strings rather than calculated expectations; decoded saved-row values; and the DBI hash-read failure checking FAILED, missing root/time, recorded error and no verification entry. The public New York fall-back ingest regression passes; DONE reopening is explicitly routed to LDG-3308.

Cleanup was also exercised on error. In scratch test expressions I inserted a sentinel error immediately after the snapshot-close on.exit registration, captured connections from the real acquisition functions, and checked DBI::dbIsValid() after unwinding. All 11 cases per debug mode closed every captured connection: the three new conformance handles, tamper and marker iteration scopes, serialized-object setup, three opening handles, dense entitlement setup and quarantine setup.

The complete nine-file diff contains the stated fixes, evidence updates, setup economies requested in round 1 and small formatting changes. No product, fixture or unrelated file changed. The unmodified eight-file bundle passes 70 tests / 963 expectations in each debug mode, with no skips; the updated evidence counts agree.

Elapsed seconds per file, summed from testthat results. Runs overlapped; these are observations, not gates.

| File (test- and .R omitted) | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| config-policies | 19.01 | 19.16 |
| json-feature-map-objects | 2.06 | 2.10 |
| json-session-local-keys | 0.38 | 0.37 |
| snapshot-bar-validation | 15.91 | 15.93 |
| snapshot-identity-and-verification | 26.82 | 26.79 |
| snapshot-off-session-bars | 3.88 | 3.92 |
| snapshot-open-and-trust | 3.79 | 3.99 |
| snapshot-point-in-time-facts | 38.30 | 38.08 |

Checked:

- Review brief, tests/README.md, relevant contracts and revised ticket evidence.
- Entire fix diff, literal expectations, refusal windows and routing.
- Eight topic files and exact probes A-D, debug 0 and 1, against the frozen library.
- Cleanup under injected errors, diff whitespace and unchanged worktree status.
