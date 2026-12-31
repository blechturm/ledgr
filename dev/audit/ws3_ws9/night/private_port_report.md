# Private driver port, preparation 39

## Findings

- c2a996ea5: Ported missing/null experiment evidence checks in grids.R grid_validate.
- c2a996ea5: Existing-path refusal remains in grids.R grid_main. Copying digest and evidence together is a stated replay limit.
- 5ab286e6b: Ported exact creation-time CSV serialization and comparison in common.R measure_schedule and grid-phases.R phase_main and phase_check. The separate V2 opening driver is absent.
- 5ab286e6b: Inapplicable. The V2 hand-edited negative-wall limitation concerns its opening book. Private schedules already reject nonpositive walls.
- 6873bf9f4: Ported fee arithmetic in reconstruction-peak.R p28_fill_reference. The private walk-forward zero-fee qualification stays in place.
- 6873bf9f4: Ported answer-only sidecar selection in reads.R p28_expected and p28_main, and reconstruction-peak.R p28_reconstruction.
- 6873bf9f4: Ported temporary write/readback/rename and unreadable inventory refusal in common.R measure_publish and measure_complete. Publishers are p28_main, p28_counts_main, p28_reconstruction_main and p28_wf_main.
- 6873bf9f4: Recorded limits. A callback hidden in an R call or a hand-edited replay with a block-commented opener is outside the checks broadened here.
- 8edc50d14: Ported warning refusal and gzip completion in common.R measure_read and measure_read_rds, including descriptors, results and answer sidecars.
- 8edc50d14: Ported warning refusal for CSV readback and walk-forward sidecar readback in reads.R p28_csv and walk-forward.R p28_wf_main.
- 8edc50d14: Inapplicable. Warning-safe reading of a manifest inside timed ingestion has no ingestion counterpart. Private lifecycle uses measure_input for the presealed descriptor.
- 0a28bd0df: Ported full-file SHA-256 publication and missing/mismatched digest refusals in common.R measure_result_digest, measure_publish and measure_read_rds, used by all four private readers and scheduled inventory.
- 0a28bd0df: Inapplicable to the separate V2 opening inventory. Private grid, phase and walk-forward sidecar inventories retain readability checks because those files are outside reads-family result publication.

## Clocks against 6e6f9ed68

| Clock | File | Source between start and stop |
| --- | --- | --- |
| Guarded worker wall | common.R | unchanged |
| Preparation | grids.R | unchanged |
| Sweep | grids.R | unchanged |
| Profile sampling | grid-phases.R | unchanged |
| Terminal validation opening | reads.R | unchanged |
| Build | reads.R | unchanged |
| Cold (first read after terminal validation when applicable) | reads.R | unchanged |
| Repeat read | reads.R | unchanged |
| Lifecycle preparation, feature probe, durable results, reopening | reads.R | unchanged |
| Reconstruction and cold ledger read | reconstruction-peak.R | unchanged |
| Setup, rolling, extraction, promotion, first close, repeat promotion, final close | walk-forward.R | unchanged |

Compared 12 source regions, including the clock helpers and complete multiline bodies.
Lifecycle still calls measure_input inside preparation. Its RDS read now refuses warnings.
The private opening remains a verified copy of a presealed store.

## Retained safeguards

- common.R measure_launch captures native, worker and descendant output to validated paths at the designated output. It prints only fixed labels by default. Synthetic verbose mode is explicit. Outside inputs and direct checks refuse it.
- measure_output and measure_scratch require an absolute path, an existing parent and no repository destination. Directory-mode logs stay inside the output directory, including initially absent schedule and check directories.
- measure_input requires one validated descriptor, a factory path and no inline callbacks or environments. measure_copy verifies a fresh sealed copy and the root. Grid and reader preparation validate the axis.
- common.R measure_universe and grids.R grid_qualify_universe check the ordered instrument list and plain membership rule against an independent reference before grid, startup or profiling. Qualification now also checks the descriptor list against the factory list before the first clock.
- walk-forward.R p28_wf_run checks the same reference on a separate verified copy before the first observation clock. Outside grid and walk-forward require a valid run_id. Synthetic descriptors without one still skip reference qualification.
- reads.R p28_copy and p28_run_universe, read-counts.R p28_counts, and reconstruction-peak.R p28_reconstruction retain ordered durable-universe checks. Walk-forward checks held-out and promotion runs. Stopped fixtures retain the ten-session axis and available-bar digest.
- common.R measure_binding retains descriptor, factory, grid, fold, gap and answer hashes and the durable store/WAL binding. Results bind before and after runs and at replay, inventory checks and aggregation. Changes require rebooking.
- common.R measure_worker retains installed-build and guard checks. Private schedule limits are required for outside inputs. Every existing input and output sidecar stays local.
- walk-forward.R retains its untimed fold and opening qualification, zero-fee and long-only policies, complete-lot checks and held-out verification. Selection remains max annualized return or Sharpe, finite DONE rows, radix ties and previous-parameter fallback. aggregate-33.R retains ordinal cells and the selection disclosure.
- reconstruction-peak.R retains root, axis and universe checks before either clock, and flat-opening and fill-only qualification for reconstruction. Grid and phase checks retain full candidate parity and profile normalization.
- Report 33's disclosure still applies. Grid, startup and profile qualification uses a separate verified copy before observation, inside supervisor wall time. It can affect cache and memory state, and its effect was not measured.

## Synthetic witnesses

- Report 33 universe controls, 24 launches. Four intended cases printed PASS. Twenty removed-rule, other-scope, reordered-list, missing-run and unknown-run cases printed REFUSE driver_error. Twenty clock/profile probes also printed REFUSE before first clock. The reordered list initially reached grid preparation, so the list check now also runs during qualification.
- Prep 27 metadata controls, one clean PASS and nine named Missing result experiment evidence refusals. The mutations remove required metadata while retaining clean work.
- Prep 9 creation-time controls, clean scheduled profile and direct startup checks printed PASS. Four creation-time shifts (0.000002, 0.999999, 1, 1.000001 seconds) printed REFUSE driver_error. Restoring the original text printed PASS.
- Prep 28 fee controls, three gross-fill/net-accumulated PASS at 0, 0.01 and 0.02. The stopped manifest with an injected trading answer tag printed PASS and retained both clocks.
- Prep 28 publication controls, interruption, truncated gzip and rename failure left no final result. Missing finals and reuse raised simpleError, and corrupt final data raised measure_unreadable_result. Clean publication passed.
- Prep 28 warning controls, four footer-truncated results, one descriptor, one answer sidecar and one CSV readback warning raised measure_unreadable_result. Four standalone footer checks printed REFUSE driver_error.
- Prep 28 digest controls, four clean publishers and four clean checks printed PASS. Appends and same-length one-byte changes yielded measure_result_digest_mismatch in all four inventories. Missing sidecars yielded measure_missing_result_digest in all four. All twelve damaged standalone checks printed REFUSE driver_error.
- Walk-forward schedule, schedule-check and aggregate printed PASS. Appending a byte made schedule-check print REFUSE driver_error and aggregate print REFUSE aggregate_evidence_refused.
- Searched all 67 captured driver consoles against the fixed-label set. There were 22 PASS, 44 REFUSE driver_error and one REFUSE aggregate_evidence_refused. No input values appeared. The separate preparation entry printed PREPARED.
- Nine R files parsed. The 1x12 trading probe had no fills and refused. The accepted reader controls used 1x32 and the existing ten-session stopped fixture. Capture scripts and evidence are in E:/ledgr-tmp/night-prep/39/.

No operator-held input, full-size or booked timing run, package suite, or independent confirmation was run.
