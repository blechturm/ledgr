# Static API scan at origin/release/v0.3.0 (4168ab82)
Scanned 51 scripts; 184 exports, 2189 functions defined in R/.

## Calls not exported at the release
| script | line | symbol | status |
| --- | --- | --- | --- |
| dev/bench/v0_2_2_long_window_regression/helpers.R | 307 | ledgr_select_top_n | missing |
| dev/bench/v0_2_2_long_window_regression/terminal_release.R | 140 | ledgr_valuation_summary | missing |
| dev/bench/v0_2_2_long_window_regression/terminal_release.R | 141 | ledgr_corporate_action_summary | missing |

## Internal calls (defined in R/, not public)
| script | symbol | status | lines |
| --- | --- | --- | --- |
| dev/bench/v0_2_2_long_window_regression/terminal_release.R | ledgr:::ledgr_result_assumption_warning | internal | 150 |
| dev/bench/v0_2_2_long_window_regression/terminal_release.R | ledgr:::ledgr_snapshot_connection | internal | 172 |
| dev/bench/v0_2_2_long_window_regression/terminal_release.R | ledgr:::ledgr_diagnostic_decode | internal | 174 |
| tools/debug-comparison.R | ledgr:::ledgr_lot_fill | internal | 54 |
| tools/debug-comparison.R | ledgr:::ledgr_lot_book | internal | 54 |

## Script targets that do not exist at the release
| script | line | target |
| --- | --- | --- |
| dev/bench/v0_2_3_install_floor/run_floor_checks.R | 45 | tools/run-test-profile.R |
| dev/bench/v0_2_3_install_floor/run_floor_checks.R | 47 | tools/run-test-profile.R |

## Scripts scanned
- dev/bench/v0_2_2_long_window_regression/build_fixture.R
- dev/bench/v0_2_2_long_window_regression/check_record.R
- dev/bench/v0_2_2_long_window_regression/check_terminal_record.R
- dev/bench/v0_2_2_long_window_regression/helpers.R
- dev/bench/v0_2_2_long_window_regression/run_case.R
- dev/bench/v0_2_2_long_window_regression/run_release.R
- dev/bench/v0_2_2_long_window_regression/run_suite.R
- dev/bench/v0_2_2_long_window_regression/summarize_record.R
- dev/bench/v0_2_2_long_window_regression/terminal_build.R
- dev/bench/v0_2_2_long_window_regression/terminal_release.R
- dev/bench/v0_2_3_install_floor/build_library.R
- dev/bench/v0_2_3_install_floor/find_snapshot.R
- dev/bench/v0_2_3_install_floor/gut_verify.R
- dev/bench/v0_2_3_install_floor/run_floor_checks.R
- dev/bench/v0_2_3_install_floor/verify.R
- tools/check-coverage.R
- tools/check-readme-example.R
- tools/debug-comparison.R
- tools/governance-report.R
- tools/render-maintainer-manual.R
- tools/render-vignettes-gfm.R
- tools/run-advisory-lint.R
- dev/build-site.R
- dev/fold_phase_check/check-fold-phase-contract.R
- dev/pin_reference/extract-pin-reference.R
- dev/pin_reference/guard_check.R
- dev/pin_reference/pin-reference/accounting.R
- dev/pin_reference/pin-reference/availability-facts.R
- dev/pin_reference/pin-reference/availability.R
- dev/pin_reference/pin-reference/context-helpers.R
- dev/pin_reference/pin-reference/context.R
- dev/pin_reference/pin-reference/corporate-actions.R
- dev/pin_reference/pin-reference/features.R
- dev/pin_reference/pin-reference/finalisation.R
- dev/pin_reference/pin-reference/fold-accounting-replay.R
- dev/pin_reference/pin-reference/fold-accounting.R
- dev/pin_reference/pin-reference/fold-carrier.R
- dev/pin_reference/pin-reference/fold-entry.R
- dev/pin_reference/pin-reference/fold-execution-timing.R
- dev/pin_reference/pin-reference/fold-publication.R
- dev/pin_reference/pin-reference/fold-pulse-seeds.R
- dev/pin_reference/pin-reference/fold-sweeps-and-walk-forward.R
- dev/pin_reference/pin-reference/preparation-identities.R
- dev/pin_reference/pin-reference/preparation.R
- dev/pin_reference/pin-reference/result-validation-diagnostics.R
- dev/pin_reference/pin-reference/risk.R
- dev/pin_reference/pin-reference/snapshot-evidence.R
- dev/pin_reference/pin-reference/snapshot-validation.R
- dev/pin_reference/pin-reference/strategy-outputs.R
- dev/pin_reference/pin-reference/strategy-surface.R
- dev/pin_reference/pin-reference/sweep-boundaries.R
