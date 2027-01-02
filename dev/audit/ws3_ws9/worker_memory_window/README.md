# Worker memory window, 2027-01-02

Role: evidence record, aggregates only. No private rows, identifiers, store contents or
console text other than the fixed labels are in this folder.

## Result

Three rounds of six observed cells ran once in an exclusive window and passed:
runner exit 0, every command exit 0, no refusal, host restored.

| Round | Start | End | Verdict |
| --- | --- | --- | --- |
| `worker_memory_round1` | 13:09:47 | 13:26:55 | pass |
| `worker_memory_round2` | 13:26:57 | 13:44:10 | pass |
| `worker_memory_round3` | 13:44:12 | 14:01:23 | pass |

Peak commit of the cell's Windows job object, GiB, one value per launch. No averages.

| Grid | Workers | Round 1 | Round 2 | Round 3 | Largest |
| --- | ---: | ---: | ---: | ---: | ---: |
| g1 | 1 | 0.52 | 0.52 | 0.52 | 0.52 |
| g1 | 2 | 0.97 | 0.99 | 0.98 | 0.99 |
| g1 | 4 | 1.49 | 1.51 | 1.52 | 1.52 |
| g3 | 1 | 2.05 | 2.03 | 2.03 | 2.05 |
| g3 | 2 | 4.19 | 4.07 | 4.19 | 4.19 |
| g3 | 4 | 5.25 | 5.25 | 5.23 | 5.25 |

Unrounded values and every other aggregate column are in
[aggregates_run_2.csv](aggregates_run_2.csv) (18 rows; made by
[combine_aggregates.R](combine_aggregates.R) from the observer's 18 aggregate files, without
process ids, creation stamps and the per-worker list). In all 18 launches the number of
distinct workers seen equals the number requested, the largest sampling gap is 1 s, and the
lowest available memory is 22.46 GiB.

## What this is and is not

- Product: candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`. The frozen product
  `e913cfc86ab01cc5eb8657063c5357e93229a2c4` has the same `R/`, `src/`, `NAMESPACE` and
  `DESCRIPTION` objects (release record `product_freeze.md`, and an empty `git diff --stat`
  over those paths).
- Sheet: `dev/audit/ws3_ws9/night/memory_window_3x6.csv` on `audit/ws3-ws9-campaign` at
  `216452c34d39c9ca821114ec5fb70d42cc3d6859`, SHA-256
  `306a85829e2d58ba733d2c560708f24820d79034282f703c896ccc21ff3df857`. Runner, observer and
  sheet are the committed files of that commit; the checkout was clean at the start.
- Host: High performance plan and affinity `0xFFFF` during the window, Balanced restored at
  14:01:23 ([run_2_actions.csv](run_2_actions.csv)). The runner's host check passed at preflight
  and before each round ([run_2_preflight.csv](run_2_preflight.csv)).
- The job peak is the measure. The sampled sums in the table can miss peaks and are context.
- The sheet has no gate row: this record states peaks, not a verdict against a limit.
- The limitation on worker identification accepted with the measurement-file amendment
  (maintainer's seventieth message, release update 141) stands.

## The two attempts

Authority: maintainer's seventieth message (one window, one attempt, no automatic retry) and
seventy-second message (one second attempt); opened by release updates 144 and 146.

1. **First attempt, refused, nothing measured.** Started 13:00:30, runner exit 2 at 13:00:33.
   The runner's preflight read "foreign R process" and changed nothing on the host
   ([run_1_preflight.csv](run_1_preflight.csv), [run_1_steps.csv](run_1_steps.csv),
   [run_1_actions.csv](run_1_actions.csv)).
2. **Cause, proven.** Two R consoles of the editor (`ark.exe`, started 09:39:57 and 10:22:01
   that day). The runner's list of R process names contains `ark.exe`
   (`dev/bench/timing/host.R`, `timing_r_names`) and it was right to refuse. The start check
   of this workstream counted only `Rscript`, `R`, `Rterm` and `rsession`. The scheduler dry
   run at 11:21 had shown the same observation; its host check was simulated as passing and
   the observation was wrongly put down to a smoke test running at the time. The listings in
   [task_logs.txt](task_logs.txt) name the processes by pid, parent and creation time; the
   driver itself is the `Rscript.exe` process and nothing of the launcher's python check is
   left when the probe runs.
3. **Corrections.** The start check and the hand-back script count the runner's own name
   list. A second launcher differs from the first only in the report folder and in no longer
   simulating the host check in a dry run (SHA-256 of the first
   `6a16005944d16850c16c18a9e66bc492acda7727f201dba513c0c7bf9d6b2326`, of the second
   `481fc0acc8980e46e5936a5ce692740ba48252f61ea95eeefa01dd47eb8cb106`). Its dry run through
   the scheduler read "pass" at all four real host checks
   ([dry_run_2_preflight.csv](dry_run_2_preflight.csv)).
4. **Second attempt, the result above.** Started 13:09:42, ended 14:01:23
   ([run_2_steps.csv](run_2_steps.csv)).

## Left on the measuring machine

Three store copies of 7.22 GiB each under the three round folders. Nothing was deleted;
deletion waits for the maintainer.
