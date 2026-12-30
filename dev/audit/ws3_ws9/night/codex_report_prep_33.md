# Task 33 external input preparation

This work prepares the night drivers against the installed integrated build `5bec69a3e7e5846789bbb221d46d12dae865450d`. Rehearsals use stand-in inputs. No measurements were registered or night sheets edited.

Each public entry point starts one worker with OS-level stdout and stderr logs beside the output. The launcher reads command arguments only. Its default console is one fixed PASS or REFUSE label. Scheduled workers and their descendants remain captured, including native output and guard kills. `LEDGR_MEASURE_VERBOSE=1` opts into synthetic output. Outside descriptors refuse verbose mode, including those selected by schedule rows. Direct `check` has no descriptor gate and refuses verbose mode.

Use absolute output and scratch paths outside the checkout, with an existing parent directory. Leave `LEDGR_MEASURE_VERBOSE` unset for real work. Retain all logs, raw records, stores, input files, expected tables and sidecars locally. Publish only reviewed aggregates. A killed or interrupted worker can leave a copy or incomplete evidence. Use fresh scratch and require a passing check before publication. Hand-edited evidence is outside the checker guarantee.

Prepare the sealed store externally. The RDS descriptor holds `db_path`, `snapshot_id`, verified `root`, ordered `universe`, ordered numeric UTC `axis`, `input_digest`, `experiment`, `grid` and `outside`. Use `outside=TRUE` for real inputs. `experiment` points to a trusted RDS factory `(snapshot, universe)` that returns a public `ledgr_experiment()` without ingestion or measurement logic. `grid` points to the ordered candidate CSV. The work uses fresh verified copies.

Walk-forward also uses `folds`, `gap_folds`, optional `seed` (default 42) and optional `rule` (default annualized return argmax). Real readers use durable `run_id`, `kind`, an independent `answers` sidecar and the applicable `instrument`, `point`, `points`, `session_id` or `promotion_run_id`. Lifecycle takes one grid row. The stopped fixture declares all ten session pulses, including the missing observation. Its available-bar digest is preserved.

From the checkout root, use `Rscript --vanilla dev/audit/ws3_ws9/night/measure/<DRIVER> schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` and repeat with `schedule-check`.

- E uses `grids.R`. Its CSV columns are `cell,repetition,file,input,grid,workers,n,minutes,gib`. It permits unequal schedules and preserves full candidate comparisons grouped by workload.
- F uses `walk-forward.R` with `mode=run`, population `n`, and the reviewed fold count in the fold file. The result binds the grid, fold and gap-control file digests. Both schedule checking and aggregation reject old evidence when those files change at the booked paths.
- G uses `reads.R` with `mode=read` or `lifecycle`, and `read-counts.R` with `mode=run`. Choose the public reader via `selector`.
- G4 uses `grid-phases.R` with `mode=profile`, `profile1.rds` and `profile2.rds`, and the validated one-worker grid result in `reference`. The launch record uses `not_applicable` for the selection disclosure and passes the existing phase checker.
- F, G and G4 add `mode,selector,reference` to the CSV and use one worker. Fill unused fields with `unused`. The expected table supplies the actual descriptor per row and the booked guard limits.
- Reconstruction uses `Rscript --vanilla dev/audit/ws3_ws9/night/measure/reconstruction-peak.R run <LIB> <INPUT.rds> <cold|reconstruct> <SCRATCH> <OUTPUT.rds>` then `check <LIB> <OUTPUT.rds> unused <FRESH_SCRATCH> <CHECK.csv>`.
- Grid and walk-forward aggregate with `Rscript --vanilla dev/audit/ws3_ws9/night/measure/aggregate-33.R <EXPECTED.csv> <RECORD_DIRECTORY> <OUTPUT.csv>`. The CSV contains cell ordinals, medians, counts, status and the selection disclosure. A refused row produces a nonzero exit.

Selection accepts `annualized_return` and `sharpe_ratio` with max only. Both report `Score values are computed by the package; only selection is recomputed.` Only finite DONE scores participate. Exact ties select the lowest radix candidate key. When all scores are ineligible, the reference maps the previous parameter and feature pair to its current-fold key. See [public selection behavior](../../../../man/ledgr_walk_forward.Rd) and [the installed rule's corresponding source](../../../../R/walk-forward-selection.R).

Walk-forward refuses nonzero fee adders before rolling and qualifies targets with an untimed public sweep outside the rolling study. A short-exposure rejection in that sweep maps to `reference_long_only_required`. Other qualification failures map to `reference_preflight_failed`. The held-out one-complete-lot check remains in place. Reconstruction checks flat opening before fill-only eligibility, both before reconstruction.

Reproduced missing-descriptor leakage, stale walk-forward and aggregate acceptance, and the nine-bar versus ten-session stopped mismatch. The empty profile field did not decode as NA on this host. The explicit nonempty field removes that ambiguity.

Captured 56 consoles with LC_ALL=C for all listed drivers and the aggregate across direct run, supported schedule and check modes. Controls included a missing descriptor, synthetic outer descriptor with a missing booked input, malformed rows, reader timeout, R warning/error, subprocess failure, named reference refusals, relative output, checkout output and outside verbose mode. Searches found recognizable stand-in names, dates and paths only in logs, among the corrected-run console/log captures. The guard log records the timeout stop.

Guarded grid, profile, read, count and walk-forward checks passed. Stopped reading and standalone reconstruction cold/check passed. Nonflat and fill-only controls refused before reconstruction, and fee and short controls left zero walk-forward sessions. Re-preparing the booked grid/folds caused both check and aggregate refusal. The outside three-fold Sharpe rehearsal witnessed a withheld candidate, exact ties and previous-parameter fallback. Changed winner, tie and fallback controls refused.

Synthetic grid work SHA256 strings for 10, 100 and 1,000 candidates matched the original plans:

- `20ef07ca7e92e3bf014283bcf5474363a2ec3970f8c17a90ada455d12985e842`
- `d47561a5aaad64dd855d5735497a182d4dd081a4720721e4232c89d81b85f4e4`
- `37cf65274ee364f4f1083726b39b1fcc2b153bae4933ab608b079efe68107bc3`

Synthetic trading and default walk-forward parity were carried from prep 33. The corrected Sharpe witness matched the previous input digest, grid and ordered trade reference. The correction's host-local captures and runner scripts are under `E:/ledgr-tmp/night-prep/33/correction/`.

Relative to the pre-task merge, the final diff adds 441 lines and deletes 89 (530 changed lines, down from 558). This correction adds 143 and deletes 177 relative to 84f37e059.
