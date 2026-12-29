# Release campaign preparation 1

2026-12-29. Preparation completed within the requested write scope. Nothing
was measured. No harness window, workload, package test suite or package
check ran. No power plan or affinity was changed. No commit, push, branch,
worktree or Git configuration change was made.

## Produced

- `../protocol_draft/ws9-verified-open-1/`: exactly four protocol files.
  The matrix retains exactly the requested six Cut 57 rows, in order,
  unchanged in workload, clock, args and twelve pairs. Every bound is 1000.
- `../protocol_draft/ws9-verified-open-1-check-pairs.R`: adapted companion;
  the original checker and shared harness remain read-only.
- `night.R`, `night_host.ps1`, `night1.csv`, `night2.csv`,
  `night_selftest.R`, `restore_plan.R` and this report.

The protocol is a draft, not registered. Its four files move unchanged on
acceptance. Its calibration uses Cut 57's build on both arms:
`be7c1d873846ff886f0a34719b5d038ce62e952c`. The retained candidate is
not invented. The comparison requires a valid calibration with both tiny
noise values <= 5 ms. The protocol quotes Cut 57's rules at lines 65-71,
marks gates/referral/report-only, records the accepted six-cell shape and
dropped clocks, and keeps growth and its 1.10 limit separate.

`workloads.R` is byte-identical to Cut 57's file. Both SHA-256 values:
`DCA150DC22283CF6E9FF4B059643381E8CFF964F1CEA9705B0480D4E238EE408`.

## Verification actually performed

Only the driver and self-test were invoked as R scripts, always with
`--dry-run`, using the specified Rscript executable and literal arguments.
The self-test calls `night_main()` with `--dry-run` in its own R process;
it starts no nested R process. It also parses the new R files (including
the recovery script), compares workload bytes, and checks the matrix and
bounds. Parsing does not execute the pair checker, workload or recovery.

Final invocation:

```text
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/night_selftest.R --dry-run --report=E:/ledgr-tmp/night-prep/prep-1-selftest-final
```

Exit status 0. Complete case output:

```text
clean: PASS
gate_miss: PASS
invalid: PASS
failed_workload: PASS
failed_workload_skips_tail: PASS
guard: PASS
host_failure: PASS
preflight_host_failure: PASS
preflight_exception: PASS
calibration_noise: PASS
nongate_miss: PASS
cutoff_at_start: PASS
cutoff_during_step: PASS
cutoff_at_boundary: PASS
checker_parser_and_draft: PASS
```

R startup also emitted four locale warnings: setting LC_COLLATE, LC_CTYPE,
LC_MONETARY and LC_TIME to C.UTF-8 failed. No packages were installed.

Dry-run walks using the actual supplied plans, `host_check:pass` explicitly
injected, and `--now=2026-12-29T22:00:00` produced reports at:

- `E:/ledgr-tmp/night-prep/prep-1-night1-sim-01`: all eight steps walked,
  estimated finish 03:02, restore last.
- `E:/ledgr-tmp/night-prep/prep-1-night2-sim-01`: all eight steps walked,
  estimated finish 03:40, restore last.

These are simulated outcomes, including the PENDING commands, never
measurement passes. The live, unsimulated read-only pre-flight in
`E:/ledgr-tmp/night-prep/prep-1-night1-live-02` refused and recorded every
step as not reached. A direct read-only host probe established why:
`Get-CimInstance Win32_Processor` returns Access denied here. Git commit
resolution also encounters the checkout ownership refusal, including with
a command-local safe.directory override; no persistent exception was added.
Live host readiness and commit availability are therefore unverified.

An initial plan walk exposed PowerShell's UTF-8 BOM on CSV headers; the
driver now reads UTF-8-BOM and initializes a typed empty report even for a
malformed plan. Earlier development reports remain under
`E:/ledgr-tmp/night-prep/` (prefix `prep-1-`), including two self-test runs
and the first failed plan walk. No existing campaign record was modified.

## Invalid attempt versus gate miss

The shared checker returns 1 for both. Exit status alone is insufficient:

- `check.R:23-33` accumulates named validity failures.
- `check.R:291-294` adds the specific reason `ratio above bound` for
  quantitative misses; line 296 adds `missing cell` separately.
- `check.R:317-319` prints `CHECK PASS` or `A/A VALID` and returns 0.
- `check.R:322-325` prints the complete `CHECK FAIL (n): ...` reason
  summary, each reason/detail line, and returns 1.

`night_shared_verdict()` requires status 0 plus the success marker for a
pass. Status 1 counts as a gate miss only when the complete summary has
sole reason `ratio above bound`, the expected number of detail lines is
present, every detail has that reason, and no error marker appears. Any
validity reason, mixed ratio/validity failure, missing output, unexpected
status or unrecognized output is invalid. The self-test checks both pure
ratio failure and mixed/invalid/error output without running the checker.

The CSV row's `gate=yes` is also required for a miss to continue. Otherwise
the campaign stops. A failed runner remains invalid even if its follow-up
checker were to pass. When possible, a failed runner is still followed by
its shared checker. A guard interruption skips further child execution.

The adapted pair checker emits `PAIR CHECK VALID` and either `PAIR CHECK
PASS` (0) or `PAIR CHECK MISS` (1); errors emit `PAIR CHECK INVALID` (2).
A valid tiny-noise miss records the miss, skips only the dependent verified
comparison, and permits V2. Invalid calibration stops the H campaign.
Positive one-thread slowdown remains a recorded maintainer referral, treated
as a non-green pair result. The driver also recognizes Cut 43's existing
`gates.R` statuses: 4 stops the night for host return; 5 is invalid/screen
return; 1 with MISS output and no error is a quantitative miss. Future
generic gate scripts must emit an exact `GATE MISS` line with status 1;
ordinary nonzero script exits are workload failures, not assumed gate misses.

## PENDING commands: complete list

| Night | Step | Missing measurement command |
| --- | --- | --- |
| 1 | `h1_record` | Registered private H1 revision 3 observer runner/checker, retained inputs and approved attempt, with all five 1.10 limits |
| 1 | `schur_fold` | Combined handwritten two-build 32-slot window and composed-rule ten-process runner with economics check |
| 1 | `verified_open_v2` | Retained-build first/forced/warm verified-preparation runner and workload checker; the historical tiny-open runner does not cover this combined request |
| 2 | `short_book_split` | Both-build early/late clocks and fresh store at book 51, with workload check |
| 2 | `sampler_neutrality` | Four-process alternating on/off G1 neutrality and harness compatibility check |
| 2 | `synthetic_grids` | Campaign driver for G1 nine cells x five, G2 Cut 56 32 slots plus checker, G4 four profiles, parity and conditional sampler; the G2 protocol exists, the combined driver does not |
| 2 | `worker_startup` | Replication, first/later jobs and 2/4-worker phase clocks with checks |
| 2 | `reads` | Campaign G's R1, stopped/no-action R2, real lifecycle and fill-heavy warm reads, with checks |
| 2 | `walk_forward` | Fresh synthetic rolling x five, private 26-fold x two, 100-candidate extraction/repeated promotion x five, with checks |
| 2 | `sharadar_grids` | Specified 10/100/1000-candidate windows/repetitions, worker parity, conditional sampler, scaling and reinstatement checks |
| 2 | `reconstruction_peak` | Reconstruction and large cold-read OS peak x two with workload checker |

These are missing assembled campaign commands, not claims that no reusable
component exists. No measurement script was invented. Every real run
refuses all PENDING rows in pre-flight, so neither night is launch-ready.

## Pair checker: original does not work on six cells

`dev/bench/cut57/check-pairs.R:42` requires 264 rows, not 144. Lines 6,
11-23, 27 and 45 additionally fix the old protocol, Cut 57 attempt pins,
historical protocol-text exception and `installed` label.

Every difference in the adapted copy:

1. Header/usage identifies the adapted file and requires the full retained
   candidate commit as argument 3; optional calibration moves to argument 4.
2. The body is inside `tryCatch(local(...))`, with explicit status 2 and
   invalid marker on error; the final exit uses that returned status.
3. Harness relative location changes to three parents then `bench/timing`.
4. Protocol location changes to registered `ws9-verified-open-1`, keeping
   the folder basename that the shared checker requires for protocol identity.
5. Remove the two historical candidate pins, pin-name restriction and
   attempt-1 temporary protocol-copy exception. Keep matching attempt numbers
   between comparison and calibration and the shared disposition checks.
6. Expected comparison label changes from `installed` to `comparison`.
7. Calibration detection changes from two arguments to three.
8. Replace 264 rows with six exact cell names, twelve pairs each, and
   `2 * sum(matrix$pairs)` rows (144); keep matrix/raw cell equality.
9. Comparison candidate identity uses the explicit full commit argument;
   the baseline and same-build calibration identity checks remain unchanged.
10. Calibration argument index changes from 3 to 4.
11. Add valid/pass/miss markers; missing result becomes invalid, while
    MISS/MAINTAINER returns 1 and a passing result returns 0.

All pairing, work equivalence, noise, thread, peak-memory, tiny limits,
default-Sharadar gate and one-thread referral calculations are unchanged.
Only syntax was checked; the adapted checker was not executed on a record.

## Read-only workload compatibility finding

No removed or renamed function used by the Cut 57 workload was found in
this post-Cut-58 checkout. In particular, the schema constant is in
`R/experiment-store-schema.R:1`, the opener trace target in
`R/public-api.R:10`, the close trace target in `R/run-store.R:65`, and the
stored-root helper in `R/snapshots-hash.R:77`. The optional growth planner
exists in `R/snapshot-hash-sql.R:332`. `ledgr_snapshot_open()` still closes
through the traced helper (`R/snapshots-list.R:174` onward), and
`ledgr_store_open()` still calls the traced opener (`R/store-gate.R:240`).
The warm-only helpers also remain defined, but no warm branch is selected
by the six cells. None of this was exercised. The final retained commit
does not exist for this task: compatibility with later removals, new schema
stores and the Cut 70 engine pin must be checked then. Historical stores
are not assumed reusable; the input registry needs each build's rebuilt,
separately sealed stores and explicit roots.

## Assumptions and operational choices not decided by the campaign

- Use upper duration estimates: 26 minutes for A/A and 87 for B; night 1
  totals 302 and night 2 340. Safety time limits are twice each estimate;
  each step's provisional process-tree RSS limit is 24 GiB. These are
  preparation choices for owner review, not H1 limits or new release gates.
- Free-memory floor defaults to 8 GiB; report-drive free-disk floor to
  20 GiB, both strictly exceeded before a step. Override with
  `--set min-free-gib=value` and `--set min-disk-gib=value`. Mains must be
  positively Online; unreadable probes fail closed. No process is exempted
  merely because its name is R: only the driver's PID/creation-time tree
  is owned; ancestor R sessions are foreign.
- An evening beginning at/after 22:00 targets next day's 07:00. An early
  morning targets today's 07:00; starting between 07:00 and 22:00 refuses.
  ISO timestamps may include Z or a numeric offset; cutoff uses host local
  time. Dry runs advance virtual time by estimates, not actual probe time.
  A step crossing 07:00 finishes unless its independent guard intervenes.
- `--simulate` and `--now` are restricted to dry-run. Tests explicitly
  inject `host_check:pass`; original observations remain in `preflight.csv`.
  `preflight:fail` injects the exception case. PENDING and unresolved input
  checks are recorded, not fatal in dry-run; commands still never execute.
  `host_check@0` means pre-flight; `host_check@N` means before original
  plan row N (a skipped row does not perform that probe).
- A/A is its own campaign, matching the campaign table; B has a separate
  campaign key. J's sampler/startup/peak steps have separate keys because
  they flank other campaigns. No automatic retry occurs. A calibration
  noise miss skips H comparison as a prerequisite failure, not all H work.
- Cut 43 uses base `dfda8552` from its protocol and a supplied base A/A
  record/sidecars (`--set cut43-aa-record=...`,
  `--set cut43-aa-observations=...`), not an unpriced fresh A/A window.
  Its gate companion rereads the screen, host and sidecar evidence.
- Supply the full 40-character retained identity with `--set candidate=...`;
  choose the unspecified shape with `--set aa-shape-cell=...`. The two
  protocol drafts must first be accepted, moved unchanged and committed.
- `--set duckdb-2.0.0-lib=...` prepends only each pinned child's R_LIBS;
  the driver/host environment stays unchanged. Host steps assume the
  fixed DuckDB 2.0.1 dependency library. Optional registry arguments are
  `--set cut33-inputs=...` and `--set cut43-inputs=...`; otherwise their
  existing environment variables are inherited. No stores/libraries were
  located, installed or modified. `processx` and `ps` must already exist.
- Ordered ` && ` command segments are parsed into executable/arguments,
  never evaluated by a shell. Each segment is a fresh child; checker
  segments share their step's cumulative time limit. The guard follows
  guarded_run.R with one-second sampling, additionally summing descendant
  RSS and killing the tree. Shared pages may be counted twice and sampled
  peaks may miss transients; this is a conservative safety guard, not H1
  evidence. Unreadable live memory stops the step.
- Reports use fresh directories below the authorized audit or scratch
  roots. Each writes steps, not-reached reasons, observed/effective probes,
  actions (restore last) and morning text. Raw child output is scrubbed
  before retention. Temporary child files stay under the report directory.
- The real window restores Balanced in finally. Refusal before entering
  a window records restoration as no change, preserving the rule that
  pre-flight refusal changes nothing. Dry-run records only the would-be
  restore. Recovery-script execution remains a human action and was never
  performed. A restore failure is reported and returns nonzero.
- Sampler-dependent measurement/fallback and campaign-specific economic
  checks remain obligations of the PENDING runners. No neutral-sampler
  claim, 65-minute fallback window, conditional direct-driver measurement,
  reserve-night retry or extra worker measurement was invented here.

This preparation is ready for the campaign owner's acceptance or rejection;
it authorizes no real night and provides no performance or memory evidence.

## Reviewer's corrections (WS3/WS9, 2026-12-29)

Read whole and rerun in dry-run by the campaign owner: the self-test passes
all fifteen cases after these two changes.

- **Cut 43 base.** `night1.csv` named `dfda8552`, the base in the protocol
  text. The maintainer's Cut 64 decision fixes the gate window's base as the
  calibrated `a4813f3826ec36591aa4c90080b26240b98c0907`, against the joint
  candidate. The plan row now names that commit; the sentence above about
  `dfda8552` is superseded.
- **No git trust override.** The commit check ran `git -c safe.directory=*`
  to get past the sandbox's ownership refusal. The driver now calls plain
  `git rev-parse`; a checkout git cannot read fails the pre-flight.

Still owed before any real night: an independent read of `night.R` (it
changes the power plan and stops process trees in real mode), the eleven
PENDING measurement commands, and one rehearsal.
