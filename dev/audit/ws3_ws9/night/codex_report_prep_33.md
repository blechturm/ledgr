# Task 33 external input preparation

This work prepares the night drivers against the installed integrated build `5bec69a3e7e5846789bbb221d46d12dae865450d`. Rehearsals use stand-in inputs. No measurements were registered or night sheets edited.

Each public entry point starts one worker with OS-level stdout and stderr logs beside the output. The launcher reads command arguments only. Its default console is one fixed PASS or REFUSE label. Setting the internal `LEDGR_MEASURE_CHILD` flag by hand bypasses the launcher and is outside the procedure. Scheduled workers and their descendants remain captured, including native output and guard kills. `LEDGR_MEASURE_VERBOSE=1` opts into synthetic output. Outside descriptors refuse verbose mode, including those selected by schedule rows. Direct `check` has no descriptor gate and refuses verbose mode.

Use absolute output and scratch paths outside every Git repository, with an existing parent directory. Scheduled output directories are created before any log is opened. Leave `LEDGR_MEASURE_VERBOSE` unset for real work. Retain all logs, raw records, stores, input files, expected tables and sidecars locally. Publish only reviewed aggregates. A killed or interrupted worker can leave a copy or incomplete evidence. Use fresh scratch and require a passing check before publication. Hand-edited evidence is outside the checker guarantee.

Prepare the sealed store externally. The RDS descriptor holds `db_path`, `snapshot_id`, verified `root`, ordered `universe`, ordered numeric UTC `axis`, `input_digest`, `experiment`, `grid` and `outside`. Use `outside=TRUE` for real inputs. `experiment` points to a trusted RDS factory `(snapshot, universe)` that returns a public `ledgr_experiment()` without ingestion or measurement logic. `grid` points to the ordered candidate CSV. The work uses fresh verified copies.

For real grid and walk-forward inputs, supply the independently prepared reference run's `run_id` in the same sealed store. The operator prepares that run from the study's own definition, independently of the descriptor, and synthetic inputs may omit it.

Walk-forward also uses `folds`, `gap_folds`, optional `seed` (default 42) and optional `rule` (default annualized return argmax). Real readers use durable `run_id`, `kind`, an independent `answers` sidecar and the applicable `instrument`, `point`, `points`, `session_id` or `promotion_run_id`. Lifecycle takes one grid row. The stopped fixture declares all ten session pulses, including the missing observation. Its available-bar digest is preserved.

From the checkout root, use `Rscript --vanilla dev/audit/ws3_ws9/night/measure/<DRIVER> schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` and repeat with `schedule-check`.

- E uses `grids.R`. Its CSV columns are `cell,repetition,file,input,grid,workers,n,minutes,gib`. It permits unequal schedules and preserves full candidate comparisons grouped by workload.
- F uses `walk-forward.R` with `mode=run`, population `n`, and the reviewed fold count in the fold file. One shared binding compares input digests before and after each run and checks them against booked paths. It covers descriptor, experiment factory, grid, folds, gap control and answer files where applicable. Descriptor bytes bind seed and durable selectors. Read evidence also binds the durable store and any WAL. Keep input stores closed and files stable during a run. Rebook and rerun old evidence without a binding.
- G uses `reads.R` with `mode=read` or `lifecycle`, and `read-counts.R` with `mode=run`. Choose the public reader via `selector`.
- G4 uses `grid-phases.R` with `mode=profile`, `profile1.rds` and `profile2.rds`, and the validated one-worker grid result in `reference`. The launch record uses `not_applicable` for the selection disclosure and passes the existing phase checker.
- F, G and G4 add `mode,selector,reference` to the CSV and use one worker. Fill unused fields with `unused`. The expected table supplies the actual descriptor per row and the booked guard limits.
- Reconstruction uses `Rscript --vanilla dev/audit/ws3_ws9/night/measure/reconstruction-peak.R run <LIB> <INPUT.rds> <cold|reconstruct> <SCRATCH> <OUTPUT.rds>` then `check <LIB> <OUTPUT.rds> unused <FRESH_SCRATCH> <CHECK.csv>`.
- Grid and walk-forward aggregate with `Rscript --vanilla dev/audit/ws3_ws9/night/measure/aggregate-33.R <EXPECTED.csv> <RECORD_DIRECTORY> <OUTPUT.csv>`. The CSV contains cell ordinals, medians, counts, status and the selection disclosure. A refused row produces a nonzero exit.

Selection accepts `annualized_return` and `sharpe_ratio` with max only. Both report `Score values are computed by the package; only selection is recomputed.` Only finite DONE scores participate. Exact ties select the lowest radix candidate key. When all scores are ineligible, the reference maps the previous parameter and feature pair to its current-fold key. See [public selection behavior](../../../../man/ledgr_walk_forward.Rd) and [the installed rule's corresponding source](../../../../R/walk-forward-selection.R).

Walk-forward refuses nonzero fee adders before rolling and rejects short opening positions before execution. Before the first driver clock, an untimed public walk-forward on a separate fresh copy qualifies the exact folds, seeds and carried openings. Fold-dependent shorts and incomplete lots can only be found by executing those folds. They refuse by name during qualification. The measured rolling call still maps short-exposure conditions at detection and rechecks the held-out reference. Budget for both passes. Reconstruction verifies root, universe and scoring axis before either workflow clock, then checks flat opening before fill-only eligibility.

Reproduced missing-descriptor leakage, stale walk-forward and aggregate acceptance, and the nine-bar versus ten-session stopped mismatch. The empty profile field did not decode as NA on this host. The explicit nonempty field removes that ambiguity.

Captured 56 consoles with LC_ALL=C for all listed drivers and the aggregate across direct run, supported schedule and check modes. Controls included a missing descriptor, synthetic outer descriptor with a missing booked input, malformed rows, reader timeout, R warning/error, subprocess failure, named reference refusals, relative output, checkout output and outside verbose mode. Searches found recognizable stand-in names, dates and paths only in logs, among the corrected-run console/log captures. The guard log records the timeout stop.

Guarded grid, profile, read, count and walk-forward checks passed. Stopped reading and standalone reconstruction cold/check passed. Nonflat and fill-only controls refused before reconstruction, and fee and short controls left zero walk-forward sessions. Re-preparing the booked grid/folds caused both check and aggregate refusal. The outside three-fold Sharpe rehearsal witnessed a withheld candidate, exact ties and previous-parameter fallback. Changed winner, tie and fallback controls refused.

Synthetic grid work SHA256 strings for 10, 100 and 1,000 candidates matched the original plans:

- `20ef07ca7e92e3bf014283bcf5474363a2ec3970f8c17a90ada455d12985e842`
- `d47561a5aaad64dd855d5735497a182d4dd081a4720721e4232c89d81b85f4e4`
- `37cf65274ee364f4f1083726b39b1fcc2b153bae4933ab608b079efe68107bc3`

Synthetic trading and default walk-forward parity were carried from prep 33. The corrected Sharpe witness matched the previous input digest, grid and ordered trade reference. The correction's host-local captures and runner scripts are under `E:/ledgr-tmp/night-prep/33/correction/`.

Second-round verification on the installed build reproduced the stale factory/seed acceptance, the same-size grid aggregate discrepancy, stale reader admission, NULL diagnostic failure, the fold-boundary short and sibling-log and repository-placement defects. The original standalone cold workflow accepted the invalid descriptor. A valid reconstruction control and separate wrong-root, wrong-universe and wrong-axis controls exercised both corrected workflows.

Changed factory, seed, same-size grid and alternate genuine durable run/answers refuse after the correction. Restoring booked inputs passes. Fee, fold-dependent short and incomplete-lot controls refuse before the timed study store is created. Present, NULL-entry and absent-column normalization controls pass. The live profile control returned diagnostics, so the NULL cases were checked directly at the normalization boundary.

Reran the first-round console witness cases using fresh paths and a fresh bound phase reference. Live launcher/worker grid schedule, read schedule and direct read passed. Across 72 captured consoles no planted identifiers, dates or paths appeared. The warning, error, failing subprocess and killed-worker details stayed in logs. The five initially absent schedule output directories received their logs internally. Synthetic grid plans and default walk-forward work matched.

Second-round output and capture scripts are under `E:/ledgr-tmp/night-prep/33/second/`. This round adds 92 lines and deletes 41 relative to b6176e948. The whole task adds 508 and deletes 105 relative to ee63f6d06.

## Third correction round
Reads and counts check the ordered durable configuration, including lifecycle and promotion reads. Reconstruction checks it before replay. Walk-forward checks recorded held-out and promotion runs. Grid and phase already compare with the sweep result's recorded universe.
The subset, reversed order and same-size substitution all passed before the fix. Each now refuses with `descriptor_universe`; the valid two-instrument input passes reads, counts and cold reconstruction.
Direct grid and phase checks reproduced sibling logs. Direct and scheduled checks now place logs inside the designated directory even when it starts absent.
Round-two binding controls and synthetic grid/default walk-forward work passed again. Searches found zero planted matches across 64 captured consoles. Rehearsal files are under `E:/ledgr-tmp/night-prep/33/third/`.
This round adds 35 lines and deletes 12, including this report entry. Real private inputs remain blocked pending satisfactory independent confirmation.

## Fourth correction round

The installed build keeps every snapshot instrument in a membership experiment and records the rule separately.
Walk-forward qualification and each grid, startup and profile observation compare the factory's ordered instruments and plain membership rule with the reference configuration on a fresh verified copy.
Grid and startup qualify before the original preparation clock. Profile qualifies before sampling. Evidence checks omit qualification.
Both launchers accepted the removed rule, alternate scope and missing reference at `040b01814`. All three now refuse.
Grid traces put verified opening, snapshot info, experiment construction and feature precomputation inside the original clock. Refusals preceded it and showed only `REFUSE driver_error`.
The intended definition and its evidence passed grid, walk-forward, startup and profile. Startup and profile refused the removed rule.
Existing synthetic inputs without a reference passed with matching candidate work, fold selections and trade evidence.
Drivers add 20 lines and remove none. Including this report, the round adds 33 lines and removes none against `040b01814`.

Disclosure for the record and for any report of E, M3 or M4 on operator-held inputs: "For operator-held inputs, each grid, start-up and profile process first verifies the study's universe against the reference run on a separate verified copy of the store. This happens before the preparation and sweep clocks and before the profiler starts, and inside the supervisor's launch wall time. The preparation clock of the grid and start-up processes therefore measures a verified opening and experiment construction that are not the first in the process. The earlier step can also change the cache and memory state in which the clocks, the profile samples and the parent process's memory readings are taken; neither the size nor the direction of that effect is measured. Inputs without a reference run (synthetic only) skip the step. Preparation seconds and parent memory of inputs with and without the step are not taken in the same process state and are not compared with each other. Within one input every process takes the same step." Wording corrected after the independent confirmation of `bd33ea295` (CONFIRMED WITH NOTES).
