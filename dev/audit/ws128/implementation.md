# Cut 66 implementation

Base commit `6ee0b7b0`. Windows R 4.6.1, UTF-8 locale, installed libraries, and debug enabled before loading ledgr. Identity impact is zero.

## Changes

- **LDG-3452** — `R/history-frame.R:1429` checks exact column names and types before comparing the axis and keys. The read establishes the structure, and ordinary transformations can invalidate it. The shared vectorized check verifies the structure for the public history helpers and `print()`. At `R/history-frame.R:1837`, a valid frame identifies the header as originating-read metadata. An invalid frame prints up to ten rows and one note. Help at `R/history-frame.R:952` explains when reordering, added columns, cell edits and same-shape mixtures retain that header.
- **LDG-3453** — `R/display-text.R:238` orders the already-projected settings by variation on the preview rows after the formatter's width-dependent cell clip. Both groups keep projection order. The existing column fit and issue disclosures apply. The two calls are at `R/sweep.R:1037` and `R/sweep-review.R:133`.
- Amended `contract-context-pulse-data` and `contract-promotion-candidate-evidence` at `inst/design/contracts.md:3279` and `inst/design/contracts.md:1061`. The two NEWS lines are at `NEWS.md:26` and `NEWS.md:45`.

## Installed witnesses

| Witness | Base | Candidate |
| --- | --- | --- |
| `test-context-pulse-data.R:460` — `select()`, `mutate()` and metadata-retaining stale frames, both layouts | Red on print, green on strict helper refusals | Green |
| `test-context-pulse-data.R:486` — intact wide and long, reordered long, appended long | Green on rich print and helper results, red on the missing originating-read label | Green |
| `test-context-pulse-data.R:506` — long partial name, renamed value, nonnumeric value, changed source and factor source | Red on all ten info and matrix assertions | Green |
| `test-candidate-evidence.R:633` — economic settings at 80 and 120, both printers | Red on all four ordering assertions. Width, identity, ranking, values and repeat prints passed | Green |
| `test-selection-status-and-eligibility.R:322` — stable projection orders, tied ranks, visible missingness, clipped ties, one row and below-preview controls, typed settings and disclosures | Red on six preference assertions. Preservation controls passed | Green |
| `test-selection-status-and-eligibility.R:188` — existing crowded display budget | Green with the original order | Green with quantity first and the same budget assertions |

Candidate topic totals were 258 history, 408 candidate and 219 selection assertions, with zero failures, errors, warnings or skips. [Topic results](evidence/topics.tsv). The authority prototype and challenge replay both exited 0 on the installed base. [Prototype](evidence/replay-prototype.csv), [challenge history](evidence/replay-history.csv), [challenge display](evidence/replay-display.csv).

## Planted faults

Set `LEDGR_WS128_FAULT` to the name below and `LEDGR_WS128_FAULT_DIR` to a scratch directory. Run `Rscript --vanilla dev/audit/ws128/evidence/topics.R "$CandidateLibrary" <topic> ...`. Each process loads one edited binding from a scratch source copy, removes the copy and exits with the unmodified installation on disk. [Fault results](evidence/faults.tsv).

| Fault | Topic arguments | Result |
| --- | --- | --- |
| `presence` — presence-only print check | `context-pulse-data` | Exit 1, four stale-frame failures across both layouts |
| `exact_name` — partial-match timestamp lookup | `context-pulse-data` | Exit 1, two partial-name helper failures |
| `value` — bypass numeric value validation | `context-pulse-data` | Exit 1, four renamed or nonnumeric value failures |
| `source_type` — bypass source type validation | `context-pulse-data` | Exit 1, two factor-source helper failures |
| `source_agreement` — bypass source agreement | `context-pulse-data` | Exit 1, two changed-source helper failures |
| `declaration` — use projection order for preference | `candidate-evidence selection-status-and-eligibility` | Exit 1, four economic-grid failures covering both printers and both widths, plus nine selection-topic failures |

## Cost

Median elapsed milliseconds per call over seven warm batches, with setup excluded and print output captured. Real history reads from 250 instruments × 2,000 sessions. The sweep print fixture repeats genuinely executed rows to 5,000 candidates and times a review with 50 top rows. [Measurements and ranges](evidence/cost.csv).

| Operation | Base ms | Candidate ms |
| --- | ---: | ---: |
| Wide check | <0.1 | 0.1 |
| Wide print | 12.5 | 12.5 |
| Long check, 500,000 rows | 11 | 11 |
| Long print, 500,000 rows | 1 | 14 |
| Sweep print, 5,000 rows | 77 | 78 |
| Review print, 50 top rows | 68 | 69 |

The long print pays about 13 ms to verify the whole frame at that size. The measured interactive cost supports retaining the full check.

## Commands and coordination

From the package root, use `LEDGR_INTERNAL_DEBUG=1` and point `TMPDIR`, `TEMP` and `TMP` at scratch. Install each build once with `R CMD INSTALL --preclean --clean --library=<library> .`. Run `Rscript --vanilla dev/audit/ws128/evidence/topics.R <library>` for all three topic files. Regenerate help in its own process with `Rscript --vanilla dev/audit/ws128/evidence/rd.R`. Use `Rscript --vanilla dev/audit/ws128/evidence/cost.R <library> <base-or-candidate>` for each cost arm. Replay with `python dev/audit/ws128/evidence/replay.py <authority-repo> <base-library> <scratch> <Rscript>`.

WS124 shares the two sweep files, `inst/design/contracts.md`, `man/ledgr_sweep_review.Rd` and the two display topics. A scratch three-way `git merge-file -p` against `6ee0b7b0` and `61ce108a` merged all six without conflicts. New display cases are separate blocks and use terminal evidence from executed sweeps. The three existing budget expectations updated at `test-selection-status-and-eligibility.R:188` lie outside the WS124 hunks.

Files touched include the four R files above, `inst/design/contracts.md`, `NEWS.md`, the three topic files under `tests/testthat/`, and `man/ledgr_history_frame.Rd`, `man/ledgr_history_info.Rd`, `man/ledgr_sweep.Rd` and `man/ledgr_sweep_review.Rd`. The report, scripts and outputs live under `dev/audit/ws128/`. Unrelated roxygen 8.1.1 output was discarded.

Package-wide qualification stays with the release lead per the work order. The independent Type 1 close and the integrated revalidation in the cut remain pending.

## Close-review patches

1. `vignettes/causal-history.md:96` now shows `ledgr_history (originating read)`. The committed-render text search found this header and one sweep print at `vignettes/sweeps.md:380`. All three settings vary on its preview rows, so its order still matches the candidate.
2. `tests/testthat/test-selection-status-and-eligibility.R:369` captures the value returned by `print(quiet_view)` so the identity assertions exercise the print method.
3. `tests/testthat/test-context-pulse-data.R:506` names the broader history adapter test. The cases at `tests/testthat/test-context-pulse-data.R:518-522` require both adapters to refuse a wide frame with a character `AAA` column or numeric `ts_utc`.
4. `NEWS.md:129-130`, `R/display-text.R:235-236`, and `R/sweep.R:1033-1035` describe the varying-settings-first preview order.
5. `tests/testthat/test-selection-status-and-eligibility.R:322` records the LDG-3453 defect beside the regression test.

The candidate was reinstalled with `R CMD INSTALL --preclean` on Windows R 4.6.1. The install completed with startup locale warnings. The three topic files ran from the installed library with `LEDGR_INTERNAL_DEBUG=1` and `TMPDIR`, `TEMP`, and `TMP` set to scratch. The runner exited 0 with these assertion counts.

| Topic | Passed | Failed | Errors | Warnings | Skips |
| --- | ---: | ---: | ---: | ---: | ---: |
| `test-context-pulse-data.R` | 262 | 0 | 0 | 0 | 0 |
| `test-candidate-evidence.R` | 408 | 0 | 0 | 0 | 0 |
| `test-selection-status-and-eligibility.R` | 219 | 0 | 0 | 0 | 0 |

Removing the wide numeric-column check at `R/history-frame.R:1457` in a scratch source copy made the history topic fail (260 passed, 2 failed, exit 1). Both `ledgr_history_info()` and `ledgr_history_matrix()` accepted the character `AAA` column at `tests/testthat/test-context-pulse-data.R:523-524`. The scratch copy was removed and the replacement binding ended with the fault process. A fresh process against the original installation returned 262 passed, zero failures, and exit 0.
