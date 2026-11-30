# Bundle D: availability

Partial rebuild for WS52 / LDG-3297. Six semantic replacements are proposed;
48 original rows remain explicitly retained. This is not a retirement or
ticket-close recommendation. Product source and every old test are unchanged.

Deliverables: `tests/testthat/test-fold-availability.R` (10 blocks, 10 new
claims LCL-0750 to 0752 and LCL-0754 to 0760, corresponding LTB IDs);
`tests/claims.yml`; the appended bundle D section of
`helper-shared-fixtures.R` (one named fixture and one cached, self-contained
reference scenario); `tools/pin-reference/availability.R`; 44 frozen CSVs
and `fixtures/availability/PROVENANCE.md`; `mapping/availability.csv` and
`preview/availability.csv` beside this report. The claims index was generated
successfully; the integrator regenerates it after merging.

Physical lines: topic 318; helper +22 (354 total); extractor 45;
claims +70; generated index +70; provenance 52. Frozen CSV data: 118259 bytes.
Mapping: 54 data rows. Preview: 41 data rows. No source was moved outside
the worktree. Scratch scripts, R temporary files, censuses and fault outputs
are only in `C:/Users/maxth/ledgr-wt/ws52-out/d`.

| Selection in test-fold-availability.R | Blocks | Debug off | Debug on |
| --- | ---: | ---: | ---: |
| fast | 3 | 0.13 s | 0.13 s |
| review | 7 | 19.22 s | 19.13 s |

Both lanes pass without skips, 70 assertions per debug mode in total.
Measurements used fresh R processes, the installed cut29-lib package, and
the control plane's selected-source executor on this file alone. Helper
loading is outside elapsed selection time; cold reference construction is
inside it. Timings are local observations, not a hosted timing gate.
The slow references and changed-data pair are in review with stated reasons;
this is relocated work, not eliminated work.

All 41 required fault/debug/bound conditions ran on this file alone, covering
39 fault IDs (including the unrelated-error control). Clean cases pass at
d0/b65536, d1/b65536, d0/b8 and d1/b1. Preview credits 26 conditions across
25 IDs: a declared block fails by assertion or its registered signal and its
site is reached. Both formerly missed faults are assertion detections:
`early_wrap` in LTB-0757 and `empty_domain_row_dropped` in LTB-0750.
The markerless reason-level mutation fails an exact comparison but receives
no reach credit. Incidental errors and undeclared failures receive no credit.
The preview names every uncredited condition; each has an old carrier in
the retain rows below. This preview is not run 2.

The six proposed replacements are economics:395, :584, :686, :798 and
state:2, :137. The mapping states each assertion, input, independent oracle,
old detections, new credited detections and remaining fault debt.

Each retained row and its unpreserved assertion/input:

| Original row | Why retained |
| --- | --- |
| `test-availability-causality.R:2` | Tied conflicting status assertions and delayed higher precedence are not in the selected halt case. |
| `test-availability-causality.R:74` | Future-fact identity changes are not tested by the later-bar perturbation. |
| `test-availability-economics.R:61` | The four effective/knowledge/opening cutoff arms and the sweep route are not all reproduced. |
| `test-availability-economics.R:166` | No selected workload exercises a lifetime transition at the next opening. |
| `test-availability-economics.R:208` | No selected declared-session run requests an actionable terminal target. |
| `test-availability-economics.R:234` | Post-risk sign/magnitude closure has no literal condition record in the selected pin inputs; retain the complete unit. |
| `test-availability-economics.R:330` | The planner tolerance and ordered multi-reason arms remain uncovered; afford_generators_last still passes. |
| `test-availability-economics.R:352` | Module short refusals do not prove long_only ordering before any fill in the real fold. |
| `test-availability-economics.R:384` | Module short coverage does not prove the cash consumed by covering a short through the planner. |
| `test-availability-economics.R:424` | The selected stale-cap workload does not detect implicit_row_old_rule; retain its sole old carrier. |
| `test-availability-economics.R:476` | The selected exhaustion case keeps other feeds alive and does not prove whole-feed calendar ageing. |
| `test-availability-economics.R:508` | No selected run uses the zero-session current-mark-only policy. |
| `test-availability-economics.R:538` | No selected run carries an unlabeled inactive holding and proves absence of a freeze row. |
| `test-availability-economics.R:631` | No selected run refuses a delisted terminal and proves absence of fabricated settlement. |
| `test-availability-economics.R:657` | Selected exposure is long-only; short gross exposure and missing-reference arms remain uncovered. |
| `test-availability-economics.R:720` | No selected run requests an exit during a halt and requires a fresh zero target after reopening. |
| `test-availability-economics.R:754` | The trading_halted plus execution_bar_missing ordered pair is absent from the selected halt workload. |
| `test-availability-economics.R:835` | Successful pin runs do not prove atomic replacement of a failed attempt on restart. |
| `test-availability-economics.R:893` | Cleanup proves rollback, but the original stored fold_exception stage/value and restart assertions remain uncovered. |
| `test-availability-economics.R:937` | Cleanup error wrapping does not exercise both the P2 valuation-stage and P5 accounting-stage injected faults. |
| `test-availability-economics.R:1030` | No selected run forces event-buffer growth with the mixed terminal, corporate-action and membership case. |
| `test-availability-fold-witnesses.R:27` | The selected rows omit corporate-action, terminal, restart and complete legacy witness populations. |
| `test-availability-fold-witnesses.R:84` | Do not retire the complete baseline/projection witness using a subset of its scenarios. |
| `test-availability-fold-witnesses.R:326` | The failed/nonterminal restart scenarios and their reason-code summaries have not been reproduced. |
| `test-availability-parity.R:42` | Exact run completion rows do not cover every reader/summary completion assertion of LCL-0064. |
| `test-availability-parity.R:207` | No selected input includes unrelated rejected diagnostics beside a stop to prove affected-ID filtering. |
| `test-availability-parity.R:279` | No interrupted-finalization recovery or no-strategy-replay injection is run. |
| `test-availability-parity.R:353` | No DONE finalization recovery or no-strategy-replay injection is run. |
| `test-availability-parity.R:412` | No fresh store is tampered with to test malformed terminal evidence on the read path. |
| `test-availability-parity.R:435` | No selected negative mutates completion bounds, complete_performance or the missing stop reason. |
| `test-availability-parity.R:483` | No selected input removes an achieved incomplete run's finalized equity prefix. |
| `test-availability-parity.R:517` | No sweep memory/reopen metric is compared as typed NA under LCL-0541. |
| `test-availability-parity.R:562` | No actual parallel availability worker transport is exercised. |
| `test-availability-parity.R:593` | The selected opening witness uses direct runs only; the sweep opening-cutoff route remains uncovered. |
| `test-availability-parity.R:645` | No scalar/history explain read, connection/read ownership or read-only persistence witness is rebuilt. |
| `test-availability-parity.R:805` | No fixed-basket public completion/explanation reader evidence is rebuilt. |
| `test-availability-parity.R:846` | No carry-state walk-forward chain is stopped on incomplete test evidence. |
| `test-availability-parity.R:901` | No heterogeneous session-gap walk-forward hydration or carried lot basis is reconstructed. |
| `test-availability-parity.R:1026` | The mocked walk-forward prefix-metric failure has no replacement. |
| `test-availability-provider-production.R:232` | Selected fold output tables do not cover the complete provider/reopen surface set. |
| `test-availability-provider-witnesses.R:1` | The complete frozen provider signature and precedence/query matrix is not selected from the pin. |
| `test-availability-provider-witnesses.R:117` | No selected provider case declares an empty status family and proves its default. |
| `test-availability-provider-witnesses.R:139` | No provider is queried backwards or out of order against an independent fixed answer. |
| `test-availability-provider-witnesses.R:167` | No public membership inspection result is compared with the provider on partial sets. |
| `test-availability-state.R:48` | A/B/C membership is not a mixed-case stable-ID ordering witness for members and held nonmembers. |
| `test-availability-state.R:151` | Reference marks do not replace out-of-order, duplicate-axis and unknown-axis refusals. |
| `test-availability-validator-sweeps.R:487` | No complete membership set is tampered with before seal validation. |
| `test-availability-workflow.R:351` | No timezone-offset/fractional opening timestamp normalization input is executed. |

Unsettled decisions: the brief does not authorize narrowing any retained
claim, declaring old identity-drift normalization acceptable, or inventing
a pin condition for post-risk closure. The complete provider/reference
matrix, recovery/readers, workers, walk-forward and the remaining negative
witnesses still need replacement proof or an explicit maintainer disposition.
In particular `afford_generators_last` and `implicit_row_old_rule` are reached
but pass the selected cases; their old detectors remain. No new product
defect was exposed. No commit was made; LDG-3297 remains open.
