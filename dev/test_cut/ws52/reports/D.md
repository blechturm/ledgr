# Bundle D: availability, review round 1

Five semantic replacements are proposed; 49 original blocks remain retained
in the 54-row mapping. No old test or product file changed. No commit was made.

The topic has eight blocks and eight claims: LCL/LTB-0750, 0752, 0754,
0755, 0756, 0757, 0761 and 0762. There are two fast negative blocks and
six review blocks (three reference, one durable negative, two invariant).
The fact-specific scenarios carry bars and facts and run uncached; they add
no named fixture or shared-helper changes.

Deliverables: the topic, claims registry and generated index; availability
pin selection and PROVENANCE; mapping and preview; this report and
reviews/D-response-1.md. Topic: 320 lines; extractor: 26
lines; PROVENANCE: 69 lines.
There are 37 frozen CSVs (100661 bytes).
Duplicate W4, tight_cash, and s3_stop_refuse equity/completion selections
were removed. Carrier owns W4/tight_cash coverage and the shared stop tables.

| Profile | Blocks | Debug 0 | Debug 1 |
| --- | ---: | ---: | ---: |
| fast | 2 | 0.120 s | 0.130 s |
| review | 6 | 51.050 s | 51.620 s |

These are local selected-source timings in fresh R processes on cut29-lib,
for this topic alone. Helper loading is outside the measurement; durable
reference and lookahead construction is inside it. All blocks pass in both
debug modes. The claims index generator and verified pin extractor pass.

All 41 registered fault/debug/bound conditions were rerun, clean first.
The preview credits 25 conditions across 24 fault IDs, only for
a declared detector failing by assertion or registered signal with its site
reached. Both owned missed faults remain assertion detections: early_wrap
in LTB-0757 and empty_domain_row_dropped in LTB-0750. D no longer declares
the ineffective detectors identified in D2. W4 faults are C's coverage;
the D-only preview does not attribute C's assertions to this file.

The new invariant block runs all shared rules on all seven owned reference
scenarios. The lookahead block checks six scenarios at a cutoff before both
stops. The all-cash state scenario's reach-guard limitation and the reduced
stop-completion projection are explicit Decisions in the response. The
three negative blocks use existing verified pin literal-message records;
there are no new messages needing a refusal capture.

Scratch, fault outputs and timing censuses are only under
`C:/Users/maxth/ledgr-wt/ws52-out/d/fix1`.

Each retained row and its unpreserved assertion/input:

| Original row | Why retained |
| --- | --- |
| `test-availability-causality.R:2` | Tied conflicting status assertions and delayed higher precedence are not in the selected halt case. |
| `test-availability-causality.R:74` | Future-fact identity changes are not tested by the later-bar perturbation. |
| `test-availability-economics.R:61` | The four effective/knowledge/opening cutoff arms and the sweep route are not all reproduced. |
| `test-availability-economics.R:166` | No selected workload exercises a lifetime transition at the next opening. |
| `test-availability-economics.R:208` | No selected declared-session run requests an actionable terminal target. |
| `test-availability-economics.R:234` | Post-risk sign/magnitude closure has no literal condition record in the selected pin inputs; retain the complete unit. |
| `test-availability-economics.R:330` | The ordered trading_halted&#124;insufficient_cash reason arm is not asserted by the replacement blocks. |
| `test-availability-economics.R:352` | Module short refusals do not prove long_only ordering before any fill in the real fold. |
| `test-availability-economics.R:384` | Module short coverage does not prove the cash consumed by covering a short through the planner. |
| `test-availability-economics.R:424` | The selected stale-cap workload does not detect implicit_row_old_rule; retain its sole old carrier. |
| `test-availability-economics.R:476` | The selected exhaustion case keeps other feeds alive and does not prove whole-feed calendar ageing. |
| `test-availability-economics.R:508` | No selected run uses the zero-session current-mark-only policy. |
| `test-availability-economics.R:538` | No selected run carries an unlabeled inactive holding and proves absence of a freeze row. |
| `test-availability-economics.R:584` | The owner completion projection omits complete_performance and affected_exposure_basis. LTB-0756 still compares the recorded accepted prefix, achieved bounds, stop rows and gross affected exposure, but does not carry the full original scope. |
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

The full retained scopes need replacement proof or maintainer disposition.
This pass does not recommend retirement or closing LDG-3297.
