# Review of the combined campaign sheet, 2027-01-01

Role: record. `campaign.csv` and `campaign_launch.md` at `ebcdec8b8`, reviewed
by a fresh Codex Sol session: NOT CONFIRMED, three findings, all accepted.

| Finding | Disposition |
| --- | --- |
| 1. The launch line does not separate the checkout's commit from the measured candidate | The launch line names the candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` literally |
| 2. An invalid `b_aa` leaves `b_compare` eligible | Both rows carry campaign `B`. One word on the sheet; the maintainer's fifty-fifth message says that an invalid row stops its own group |
| 3. The disk floor of 20 GiB does not cover the 58 GiB of `sharadar_grids` | The launch needs at least 150 GiB free on the report drive, read before the launch |

The release lead wrote neither file and checks the corrected commit against this
list. Only wording and one campaign letter change, so no second review session
runs. A new dry run with the real settings follows.

## The review

NOT CONFIRMED

### Findings

1. **The launch must distinguish the checkout from the measured candidate.** `campaign_launch.md:51–62` gives a generic `<full candidate commit>` and uses the same candidate library for reads. Substituting the confirmed checkout SHA `ebcdec8b8` passes the runner’s commit probe, but `reads`, `walk_forward`, and `reconstruction_peak` require the build stamped `ebc9cb24`. The assembly and short-book timed workloads also reject unqualified build stamps. State the two full SHAs separately and require the qualified candidate and matching libraries. See `measure/reads.R:6–8`, `ws3-assembly-1/workloads.R:18–26`, and `ws3-short-split-1/workloads.R:23–30`.
2. **A failed B calibration leaves the comparison eligible.** `campaign.csv:7–8` puts `b_aa` in `B_calibration` and `b_compare` in `B`. An invalid or stopped A/A still lets the comparison spend its one binding attempt without usable same-launch noise evidence. Put the rows in the same campaign, and retain the morning check against the approved noise margin.
3. **The inherited disk check admits a launch that can stop the whole remaining sheet.** `campaign_launch.md:78–89` and `night1_launch.md:154–156` let an operator proceed with just over 20 GiB free. `sharadar_grids` can retain about 58 GiB. It can exhaust the drive or leave the next host probe below its floor, stopping even unrelated campaigns. Require more than about 78 GiB at entry to that row, plus headroom for earlier and later output and temporary files. Budget that space before the unattended launch.

### Notes

- **Byte comparison.** The header matches `night2.csv`. Rows 1–7 match `night1_no_memory.csv` after appending `,""`. Every other source row matches after the edits listed in `campaign_launch.md:15–23`, except row 9. Its command, campaign and comment changed, and its maximum rose **8 → 12 minutes**. The totals **482 estimated / 1,162 maximum** are correct. Update lines 17 and 25–27.
- **Commands and paths.** All **183** commands resolve to existing scripts and match their argument interfaces. All **19** named settings are present in the launch template, with `<report>` supplied by `--report`. The within-row producers precede their consumers, including the six reads manifests and digests before inventory and reads, assembly reference preparation before the paired run, and the short-book paired and reset outputs before their final check. The Cut 43 A/A evidence, libraries and private inputs are launch prerequisites.
- **Cross-row reads.** Verified-opening comparison consumes the calibration attempt and requires its pass. `reconstruction_peak` consumes `reads/200x1000.rds` and `reads/1000x1000.rds` and their digests. Both private phase commands accept `1`, reference slot, `10`, `24` in that order. The profile uses `unused` in the reference slot and produces two profiles. The check consumes them and `sharadar_grids/results/n10_w1_r1.rds`. Both use `sharadar_grids/regular.rds`. At `campaign_launch.md:62`, specify the exact regular-window grid selected by `grid-descriptor` for size 10. A different 10-row grid can pass command preflight and fail the profile check.
- **Environment.** With the specified dependencies, the common settings are compatible. Clear inherited `R_LIBS`. The runner prepends the 2.0.0 pin for B, public reads/walk/reconstruction and short books. Grid and private reads commands select the pin explicitly. Keep DuckDB **2.0.1** in `R_LIBS_USER` for verified opening and the assembly harness, and TTR **0.24.4** resolvable for B and short books. Assembly’s two supplied libraries are checked separately → the harness installs its own arms and checks their installed roots in the slots. Debug `0`, all five numeric thread variables at `1`, and the `0xFFFF` mask are compatible. B and short books expect 16 default DuckDB threads under that mask. The specified locale loaded. The deadline is host-local, observed at `+0100`; assembly fixture timestamps are UTC. No process-wide `TZ=UTC` setting is needed. The mask-conflict sentence at `night1_launch.md:91–92` predates the documented correction.
- **Operator instructions and whole-sheet admission.** `campaign_launch.md:44–47,62–71` should say the deadline must be strictly after launch and within 24 hours, quote each substituted `name=value` containing spaces as one PowerShell argument, and distinguish plan-input probes from real host and dependency checks. Commit/protocol metadata is checked even for skipped rows. Unreadable or missing commits, missing protocol files, unresolved placeholders, `PENDING`, a malformed plan, or a missing pin directory can refuse the sheet. Use an owned or specifically trusted checkout for the runner’s plain Git calls. A disallowed report path, an existing `steps.csv`, or a failed initial host probe also prevents launch. The production report must be outside the checkout for the private drivers.
- **Leftovers and recovery.** Use a genuinely empty report directory. Partial attempts, manifests, sidecars and worker outputs can cause later refusals if a folder is reused, even when `steps.csv` is absent. Rows have separate report, observation and temp paths, and child environment changes do not flow back. Retained files still share the drive. Clear inherited `LEDGR_MEASURE_CHILD` and `LEDGR_MEASURE_VERBOSE` for the private drivers. A surviving process can affect memory or harness admission. At `campaign_launch.md:73–76`, distinguish missing final CSVs from logs and artifacts already written. Give the recovery script’s full checkout-relative path, `dev/audit/ws3_ws9/night/restore_plan.R`.

### Failure routes

| Row with a bad verdict | Later rows blocked |
|---|---|
| `cut43_gate` | None for workload failure, invalid, guard or gate miss. Its `host_fail` stops all remaining rows. |
| `verified_open_calibration` | Workload failure, invalid or guard blocks comparison and v2. Gate miss blocks comparison through its explicit prerequisite, while v2 remains eligible. |
| `verified_open_comparison` | Workload failure, invalid or guard blocks v2. Gate miss leaves v2 eligible. |
| `b_aa` | None. `b_compare` remains eligible. |
| `sharadar_grids` | `synthetic_grids_remaining` for any campaign-stopping verdict or deadline refusal. |
| `reads` | `reconstruction_peak` for any campaign-stopping verdict or deadline refusal. `reads_private` remains eligible. |
| `schur_fold`, `verified_open_v2`, `b_compare`, `synthetic_grids_remaining`, `synthetic_grids`, `walk_forward`, `reconstruction_peak`, `reads_private`, `short_book_split` | None for a row-local verdict. |

A campaign stops on workload failure, invalid, guard, or gate miss on a `gate=no` row. A failed host probe or driver error stops the remaining sheet. The file dependencies are protected by row order and failure routing. B’s reliance on A/A is the exception among the evidence dependencies.

### Noon cutoff

Overrun is cumulative time added before a row’s admission check. The table gives the slack before the **first possible** refusal, including launch and probe overhead. Overrun incurred after `synthetic_grids` starts can have a different effect.

| Jan 1 launch | Refused at estimates | Estimated finish | Overrun before first possible refusal |
|---|---|---|---:|
| 17:00 | None | 01:02 | 621 min |
| 19:00 | None | 03:02 | 501 min |
| 20:30 | None | 04:32 | 411 min |
| 22:30 | None | 06:32 | 291 min |

`synthetic_grids` is the tightest admission at 331 minutes of preceding estimates plus its 188-minute maximum. Equality fits.

### Checks run

| Check | Result |
|---|---|
| Git, raw bytes, command interfaces and helper pin | HEAD `ebcdec8b8`, tracked diff empty, all 15 rows and 183 commands checked. Shared short-book helper digest matches. |
| Four scheduled dry runs | All 15 rows `dry_run_pass` in each. Plan inputs observed `pass` with mock inputs and the checkout SHA. |
| 28 bad-verdict dry runs | Simulated fail, invalid, gate miss and guard for the seven requested rows. Routing matched the table. |
| Host stop and three cutoff dry runs | Host failure before row 9 stopped rows 9–15. At 03:21 all fit. At 03:22 assembly was refused. At 04:04 both E rows were skipped. |
| Two negative preflight dry runs | Missing `grid-10` and a nonexistent commit produced the expected plan-input diagnostics, even though dry-run row verdicts could still pass. |
| R and report artifacts | R 4.6.1, requested locale, 38 dry runs with reports retained under `scratch/`. The host probe was unreadable here and admission was simulated. No timed workload ran, no private input was opened, and the power plan was untouched. |
