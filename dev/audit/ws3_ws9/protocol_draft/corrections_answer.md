# Preparation 21: protocol-review corrections

**Reviewer's note (WS3/WS9 agent, 2026-12-30).** I read the whole change to
`workloads.R`, the run sheet and the label record. The work checks are what
the review asked for, and each new one has a planted defect that it
refuses. Three things a later reader should know:

- The environment record reads two things that are not exported: the debug
  flag in the loaded namespace and, after the clocks, the snapshot's own
  connection for the effective DuckDB thread count
  (`ledgr_snapshot_connection`). Both are reads, on both arms, outside
  every clock. Nothing is assigned into a namespace. If the registration
  review wants exported functions only, the thread count has to come from a
  separate connection instead, which shows the default and not the
  connection ledgr used.
- The frozen thread count of 24 is this host's default. The protocol is
  bound to this machine by it, as the registered host already is.
- The exercise ran on the installed `4bbd890d` and `7539be45`. The eventual
  candidate must be exercised on both arms again before its window; that is
  the label prerequisite this change adds.

Role: untimed qualification record, 2026-12-30; draft revision 3, not registered.
Authority: `origin/plan/release-v0.3.0:dev/release/v0.3.0/protocol_review_ws3_integrated_1.md`, section 7-8.
The installed exercise builds are `4bbd890d` and `7539be45`, not a newly retained release build.

| Review correction | Disposition and witness |
| --- | --- |
| RNG, common input digest, complete equity axis, finite equity, lossless fill digest | Done in `workloads.R`: pinned Mersenne-Twister/Inversion/Rejection; canonical numeric bars plus sorted full universe hashed before clocks; every equity pulse checked in order; fill doubles serialized directly. [Labels](exercise_r3_labels.csv): all eight full work strings equal across arms, including both digests. Defects below witness refusal. |
| Sweep statuses, call boundaries, submitted rows, reference trades, grid claim | Done: missing status fails; each separate call has one row; exact batch parameter sequence checked; counts equal the reference book's closed-trade rows. Grid labelled one batch of 100 economically identical submissions; no execution-count claim. Clean records and defects below. |
| Clock descriptions, aggregate position value, dependencies, threads, debug, idle check | Done in `protocol.md` and `aa_run_sheet.md`: adapters, backtest close/checkpoint, lazy TTR load and cold boundary stated; DuckDB procedure link works from draft and registration locations. Both sidecars verify DuckDB 2.0.0, TTR 0.24.4, DuckDB default 24 threads, five numeric-library thread variables at 1, debug off, and RNG kind. Manual idle check is a formal-window prerequisite. |
| Executable A/A subset, slot counts, spreads, reinstatement, retained qualification | Done in run sheet: exact three-cell `--cells` on A/A only; 48 A/A and 128 comparison slots; both medians/spreads beside ratios; reinstatement and reliance blockers stated, including the short-clock advisory. This exercise qualifies the two named installed builds; any eventual retained build must be qualified before its window. |
| Meaningful A/A noise margin | Not set: explicitly OPEN for the maintainer, as required by the brief. An unset margin blocks reliance; sentinel bounds remain 1000 and judge no performance ratio. |
| Additional two-arm input/work-label prerequisite | Done in run sheet, README and night driver's prerequisite comment: exercise every cell on both actual inputs; compare full strings between arms and to calibration where one exists; differences block a window. No calibration exists here. [Comparison](exercise_r3_labels.csv) witnesses both arms. |

Clean exercise records: [release](exercise_r3_4bbd890d_duckdb2.0.0.csv), [v0.2.2](exercise_r3_7539be45_duckdb2.0.0.csv).
Environment/clock records: [release sidecar](exercise_r3_4bbd890d_duckdb2.0.0_sidecar.csv), [v0.2.2 sidecar](exercise_r3_7539be45_duckdb2.0.0_sidecar.csv).
All eight cells succeed on each arm; sidecar clocks agree with the driver's rounded clocks and all work strings fit its field without truncation.

Planted records: [release](exercise_r3_fault_4bbd890d_duckdb2.0.0.csv), [v0.2.2](exercise_r3_fault_7539be45_duckdb2.0.0.csv). Each defect ran on both builds through the unchanged exercise driver.

| Planted defect | Observed refusal on both arms |
| --- | --- |
| Drop first equity row, keep final value | Incomplete or unordered equity axis |
| Reverse equity rows | Incomplete or unordered equity axis |
| Set book 2 final equity to Inf | Final equity must be finite |
| Change book 2 first fill price from 74.210644689999995 to 74.210644690000009 | Book 2 differs; records confirm `as.character()` was equal |
| Missing sweep status | Row 1 fails qualification |
| Separate call returns two rows; next returns zero, preserving aggregate 100 | Sweep call row count differs |
| Add one to every sweep trade count, keeping counts consistent and positive | Row 1 fails reference-book qualification |
| Batch row 50 repeats candidate parameter 49 | Submitted parameter rows differ |
| Replace RNG pin with Wichmann-Hill | Simulator RNG kind differs |

No harness change was needed or made; no harness code was copied. The driver was invoked with `--one` from PowerShell, one own R process at a time; other sessions' R processes were allowed. No timing window, A/A record, calibration, registration, power/affinity change or commit was made. Seconds remain exercise metadata only.
Replay scripts and logs: `E:/ledgr-tmp/ws3-integrated-prep21/` (`qualify.ps1`, `planted.R`, `verify.py`). An initial observer rehearsal found a closed snapshot handle; the observer now reacquires it after the clocks. Its failed record is preserved there as `prequal_connection_error.csv`.

## After the short-books first check

Reproduced on `ec0add74f` before editing: removing book 2's cash and positions_value columns and setting its second equity value to Inf was [accepted](exercise_r4_reproduce_4bbd890d_duckdb2.0.0.csv). The earlier economics check was incomplete.
Revision 4 requires timestamp, equity, cash and positions_value, the complete ordered pulse axis, and finite values at every pulse. SHA-256 hashes serialized double vectors of the full ordered series; every book and each sweep reference book carries that digest in its work label. Terminal equity is carried losslessly by that digest and must equal the separately read endpoint. All three book digests fit the unchanged driver's field (maximum label length 208, limit 220).
Untimed qualification: all eight cells succeed on [release](exercise_r4_4bbd890d_duckdb2.0.0.csv) and [v0.2.2](exercise_r4_7539be45_duckdb2.0.0.csv); [all eight full work strings and series digests are exactly equal](exercise_r4_labels.csv). No differing pulse was found. Each arm's accompanying `_sidecar.csv` verifies the same frozen environment and clock correspondence as r3. R4 supersedes r3 for the current helper.
All nine prior planted defects plus these four were refused on both arms: [release](exercise_r4_fault_4bbd890d_duckdb2.0.0.csv), [v0.2.2](exercise_r4_fault_7539be45_duckdb2.0.0.csv), 26 expected refusals in total.

| New planted defect | Observed refusal on both arms |
| --- | --- |
| Remove cash column | Equity lacks column cash |
| Interior equity Inf, terminal value unchanged | Every economic pulse value must be finite |
| Finite interior cash change of 1e-8, terminal value unchanged | Book 2 differs from book 1 (full-series digest) |
| Separately read terminal equity raised by 1 | Final equity differs from economic series |

Replay scripts/logs are under `E:/ledgr-tmp/ws3-integrated-r4/`. One own R process ran at a time; no harness/product changes, timing results, registration, power/affinity changes or commit. Version mismatch would have stopped qualification at the first differing cell; that stop condition was not reached.

- Confirmation item 6 reproduced on `ef31f417e`: [factor label 999 collided with numeric 1](exercise_r5_type_reproduction.csv) in the positions_value digest before the fix.
- Before coercion, economic/fill numeric columns now require plain integer/double vectors, fill identifiers/sides require plain character vectors, and timestamps require date-time or plain numeric vectors; [28 factor/character/integer64-like cases](exercise_r5_type_refusals.csv) refuse with `ws3_invalid_digest_column` and a named table.column reason, including the original factor case.
- [R5 qualification](exercise_r5_labels.csv): all eight cells pass on each installed build, every full work string unchanged from r4 and equal across arms; per-build `exercise_r5_*_duckdb2.0.0.csv` and sidecars retain the exercises. Replay: `E:/ledgr-tmp/ws3-integrated-r5/`; one own R process at a time, no commit.
